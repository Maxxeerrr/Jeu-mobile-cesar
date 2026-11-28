class_name AmesErrantes
extends Node2D
## De petites âmes (des lueurs turquoise) qui flânent sur les chemins : plus la ville
## compte d'âmes, plus il y en a. C'est un décor : elles ne portent aucune règle et ne
## changent rien à la simulation.
##
## Chaque âme va de case de chemin en case de chemin, au hasard, sans faire demi-tour
## sauf au bout d'une impasse.
##
## Nuit 3 : une âme sur trois est un **pèlerin** : elle part du pas de la porte d'une maison et
## suit le plus court chemin vers un service (sanctuaire, marché, bains…), prend la couleur de ce
## service, puis y entre dans un petit éclat de lumière ; une autre repart d'une maison.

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
## La liste des cases de chemin (les clés de _chemins), faite une fois par rafraîchissement : la refaire
## pour chaque âme placée coûtait (mesuré : ≈ 1 ms par rafraîchissement sur une carte pleine).
var _liste_des_chemins: Array = []
## Étape 2 : la carte de lumière (donnée par le dessin) : une âme qui traverse un quartier froid y
## pâlit (10_PALETTE_ET_ECLAIRAGE.md §7 : les âmes vivent là où la lumière est). Null : pas d'effet.
var lumiere: CarteDeLumiere = null
## Chaque âme : {depart, arrivee, avancement, phase, vitesse} ; un pèlerin a en plus
## {chemin (cases restantes), couleur, entree (secondes depuis qu'elle entre, ou -1)}.
var _ames: Array[Dictionary] = []
## Le temps avant le prochain dessin (voir _process).
var _attente_du_dessin: float = 0.0

## Nuit 3 : une âme sur ce nombre est un pèlerin.
const UN_PELERIN_SUR: int = 3
## Durée de l'entrée dans le service (l'âme s'efface dans un éclat).
const DUREE_DE_L_ENTREE: float = 0.7
## Les chemins au pas d'une porte de maison, et ceux au pas d'un service (case → couleur).
var _portes_des_maisons: Array[Vector2i] = []
var _portes_des_services: Dictionary = {}
var _hasard := RandomNumberGenerator.new()



func _init(ville: Ville) -> void:
	_ville = ville
	_hasard.seed = 20261107
	material = Affichage.materiau_additif()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


## Compte les chemins et ajuste le nombre d'âmes à la population.
func rafraichir() -> void:
	_chemins.clear()
	var cases := _ville.carte.cases
	var largeur := _ville.carte.largeur
	for y in _ville.carte.hauteur:
		for x in largeur:
			if cases[y * largeur + x].batiment == DonneesBatiments.BATIMENT_ROUTE:
				_chemins[Vector2i(x, y)] = true
	_liste_des_chemins = _chemins.keys()
	_trouver_les_portes()

	# Sans chemin, personne ne flâne.
	if _chemins.is_empty():
		_ames.clear()
		set_process(false)
		queue_redraw()
		return

	var voulues := mini(MAXIMUM, ReglesMaisons.population(_ville) / AMES_DE_LA_VILLE_PAR_LUEUR)

	# Une âme dont le chemin a disparu repart d'un chemin qui existe.
	for ame in _ames:
		var perdu: bool = not _chemins.has(ame["depart"]) or not _chemins.has(ame["arrivee"])
		# Un pèlerin dont le trajet ou le service a disparu repart d'une maison.
		if not perdu and ame.has("chemin"):
			var reste: Array[Vector2i] = ame["chemin"]
			for case_ in reste:
				if not _chemins.has(case_):
					perdu = true
					break
			var but: Vector2i = reste[reste.size() - 1] if not reste.is_empty() else ame["arrivee"]
			if not _portes_des_services.has(but):
				perdu = true
		if perdu:
			_placer(ame)
	while _ames.size() > voulues:
		_ames.pop_back()
	while _ames.size() < voulues:
		var ame := {"phase": _hasard.randf() * TAU, "vitesse": _hasard.randf_range(0.7, 1.3),
				"pelerin": _ames.size() % UN_PELERIN_SUR == 0}
		_placer(ame)
		_ames.append(ame)
	set_process(not _ames.is_empty())
	queue_redraw()


func nombre_d_ames() -> int:
	return _ames.size()


## Les cases de chemin qui touchent une maison, et celles qui touchent un service (avec sa couleur).
func _trouver_les_portes() -> void:
	_portes_des_maisons.clear()
	_portes_des_services.clear()
	var portes_froides: Array[Vector2i] = []
	var cases := _ville.carte.cases
	var largeur := _ville.carte.largeur
	var hauteur := _ville.carte.hauteur
	for case_: Vector2i in _chemins:
		for d in VOISINES:
			var v: Vector2i = case_ + d
			if v.x < 0 or v.y < 0 or v.x >= largeur or v.y >= hauteur:
				continue
			var c := cases[v.y * largeur + v.x]
			# Une case vide ou un autre chemin (le cas le plus courant) n'est la porte de rien.
			if c.batiment == Case.AUCUN_BATIMENT or c.batiment == DonneesBatiments.BATIMENT_ROUTE:
				continue
			var categorie := DecorDeLaVille.categorie_de_la_case(c)
			if categorie == "habitation" and c.maison != null:
				# Étape 2 : les pèlerins partent des maisons qui vivent (tièdes ou allumées) ; d'un quartier
				# oublié, personne ne sort vers les services (voir le repli plus bas).
				if lumiere != null and not (lumiere.etat(v) in [CarteDeLumiere.TIEDE, CarteDeLumiere.ALLUMEE]):
					portes_froides.append(case_)
					continue
				_portes_des_maisons.append(case_)
			elif categorie != "" and categorie != "chemin" and categorie != "habitation":
				_portes_des_services[case_] = Affichage.COULEUR_DE_CATEGORIE.get(categorie, Affichage.HUD_ACTIF)
	# Repli : si toute la ville est froide, les pèlerins partent quand même de ses maisons.
	if _portes_des_maisons.is_empty():
		_portes_des_maisons = portes_froides


## Le plus court chemin de `depart` à `arrivee` en suivant les chemins (cases voisines par un
## côté), départ compris ; vide si on ne peut pas y aller. Un parcours en largeur, simple.
static func chemin_le_plus_court(chemins: Dictionary, depart: Vector2i, arrivee: Vector2i) -> Array[Vector2i]:
	var vide: Array[Vector2i] = []
	if not chemins.has(depart) or not chemins.has(arrivee):
		return vide
	var venu_de := {depart: depart}
	var file: Array[Vector2i] = [depart]
	while not file.is_empty():
		var courant: Vector2i = file.pop_front()
		if courant == arrivee:
			var trajet: Array[Vector2i] = [courant]
			while trajet[0] != depart:
				trajet.push_front(venu_de[trajet[0]])
			return trajet
		for d in VOISINES:
			var v: Vector2i = courant + d
			if chemins.has(v) and not venu_de.has(v):
				venu_de[v] = courant
				file.append(v)
	return vide


## Un pèlerin part du pas d'une maison vers un service ; renvoie false s'il n'y a pas de trajet.
func _donner_un_but(ame: Dictionary) -> bool:
	if _portes_des_maisons.is_empty() or _portes_des_services.is_empty():
		return false
	var services: Array = _portes_des_services.keys()
	for essai in 4:
		var depart: Vector2i = _portes_des_maisons[_hasard.randi() % _portes_des_maisons.size()]
		var but: Vector2i = services[_hasard.randi() % services.size()]
		var trajet := chemin_le_plus_court(_chemins, depart, but)
		if trajet.size() >= 3:
			ame["depart"] = trajet[0]
			ame["arrivee"] = trajet[1]
			trajet = trajet.slice(2)
			ame["chemin"] = trajet
			ame["couleur"] = _portes_des_services[but]
			ame["entree"] = -1.0
			ame["avancement"] = 0.0
			ame["trainee"] = PackedVector2Array()
			ame["minuteur"] = 0.0
			return true
	return false


## Pose l'âme sur un chemin au hasard, en route vers une voisine (un pèlerin, lui, part d'une maison).
func _placer(ame: Dictionary) -> void:
	if ame.get("pelerin", false) and _donner_un_but(ame):
		return
	ame.erase("chemin")
	var cases: Array = _liste_des_chemins
	var depart: Vector2i = cases[_hasard.randi() % cases.size()]
	# Étape 2 : une âme naît de préférence sur un chemin éclairé (trois essais) ; un quartier oublié
	# n'en voit passer que de loin en loin.
	if lumiere != null:
		for essai in 3:
			if lumiere.lumiere_de(depart) > 0.3:
				break
			depart = cases[_hasard.randi() % cases.size()]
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
		# Un pèlerin arrivé entre dans le service : il s'efface, puis un autre part d'une maison.
		if ame.has("chemin") and float(ame["entree"]) >= 0.0:
			ame["entree"] = float(ame["entree"]) + delta
			if float(ame["entree"]) >= DUREE_DE_L_ENTREE:
				_placer(ame)
			continue
		ame["avancement"] = float(ame["avancement"]) + delta * VITESSE * float(ame["vitesse"])
		if float(ame["avancement"]) >= 1.0:
			var venue: Vector2i = ame["depart"]
			ame["avancement"] = float(ame["avancement"]) - 1.0
			ame["depart"] = ame["arrivee"]
			if ame.has("chemin"):
				var reste: Array[Vector2i] = ame["chemin"]
				if reste.is_empty():
					ame["arrivee"] = ame["depart"]
					ame["avancement"] = 0.0
					ame["entree"] = 0.0
				else:
					ame["arrivee"] = reste.pop_front()
			else:
				ame["arrivee"] = _voisine(ame["depart"], venue)
		ame["minuteur"] = float(ame["minuteur"]) + delta
		if float(ame["minuteur"]) >= PAS_DE_TRAINEE:
			ame["minuteur"] = 0.0
			var trainee: PackedVector2Array = ame["trainee"]
			trainee.append(position_de(ame))
			if trainee.size() > LONGUEUR_DE_TRAINEE:
				trainee.remove_at(0)
			ame["trainee"] = trainee
	# Session « jouable » (G10) : redessinées 30 fois par seconde (elles avancent de 0,6 case par seconde : l'œil ne voit
	# pas la différence ; mesuré : ≈ 0,9 ms par image à 60 i/s sur une carte pleine).
	_attente_du_dessin -= delta
	if _attente_du_dessin <= 0.0:
		_attente_du_dessin = 1.0 / 30.0
		queue_redraw()


## La position d'une âme dans le monde (un peu au-dessus du sol : elle flotte).
func position_de(ame: Dictionary) -> Vector2:
	var depart := Affichage.centre_sol(ame["depart"].x, ame["depart"].y)
	var arrivee := Affichage.centre_sol(ame["arrivee"].x, ame["arrivee"].y)
	var ondulation := sin(HorlogeDuDecor.secondes * 2.2 + float(ame["phase"])) * 0.8
	return depart.lerp(arrivee, float(ame["avancement"])) + Vector2(0, -3.0 + ondulation)


func _draw() -> void:
	var halo := Affichage.disque_flou(16)
	for ame in _ames:
		# Un pèlerin prend la couleur du service où il va.
		var teinte := Color(0.3, 1.0, 0.9)
		var opacite := 1.0
		var eclat := 0.0
		if ame.has("chemin"):
			teinte = (ame["couleur"] as Color).lightened(0.2)
			if float(ame["entree"]) >= 0.0:
				var e := float(ame["entree"]) / DUREE_DE_L_ENTREE
				opacite = 1.0 - e
				eclat = sin(PI * e)
		# La traînée : des lueurs de plus en plus petites et pâles, de la plus récente à la plus ancienne.
		var trainee: PackedVector2Array = ame["trainee"]
		for k in trainee.size():
			var part := float(k + 1) / float(LONGUEUR_DE_TRAINEE + 1)
			var cote := 2.0 + 5.0 * part
			draw_texture_rect(halo, Rect2(trainee[k] - Vector2(cote, cote) / 2.0, Vector2(cote, cote)), false, Color(teinte, 0.28 * part * opacite))
		var p := position_de(ame)
		if lumiere != null:
			opacite *= lumiere.force_d_une_lampe_du_decor(Affichage.case_sous(p))
		var scintillement := 0.7 + 0.3 * sin(HorlogeDuDecor.secondes * 5.0 + float(ame["phase"]))
		var cote_halo := 10.0 + eclat * 14.0
		draw_texture_rect(halo, Rect2(p - Vector2(cote_halo, cote_halo) / 2.0, Vector2(cote_halo, cote_halo)), false,
				Color(teinte, (0.45 * scintillement + 0.4 * eclat) * maxf(opacite, eclat)))
		draw_circle(p, 0.9, Color(teinte.lightened(0.6), 0.95 * opacite))
