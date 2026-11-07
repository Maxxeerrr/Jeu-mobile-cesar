class_name AmesErrantes
extends Node2D
## De petites âmes (des lueurs turquoise) qui flânent sur les chemins : plus la ville
## compte d'âmes, plus il y en a. C'est un décor : elles ne portent aucune règle et ne
## changent rien à la simulation.
##
## Chaque âme va de case de chemin en case de chemin, au hasard, sans faire demi-tour
## sauf au bout d'une impasse.

## Nombre maximal d'âmes qui flânent (au-delà, la carte serait chargée sans rien apprendre).
const MAXIMUM: int = 40
## Une âme flâne pour 5 âmes de la ville.
const AMES_DE_LA_VILLE_PAR_LUEUR: int = 5
## Cases de chemin parcourues par seconde.
const VITESSE: float = 0.6
const VOISINES: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]
## G1 : chaque âme laisse derrière elle une petite traînée de fantôme (ses positions passées).
const LONGUEUR_DE_TRAINEE: int = 8
## Secondes entre deux points de la traînée.
const PAS_DE_TRAINEE: float = 0.05

var _ville: Ville
## Les cases de chemin (clé) : celles où une âme peut marcher.
var _chemins: Dictionary = {}
## Chaque âme : {depart, arrivee, avancement, phase, vitesse}.
var _ames: Array[Dictionary] = []
var _hasard := RandomNumberGenerator.new()



func _init(ville: Ville) -> void:
	_ville = ville
	_hasard.seed = 20261107
	material = Affichage.materiau_additif()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


## Compte les chemins et ajuste le nombre d'âmes à la population.
func rafraichir() -> void:
	_chemins.clear()
	for y in _ville.carte.hauteur:
		for x in _ville.carte.largeur:
			if ReglesCarte.lire_case(_ville.carte, x, y).batiment == DonneesBatiments.BATIMENT_ROUTE:
				_chemins[Vector2i(x, y)] = true

	# Sans chemin, personne ne flâne.
	if _chemins.is_empty():
		_ames.clear()
		set_process(false)
		queue_redraw()
		return

	var voulues := mini(MAXIMUM, ReglesMaisons.population(_ville) / AMES_DE_LA_VILLE_PAR_LUEUR)

	# Une âme dont le chemin a disparu repart d'un chemin qui existe.
	for ame in _ames:
		if not _chemins.has(ame["depart"]) or not _chemins.has(ame["arrivee"]):
			_placer(ame)
	while _ames.size() > voulues:
		_ames.pop_back()
	while _ames.size() < voulues:
		var ame := {"phase": _hasard.randf() * TAU, "vitesse": _hasard.randf_range(0.7, 1.3)}
		_placer(ame)
		_ames.append(ame)
	set_process(not _ames.is_empty())
	queue_redraw()


func nombre_d_ames() -> int:
	return _ames.size()


## Pose l'âme sur un chemin au hasard, en route vers une voisine.
func _placer(ame: Dictionary) -> void:
	var cases: Array = _chemins.keys()
	var depart: Vector2i = cases[_hasard.randi() % cases.size()]
	ame["depart"] = depart
	ame["arrivee"] = _voisine(depart, Vector2i(-99, -99))
	ame["avancement"] = _hasard.randf()
	# Replacée ailleurs : sa traînée repart de zéro (sinon elle traverserait la carte).
	ame["trainee"] = PackedVector2Array()
	ame["minuteur"] = 0.0


## Une case de chemin voisine, au hasard, en évitant celle d'où l'on vient (sauf impasse).
func _voisine(case_actuelle: Vector2i, venue_de: Vector2i) -> Vector2i:
	var possibles: Array[Vector2i] = []
	for d in VOISINES:
		var voisine: Vector2i = case_actuelle + d
		if _chemins.has(voisine) and voisine != venue_de:
			possibles.append(voisine)
	if possibles.is_empty():
		return venue_de if _chemins.has(venue_de) else case_actuelle
	return possibles[_hasard.randi() % possibles.size()]


func _process(delta: float) -> void:
	for ame in _ames:
		ame["avancement"] = float(ame["avancement"]) + delta * VITESSE * float(ame["vitesse"])
		if float(ame["avancement"]) >= 1.0:
			var venue: Vector2i = ame["depart"]
			ame["avancement"] = float(ame["avancement"]) - 1.0
			ame["depart"] = ame["arrivee"]
			ame["arrivee"] = _voisine(ame["depart"], venue)
		ame["minuteur"] = float(ame["minuteur"]) + delta
		if float(ame["minuteur"]) >= PAS_DE_TRAINEE:
			ame["minuteur"] = 0.0
			var trainee: PackedVector2Array = ame["trainee"]
			trainee.append(position_de(ame))
			if trainee.size() > LONGUEUR_DE_TRAINEE:
				trainee.remove_at(0)
			ame["trainee"] = trainee
	queue_redraw()


## La position d'une âme dans le monde (un peu au-dessus du sol : elle flotte).
func position_de(ame: Dictionary) -> Vector2:
	var depart := Affichage.centre_sol(ame["depart"].x, ame["depart"].y)
	var arrivee := Affichage.centre_sol(ame["arrivee"].x, ame["arrivee"].y)
	var ondulation := sin(Time.get_ticks_msec() / 1000.0 * 2.2 + float(ame["phase"])) * 0.8
	return depart.lerp(arrivee, float(ame["avancement"])) + Vector2(0, -3.0 + ondulation)


func _draw() -> void:
	var halo := Affichage.disque_flou(16)
	for ame in _ames:
		# La traînée : des lueurs de plus en plus petites et pâles, de la plus récente à la plus ancienne.
		var trainee: PackedVector2Array = ame["trainee"]
		for k in trainee.size():
			var part := float(k + 1) / float(LONGUEUR_DE_TRAINEE + 1)
			var cote := 2.0 + 5.0 * part
			draw_texture_rect(halo, Rect2(trainee[k] - Vector2(cote, cote) / 2.0, Vector2(cote, cote)), false, Color(0.3, 1.0, 0.9, 0.28 * part))
		var p := position_de(ame)
		var scintillement := 0.7 + 0.3 * sin(Time.get_ticks_msec() / 1000.0 * 5.0 + float(ame["phase"]))
		draw_texture_rect(halo, Rect2(p - Vector2(5, 5), Vector2(10, 10)), false, Color(0.3, 1.0, 0.9, 0.45 * scintillement))
		draw_circle(p, 0.9, Color(0.85, 1.0, 0.97, 0.95))
