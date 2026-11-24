class_name Cascade
extends Node2D
## G4 : là où le fleuve d'Oubli touche un bord visible de la carte (les deux bords du bas, au-dessus
## de la falaise), son eau laiteuse tombe dans le vide en une chute qui s'efface, avec de la brume
## qui monte de son pied. Un décor : aucune règle.

## Nuit 4 : 70 → 150, la falaise fait maintenant 64 de haut : la chute doit continuer bien au-delà.
const HAUTEUR_DE_LA_CHUTE: float = 150.0

const SHADER := """
shader_type canvas_item;
// Le temps du décor (HorlogeDuDecor) : il s'arrête quand le jeu est en pause.
global uniform float temps_du_decor;
uniform vec4 couleur : source_color;
uniform vec4 ecume : source_color;
float au_hasard(float x) { return fract(sin(x * 91.7) * 43758.5); }
void fragment() {
	// Des filets d'eau qui descendent, plus ou moins rapides ; la chute pâlit en tombant.
	float colonne = floor(UV.x * 40.0);
	float vitesse = 0.6 + au_hasard(colonne) * 0.8;
	float filet = fract(UV.y * 3.0 - temps_du_decor * vitesse + au_hasard(colonne + 3.0));
	float clair = smoothstep(0.7, 1.0, filet) * 0.5;
	vec3 c = mix(couleur.rgb, ecume.rgb, clair + UV.y * 0.25);
	float bords = smoothstep(0.0, 0.12, UV.x) * smoothstep(1.0, 0.88, UV.x);
	float alpha = (1.0 - smoothstep(0.35, 1.0, UV.y)) * bords * 0.9;
	COLOR = vec4(c, alpha);
}
"""

var _segments: Array = []


## Les cases d'eau sur un bord du bas de la carte (rangée y = hauteur - 1, colonne x = largeur - 1).
static func cases_de_cascade(carte: Carte) -> Array[Vector2i]:
	var cases: Array[Vector2i] = []
	for y in carte.hauteur:
		for x in carte.largeur:
			if x != carte.largeur - 1 and y != carte.hauteur - 1:
				continue
			if ReglesCarte.lire_case(carte, x, y).terrain == DonneesCarte.TERRAIN_EAU:
				cases.append(Vector2i(x, y))
	return cases


func _init(carte: Carte) -> void:
	# L'arête du bord de chaque case qui tombe : en bas à gauche (rangée du bas) ou en bas à
	# droite (colonne de droite). Coins d'un losange : haut, droite, bas, gauche.
	for p in cases_de_cascade(carte):
		var coins := Affichage.losange(p.x, p.y)
		if p.y == carte.hauteur - 1:
			_segments.append([coins[3], coins[2]])
		if p.x == carte.largeur - 1:
			_segments.append([coins[2], coins[1]])
	_segments = _fusionner(_segments)
	var shader := Shader.new()
	shader.code = SHADER
	var materiau := ShaderMaterial.new()
	materiau.shader = shader
	materiau.set_shader_parameter("couleur", Affichage.COULEUR_FLEUVE)
	materiau.set_shader_parameter("ecume", Affichage.COULEUR_FLEUVE_REFLET)
	material = materiau
	var pixel := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	pixel.fill(Color.WHITE)
	_blanc = ImageTexture.create_from_image(pixel)
	# Au pied de chaque chute, un peu de brume qui monte (le shader anime l'eau tout seul).
	for s in _segments:
		add_child(_brume_au_pied(((s[0] as Vector2) + (s[1] as Vector2)) / 2.0 + Vector2(0, HAUTEUR_DE_LA_CHUTE * 0.6)))


var _blanc: ImageTexture


## Les arêtes qui se touchent (la fin de l'une est le début d'une autre, sur le même bord)
## forment une seule chute : sinon on verrait une colonne par case.
static func _fusionner(aretes: Array) -> Array:
	var chutes: Array = []
	for arete in aretes:
		var jointe := false
		for chute in chutes:
			var direction := ((chute[1] as Vector2) - (chute[0] as Vector2)).normalized()
			var meme_bord := absf(direction.dot(((arete[1] as Vector2) - (arete[0] as Vector2)).normalized()) - 1.0) < 0.001
			if meme_bord and (chute[1] as Vector2).is_equal_approx(arete[0]):
				chute[1] = arete[1]
				jointe = true
				break
			if meme_bord and (chute[0] as Vector2).is_equal_approx(arete[1]):
				chute[0] = arete[0]
				jointe = true
				break
		if not jointe:
			chutes.append([arete[0], arete[1]])
	return chutes


func nombre_de_chutes() -> int:
	return _segments.size()


func _brume_au_pied(position_monde: Vector2) -> CPUParticles2D:
	var e := CPUParticles2D.new()
	e.position = position_monde
	e.amount = 4
	e.lifetime = 3.0
	e.preprocess = 3.0
	e.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	e.emission_rect_extents = Vector2(8, 3)
	e.direction = Vector2(0, -1)
	e.spread = 40.0
	e.gravity = Vector2(0, -3)
	e.initial_velocity_min = 2.0
	e.initial_velocity_max = 5.0
	e.texture = Affichage.disque_flou(16)
	e.scale_amount_min = 0.6
	e.scale_amount_max = 1.1
	var rampe := Gradient.new()
	rampe.set_color(0, Color(0.8, 0.95, 0.92, 0.0))
	rampe.set_color(1, Color(0.8, 0.95, 0.92, 0.0))
	rampe.add_point(0.4, Color(0.8, 0.95, 0.92, 0.35))
	e.color_ramp = rampe
	e.material = CanvasItemMaterial.new()
	return e


func _draw() -> void:
	var bas := Vector2(0, HAUTEUR_DE_LA_CHUTE)
	for s in _segments:
		var a: Vector2 = s[0]
		var b: Vector2 = s[1]
		# La chute s'évase un peu en tombant.
		var evase := (b - a) * 0.12
		var points := PackedVector2Array([a, b, b + bas + evase, a + bas - evase])
		var uv := PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)])
		draw_colored_polygon(points, Color.WHITE, uv, _blanc)
