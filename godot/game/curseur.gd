class_name Curseur
extends RefCounted
## Le curseur de souris du jeu : une flèche d'os pâle à contour sombre et lueur turquoise,
## dessinée par le code (aucune image à fournir). Seul le dessin de la flèche change.
## Nuit 3 : la lueur dit l'outil en main : turquoise (rien), ambre (un bâtiment à poser),
## braise (démolir).

const LUEUR_NORMALE := Color(0.25, 0.9, 0.82)
const LUEUR_POSER := Color(1.0, 0.72, 0.32)
const LUEUR_DEMOLIR := Color(0.95, 0.35, 0.22)
static var _textures: Dictionary = {}
static var _sorte_actuelle: String = ""

const COTE: int = 32
## Le point qui clique : la pointe de la flèche.
const POINTE := Vector2(3, 3)
const SURECHANTILLONNAGE: int = 4


## Fabrique l'image de la flèche.
static func fabriquer_l_image(teinte: Color = LUEUR_NORMALE) -> Image:
	var fleche := PackedVector2Array([
		Vector2(4, 3), Vector2(4, 23), Vector2(9, 18.5), Vector2(12.5, 26), Vector2(15.5, 24.6),
		Vector2(12, 17.5), Vector2(18.5, 17.5)])
	var contour := Geometry2D.offset_polygon(fleche, 1.6)[0]
	var lueur := Geometry2D.offset_polygon(fleche, 3.4)[0]
	var image := Image.create(COTE, COTE, false, Image.FORMAT_RGBA8)
	for y in COTE:
		for x in COTE:
			var fond_alpha := _couverture(lueur, x, y)
			var contour_alpha := _couverture(contour, x, y)
			var fleche_alpha := _couverture(fleche, x, y)
			var couleur := Color(teinte, (0.35 if teinte == LUEUR_NORMALE else 0.6) * fond_alpha)
			couleur = couleur.blend(Color(0.05, 0.07, 0.08, contour_alpha))
			couleur = couleur.blend(Color(0.93, 0.9, 0.8, fleche_alpha))
			image.set_pixel(x, y, couleur)
	return image


## La part du pixel (x, y) couverte par le polygone (sur-échantillonné, pour des bords doux).
static func _couverture(polygone: PackedVector2Array, x: int, y: int) -> float:
	var dedans := 0
	for sy in SURECHANTILLONNAGE:
		for sx in SURECHANTILLONNAGE:
			var point := Vector2(x + (sx + 0.5) / SURECHANTILLONNAGE, y + (sy + 0.5) / SURECHANTILLONNAGE)
			if Geometry2D.is_point_in_polygon(point, polygone):
				dedans += 1
	return float(dedans) / float(SURECHANTILLONNAGE * SURECHANTILLONNAGE)


## Installe le curseur (à appeler au lancement du jeu).
static func installer() -> void:
	_sorte_actuelle = ""
	choisir("normal")


## Change la lueur du curseur : « normal », « poser » ou « demolir ».
static func choisir(sorte: String) -> void:
	if sorte == _sorte_actuelle:
		return
	_sorte_actuelle = sorte
	if not _textures.has(sorte):
		var teinte: Color = {"poser": LUEUR_POSER, "demolir": LUEUR_DEMOLIR}.get(sorte, LUEUR_NORMALE)
		_textures[sorte] = ImageTexture.create_from_image(fabriquer_l_image(teinte))
	Input.set_custom_mouse_cursor(_textures[sorte], Input.CURSOR_ARROW, POINTE)
