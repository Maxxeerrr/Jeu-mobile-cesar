class_name ReglesMainDOeuvre
extends RefCounted
## La main-d'œuvre (REGLES.md, section 12.2) : chaque bâtiment a besoin de
## travailleurs pour fonctionner ; sans eux, il est à l'arrêt.


## Les travailleurs dont la ville dispose : une part de ses habitants,
## arrondie vers le bas.
static func travailleurs_disponibles(ville: Ville) -> int:
	return floori(ReglesMaisons.population(ville) * DonneesEconomie.PART_DES_HABITANTS_QUI_TRAVAILLENT)


## Les travailleurs qu'il faut à ce bâtiment pour fonctionner.
static func travailleurs_de(batiment: String) -> int:
	if batiment == Case.AUCUN_BATIMENT:
		return 0
	return DonneesBatiments.BATIMENTS[batiment]["travailleurs"]


## Répartit les travailleurs entre les bâtiments, et marque ceux qui restent
## à l'arrêt. Se fait au début de chaque mois, après les imprévus.
##
## Ordre : par priorité (vivres, eau, sécurité, hygiène, culture), puis dans
## l'ordre de lecture de la carte. Chaque bâtiment prend ses travailleurs s'il
## en reste assez ; sinon il est à l'arrêt et on passe au suivant.
##
## Renvoie le bilan : { "disponibles", "utilises", "batiments_a_l_arret" }.
static func repartir(ville: Ville) -> Dictionary:
	var disponibles := travailleurs_disponibles(ville)
	var a_servir: Array[Vector2i] = [] # (priorité, numéro de la case)

	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		c.travailleurs_manquants = 0
		# Section 20 : un bâtiment au repos ne prend aucun travailleur ; un bâtiment maudit non plus (11.2).
		if travailleurs_de(c.batiment) > 0 and not c.au_repos and not c.est_maudit():
			a_servir.append(Vector2i(DonneesBatiments.PRIORITE_DU_TRAVAIL[c.batiment], index))

	# Piège GDScript : sort_custom ne garde pas forcément l'ordre des égalités ;
	# on compare donc la priorité, puis le numéro de la case.
	a_servir.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		return a.x < b.x or (a.x == b.x and a.y < b.y)
	)

	var restants := disponibles
	var a_l_arret := 0

	for entree in a_servir:
		var c := ville.carte.cases[entree.y]
		var besoin := travailleurs_de(c.batiment)
		if restants >= besoin or ville.main_d_oeuvre_ignoree:
			restants -= besoin
		else:
			c.travailleurs_manquants = besoin - restants
			a_l_arret += 1

	return {
		"disponibles": disponibles,
		"utilises": disponibles - restants,
		"batiments_a_l_arret": a_l_arret,
	}


## Le bilan actuel, sans rien recalculer (pour l'affichage) :
## { "disponibles", "utilises", "batiments_a_l_arret" }.
static func bilan(ville: Ville) -> Dictionary:
	var utilises := 0
	var a_l_arret := 0
	for c in ville.carte.cases:
		if c.au_repos or c.est_maudit():
			continue
		if c.est_a_l_arret():
			a_l_arret += 1
		else:
			utilises += travailleurs_de(c.batiment)
	return {
		"disponibles": travailleurs_disponibles(ville),
		"utilises": utilises,
		"batiments_a_l_arret": a_l_arret,
	}


## Session « jouable » (TODO.md, point 12) : un bâtiment qu'on peut mettre en pause sans que personne perde son service,
## pour libérer des travailleurs. C'est un bâtiment de service qui tourne, qui emploie des travailleurs, et dont
## chaque habitation à portée reçoit aussi ce service d'un autre bâtiment qui tourne. On prend celui qui libère le plus
## de travailleurs (le premier dans l'ordre de lecture à égalité). Vector2i(-1, -1) s'il n'y en a pas.
## Un constat sur la ville, pas une règle : le joueur décide.
static func batiment_a_mettre_en_pause(ville: Ville) -> Vector2i:
	var largeur := ville.carte.largeur
	var hauteur := ville.carte.hauteur
	# Combien de bâtiments qui tournent couvrent chaque case, service par service.
	var compte := {}
	for service in DonneesServices.SERVICES:
		var cases := PackedByteArray()
		cases.resize(ville.carte.cases.size())
		compte[service] = cases
	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		var definition: Dictionary = DonneesBatiments.BATIMENTS.get(c.batiment, {})
		if definition.is_empty() or definition["service"] == null or definition["rayon"] == null or c.est_a_l_arret():
			continue
		var rayon: int = definition["rayon"]
		var cases: PackedByteArray = compte[definition["service"]]
		for y in range(maxi(0, index / largeur - rayon), mini(hauteur, index / largeur + rayon + 1)):
			for x in range(maxi(0, index % largeur - rayon), mini(largeur, index % largeur + rayon + 1)):
				cases[y * largeur + x] = mini(255, cases[y * largeur + x] + 1)
		compte[definition["service"]] = cases
	var meilleur := Vector2i(-1, -1)
	var plus_de_bras := 0
	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		var definition: Dictionary = DonneesBatiments.BATIMENTS.get(c.batiment, {})
		if definition.is_empty() or definition["service"] == null or definition["rayon"] == null or c.est_a_l_arret():
			continue
		var bras := travailleurs_de(c.batiment)
		if bras <= plus_de_bras:
			continue
		var rayon: int = definition["rayon"]
		var cases: PackedByteArray = compte[definition["service"]]
		var inutile := true
		for y in range(maxi(0, index / largeur - rayon), mini(hauteur, index / largeur + rayon + 1)):
			for x in range(maxi(0, index % largeur - rayon), mini(largeur, index % largeur + rayon + 1)):
				var voisine := ville.carte.cases[y * largeur + x]
				if ReglesQuartiers.est_habitee(voisine) and cases[y * largeur + x] < 2:
					inutile = false
					break
			if not inutile:
				break
		if inutile:
			meilleur = Vector2i(index % largeur, index / largeur)
			plus_de_bras = bras
	return meilleur
