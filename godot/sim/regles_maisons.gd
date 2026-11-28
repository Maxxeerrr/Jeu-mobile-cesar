class_name ReglesMaisons
extends RefCounted
## L'évolution des habitations et la population (traduction de src/sim/maisons.ts).

## Le rang d'un niveau dans l'échelle : parcelle 0, tente 1, maison 2, villa 3…
static func rang_de(niveau: String) -> int:
	return DonneesMaisons.NIVEAUX_MAISON.find(niveau)


## Dit si un chemin est assez proche de la case (x, y) (REGLES.md, section 4) : une case de chemin
## dans le carré qui l'entoure, à DISTANCE_MAX_AU_CHEMIN cases ou moins (les diagonales comptent).
## Le nom « touche » est resté de l'ancienne règle (il fallait toucher le chemin).
static func touche_une_route(ville: Ville, x: int, y: int) -> bool:
	var carte := ville.carte
	var portee := DonneesMaisons.DISTANCE_MAX_AU_CHEMIN
	for vy in range(maxi(0, y - portee), mini(carte.hauteur - 1, y + portee) + 1):
		for vx in range(maxi(0, x - portee), mini(carte.largeur - 1, x + portee) + 1):
			if (vx != x or vy != y) and carte.cases[vy * carte.largeur + vx].batiment == DonneesBatiments.BATIMENT_ROUTE:
				return true

	return false


## La nuisance la plus forte qui touche la case (x, y) (REGLES.md, 12.1) :
## { "batiment", "x", "y", "niveau_max" }, ou {} si aucune.
## À sévérité égale, le premier bâtiment dans l'ordre de lecture de la carte.
static func nuisance_la_plus_forte(ville: Ville, x: int, y: int) -> Dictionary:
	var portee := 0
	for nuisance in DonneesBatiments.NUISANCES.values():
		portee = maxi(portee, nuisance["rayon"])

	var la_pire := {}
	for yb in range(y - portee, y + portee + 1):
		for xb in range(x - portee, x + portee + 1):
			if not ReglesCarte.est_dans_la_carte(ville.carte, xb, yb):
				continue
			var batiment := ReglesCarte.lire_case(ville.carte, xb, yb).batiment
			if not DonneesBatiments.NUISANCES.has(batiment):
				continue
			var nuisance: Dictionary = DonneesBatiments.NUISANCES[batiment]
			if ReglesRayons.distance_en_cases(xb, yb, x, y) > int(nuisance["rayon"]):
				continue
			if la_pire.is_empty() or rang_de(nuisance["niveau_max"]) < rang_de(la_pire["niveau_max"]):
				la_pire = {"batiment": batiment, "x": xb, "y": yb, "niveau_max": nuisance["niveau_max"]}

	return la_pire


## Le plus haut niveau que la case (x, y) peut tenir **en ce moment**.
##
## On part du haut de l'échelle et on descend jusqu'à trouver un niveau dont
## toutes les conditions sont réunies.
## `approvisionnement` : voir regles_rayons.gd (null = selon le stock actuel).
static func niveau_atteignable(ville: Ville, x: int, y: int, approvisionnement: Variant = null) -> String:
	var couverture := ReglesRayons.services_qui_couvrent(ville, x, y, approvisionnement)
	var nuisance := nuisance_la_plus_forte(ville, x, y)
	var rang_permis := DonneesMaisons.NIVEAUX_MAISON.size() - 1 if nuisance.is_empty() else rang_de(nuisance["niveau_max"])
	return _niveau_d_apres(couverture, touche_une_route(ville, x, y), rang_permis)


## Le plus haut niveau tenable avec ces services ({ service: bool }), ce contact avec un chemin
## et ce rang maximal permis par les nuisances.
## Comme _niveau_d_apres, mais `couverture` est celle de toute la ville (ReglesRayons.couverture_de_la_ville), lue à
## `index`.
static func _niveau_d_apres_a_l_index(couverture: Dictionary, index: int, route: bool, rang_permis: int) -> String:
	var niveaux := DonneesMaisons.NIVEAUX_MAISON
	for rang in range(niveaux.size() - 1, -1, -1):
		var niveau := niveaux[rang]
		if rang > rang_permis:
			continue
		if DonneesMaisons.ROUTE_EXIGEE[niveau] and not route:
			continue
		var tous := true
		for service: String in DonneesMaisons.SERVICES_EXIGES[niveau]:
			if (couverture[service] as PackedByteArray)[index] != 1:
				tous = false
				break
		if tous:
			return niveau
	return DonneesMaisons.NIVEAU_LE_PLUS_BAS


static func _niveau_d_apres(couverture: Dictionary, route: bool, rang_permis: int) -> String:
	var niveaux := DonneesMaisons.NIVEAUX_MAISON

	for rang in range(niveaux.size() - 1, -1, -1):
		var niveau := niveaux[rang]

		# Une nuisance l'empêche de monter au-dessus d'un certain niveau.
		if rang > rang_permis:
			continue

		if DonneesMaisons.ROUTE_EXIGEE[niveau] and not route:
			continue

		# (Une boucle simple plutôt que `all` avec une fonction anonyme : même résultat, appelée pour chaque maison
		# chaque mois, bien plus rapide.)
		var tous := true
		for service: String in DonneesMaisons.SERVICES_EXIGES[niveau]:
			if not couverture[service]:
				tous = false
				break
		if tous:
			return niveau

	return DonneesMaisons.NIVEAU_LE_PLUS_BAS


## Pour chaque case de la ville (dans l'ordre de `carte.cases`), le rang le plus haut que les
## nuisances y permettent ; sans nuisance, le dernier rang de l'échelle.
## Même résultat que `nuisance_la_plus_forte` demandé case par case, en un seul passage.
static func rangs_permis_par_les_nuisances(ville: Ville) -> PackedInt32Array:
	var largeur := ville.carte.largeur
	var hauteur := ville.carte.hauteur
	var rangs := PackedInt32Array()
	rangs.resize(largeur * hauteur)
	rangs.fill(DonneesMaisons.NIVEAUX_MAISON.size() - 1)

	for index in ville.carte.cases.size():
		var batiment := ville.carte.cases[index].batiment
		if not DonneesBatiments.NUISANCES.has(batiment):
			continue
		var nuisance: Dictionary = DonneesBatiments.NUISANCES[batiment]
		var rayon := int(nuisance["rayon"])
		var rang := rang_de(nuisance["niveau_max"])
		var xb := index % largeur
		@warning_ignore("integer_division")
		var yb: int = index / largeur
		for y in range(maxi(0, yb - rayon), mini(hauteur, yb + rayon + 1)):
			for x in range(maxi(0, xb - rayon), mini(largeur, xb + rayon + 1)):
				rangs[y * largeur + x] = mini(rangs[y * largeur + x], rang)

	return rangs


## Toutes les habitations de la ville, avec leur position :
## une liste de { "x": int, "y": int, "etat": EtatMaison }.
static func maisons_de_la_ville(ville: Ville) -> Array[Dictionary]:
	var largeur := ville.carte.largeur
	var trouvees: Array[Dictionary] = []

	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		if c.maison != null:
			@warning_ignore("integer_division")
			var y: int = index / largeur
			trouvees.append({"x": index % largeur, "y": y, "etat": c.maison})

	return trouvees


## Fait passer **un mois** d'évolution à toutes les habitations.
##
## - Montée : il faut tenir les conditions 2 mois, et on ne monte que
##   d'un seul niveau à la fois.
## - Descente : immédiate, et directement au niveau que la case peut tenir.
static func faire_evoluer_les_maisons(ville: Ville, approvisionnement: Variant = null) -> void:
	# Les services et les nuisances de toute la ville, calculés une seule fois : aucune maison
	# ne les modifie en changeant de niveau (même résultat que `niveau_atteignable` maison par maison).
	var couverture := ReglesRayons.couverture_de_la_ville(ville, approvisionnement)
	var rangs_permis := rangs_permis_par_les_nuisances(ville)
	var largeur := ville.carte.largeur

	for placee in maisons_de_la_ville(ville):
		var etat: EtatMaison = placee["etat"]
		var x: int = placee["x"]
		var y: int = placee["y"]
		var index := y * largeur + x
		# Session « jouable » (G10) : on lit la couverture de la ville à cet index, sans fabriquer le dictionnaire de la
		# case (même résultat que _niveau_d_apres(couverture_de_la_case(…)), sans allocation par maison).
		var possible := _niveau_d_apres_a_l_index(couverture, index, touche_une_route(ville, x, y), rangs_permis[index])
		var rang_possible := rang_de(possible)
		var rang_actuel := rang_de(etat.niveau)

		if rang_possible < rang_actuel:
			# Descente progressive (section 4, session J3) : un niveau par mois au plus.
			etat.niveau = DonneesMaisons.NIVEAUX_MAISON[maxi(rang_possible, rang_actuel - DonneesMaisons.NIVEAUX_PERDUS_PAR_MOIS)]
			etat.mois_de_patience = 0
			continue

		if rang_possible == rang_actuel:
			etat.mois_de_patience = 0
			continue

		etat.mois_de_patience += 1

		if etat.mois_de_patience >= DonneesMaisons.MOIS_POUR_MONTER_DUN_NIVEAU:
			etat.niveau = DonneesMaisons.NIVEAUX_MAISON[rang_actuel + 1]
			etat.mois_de_patience = 0


## Le nombre d'habitants d'une habitation, d'après son niveau.
static func habitants_de(etat: EtatMaison) -> int:
	return DonneesMaisons.HABITANTS_PAR_NIVEAU[etat.niveau]


## La population de toute la ville.
static func population(ville: Ville) -> int:
	# Session « jouable » (G10) : on lit les cases directement, sans fabriquer une fiche par maison (appelée souvent).
	var total := 0
	var habitants := DonneesMaisons.HABITANTS_PAR_NIVEAU
	for c in ville.carte.cases:
		if c.maison != null:
			total += int(habitants[c.maison.niveau])
	return total


## Pourquoi une habitation monte, reste où elle est, ou redescend.
##
## C'est de la **lecture** : les règles sont celles de `niveau_atteignable`, on
## les détaille ici pour que l'affichage puisse les expliquer au joueur sans
## les connaître.
##
## Renvoie null s'il n'y a pas d'habitation en (x, y). Sinon un dictionnaire :
## - niveau, habitants ;
## - niveau_suivant : "" quand l'habitation est déjà au niveau maximum ;
## - route_exigee : le niveau suivant exige-t-il une route ? ;
## - touche_une_route ;
## - besoins : les services exigés par le niveau suivant, un par un :
##   { service, couvert, arrete_par_le_grenier, arrete_faute_de_travailleurs }
##   (le service est à portée, mais un marché ne nourrit personne quand le
##   grenier est vide, et un bâtiment sans travailleurs ne sert personne) ;
## - prete_pour_monter : tout ce que le niveau suivant exige est réuni ;
## - mois_avant_montee : mois qu'il faut encore tenir (0 si elle ne monte pas) ;
## - va_redescendre : un service du niveau actuel manque ;
## - bloquee_par : le bâtiment nuisible qui l'empêche de monter (ou de rester)
##   plus haut, "" s'il n'y en a pas ; niveau_max : le niveau où elle est bloquée.
static func diagnostic_de_la_maison(ville: Ville, x: int, y: int) -> Variant:
	if not ReglesCarte.est_dans_la_carte(ville.carte, x, y):
		return null

	var etat := ReglesCarte.lire_case(ville.carte, x, y).maison

	if etat == null:
		return null

	var couverture := ReglesRayons.services_qui_couvrent(ville, x, y)
	var couverture_si_grenier_garni := ReglesRayons.services_qui_couvrent(ville, x, y, true)
	var couverture_si_tout_tournait := ReglesRayons.services_qui_couvrent(ville, x, y, null, true)
	var route := touche_une_route(ville, x, y)
	var rang := rang_de(etat.niveau)
	var niveaux := DonneesMaisons.NIVEAUX_MAISON
	var niveau_suivant: String = niveaux[rang + 1] if rang + 1 < niveaux.size() else ""
	var va_redescendre := rang_de(niveau_atteignable(ville, x, y)) < rang
	var nuisance := nuisance_la_plus_forte(ville, x, y)
	var niveau_max: String = "" if nuisance.is_empty() else nuisance["niveau_max"]
	# La nuisance n'intéresse le joueur que si elle le gêne : elle bloque la
	# montée, ou elle fait redescendre l'habitation.
	var gene := niveau_max != "" and (rang >= rang_de(niveau_max))
	var bloquee_par: String = nuisance["batiment"] if gene else ""
	if not gene:
		niveau_max = ""

	if niveau_suivant == "":
		return {
			"niveau": etat.niveau,
			"habitants": habitants_de(etat),
			"niveau_suivant": niveau_suivant,
			"route_exigee": false,
			"touche_une_route": route,
			"besoins": [],
			"prete_pour_monter": false,
			"mois_avant_montee": 0,
			"va_redescendre": va_redescendre,
			"bloquee_par": bloquee_par,
			"niveau_max": niveau_max,
		}

	var besoins: Array[Dictionary] = []
	for service in DonneesMaisons.SERVICES_EXIGES[niveau_suivant]:
		besoins.append({
			"service": service,
			"couvert": couverture[service],
			"arrete_par_le_grenier": not couverture[service] and couverture_si_grenier_garni[service],
			"arrete_faute_de_travailleurs": not couverture[service] and not couverture_si_grenier_garni[service] \
					and couverture_si_tout_tournait[service],
		})

	var route_exigee: bool = DonneesMaisons.ROUTE_EXIGEE[niveau_suivant]
	var prete_pour_monter := bloquee_par == "" and (not route_exigee or route) \
			and besoins.all(func(besoin: Dictionary) -> bool: return besoin["couvert"])

	return {
		"niveau": etat.niveau,
		"habitants": habitants_de(etat),
		"niveau_suivant": niveau_suivant,
		"route_exigee": route_exigee,
		"touche_une_route": route,
		"besoins": besoins,
		"prete_pour_monter": prete_pour_monter,
		"mois_avant_montee": maxi(1, DonneesMaisons.MOIS_POUR_MONTER_DUN_NIVEAU - etat.mois_de_patience) if prete_pour_monter else 0,
		"va_redescendre": va_redescendre,
		"bloquee_par": bloquee_par,
		"niveau_max": niveau_max,
	}
