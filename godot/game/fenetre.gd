class_name Fenetre
extends Control
## Une fenêtre de l'interface (nuit 3) : un voile sombre sur tout l'écran (il arrête la souris),
## et au milieu un panneau d'ardoise à coins d'os avec un titre turquoise, un filet d'or, puis
## son contenu. Elle s'ouvre et se ferme en fondu. Échap (géré par la scène) demande le retour
## (signal `retour_demande`).
##
## Menus de pause, options, crédits et confirmation en héritent : une seule construction.

signal retour_demande

const DUREE_DU_FONDU: float = 0.18
const MARGE: float = 12.0
const HAUTEUR_BOUTON: float = 24.0
const ECART_BOUTONS: float = 5.0

var largeur: float = 230.0
var voile: ColorRect
var panneau: Panel
var titre: Label
var contenu: VBoxContainer
var _fondu: Tween


func _init(texte_du_titre: String = "", largeur_voulue: float = 230.0) -> void:
	largeur = largeur_voulue
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	voile = ColorRect.new()
	voile.color = Color(0.01, 0.03, 0.04, 0.6)
	voile.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(voile)
	panneau = Panel.new()
	# Opaque : une fenêtre ouverte par-dessus une autre (options sur la pause) ne la laisse pas transparaître.
	var style := ThemeHud.panneau(true)
	style.fond_haut = Affichage.HUD_ENCRE
	style.fond_bas = Affichage.HUD_ENCRE_PROFONDE
	panneau.add_theme_stylebox_override("panel", style)
	add_child(panneau)
	titre = ThemeHud.texte(Affichage.TEXTE_HUD_TITRE, Affichage.HUD_TITRE)
	titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titre.text = texte_du_titre
	panneau.add_child(titre)
	panneau.draw.connect(_dessiner_le_filet)
	contenu = VBoxContainer.new()
	contenu.add_theme_constant_override("separation", int(ECART_BOUTONS))
	panneau.add_child(contenu)


func _dessiner_le_filet() -> void:
	if titre.text == "":
		return
	var y := MARGE + 22.0
	var milieu := largeur / 2.0
	panneau.draw_line(Vector2(MARGE + 10.0, y), Vector2(largeur - MARGE - 10.0, y), Color(Affichage.HUD_OR, 0.55), 0.8, true)
	var s := 2.4
	var c := Vector2(milieu, y)
	panneau.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -s), c + Vector2(s, 0), c + Vector2(0, s), c + Vector2(-s, 0)]), Affichage.HUD_OR)


## Ajoute un bouton au contenu (le clavier peut le choisir).
func ajouter_un_bouton(texte: String, au_clic: Callable, est_principal: bool = false) -> Bouton:
	var bouton := Bouton.new(texte, au_clic).accepter_le_clavier()
	bouton.add_theme_font_size_override("font_size", Affichage.TEXTE_HUD + 1)
	bouton.custom_minimum_size = Vector2(0, HAUTEUR_BOUTON)
	if est_principal:
		bouton.principal()
	contenu.add_child(bouton)
	return bouton


## Un peu d'air dans le contenu (avant les boutons, par exemple).
func ajouter_un_espace(hauteur: float = 6.0) -> void:
	var espace := Control.new()
	espace.custom_minimum_size = Vector2(1, hauteur)
	espace.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contenu.add_child(espace)


## Ajoute un texte au contenu.
func ajouter_un_texte(texte: String, taille: int = Affichage.TEXTE_HUD, couleur: Color = Affichage.HUD_TEXTE) -> Label:
	var etiquette := ThemeHud.texte(taille, couleur)
	etiquette.text = texte
	etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiquette.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiquette.custom_minimum_size = Vector2(largeur - MARGE * 2.0, 0)
	contenu.add_child(etiquette)
	return etiquette


func ouvrir(ecran: Vector2) -> void:
	# Rouverte pendant son fondu de fermeture : elle est de nouveau ouverte pour le jeu.
	_fermee_logiquement = false
	if not visible:
		Sons.jouer_si_possible("fenetre_ouvre")
	visible = true
	placer(ecran)
	if _fondu != null:
		_fondu.kill()
	modulate.a = 0.0
	panneau.scale = Vector2(0.97, 0.97)
	_fondu = create_tween().set_parallel()
	_fondu.tween_property(self, "modulate:a", 1.0, DUREE_DU_FONDU)
	_fondu.tween_property(panneau, "scale", Vector2.ONE, DUREE_DU_FONDU).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	donner_le_focus()


## Le premier bouton reçoit le focus du clavier (Entrée le valide).
## Le bouton qui reçoit le focus à l'ouverture (Entrée l'active) ; null : le premier bouton visible.
var bouton_du_focus: Bouton = null


func donner_le_focus() -> void:
	if bouton_du_focus != null and bouton_du_focus.visible:
		bouton_du_focus.grab_focus()
		return
	for enfant in contenu.get_children():
		if enfant is Bouton and (enfant as Bouton).visible:
			(enfant as Bouton).grab_focus()
			return


func fermer() -> void:
	if not visible:
		return
	Sons.jouer_si_possible("fenetre_ferme")
	if _fondu != null:
		_fondu.kill()
	_fondu = create_tween()
	_fondu.tween_property(self, "modulate:a", 0.0, DUREE_DU_FONDU * 0.8)
	_fondu.tween_callback(func() -> void: visible = false)
	# Visible jusqu'au bout du fondu, mais déjà « fermée » pour le jeu.
	_fermee_logiquement = true


var _fermee_logiquement := false


## Ouverte pour le jeu (une fenêtre en train de s'effacer ne compte plus).
func est_ouverte() -> bool:
	return visible and not _fermee_logiquement


func _notification(quoi: int) -> void:
	if quoi == NOTIFICATION_VISIBILITY_CHANGED and visible:
		_fermee_logiquement = false


func placer(ecran: Vector2) -> void:
	position = Vector2.ZERO
	size = ecran
	voile.size = ecran
	# Nuit 5 : la fenêtre s'élargit si son contenu est plus large qu'elle (les Options débordaient à droite).
	largeur = maxf(largeur, contenu.get_combined_minimum_size().x + MARGE * 2.0)
	titre.position = Vector2(MARGE, MARGE - 2.0)
	titre.size = Vector2(largeur - MARGE * 2.0, 22.0)
	var haut_du_contenu := MARGE + (30.0 if titre.text != "" else 0.0)
	contenu.position = Vector2(MARGE, haut_du_contenu)
	contenu.size = Vector2(largeur - MARGE * 2.0, 0)
	var hauteur := haut_du_contenu + contenu.get_combined_minimum_size().y + MARGE
	panneau.size = Vector2(largeur, hauteur)
	panneau.position = ((ecran - panneau.size) / 2.0).round()
	panneau.pivot_offset = panneau.size / 2.0

