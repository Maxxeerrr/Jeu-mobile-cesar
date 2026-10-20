class_name Bouton
extends Button
## Un bouton rectangulaire, provisoire (traduction de src/game/Bouton.ts).
##
## Il agit au relâchement et non à l'appui : le joueur peut glisser le doigt
## hors du bouton pour changer d'avis (c'est le comportement normal des
## boutons Godot).

var _choisi := false
var _disponible := true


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


## Replace et redimensionne le bouton.
func deplacer(x: float, y: float, largeur: float, hauteur: float) -> void:
	position = Vector2(x, y)
	size = Vector2(largeur, hauteur)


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
	var fond := Affichage.COULEUR_BOUTON_CHOISI if _choisi else Affichage.COULEUR_BOUTON
	add_theme_stylebox_override("normal", Affichage.boite(fond))
	add_theme_stylebox_override("hover", Affichage.boite(fond.lightened(0.08)))
	add_theme_stylebox_override("pressed", Affichage.boite(fond.lightened(0.2)))
	add_theme_color_override("font_color", Affichage.COULEUR_TEXTE)
	add_theme_color_override("font_hover_color", Affichage.COULEUR_TEXTE)
	add_theme_color_override("font_pressed_color", Affichage.COULEUR_TEXTE)
