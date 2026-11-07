class_name MasqueDuSol
extends RefCounted
## G1 « moins de cubes » : une petite image d'un pixel par case qui dit où sont les chemins
## (rouge), l'eau (vert) et la terre retournée (bleu). Les shaders du sol et du fleuve la
## lisent agrandie avec un lissage : les angles s'arrondissent seuls, et un bruit fait
## onduler les bords. C'est de l'affichage : rien ici ne décide du jeu.

## Les niveaux d'habitation posés sur de la terre fraîchement retournée.
const NIVEAUX_SUR_TERRE_RETOURNEE: Array[String] = ["parcelle", "tente"]


static func fabriquer(carte: Carte) -> Image:
	var image := Image.create(carte.largeur, carte.hauteur, false, Image.FORMAT_RGBA8)
	for y in carte.hauteur:
		for x in carte.largeur:
			var c := ReglesCarte.lire_case(carte, x, y)
			var chemin := 1.0 if c.batiment == DonneesBatiments.BATIMENT_ROUTE else 0.0
			var eau := 1.0 if c.terrain == DonneesCarte.TERRAIN_EAU or c.mois_d_inondation > 0 else 0.0
			var terre := 1.0 if c.maison != null and c.maison.niveau in NIVEAUX_SUR_TERRE_RETOURNEE else 0.0
			image.set_pixel(x, y, Color(chemin, eau, terre, 1.0))
	return image


## Un bruit lisse sans couture, en niveaux de gris, fabriqué tout de suite (une NoiseTexture2D
## se calcule dans un fil à part : le sol « cuit » une seule fois risquerait de l'être sans).
static func bruit(cote: int, graine: int) -> ImageTexture:
	var source := FastNoiseLite.new()
	source.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	source.seed = graine
	source.frequency = 0.03
	source.fractal_octaves = 3
	var image := source.get_seamless_image(cote, cote)
	image.convert(Image.FORMAT_RGBA8)
	return ImageTexture.create_from_image(image)


static func texture(image: Image) -> ImageTexture:
	return ImageTexture.create_from_image(image)
