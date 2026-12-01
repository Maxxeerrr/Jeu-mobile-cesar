class_name BandeauDesAlertes
extends Control
## Le bandeau des alertes (2026-11-18) : au centre, juste sous la barre du haut, les dangers **en cours**
## (disette et son compte à rebours, dette, feux, impôt refusé, quartiers exposés à la contagion d'oubli).
## Une alerte reste tant que le danger dure (les pastilles du journal, elles, racontent ce qui s'est passé
## et s'effacent). Les plus graves d'abord, trois au plus ; le survol explique et dit quoi faire, un clic
## montre l'endroit sur la carte (une case après l'autre, à chaque clic).
##
## Il ne décide rien : la scène lui donne la liste (TableauDeBord.alertes, lue dans la simulation).

## Le joueur veut voir une case d'une alerte.
signal case_demandee(case_: Vector2i)
## La souris passe sur une alerte : le texte de la bulle, et où elle est.
signal survol_commence(texte: String, rect: Rect2)
signal survol_fini
## Nuit 5 : le bouton d'une alerte (par exemple « Reconstruire »).
signal action_demandee(cle: String)
## Nuit 5 : un danger qui n'était pas là vient d'apparaître (la scène joue un son).
signal nouveau_danger
## 2026-12-01 : le bouton « +N » veut la fenêtre de toutes les alertes.
signal toutes_demandees
## 2026-12-01 : le joueur regarde une alerte (survol, ou clic plus long) : la scène montre ses marques sur la carte.
signal alerte_regardee(cle: String, secondes: float)

## 2026-12-01 (Max : « toutes les infos sont à l'écran ») : 2 à l'écran ; les autres dans la fenêtre « Alertes ».
const ALERTES_MAX: int = 2
const LARGEUR_MAX: float = 300.0
const ECART: float = 2.0

## Les alertes affichées : { cle, noeud: PanelContainer, cases, gravite }.
var _affichees: Array[Dictionary] = []
## Pour chaque alerte (par sa clé), la prochaine case à montrer au clic.
var _prochaine_case: Dictionary = {}
var _ecran := Vector2(853.33, 480)
var _haut: float = 29.0
## Ce qui est affiché (pour ne rien refaire si rien ne change), et si la souris est sur une alerte.
var _signature_affichee: String = ""
var _survolee := false
## Les clés de toutes les alertes de la dernière liste (montrées ou non), pour ne sonner qu'une fois par danger.
var _cles_connues: Array[String] = []
## Le temps qu'une alerte nouvelle met à s'apaiser (secondes).
const DUREE_DE_L_ECLAT: float = 1.2


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## `alertes` : [{ cle, texte, gravite, details, cases }], les plus graves d'abord.
## Refonte du HUD (2026-11-24) : rien n'est refait si rien n'a changé (avant, le bandeau était refait à chaque
## pose : il clignotait et la bulle restait orpheline) ; une alerte qui n'était pas là s'éclaire une fois.
func mettre_a_jour(alertes: Array[Dictionary]) -> void:
	var signature := _signature(alertes)
	if signature == _signature_affichee:
		return
	_signature_affichee = signature
	var cles_d_avant: Array[String] = []
	for a in _affichees:
		cles_d_avant.append(String(a["cle"]))
		(a["noeud"] as Node).queue_free()
	_affichees.clear()
	# La bulle d'une alerte refaite s'efface (sinon elle resterait sans alerte dessous).
	if _survolee:
		_survolee = false
		survol_fini.emit()
	# Un danger nouveau sonne, même s'il n'a pas de place à l'écran.
	for a in alertes:
		if a["gravite"] == TableauDeBord.ALERTE_DANGER and not cles_d_avant.has(String(a["cle"])) and not _cles_connues.has(String(a["cle"])):
			nouveau_danger.emit()
			break
	_cles_connues.clear()
	for a in alertes:
		_cles_connues.append(String(a["cle"]))
	var montrees := alertes.slice(0, ALERTES_MAX)
	for i in montrees.size():
		var a: Dictionary = montrees[i]
		var details := String(a["details"])
		var noeud := _fabriquer(String(a["texte"]), String(a["gravite"]), details, a["cle"], a["cases"], String(a.get("action", "")))
		var eclat := 0.0 if cles_d_avant.has(String(a["cle"])) else 1.0
		_affichees.append({"cle": a["cle"], "noeud": noeud, "cases": a["cases"], "gravite": a["gravite"], "eclat": eclat})
	if alertes.size() > ALERTES_MAX:
		var reste := alertes.size() - ALERTES_MAX
		var p := PanelContainer.new()
		p.name = "Alerte_plus"
		var style := ThemeHud.bulle()
		style.content_margin_left = 4
		style.content_margin_right = 4
		style.content_margin_top = 1
		style.content_margin_bottom = 1
		p.add_theme_stylebox_override("panel", style)
		var bouton := Bouton.new("+%d autre%s alerte%s : tout voir" % [reste, "s" if reste > 1 else "", "s" if reste > 1 else ""],
				func() -> void: toutes_demandees.emit())
		bouton.name = "ToutesLesAlertes"
		bouton.custom_minimum_size.y = 16
		p.add_child(bouton)
		add_child(p)
		_affichees.append({"cle": "_plus", "noeud": p, "cases": [], "gravite": TableauDeBord.ALERTE_ATTENTION, "eclat": 0.0})
	_ranger()


func _signature(alertes: Array[Dictionary]) -> String:
	var morceaux: Array[String] = []
	for a in alertes:
		morceaux.append("%s|%s|%s|%s|%s|%s" % [a["cle"], a["texte"], a["gravite"], a["details"], a["cases"], a.get("action", "")])
	return "\n".join(morceaux)


## Une alerte vient-elle d'apparaître (elle s'éclaire encore) ? Pour les tests.
func s_eclaire(cle: String) -> bool:
	for a in _affichees:
		if a["cle"] == cle:
			return float(a.get("eclat", 0.0)) > 0.0
	return false


func _fabriquer(texte: String, gravite: String, details: String, cle: String, cases: Array, action: String = "") -> PanelContainer:
	var p := PanelContainer.new()
	p.name = "Alerte_" + cle
	var style := ThemeHud.bulle()
	style.content_margin_left = 12
	style.content_margin_right = 8
	style.content_margin_top = 2
	style.content_margin_bottom = 3
	p.add_theme_stylebox_override("panel", style)
	p.mouse_filter = Control.MOUSE_FILTER_STOP
	var couleur := Journal.couleur_de(gravite)
	var etiquette := ThemeHud.texte(Affichage.TEXTE_HUD, couleur.lightened(0.45))
	etiquette.text = texte
	etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# Nuit 5 : « › » dit qu'un clic montre l'endroit ; une alerte peut aussi porter un bouton (reconstruire).
	if not cases.is_empty():
		etiquette.text += "  ›"
	# Une seule ligne si le texte tient, sinon il passe à la ligne à LARGEUR_MAX (mesuré avec le « › »).
	var largeur_du_texte := etiquette.get_theme_font("font").get_string_size(etiquette.text, HORIZONTAL_ALIGNMENT_LEFT, -1, Affichage.TEXTE_HUD).x
	etiquette.custom_minimum_size = Vector2(minf(LARGEUR_MAX - 20.0, largeur_du_texte + 6.0), 0)
	if action == "":
		p.add_child(etiquette)
	else:
		var rangee := HBoxContainer.new()
		rangee.add_theme_constant_override("separation", 6)
		rangee.add_child(etiquette)
		etiquette.autowrap_mode = TextServer.AUTOWRAP_OFF
		var bouton := Bouton.new(action, func() -> void: action_demandee.emit(cle))
		bouton.clip_text = false
		var largeur_du_bouton := bouton.get_theme_font("font").get_string_size(action, HORIZONTAL_ALIGNMENT_LEFT, -1, Affichage.TEXTE_HUD).x + 16.0
		bouton.custom_minimum_size = Vector2(largeur_du_bouton, 17)
		rangee.add_child(bouton)
		p.add_child(rangee)
	p.draw.connect(func() -> void:
		p.draw_rect(Rect2(3, 3, 3, p.size.y - 6), couleur)
		p.draw_rect(Rect2(3, 3, 3, p.size.y - 6), Color(couleur, 0.35), false, 1.0))
	p.mouse_entered.connect(func() -> void:
		alerte_regardee.emit(cle, 3.0)
		_survolee = true
		survol_commence.emit(details, p.get_global_rect()))
	p.mouse_exited.connect(func() -> void:
		_survolee = false
		survol_fini.emit())
	p.gui_input.connect(func(evenement: InputEvent) -> void:
		var clic := evenement as InputEventMouseButton
		if clic != null and clic.pressed and clic.button_index == MOUSE_BUTTON_LEFT and not cases.is_empty():
			alerte_regardee.emit(cle, 10.0)
			var k: int = _prochaine_case.get(cle, 0) % cases.size()
			_prochaine_case[cle] = k + 1
			case_demandee.emit(cases[k]))
	if not cases.is_empty():
		p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	add_child(p)
	return p


func _process(delta: float) -> void:
	# Les dangers respirent doucement : on les voit sans qu'ils clignotent. Une alerte nouvelle s'éclaire
	# une fois, puis reprend son allure.
	var t := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * 3.0)
	for a in _affichees:
		var couleur := Color(1, 1, 1)
		if a["gravite"] == TableauDeBord.ALERTE_DANGER:
			couleur = couleur.lerp(Color(1.25, 1.1, 1.05), t)
		var eclat := float(a.get("eclat", 0.0))
		if eclat > 0.0:
			a["eclat"] = maxf(eclat - delta / DUREE_DE_L_ECLAT, 0.0)
			couleur = couleur.lerp(Color(1.9, 1.8, 1.6), eclat)
		(a["noeud"] as Control).modulate = couleur
	# La taille d'une alerte n'est connue qu'une fois son texte mis en page.
	_ranger()


## Au centre, sous la barre du haut.
func placer(ecran: Vector2, haut: float) -> void:
	_ecran = ecran
	_haut = haut
	position = Vector2.ZERO
	size = ecran
	_ranger()


func _ranger() -> void:
	var y := _haut + 3.0
	# Toutes à la largeur de la plus large : une colonne nette.
	var largeur := 0.0
	for a in _affichees:
		largeur = maxf(largeur, (a["noeud"] as Control).get_combined_minimum_size().x)
	for a in _affichees:
		var noeud: Control = a["noeud"]
		noeud.size = Vector2.ZERO
		var taille := Vector2(largeur, noeud.get_combined_minimum_size().y)
		noeud.size = taille
		noeud.position = Vector2(roundf((_ecran.x - taille.x) / 2.0), y)
		y += taille.y + ECART


func nombre() -> int:
	return _affichees.size()


func zones_occupees() -> Array[Rect2]:
	var zones: Array[Rect2] = []
	for a in _affichees:
		zones.append((a["noeud"] as Control).get_global_rect())
	return zones
