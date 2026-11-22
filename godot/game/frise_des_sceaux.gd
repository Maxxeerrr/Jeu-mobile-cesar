class_name FriseDesSceaux
extends Control
## La frise des sceaux du règne (mission 2, 2026-11-22) : une pastille par année de décret (an 2 à an 10).
## Or : décret tenu (le Roi a apposé son sceau). Rouge fendu : raté. Anneau turquoise : le décret de l'année
## en cours. Anneau pâle : à venir. Un simple cercle sombre : une année jugée avant que le jeu garde les
## verdicts (ancienne sauvegarde).
##
## Elle ne décide rien : elle lit `ville.jugements` (sim/) et la date. Dessinée par le code, aucune image.

## La souris passe sur une pastille (si les bulles sont activées) : le texte de sa bulle, et où elle est.
signal survol_commence(texte: String, rect: Rect2)
signal survol_fini

const ETAT_TENU: String = "tenu"
const ETAT_RATE: String = "rate"
const ETAT_EN_COURS: String = "en_cours"
const ETAT_A_VENIR: String = "a_venir"
const ETAT_INCONNU: String = "inconnu"

## { an: true (tenu) / false (raté) }, et le nom du décret de chaque année jugée.
var _verdicts: Dictionary = {}
var _noms: Dictionary = {}
## Le nom du décret en cours (pour sa bulle), et la pastille sous la souris (-1 : aucune).
var _nom_en_cours: String = ""
var _pastille_survolee: int = -1
var _an_actuel: int = 1
## Le décret de l'année actuelle n'est pas encore jugé (il y en a un en cours).
var _decret_en_cours := false
## L'année qui vient d'être jugée : sa pastille luit un moment (0 : aucune).
var an_mis_en_valeur: int = 0
var _temps: float = 0.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## `jugements` : ville.jugements ; `an` : l'année en cours ; `decret_en_cours` : un décret attend son jugement.
func lire(jugements: Array, an: int, decret_en_cours: bool) -> void:
	_verdicts.clear()
	_noms.clear()
	for j: Dictionary in jugements:
		_verdicts[int(j["an"])] = bool(j["respecte"])
		var decret := String(j.get("decret", ""))
		_noms[int(j["an"])] = String(DonneesDecrets.DEFINITIONS[decret]["nom"]) if DonneesDecrets.DEFINITIONS.has(decret) else ""
	_an_actuel = an
	_decret_en_cours = decret_en_cours
	queue_redraw()


## L'état de la pastille d'une année (ETAT_*).
func etat_de_l_an(an: int) -> String:
	if _verdicts.has(an):
		return ETAT_TENU if _verdicts[an] else ETAT_RATE
	# Une année passée sans verdict : jugée avant que le jeu garde les verdicts (ancienne sauvegarde).
	if an < _an_actuel:
		return ETAT_INCONNU
	if an == _an_actuel and _decret_en_cours:
		return ETAT_EN_COURS
	return ETAT_A_VENIR


## La bulle d'une pastille : « An 3 : décret « Gardiens » raté ».
func texte_de_l_an(an: int) -> String:
	match etat_de_l_an(an):
		ETAT_TENU:
			return "An %d : décret « %s » tenu, le Roi a apposé son sceau." % [an, _noms.get(an, "")]
		ETAT_RATE:
			return "An %d : décret « %s » raté." % [an, _noms.get(an, "")]
		ETAT_EN_COURS:
			return "An %d : décret « %s » en cours, jugé au mois %d." % [an, _nom_en_cours, DonneesDecrets.MOIS_DU_JUGEMENT]
		ETAT_INCONNU:
			return "An %d : décret jugé (verdict non gardé par une ancienne sauvegarde)." % an
	return "An %d : décret à venir." % an


## Montre une bulle par pastille au survol (panneau des objectifs). `nom_en_cours` : le décret de l'année.
func activer_les_bulles(nom_en_cours: String) -> void:
	_nom_en_cours = nom_en_cours
	# PASS : la molette continue de faire défiler le panneau quand la souris est sur la frise.
	mouse_filter = Control.MOUSE_FILTER_PASS
	if not mouse_exited.is_connected(_sortie_de_la_souris):
		mouse_exited.connect(_sortie_de_la_souris)


func _gui_input(evenement: InputEvent) -> void:
	var mouvement := evenement as InputEventMouseMotion
	if mouvement == null or mouse_filter == Control.MOUSE_FILTER_IGNORE:
		return
	var pas := size.x / nombre_d_annees()
	var i := clampi(int(mouvement.position.x / pas), 0, nombre_d_annees() - 1)
	if i == _pastille_survolee:
		return
	_pastille_survolee = i
	var rect := Rect2(get_global_rect().position + Vector2(pas * i, 0), Vector2(pas, size.y))
	survol_commence.emit(texte_de_l_an(DonneesDecrets.PREMIER_AN + i), rect)


func _sortie_de_la_souris() -> void:
	_pastille_survolee = -1
	survol_fini.emit()


func est_survolee() -> bool:
	return _pastille_survolee >= 0


## Le nombre de décrets tenus et jugés.
func compte() -> Vector2i:
	var tenus := 0
	for an: int in _verdicts:
		if _verdicts[an]:
			tenus += 1
	return Vector2i(tenus, _verdicts.size())


static func nombre_d_annees() -> int:
	return DonneesDecrets.DERNIER_AN - DonneesDecrets.PREMIER_AN + 1


func _process(delta: float) -> void:
	# Seulement quand quelque chose bouge : l'onde de l'année jugée, ou le souffle du décret en cours.
	if an_mis_en_valeur > 0 or _decret_en_cours:
		_temps += delta
		queue_redraw()


func _draw() -> void:
	var n := nombre_d_annees()
	var pas := size.x / n
	var r := minf(size.y / 2.0, pas / 2.0) - 1.2
	for i in n:
		var an := DonneesDecrets.PREMIER_AN + i
		var c := Vector2(pas * (i + 0.5), size.y / 2.0)
		match etat_de_l_an(an):
			ETAT_TENU:
				draw_circle(c, r, Affichage.HUD_OR_SOMBRE)
				draw_arc(c, r, 0, TAU, 20, Affichage.HUD_OR, 1.0, true)
				draw_circle(c, r * 0.35, Affichage.HUD_OR)
			ETAT_RATE:
				draw_circle(c, r, Affichage.ETAT_DANGER.darkened(0.45))
				draw_arc(c, r, 0, TAU, 20, Affichage.ETAT_DANGER, 1.0, true)
				draw_line(c + Vector2(-r * 0.5, -r * 0.6), c + Vector2(r * 0.5, r * 0.6), Affichage.HUD_ENCRE_PROFONDE, 1.4, true)
			ETAT_EN_COURS:
				draw_circle(c, r, Affichage.HUD_CREUX)
				var souffle := 0.6 + 0.4 * sin(Time.get_ticks_msec() / 1000.0 * 2.5)
				draw_arc(c, r, 0, TAU, 20, Color(Affichage.HUD_ACTIF, souffle), 1.4, true)
			ETAT_INCONNU:
				draw_circle(c, r, Affichage.HUD_CREUX)
				draw_arc(c, r, 0, TAU, 20, Color(Affichage.HUD_METAL, 0.9), 1.0, true)
			_:
				draw_arc(c, r, 0, TAU, 20, Color(Affichage.HUD_METAL, 0.5), 1.0, true)
		if an == an_mis_en_valeur:
			# L'année qui vient d'être jugée : une onde qui s'élargit, trois fois.
			var onde := fmod(_temps, 1.2) / 1.2
			if _temps < 3.6:
				var couleur := Affichage.HUD_OR if etat_de_l_an(an) == ETAT_TENU else Affichage.ETAT_DANGER
				draw_arc(c, r + 1.0 + onde * r * 1.4, 0, TAU, 24, Color(couleur, 0.8 * (1.0 - onde)), 1.2, true)
