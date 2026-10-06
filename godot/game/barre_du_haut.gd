class_name BarreDuHaut
extends Panel
## La barre du haut, sur deux lignes (traduction de src/game/BarreDuHaut.ts).
##
## - En haut : date, deniers, habitants et blé à gauche ; taux d'impôt, pause,
##   vitesses et « Retour » à droite.
## - En dessous : mécontentement, dépenses du mois et tribut, qui passent en
##   couleur d'alerte quand la ville est en danger.
##
## Elle ne décide rien : on lui donne le texte à écrire, elle prévient quand un
## bouton est touché. Son fond arrête le doigt : un toucher dans la barre ne
## « traverse » pas vers la carte.

signal vitesse_choisie(vitesse: String)
signal defaire_demande
signal impot_change

const ECART: float = 4.0
const HAUTEUR_BOUTON: float = Affichage.HAUTEUR_LIGNE_BOUTONS - ECART * 2.0
const LARGEUR_VITESSE: float = 48.0
const LARGEUR_RETOUR: float = 96.0
const LARGEUR_IMPOT: float = 120.0
const VITESSES_AFFICHEES: Array = [["pause", "Pause"], ["x1", "×1"], ["x2", "×2"]]

var _texte: Label
var _texte_finances: Label
var _bouton_impot: Bouton
var _boutons_vitesse: Dictionary = {}
var _bouton_defaire: Bouton


func _init() -> void:
	add_theme_stylebox_override("panel", Affichage.boite(Affichage.COULEUR_FOND_BARRE))
	mouse_filter = Control.MOUSE_FILTER_STOP

	_texte = Affichage.texte(Affichage.TAILLE_TEXTE_PETIT)
	_texte.clip_text = true
	_texte.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	_texte.position = Vector2(ECART * 3.0, 0)
	_texte.size.y = Affichage.HAUTEUR_LIGNE_BOUTONS
	_texte.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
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


## Range les boutons pour la largeur d'écran actuelle.
func placer(largeur_ecran: float) -> void:
	position = Vector2.ZERO
	size = Vector2(largeur_ecran, Affichage.HAUTEUR_BARRE_HAUT)

	var droite := largeur_ecran - ECART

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
	_texte_finances.size.x = largeur_ecran - _texte_finances.position.x - ECART


func ecrire(texte: String) -> void:
	_texte.text = texte


## La deuxième ligne, en couleur d'alerte si la ville est en danger.
func ecrire_les_finances(texte: String, alerte: bool) -> void:
	_texte_finances.text = texte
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
