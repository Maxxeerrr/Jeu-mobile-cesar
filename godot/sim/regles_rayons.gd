class_name ReglesRayons
extends RefCounted
## Les rayons d'influence (traduction de src/sim/rayons.ts).
##
## Une « couverture » est un dictionnaire { service: bool } : pour chaque
## service, la case le reçoit-elle ?
##
## L'« approvisionnement » dit si les marchés peuvent distribuer. Un marché ne
## nourrit personne si le grenier de la ville est vide (REGLES.md, section 3).
## C'est un paramètre, et non une lecture directe du stock, parce que le moment
## compte : pendant un mois, REGLES.md juge le grenier **juste après la
## récolte**, avant que la ville mange. Le passage du mois fournit donc sa
## propre réponse ; partout ailleurs (valeur null), on regarde le stock du moment.


## Distance entre deux cases, **mesurée en carré** (REGLES.md, section 1) :
## une case en diagonale compte pour une seule case.
##
## Exemple : de (0, 0) à (2, 2), la distance vaut 2, pas 4.
static func distance_en_cases(x1: int, y1: int, x2: int, y2: int) -> int:
	return maxi(absi(x1 - x2), absi(y1 - y2))


## Dit si la case (x, y) tombe dans le rayon d'un bâtiment posé en (xb, yb).
static func est_dans_le_rayon(xb: int, yb: int, x: int, y: int, rayon: int) -> bool:
	return distance_en_cases(xb, yb, x, y) <= rayon


## L'approvisionnement d'après le stock actuel du grenier.
static func approvisionnement_actuel(ville: Ville) -> bool:
	return ville.ble > 0


## null = « selon le stock actuel ».
static func _approvisionnement(ville: Ville, approvisionnement: Variant) -> bool:
	return approvisionnement_actuel(ville) if approvisionnement == null else bool(approvisionnement)


static func _le_service_est_approvisionne(service: String, marches_approvisionnes: bool) -> bool:
	return service != DonneesServices.SERVICE_NOURRITURE or marches_approvisionnes


## Une couverture où rien n'est fourni.
static func aucun_service() -> Dictionary:
	var couverture := {}
	for service in DonneesServices.SERVICES:
		couverture[service] = false
	return couverture


## Les services qui couvrent la case (x, y), calculés à l'instant où on
## les demande.
##
## C'est volontaire : rien n'est mis en mémoire, donc le résultat est
## toujours à jour après une construction comme après une démolition.
##
## On parcourt toute la carte une fois et on regarde chaque bâtiment : c'est
## **son** rayon qui compte, pas celui du service. Deux bâtiments peuvent donc
## fournir la même chose de plus ou moins loin, comme le puits et la fontaine.
##
## `compter_les_batiments_a_l_arret` : pour expliquer au joueur, on peut
## demander ce qui serait couvert si tous les bâtiments avaient leurs
## travailleurs.
static func services_qui_couvrent(ville: Ville, x: int, y: int, approvisionnement: Variant = null,
		compter_les_batiments_a_l_arret: bool = false) -> Dictionary:
	var couverture := aucun_service()

	if not ReglesCarte.est_dans_la_carte(ville.carte, x, y):
		return couverture

	var marches_approvisionnes := _approvisionnement(ville, approvisionnement)
	var carte := ville.carte

	# Pour aller vite, on ne regarde que les cases assez proches pour qu'un
	# bâtiment puisse y porter : au-delà du plus grand rayon du jeu, aucun
	# bâtiment n'atteint (x, y). Le résultat est le même qu'en parcourant
	# toute la carte, mais GDScript est plus lent que JavaScript.
	var portee := plus_grand_rayon()

	for yb in range(maxi(0, y - portee), mini(carte.hauteur, y + portee + 1)):
		for xb in range(maxi(0, x - portee), mini(carte.largeur, x + portee + 1)):
			var case_batiment := carte.cases[yb * carte.largeur + xb]
			var batiment := case_batiment.batiment

			# Un bâtiment à l'arrêt, faute de travailleurs, ne couvre personne.
			if batiment == Case.AUCUN_BATIMENT or (case_batiment.est_a_l_arret() and not compter_les_batiments_a_l_arret):
				continue

			var definition: Dictionary = DonneesBatiments.BATIMENTS[batiment]
			var service: Variant = definition["service"]
			var rayon: Variant = definition["rayon"]

			if service == null or rayon == null or couverture[service]:
				continue

			if est_dans_le_rayon(xb, yb, x, y, rayon) and _le_service_est_approvisionne(service, marches_approvisionnes):
				couverture[service] = true

	return couverture


## La couverture de **toute la ville**, calculée en un seul passage :
## { service: PackedByteArray }, une valeur par case (1 = couverte), dans l'ordre de `carte.cases`.
##
## Le résultat est le même que `services_qui_couvrent` demandé case par case, mais on part des
## bâtiments (peu nombreux) au lieu de fouiller autour de chaque case : c'est bien plus rapide
## quand il faut beaucoup de cases d'un coup (un mois de jeu sur une grande ville).
## Session « jouable » (G10, TODO.md 38) : le résultat est gardé dans la ville avec une « clé » qui résume tout ce
## dont il dépend (chaque bâtiment, s'il tourne, et si les marchés sont approvisionnés). Tant que la clé ne change
## pas, on rend une copie du résultat gardé, au lieu de le recalculer (il l'était jusqu'à 7 fois par action). Le
## résultat est exactement le même : seule la vitesse change (test_couverture_en_memoire.gd).
## ⚠ La copie rendue partage ses tableaux de cases avec la mémoire : ne jamais modifier en place un tableau rendu
## (le lire, ou en faire une copie avec duplicate() avant de l'écrire).
static func couverture_de_la_ville(ville: Ville, approvisionnement: Variant = null) -> Dictionary:
	if not memoire_active:
		return _calculer_la_couverture(ville, approvisionnement)
	var cle := _cle_de_la_couverture(ville, _approvisionnement(ville, approvisionnement))
	if cle == ville.cle_de_la_couverture:
		return ville.couverture_en_memoire.duplicate()
	var couverture := _calculer_la_couverture(ville, approvisionnement)
	ville.cle_de_la_couverture = cle
	ville.couverture_en_memoire = couverture
	return couverture.duplicate()


## Réservé aux outils (jamais changé par le jeu) : false pour tout recalculer, comme avant (preuve « identique »).
static var memoire_active: bool = true


## Les codes des bâtiments, pour la clé (calculés une fois).
static var _codes_des_batiments: Dictionary = {}


## Tout ce dont dépend la couverture, en une liste de nombres : pour chaque case, son bâtiment et s'il tourne ;
## à la fin, l'approvisionnement des marchés et la taille de la carte.
static func _cle_de_la_couverture(ville: Ville, marches_approvisionnes: bool) -> PackedInt32Array:
	if _codes_des_batiments.is_empty():
		for i in DonneesBatiments.IDENTIFIANTS_BATIMENTS.size():
			_codes_des_batiments[DonneesBatiments.IDENTIFIANTS_BATIMENTS[i]] = i + 1
	var cases := ville.carte.cases
	var cle := PackedInt32Array()
	cle.resize(cases.size() + 3)
	for index in cases.size():
		var c := cases[index]
		if c.batiment == Case.AUCUN_BATIMENT:
			continue
		cle[index] = int(_codes_des_batiments.get(c.batiment, 99)) * 2 + (1 if c.est_a_l_arret() else 0)
	cle[cases.size()] = 1 if marches_approvisionnes else 0
	cle[cases.size() + 1] = ville.carte.largeur
	cle[cases.size() + 2] = ville.carte.hauteur
	return cle


## Le calcul lui-même (sans mémoire).
static func _calculer_la_couverture(ville: Ville, approvisionnement: Variant = null) -> Dictionary:
	var carte := ville.carte
	var largeur := carte.largeur
	var hauteur := carte.hauteur
	var couverture := {}
	for service in DonneesServices.SERVICES:
		var aucune := PackedByteArray()
		aucune.resize(largeur * hauteur)
		couverture[service] = aucune

	var marches_approvisionnes := _approvisionnement(ville, approvisionnement)

	for index in carte.cases.size():
		var case_batiment := carte.cases[index]
		# Un bâtiment à l'arrêt, faute de travailleurs, ne couvre personne.
		if case_batiment.batiment == Case.AUCUN_BATIMENT or case_batiment.est_a_l_arret():
			continue

		var definition: Dictionary = DonneesBatiments.BATIMENTS[case_batiment.batiment]
		var service: Variant = definition["service"]
		var rayon: Variant = definition["rayon"]

		if service == null or rayon == null or not _le_service_est_approvisionne(service, marches_approvisionnes):
			continue

		var xb := index % largeur
		@warning_ignore("integer_division")
		var yb: int = index / largeur
		var cases: PackedByteArray = couverture[service]
		for y in range(maxi(0, yb - rayon), mini(hauteur, yb + rayon + 1)):
			for x in range(maxi(0, xb - rayon), mini(largeur, xb + rayon + 1)):
				cases[y * largeur + x] = 1
		couverture[service] = cases

	return couverture


## La couverture donnée, ou celle de la ville calculée maintenant si aucune n'est donnée (`{}`).
## Plan des à-coups (2026-11-24, option B) : l'affichage calcule la couverture une fois par rafraîchissement et la
## passe aux fonctions qui en ont besoin ; sans elle, chaque fonction la calcule elle-même, comme avant. Rien
## n'est gardé en mémoire : la couverture passée doit avoir été calculée sur l'état actuel de la ville.
static func couverture_ou_calcul(ville: Ville, couverture: Dictionary) -> Dictionary:
	return couverture if not couverture.is_empty() else couverture_de_la_ville(ville)


## Pour chaque case (dans l'ordre de `carte.cases`), le nombre de services qui la couvrent.
## Une seule façon de compter, pour le décret « Ville vivante » et pour la carte de lumière de l'affichage (audit A1).
static func services_par_case(couverture: Dictionary) -> PackedByteArray:
	var total := PackedByteArray()
	for service in DonneesServices.SERVICES:
		var cases: PackedByteArray = couverture[service]
		if total.is_empty():
			total.resize(cases.size())
		for index in cases.size():
			total[index] += cases[index]
	return total


## Les services d'une seule case, tirés de `couverture_de_la_ville` : { service: bool }.
static func couverture_de_la_case(couverture_de_la_ville_: Dictionary, index: int) -> Dictionary:
	var couverture := {}
	for service in DonneesServices.SERVICES:
		couverture[service] = (couverture_de_la_ville_[service] as PackedByteArray)[index] == 1
	return couverture


static var _plus_grand_rayon: int = -1


## Le plus grand rayon d'influence parmi tous les bâtiments (calculé une fois).
static func plus_grand_rayon() -> int:
	if _plus_grand_rayon < 0:
		_plus_grand_rayon = 0
		for definition in DonneesBatiments.BATIMENTS.values():
			if definition["rayon"] != null:
				_plus_grand_rayon = maxi(_plus_grand_rayon, definition["rayon"])
	return _plus_grand_rayon


## Dit si la case (x, y) reçoit ce service.
static func est_couvert_par(ville: Ville, service: String, x: int, y: int) -> bool:
	return services_qui_couvrent(ville, x, y)[service]


## La liste des services qui manquent à la case (x, y).
static func services_manquants(ville: Ville, x: int, y: int) -> Array[String]:
	var couverture := services_qui_couvrent(ville, x, y)
	var manquants: Array[String] = []
	for service in DonneesServices.SERVICES:
		if not couverture[service]:
			manquants.append(service)
	return manquants
