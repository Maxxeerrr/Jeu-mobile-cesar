class_name AtlasDesImages
extends RefCounted
## Plusieurs images réunies dans une seule grande texture (un « atlas »).
##
## Pourquoi : la carte graphique dessine d'un seul coup tout ce qui utilise la même texture.
## Avec une texture par bâtiment, elle devait changer de texture à chaque case (plus de mille
## appels de dessin sur une carte pleine). Avec l'atlas, tout le calque part en quelques appels.
##
## Usage : ajouter() chaque image, puis construire() une fois ; ensuite texture et region(nom).
##
## Images lointaines (fin de l'étape 3, 2026-11-15) : à 1080p, un sprite de 256 px est affiché entre 48 et
## 94 px (zoom de 1,15 à 2,25). Sans réduction préparée, la carte graphique n'en lit qu'un pixel sur 3 à 5 :
## les hachures scintillent et les silhouettes se brouillent (mesuré à l'étape 0, `14_RESULTATS` E6).
## L'atlas a donc trois pages de la même disposition : l'original, une copie à la moitié et une au quart,
## réduites proprement (Lanczos). On dessine avec la plus petite page encore assez grande (voir niveau_pour).

## Largeur maximale de l'atlas, en pixels (toutes les cartes graphiques acceptent 2048).
const LARGEUR_MAXIMALE: int = 2048
## Marge vide autour de chaque image : aucune ne bave sur sa voisine (4 : il en reste 1 au quart).
const MARGE: int = 4
## Les pages : 1 (original), 1/2, 1/4. Toutes les places sont des multiples de ALIGNEMENT, la même
## disposition divisée par 2 ou 4 tombe donc pile sur des pixels entiers.
const NOMBRE_DE_PAGES: int = 3
const ALIGNEMENT: int = 4
## Une page plus petite n'est prise que si elle reste plus grande que l'affichage de ce facteur (net).
const MARGE_DE_NETTETE: float = 1.15
## Le nom d'un disque blanc plein, ajouté d'office : teinté en noir, il sert d'ombre au sol.
const DISQUE: String = "_disque"
const COTE_DU_DISQUE: int = 128

## La grande texture (vide tant que construire() n'a pas été appelée) : la page 0, l'original.
var texture: ImageTexture
## Les trois pages (0 : original, 1 : moitié, 2 : quart).
var pages: Array[ImageTexture] = []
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


## Range toutes les images en rangées, de la plus haute à la plus basse, et fabrique les pages.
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
		var largeur := _aligne(image.get_width())
		if x + largeur + MARGE > LARGEUR_MAXIMALE:
			x = MARGE
			y += hauteur_de_la_rangee + MARGE
			hauteur_de_la_rangee = 0
		_regions[nom] = Rect2(x, y, image.get_width(), image.get_height())
		x += largeur + MARGE
		hauteur_de_la_rangee = maxi(hauteur_de_la_rangee, _aligne(image.get_height()))
	var hauteur := y + hauteur_de_la_rangee + MARGE
	pages.clear()
	for page in NOMBRE_DE_PAGES:
		var diviseur := 1 << page
		var planche := Image.create(LARGEUR_MAXIMALE / diviseur, _aligne(hauteur) / diviseur, false, Image.FORMAT_RGBA8)
		for nom: String in noms:
			var image: Image = _images[nom]
			var place := Vector2i((_regions[nom] as Rect2).position) / diviseur
			if page == 0:
				planche.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), place)
				continue
			# La copie réduite : l'image posée sur un fond transparent aux dimensions alignées, puis réduite.
			var cadre := Image.create(_aligne(image.get_width()), _aligne(image.get_height()), false, Image.FORMAT_RGBA8)
			cadre.blit_rect(image, Rect2i(Vector2i.ZERO, image.get_size()), Vector2i.ZERO)
			cadre.resize(cadre.get_width() / diviseur, cadre.get_height() / diviseur, Image.INTERPOLATE_LANCZOS)
			planche.blit_rect(cadre, Rect2i(Vector2i.ZERO, cadre.get_size()), place)
		pages.append(ImageTexture.create_from_image(planche))
	texture = pages[0]
	_images.clear()


## La page à utiliser quand une image de `cote` pixels est affichée sur `cote_a_l_ecran` pixels.
static func niveau_pour(cote: float, cote_a_l_ecran: float) -> int:
	var page := 0
	while page + 1 < NOMBRE_DE_PAGES and cote / float(1 << (page + 1)) >= cote_a_l_ecran * MARGE_DE_NETTETE:
		page += 1
	return page


## La place d'une image dans une page (la page 0 : voir region).
static func region_dans_la_page(region_d_origine: Rect2, page: int) -> Rect2:
	if page == 0:
		return region_d_origine
	var k := 1.0 / float(1 << page)
	return Rect2(region_d_origine.position * k, region_d_origine.size * k)


static func _aligne(valeur: int) -> int:
	return ceili(valeur / float(ALIGNEMENT)) * ALIGNEMENT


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
