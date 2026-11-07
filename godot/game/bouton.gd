class_name Bouton
extends Button
## Un bouton rectangulaire, provisoire (traduction de src/game/Bouton.ts).
##
## Il agit au relâchement et non à l'appui : le joueur peut glisser le doigt
## hors du bouton pour changer d'avis (c'est le comportement normal des
## boutons Godot).

var _choisi := false
var _disponible := true
## La miniature (un sprite) au-dessus du texte, s'il y en a une.
var _icone: TextureRect
## L'animation de surbrillance (tutoriel), ou null.
var _pouls: Tween
var _hauteur_icone: float = 0.0


func _init(libelle: String = "", au_clic: Callable = Callable()) -> void:
	text = libelle
	focus_mode = Control.FOCUS_NONE
	clip_text = true
	add_theme_font_size_override("font_size", Affichage.TAILLE_TEXTE_PETIT)
	_appliquer_le_style()
	if au_clic.is_valid():
		pressed.connect(func() -> void:
			if _disponible:
				Sons.jouer_si_possible("clic")
				au_clic.call()
		)


## Met une miniature au-dessus du texte (le menu de construction montre chaque bâtiment).
## L'image est lissée ; le texte, lui, n'est pas touché.
func ajouter_une_icone(texture: Texture2D, hauteur: float) -> void:
	_hauteur_icone = hauteur
	_icone = TextureRect.new()
	_icone.texture = texture
	_icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icone.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icone.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_icone.offset_top = 2.0
	_icone.offset_bottom = 2.0 + hauteur
	add_child(_icone)
	_appliquer_le_style()


## Replace et redimensionne le bouton.
func deplacer(x: float, y: float, largeur: float, hauteur: float) -> void:
	position = Vector2(x, y)
	size = Vector2(largeur, hauteur)


## Fait pulser le bouton en turquoise (le tutoriel montre ainsi où cliquer), ou arrête.
func surligner(oui: bool) -> void:
	if _pouls != null:
		_pouls.kill()
		_pouls = null
	self_modulate = Color.WHITE
	if not oui:
		return
	_pouls = create_tween().set_loops()
	_pouls.tween_property(self, "self_modulate", Color(0.5, 1.6, 1.5), 0.55).set_trans(Tween.TRANS_SINE)
	_pouls.tween_property(self, "self_modulate", Color.WHITE, 0.55).set_trans(Tween.TRANS_SINE)


func est_surligne() -> bool:
	return _pouls != null


## Met le bouton en évidence quand c'est lui qui est choisi.
func marquer_choisi(choisi: bool) -> void:
	if choisi == _choisi:
		return
	_choisi = choisi
	_appliquer_le_style()


## Grise le bouton quand l'action est impossible.
##
## Il reste à l'écoute du doigt : sinon le toucher traverserait le bouton
## et irait viser une case de la carte cachée derrière lui.
func rendre_disponible(disponible: bool) -> void:
	_disponible = disponible
	modulate.a = 1.0 if disponible else 0.4
	add_theme_color_override("font_color", Affichage.COULEUR_TEXTE if disponible else Affichage.COULEUR_TEXTE_DISCRET)


func _appliquer_le_style() -> void:
	# Un bouton : fond anthracite et fin liseré ; le survol et le choix passent au turquoise.
	var fond := Affichage.COULEUR_BOUTON_CHOISI if _choisi else Affichage.COULEUR_BOUTON
	var bord := Affichage.COULEUR_ACCENT if _choisi else Affichage.COULEUR_BORD_BOUTON
	var normal := Affichage.boite(fond, bord, 1, 2)
	var survol := Affichage.boite(fond.lightened(0.1), Affichage.COULEUR_ACCENT, 1, 2)
	var appui := Affichage.boite(fond.lightened(0.22), Affichage.COULEUR_ACCENT, 1, 2)
	# Avec une miniature, le texte se place dessous.
	for style in [normal, survol, appui]:
		(style as StyleBoxFlat).content_margin_top = 4.0 + _hauteur_icone
		(style as StyleBoxFlat).content_margin_bottom = 2.0
	add_theme_stylebox_override("normal", normal)
	add_theme_stylebox_override("hover", survol)
	add_theme_stylebox_override("pressed", appui)
	add_theme_color_override("font_color", Affichage.COULEUR_TEXTE)
	add_theme_color_override("font_hover_color", Affichage.COULEUR_TEXTE)
	add_theme_color_override("font_pressed_color", Affichage.COULEUR_TEXTE)
