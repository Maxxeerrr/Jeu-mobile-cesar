class_name BarreDuHaut
extends Panel
## La barre du haut (traduction de src/game/BarreDuHaut.ts).
##
## - Une seule ligne : date, deniers, habitants, blé, tribut et imprévus du
##   mois à gauche ; taux d'impôt, pause, vitesses, « Retour » et « ? » à droite.
## - Les détails (objectif, mécontentement, travailleurs, entretien) s'ouvrent
##   en dessous au survol de la date, ou d'un clic dessus (un second clic les
##   referme). Ils s'ouvrent aussi tout seuls en cas d'alerte.
##
## Elle ne décide rien : on lui donne le texte à écrire, elle prévient quand un
## bouton est cliqué. Son fond arrête la souris : un clic dans la barre ne
## « traverse » pas vers la carte.

signal vitesse_choisie(vitesse: String)
signal defaire_demande
signal impot_change
signal aide_demandee
## La ligne des détails vient d'apparaître ou de disparaître (la fiche et la
## bulle du tutoriel se rangent en dessous).
signal taille_changee

const ECART: float = 2.0
const HAUTEUR_BOUTON: float = Affichage.HAUTEUR_LIGNE_BOUTONS - ECART * 2.0
const LARGEUR_VITESSE: float = 42.0
const LARGEUR_RETOUR: float = 54.0
const LARGEUR_IMPOT: float = 86.0
const LARGEUR_AIDE: float = 26.0
## Plus petit que cela, le texte devient illisible : on le coupe plutôt que de le rétrécir davantage.
const TAILLE_MINIMALE_DU_TEXTE: int = 7
const VITESSES_AFFICHEES: Array = [["pause", "Pause"], ["x1", "×1"], ["x2", "×2"]]

var _texte: RichTextLabel
var _texte_finances: Label
var _bouton_impot: Bouton
var _boutons_vitesse: Dictionary = {}
var _bouton_defaire: Bouton
var _bouton_aide: Bouton
## Le joueur a cliqué la date pour voir les détails.
var _details_demandes := false
## La souris est sur la date.
var _details_survoles := false
var _alerte := false
var _largeur_ecran: float = 640.0


func _init() -> void:
	add_theme_stylebox_override("panel", Affichage.boite_de_barre(Affichage.COULEUR_FOND_BARRE, true))
	mouse_filter = Control.MOUSE_FILTER_STOP

	# La ligne principale est en couleurs (les ressources) : un texte riche, sans défilement.
	_texte = RichTextLabel.new()
	_texte.bbcode_enabled = true
	_texte.scroll_active = false
	_texte.fit_content = false
	_texte.autowrap_mode = TextServer.AUTOWRAP_OFF
	_texte.clip_contents = true
	_texte.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_texte.add_theme_font_size_override("normal_font_size", Affichage.TAILLE_TEXTE_PETIT)
	_texte.add_theme_color_override("default_color", Affichage.COULEUR_TEXTE)
	_texte.position = Vector2(ECART * 3.0, 6.0)
	_texte.size.y = Affichage.HAUTEUR_LIGNE_BOUTONS - 6.0
	add_child(_texte)

	_texte_finances = Affichage.texte(Affichage.TAILLE_TEXTE_PETIT)
	_texte_finances.position = Vector2(ECART * 3.0, Affichage.HAUTEUR_LIGNE_BOUTONS)
	_texte_finances.size.y = Affichage.HAUTEUR_LIGNE_FINANCES
	_texte_finances.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_texte_finances.clip_text = true
	_texte_finances.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	add_child(_texte_finances)

	_bouton_impot = Bouton.new("", func() -> void: impot_change.emit())
	add_child(_bouton_impot)

	for v in VITESSES_AFFICHEES:
		var vitesse: String = v[0]
		var bouton := Bouton.new(v[1], func() -> void: vitesse_choisie.emit(vitesse))
		_boutons_vitesse[vitesse] = bouton
		add_child(bouton)

	_bouton_defaire = Bouton.new("Retour", func() -> void: defaire_demande.emit())
	add_child(_bouton_defaire)

	_bouton_aide = Bouton.new("?", func() -> void: aide_demandee.emit())
	add_child(_bouton_aide)

	_texte_finances.visible = false


## Range les boutons pour la largeur d'écran actuelle.
func placer(largeur_ecran: float) -> void:
	_largeur_ecran = largeur_ecran
	position = Vector2.ZERO
	size = Vector2(largeur_ecran, hauteur())

	var droite := largeur_ecran - ECART

	droite -= LARGEUR_AIDE
	_bouton_aide.deplacer(droite, ECART, LARGEUR_AIDE, HAUTEUR_BOUTON)
	droite -= ECART

	droite -= LARGEUR_RETOUR
	_bouton_defaire.deplacer(droite, ECART, LARGEUR_RETOUR, HAUTEUR_BOUTON)

	# On range de droite à gauche : ×2, ×1, puis pause.
	droite -= ECART * 3.0
	var inverse := VITESSES_AFFICHEES.duplicate()
	inverse.reverse()
	for v in inverse:
		droite -= LARGEUR_VITESSE
		(_boutons_vitesse[v[0]] as Bouton).deplacer(droite, ECART, LARGEUR_VITESSE, HAUTEUR_BOUTON)
		droite -= ECART

	droite -= ECART * 2.0 + LARGEUR_IMPOT
	_bouton_impot.deplacer(droite, ECART, LARGEUR_IMPOT, HAUTEUR_BOUTON)

	_texte.size.x = droite - _texte.position.x - ECART
	_ajuster_la_taille_du_texte()
	_texte_finances.size.x = largeur_ecran - _texte_finances.position.x - ECART


## Hauteur de la barre : la ligne des détails s'ajoute (par-dessus la carte)
## en cas d'alerte, ou quand le joueur touche la date.
func hauteur() -> float:
	return Affichage.HAUTEUR_BARRE_HAUT + (Affichage.HAUTEUR_LIGNE_FINANCES if _texte_finances.visible else 0.0)


## Cliquer la date (hors boutons) montre ou cache les détails ; la survoler
## les montre le temps du survol.
func _gui_input(evenement: InputEvent) -> void:
	if evenement is InputEventMouseButton:
		var clic := evenement as InputEventMouseButton
		if clic.button_index == MOUSE_BUTTON_LEFT and not clic.pressed and clic.position.y < Affichage.HAUTEUR_BARRE_HAUT:
			_details_demandes = not _details_demandes
			_appliquer_les_details()
	elif evenement is InputEventMouseMotion:
		var point := (evenement as InputEventMouseMotion).position
		# Sur la ligne de la date, ou déjà sur les détails ouverts en dessous.
		var sur_la_date := point.x < _texte.position.x + _texte.size.x or point.y >= Affichage.HAUTEUR_BARRE_HAUT
		if sur_la_date != _details_survoles:
			_details_survoles = sur_la_date
			_appliquer_les_details()


func _notification(quoi: int) -> void:
	if quoi == NOTIFICATION_MOUSE_EXIT and _details_survoles:
		_details_survoles = false
		_appliquer_les_details()


func _appliquer_les_details() -> void:
	var avant := hauteur()
	_texte_finances.visible = _alerte or _details_demandes or _details_survoles
	size = Vector2(_largeur_ecran, hauteur())
	if not is_equal_approx(avant, hauteur()):
		taille_changee.emit()


## La ligne principale, en couleur d'alerte si le tribut approche ou si un
## imprévu vient de frapper.
func ecrire(texte: String, alerte: bool = false) -> void:
	# En alerte, tout le texte passe en couleur d'alerte : on retire les couleurs des ressources.
	_texte.text = Affichage.sans_couleur(texte) if alerte else texte
	_texte.add_theme_color_override("default_color", Affichage.COULEUR_TEXTE_ALERTE if alerte else Affichage.COULEUR_TEXTE)
	_ajuster_la_taille_du_texte()


## Le texte rétrécit (jusqu'à un minimum) quand il est trop long pour la place disponible :
## un texte coupé net cacherait justement les alertes, qui sont à la fin.
func _ajuster_la_taille_du_texte() -> void:
	var taille := Affichage.TAILLE_TEXTE_PETIT
	_texte.add_theme_font_size_override("normal_font_size", taille)
	while taille > TAILLE_MINIMALE_DU_TEXTE and _texte.get_content_width() > _texte.size.x:
		taille -= 1
		_texte.add_theme_font_size_override("normal_font_size", taille)


## La deuxième ligne, en couleur d'alerte si la ville est en danger.
func ecrire_les_finances(texte: String, alerte: bool) -> void:
	_texte_finances.text = texte
	_alerte = alerte
	_appliquer_les_details()
	_texte_finances.add_theme_color_override("font_color", Affichage.COULEUR_TEXTE_ALERTE if alerte else Affichage.COULEUR_TEXTE)


## Le libellé du bouton d'impôt, par exemple « Impôt : Normal ».
func ecrire_l_impot(libelle: String) -> void:
	_bouton_impot.text = libelle


## Met en évidence la vitesse en cours.
func marquer_la_vitesse(vitesse: String) -> void:
	for cle in _boutons_vitesse:
		(_boutons_vitesse[cle] as Bouton).marquer_choisi(cle == vitesse)


## Grise « Retour » quand il n'y a rien à défaire.
func rendre_le_defaire_disponible(disponible: bool) -> void:
	_bouton_defaire.rendre_disponible(disponible)
