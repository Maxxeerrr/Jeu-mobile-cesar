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
signal finances_demandees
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
const LARGEUR_MAX_DE_LA_JAUGE: float = 130.0
const LARGEUR_MIN_DE_LA_JAUGE: float = 60.0
## Nuit 5 : la colère a toujours sa place (avant, elle disparaissait quand la barre manquait de place).
const LARGEUR_DE_LA_JAUGE: float = 92.0
const LARGEUR_MIN_PASTILLE: float = 68.0
## Le bandeau sombre continu derrière toute la barre.
const HAUTEUR_DU_BANDEAU: float = 28.0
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
		# Nuit 5 : une largeur minimale, pour que la barre ne saute pas à chaque mois.
		var largeur := maxf(22.0 + lv + (ld + 3.0 if ld > 0 else 0.0) + 7.0, LARGEUR_MIN_PASTILLE)
		position = Vector2(x, y)
		size = Vector2(largeur, hauteur)
		return largeur


## 2026-11-18 : la jauge de mécontentement, toujours visible entre les ressources et la date (avant, elle
## était tout en bas du panneau des objectifs, souvent hors de l'écran). Le nom et le chiffre en haut,
## la jauge dessous, avec la marque du seuil où l'impôt est refusé. Le survol donne les causes.
class JaugeDuMecontentement:
	extends Panel
	var nom: Label
	var chiffre: Label
	var valeur: int = 0
	var maximum: int = 100
	var seuil: int = 80
	var details: String = ""
	## Le mot entier, et sa forme abrégée quand la jauge est trop étroite pour lui (petite fenêtre : à 1280 × 720
	## il restait « Mécontenteme »). Le survol donne de toute façon le détail.
	const NOM_COMPLET: String = "Colère"
	const NOM_ABREGE: String = "Colère"

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		add_theme_stylebox_override("panel", ThemeHud.plaque())
		nom = ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE)
		nom.text = NOM_COMPLET
		nom.clip_text = true
		add_child(nom)
		chiffre = ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TITRE)
		chiffre.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		add_child(chiffre)

	func ecrire(v: int, m: int, s: int, texte_details: String) -> void:
		valeur = v
		maximum = maxi(m, 1)
		seuil = s
		details = texte_details
		chiffre.text = "%d" % valeur
		# Un chiffre à trois chiffres (100) prend plus de place que « 90 » : on recalcule la place du mot.
		var lc := chiffre.get_combined_minimum_size().x
		nom.size.x = maxf(size.x - lc - 15.0, 0.0)
		_choisir_le_nom()
		var couleur := couleur_de_l_etat()
		chiffre.add_theme_color_override("font_color", couleur.lightened(0.2))
		nom.add_theme_color_override("font_color", couleur.lightened(0.35) if valeur >= seuil else Affichage.HUD_TEXTE)
		queue_redraw()

	## Vert au calme, ambre qui monte, rouge à partir du seuil du refus de l'impôt.
	func couleur_de_l_etat() -> Color:
		if valeur >= seuil:
			return Affichage.ETAT_DANGER
		if valeur <= 0:
			return Affichage.ETAT_BON
		return Affichage.ETAT_ATTENTION.lerp(Affichage.ETAT_DANGER, clampf(float(valeur) / float(seuil), 0.0, 1.0) * 0.6)

	func ranger(x: float, y: float, largeur: float, hauteur: float) -> void:
		position = Vector2(x, y)
		size = Vector2(largeur, hauteur)
		chiffre.size = Vector2.ZERO
		var lc := chiffre.get_combined_minimum_size().x
		chiffre.position = Vector2(largeur - lc - 6.0, -0.5)
		chiffre.size = Vector2(lc, 12)
		nom.position = Vector2(6, -0.5)
		var place := maxf(largeur - lc - 15.0, 0.0)
		nom.size = Vector2(place, 12)
		_choisir_le_nom()
		queue_redraw()

	## Le mot entier tant qu'il tient dans la place laissée par le chiffre, sinon sa forme abrégée.
	func _choisir_le_nom() -> void:
		var police := nom.get_theme_font("font")
		var taille := nom.get_theme_font_size("font_size")
		var largeur_du_mot := police.get_string_size(NOM_COMPLET, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x
		nom.text = NOM_COMPLET if largeur_du_mot <= nom.size.x else NOM_ABREGE

	func _draw() -> void:
		var r := Rect2(6, size.y - 7.0, size.x - 12.0, 3.5)
		draw_rect(r, Affichage.HUD_CREUX)
		var rapport := clampf(float(valeur) / float(maximum), 0.0, 1.0)
		if rapport > 0.0:
			draw_rect(Rect2(r.position, Vector2(r.size.x * rapport, r.size.y)), couleur_de_l_etat())
		var xs := r.position.x + r.size.x * float(seuil) / float(maximum)
		draw_line(Vector2(xs, r.position.y - 1.0), Vector2(xs, r.end.y + 1.0), Affichage.HUD_OS, 1.0)
		draw_rect(r, Affichage.HUD_METAL.darkened(0.2), false, 0.6)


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


var _bandeau: Panel
## Les abscisses des fines séparations d'or entre les groupes du bandeau.
var _separations: Array[float] = []
var _embleme: Embleme
var _oboles: Pastille
var _ames: Pastille
var _offrandes: Pastille
var _bouton_impot: Bouton
var _mecontentement: JaugeDuMecontentement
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
## L'étape « La barre du haut » du tutoriel est en cours : ce dont elle parle brille.
var _montree_par_le_tuto := false
## Refonte du HUD : une pastille rouge « ! » au coin du bouton du journal quand il y a du nouveau à lire.
var _compteur_du_journal: Label
var _non_lus: int = 0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Nuit 5 : un seul bandeau continu, rangé en trois groupes (la ville à gauche, le temps au milieu, les
	# fenêtres à droite), au lieu de plaques de tailles diverses qui flottaient sur la ville.
	_bandeau = Panel.new()
	_bandeau.mouse_filter = Control.MOUSE_FILTER_STOP
	var style := StyleBoxFlat.new()
	style.bg_color = Color(Affichage.HUD_ENCRE_PROFONDE, 0.93)
	style.border_color = Color(Affichage.HUD_OR_SOMBRE, 0.9)
	style.border_width_bottom = 1
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 2)
	_bandeau.add_theme_stylebox_override("panel", style)
	_bandeau.draw.connect(_dessiner_les_separations)
	add_child(_bandeau)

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

	# Nuit 5 : l'ancien bouton de l'impôt devient « Finances » (impôt, taxe du Roi, Colosse dans une fenêtre).
	_bouton_impot = Bouton.new("Finances", func() -> void: finances_demandees.emit())
	_bouton_impot.clip_text = false
	# Comme les autres pastilles : l'icône (posée à la main) puis le texte, serrés à gauche.
	_bouton_impot.alignment = HORIZONTAL_ALIGNMENT_LEFT
	_bouton_impot.marge_gauche = 22.0
	var icone_impot := ThemeHud.image_d_icone("impot", 17.0)
	icone_impot.position = Vector2(3, 1.5)
	_bouton_impot.add_child(icone_impot)
	_bouton_impot.serre()
	_brancher_la_bulle(_bouton_impot, "Finances (F) : l'impôt, la taxe du Roi et le Colosse.")
	add_child(_bouton_impot)

	_mecontentement = JaugeDuMecontentement.new()
	_mecontentement.mouse_entered.connect(func() -> void: survol_commence.emit(_mecontentement.details, _mecontentement.get_global_rect()))
	_mecontentement.mouse_exited.connect(func() -> void: survol_fini.emit())
	add_child(_mecontentement)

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
	# La bulle dit combien de nouvelles attendent (refonte du HUD) : elle est lue au moment du survol.
	_bouton_journal.mouse_entered.connect(func() -> void: survol_commence.emit(_bulle_du_journal(), _bouton_journal.get_global_rect()))
	_bouton_journal.mouse_exited.connect(func() -> void: survol_fini.emit())
	_bouton_journal.pressed.connect(func() -> void: survol_fini.emit())
	add_child(_bouton_journal)
	_compteur_du_journal = ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_ENCRE_PROFONDE)
	_compteur_du_journal.name = "NonLus"
	_compteur_du_journal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_compteur_du_journal.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_compteur_du_journal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_compteur_du_journal.visible = false
	add_child(_compteur_du_journal)
	_bouton_aide = Bouton.new("", func() -> void: aide_demandee.emit()).en_rond(ThemeHud.icone("aide"))
	_brancher_la_bulle(_bouton_aide, "Aide : les règles du jeu")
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

	_bandeau.position = Vector2.ZERO
	_bandeau.size = Vector2(largeur_ecran, HAUTEUR_DU_BANDEAU)
	_separations.clear()
	_embleme.position = Vector2(MARGE, (HAUTEUR_DU_BANDEAU - COTE_EMBLEME) / 2.0)
	_embleme.size = Vector2(COTE_EMBLEME, COTE_EMBLEME)
	var y := (HAUTEUR_DU_BANDEAU - HAUTEUR_PASTILLE) / 2.0
	var x := MARGE + COTE_EMBLEME + ECART + 1.0
	# La ville : or, habitants, nourriture, puis la colère (toujours visible, largeur fixe).
	for p in [_oboles, _ames, _offrandes]:
		x += (p as Pastille).ranger(x, y, HAUTEUR_PASTILLE) + ECART
	_mecontentement.visible = true
	_mecontentement.ranger(x, y, LARGEUR_DE_LA_JAUGE, HAUTEUR_PASTILLE)
	x += LARGEUR_DE_LA_JAUGE + ECART * 2.0
	_separations.append(x - ECART)
	x += ECART
	_bouton_impot.size = Vector2.ZERO
	var largeur_impot := _bouton_impot.get_combined_minimum_size().x + 3.0
	_bouton_impot.deplacer(x, y, largeur_impot, HAUTEUR_PASTILLE)
	var fin_de_la_gauche := x + largeur_impot

	# À droite, de droite à gauche : menu, aide, journal, objectifs | retour | vitesses | date.
	var droite := largeur_ecran - MARGE
	var yr := y + (HAUTEUR_PASTILLE - COTE_ROND) / 2.0
	for b in [_bouton_menu, _bouton_aide, _bouton_journal, _bouton_objectifs]:
		droite -= COTE_ROND
		(b as Bouton).deplacer(droite, yr, COTE_ROND, COTE_ROND)
		droite -= ECART
	_separations.append(droite + ECART * 0.5)
	droite -= ECART * 2.0
	droite -= COTE_ROND
	_bouton_defaire.deplacer(droite, yr, COTE_ROND, COTE_ROND)
	droite -= ECART * 2.0
	if _compteur_du_journal.visible:
		_placer_le_compteur()

	# Le temps, au milieu de l'écran : la date (et la taxe qui approche), puis les trois vitesses.
	var cote_vitesse := HAUTEUR_PASTILLE - 2.0
	var largeur_vitesses := cote_vitesse * 3.0 + 2.0 * 2.0 + 4.0
	_texte_date.size = Vector2.ZERO
	_texte_sacrifice.size = Vector2.ZERO
	var ld := _texte_date.get_combined_minimum_size().x
	var ls := _texte_sacrifice.get_combined_minimum_size().x if _texte_sacrifice.text != "" else 0.0
	var place_du_temps := droite - ECART * 2.0 - (fin_de_la_gauche + ECART * 4.0)
	# Trop étroit pour la taxe qui approche : elle reste dans la bulle de la date (et l'alerte, et Finances).
	_texte_sacrifice.visible = ls > 0.0 and 21.0 + ld + 6.0 + ls + 7.0 + ECART + largeur_vitesses <= place_du_temps
	if not _texte_sacrifice.visible:
		ls = 0.0
	var largeur_date := 21.0 + ld + (6.0 + ls if ls > 0 else 0.0) + 7.0
	var largeur_du_temps := largeur_date + ECART + largeur_vitesses
	var gauche_du_temps := clampf((largeur_ecran - largeur_du_temps) / 2.0, fin_de_la_gauche + ECART * 4.0,
			maxf(droite - ECART * 2.0 - largeur_du_temps, fin_de_la_gauche + ECART * 4.0))
	_plaque_date.position = Vector2(gauche_du_temps, y)
	_plaque_date.size = Vector2(largeur_date, HAUTEUR_PASTILLE)
	_icone_date.position = Vector2(3, (HAUTEUR_PASTILLE - 15.0) / 2.0)
	_texte_date.position = Vector2(20, 0)
	_texte_date.size = Vector2(ld, HAUTEUR_PASTILLE)
	_texte_sacrifice.position = Vector2(20 + ld + 6.0, 0.5)
	_texte_sacrifice.size = Vector2(ls, HAUTEUR_PASTILLE)
	var xv := gauche_du_temps + largeur_date + ECART
	_plaque_vitesses.position = Vector2(xv, y)
	_plaque_vitesses.size = Vector2(largeur_vitesses, HAUTEUR_PASTILLE)
	xv += 2.0
	for v in VITESSES_AFFICHEES:
		(_boutons_vitesse[v[0]] as Bouton).deplacer(xv, y + 1.0, cote_vitesse, cote_vitesse)
		xv += cote_vitesse + 2.0
	_separations.append(gauche_du_temps - ECART * 2.0)
	_separations.append(gauche_du_temps + largeur_du_temps + ECART * 2.0)
	_bandeau.queue_redraw()


## Les fines séparations d'or entre les groupes du bandeau.
func _dessiner_les_separations() -> void:
	for xs in _separations:
		_bandeau.draw_line(Vector2(xs, 6.0), Vector2(xs, HAUTEUR_DU_BANDEAU - 6.0), Color(Affichage.HUD_OR_SOMBRE, 0.7), 1.0)


func _process(_delta: float) -> void:
	if _sacrifice_ce_mois:
		var t := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * 4.0)
		_texte_sacrifice.modulate = Color(1, 1, 1).lerp(Color(1.6, 1.3, 1.0), t)
	if _montree_par_le_tuto:
		# Même turquoise que les boutons que le tutoriel fait pulser (Bouton.surligner).
		var lueur := Color.WHITE.lerp(Color(0.6, 1.5, 1.4), 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * PI / 0.55))
		for c: Control in _ce_que_montre_le_tuto():
			c.modulate = lueur


## Audit du 2026-11-25 : l'étape « La barre du haut » du tutoriel fait briller l'or, les habitants, la nourriture,
## le bouton de l'impôt et la jauge de colère (affichage seul).
func montrer_pour_le_tuto(oui: bool) -> void:
	if oui == _montree_par_le_tuto:
		return
	_montree_par_le_tuto = oui
	set_process(_sacrifice_ce_mois or _montree_par_le_tuto)
	_bouton_impot.surligner(oui)
	if not oui:
		for c: Control in _ce_que_montre_le_tuto():
			c.modulate = Color.WHITE


func est_montree_par_le_tuto() -> bool:
	return _montree_par_le_tuto


func _ce_que_montre_le_tuto() -> Array[Control]:
	return [_oboles, _ames, _offrandes, _mecontentement]


## Hauteur occupée en haut de l'écran.
func hauteur() -> float:
	return HAUTEUR_DU_BANDEAU


## Les rectangles qui arrêtent la souris (pour ne pas viser la carte dessous) : tout le bandeau.
func zones_occupees() -> Array[Rect2]:
	var zones: Array[Rect2] = [_bandeau.get_global_rect(), _embleme.get_global_rect()]
	for c in [_oboles, _ames, _offrandes, _bouton_impot, _plaque_date, _plaque_vitesses, _bouton_defaire,
			_bouton_objectifs, _bouton_journal, _bouton_aide, _bouton_menu]:
		zones.append((c as Control).get_global_rect())
	if _mecontentement.visible:
		zones.append(_mecontentement.get_global_rect())
	return zones


## Les chiffres du haut. `d` : oboles, ames, offrandes (entiers), leurs variations du dernier mois
## (`*_var`, et `avec_variations`), les textes des bulles (`details_*`), `date`, `sacrifice`,
## `sacrifice_proche` (en couleur d'alerte), `impot` (le nom du taux).
func mettre_a_jour(d: Dictionary) -> void:
	var avec: bool = d.get("avec_variations", false)
	_oboles.ecrire(Aide._milliers(int(d["oboles"])), d.get("oboles_var", 0), avec)
	# Audit PC (2026-12-01) : seule la variation de l'or reste écrite (le revenu du mois) ; celles des habitants et
	# de la nourriture passent dans la bulle, au survol (sur téléphone, il n'y avait pas de survol).
	_ames.ecrire(Aide._milliers(int(d["ames"])), 0, false)
	_offrandes.ecrire(Aide._milliers(int(d["offrandes"])), 0, false)
	_oboles.details = d.get("details_oboles", "")
	_ames.details = _avec_la_variation(String(d.get("details_ames", "")), int(d.get("ames_var", 0)), avec)
	_offrandes.details = _avec_la_variation(String(d.get("details_offrandes", "")), int(d.get("offrandes_var", 0)), avec)
	_oboles.valeur.add_theme_color_override("font_color", Affichage.ETAT_DANGER if int(d["oboles"]) < 0 else Affichage.HUD_OR)
	_texte_date.text = d["date"]
	_texte_sacrifice.text = d["sacrifice"]
	_texte_sacrifice.add_theme_color_override("font_color", Affichage.ETAT_ATTENTION if d.get("sacrifice_proche", false) else Affichage.HUD_TEXTE_DISCRET)
	_details_date = d.get("details_date", "")
	_sacrifice_ce_mois = d.get("sacrifice_ce_mois", false)
	set_process(_sacrifice_ce_mois or _montree_par_le_tuto)
	if not _sacrifice_ce_mois:
		_texte_sacrifice.modulate = Color.WHITE
	_mecontentement.ecrire(d.get("mecontentement", 0), d.get("mecontentement_max", DonneesEconomie.MECONTENTEMENT_MAXIMUM),
			d.get("mecontentement_seuil", DonneesEconomie.SEUIL_DE_REFUS_DE_L_IMPOT), d.get("details_mecontentement", ""))
	placer(_largeur_ecran)


## La bulle d'une pastille, avec sa variation du dernier mois en tête (« Le mois dernier : +40 »).
static func _avec_la_variation(details: String, variation: int, avec: bool) -> String:
	if not avec or variation == 0:
		return details
	var ligne := "Le mois dernier : %s" % (("+%s" if variation > 0 else "−%s") % Aide._milliers(absi(variation)))
	return ligne if details == "" else "%s
%s" % [ligne, details]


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


## Mission 2 : un sceau attend son étage et le panneau des objectifs est fermé : son bouton pulse (là est « Bâtir »).
func appeler_vers_les_objectifs(oui: bool) -> void:
	if _bouton_objectifs.est_surligne() != oui and _bouton_objectifs.is_inside_tree():
		_bouton_objectifs.surligner(oui)


func objectifs_appelles() -> bool:
	return _bouton_objectifs.est_surligne()


func rendre_les_objectifs_disponibles(disponible: bool) -> void:
	_bouton_objectifs.rendre_disponible(disponible)


## Des nouvelles non lues au journal : une pastille rouge « ! » au coin de son bouton (choix de Max, 2026-11-24 :
## pas de nombre). Elle disparaît quand la liste est ouverte (`nombre` à 0). `gravite` n'est plus utilisée.
func marquer_les_non_lus(nombre: int, _gravite: String = "") -> void:
	_non_lus = nombre
	_compteur_du_journal.visible = nombre > 0
	if nombre <= 0:
		return
	_compteur_du_journal.text = "!"
	var style := StyleBoxFlat.new()
	style.bg_color = Affichage.ETAT_DANGER
	style.border_color = Affichage.HUD_ENCRE_PROFONDE
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 0
	style.content_margin_right = 0
	style.content_margin_top = 0
	style.content_margin_bottom = 0
	_compteur_du_journal.add_theme_stylebox_override("normal", style)
	_compteur_du_journal.add_theme_color_override("font_color", Color.WHITE)
	_placer_le_compteur()


## La pastille « ! » est-elle affichée ? (Pour les tests.)
func a_des_non_lus() -> bool:
	return _compteur_du_journal.visible


func _bulle_du_journal() -> String:
	if _non_lus <= 0:
		return "Journal des événements"
	return "Journal des événements : du nouveau à lire"


## Au coin haut droit du bouton du journal, débordant un peu.
func _placer_le_compteur() -> void:
	_compteur_du_journal.size = Vector2.ZERO
	var taille := _compteur_du_journal.get_combined_minimum_size()
	# Un rond : aussi large que haut.
	taille = Vector2.ONE * maxf(taille.x, taille.y)
	_compteur_du_journal.size = taille
	var coin := _bouton_journal.position + Vector2(COTE_ROND, 0)
	_compteur_du_journal.position = Vector2(roundf(coin.x - taille.x * 0.6), roundf(coin.y - taille.y * 0.35))


## Allume le bouton des objectifs ou du journal quand son panneau est ouvert.
func marquer_les_panneaux(objectifs_ouverts: bool, journal_ouvert: bool) -> void:
	_bouton_objectifs.marquer_choisi(objectifs_ouverts)
	_bouton_journal.marquer_choisi(journal_ouvert)
