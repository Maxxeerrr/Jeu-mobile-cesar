class_name EcranTitre
extends Control
## L'écran titre (S15), au lancement de l'appli : le nom du jeu, puis
## « Continuer » (s'il y a une partie sauvegardée), « Nouvelle partie » et le
## réglage du son. La carte reste visible derrière, assombrie.
##
## Il couvre tout l'écran et arrête le doigt. Il ne décide rien.

signal continuer_demande
signal nouvelle_partie_demandee

const LARGEUR_BOITE: float = 340.0
## L'emblème au-dessus du titre : le sanctuaire, dans une lueur turquoise.
const COTE_DE_L_EMBLEME: float = 66.0
const COULEUR_TITRE := Color("a8ece1")

var _fond: ColorRect
var _boite: Panel
var _embleme_lueur: TextureRect
var _embleme: TextureRect
var _titre: Label
var _sous_titre: Label
var _bouton_continuer: Bouton
var _bouton_nouvelle_partie: Bouton
var _bouton_son: Bouton
## « Nouvelle partie » efface une partie en cours : il faut toucher deux fois.
var _confirmation_armee := false
var _a_une_partie := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	_fond = ColorRect.new()
	_fond.color = Color(0, 0, 0, 0.55)
	_fond.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_fond)

	_boite = Panel.new()
	_boite.add_theme_stylebox_override("panel", Affichage.boite(Color(Affichage.COULEUR_FOND_BARRE, 0.95), COULEUR_TITRE, 2))
	add_child(_boite)

	_embleme_lueur = _texture_lissee(Affichage.disque_flou(64))
	_embleme_lueur.modulate = Color(0.3, 0.95, 0.85, 0.55)
	_embleme_lueur.material = Affichage.materiau_additif()
	_boite.add_child(_embleme_lueur)
	_embleme = _texture_lissee(Affichage.image("temple"))
	_boite.add_child(_embleme)

	_titre = Affichage.texte(28, COULEUR_TITRE)
	_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_titre.text = Affichage.NOM_DU_JEU
	_boite.add_child(_titre)

	_sous_titre = Affichage.texte(11, Affichage.COULEUR_TEXTE_DISCRET)
	_sous_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sous_titre.text = "Bâtissez votre province des morts."
	_boite.add_child(_sous_titre)

	_bouton_continuer = Bouton.new("Continuer", func() -> void: continuer_demande.emit())
	_boite.add_child(_bouton_continuer)
	_bouton_nouvelle_partie = Bouton.new("Nouvelle partie", _au_toucher_nouvelle_partie)
	_boite.add_child(_bouton_nouvelle_partie)
	_bouton_son = Bouton.new("", _basculer_le_son)
	_boite.add_child(_bouton_son)


## Montre l'écran. Sans partie sauvegardée, un seul bouton : « Jouer ».
func montrer(a_une_partie: bool, ecran: Vector2) -> void:
	_a_une_partie = a_une_partie
	_confirmation_armee = false
	_bouton_continuer.visible = a_une_partie
	_bouton_nouvelle_partie.text = "Nouvelle partie" if a_une_partie else "Jouer"
	_ecrire_le_son()
	visible = true
	placer(ecran)


func cacher() -> void:
	visible = false


func placer(ecran: Vector2) -> void:
	position = Vector2.ZERO
	size = ecran
	_fond.size = ecran

	var y := 14.0
	var centre_x := LARGEUR_BOITE / 2.0
	_embleme.position = Vector2(centre_x - COTE_DE_L_EMBLEME / 2.0, y)
	_embleme.size = Vector2(COTE_DE_L_EMBLEME, COTE_DE_L_EMBLEME)
	_embleme_lueur.position = Vector2(centre_x - COTE_DE_L_EMBLEME, y - COTE_DE_L_EMBLEME * 0.4)
	_embleme_lueur.size = Vector2(COTE_DE_L_EMBLEME * 2.0, COTE_DE_L_EMBLEME * 1.6)
	y += COTE_DE_L_EMBLEME + 4.0
	_titre.position = Vector2(0, y)
	_titre.size = Vector2(LARGEUR_BOITE, 36)
	y += 38.0
	_sous_titre.position = Vector2(0, y)
	_sous_titre.size = Vector2(LARGEUR_BOITE, 16)
	y += 28.0

	var largeur := LARGEUR_BOITE - 60.0
	if _bouton_continuer.visible:
		_bouton_continuer.deplacer(30, y, largeur, 32)
		y += 38.0
	_bouton_nouvelle_partie.deplacer(30, y, largeur, 32)
	y += 38.0
	_bouton_son.deplacer(30 + largeur / 4.0, y, largeur / 2.0, 26)
	y += 26.0 + 16.0

	_boite.size = Vector2(LARGEUR_BOITE, y)
	_boite.position = Vector2((ecran.x - LARGEUR_BOITE) / 2.0, maxf(8.0, (ecran.y - y) / 2.0))


## Une image lissée (et pas pixelisée), qui ne capte pas la souris.
func _texture_lissee(texture: Texture2D) -> TextureRect:
	var image := TextureRect.new()
	image.texture = texture
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return image


func _au_toucher_nouvelle_partie() -> void:
	if _a_une_partie and not _confirmation_armee:
		_confirmation_armee = true
		_bouton_nouvelle_partie.text = "Effacer la partie ? Cliquer encore"
		return
	nouvelle_partie_demandee.emit()


func _basculer_le_son() -> void:
	if Sons.instance != null:
		Sons.instance.basculer()
	_ecrire_le_son()


func _ecrire_le_son() -> void:
	var coupe := Sons.instance != null and Sons.instance.coupe
	_bouton_son.text = "Son : non" if coupe else "Son : oui"
