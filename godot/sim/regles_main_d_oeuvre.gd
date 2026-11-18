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
