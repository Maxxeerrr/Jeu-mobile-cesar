class_name ReglesVille
extends RefCounted
## Les règles de la ville : construire, démolir, raser, défaire
## (traduction de src/sim/ville.ts).

## Nombre d'actions qu'on peut défaire d'affilée.
const ACTIONS_ANNULABLES_GARDEES: int = 50


## Crée une ville neuve : la carte de ce numéro (REGLES.md, section 19 ; 0 = la carte classique), le trésor de
## départ, an 1 mois 1.
## `difficulte` : DonneesDifficulte.DOUX, NORMAL ou EXIGEANT (section 21) ; elle fixe le trésor de départ.
## `reglages_d_essai` : réservé aux outils d'équilibrage (voir Ville.reglages_d_essai).
static func creer_ville(numero_de_carte: int = DonneesGeneration.NUMERO_CLASSIQUE,
		difficulte: String = DonneesDifficulte.DIFFICULTE_DE_DEPART, reglages_d_essai: Dictionary = {}) -> Ville:
	var ville := Ville.new(ReglesGeneration.carte_du_numero(numero_de_carte), DonneesBatiments.TRESOR_DE_DEPART)
	ville.numero_de_carte = numero_de_carte
	ville.difficulte = ReglesDifficulte.difficulte_connue(difficulte)
	ville.reglages_d_essai = reglages_d_essai
	ville.tresor = int(ReglesDifficulte.valeur(ville, "tresor_de_depart"))
	return ville


## Réservé aux outils d'équilibrage (jamais changé par le jeu) : multiplie tous les prix, pour essayer une hausse
## avant de l'écrire dans data/. Les chemins et les habitations ne changent pas.
static var facteur_des_prix_d_essai: float = 1.0


## Le coût d'un bâtiment, en deniers.
static func cout_de(batiment: String) -> int:
	var cout: int = DonneesBatiments.BATIMENTS[batiment]["cout"]
	if facteur_des_prix_d_essai == 1.0 or batiment in [DonneesBatiments.BATIMENT_ROUTE, DonneesMaisons.BATIMENT_HABITATION]:
		return cout
	return roundi(cout * facteur_des_prix_d_essai)


## Dit si on pourrait construire ici, sans rien changer.
## Utile pour l'aperçu vert / rouge.
static func peut_construire(ville: Ville, batiment: String, x: int, y: int) -> Resultat:
	var verdict := _peut_poser(ville, x, y)

	if not verdict.ok:
		return verdict

	# Partie d'apprentissage : seulement ce que l'étape demande, sur ses cases (ReglesTuto.pose_permise).
	if not ReglesTuto.pose_permise(ville, batiment, x, y):
		return Resultat.refus(Resultat.HORS_DU_TUTO)

	# Un bâtiment sous cadenas (REGLES.md, section 18) ne se pose pas.
	if not ReglesOuverture.est_ouvert(ville, batiment):
		return Resultat.refus(Resultat.BATIMENT_FERME)

	if ville.tresor < cout_de(batiment):
		return Resultat.refus(Resultat.FONDS_INSUFFISANTS)

	return Resultat.reussite()


## La case est-elle libre et constructible ? (L'argent n'est pas regardé.)
static func _peut_poser(ville: Ville, x: int, y: int) -> Resultat:
	if not ReglesCarte.est_dans_la_carte(ville.carte, x, y):
		return Resultat.refus(Resultat.HORS_CARTE)

	var case_visee := ReglesCarte.lire_case(ville.carte, x, y)

	# Nouvelles terres (REGLES.md, 23) : rien ne se pose sur une terre pas encore achetée.
	if ReglesTerres.est_scellee(ville, x, y):
		return Resultat.refus(Resultat.TERRE_SCELLEE)

	if not DonneesCarte.TERRAIN_CONSTRUCTIBLE[case_visee.terrain]:
		return Resultat.refus(Resultat.TERRAIN_INTERDIT)

	if case_visee.batiment != Case.AUCUN_BATIMENT:
		return Resultat.refus(Resultat.CASE_OCCUPEE)

	return Resultat.reussite()


## Construit un bâtiment et débite le trésor.
## En cas de refus, **rien n'est modifié** : ni la carte, ni l'argent.
static func construire(ville: Ville, batiment: String, x: int, y: int) -> Resultat:
	return _construire(ville, batiment, x, y, 0)


## Parmi ces cases, celles où l'on pourrait construire, dans l'ordre donné,
## tant que le trésor suffit pour toutes celles d'avant. Ne change rien.
static func cases_constructibles(ville: Ville, batiment: String, cases: Array[Vector2i]) -> Array[Vector2i]:
	var cout := cout_de(batiment)
	var reste := ville.tresor
	var posables: Array[Vector2i] = []
	if not ReglesOuverture.est_ouvert(ville, batiment):
		return posables

	for p in cases:
		if posables.has(p) or not _peut_poser(ville, p.x, p.y).ok or not ReglesTuto.pose_permise(ville, batiment, p.x, p.y):
			continue
		if reste < cout:
			break
		reste -= cout
		posables.append(p)

	return posables


## Construit le même bâtiment sur plusieurs cases (S12.4) : chaque case posable
## coûte son prix normal, les autres sont ignorées. Un seul « Retour » défait
## tout le lot. Renvoie le nombre de bâtiments posés.
static func construire_en_serie(ville: Ville, batiment: String, cases: Array[Vector2i]) -> int:
	var lot := 1
	for action in ville.historique:
		lot = maxi(lot, action.lot + 1)

	var posees := 0
	for p in cases_constructibles(ville, batiment, cases):
		if _construire(ville, batiment, p.x, p.y, lot).ok:
			posees += 1

	return posees


static func _construire(ville: Ville, batiment: String, x: int, y: int, lot: int) -> Resultat:
	var verdict := peut_construire(ville, batiment, x, y)

	if not verdict.ok:
		return verdict

	var case_visee := ReglesCarte.lire_case(ville.carte, x, y)
	var avant := _photographier(ville, x, y)

	ReglesCarte.vider_la_case(case_visee)
	case_visee.batiment = batiment
	# Une parcelle d'habitation démarre nue : elle deviendra une tente
	# dès qu'elle touchera une route.
	case_visee.maison = EtatMaison.new() if batiment == DonneesMaisons.BATIMENT_HABITATION else null
	ville.tresor -= cout_de(batiment)
	# Poser une habitation peut ouvrir des cadenas (section 18) ; « Retour » ne les referme pas. Seul un terrain peut
	# en ouvrir (les autres ouvertures viennent de la montée des habitations, vue à chaque mois) : on évite de relire
	# toute la ville à chaque construction.
	if batiment == DonneesMaisons.BATIMENT_HABITATION:
		ReglesOuverture.mettre_a_jour(ville)

	_retenir(ville, avant, lot)

	return Resultat.reussite()


## Dit si on pourrait démolir ici, sans rien changer. Sur un rocher, « démolir » le déblaie (REGLES.md, 1.1) :
## il faut alors de quoi payer.
static func peut_demolir(ville: Ville, x: int, y: int) -> Resultat:
	if not ReglesCarte.est_dans_la_carte(ville.carte, x, y):
		return Resultat.refus(Resultat.HORS_CARTE)

	if ReglesTuto.plan_impose(ville):
		return Resultat.refus(Resultat.DEMOLITION_DU_TUTO)

	if ReglesTerres.est_scellee(ville, x, y):
		return Resultat.refus(Resultat.TERRE_SCELLEE)

	if est_un_rocher_a_deblayer(ville, x, y):
		if ville.tresor < DonneesCarte.COUT_DU_DEBLAIEMENT:
			return Resultat.refus(Resultat.FONDS_INSUFFISANTS)
		return Resultat.reussite()

	if ReglesCarte.lire_case(ville.carte, x, y).batiment == Case.AUCUN_BATIMENT:
		return Resultat.refus(Resultat.CASE_VIDE)

	return Resultat.reussite()


## La case est-elle un rocher qu'on peut déblayer (REGLES.md, 1.1) ?
static func est_un_rocher_a_deblayer(ville: Ville, x: int, y: int) -> bool:
	if not ReglesCarte.est_dans_la_carte(ville.carte, x, y):
		return false
	var c := ReglesCarte.lire_case(ville.carte, x, y)
	return c.terrain == DonneesCarte.TERRAIN_ROCHER and c.batiment == Case.AUCUN_BATIMENT


## Démolit le bâtiment posé sur la case, ou déblaie le rocher (REGLES.md, 1.1 : la case devient de la terre
## des morts, contre COUT_DU_DEBLAIEMENT oboles ; « Retour » le défait et rend l'argent).
## Le remboursement d'un bâtiment est de 0 % en V1 : on ne récupère rien.
static func demolir(ville: Ville, x: int, y: int) -> Resultat:
	var verdict := peut_demolir(ville, x, y)

	if not verdict.ok:
		return verdict

	var case_visee := ReglesCarte.lire_case(ville.carte, x, y)
	var batiment := case_visee.batiment
	var avant := _photographier(ville, x, y)

	if est_un_rocher_a_deblayer(ville, x, y):
		case_visee.terrain = DonneesCarte.TERRAIN_DEBLAYE
		ville.tresor -= DonneesCarte.COUT_DU_DEBLAIEMENT
		_retenir(ville, avant, 0)
		return Resultat.reussite()

	ReglesCarte.vider_la_case(case_visee)
	ville.tresor += floori(cout_de(batiment) * DonneesBatiments.PART_REMBOURSEE_A_LA_DEMOLITION)

	# Le blé meurt avec son grenier : la ville ne garde que ce que ses greniers
	# restants peuvent contenir (REGLES.md, section 5). Démolir autre chose ne
	# touche pas au blé.
	if batiment == DonneesBatiments.BATIMENT_GRENIER:
		ville.ble = mini(ville.ble, capacite_de_stockage(ville))

	_retenir(ville, avant, 0)

	return Resultat.reussite()


## REGLES.md, section 20 : peut-on mettre au repos (ou réveiller) le bâtiment de cette case ? Il faut un bâtiment
## qui emploie des travailleurs.
static func peut_mettre_au_repos(ville: Ville, x: int, y: int) -> bool:
	if not ReglesCarte.est_dans_la_carte(ville.carte, x, y):
		return false
	return ReglesMainDOeuvre.travailleurs_de(ReglesCarte.lire_case(ville.carte, x, y).batiment) > 0


## Met au repos le bâtiment de la case, ou le réveille s'il dormait (section 20). Gratuit ; « Retour » le défait.
## Renvoie false si ce bâtiment ne peut pas être mis au repos.
static func basculer_le_repos(ville: Ville, x: int, y: int) -> bool:
	if not peut_mettre_au_repos(ville, x, y):
		return false
	var avant := _photographier(ville, x, y)
	var c := ReglesCarte.lire_case(ville.carte, x, y)
	c.au_repos = not c.au_repos
	_retenir(ville, avant, 0)
	return true


## Détruit le bâtiment d'une case **sans que le joueur l'ait voulu** (émeute,
## incendie, effondrement) : aucun remboursement, et ce n'est pas une action
## qu'on peut défaire.
##
## Les actions passées sur cette case sont oubliées : sinon « ↩ Retour » sur
## la construction du bâtiment rasé rendrait son prix au joueur.
static func raser(ville: Ville, x: int, y: int) -> void:
	var case_visee := ReglesCarte.lire_case(ville.carte, x, y)
	var batiment := case_visee.batiment

	ReglesCarte.vider_la_case(case_visee)

	if batiment == DonneesBatiments.BATIMENT_GRENIER:
		ville.ble = mini(ville.ble, capacite_de_stockage(ville))

	ville.historique.assign(ville.historique.filter(
		func(action: ActionAnnulable) -> bool: return action.x != x or action.y != y
	))


## Ce qu'il faut savoir d'une case et de la ville juste avant une action.
static func _photographier(ville: Ville, x: int, y: int) -> Dictionary:
	return {
		"x": x,
		"y": y,
		"case_avant": ReglesCarte.lire_case(ville.carte, x, y).copier(),
		"tresor_avant": ville.tresor,
		"ble_avant": ville.ble,
	}


## Range l'action dans l'historique, avec ce qu'elle a changé.
static func _retenir(ville: Ville, avant: Dictionary, lot: int) -> void:
	var action := ActionAnnulable.new(
		avant["x"],
		avant["y"],
		avant["case_avant"],
		ville.tresor - int(avant["tresor_avant"]),
		int(avant["ble_avant"]) - ville.ble,
	)
	action.lot = lot
	ville.historique.append(action)

	# On oublie les plus anciennes, un lot entier à la fois. Un lot qui tient
	# à lui seul toute la mémoire est gardé en entier.
	while ville.historique.size() > ACTIONS_ANNULABLES_GARDEES:
		var premier: ActionAnnulable = ville.historique[0]
		if premier.lot != 0 and premier.lot == action.lot:
			break
		ville.historique.pop_front()
		while premier.lot != 0 and not ville.historique.is_empty() and ville.historique[0].lot == premier.lot:
			ville.historique.pop_front()


## Y a-t-il quelque chose à défaire ?
static func peut_annuler(ville: Ville) -> bool:
	# Partie d'apprentissage : chaque pose est sur sa case prévue, il n'y a rien à rattraper (et défaire une étape
	# déjà validée casserait le plan).
	return not ville.historique.is_empty() and not ReglesTuto.plan_impose(ville)


## Défait la dernière construction ou démolition.
##
## La case redevient ce qu'elle était ; l'argent dépensé est rendu (ou l'argent
## gagné repris) ; le blé détruit avec un grenier revient, dans la limite de ce
## que les greniers peuvent contenir. Ce qui s'est passé depuis — les impôts
## des mois écoulés, par exemple — n'est pas touché.
##
## Renvoie false s'il n'y avait rien à défaire.
static func annuler_la_derniere_action(ville: Ville) -> bool:
	if not peut_annuler(ville):
		return false

	var action: ActionAnnulable = ville.historique.pop_back()
	_defaire(ville, action)

	# Une pose en série se défait d'un seul coup.
	while action.lot != 0 and not ville.historique.is_empty() and ville.historique.back().lot == action.lot:
		_defaire(ville, ville.historique.pop_back())

	return true


static func _defaire(ville: Ville, action: ActionAnnulable) -> void:
	var case_visee := ReglesCarte.lire_case(ville.carte, action.x, action.y)

	# Un rocher déblayé revient (REGLES.md, 1.1).
	case_visee.terrain = action.case_avant.terrain
	case_visee.batiment = action.case_avant.batiment
	case_visee.maison = null if action.case_avant.maison == null else action.case_avant.maison.copier()
	case_visee.age = action.case_avant.age
	case_visee.en_feu = action.case_avant.en_feu
	case_visee.mois_d_inondation = action.case_avant.mois_d_inondation
	case_visee.travailleurs_manquants = action.case_avant.travailleurs_manquants
	case_visee.au_repos = action.case_avant.au_repos
	ville.tresor -= action.ecart_tresor
	ville.ble = mini(ville.ble + action.ble_detruit, capacite_de_stockage(ville))
	for id in action.jalons:
		ville.jalons.erase(id)


## Compte les bâtiments d'un type donné.
static func compter_batiments(ville: Ville, batiment: String) -> int:
	var nombre := 0
	for c in ville.carte.cases:
		if c.batiment == batiment:
			nombre += 1
	return nombre


## Ce que les greniers qui fonctionnent peuvent recevoir de la récolte
## (REGLES.md, 12.2 : un grenier à l'arrêt ne reçoit rien).
static func capacite_de_reception(ville: Ville) -> int:
	var greniers := 0
	for c in ville.carte.cases:
		if c.batiment == DonneesBatiments.BATIMENT_GRENIER and not c.est_a_l_arret():
			greniers += 1
	return greniers * DonneesEconomie.CAPACITE_DUN_GRENIER


## Ce que la ville peut stocker en tout, d'après ses greniers.
static func capacite_de_stockage(ville: Ville) -> int:
	return compter_batiments(ville, DonneesBatiments.BATIMENT_GRENIER) * DonneesEconomie.CAPACITE_DUN_GRENIER
