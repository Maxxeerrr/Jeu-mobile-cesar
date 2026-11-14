extends Node2D
## Prototype graphique ISOLÉ de la direction « L'Estampe royale » (mission du 12 novembre 2026).
##
## Ce n'est pas le jeu : aucune règle, aucune simulation, aucun fichier du jeu n'est utilisé
## (quelques images du jeu sont copiées dans images/ pour montrer le mélange ancien / nouveau).
## Il sert à juger une image : routes pavées, lumière par zones, brume qui recule, variété des
## palais, âmes en files, Colosse en six étapes, interface « paperasse du Roi ».
##
## Touches : molette = zoom · clic droit ou flèches = déplacer · B brume · L lumière · R routes
## · V variété des palais · A âmes · I interface · 1 à 6 = étapes du Colosse.
## Captures automatiques : Godot --path <ce dossier> -- --captures <dossier de sortie>

const L: float = 128.0
const H: float = 64.0
const CASES: int = 40
const CENTRE := Vector2i(18, 16)
const X0: int = 6
const X1: int = 32
const Y0: int = 4
const Y1: int = 28
## Même règle que le jeu : 65 % de la largeur de l'image = 85 % de la largeur du losange.
const ECHELLE_BATIMENT: float = L * 0.85 / 0.65 / 512.0

enum { VIDE, EAU, ROUTE, PLACE, MAISON, SERVICE, JARDIN }

const PALAIS: Array[String] = ["bat_palais_fleches", "bat_palais_columbarium", "bat_palais_reliquaire", "bat_palais_degres"]
const SERVICES: Array[String] = ["bat_bains", "jeu_marche", "jeu_temple", "jeu_vigiles", "jeu_theatre", "jeu_puits",
	"jeu_ecole", "jeu_forum", "jeu_fontaine"]
const NOMS_DES_ETAPES: Array[String] = ["socle posé", "étage 1 sur 5", "étage 2 sur 5", "étage 3 sur 5", "étage 4 sur 5", "couronne posée"]

const BRUME := """
shader_type canvas_item;
uniform sampler2D masque : filter_linear, repeat_disable;
uniform sampler2D nuages : filter_linear, repeat_enable;
uniform vec2 origine;
uniform float cases = 40.0;
uniform float force = 1.0;
uniform float zoom = 1.0;
varying vec2 monde;

void vertex() { monde = VERTEX + origine; }
void fragment() {
	float a = monde.x / 64.0;
	float b = monde.y / 32.0;
	vec2 c = vec2((a + b) * 0.5, (b - a) * 0.5);
	float clair = texture(masque, (c + 0.5) / cases).r;
	float n = texture(nuages, monde * vec2(0.00020, 0.00034) + vec2(TIME * 0.004, 0.0)).r * 0.6
		+ texture(nuages, monde * vec2(0.00062, 0.00105) - vec2(0.0, TIME * 0.006)).r * 0.4;
	n = clamp((n - 0.5) * 2.1 + 0.5, 0.0, 1.0);
	float brume = smoothstep(0.72, 0.12, clair + (n - 0.5) * 0.40);
	// Hachures de gravure : des traits fins qui ondulent avec la brume (effacés quand on dézoome).
	float traits = smoothstep(0.62, 0.98, 0.5 + 0.5 * sin(monde.y * 0.42 + n * 16.0 + monde.x * 0.05));
	traits *= smoothstep(0.30, 0.85, zoom);
	vec3 couleur = mix(vec3(0.050, 0.095, 0.105), vec3(0.19, 0.35, 0.35), n) + traits * 0.075;
	COLOR = vec4(couleur, brume * force * (0.58 + 0.30 * n));
}
"""

var _textures: Dictionary = {}
var _carte: Array[Dictionary] = []
var _camera: Camera2D
var _lumieres: Node2D
var _objets: Node2D
var _halos: Node2D
var _brume: ColorRect
var _interface: CanvasLayer
var _colosse: Sprite2D
var _etape: int = 6
var _texte_colosse: Label
var _maisons_palais: Array[Sprite2D] = []
var _images_des_palais: Array[String] = []
var _ames: Array[Dictionary] = []
var _noeud_des_ames: Array[Sprite2D] = []
var _routes_pavees: bool = true
var _variete: bool = true
var _rond: GradientTexture2D
var _additif: CanvasItemMaterial
var _police: SystemFont
var _glisse: bool = false
var _silhouettes: Node2D
var _ruines: Array[Sprite2D] = []


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	RenderingServer.set_default_clear_color(Color("0b1416"))
	_charger_les_images()
	_composer_la_carte()
	_preparer_les_outils()
	_lumieres = Node2D.new()
	add_child(_lumieres)
	_objets = Node2D.new()
	_objets.y_sort_enabled = true
	add_child(_objets)
	_halos = Node2D.new()
	add_child(_halos)
	_poser_la_ville()
	_poser_les_ames()
	_poser_la_brume()
	_poser_l_interface()
	_camera = Camera2D.new()
	_camera.position = _centre_de(CENTRE.x, CENTRE.y)
	_camera.zoom = Vector2(0.8, 0.8)
	add_child(_camera)
	_camera.make_current()
	var arguments := OS.get_cmdline_user_args()
	var place := arguments.find("--captures")
	if place >= 0 and place + 1 < arguments.size():
		_faire_les_captures(arguments[place + 1])


# ─── Préparation ───

func _charger_les_images() -> void:
	var dossier := ProjectSettings.globalize_path("res://images")
	for fichier in DirAccess.get_files_at(dossier):
		if not fichier.ends_with(".png") or fichier.ends_with("_256.png"):
			continue
		var image := Image.load_from_file(dossier.path_join(fichier))
		if image == null:
			continue
		image.generate_mipmaps()
		_textures[fichier.get_basename()] = ImageTexture.create_from_image(image)


func _hasard(tx: int, ty: int, k: int) -> int:
	return absi((tx * 73856093) ^ (ty * 19349663) ^ (k * 83492791)) % 1000


func _centre_de(tx: float, ty: float) -> Vector2:
	return Vector2((tx - ty) * L / 2.0, (tx + ty) * H / 2.0)


func _case(tx: int, ty: int) -> Dictionary:
	if tx < 0 or ty < 0 or tx >= CASES or ty >= CASES:
		return {"sorte": VIDE}
	return _carte[ty * CASES + tx]


func _composer_la_carte() -> void:
	var tour := 0
	for ty in CASES:
		for tx in CASES:
			var c := {"sorte": VIDE, "image": "", "rang": 0, "desservie": true}
			var lit := 33.0 + 2.2 * sin(tx / 4.5)
			var dx := absi(tx - CENTRE.x)
			var dy := absi(ty - CENTRE.y)
			if absf(ty - lit) < 1.3:
				c["sorte"] = EAU
			elif tx >= X0 and tx <= X1 and ty >= Y0 and ty <= Y1:
				if dx <= 2 and dy <= 2:
					c["sorte"] = PLACE
				elif (ty - Y0) % 3 == 0 or (tx - X0) % 6 == 0:
					c["sorte"] = ROUTE
				elif (tx - X0) % 6 == 3 and (ty - Y0) % 3 == 1:
					c["sorte"] = SERVICE
					c["image"] = SERVICES[tour % SERVICES.size()]
					tour += 1
				else:
					c["sorte"] = MAISON
					_choisir_l_habitation(c, tx, ty, maxi(dx, dy))
			elif ty == 29 and tx >= X0 and tx <= X1:
				c["sorte"] = ROUTE
			elif (ty == 30 or ty == 31) and tx >= X0 + 1 and tx <= X1 - 1 and absf(ty - lit) >= 1.3:
				c["sorte"] = JARDIN
				c["image"] = "jeu_grenier" if (tx % 7 == 3 and ty == 30) else "bat_jardin"
			_carte.append(c)
	# Un quartier mal desservi, au nord : ni services, ni lumière.
	for ty in range(Y0, 10):
		for tx in range(25, X1 + 1):
			var c := _case(tx, ty)
			if c["sorte"] == SERVICE:
				c["sorte"] = MAISON
				c["image"] = "bat_tombe_maison"
			if c["sorte"] == MAISON:
				c["desservie"] = false
				c["rang"] = 1
				c["image"] = "bat_tombe_maison" if _hasard(tx, ty, 5) < 650 else "jeu_tente"


func _choisir_l_habitation(c: Dictionary, tx: int, ty: int, d: int) -> void:
	var h := _hasard(tx, ty, 1)
	if d <= 6 or (d <= 9 and h < 600):
		c["rang"] = 5
		# Chaque quartier a son palais dominant (6 fois sur 10) : les quartiers se distinguent.
		var quartier := (tx - X0) / 6 + 5 * ((ty - Y0) / 9)
		var choix := quartier % PALAIS.size() if _hasard(tx, ty, 2) < 600 else _hasard(tx, ty, 3) % PALAIS.size()
		c["image"] = PALAIS[choix]
	elif d <= 9 or (d <= 11 and h < 500):
		c["rang"] = 4
		c["image"] = "bat_mausolee"
	elif d <= 11 or h < 450:
		c["rang"] = 3
		c["image"] = "bat_caveau"
	else:
		c["rang"] = 2
		c["image"] = "bat_tombe_maison"


func _preparer_les_outils() -> void:
	var degrade := Gradient.new()
	degrade.set_color(0, Color(1, 1, 1, 1))
	degrade.set_color(1, Color(1, 1, 1, 0))
	degrade.add_point(0.45, Color(1, 1, 1, 0.38))
	_rond = GradientTexture2D.new()
	_rond.gradient = degrade
	_rond.fill = GradientTexture2D.FILL_RADIAL
	_rond.fill_from = Vector2(0.5, 0.5)
	_rond.fill_to = Vector2(1.0, 0.5)
	_rond.width = 128
	_rond.height = 128
	_additif = CanvasItemMaterial.new()
	_additif.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_police = SystemFont.new()
	_police.font_names = PackedStringArray(["Georgia", "Palatino Linotype", "Times New Roman", "serif"])


# ─── Le sol, dessiné par le code (comme dans le jeu) ───

func _draw() -> void:
	var points := PackedVector2Array()
	var couleurs := PackedColorArray()
	var indices := PackedInt32Array()
	var traits := PackedVector2Array()
	var joints := PackedVector2Array()
	var reflets := PackedVector2Array()
	# Le monde ne s'arrête pas au bord de la carte : la terre continue sous la brume.
	_ajouter_un_losange(points, couleurs, indices, _centre_de(CASES / 2.0, CASES / 2.0), CASES + 90.0, Color("172022"))
	for ty in CASES:
		for tx in CASES:
			var c := _case(tx, ty)
			var centre := _centre_de(tx, ty)
			var h := _hasard(tx, ty, 9)
			var couleur := Color("1c2628").lerp(Color("25312f"), (h % 100) / 100.0)
			match c["sorte"]:
				EAU:
					reflets.append(centre + Vector2(-26 + h % 20, -4))
					reflets.append(centre + Vector2(8 + h % 20, 2))
				ROUTE:
					couleur = (Color("3e4644") if _routes_pavees else Color("7a6c58")).lerp(Color("2f3533") if _routes_pavees else Color("6a5d4b"), (h % 100) / 100.0)
					if _routes_pavees:
						joints.append(centre + Vector2(-30, -3))
						joints.append(centre + Vector2(6, 15))
						joints.append(centre + Vector2(-4, -15))
						joints.append(centre + Vector2(30, 2))
				PLACE:
					couleur = Color("4a4c44").lerp(Color("3f423b"), (h % 100) / 100.0)
				MAISON, SERVICE:
					couleur = Color("232a29")
				JARDIN:
					couleur = Color("2e2a23")
			_ajouter_un_losange(points, couleurs, indices, centre, 1.02, couleur)
			if c["sorte"] == VIDE and h < 420:
				# Petits traits gravés dans la terre sauvage.
				var p := centre + Vector2(-20 + h % 40, -8 + (h / 7) % 16)
				traits.append(p)
				traits.append(p + Vector2(9, 4))
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, couleurs)
	var rive_haute := PackedVector2Array()
	var rive_basse := PackedVector2Array()
	for i in range(-60, 201):
		var tx := i / 2.0
		var lit := 33.0 + 2.2 * sin(tx / 4.5)
		rive_haute.append(_centre_de(tx, lit - 1.45 - 0.15 * sin(tx * 1.7)))
		rive_basse.append(_centre_de(tx, lit + 1.45 + 0.15 * sin(tx * 1.3)))
	var fleuve := rive_haute.duplicate()
	for i in range(rive_basse.size() - 1, -1, -1):
		fleuve.append(rive_basse[i])
	draw_colored_polygon(fleuve, Color("668783"))
	draw_polyline(rive_haute, Color("9fc2bc", 0.7), 3.0, true)
	draw_polyline(rive_basse, Color("9fc2bc", 0.7), 3.0, true)
	draw_multiline(traits, Color("2e3d3b"), 1.5)
	if not joints.is_empty():
		draw_multiline(joints, Color("242928"), 1.5)
	draw_multiline(reflets, Color("cfe9e4", 0.55), 2.0)
	# La place du Colosse : trois anneaux dorés, discrets.
	for rayon: float in [1.9, 2.25, 2.6]:
		var anneau := PackedVector2Array()
		for i in 49:
			var angle := TAU * i / 48.0
			anneau.append(_centre_de(CENTRE.x, CENTRE.y) + Vector2(cos(angle) * rayon * L * 0.5, sin(angle) * rayon * H * 0.5))
		draw_polyline(anneau, Color("b89a52", 0.55), 2.0, true)


func _ajouter_un_losange(points: PackedVector2Array, couleurs: PackedColorArray, indices: PackedInt32Array, centre: Vector2,
		taille: float, couleur: Color) -> void:
	var base := points.size()
	points.append(centre + Vector2(0, -H / 2.0 * taille))
	points.append(centre + Vector2(L / 2.0 * taille, 0))
	points.append(centre + Vector2(0, H / 2.0 * taille))
	points.append(centre + Vector2(-L / 2.0 * taille, 0))
	for i in 4:
		couleurs.append(couleur)
	for i: int in [0, 1, 2, 0, 2, 3]:
		indices.append(base + i)


# ─── La ville ───

func _lumiere(ou: Vector2, couleur: Color, cases: float) -> void:
	var s := Sprite2D.new()
	s.texture = _rond
	s.material = _additif
	s.modulate = couleur
	s.position = ou
	s.scale = Vector2(cases * L / 128.0, cases * L / 256.0)
	_lumieres.add_child(s)


func _objet(image: String, pied: Vector2, echelle: float, teinte: Color) -> Sprite2D:
	var s := Sprite2D.new()
	var texture: Texture2D = _textures.get(image)
	s.texture = texture
	s.centered = false
	if texture != null:
		s.offset = Vector2(-texture.get_width() / 2.0, -texture.get_height())
	s.scale = Vector2(echelle, echelle)
	s.position = pied
	s.modulate = teinte
	_objets.add_child(s)
	return s


func _poser_la_ville() -> void:
	for ty in CASES:
		for tx in CASES:
			var c := _case(tx, ty)
			var centre := _centre_de(tx, ty)
			var pied := centre + Vector2(0, H / 2.0)
			var h := _hasard(tx, ty, 4)
			match c["sorte"]:
				MAISON:
					var image: String = c["image"]
					# Les images copiées du jeu font 256 px : elles sont agrandies deux fois plus.
					var echelle := ECHELLE_BATIMENT * (2.0 if image.begins_with("jeu_") else 1.0)
					if not image.begins_with("jeu_"):
						echelle *= [0.0, 0.60, 0.72, 0.84, 0.95, 1.0][c["rang"]]
					var servie: bool = c["desservie"]
					var s := _objet(image, pied, echelle, Color(1.0, 0.95, 0.86) if servie else Color(0.40, 0.48, 0.54))
					if servie:
						_lumiere(centre, Color(0.91, 0.58, 0.22, 0.030 + 0.007 * c["rang"]), 3.0)
					if c["rang"] == 5:
						_maisons_palais.append(s)
						_images_des_palais.append(image)
						var halo := Sprite2D.new()
						halo.texture = _rond
						halo.material = _additif
						halo.modulate = Color(0.95, 0.66, 0.28, 0.10)
						halo.position = centre + Vector2(0, -70)
						halo.scale = Vector2(1.5, 1.7)
						_halos.add_child(halo)
				SERVICE:
					var image: String = c["image"]
					_objet(image, pied, ECHELLE_BATIMENT * (2.0 if image.begins_with("jeu_") else 1.0), Color(0.93, 0.99, 1.0))
					_lumiere(centre, Color(0.25, 0.81, 0.75, 0.20), 3.2)
				JARDIN:
					var image: String = c["image"]
					_objet(image, pied, ECHELLE_BATIMENT * (2.0 if image.begins_with("jeu_") else 1.0), Color(0.88, 0.92, 0.86))
					_lumiere(centre, Color(0.91, 0.58, 0.22, 0.08), 2.0)
				ROUTE:
					if (tx + ty) % 2 == 0:
						_objet("lampe", centre + Vector2(-34, 6), 0.15, Color.WHITE)
						_lumiere(centre + Vector2(-34, 4), Color(0.95, 0.62, 0.25, 0.42), 1.15)
				VIDE:
					if h < 55:
						_objet("cypres", centre, 0.26 + (h % 9) * 0.012, Color(0.62, 0.74, 0.74))
					elif h < 63:
						_objet("obelisque", centre, 0.22, Color(0.55, 0.66, 0.68))
	# Les restes d'une grandeur passée, hors de la ville.
	for ruine: Array in [["ruine_main", 2, 19, 0.62], ["ruine_couronne", 36, 12, 0.72], ["ruine_escalier", 36, 24, 0.66], ["ruine_arche", 19, 1, 0.74],
			["ruine_arche", 3, 8, 0.6], ["ruine_couronne", 10, 37, 0.6]]:
		_ruines.append(_objet(ruine[0], _centre_de(ruine[1], ruine[2]) + Vector2(0, H), ruine[3], Color(0.58, 0.69, 0.70)))
	# Le Colosse : seul objet doré de la carte, sur son site fixe de 3 × 3 cases.
	var site := _centre_de(CENTRE.x, CENTRE.y)
	_lumiere(site, Color(0.92, 0.72, 0.34, 0.30), 8.5)
	_colosse = _objet("colosse_6", site + Vector2(0, H * 1.5), 1.28, Color.WHITE)
	var gloire := Sprite2D.new()
	gloire.texture = _rond
	gloire.material = _additif
	gloire.modulate = Color(1.0, 0.80, 0.38, 0.22)
	gloire.position = site + Vector2(0, -330)
	gloire.scale = Vector2(4.2, 5.6)
	_halos.add_child(gloire)


func _montrer_l_etape(etape: int) -> void:
	_etape = clampi(etape, 1, 6)
	_colosse.texture = _textures.get("colosse_%d" % _etape)
	_colosse.offset = Vector2(-_colosse.texture.get_width() / 2.0, -_colosse.texture.get_height())
	_colosse.scale = Vector2(1.28, 1.05)
	create_tween().tween_property(_colosse, "scale", Vector2(1.28, 1.28), 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if _texte_colosse != null:
		_texte_colosse.text = "Colosse : " + NOMS_DES_ETAPES[_etape - 1]


func _changer_la_variete() -> void:
	_variete = not _variete
	for i in _maisons_palais.size():
		_maisons_palais[i].texture = _textures.get(_images_des_palais[i] if _variete else PALAIS[0])


# ─── Les âmes : des files qui portent une lanterne ───

func _poser_les_ames() -> void:
	var chemins: Array[Dictionary] = []
	for ty in range(Y0, Y1 + 1, 3):
		chemins.append({"axe": 0, "fixe": ty, "de": X0, "a": X1})
	for tx in range(X0, X1 + 1, 6):
		chemins.append({"axe": 1, "fixe": tx, "de": Y0, "a": Y1 + 1})
	for i in chemins.size() * 2:
		var chemin: Dictionary = chemins[i % chemins.size()]
		var sens := 1 if i % 3 != 0 else -1
		var depart := float(chemin["de"]) + float(_hasard(i, 7, 6) % 100) / 100.0 * float(chemin["a"] - chemin["de"])
		for rang in 5 + i % 4:
			var s := Sprite2D.new()
			s.centered = false
			s.scale = Vector2(0.115, 0.115)
			_objets.add_child(s)
			var lueur := Sprite2D.new()
			lueur.texture = _rond
			lueur.material = _additif
			lueur.modulate = Color(1.0, 0.70, 0.30, 0.55)
			lueur.scale = Vector2(3.4, 2.2)
			lueur.position = Vector2(0, -90)
			s.add_child(lueur)
			_noeud_des_ames.append(s)
			_ames.append({"chemin": chemin, "sens": sens, "ou": depart - sens * rang * 0.42, "decalage": (rang % 2) * 0.16 - 0.08})
	_avancer_les_ames(0.0)


func _avancer_les_ames(delta: float) -> void:
	for i in _ames.size():
		var ame: Dictionary = _ames[i]
		var chemin: Dictionary = ame["chemin"]
		var de := float(chemin["de"])
		var a := float(chemin["a"])
		var ou: float = ame["ou"] + ame["sens"] * delta * 0.32
		if ou > a:
			ou = de
		elif ou < de:
			ou = a
		ame["ou"] = ou
		var s := _noeud_des_ames[i]
		var axe: int = chemin["axe"]
		var tx: float = ou if axe == 0 else float(chemin["fixe"]) + ame["decalage"]
		var ty: float = float(chemin["fixe"]) + ame["decalage"] if axe == 0 else ou
		s.position = _centre_de(tx, ty)
		var vers_l_avant: bool = ame["sens"] > 0
		var texture: Texture2D = _textures.get("ame_face" if vers_l_avant else "ame_dos")
		s.texture = texture
		s.offset = Vector2(-texture.get_width() / 2.0, -texture.get_height())
		s.flip_h = axe == 1
		# Sur la place et hors de la ville, on ne montre pas l'âme (elle traverse le Colosse sinon).
		s.visible = _objets.visible and not (absf(tx - CENTRE.x) < 1.6 and absf(ty - CENTRE.y) < 1.6)


# ─── La brume, qui recule là où la ville est éclairée ───

func _poser_la_brume() -> void:
	var clarte := PackedFloat32Array()
	clarte.resize(CASES * CASES)
	for ty in CASES:
		for tx in CASES:
			var c := _case(tx, ty)
			var valeur := 0.0
			match c["sorte"]:
				MAISON:
					valeur = 1.0 if c["desservie"] else 0.10
				SERVICE, PLACE:
					valeur = 1.0
				ROUTE:
					valeur = 1.0 if (tx < 25 or ty >= 10) else 0.35
				JARDIN:
					valeur = 0.85
				EAU:
					valeur = 0.30
			clarte[ty * CASES + tx] = valeur
	for passe in 2:
		var suite := clarte.duplicate()
		for ty in CASES:
			for tx in CASES:
				var somme := 0.0
				for dy in [-1, 0, 1]:
					for dx in [-1, 0, 1]:
						somme += clarte[clampi(ty + dy, 0, CASES - 1) * CASES + clampi(tx + dx, 0, CASES - 1)]
				suite[ty * CASES + tx] = somme / 9.0
		clarte = suite
	var image := Image.create(CASES, CASES, false, Image.FORMAT_RGB8)
	for ty in CASES:
		for tx in CASES:
			var v := clarte[ty * CASES + tx] if (tx > 0 and ty > 0 and tx < CASES - 1 and ty < CASES - 1) else 0.0
			image.set_pixel(tx, ty, Color(v, v, v))
	var shader := Shader.new()
	shader.code = BRUME
	var matiere := ShaderMaterial.new()
	matiere.shader = shader
	matiere.set_shader_parameter("masque", ImageTexture.create_from_image(image))
	var bruit := FastNoiseLite.new()
	bruit.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	bruit.frequency = 0.010
	bruit.fractal_octaves = 3
	var nuages := NoiseTexture2D.new()
	nuages.width = 512
	nuages.height = 512
	nuages.seamless = true
	nuages.noise = bruit
	matiere.set_shader_parameter("nuages", nuages)
	_brume = ColorRect.new()
	_brume.position = Vector2(-9000, -3500)
	_brume.size = Vector2(18000, 10000)
	_brume.mouse_filter = Control.MOUSE_FILTER_IGNORE
	matiere.set_shader_parameter("origine", _brume.position)
	matiere.set_shader_parameter("cases", float(CASES))
	_brume.material = matiere
	add_child(_brume)
	# Les grandes ruines percent la brume : on en redessine une silhouette pâle par-dessus.
	_silhouettes = Node2D.new()
	add_child(_silhouettes)
	for ruine in _ruines:
		var double := ruine.duplicate() as Sprite2D
		double.modulate = Color(0.50, 0.66, 0.66, 0.42)
		_silhouettes.add_child(double)


# ─── L'interface « paperasse du Roi » ───

func _papier(ou: Rect2) -> Panel:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("e2d3ab")
	style.border_color = Color("3a2d1a")
	style.set_border_width_all(2)
	style.set_corner_radius_all(3)
	style.shadow_color = Color(0, 0, 0, 0.45)
	style.shadow_size = 8
	var p := Panel.new()
	p.add_theme_stylebox_override("panel", style)
	p.position = ou.position
	p.size = ou.size
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_interface.add_child(p)
	return p


func _texte(parent: Control, contenu: String, ou: Vector2, taille: int, couleur: Color = Color("2a2015"), largeur: float = 0.0) -> Label:
	var etiquette := Label.new()
	var reglage := LabelSettings.new()
	reglage.font = _police
	reglage.font_size = taille
	reglage.font_color = couleur
	etiquette.label_settings = reglage
	etiquette.text = contenu
	etiquette.position = ou
	if largeur > 0.0:
		etiquette.size = Vector2(largeur, 0)
		etiquette.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(etiquette)
	return etiquette


func _poser_l_interface() -> void:
	_interface = CanvasLayer.new()
	add_child(_interface)
	# En haut à gauche : les trois compteurs, sur un ruban de papier.
	var ruban := _papier(Rect2(24, 20, 560, 54))
	_texte(ruban, "OBOLES", Vector2(18, 6), 13, Color("7a5a1e"))
	_texte(ruban, "24 860", Vector2(18, 20), 24)
	_texte(ruban, "ÂMES", Vector2(208, 6), 13, Color("2d6f6a"))
	_texte(ruban, "12 450", Vector2(208, 20), 24)
	_texte(ruban, "OFFRANDES", Vector2(398, 6), 13, Color("5d6b2b"))
	_texte(ruban, "3 960", Vector2(398, 20), 24)
	# En haut au milieu : la date et l'humeur du Roi.
	var date := _papier(Rect2(820, 20, 280, 54))
	_texte(date, "An 6, mois 4", Vector2(0, 4), 22, Color("2a2015"), 280)
	_texte(date, "LE ROI S'IMPATIENTE", Vector2(0, 32), 13, Color("8e1b1b"), 280)
	# À droite : le décret en cours, avec son cachet de cire.
	var decret := _papier(Rect2(1540, 100, 356, 206))
	_texte(decret, "DÉCRET DU ROI", Vector2(0, 14), 15, Color("7a5a1e"), 300)
	_texte(decret, "Jubilé des Flammes", Vector2(0, 40), 26, Color("2a2015"), 356)
	_texte(decret, "Flammes réglées : 41  ·  bâtiments brûlés : 1", Vector2(0, 86), 15, Color("3b2f20"), 356)
	var fond_de_jauge := ColorRect.new()
	fond_de_jauge.color = Color("b9a67c")
	fond_de_jauge.position = Vector2(28, 118)
	fond_de_jauge.size = Vector2(300, 12)
	decret.add_child(fond_de_jauge)
	var jauge := ColorRect.new()
	jauge.color = Color("8e1b1b")
	jauge.position = Vector2(28, 118)
	jauge.size = Vector2(150, 12)
	decret.add_child(jauge)
	_texte(decret, "2 pertes permises · il en reste 1", Vector2(0, 136), 14, Color("3b2f20"), 356)
	_texte(decret, "Sacrifice dans 8 mois", Vector2(0, 166), 16, Color("2a2015"), 356)
	var cire := StyleBoxFlat.new()
	cire.bg_color = Color("8e1b1b")
	cire.border_color = Color("5e0f0f")
	cire.set_border_width_all(4)
	cire.set_corner_radius_all(30)
	cire.shadow_color = Color(0, 0, 0, 0.4)
	cire.shadow_size = 4
	var cachet := Panel.new()
	cachet.add_theme_stylebox_override("panel", cire)
	cachet.position = Vector2(300, -18)
	cachet.size = Vector2(60, 60)
	decret.add_child(cachet)
	_texte(cachet, "R", Vector2(0, 8), 30, Color("d99a8a"), 60)
	# En haut à droite : le Colosse, l'objectif de la partie.
	var colosse := _papier(Rect2(1540, 20, 356, 54))
	_texte_colosse = _texte(colosse, "Colosse : couronne posée", Vector2(0, 4), 22, Color("7a5a1e"), 356)
	_texte(colosse, "SCEAUX : 5   ·   BLÂMES : 1", Vector2(0, 32), 13, Color("3b2f20"), 356)
	# En bas : les touches du prototype.
	var aide := _papier(Rect2(24, 1016, 1190, 44))
	_texte(aide, "PROTOTYPE HORS DU JEU   ·   molette : zoom   ·   clic droit : déplacer   ·   B brume   L lumière   R routes   V variété   A âmes   I interface   1 à 6 : Colosse",
		Vector2(14, 11), 15, Color("3b2f20"))


# ─── Commandes ───

func _process(delta: float) -> void:
	_avancer_les_ames(delta)
	(_brume.material as ShaderMaterial).set_shader_parameter("zoom", _camera.zoom.x)
	var pas := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
	_camera.position += pas * 900.0 * delta / _camera.zoom.x


func _unhandled_input(evenement: InputEvent) -> void:
	if evenement is InputEventMouseButton:
		var souris := evenement as InputEventMouseButton
		if souris.button_index == MOUSE_BUTTON_WHEEL_UP and souris.pressed:
			_camera.zoom = (_camera.zoom * 1.15).clampf(0.2, 3.0)
		elif souris.button_index == MOUSE_BUTTON_WHEEL_DOWN and souris.pressed:
			_camera.zoom = (_camera.zoom / 1.15).clampf(0.2, 3.0)
		elif souris.button_index == MOUSE_BUTTON_RIGHT or souris.button_index == MOUSE_BUTTON_MIDDLE:
			_glisse = souris.pressed
	elif evenement is InputEventMouseMotion and _glisse:
		_camera.position -= (evenement as InputEventMouseMotion).relative / _camera.zoom.x
	elif evenement is InputEventKey and evenement.pressed and not evenement.echo:
		match (evenement as InputEventKey).keycode:
			KEY_B: _regler_la_brume(not _brume.visible)
			KEY_L: _regler_la_lumiere(not _lumieres.visible)
			KEY_R: _regler_les_routes(not _routes_pavees)
			KEY_V: _changer_la_variete()
			KEY_A: _regler_les_ames(not _noeud_des_ames[0].get_meta("montree", true))
			KEY_I: _interface.visible = not _interface.visible
			KEY_1: _montrer_l_etape(1)
			KEY_2: _montrer_l_etape(2)
			KEY_3: _montrer_l_etape(3)
			KEY_4: _montrer_l_etape(4)
			KEY_5: _montrer_l_etape(5)
			KEY_6: _montrer_l_etape(6)
			KEY_ESCAPE: get_tree().quit()


func _regler_la_brume(epaisse: bool) -> void:
	_brume.visible = epaisse
	_silhouettes.visible = epaisse


func _regler_la_lumiere(allumee: bool) -> void:
	_lumieres.visible = allumee
	_halos.visible = allumee


func _regler_les_routes(pavees: bool) -> void:
	_routes_pavees = pavees
	queue_redraw()


func _regler_les_ames(montrees: bool) -> void:
	for s in _noeud_des_ames:
		s.set_meta("montree", montrees)
		s.modulate.a = 1.0 if montrees else 0.0


# ─── Captures automatiques ───

func _attendre(images: int) -> void:
	for i in images:
		await get_tree().process_frame


func _vue(case_x: float, case_y: float, zoom: float) -> void:
	_camera.position = _centre_de(case_x, case_y)
	_camera.zoom = Vector2(zoom, zoom)


func _capturer(dossier: String, nom: String) -> void:
	await _attendre(12)
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(dossier.path_join(nom + ".png"))
	print("Capture : ", nom)


func _faire_les_captures(dossier: String) -> void:
	DirAccess.make_dir_recursive_absolute(dossier)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	await _attendre(40)
	_interface.visible = false
	_vue(19, 17, 0.36)
	await _capturer(dossier, "01_vue_large")
	# Mesure de la charge sur la vue la plus lourde (toute la carte à l'écran).
	var debut := Time.get_ticks_usec()
	await _attendre(200)
	var par_image := (Time.get_ticks_usec() - debut) / 200.0 / 1000.0
	print("MESURE | vue large | %.2f ms par image | %d appels de dessin | %d objets dessinés | %d noeuds" % [par_image,
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	_vue(18, 17, 0.72)
	await _capturer(dossier, "02_vue_moyenne")
	_interface.visible = true
	await _capturer(dossier, "03_vue_moyenne_avec_interface")
	_interface.visible = false
	_vue(17, 18.5, 1.7)
	await _capturer(dossier, "04_vue_rapprochee")
	_vue(27.5, 8.5, 1.15)
	await _capturer(dossier, "05_quartier_mal_desservi")
	_vue(18, 17, 0.72)
	_regler_la_brume(false)
	await _capturer(dossier, "06_sans_brume")
	_regler_la_lumiere(false)
	await _capturer(dossier, "07_sans_brume_ni_lumiere")
	_regler_les_routes(false)
	await _capturer(dossier, "08_sans_brume_ni_lumiere_routes_de_sable")
	_regler_les_routes(true)
	_regler_la_lumiere(true)
	_regler_la_brume(true)
	_changer_la_variete()
	await _capturer(dossier, "09_un_seul_dessin_de_palais")
	_changer_la_variete()
	_vue(15.4, 13.4, 1.05)
	for etape: int in [1, 2, 3, 4, 5, 6]:
		_montrer_l_etape(etape)
		await _attendre(40)
		await _capturer(dossier, "1%d_colosse_etape_%d" % [etape - 1, etape])
	get_tree().quit()
