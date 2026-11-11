class_name AtlasDesImages
extends RefCounted
## Plusieurs images réunies dans une seule grande texture (un « atlas »).
##
## Pourquoi : la carte graphique dessine d'un seul coup tout ce qui utilise la même texture.
## Avec une texture par bâtiment, elle devait changer de texture à chaque case (plus de mille
## appels de dessin sur une carte pleine). Avec l'atlas, tout le calque part en quelques appels.
##
## Usage : ajouter() chaque image, puis construire() une fois ; ensuite texture et region(nom).

## Largeur maximale de l'atlas, en pixels (toutes les cartes graphiques acceptent 2048).
const LARGEUR_MAXIMALE: int = 2048
## Marge vide autour de chaque image : aucune ne bave sur sa voisine.
const MARGE: int = 2
## Le nom d'un disque blanc plein, ajouté d'office : teinté en noir, il sert d'ombre au sol.
const DISQUE: String = "_disque"
const COTE_DU_DISQUE: int = 128

## La grande texture (vide tant que construire() n'a pas été appelée).
var texture: ImageTexture
var _images: Dictionary = {}
var _regions: Dictionary = {}


func _init() -> void:
	_images[DISQUE] = _disque_plein()


## Ajoute une image sous un nom. Une texture absente (null) est ignorée.
func ajouter(nom: String, source: Texture2D) -> void:
	if source == null:
		return
	var image := source.get_image()
	if image.is_compressed():
		image.decompress()
	image.convert(Image.FORMAT_RGBA8)
	image.clear_mipmaps()
	_images[nom] = image


## Range toutes les images en rangées, de la plus haute à la plus basse, et fabrique la texture.
func construire() -> void:
	var noms: Array = _images.keys()
	noms.sort_custom(func(a: String, b: String) -> bool:
		var ha: int = (_images[a] as Image).get_height()
		var hb: int = (_images[b] as Image).get_height()
		return ha > hb if ha != hb else a < b)
	var x := MARGE
	var y := MARGE
	var hauteur_de_la_rangee := 0
	for nom: String in noms:
		var image: Image = _images[nom]
		if x + image.get_width() + MARGE > LARGEUR_MAXIMALE:
			x = MARGE
			y += hauteur_de_la_rangee + MARGE
			hauteur_de_la_rangee = 0
		_regions[nom] = Rect2(x, y, image.get_width(), image.get_height())
		x += image.get_width() + MARGE
		hauteur_de_la_rangee = maxi(hauteur_de_la_rangee, image.get_height())
	var planche := Image.create(LARGEUR_MAXIMALE, y + hauteur_de_la_rangee + MARGE, false, Image.FORMAT_RGBA8)
	for nom: String in noms:
		var image: Image = _images[nom]
		planche.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), Vector2i((_regions[nom] as Rect2).position))
	texture = ImageTexture.create_from_image(planche)
	_images.clear()


func contient(nom: String) -> bool:
	return _regions.has(nom)


## La place d'une image dans l'atlas (à donner à draw_texture_rect_region).
func region(nom: String) -> Rect2:
	return _regions[nom]


static func _disque_plein() -> Image:
	var image := Image.create(COTE_DU_DISQUE, COTE_DU_DISQUE, false, Image.FORMAT_RGBA8)
	var centre := Vector2(COTE_DU_DISQUE, COTE_DU_DISQUE) / 2.0
	for y in COTE_DU_DISQUE:
		for x in COTE_DU_DISQUE:
			if (Vector2(x + 0.5, y + 0.5) - centre).length() <= COTE_DU_DISQUE / 2.0:
				image.set_pixel(x, y, Color.WHITE)
	return image
