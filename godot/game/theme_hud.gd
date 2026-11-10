class_name ThemeHud
extends RefCounted
## La fabrique de la matière de l'interface (nuit 3, DESIGN_REFONTE.md §5) : panneaux, plaques,
## boutons à cinq états, creux, onglets, bulles. Tout l'écran passe par ici, pour qu'il n'y ait
## qu'une seule matière. Les couleurs viennent d'`Affichage` (palette v2).


## Un grand panneau (fiche, objectifs, fenêtres) : ardoise, bord de métal, coins d'os, ombre.
static func panneau(coins: bool = true) -> StyleBoxGravure:
	var s := StyleBoxGravure.new()
	s.fond_haut = Color(Affichage.HUD_ENCRE, Affichage.HUD_OPACITE)
	s.fond_bas = Color(Affichage.HUD_ENCRE_PROFONDE, Affichage.HUD_OPACITE)
	s.biseau = 5.0
	s.coins_ornes = coins
	s.ombre = 2.0
	s.set_content_margin_all(8)
	return s


## Une plaque de la barre du haut (pastille de ressource, date) : plus petite, sans coins ornés.
static func plaque() -> StyleBoxGravure:
	var s := StyleBoxGravure.new()
	s.fond_haut = Color(Affichage.HUD_PLAQUE, Affichage.HUD_OPACITE)
	s.fond_bas = Color(Affichage.HUD_ENCRE_PROFONDE, Affichage.HUD_OPACITE)
	s.biseau = 3.0
	s.ombre = 1.5
	return s


## Un creux sombre (case d'un bâtiment dans le plateau, rainure d'une jauge).
static func creux() -> StyleBoxGravure:
	var s := StyleBoxGravure.new()
	s.fond_haut = Affichage.HUD_CREUX
	s.fond_bas = Affichage.HUD_ENCRE_PROFONDE
	s.bord = Affichage.HUD_METAL.darkened(0.35)
	s.lisere = Color(0, 0, 0, 0)
	s.biseau = 2.5
	s.grain = false
	s.set_content_margin_all(2)
	return s


## Une bulle d'information : un panneau léger, sans coins ni ombre forte.
static func bulle() -> StyleBoxGravure:
	var s := panneau(false)
	s.fond_haut = Color(Affichage.HUD_ENCRE, 0.97)
	s.fond_bas = Color(Affichage.HUD_ENCRE_PROFONDE, 0.97)
	s.biseau = 3.0
	s.ombre = 1.5
	s.content_margin_left = 7
	s.content_margin_right = 7
	s.content_margin_top = 4
	s.content_margin_bottom = 5
	return s


## Les cinq états d'un bouton (normal, survol, appuyé, désactivé, focus) ; `actif` : le bouton choisi
## (vitesse en cours, catégorie ouverte), en turquoise. `principal` : le bouton mis en valeur (liseré d'or).
static func etats_du_bouton(actif: bool, rond: bool = false, principal: bool = false, onglet: bool = false) -> Dictionary:
	var normal := StyleBoxGravure.new()
	normal.forme = StyleBoxGravure.Forme.ROND if rond else (StyleBoxGravure.Forme.ONGLET if onglet else StyleBoxGravure.Forme.BISEAU)
	normal.fond_haut = Affichage.HUD_PLAQUE
	normal.fond_bas = Affichage.HUD_ENCRE_PROFONDE
	normal.biseau = 3.0
	normal.ombre = 1.0
	if principal:
		normal.bord = Affichage.HUD_OR_SOMBRE.lightened(0.15)
		normal.lisere = Color(Affichage.HUD_OR, 0.45)
	if actif:
		normal.fond_haut = Affichage.HUD_FOND_ACTIF
		normal.fond_bas = Affichage.HUD_FOND_ACTIF.darkened(0.45)
		normal.bord = Affichage.HUD_ACTIF
		normal.lisere = Color(Affichage.HUD_ACTIF, 0.35)
		normal.lueur = Color(Affichage.HUD_ACTIF, 0.6)
		if onglet:
			normal.filet_bas = Affichage.HUD_ACTIF

	var survol := normal.copie()
	survol.fond_haut = (Affichage.HUD_FOND_ACTIF if actif else Affichage.HUD_PLAQUE_SURVOL).lightened(0.06)
	survol.bord = Affichage.HUD_ACTIF if not principal or actif else Affichage.HUD_OR
	survol.lueur = Color(Affichage.HUD_OR if principal and not actif else Affichage.HUD_ACTIF, 0.45)

	var appui := normal.copie()
	appui.fond_haut = Affichage.HUD_PLAQUE_APPUI
	appui.fond_bas = Affichage.HUD_PLAQUE_APPUI.darkened(0.3)
	appui.bord = Affichage.HUD_ACTIF
	appui.ombre = 0.0

	var eteint := normal.copie()
	eteint.fond_haut = Affichage.HUD_ENCRE
	eteint.fond_bas = Affichage.HUD_ENCRE_PROFONDE
	eteint.bord = Affichage.HUD_METAL.darkened(0.4)
	eteint.lisere = Color(0, 0, 0, 0)
	eteint.lueur = Color(0, 0, 0, 0)
	eteint.ombre = 0.0

	# Le focus du clavier : un anneau turquoise par-dessus l'état du moment (dessiné seul, sans fond).
	var focus := normal.copie()
	focus.fond_haut = Color(0, 0, 0, 0)
	focus.fond_bas = Color(0, 0, 0, 0)
	focus.grain = false
	focus.ombre = 0.0
	focus.bord = Affichage.HUD_TITRE
	focus.epaisseur_bord = 1.0
	focus.lisere = Color(0, 0, 0, 0)
	focus.lueur = Color(Affichage.HUD_TITRE, 0.8)
	focus.filet_bas = Color(0, 0, 0, 0)

	return {"normal": normal, "hover": survol, "pressed": appui, "disabled": eteint, "focus": focus}


## Un texte de l'interface : os pâle, avec un léger contour sombre pour rester lisible partout.
static func texte(taille: int = Affichage.TEXTE_HUD, couleur: Color = Affichage.HUD_TEXTE) -> Label:
	var etiquette := Affichage.texte(taille, couleur)
	etiquette.add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.05, 0.85))
	etiquette.add_theme_constant_override("outline_size", 2)
	return etiquette


## Le dossier des icônes de l'interface (gravures Scenario découpées, nuit 3).
const DOSSIER_ICONES: String = "res://assets/interface/"


## Une icône de l'interface par son nom (`base`, `oboles`, `aide`…), ou null si elle manque.
static func icone(nom: String) -> Texture2D:
	var chemin := DOSSIER_ICONES + nom + ".png"
	return load(chemin) if ResourceLoader.exists(chemin) else null


static var _icones_a_taille: Dictionary = {}


## La même icône, qui **annonce** une taille de `cote` points (l'image reste fine et lissée). Sans
## cela, un bouton à icône prendrait pour taille minimale celle de l'image (128 px).
static func icone_a_taille(texture: Texture2D, cote: int) -> Texture2D:
	if texture == null:
		return null
	var cle := [texture.get_rid(), cote]
	if _icones_a_taille.has(cle):
		return _icones_a_taille[cle]
	var image := texture.get_image()
	if image.is_compressed():
		image.decompress()
	image.generate_mipmaps()
	var petite := ImageTexture.create_from_image(image)
	petite.set_size_override(Vector2i(cote, cote))
	_icones_a_taille[cle] = petite
	return petite


## Une image d'icône lissée, qui ne capte pas la souris.
static func image_d_icone(nom_ou_texture: Variant, cote: float) -> TextureRect:
	var image := TextureRect.new()
	if nom_ou_texture is Texture2D:
		image.texture = nom_ou_texture
	elif nom_ou_texture is String:
		image.texture = icone(nom_ou_texture)
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.size = Vector2(cote, cote)
	return image
