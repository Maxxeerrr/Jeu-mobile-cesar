extends Node2D
## Prototype v2, ISOLÉ du jeu : les essais de l'étape 0 (charte de la direction « Estampe royale »).
## Aucune règle, aucune simulation, aucun fichier du jeu : tout est écrit ici, à la main.
##
## Un essai par lancement :
##   Godot --path . --resolution 1920x1080 -- --essai <nom> --sortie <dossier>
## Essais : planche (E1) · ville (E2 + test des 5 secondes) · etats (E2) · silhouettes (E3)
##          ordre (E4) · colosse (E5) · reduction (E6) · interface (E7)
## Sans argument : la ville, qu'on parcourt à la molette et au clic droit.

const L: float = 128.0
const H: float = 64.0
const N: int = 36
## Règle du jeu : 65 % de la largeur d'une image préparée = 85 % de la largeur du losange.
const ECH_IMAGE: float = L * 0.85 / 0.65 / 512.0
const RANG: Dictionary = {"abri": 0.60, "tombe": 0.72, "caveau": 0.84, "mausolee": 0.95, "palais": 1.0}
const IMAGES_DES_RANGS: Dictionary = {
	"abri": ["bat_abri_de_brume", "jeu_tente"],
	"tombe": ["bat_tombe_maison", "jeu_maison"],
	"caveau": ["bat_caveau", "jeu_villa"],
	"mausolee": ["bat_mausolee", "jeu_domus"],
	"palais": ["bat_palais_fleches", "bat_palais_columbarium", "bat_palais_reliquaire", "bat_palais_degres"],
}
## Les images non préparées (grandes, avec marges) : on les ajuste à l'empreinte d'après leur partie visible.
const AJUSTEES: Array[String] = ["bat_abri_de_brume", "bat_sanctuaire_2x2", "bat_grand_sanctuaire_3x3", "colosse_6"]
## Mission corrective : échelles et étirements par rang (affichage seulement). Valeurs de l'étape 0 (« avant ») et nouvelles (« après »).
const RANG_AVANT: Dictionary = {"abri": 0.60, "tombe": 0.72, "caveau": 0.84, "mausolee": 0.95, "palais": 1.0}
const RANG_APRES: Dictionary = {"abri": 0.60, "tombe": 0.66, "caveau": 0.84, "mausolee": 1.0, "palais": 1.0}
const ETIRE_APRES: Dictionary = {"tombe": 0.85, "caveau": 1.0, "mausolee": 1.3}
const COLOSSE_COUPES: Array[int] = [480, 420, 345, 275, 232, 150]
const NOMS_SERVICES: Array[String] = ["oubli", "offrandes", "souvenir", "veillées", "purification", "registres"]
const TYPES: Array[String] = ["eau", "nourriture", "religion", "divertissement", "hygiene", "education"]

## Services de la ville d'essai : [type, image, x, y, largeur, hauteur, rayon].
const SERVICES: Array = [
	["eau", "jeu_puits", 16, 3, 1, 1, 3], ["eau", "jeu_puits", 28, 22, 1, 1, 3], ["eau", "jeu_puits", 21, 16, 1, 1, 3],
	["eau", "jeu_puits", 9, 32, 1, 1, 3],
	["nourriture", "jeu_marche", 22, 14, 1, 1, 5], ["nourriture", "jeu_marche", 15, 22, 1, 1, 5], ["nourriture", "jeu_marche", 32, 10, 1, 1, 5],
	["religion", "bat_sanctuaire_2x2", 26, 14, 2, 2, 5], ["religion", "bat_sanctuaire_2x2", 8, 26, 2, 2, 5],
	["religion", "bat_grand_sanctuaire_3x3", 20, 8, 3, 3, 8],
	["divertissement", "jeu_theatre", 27, 20, 1, 1, 6], ["divertissement", "jeu_theatre", 16, 9, 1, 1, 6],
	["hygiene", "bat_bains", 21, 20, 1, 1, 4], ["hygiene", "bat_bains", 33, 28, 1, 1, 4],
	["education", "jeu_ecole", 14, 10, 1, 1, 4], ["education", "jeu_ecole", 26, 8, 1, 1, 4], ["education", "jeu_ecole", 22, 32, 1, 1, 4],
]
var colosse_cases := Rect2i(14, 14, 3, 3)

const GRADE := """
shader_type canvas_item;
uniform vec3 teinte = vec3(1.0);
uniform float desat = 0.0;
uniform float clair = 1.0;
uniform float fen = 1.0;
void fragment() {
	vec4 c = COLOR;
	// Les fenêtres ambre (orange saturé et clair, ni doré pâle ni turquoise) : on règle leur lumière à part.
	float mx = max(c.r, max(c.g, c.b));
	float mn = min(c.r, min(c.g, c.b));
	float sat = (mx - mn) / max(mx, 0.001);
	float gr = c.g / max(c.r, 0.001);
	float br = c.b / max(c.r, 0.001);
	float amb = smoothstep(0.42, 0.58, sat) * smoothstep(0.35, 0.55, mx) * smoothstep(0.30, 0.45, gr)
		* (1.0 - smoothstep(0.80, 0.95, gr)) * (1.0 - smoothstep(0.45, 0.65, br));
	float g = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	c.rgb = mix(c.rgb, vec3(g), desat) * teinte * clair;
	c.rgb = mix(c.rgb, c.rgb * 0.10, amb * (1.0 - min(fen, 1.0)));
	c.rgb += amb * max(fen - 1.0, 0.0) * vec3(0.30, 0.17, 0.03);
	COLOR = c;
}
"""

const BRUME := """
shader_type canvas_item;
uniform sampler2D masque : filter_linear, repeat_disable;
uniform sampler2D nuages : filter_linear, repeat_enable;
uniform vec2 origine;
uniform float cases = 36.0;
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
	// Hachures de gravure parallèles aux axes de la grille (et non des vagues) : un sens, puis deux quand la brume épaissit.
	float t1 = (monde.y - monde.x * 0.5) / 30.0;
	float t2 = (monde.y + monde.x * 0.5) / 20.0;
	float l1 = step(1.0 - brume * 0.34, fract(t1 + floor(n * 4.0) * 0.17));
	float l2 = 0.0;
	float traits = max(l1, l2) * smoothstep(0.30, 0.55, n + brume * 0.25) * smoothstep(0.34, 0.80, zoom);
	vec3 fond = mix(vec3(0.050, 0.095, 0.105), vec3(0.16, 0.30, 0.30), n);
	vec3 couleur = mix(fond, vec3(0.02, 0.04, 0.045), traits * 0.70);
	COLOR = vec4(couleur, brume * force * (0.62 + 0.30 * n));
}
"""

var mode: String = ""
var sortie: String = ""
var _tex: Dictionary = {}
var _tex_sans_mips: Dictionary = {}
var _util: Dictionary = {}
var _mat: Dictionary = {}
var _camera: Camera2D
var _objets: Node2D
var _halos: Node2D
var _lampes: Node2D
var _sol: Node2D
var _brume: ColorRect
var _items: Array[Dictionary] = []
var _rond: GradientTexture2D
var _additif: CanvasItemMaterial
var _serif: SystemFont
var _sans: SystemFont
var _glisse: bool = false
var _route: Dictionary = {}
var _etat: Dictionary = {}
var _routes_pavees: bool = true
## Options de la ligne de commande : --ancien (états de lumière et rangs de l'étape 0), --plaza N, --cap N, --seul-colosse, --sans-loin.
var ancien: bool = false
var plaza: int = 2
var cap: int = 5
var seul_colosse: bool = false
var lod_actif: bool = true
var nom_sortie: String = "V"
var prop_a: bool = false
var vues: String = ""
const IMAGES_A: Dictionary = {
	"abri": ["bat_abri_de_brume", "jeu_tente"],
	"tombe": ["bat_tombe_maison", "jeu_maison"],
	"caveau": ["bat_caveau", "jeu_villa"],
	"mausolee": ["bat_palais_degres", "bat_palais_reliquaire", "bat_mausolee"],
	"palais": ["bat_tour_columbarium4", "bat_tour_fleches2", "jeu_tour_palais2"],
}
const PALAIS_SANS_ETAGES: Array = ["bat_palais_columbarium", "bat_palais_fleches", "jeu_palais"]
const RANG_A: Dictionary = {"abri": 0.60, "tombe": 0.66, "caveau": 0.80, "mausolee": 1.0, "palais": 1.0}
var _tex_loin: Dictionary = {}
var _loin_affiche: bool = false


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("0b1416"))
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var args := OS.get_cmdline_user_args()
	var i := args.find("--essai")
	if i >= 0 and i + 1 < args.size():
		mode = args[i + 1]
	ancien = args.has("--ancien")
	seul_colosse = args.has("--seul-colosse")
	lod_actif = not args.has("--sans-loin")
	i = args.find("--colosse")
	if i >= 0 and i + 1 < args.size():
		var xy := args[i + 1].split(",")
		colosse_cases = Rect2i(int(xy[0]), int(xy[1]), 3, 3)
	prop_a = args.has("--propA")
	i = args.find("--vues")
	if i >= 0 and i + 1 < args.size():
		vues = args[i + 1]
	i = args.find("--nom")
	if i >= 0 and i + 1 < args.size():
		nom_sortie = args[i + 1]
	i = args.find("--plaza")
	if i >= 0 and i + 1 < args.size():
		plaza = int(args[i + 1])
	i = args.find("--cap")
	if i >= 0 and i + 1 < args.size():
		cap = int(args[i + 1])
	i = args.find("--sortie")
	if i >= 0 and i + 1 < args.size():
		sortie = args[i + 1]
		DirAccess.make_dir_recursive_absolute(sortie)
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	_charger()
	_outils()
	_camera = Camera2D.new()
	add_child(_camera)
	_camera.make_current()
	match mode:
		"planche": await _essai_planche()
		"etats": await _essai_etats()
		"rangs": await _essai_rangs()
		"visibilite": await _essai_visibilite()
		"vues": await _essai_vues()
		"silhouettes": await _essai_silhouettes()
		"ordre": await _essai_ordre()
		"colosse": await _essai_colosse()
		"reduction": await _essai_reduction()
		"interface": await _essai_interface()
		_: await _essai_ville()


# ─── Préparation ───

func _charger() -> void:
	var dossier := ProjectSettings.globalize_path("res://images")
	for fichier in DirAccess.get_files_at(dossier):
		if not fichier.ends_with(".png"):
			continue
		var image := Image.load_from_file(dossier.path_join(fichier))
		if image == null:
			continue
		var nom := fichier.get_basename()
		_util[nom] = Rect2(image.get_used_rect())
		_tex_sans_mips[nom] = ImageTexture.create_from_image(image)
		var avec := image.duplicate() as Image
		avec.generate_mipmaps()
		_tex[nom] = ImageTexture.create_from_image(avec)
		if nom.begins_with("bat_") or nom.begins_with("jeu_") or nom.begins_with("colosse"):
			var loin := image.duplicate() as Image
			loin.resize(maxi(loin.get_width() / 4, 1), maxi(loin.get_height() / 4, 1), Image.INTERPOLATE_LANCZOS)
			loin.generate_mipmaps()
			_tex_loin[nom] = ImageTexture.create_from_image(loin)


func _outils() -> void:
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
	_serif = SystemFont.new()
	_serif.font_names = PackedStringArray(["Georgia", "Palatino Linotype", "Cambria", "Times New Roman", "serif"])
	_sans = SystemFont.new()
	_sans.font_names = PackedStringArray(["Segoe UI", "Arial", "sans-serif"])
	var shader := Shader.new()
	shader.code = GRADE
	# Les états de la lumière d'une habitation et les réglages d'essai (teinte, désaturation, clarté).
	var reglages := {
		"orig": [Vector3(1, 1, 1), 0.0, 1.0, 1.0],
		"froid": [Vector3(0.80, 0.90, 0.92), 0.0, 1.0, 1.0],
		"froid_desat": [Vector3(0.80, 0.90, 0.92), 0.15, 1.0, 1.0],
		"fort": [Vector3(0.62, 0.76, 0.78), 0.28, 0.88, 1.0],
		# Anciennes images (crème) : étalonnage fort + état. Nouvelles images (déjà froides) : presque brutes.
		# Mission corrective : clarté, désaturation ET lumière des fenêtres (fen) par état, pour une lecture en niveaux de gris.
		"v_eteinte": [Vector3(0.40, 0.52, 0.66), 0.35, 0.34, 0.0],
		"v_froide": [Vector3(0.52, 0.66, 0.80), 0.30, 0.64, 0.25],
		"v_tiede": [Vector3(0.64, 0.78, 0.80), 0.28, 0.92, 0.80],
		"v_allumee": [Vector3(0.78, 0.84, 0.80), 0.20, 1.22, 1.40],
		"n_eteinte": [Vector3(0.62, 0.74, 0.92), 0.20, 0.40, 0.0],
		"n_froide": [Vector3(0.80, 0.90, 1.00), 0.10, 0.70, 0.25],
		"n_tiede": [Vector3(1.0, 1.0, 1.0), 0.0, 1.0, 0.80],
		"n_allumee": [Vector3(1.06, 1.04, 0.98), 0.0, 1.22, 1.40],
		# Étape 0 (« avant ») : sans lumière des fenêtres.
		"ov_eteinte": [Vector3(0.40, 0.52, 0.66), 0.35, 0.65, 1.0],
		"ov_froide": [Vector3(0.50, 0.64, 0.78), 0.30, 0.78, 1.0],
		"ov_tiede": [Vector3(0.64, 0.78, 0.80), 0.28, 0.95, 1.0],
		"ov_allumee": [Vector3(0.70, 0.80, 0.78), 0.25, 1.0, 1.0],
		"on_eteinte": [Vector3(0.62, 0.74, 0.92), 0.20, 0.75, 1.0],
		"on_froide": [Vector3(0.80, 0.90, 1.00), 0.10, 0.88, 1.0],
		"on_tiede": [Vector3(1.0, 1.0, 1.0), 0.0, 1.0, 1.0],
		"on_allumee": [Vector3(1.08, 1.04, 0.96), 0.0, 1.05, 1.0],
		"noir": [Vector3(0.0, 0.0, 0.0), 1.0, 1.0, 1.0],
		"magenta": [Vector3(1.0, 0.0, 1.0), 1.0, 1.0, 1.0],
	}
	for nom: String in reglages:
		var m := ShaderMaterial.new()
		m.shader = shader
		m.set_shader_parameter("teinte", reglages[nom][0])
		m.set_shader_parameter("desat", reglages[nom][1])
		m.set_shader_parameter("clair", reglages[nom][2])
		m.set_shader_parameter("fen", reglages[nom][3])
		_mat[nom] = m


func _h(x: int, y: int, k: int) -> int:
	return absi((x * 73856093) ^ (y * 19349663) ^ (k * 83492791)) % 1000


func _centre(tx: float, ty: float) -> Vector2:
	return Vector2((tx - ty) * L / 2.0, (tx + ty) * H / 2.0)


## Un sprite debout sur une empreinte de w × h cases dont le coin du fond est (x0, y0).
## Son pied touche la pointe basse de l'empreinte.
func _poser(nom: String, x0: int, y0: int, w: int, h: int, facteur: float = 1.0, grade: String = "tiede",
		hauteur_libre: float = 1.0, parent: Node2D = null, etire_y: float = 1.0) -> Sprite2D:
	var s := Sprite2D.new()
	var texture: Texture2D = _tex[nom]
	s.texture = texture
	s.centered = false
	var pied := _centre(x0 + w - 1, y0 + h - 1) + Vector2(0, H / 2.0)
	var u: Rect2 = _util[nom]
	var echelle: float
	if nom in AJUSTEES:
		var cible := (w + h) * L / 2.0 * (0.92 if w + h > 2 else 0.85 * facteur)
		echelle = cible / u.size.x
		s.offset = Vector2(-(u.position.x + u.size.x / 2.0), -u.end.y)
	else:
		echelle = ECH_IMAGE * (2.0 if texture.get_width() == 256 else 1.0) * facteur * hauteur_libre
		s.offset = Vector2(-texture.get_width() / 2.0, -texture.get_height())
	s.scale = Vector2(echelle, echelle * etire_y)
	s.position = pied
	s.set_meta("echelle0", s.scale)
	s.set_meta("offset0", s.offset)
	s.set_meta("nom", nom)
	s.material = _mat[_cle_du_grade(nom, grade)]
	s.set_meta("empreinte", Rect2i(x0, y0, w, h))
	(parent if parent != null else _objets).add_child(s)
	_items.append({"sprite": s, "x0": x0, "y0": y0, "w": w, "h": h})
	return s


## Les états de lumière (eteinte, froide, tiede, allumee) s'appliquent à l'étalonnage de l'image : fort pour les anciennes
## (crème), léger pour les nouvelles (déjà gris-vert).
func _cle_du_grade(nom: String, grade: String) -> String:
	if grade in ["eteinte", "froide", "tiede", "allumee"]:
		return ("o" if ancien else "") + ("n_" if nom in AJUSTEES else "v_") + grade
	return grade


func _halo(parent: Node2D, ou: Vector2, couleur: Color, rayon_cases: float, alpha: float) -> void:
	var s := Sprite2D.new()
	s.texture = _rond
	s.material = _additif
	s.modulate = Color(couleur, alpha)
	s.position = ou
	s.scale = Vector2(rayon_cases * L / 128.0, rayon_cases * L / 256.0)
	parent.add_child(s)


# ─── Tri d'affichage ───

## a est-il devant b ? Vrai si a est entièrement « en avant » de b sur x ou sur y, sans que b le soit sur l'autre axe.
func _devant(a: Dictionary, b: Dictionary) -> bool:
	var avant: bool = a["x0"] >= b["x0"] + b["w"] or a["y0"] >= b["y0"] + b["h"]
	var arriere: bool = b["x0"] >= a["x0"] + a["w"] or b["y0"] >= a["y0"] + a["h"]
	return avant and not arriere


## Range les sprites. naif : par diagonale du coin avant (comme le jeu aujourd'hui) ; sinon tri local.
func _trier(correct: bool) -> void:
	var ordre: Array[int] = []
	for k in _items.size():
		ordre.append(k)
	ordre.sort_custom(func(p: int, q: int) -> bool:
		var cp: int = _items[p]["x0"] + _items[p]["w"] + _items[p]["y0"] + _items[p]["h"]
		var cq: int = _items[q]["x0"] + _items[q]["w"] + _items[q]["y0"] + _items[q]["h"]
		return cp < cq if cp != cq else _items[p]["x0"] < _items[q]["x0"])
	if correct:
		var par_case := {}
		for k in _items.size():
			par_case[Vector2i(_items[k]["x0"], _items[k]["y0"])] = k
		var avant_de: Array = []
		avant_de.resize(_items.size())
		for k in _items.size():
			var liste: Array[int] = []
			for dy in range(-5, 6):
				for dx in range(-5, 6):
					var cle := Vector2i(_items[k]["x0"] + dx, _items[k]["y0"] + dy)
					if par_case.has(cle) and par_case[cle] != k and _devant(_items[k], _items[par_case[cle]]):
						liste.append(par_case[cle])
			avant_de[k] = liste
		var fait := {}
		var resultat: Array[int] = []
		for k in ordre:
			_visiter(k, avant_de, fait, resultat)
		ordre = resultat
	for rang in ordre.size():
		_objets.move_child(_items[ordre[rang]]["sprite"], rang)


func _visiter(k: int, avant_de: Array, fait: Dictionary, resultat: Array[int]) -> void:
	if fait.has(k):
		return
	fait[k] = true
	for j: int in avant_de[k]:
		_visiter(j, avant_de, fait, resultat)
	resultat.append(k)


# ─── Sol et scène de base ───

func _nouvelle_scene() -> void:
	_sol = Node2D.new()
	_sol.draw.connect(_dessiner_le_sol)
	add_child(_sol)
	_halos = Node2D.new()
	add_child(_halos)
	_objets = Node2D.new()
	add_child(_objets)
	_lampes = Node2D.new()
	add_child(_lampes)


func _dessiner_le_sol() -> void:
	var points := PackedVector2Array()
	var couleurs := PackedColorArray()
	var indices := PackedInt32Array()
	var joints := PackedVector2Array()
	_losange(points, couleurs, indices, _centre(N / 2.0, N / 2.0), N + 90.0, Color("141c1e"))
	for ty in N:
		for tx in N:
			var centre := _centre(tx, ty)
			var h := _h(tx, ty, 9)
			var couleur := Color("1c2a28").lerp(Color("22302e"), (h % 100) / 100.0)
			var cle := Vector2i(tx, ty)
			if _route.has(cle):
				couleur = (Color("3a4a46") if _routes_pavees else Color("7a6c58")).lerp(Color("2f3b38") if _routes_pavees else Color("6a5d4b"), (h % 100) / 100.0)
				if _routes_pavees:
					joints.append(centre + Vector2(-30, -3))
					joints.append(centre + Vector2(6, 15))
					joints.append(centre + Vector2(-4, -15))
					joints.append(centre + Vector2(30, 2))
			elif _etat.has(cle) or _occupee(cle):
				couleur = Color("1c2624")
			_losange(points, couleurs, indices, centre, 1.02, couleur)
	RenderingServer.canvas_item_add_triangle_array(_sol.get_canvas_item(), indices, points, couleurs)
	if not joints.is_empty():
		_sol.draw_multiline(joints, Color("1c2a28"), 1.5)


func _occupee(_cle: Vector2i) -> bool:
	return false


func _losange(points: PackedVector2Array, couleurs: PackedColorArray, indices: PackedInt32Array, centre: Vector2,
		taille: float, couleur: Color) -> void:
	var base := points.size()
	points.append(centre + Vector2(0, -H / 2.0 * taille))
	points.append(centre + Vector2(L / 2.0 * taille, 0))
	points.append(centre + Vector2(0, H / 2.0 * taille))
	points.append(centre + Vector2(-L / 2.0 * taille, 0))
	for k in 4:
		couleurs.append(couleur)
	for k: int in [0, 1, 2, 0, 2, 3]:
		indices.append(base + k)


func _vue(tx: float, ty: float, zoom: float) -> void:
	_camera.position = _centre(tx, ty)
	_camera.zoom = Vector2(zoom, zoom)


func _attendre(images: int) -> void:
	for k in images:
		await get_tree().process_frame


func _capturer(nom: String, region: Rect2i = Rect2i()) -> Image:
	await _attendre(12)
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	if region.size != Vector2i.ZERO:
		image = image.get_region(region)
	if sortie != "":
		image.save_png(sortie.path_join(nom + ".png"))
		print("Capture : ", nom)
	return image


func _fin() -> void:
	if sortie != "":
		get_tree().quit()


# ─── La ville d'essai (E2, E4, test des 5 secondes) ───

func _distance_au_rect(cx: int, cy: int, r: Rect2i) -> int:
	var dx := maxi(maxi(r.position.x - cx, cx - (r.position.x + r.size.x - 1)), 0)
	var dy := maxi(maxi(r.position.y - cy, cy - (r.position.y + r.size.y - 1)), 0)
	return maxi(dx, dy)


func _construire_ville() -> void:
	_nouvelle_scene()
	var occupe := {}
	for sv: Array in SERVICES:
		for dy in sv[5]:
			for dx in sv[4]:
				occupe[Vector2i(sv[2] + dx, sv[3] + dy)] = true
	for dy in 3:
		for dx in 3:
			occupe[Vector2i(colosse_cases.position.x + dx, colosse_cases.position.y + dy)] = true
	for ty in N:
		for tx in N:
			if tx % 6 == 0 or ty % 6 == 0:
				_route[Vector2i(tx, ty)] = true
	# Les habitations : le rang baisse avec la distance au Colosse.
	var maisons: Dictionary = {}
	for ty in N:
		for tx in N:
			var cle := Vector2i(tx, ty)
			if _route.has(cle) or occupe.has(cle):
				continue
			# La place du Colosse : rien à moins de 2 cases de son socle.
			if plaza >= 0 and _distance_au_rect(tx, ty, colosse_cases) <= plaza:
				continue
			maisons[cle] = true
	# La couverture de chaque habitation : combien des six services lui parviennent.
	if seul_colosse:
		maisons.clear()
	for cle: Vector2i in maisons:
		var couverts := {}
		for sv: Array in SERVICES:
			if _distance_au_rect(cle.x, cle.y, Rect2i(sv[2], sv[3], sv[4], sv[5])) <= int(sv[6]):
				couverts[sv[0]] = true
		var n := couverts.size()
		var vide := cle.x < 12 and cle.y < 12 and _h(cle.x, cle.y, 3) < 300
		var etat := "froide" if n <= 1 else ("tiede" if n <= 3 else "allumee")
		_etat[cle] = "eteinte" if vide else etat
	for cle: Vector2i in maisons:
		var etat: String = _etat[cle]
		if etat == "eteinte":
			continue
		var d := Vector2(cle.x, cle.y).distance_to(Vector2(15.5, 15.5))
		var h := _h(cle.x, cle.y, 1)
		var rang := "abri"
		if d < 8.5:
			rang = "palais" if h < 720 else "mausolee"
		elif d < 13.0:
			rang = "mausolee" if h < 380 else ("palais" if h < 520 else "caveau")
		elif d < 18.0:
			rang = "caveau" if h < 450 else ("tombe" if h < 850 else "mausolee")
		else:
			rang = "tombe" if h < 480 else "abri"
		# Autour de la place, rien ne dépasse le Colosse : rang plafonné au mausolée sans tour haute.
		var autour_du_roi := cap >= 0 and _distance_au_rect(cle.x, cle.y, colosse_cases) <= cap
		if autour_du_roi and rang == "palais":
			rang = "mausolee"
		var images: Array = IMAGES_A[rang] if prop_a else IMAGES_DES_RANGS[rang]
		if prop_a and rang == "palais" and OS.get_cmdline_user_args().has("--sans-etages"):
			images = PALAIS_SANS_ETAGES
		var nom: String
		var libre := 1.0
		if rang == "palais":
			# Un palais dominant par quartier (bloc de 6 × 6), et des tours plus hautes que le plafond actuel.
			var quartier := ((cle.x / 6) * 3 + (cle.y / 6) * 5) % images.size()
			nom = images[quartier] if _h(cle.x, cle.y, 2) < 450 else images[_h(cle.x, cle.y, 4) % images.size()]
			if not prop_a and (nom == "bat_palais_fleches" or nom == "bat_palais_columbarium"):
				libre = 1.35
		elif prop_a:
			nom = images[_h(cle.x, cle.y, 6) % images.size()]
		else:
			nom = images[0] if _h(cle.x, cle.y, 6) < 650 else images[1]
		var echelles: Dictionary = RANG_A if prop_a else (RANG_AVANT if ancien else RANG_APRES)
		var etire: float = 1.0 if (ancien or (prop_a and rang != "tombe")) else float(ETIRE_APRES.get(rang, 1.0))
		var sp := _poser(nom, cle.x, cle.y, 1, 1, echelles[rang], etat, libre, null, etire)
		sp.set_meta("rang", rang)
	for sv: Array in SERVICES:
		if seul_colosse:
			break
		_poser(sv[1], sv[2], sv[3], sv[4], sv[5], 1.0, "tiede").set_meta("rang", "service")
	# Le Colosse, au centre : statue achevée (couronne comprise), halo d'or stable.
	var c := colosse_cases
	var colosse := _poser("colosse_6", c.position.x, c.position.y, 3, 3, 1.0, "orig")
	colosse.set_meta("rang", "colosse")
	colosse.material = _mat["magenta"] if OS.get_cmdline_user_args().has("--magenta") else null
	_trier(true)
	# Lumières : l'ambre pour la vie servie, le turquoise pour les services, l'or (stable) pour le Roi.
	for cle: Vector2i in _etat:
		if _etat[cle] == "allumee":
			_halo(_halos, _centre(cle.x, cle.y), Color("e89a3c"), 1.25, 0.15)
		elif _etat[cle] == "tiede" and not ancien:
			_halo(_halos, _centre(cle.x, cle.y), Color("e89a3c"), 1.0, 0.05)
	for sv: Array in SERVICES:
		var ou := _centre(sv[2] + (sv[4] - 1) / 2.0, sv[3] + (sv[5] - 1) / 2.0)
		_halo(_halos, ou, Color("3fcfc0"), 0.8 + 0.45 * sv[4], 0.13)
	_halo(_halos, _centre(15.0, 15.0), Color("e6b85c"), 4.5, 0.26)
	# Les lampes : seulement le long des chemins qui touchent une habitation habitée (décision D6).
	var lampe: Texture2D = _tex["lampe"]
	for cle: Vector2i in _route:
		if (cle.x + cle.y) % 3 != 0:
			continue
		var voisine_chaude := false
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var v := cle + d
			if _etat.has(v) and (_etat[v] == "tiede" or _etat[v] == "allumee"):
				voisine_chaude = true
		if not voisine_chaude:
			continue
		var s := Sprite2D.new()
		s.texture = lampe
		s.centered = false
		s.offset = Vector2(-lampe.get_width() / 2.0, -lampe.get_height())
		s.scale = Vector2(0.16, 0.16)
		s.position = _centre(cle.x, cle.y) + Vector2(18, 8)
		s.material = _mat["v_tiede"]
		_lampes.add_child(s)
		_halo(_halos, s.position + Vector2(0, -52), Color("e89a3c"), 0.7, 0.20)
	_poser_la_brume()
	_poser_le_monde()


func _poser_le_monde() -> void:
	# Quatre ruines et des cyprès hors de la ville, dans la brume.
	var ruines: Array = [["ruine_main", -4, 14, 0.55], ["ruine_couronne", 40, 22, 0.55], ["ruine_arche", 20, -5, 0.55],
		["ruine_escalier", 14, 41, 0.55]]
	for r: Array in ruines:
		var t: Texture2D = _tex[r[0]]
		var s := Sprite2D.new()
		s.texture = t
		s.centered = false
		s.offset = Vector2(-t.get_width() / 2.0, -t.get_height())
		s.scale = Vector2(r[3], r[3])
		s.position = _centre(r[1], r[2])
		s.material = _mat["v_froide"]
		_objets.add_child(s)
	var cypres: Texture2D = _tex["cypres"]
	for k in 60:
		var tx := -6 + _h(k, 1, 50) % (N + 12)
		var ty := -6 + _h(k, 2, 50) % (N + 12)
		if tx >= -1 and tx <= N and ty >= -1 and ty <= N:
			continue
		var s := Sprite2D.new()
		s.texture = cypres
		s.centered = false
		s.offset = Vector2(-cypres.get_width() / 2.0, -cypres.get_height())
		var e := 0.18 + (k % 4) * 0.03
		s.scale = Vector2(e, e)
		s.position = _centre(tx, ty)
		s.material = _mat["v_froide"]
		_objets.add_child(s)


func _poser_la_brume() -> void:
	var clarte := PackedFloat32Array()
	clarte.resize(N * N)
	for cle: Vector2i in _etat:
		var v := 0.0
		match _etat[cle]:
			"allumee": v = 1.0
			"tiede": v = 0.55
			"froide": v = 0.12
		clarte[cle.y * N + cle.x] = v
	for sv: Array in SERVICES:
		for dy in sv[5]:
			for dx in sv[4]:
				clarte[(sv[3] + dy) * N + sv[2] + dx] = 1.0
	for dy in 3:
		for dx in 3:
			clarte[(colosse_cases.position.y + dy) * N + colosse_cases.position.x + dx] = 1.0
	for cle: Vector2i in _route:
		var chaude := false
		for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
			var v := cle + d
			if _etat.has(v) and (_etat[v] == "tiede" or _etat[v] == "allumee"):
				chaude = true
		clarte[cle.y * N + cle.x] = 0.85 if chaude else 0.05
	for passe in 2:
		var suite := clarte.duplicate()
		for ty in N:
			for tx in N:
				var somme := 0.0
				for dy in [-1, 0, 1]:
					for dx in [-1, 0, 1]:
						somme += clarte[clampi(ty + dy, 0, N - 1) * N + clampi(tx + dx, 0, N - 1)]
				suite[ty * N + tx] = somme / 9.0
		clarte = suite
	var image := Image.create(N, N, false, Image.FORMAT_RGB8)
	for ty in N:
		for tx in N:
			var v := clarte[ty * N + tx] if (tx > 0 and ty > 0 and tx < N - 1 and ty < N - 1) else 0.0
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
	matiere.set_shader_parameter("cases", float(N))
	_brume.material = matiere
	add_child(_brume)


## Copies pré-réduites pour les vues lointaines (standard retenu après l'étape 0) : texture ¼, échelle ×4.
func _regler_loin(loin: bool) -> void:
	_loin_affiche = loin
	for it in _items:
		var sp: Sprite2D = it["sprite"]
		if not sp.has_meta("nom") or not _tex_loin.has(sp.get_meta("nom")):
			continue
		var nom: String = sp.get_meta("nom")
		sp.texture = _tex_loin[nom] if loin else _tex[nom]
		var e0: Vector2 = sp.get_meta("echelle0")
		var o0: Vector2 = sp.get_meta("offset0")
		sp.scale = e0 * (4.0 if loin else 1.0)
		sp.offset = o0 / (4.0 if loin else 1.0)


func _process(_delta: float) -> void:
	var veut_loin := lod_actif and _camera.zoom.x < 0.55
	if veut_loin != _loin_affiche:
		_regler_loin(veut_loin)
	if _brume != null:
		(_brume.material as ShaderMaterial).set_shader_parameter("zoom", _camera.zoom.x)
	if sortie == "":
		var pas := Vector2(Input.get_axis("ui_left", "ui_right"), Input.get_axis("ui_up", "ui_down"))
		_camera.position += pas * 900.0 * _delta / _camera.zoom.x


func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventMouseButton:
		var m := e as InputEventMouseButton
		if m.button_index == MOUSE_BUTTON_WHEEL_UP and m.pressed:
			_camera.zoom = (_camera.zoom * 1.15).clampf(0.2, 3.0)
		elif m.button_index == MOUSE_BUTTON_WHEEL_DOWN and m.pressed:
			_camera.zoom = (_camera.zoom / 1.15).clampf(0.2, 3.0)
		elif m.button_index == MOUSE_BUTTON_RIGHT or m.button_index == MOUSE_BUTTON_MIDDLE:
			_glisse = m.pressed
	elif e is InputEventMouseMotion and _glisse:
		_camera.position -= (e as InputEventMouseMotion).relative / _camera.zoom.x
	elif e is InputEventKey and e.pressed and not e.echo:
		match (e as InputEventKey).keycode:
			KEY_B:
				if _brume != null:
					_brume.visible = not _brume.visible
			KEY_L:
				if _halos != null:
					_halos.visible = not _halos.visible
			KEY_ESCAPE:
				get_tree().quit()


## Exporte chaque objet dessiné, dans l'ordre de dessin, pour mesurer l'occlusion hors du moteur.
func _exporter() -> void:
	for k in _objets.get_child_count():
		var sp := _objets.get_child(k) as Sprite2D
		if sp == null or not sp.has_meta("nom") or not sp.has_meta("empreinte"):
			continue
		var e: Rect2i = sp.get_meta("empreinte")
		print("OBJ|%d|%s|%s|%.3f|%.3f|%.5f|%.5f|%.2f|%.2f|%d|%d|%d|%d|%d|%d" % [k, sp.get_meta("nom"), sp.get_meta("rang") if sp.has_meta("rang") else "?",
			sp.position.x, sp.position.y, sp.scale.x, sp.scale.y, sp.offset.x, sp.offset.y, sp.texture.get_width(), sp.texture.get_height(), e.position.x, e.position.y, e.size.x, e.size.y])


func _essai_vues() -> void:
	_construire_ville()
	if OS.get_cmdline_user_args().has("--sans-brume"):
		_brume.visible = false
		_halos.visible = false
	if OS.get_cmdline_user_args().has("--export"):
		_exporter()
	var liste := vues.split(";")
	if sortie != "":
		await _attendre(30)
		for k in liste.size():
			var v := liste[k].split(",")
			_vue(float(v[0]), float(v[1]), float(v[2]))
			await _capturer("%s_%d" % [nom_sortie, k])
	_fin()


func _essai_visibilite() -> void:
	_construire_ville()
	if OS.get_cmdline_user_args().has("--sans-brume"):
		_brume.visible = false
		_halos.visible = false
	_vue(18, 18, 0.38)
	if sortie != "":
		await _attendre(30)
		await _capturer(nom_sortie + "_large")
		_vue(16, 16, 0.75)
		await _capturer(nom_sortie + "_moyenne")
		_vue(16, 18, 1.2)
		await _capturer(nom_sortie + "_proche")
		_mesurer_les_masques()
	_fin()


## Combien d'habitations (dessinées avant le Colosse) sont recouvertes par lui, à 30 % ou plus de leur surface visible.
func _mesurer_les_masques() -> void:
	var colosse: Sprite2D = null
	var ordre_colosse := -1
	for k in _objets.get_child_count():
		var sp := _objets.get_child(k) as Sprite2D
		if sp != null and sp.has_meta("nom") and sp.get_meta("nom") == "colosse_6":
			colosse = sp
			ordre_colosse = k
	if colosse == null:
		return
	var rc := _rect_utile(colosse)
	var n := 0
	var total := 0
	var partielles := 0
	for k in ordre_colosse:
		var sp := _objets.get_child(k) as Sprite2D
		if sp == null or not sp.has_meta("nom"):
			continue
		var nom: String = sp.get_meta("nom")
		if not (nom.begins_with("bat_t") or nom.begins_with("bat_c") or nom.begins_with("bat_m") or nom.begins_with("bat_p") or nom.begins_with("jeu_maison") or nom.begins_with("jeu_villa") or nom.begins_with("jeu_domus") or nom.begins_with("jeu_tente") or nom.begins_with("bat_a")):
			continue
		total += 1
		var r := _rect_utile(sp)
		var inter := r.intersection(rc)
		if inter.get_area() > 0.0:
			partielles += 1
			if inter.get_area() >= 0.30 * r.get_area():
				n += 1
	print("MESURE | Colosse en %s | habitations cachées à 30 %% ou plus derrière lui : %d | touchées en partie : %d | sur %d dessinées avant lui" % [colosse_cases, n, partielles, total])


func _rect_utile(sp: Sprite2D) -> Rect2:
	var u: Rect2 = _util[sp.get_meta("nom")]
	var haut := sp.position + Vector2(sp.offset.x + u.position.x, sp.offset.y + u.position.y) * sp.scale
	return Rect2(haut, u.size * sp.scale)


func _essai_ville() -> void:
	_construire_ville()
	_vue(18, 18, 0.38)
	if sortie == "":
		return
	await _attendre(40)
	# AUDIT DE LA CLE : mêmes comptes que l'ancienne méthode (repère logique 1920 x 1080 codé en dur, cases 240 x 270)
	# puis nouveaux comptes dans les VRAIS pixels de l'image capturée (grille 8 x 4 sur l'image).
	var vis := get_viewport().get_visible_rect().size
	await _attendre(5)
	var img_taille := Vector2(get_viewport().get_texture().get_image().get_size())
	print("VUE | zone logique visible %s | image capturée %s" % [vis, img_taille])
	var ech := img_taille / vis
	var anc := {}
	var nouv := {}
	for cle: Vector2i in _etat:
		var pl := (_centre(cle.x, cle.y) - _camera.position) * _camera.zoom.x
		var p_anc := pl + Vector2(960, 540)
		var p_img := (pl + vis / 2.0) * ech
		print("MAISON|%d|%d|%s|%.1f|%.1f" % [cle.x, cle.y, _etat[cle], p_img.x, p_img.y])
		var k1 := "%d,%d" % [int(floor(p_anc.x / 240.0)), int(floor(p_anc.y / 270.0))]
		var k2 := "%d,%d" % [int(floor(p_img.x / (img_taille.x / 8.0))), int(floor(p_img.y / (img_taille.y / 4.0)))]
		for paire in [[anc, k1], [nouv, k2]]:
			var d: Dictionary = paire[0]
			var k: String = paire[1]
			if not d.has(k):
				d[k] = {"allumee": 0, "tiede": 0, "froide": 0, "eteinte": 0}
			d[k][_etat[cle]] += 1
	for k: String in anc:
		print("CLE_ANCIENNE|%s|%s" % [k, JSON.stringify(anc[k])])
	for k: String in nouv:
		print("CLE_NOUVELLE|%s|%s" % [k, JSON.stringify(nouv[k])])
	await _capturer("01_vue_large")
	var debut := Time.get_ticks_usec()
	await _attendre(200)
	var par_image := (Time.get_ticks_usec() - debut) / 200.0 / 1000.0
	print("MESURE | vue large | %.2f ms par image | %d appels de dessin | %d noeuds" % [par_image,
		Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Performance.get_monitor(Performance.OBJECT_NODE_COUNT)])
	_vue(16, 16, 0.75)
	await _capturer("02_vue_moyenne")
	debut = Time.get_ticks_usec()
	await _attendre(200)
	print("MESURE | vue moyenne | %.2f ms par image" % ((Time.get_ticks_usec() - debut) / 200.0 / 1000.0))
	_vue(21, 11, 1.5)
	await _capturer("03_vue_proche")
	_vue(7, 8, 0.95)
	await _capturer("04_quartier_froid")
	_vue(24, 18, 0.95)
	await _capturer("05_quartier_servi")
	_vue(16, 16, 0.75)
	_brume.visible = false
	await _capturer("06_sans_brume")
	_halos.visible = false
	await _capturer("07_sans_brume_ni_lumiere")
	_brume.visible = true
	_halos.visible = true
	_routes_pavees = false
	_sol.queue_redraw()
	await _capturer("08_routes_de_sable")
	_fin()


# ─── E1 : l'étalonnage froid ───

func _essai_planche() -> void:
	_nouvelle_scene()
	var noms: Array[String] = ["bat_tombe_maison", "bat_caveau", "bat_mausolee", "bat_palais_fleches", "bat_palais_columbarium",
		"bat_palais_reliquaire", "bat_palais_degres", "bat_bains", "bat_jardin", "bat_abri_de_brume", "bat_sanctuaire_2x2",
		"bat_grand_sanctuaire_3x3"]
	_sol.visible = false
	var grades: Array[String] = ["orig", "froid", "froid_desat", "fort"]
	for r in 4:
		for k in noms.size():
			var nom := noms[k]
			var t: Texture2D = _tex[nom]
			var u: Rect2 = _util[nom]
			var s := Sprite2D.new()
			s.texture = t
			s.centered = false
			var e := 150.0 / maxf(u.size.x, u.size.y * 0.62)
			s.offset = Vector2(-(u.position.x + u.size.x / 2.0), -u.end.y)
			s.scale = Vector2(e, e)
			s.position = Vector2(k * 170.0, 300.0 + r * 280.0)
			s.material = _mat[grades[r]]
			add_child(s)
	_camera.position = Vector2(5.5 * 170.0, 560.0)
	_camera.zoom = Vector2(0.85, 0.85)
	if sortie != "":
		await _capturer("E1_etalonnage_froid")
	_fin()


# ─── E2 : les quatre états de lumière ───

func _essai_etats() -> void:
	_nouvelle_scene()
	var etats: Array[String] = ["eteinte", "froide", "tiede", "allumee"]
	for k in 4:
		var x := 4 + k * 4
		for dy in range(0, 12):
			_route[Vector2i(x - 2, dy)] = true
	for dx in range(0, 20):
		_route[Vector2i(dx, 6)] = true
	var lampe: Texture2D = _tex["lampe"]
	for k in 4:
		var x := 4 + k * 4
		for y in [3, 4, 8, 9]:
			var e := etats[k]
			_etat[Vector2i(x, y)] = e
			_poser("bat_mausolee", x, y, 1, 1, 0.95, e)
			if e == "allumee":
				_halo(_halos, _centre(x, y), Color("e89a3c"), 1.5, 0.30)
			elif e == "tiede" and not ancien:
				_halo(_halos, _centre(x, y), Color("e89a3c"), 1.2, 0.08)
		_etat[Vector2i(x, 5)] = etats[k]
		if etats[k] == "allumee" and not ancien:
			for y in [3, 8]:
				var l := Sprite2D.new()
				l.texture = lampe
				l.centered = false
				l.offset = Vector2(-lampe.get_width() / 2.0, -lampe.get_height())
				l.scale = Vector2(0.16, 0.16)
				l.position = _centre(x, y) + Vector2(34, 22)
				l.material = _mat["v_tiede"]
				_lampes.add_child(l)
				_halo(_halos, l.position + Vector2(0, -52), Color("e89a3c"), 0.7, 0.22)
	_trier(true)
	_vue(11, 6, 0.85)
	if sortie != "":
		var nom := "E2_quatre_etats_ancien" if ancien else "E2_quatre_etats"
		var image := await _capturer(nom)
		_mesurer_les_etats(image, "avec le sol", etats)
		# Seconde passe : sprites seuls sur fond uni (sans sol, sans halos), pour mesurer le bâtiment et rien d'autre.
		_sol.visible = false
		_halos.visible = false
		_lampes.visible = false
		var seuls := await _capturer(nom + "_sprites")
		_mesurer_les_etats(seuls, "bâtiment seul", etats)
	_fin()


func _mesurer_les_etats(image: Image, titre: String, etats: Array[String]) -> void:
	var lums: Array[float] = []
	var fond := Color("0b1416")
	for k in 4:
		var pied := _camera.get_screen_center_position()
		var p := (_centre(4 + k * 4, 4) + Vector2(0, H / 2.0) - pied) * _camera.zoom.x + Vector2(960, 540)
		var cr := image.get_region(Rect2i(int(p.x) - 70, int(p.y) - 190, 140, 190))
		var somme := 0.0
		var n := 0
		var clairs := 0
		for yy in cr.get_height():
			for xx in cr.get_width():
				var c := cr.get_pixel(xx, yy)
				if titre == "bâtiment seul" and absf(c.r - fond.r) + absf(c.g - fond.g) + absf(c.b - fond.b) < 0.03:
					continue
				var l := (0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b) * 255.0
				somme += l
				n += 1
				if l > 120.0:
					clairs += 1
		lums.append(somme / maxf(n, 1.0))
		print("MESURE | %s | %s | état %s | luminosité grise %.1f/255 | points clairs %.1f %% | pixels %d" % [
			"ancien" if ancien else "nouveau", titre, etats[k], somme / maxf(n, 1.0), 100.0 * clairs / maxf(n, 1.0), n])
	print("MESURE | %s | %s | écarts entre états voisins : %.1f, %.1f, %.1f | total éteinte à allumée : %.1f" % [
		"ancien" if ancien else "nouveau", titre, lums[1] - lums[0], lums[2] - lums[1], lums[3] - lums[2], lums[3] - lums[0]])


## Avant / après des rangs 2 à 4 (échelle du jeu) : une capture en couleur, une en silhouettes noires sur fond clair.
func _essai_rangs() -> void:
	_nouvelle_scene()
	_sol.visible = false
	var rangs: Array = [["abri", "bat_abri_de_brume"], ["tombe", "bat_tombe_maison"], ["caveau", "bat_caveau"], ["mausolee", "bat_mausolee"],
		["palais", "bat_palais_columbarium"]]
	for passe in 2:
		var noir := passe == 1
		for s0 in _objets.get_children():
			s0.queue_free()
		_items.clear()
		await _attendre(2)
		for ligne in 2:
			var apres := ligne == 1
			for k in rangs.size():
				var rang: String = rangs[k][0]
				var echelles: Dictionary = RANG_APRES if apres else RANG_AVANT
				var etire: float = float(ETIRE_APRES.get(rang, 1.0)) if apres else 1.0
				_poser(rangs[k][1], k + ligne * 6, -k + ligne * 6, 1, 1, echelles[rang], "noir" if noir else "tiede", 1.0, null, etire)
		RenderingServer.set_default_clear_color(Color("c9c9c9") if noir else Color("0b1416"))
		_camera.position = _centre(2.0 + 3.0, -2.0 + 3.0) + Vector2(0, -20)
		_camera.zoom = Vector2(1.0, 1.0)
		if sortie != "":
			await _capturer("R_rangs_silhouettes" if noir else "R_rangs_couleur")
	RenderingServer.set_default_clear_color(Color("0b1416"))
	_fin()


# ─── E3 : les silhouettes ───

func _essai_silhouettes() -> void:
	_nouvelle_scene()
	_sol.visible = false
	RenderingServer.set_default_clear_color(Color("c9c9c9"))
	var rangs: Array = [["bat_abri_de_brume", 0.60, 1.0], ["bat_tombe_maison", 0.72, 1.0], ["bat_caveau", 0.84, 1.0], ["bat_mausolee", 0.95, 1.0],
		["bat_palais_columbarium", 1.0, 1.0]]
	var rangs_libres: Array = [["bat_abri_de_brume", 0.60, 1.0], ["bat_tombe_maison", 0.72, 1.0], ["bat_caveau", 0.84, 1.0], ["bat_mausolee", 0.95, 1.35],
		["bat_palais_columbarium", 1.0, 1.35]]
	for ligne in 2:
		var liste: Array = rangs if ligne == 0 else rangs_libres
		for k in liste.size():
			_poser(liste[k][0], k * 2, ligne * 3, 1, 1, liste[k][1], "noir", liste[k][2])
	# Les catégories de services : vivres, santé, culture, sécurité, et les deux grands.
	var services: Array = [["jeu_marche", 1, 1], ["bat_bains", 1, 1], ["bat_sanctuaire_2x2", 2, 2], ["jeu_vigiles", 1, 1],
		["bat_grand_sanctuaire_3x3", 3, 3]]
	var x := 0
	for sv: Array in services:
		_poser(sv[0], x, 6, sv[1], sv[2], 1.0, "noir")
		x += sv[1] + 2
	_trier(true)
	_camera.position = _centre(5.0, 4.0)
	_camera.zoom = Vector2(1.0, 1.0)
	if sortie != "":
		await _capturer("E3_silhouettes_x1")
		_camera.zoom = Vector2(0.4, 0.4)
		# Même scène à l'échelle « vignette » : cinq rangs dans environ 220 pixels de large.
		var image := await _capturer("E3_silhouettes_vue_large")
		image.get_region(Rect2i(Rect2i(960 - 330, 540 - 330, 660, 660))).save_png(sortie.path_join("E3_silhouettes_220px.png"))
	RenderingServer.set_default_clear_color(Color("0b1416"))
	_fin()


# ─── E4 : le tri d'affichage ───

func _essai_ordre() -> void:
	_nouvelle_scene()
	for k in range(0, 24):
		_route[Vector2i(k, 0)] = true
		_route[Vector2i(0, k)] = true
	# Le 2 × 2 : cas sûr avec le tri par diagonale. Le 3 × 3 : des maisons hautes juste devant lui, sur x et sur y.
	_poser("bat_sanctuaire_2x2", 4, 4, 2, 2, 1.0, "tiede")
	_poser("bat_mausolee", 6, 4, 1, 1, 0.95, "allumee", 1.35)
	_poser("bat_mausolee", 4, 6, 1, 1, 0.95, "allumee", 1.35)
	_poser("bat_grand_sanctuaire_3x3", 10, 4, 3, 3, 1.0, "tiede")
	_poser("bat_palais_fleches", 13, 4, 1, 1, 1.0, "allumee", 1.35)
	_poser("bat_palais_columbarium", 13, 5, 1, 1, 1.0, "allumee", 1.9)
	_poser("bat_palais_degres", 10, 7, 1, 1, 1.0, "allumee", 1.35)
	_poser("bat_palais_fleches", 11, 7, 1, 1, 1.0, "allumee", 1.9)
	_vue(10, 7, 1.0)
	_trier(false)
	var mal_naif := _mal_rangees()
	if sortie != "":
		await _capturer("E4_tri_par_diagonale")
	_trier(true)
	var mal_local := _mal_rangees()
	if sortie != "":
		await _capturer("E4_tri_local")
	print("MESURE | objets : %d | paires dont l'ordre est imposé : %d | mal rangées par la diagonale : %d | mal rangées par le tri local : %d" % [
		_items.size(), _compter_les_paires(), mal_naif, mal_local])
	_fin()


## Combien de paires (a devant b) sont dessinées dans le mauvais sens avec l'ordre actuel des sprites.
func _mal_rangees() -> int:
	var rang := {}
	for k in _objets.get_child_count():
		rang[_objets.get_child(k)] = k
	var n := 0
	for a in _items:
		for b in _items:
			if a != b and _devant(a, b) and rang[a["sprite"]] < rang[b["sprite"]]:
				n += 1
	return n


func _compter_les_paires() -> int:
	var n := 0
	for a in _items:
		for b in _items:
			if a != b and _devant(a, b):
				n += 1
	return n


# ─── E5 : le Colosse par étages ───

func _echafaudage(parent: Node2D, pied: Vector2, demi_largeur: float, hauteur: float, avant: bool) -> void:
	var n := Node2D.new()
	n.draw.connect(func() -> void:
		var hw := demi_largeur * 0.86
		var hh := hw / 2.0
		var bois := Color("5a4632")
		var contour := Color("111111")
		var c := pied - Vector2(0, hh)
		var sommets: Array[Vector2] = [c + Vector2(0, -hh), c + Vector2(hw, 0), c + Vector2(0, hh), c + Vector2(-hw, 0)]
		var visibles: Array = [2, 1, 3] if avant else [0]
		for k: int in visibles:
			n.draw_line(sommets[k], sommets[k] + Vector2(0, -hauteur), contour, 7.0)
			n.draw_line(sommets[k], sommets[k] + Vector2(0, -hauteur), bois, 4.0)
		var etages := maxi(int(hauteur / 150.0), 1)
		for e in range(1, etages + 1):
			var dy := -hauteur * e / etages
			var paires: Array = [[2, 1], [2, 3]] if avant else [[0, 1], [0, 3]]
			for p: Array in paires:
				n.draw_line(sommets[p[0]] + Vector2(0, dy), sommets[p[1]] + Vector2(0, dy), contour, 7.0)
				n.draw_line(sommets[p[0]] + Vector2(0, dy), sommets[p[1]] + Vector2(0, dy), bois, 4.0)
		if avant:
			n.draw_line(sommets[2], sommets[1] + Vector2(0, -hauteur * 0.5), bois, 3.0)
			n.draw_line(sommets[2], sommets[3] + Vector2(0, -hauteur * 0.5), bois, 3.0)
	)
	parent.add_child(n)


func _essai_colosse() -> void:
	_nouvelle_scene()
	_sol.visible = false
	var t: Texture2D = _tex["colosse_6"]
	var u: Rect2 = _util["colosse_6"]
	var echelle := (6 * L / 2.0 * 0.92) / u.size.x
	var noms := ["socle nu", "étage 1", "étage 2", "étage 3", "étage 4", "couronne posée"]
	for k in 6:
		var pied := Vector2(k * 600.0, 0.0)
		var coupe := float(COLOSSE_COUPES[k])
		var racine := Node2D.new()
		racine.position = pied
		add_child(racine)
		# Un losange de sol sous le socle (l'emprise 3 × 3).
		var sol := Polygon2D.new()
		var hw := 3.0 * L / 2.0
		sol.polygon = PackedVector2Array([Vector2(0, -hw / 2.0), Vector2(hw, 0), Vector2(0, hw / 2.0), Vector2(-hw, 0)])
		sol.color = Color("22302e")
		sol.position = Vector2(0, -hw / 2.0)
		racine.add_child(sol)
		var demi_largeur := u.size.x * echelle / 2.0
		var hauteur_visible := (u.end.y - coupe) * echelle
		var scellee := k >= 4
		if k < 5:
			_echafaudage(racine, Vector2.ZERO, demi_largeur, hauteur_visible + 90.0, false)
		var s := Sprite2D.new()
		s.texture = t
		s.centered = false
		s.region_enabled = true
		s.region_rect = Rect2(0, coupe, t.get_width(), t.get_height() - coupe)
		s.offset = Vector2(-(u.position.x + u.size.x / 2.0), coupe - u.end.y)
		s.scale = Vector2(echelle, echelle)
		racine.add_child(s)
		if k < 5:
			_echafaudage(racine, Vector2.ZERO, demi_largeur, hauteur_visible + 90.0, true)
		_halo(racine, Vector2(0, -hw / 2.0), Color("e6b85c"), 4.5, 0.20 if k >= 4 else 0.08)
		var etiquette := Label.new()
		etiquette.text = "E%d · %s%s" % [k, noms[k], " (scellé)" if scellee and k < 5 else ""]
		etiquette.add_theme_font_override("font", _sans)
		etiquette.add_theme_font_size_override("font_size", 34)
		etiquette.position = pied + Vector2(-170, 70)
		add_child(etiquette)
		_items.append({"hauteur": hauteur_visible})
	_camera.position = Vector2(5 * 300.0, -330.0)
	_camera.zoom = Vector2(0.54, 0.54)
	print("MESURE | Colosse : hauteur totale %.0f unités = %.1f largeurs de case, largeur du socle %.0f unités = %.1f cases" % [
		(u.end.y - COLOSSE_COUPES[5]) * echelle, (u.end.y - COLOSSE_COUPES[5]) * echelle / L, u.size.x * echelle, u.size.x * echelle / (L / 2.0 * 1.0) / 2.0])
	if sortie != "":
		await _capturer("E5_colosse_six_etats")
		_camera.position = Vector2(2 * 600.0, -300.0)
		_camera.zoom = Vector2(1.0, 1.0)
		await _capturer("E5_colosse_etage_2_gros_plan")
	_fin()


# ─── E6 : la réduction à vue large ───

func _essai_reduction() -> void:
	RenderingServer.set_default_clear_color(Color("0f1819"))
	_camera.position = Vector2(960, 540)
	_camera.zoom = Vector2(1, 1)
	var cas: Array = [["bat_grand_sanctuaire_3x3", 117.0], ["bat_sanctuaire_2x2", 78.0]]
	var rangee := 0
	var feuille := Image.create(1920, 1080, false, Image.FORMAT_RGBA8)
	feuille.fill(Color("0f1819"))
	for cas_i: Array in cas:
		var nom: String = cas_i[0]
		var cible: float = cas_i[1]
		var u: Rect2 = _util[nom]
		var echelle := cible / u.size.x
		var hauteur := int(round(u.size.y * echelle))
		var largeur := int(cible)
		var source := Image.load_from_file(ProjectSettings.globalize_path("res://images/%s.png" % nom))
		var plat := Image.create(source.get_width(), source.get_height(), false, Image.FORMAT_RGBA8)
		plat.fill(Color("0f1819"))
		plat.blend_rect(source, Rect2i(Vector2i.ZERO, source.get_size()), Vector2i.ZERO)
		var recadre := plat.get_region(Rect2i(u))
		var reference := recadre.duplicate() as Image
		reference.resize(largeur, hauteur, Image.INTERPOLATE_LANCZOS)
		var variantes: Array = []
		# A : l'atlas du jeu tel qu'il est (sans mipmaps). B : avec mipmaps. C : copie lointaine pré-réduite (¼) avec mipmaps.
		var lointaine := source.duplicate() as Image
		lointaine.resize(source.get_width() / 4, source.get_height() / 4, Image.INTERPOLATE_LANCZOS)
		lointaine.generate_mipmaps()
		var texture_c := ImageTexture.create_from_image(lointaine)
		var configs: Array = [
			["A sans mipmaps", _tex_sans_mips[nom], CanvasItem.TEXTURE_FILTER_LINEAR, 1.0],
			["B avec mipmaps", _tex[nom], CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, 1.0],
			["C copie lointaine", texture_c, CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS, 4.0],
		]
		var racine := Node2D.new()
		add_child(racine)
		for k in configs.size():
			var cfg: Array = configs[k]
			var s := Sprite2D.new()
			s.texture = cfg[1]
			s.texture_filter = cfg[2]
			s.centered = false
			s.region_enabled = true
			var q: float = cfg[3]
			s.region_rect = Rect2(u.position / q, u.size / q)
			s.scale = Vector2(echelle * q, echelle * q)
			s.position = Vector2(200 + k * 300, 100 + rangee * 400)
			racine.add_child(s)
			variantes.append([cfg[0], Vector2i(200 + k * 300, 100 + rangee * 400)])
		await _attendre(6)
		await RenderingServer.frame_post_draw
		var capture := get_viewport().get_texture().get_image()
		var ligne := "MESURE | %s à %d px | erreur moyenne par rapport à la réduction idéale (0 à 255) :" % [nom, largeur]
		var x_feuille := 40
		feuille.blit_rect(reference, Rect2i(Vector2i.ZERO, reference.get_size()), Vector2i(x_feuille, 40 + rangee * 480))
		var ampl := reference.duplicate() as Image
		ampl.resize(largeur * 3, hauteur * 3, Image.INTERPOLATE_NEAREST)
		feuille.blit_rect(ampl, Rect2i(Vector2i.ZERO, ampl.get_size()), Vector2i(40, 40 + rangee * 480 + 0))
		var colonne := 1
		for v: Array in variantes:
			var p: Vector2i = v[1]
			var crop := capture.get_region(Rect2i(p.x, p.y, largeur, hauteur))
			var diff := 0.0
			for yy in hauteur:
				for xx in largeur:
					var a := crop.get_pixel(xx, yy)
					var b := reference.get_pixel(xx, yy)
					diff += (absf(a.r - b.r) + absf(a.g - b.g) + absf(a.b - b.b)) / 3.0
			ligne += "  %s : %.2f |" % [v[0], diff / float(largeur * hauteur) * 255.0]
			var grand := crop.duplicate() as Image
			grand.resize(largeur * 3, hauteur * 3, Image.INTERPOLATE_NEAREST)
			feuille.blit_rect(grand, Rect2i(Vector2i.ZERO, grand.get_size()), Vector2i(40 + colonne * (largeur * 3 + 20), 40 + rangee * 480))
			colonne += 1
		print(ligne)
		racine.queue_free()
		rangee += 1
	if sortie != "":
		feuille.save_png(sortie.path_join("E6_reduction_vue_large.png"))
		print("Capture : E6_reduction_vue_large")
	_fin()


# ─── E7 : l'interface ───

func _disque(parent: Node, centre: Vector2, rayon: float, couleur: Color) -> Polygon2D:
	var p := Polygon2D.new()
	var pts := PackedVector2Array()
	for k in 28:
		pts.append(Vector2(cos(TAU * k / 28.0), sin(TAU * k / 28.0)) * rayon)
	p.polygon = pts
	p.position = centre
	p.color = couleur
	parent.add_child(p)
	return p


func _panneau(parent: Node, r: Rect2, fond: Color, bord: Color) -> Panel:
	var p := Panel.new()
	p.position = r.position
	p.size = r.size
	var s := StyleBoxFlat.new()
	s.bg_color = fond
	s.border_color = bord
	s.set_border_width_all(2)
	s.set_corner_radius_all(3)
	s.shadow_size = 8
	s.shadow_color = Color(0, 0, 0, 0.55)
	p.add_theme_stylebox_override("panel", s)
	parent.add_child(p)
	return p


func _texte(parent: Node, t: String, pos: Vector2, taille: int, couleur: Color, serif: bool = false, largeur: float = 0.0) -> Label:
	var l := Label.new()
	l.text = t
	l.position = pos
	l.add_theme_font_override("font", _serif if serif else _sans)
	l.add_theme_font_size_override("font_size", taille)
	l.add_theme_color_override("font_color", couleur)
	if largeur > 0.0:
		l.custom_minimum_size = Vector2(largeur, 0)
		l.size = Vector2(largeur, 0)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


func _interface(style: String) -> CanvasLayer:
	var nuit := style == "nuit"
	var fond := Color("232a28", 0.94) if nuit else Color("d8cba6")
	var bord := Color("6f6a58") if nuit else Color("8a7a55")
	var texte := Color("ece4cf") if nuit else Color("1a1410")
	var discret := Color("a9b5ae") if nuit else Color("4a3f2c")
	var laiton := Color("d9c58a") if nuit else Color("6a4f1a")
	var cire := Color("8a2a22")
	var cl := CanvasLayer.new()
	cl.layer = 10
	add_child(cl)
	# Barre du haut : oboles et âmes en grand, le reste en petit ; médaillon du Colosse (seul or fixe).
	_panneau(cl, Rect2(16, 12, 1320, 64), fond, bord)
	_disque(cl, Vector2(52, 44), 13, laiton)
	_texte(cl, "24 860", Vector2(74, 22), 30, laiton)
	_texte(cl, "12 450", Vector2(300, 22), 30, texte)
	_texte(cl, "âmes", Vector2(420, 36), 18, discret)
	_texte(cl, "offrandes 3 960", Vector2(560, 36), 18, discret)
	_texte(cl, "impôt : normal", Vector2(790, 36), 18, discret)
	_texte(cl, "An 6, mois 4", Vector2(1010, 22), 28, texte, true)
	_disque(cl, Vector2(1808, 52), 40, Color("e6b85c"))
	_disque(cl, Vector2(1808, 52), 35, Color("1a1410"))
	_texte(cl, "3/5", Vector2(1784, 30), 34, Color("e6b85c"), true)
	_texte(cl, "Colosse", Vector2(1764, 96), 18, discret)
	# Fiche d'une habitation : page de registre, six cachets.
	_panneau(cl, Rect2(16, 110, 380, 640), fond, bord)
	_texte(cl, "Palais d'ossements", Vector2(40, 124), 30, texte, true)
	_texte(cl, "60 âmes", Vector2(40, 170), 20, discret)
	var vignette := Sprite2D.new()
	vignette.texture = _tex["bat_palais_columbarium"]
	vignette.centered = false
	vignette.scale = Vector2(0.30, 0.30)
	vignette.position = Vector2(300, 120)
	vignette.material = _mat["fort"]
	cl.add_child(vignette)
	for k in 6:
		var y := 330.0 + k * 52.0
		_texte(cl, NOMS_SERVICES[k], Vector2(40, y), 24, texte)
		var servi := k != 1 and k != 4
		if servi:
			_disque(cl, Vector2(350, y + 16), 17, cire)
			_texte(cl, "✓", Vector2(341, y + 1), 22, Color("ece4cf"))
		else:
			_disque(cl, Vector2(350, y + 16), 17, discret.darkened(0.45))
			_disque(cl, Vector2(350, y + 16), 14, fond)
	_texte(cl, "Il manque : un marché à moins de 5 cases.", Vector2(40, 650), 19, Color("ff8a6a") if nuit else Color("8a2a22"), false, 330.0)
	# Carte du décret en cours.
	_panneau(cl, Rect2(1560, 130, 340, 210), fond, bord)
	_disque(cl, Vector2(1612, 190), 28, Color("e6b85c"))
	_disque(cl, Vector2(1612, 190), 23, Color("1a1410"))
	var flamme := Polygon2D.new()
	flamme.polygon = PackedVector2Array([Vector2(0, -16), Vector2(8, -4), Vector2(11, 6), Vector2(0, 16), Vector2(-11, 6), Vector2(-7, -5)])
	flamme.position = Vector2(1612, 192)
	flamme.color = Color("e6b85c")
	cl.add_child(flamme)
	_texte(cl, "Décret du Roi", Vector2(1656, 150), 20, discret)
	_texte(cl, "Jubilé des Flammes", Vector2(1656, 176), 24, texte, true)
	var rainure := ColorRect.new()
	rainure.position = Vector2(1584, 242)
	rainure.size = Vector2(292, 16)
	rainure.color = Color("0f1819") if nuit else Color("a69a74")
	cl.add_child(rainure)
	var jauge := ColorRect.new()
	jauge.position = Vector2(1584, 242)
	jauge.size = Vector2(292 * 0.62, 16)
	jauge.color = cire
	cl.add_child(jauge)
	_texte(cl, "Sacrifice dans 8 mois", Vector2(1584, 276), 20, discret)
	# Barre de construction : l'onglet Culture ouvert, avec pictogrammes d'empreinte.
	var onglets := ["Base", "Vivres", "Santé", "Culture", "Sécurité", "Démolir"]
	_panneau(cl, Rect2(530, 880, 860, 190), fond, bord)
	for k in 6:
		var actif := k == 3
		_texte(cl, onglets[k], Vector2(560 + k * 138, 1030), 22, texte if actif else discret)
		if actif:
			var filet := ColorRect.new()
			filet.position = Vector2(556 + k * 138, 1064)
			filet.size = Vector2(110, 3)
			filet.color = Color("3fcfc0")
			cl.add_child(filet)
	var objets: Array = [["Sanctuaire", "300", "2 × 2", 2], ["Grand sanctuaire", "700", "3 × 3", 3], ["Salle des murmures", "140", "1 × 1", 1],
		["Théâtre d'ombres", "380", "2 × 3", 2]]
	for k in objets.size():
		var x := 560.0 + k * 205.0
		_panneau(cl, Rect2(x, 896, 190, 118), Color("1a2220") if nuit else Color("c4b68e"), bord.darkened(0.2))
		_texte(cl, objets[k][0], Vector2(x + 10, 902), 19, texte)
		_texte(cl, objets[k][1], Vector2(x + 10, 978), 22, laiton)
		_texte(cl, objets[k][2], Vector2(x + 82, 978), 20, discret)
		var n: int = objets[k][3]
		for yy in n:
			for xx in n:
				var c := Vector2(x + 160 + (xx - yy) * 10, 940 + (xx + yy) * 5 - n * 5)
				var d := Polygon2D.new()
				d.polygon = PackedVector2Array([Vector2(0, -5), Vector2(10, 0), Vector2(0, 5), Vector2(-10, 0)])
				d.position = c
				d.color = Color("3fcfc0", 0.55)
				cl.add_child(d)
	return cl


func _lettre() -> CanvasLayer:
	var cl := CanvasLayer.new()
	cl.layer = 20
	add_child(cl)
	var voile := ColorRect.new()
	voile.size = Vector2(1920, 1080)
	voile.color = Color(0, 0, 0, 0.55)
	cl.add_child(voile)
	var p := _panneau(cl, Rect2(560, 90, 800, 900), Color("d8cba6"), Color("8a7a55"))
	var encre := Color("1a1410")
	_texte(cl, "Le Roi s'impatiente", Vector2(600, 120), 26, Color("6a4f1a"), true)
	_texte(cl, "Lettre de l'an 5", Vector2(600, 160), 44, encre, true)
	var blocs: Array = [["Je vous accorde", "Les marchés servent deux cases de plus."], ["En échange", "Les bains coûtent le double d'entretien."],
		["J'exige", "Huit palais d'ossements avant le mois 12."]]
	for k in 3:
		var y := 260.0 + k * 190.0
		var filet := ColorRect.new()
		filet.position = Vector2(600, y)
		filet.size = Vector2(720, 2)
		filet.color = Color("8a7a55")
		cl.add_child(filet)
		_texte(cl, blocs[k][0], Vector2(600, y + 14), 22, Color("6a4f1a"), true)
		_texte(cl, blocs[k][1], Vector2(600, y + 52), 30, encre, true, 720.0)
	_disque(cl, Vector2(1240, 900), 52, Color("8a2a22"))
	_disque(cl, Vector2(1240, 900), 38, Color("6e1f19"))
	_texte(cl, "Signé : le Roi", Vector2(660, 870), 28, encre, true)
	p.name = "papier"
	return cl


func _essai_interface() -> void:
	_construire_ville()
	_vue(16, 15, 0.62)
	var nuit := _interface("nuit")
	if sortie != "":
		await _attendre(40)
		await _capturer("E7_A_papier_de_nuit")
		var lettre := _lettre()
		await _capturer("E7_C_lettre_du_roi_sur_papier_de_nuit")
		lettre.queue_free()
		nuit.queue_free()
		var clair := _interface("clair")
		await _capturer("E7_B_panneaux_clairs")
		clair.queue_free()
	_fin()
