class_name BarreDuHaut
extends Control
## Le haut de l'écran (nuit 3, HUD compact, DESIGN_REFONTE.md §6) : il flotte sur la ville.
##
## - À gauche : l'emblème du Roi Sans-Tête puis les pastilles des ressources (oboles, âmes,
##   offrandes : icône, chiffre, variation du dernier mois) et la pastille de l'impôt (un clic
##   change le taux).
## - À droite : la date et le compte à rebours du sacrifice, la vitesse (pause, ×1, ×2),
##   « Retour » (défaire la dernière action), puis objectifs, journal, aide et menu.
##
## Elle ne décide rien : on lui donne les chiffres, elle prévient quand un bouton est cliqué.
## Le survol d'une pastille ne fait qu'informer (une bulle). Seules les plaques arrêtent la
## souris : entre deux plaques, on clique la carte.

signal vitesse_choisie(vitesse: String)
signal defaire_demande
signal impot_change
signal aide_demandee
signal menu_demande
signal objectifs_demandes
signal journal_demande
## Gardé pour la scène (la hauteur ne change plus, mais la scène se range sur ce signal).
signal taille_changee
## La souris passe sur une pastille : le texte de la bulle, et où elle est.
signal survol_commence(texte: String, rect: Rect2)
signal survol_fini

const MARGE: float = 3.0
const HAUTEUR: float = 26.0
const HAUTEUR_PASTILLE: float = 20.0
const COTE_EMBLEME: float = 26.0
const COTE_ROND: float = 21.0
const ECART: float = 3.0
const VITESSES_AFFICHEES: Array = [["pause", "pause", "Pause (Espace)"], ["x1", "lecture", "Vitesse normale (1)"], ["x2", "rapide", "Vitesse ×2 (2)"]]


## Une pastille de ressource : icône gravée, chiffre, variation du mois (verte ou rouge).
class Pastille:
	extends Panel
	var icone: TextureRect
	var valeur: Label
	var variation: Label
	var details: String = ""

	func _init(nom_icone: String, couleur: Color) -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		add_theme_stylebox_override("panel", ThemeHud.plaque())
		icone = ThemeHud.image_d_icone(nom_icone, 17.0)
		add_child(icone)
		valeur = ThemeHud.texte(Affichage.TEXTE_HUD, couleur)
		valeur.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		add_child(valeur)
		variation = ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
		variation.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		add_child(variation)

	func ecrire(texte: String, delta: int, avec_delta: bool) -> void:
		valeur.text = texte
		if not avec_delta or delta == 0:
			variation.text = ""
		else:
			variation.text = ("+%d" % delta) if delta > 0 else ("%d" % delta)
			variation.add_theme_color_override("font_color", Affichage.ETAT_BON if delta > 0 else Affichage.ETAT_DANGER)

	## La largeur juste nécessaire, à partir de `x`.
	func ranger(x: float, y: float, hauteur: float) -> float:
		icone.position = Vector2(3, (hauteur - icone.size.y) / 2.0)
		valeur.size = Vector2.ZERO
		var lv := valeur.get_combined_minimum_size().x
		valeur.position = Vector2(22, 0)
		valeur.size = Vector2(lv, hauteur)
		variation.size = Vector2.ZERO
		var ld := variation.get_combined_minimum_size().x if variation.text != "" else 0.0
		variation.position = Vector2(22 + lv + 3, 0.5)
		variation.size = Vector2(ld, hauteur)
		var largeur := 22.0 + lv + (ld + 3.0 if ld > 0 else 0.0) + 7.0
		position = Vector2(x, y)
		size = Vector2(largeur, hauteur)
		return largeur


## L'emblème rond du Roi Sans-Tête (sa couronne sur un col vide), dans un médaillon de métal.
class Embleme:
	extends Control
	var _icone: Texture2D = ThemeHud.icone("sacrifice")

	func _draw() -> void:
		var c := size / 2.0
		var r := minf(size.x, size.y) / 2.0
		draw_circle(c + Vector2(0, 1.2), r, Color(0, 0, 0, 0.4))
		draw_circle(c, r, Affichage.HUD_METAL.darkened(0.2))
		draw_circle(c, r - 1.2, Affichage.HUD_ENCRE_PROFONDE)
		draw_circle(c, r - 2.2, Affichage.HUD_ENCRE)
		draw_arc(c, r - 2.6, 0, TAU, 40, Color(Affichage.HUD_OR, 0.55), 0.6, true)
		draw_arc(c, r - 0.6, PI * 1.1, PI * 1.9, 16, Color(Affichage.HUD_OS, 0.6), 0.8, true)
		# Une lueur d'or qui respire derrière le roi, puis le roi qui remplit le médaillon.
		var souffle := 0.22 + 0.08 * sin(Time.get_ticks_msec() / 1000.0 * 1.3)
		var halo := r * 1.5
		draw_texture_rect(Affichage.disque_flou(32), Rect2(c - Vector2(halo, halo), Vector2(halo, halo) * 2.0), false, Color(Affichage.HUD_OR, souffle))
		if _icone != null:
			var cote := r * 1.72
			draw_texture_rect(_icone, Rect2(c - Vector2(cote, cote) / 2.0 + Vector2(0, 0.3), Vector2(cote, cote)), false)

	func _process(_delta: float) -> void:
		queue_redraw()


var _embleme: Embleme
var _oboles: Pastille
var _ames: Pastille
var _offrandes: Pastille
var _bouton_impot: Bouton
var _plaque_date: Panel
var _texte_date: Label
var _texte_sacrifice: Label
var _icone_date: TextureRect
var _plaque_vitesses: Panel
var _boutons_vitesse: Dictionary = {}
var _bouton_defaire: Bouton
var _bouton_objectifs: Bouton
var _bouton_journal: Bouton
var _bouton_aide: Bouton
var _bouton_menu: Bouton
var _largeur_ecran: float = 853.0
var _details_date: String = ""
## Le mois du sacrifice : son compte à rebours pulse (on ne le rate pas).
var _sacrifice_ce_mois := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_embleme = Embleme.new()
	_embleme.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_embleme)

	_oboles = Pastille.new("oboles", Affichage.HUD_OR)
	_ames = Pastille.new("ames", Affichage.HUD_TITRE)
	_offrandes = Pastille.new("offrandes", Color(Affichage.COULEUR_OFFRANDES))
	for p in [_oboles, _ames, _offrandes]:
		var pastille: Pastille = p
		add_child(pastille)
		pastille.mouse_entered.connect(func() -> void: survol_commence.emit(pastille.details, pastille.get_global_rect()))
		pastille.mouse_exited.connect(func() -> void: survol_fini.emit())

	_bouton_impot = Bouton.new("", func() -> void: impot_change.emit())
	_bouton_impot.clip_text = false
	# Comme les autres pastilles : l'icône (posée à la main) puis le texte, serrés à gauche.
	_bouton_impot.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_bouton_impot.marge_gauche = 22.0
	var icone_impot := ThemeHud.image_d_icone("impot", 17.0)
	icone_impot.position = Vector2(3, 1.5)
	_bouton_impot.add_child(icone_impot)
	_bouton_impot.serre()
	_brancher_la_bulle(_bouton_impot, "Impôt des âmes : un clic change le taux (bas, normal, haut).\nPlus haut rapporte plus, mais mécontente.")
	add_child(_bouton_impot)

	_plaque_date = Panel.new()
	_plaque_date.add_theme_stylebox_override("panel", ThemeHud.plaque())
	_plaque_date.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_plaque_date)
	_icone_date = ThemeHud.image_d_icone("date", 15.0)
	_plaque_date.add_child(_icone_date)
	_texte_date = ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TEXTE)
	_texte_date.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_plaque_date.add_child(_texte_date)
	_texte_sacrifice = ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
	_texte_sacrifice.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_plaque_date.add_child(_texte_sacrifice)
	_plaque_date.mouse_entered.connect(func() -> void: survol_commence.emit(_details_date, _plaque_date.get_global_rect()))
	_plaque_date.mouse_exited.connect(func() -> void: survol_fini.emit())

	_plaque_vitesses = Panel.new()
	_plaque_vitesses.add_theme_stylebox_override("panel", ThemeHud.plaque())
	_plaque_vitesses.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_plaque_vitesses)
	for v in VITESSES_AFFICHEES:
		var vitesse: String = v[0]
		var bouton := Bouton.new("", func() -> void: vitesse_choisie.emit(vitesse)).en_rond(v[1])
		_brancher_la_bulle(bouton, v[2])
		_boutons_vitesse[vitesse] = bouton
		add_child(bouton)

	_bouton_defaire = Bouton.new("", func() -> void: defaire_demande.emit()).en_rond("retour")
	_brancher_la_bulle(_bouton_defaire, "Retour : défait la dernière action (Ctrl+Z)")
	add_child(_bouton_defaire)
	_bouton_objectifs = Bouton.new("", func() -> void: objectifs_demandes.emit()).en_rond(ThemeHud.icone("objectifs"))
	_brancher_la_bulle(_bouton_objectifs, "Objectifs et menaces")
	add_child(_bouton_objectifs)
	_bouton_journal = Bouton.new("", func() -> void: journal_demande.emit()).en_rond(ThemeHud.icone("journal"))
	_brancher_la_bulle(_bouton_journal, "Journal des événements")
	add_child(_bouton_journal)
	_bouton_aide = Bouton.new("", func() -> void: aide_demandee.emit()).en_rond(ThemeHud.icone("aide"))
	_brancher_la_bulle(_bouton_aide, "Aide : les règles du royaume")
	add_child(_bouton_aide)
	_bouton_menu = Bouton.new("", func() -> void: menu_demande.emit()).en_rond("menu")
	_brancher_la_bulle(_bouton_menu, "Menu (Échap)")
	add_child(_bouton_menu)


func _brancher_la_bulle(controle: Control, texte: String) -> void:
	controle.mouse_entered.connect(func() -> void: survol_commence.emit(texte, controle.get_global_rect()))
	controle.mouse_exited.connect(func() -> void: survol_fini.emit())
	# Un clic ouvre souvent quelque chose (journal, aide, menu) : la bulle ne doit pas rester dessus.
	if controle is BaseButton:
		(controle as BaseButton).pressed.connect(func() -> void: survol_fini.emit())


## Range tout pour la largeur d'écran actuelle.
func placer(largeur_ecran: float) -> void:
	_largeur_ecran = largeur_ecran
	position = Vector2.ZERO
	size = Vector2(largeur_ecran, hauteur())

	_embleme.position = Vector2(MARGE, MARGE - 1.0)
	_embleme.size = Vector2(COTE_EMBLEME, COTE_EMBLEME)
	var y := MARGE + (COTE_EMBLEME - HAUTEUR_PASTILLE) / 2.0 - 1.0
	var x := MARGE + COTE_EMBLEME + ECART + 1.0
	for p in [_oboles, _ames, _offrandes]:
		x += (p as Pastille).ranger(x, y, HAUTEUR_PASTILLE) + ECART
	_bouton_impot.size = Vector2.ZERO
	var largeur_impot := _bouton_impot.get_combined_minimum_size().x + 3.0
	_bouton_impot.deplacer(x, y, largeur_impot, HAUTEUR_PASTILLE)

	# À droite, de droite à gauche : menu, aide, journal, objectifs | retour | vitesses | date.
	var droite := largeur_ecran - MARGE
	var yr := y + (HAUTEUR_PASTILLE - COTE_ROND) / 2.0
	for b in [_bouton_menu, _bouton_aide, _bouton_journal, _bouton_objectifs]:
		droite -= COTE_ROND
		(b as Bouton).deplacer(droite, yr, COTE_ROND, COTE_ROND)
		droite -= ECART
	droite -= ECART * 2.0
	droite -= COTE_ROND
	_bouton_defaire.deplacer(droite, yr, COTE_ROND, COTE_ROND)
	droite -= ECART * 3.0

	# Les trois vitesses tiennent dans leur plaque (un point de marge tout autour).
	var cote_vitesse := HAUTEUR_PASTILLE - 2.0
	var largeur_vitesses := cote_vitesse * 3.0 + 2.0 * 2.0 + 4.0
	droite -= largeur_vitesses
	_plaque_vitesses.position = Vector2(droite, y)
	_plaque_vitesses.size = Vector2(largeur_vitesses, HAUTEUR_PASTILLE)
	var xv := droite + 2.0
	for v in VITESSES_AFFICHEES:
		(_boutons_vitesse[v[0]] as Bouton).deplacer(xv, y + 1.0, cote_vitesse, cote_vitesse)
		xv += cote_vitesse + 2.0
	droite -= ECART * 2.0

	_texte_date.size = Vector2.ZERO
	_texte_sacrifice.size = Vector2.ZERO
	var ld := _texte_date.get_combined_minimum_size().x
	var ls := _texte_sacrifice.get_combined_minimum_size().x
	var largeur_date := 21.0 + ld + 6.0 + ls + 7.0
	droite -= largeur_date
	_plaque_date.position = Vector2(droite, y)
	_plaque_date.size = Vector2(largeur_date, HAUTEUR_PASTILLE)
	_icone_date.position = Vector2(3, (HAUTEUR_PASTILLE - 15.0) / 2.0)
	_texte_date.position = Vector2(20, 0)
	_texte_date.size = Vector2(ld, HAUTEUR_PASTILLE)
	_texte_sacrifice.position = Vector2(20 + ld + 6.0, 0.5)
	_texte_sacrifice.size = Vector2(ls, HAUTEUR_PASTILLE)


func _process(_delta: float) -> void:
	var t := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * 4.0)
	_texte_sacrifice.modulate = Color(1, 1, 1).lerp(Color(1.6, 1.3, 1.0), t)


## Hauteur occupée en haut de l'écran.
func hauteur() -> float:
	return HAUTEUR + MARGE


## Les rectangles qui arrêtent la souris (pour ne pas viser la carte dessous).
func zones_occupees() -> Array[Rect2]:
	var zones: Array[Rect2] = [_embleme.get_global_rect()]
	for c in [_oboles, _ames, _offrandes, _bouton_impot, _plaque_date, _plaque_vitesses, _bouton_defaire,
			_bouton_objectifs, _bouton_journal, _bouton_aide, _bouton_menu]:
		zones.append((c as Control).get_global_rect())
	return zones


## Les chiffres du haut. `d` : oboles, ames, offrandes (entiers), leurs variations du dernier mois
## (`*_var`, et `avec_variations`), les textes des bulles (`details_*`), `date`, `sacrifice`,
## `sacrifice_proche` (en couleur d'alerte), `impot` (le nom du taux).
func mettre_a_jour(d: Dictionary) -> void:
	var avec: bool = d.get("avec_variations", false)
	_oboles.ecrire("%d" % d["oboles"], d.get("oboles_var", 0), avec)
	_ames.ecrire("%d" % d["ames"], d.get("ames_var", 0), avec)
	_offrandes.ecrire("%d" % d["offrandes"], d.get("offrandes_var", 0), avec)
	_oboles.details = d.get("details_oboles", "")
	_ames.details = d.get("details_ames", "")
	_offrandes.details = d.get("details_offrandes", "")
	_oboles.valeur.add_theme_color_override("font_color", Affichage.ETAT_DANGER if int(d["oboles"]) < 0 else Affichage.HUD_OR)
	_texte_date.text = d["date"]
	_texte_sacrifice.text = d["sacrifice"]
	_texte_sacrifice.add_theme_color_override("font_color", Affichage.ETAT_ATTENTION if d.get("sacrifice_proche", false) else Affichage.HUD_TEXTE_DISCRET)
	_details_date = d.get("details_date", "")
	_sacrifice_ce_mois = d.get("sacrifice_ce_mois", false)
	set_process(_sacrifice_ce_mois)
	if not _sacrifice_ce_mois:
		_texte_sacrifice.modulate = Color.WHITE
	_bouton_impot.text = d["impot"]
	placer(_largeur_ecran)


## Nuit 3 : un nouveau mois a changé les oboles : la variation écrite dans la pastille s'allume puis
## s'apaise (vert : gagné, rouge : perdu). Rien ne déborde de la pastille (la fiche est juste dessous).
func signaler_les_oboles(delta: int) -> void:
	if delta == 0 or not is_inside_tree():
		return
	var v := _oboles.variation
	v.modulate = Color(2.2, 2.2, 2.2)
	v.create_tween().tween_property(v, "modulate", Color.WHITE, 0.9).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)


## Met en évidence la vitesse en cours.
func marquer_la_vitesse(vitesse: String) -> void:
	for cle in _boutons_vitesse:
		(_boutons_vitesse[cle] as Bouton).marquer_choisi(cle == vitesse)


## Grise « Retour » quand il n'y a rien à défaire.
func rendre_le_defaire_disponible(disponible: bool) -> void:
	_bouton_defaire.rendre_disponible(disponible)


func rendre_les_objectifs_disponibles(disponible: bool) -> void:
	_bouton_objectifs.rendre_disponible(disponible)


## Allume le bouton des objectifs ou du journal quand son panneau est ouvert.
func marquer_les_panneaux(objectifs_ouverts: bool, journal_ouvert: bool) -> void:
	_bouton_objectifs.marquer_choisi(objectifs_ouverts)
	_bouton_journal.marquer_choisi(journal_ouvert)
