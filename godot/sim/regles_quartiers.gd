class_name ReglesQuartiers
extends RefCounted
## Les quartiers illuminés (REGLES.md, 21.5). Logique pure : aucun nœud, aucun affichage.
##
## L'état « allumée » d'une habitation (au moins DonneesMaisons.SERVICES_POUR_UNE_MAISON_ALLUMEE services) vivait dans
## l'affichage (game/carte_de_lumiere.gd) ; il est décidé ici, et l'affichage le lit.
## Le calcul est déterministe : carrés fixes de DonneesQuartiers.COTE cases, parcourus dans l'ordre de lecture de la
## carte (de gauche à droite, puis de haut en bas).


## Une habitation où vivent des habitants (une habitation vide n'en est pas une).
static func est_habitee(c: Case) -> bool:
	return c.maison != null and int(DonneesMaisons.HABITANTS_PAR_NIVEAU.get(c.maison.niveau, 0)) > 0


## Une habitation habitée est allumée quand elle reçoit au moins SERVICES_POUR_UNE_MAISON_ALLUMEE services.
static func est_allumee(c: Case, services: int) -> bool:
	return est_habitee(c) and services >= DonneesMaisons.SERVICES_POUR_UNE_MAISON_ALLUMEE


## Le nombre de quartiers sur chaque côté de la carte.
static func quartiers_en_largeur(ville: Ville) -> int:
	return ville.carte.largeur / DonneesQuartiers.COTE


static func quartiers_en_hauteur(ville: Ville) -> int:
	return ville.carte.hauteur / DonneesQuartiers.COTE


## Le quartier (colonne, rangée) qui contient la case ; (-1, -1) si la case est sur un bord sans quartier.
static func quartier_de(ville: Ville, x: int, y: int) -> Vector2i:
	var q := Vector2i(x / DonneesQuartiers.COTE, y / DonneesQuartiers.COTE)
	if x < 0 or y < 0 or q.x >= quartiers_en_largeur(ville) or q.y >= quartiers_en_hauteur(ville):
		return Vector2i(-1, -1)
	return q


## Le bilan de chaque quartier, dans l'ordre de lecture :
## [{ "quartier": Vector2i, "habitations": n, "allumees": n, "sans_nourriture": n, "illumine": bool,
##    "manques": { service: nombre d'habitations non allumées à qui il manque ce service } }].
## `couverture` : celle de la ville si on l'a déjà (ReglesRayons.couverture_ou_calcul), sinon {}.
## `avec_les_manques` : false pour ne pas compter les services manquants (le compte du mois n'en a pas besoin : plus
## rapide, même résultat pour « illumine »).
static func bilan(ville: Ville, couverture: Dictionary = {}, avec_les_manques: bool = true) -> Array[Dictionary]:
	var cou := ReglesRayons.couverture_ou_calcul(ville, couverture)
	var services := ReglesRayons.services_par_case(cou)
	var nourriture: PackedByteArray = cou[DonneesServices.SERVICE_NOURRITURE]
	var largeur := ville.carte.largeur
	var resultat: Array[Dictionary] = []
	for qy in quartiers_en_hauteur(ville):
		for qx in quartiers_en_largeur(ville):
			var habitations := 0
			var allumees := 0
			var sans_nourriture := 0
			var manques := {}
			for y in range(qy * DonneesQuartiers.COTE, (qy + 1) * DonneesQuartiers.COTE):
				for x in range(qx * DonneesQuartiers.COTE, (qx + 1) * DonneesQuartiers.COTE):
					var index := y * largeur + x
					var c := ville.carte.cases[index]
					if not est_habitee(c):
						continue
					habitations += 1
					if nourriture[index] == 0:
						sans_nourriture += 1
					if est_allumee(c, services[index]):
						allumees += 1
					elif avec_les_manques:
						for service in DonneesServices.SERVICES:
							if (cou[service] as PackedByteArray)[index] == 0:
								manques[service] = int(manques.get(service, 0)) + 1
			resultat.append({
				"quartier": Vector2i(qx, qy), "habitations": habitations, "allumees": allumees,
				"sans_nourriture": sans_nourriture, "manques": manques,
				"illumine": est_illumine(habitations, allumees, sans_nourriture),
			})
	return resultat


## La règle d'un quartier illuminé, sur ses nombres.
static func est_illumine(habitations: int, allumees: int, sans_nourriture: int) -> bool:
	return habitations >= DonneesQuartiers.HABITATIONS_MINIMUM and sans_nourriture == 0 \
			and allumees * 100 >= habitations * DonneesQuartiers.PART_ALLUMEE_MINIMUM


## Combien de maisons allumées manquent encore à ce quartier (0 s'il est illuminé ou s'il n'a pas assez
## d'habitations pour compter).
static func maisons_a_allumer(quartier: Dictionary) -> int:
	var habitations: int = quartier["habitations"]
	if quartier["illumine"] or habitations < DonneesQuartiers.HABITATIONS_MINIMUM:
		return 0
	return maxi(0, ceili(habitations * DonneesQuartiers.PART_ALLUMEE_MINIMUM / 100.0) - int(quartier["allumees"]))


## Un quartier « presque illuminé » : assez d'habitations, pas encore illuminé, et il lui manque peu de maisons
## allumées (ou seulement la nourriture).
static func est_presque_illumine(quartier: Dictionary) -> bool:
	if quartier["illumine"] or int(quartier["habitations"]) < DonneesQuartiers.HABITATIONS_MINIMUM:
		return false
	return maisons_a_allumer(quartier) <= DonneesQuartiers.MAISONS_MANQUANTES_POUR_PRESQUE


## Le service qui manque au plus grand nombre de maisons non allumées du quartier ("" si aucun) : le conseil à donner.
static func service_le_plus_manquant(quartier: Dictionary) -> String:
	var meilleur := ""
	var plus := 0
	# Ordre de DonneesServices.SERVICES en cas d'égalité : déterministe.
	for service in DonneesServices.SERVICES:
		var n := int((quartier["manques"] as Dictionary).get(service, 0))
		if n > plus:
			plus = n
			meilleur = service
	if int(quartier["sans_nourriture"]) > plus:
		meilleur = DonneesServices.SERVICE_NOURRITURE
	return meilleur


## Le nombre de quartiers illuminés.
static func nombre_illumines(ville: Ville, couverture: Dictionary = {}) -> int:
	var n := 0
	for q in bilan(ville, couverture):
		if q["illumine"]:
			n += 1
	return n


## Les habitants qui vivent dans un quartier illuminé (pour le bonus d'impôt).
static func habitants_illumines(ville: Ville, quartiers: Array[Dictionary]) -> int:
	var total := 0
	for q in quartiers:
		if not q["illumine"]:
			continue
		var p: Vector2i = q["quartier"]
		for y in range(p.y * DonneesQuartiers.COTE, (p.y + 1) * DonneesQuartiers.COTE):
			for x in range(p.x * DonneesQuartiers.COTE, (p.x + 1) * DonneesQuartiers.COTE):
				var c := ReglesCarte.lire_case(ville.carte, x, y)
				if c.maison != null:
					total += int(DonneesMaisons.HABITANTS_PAR_NIVEAU.get(c.maison.niveau, 0))
	return total


## Le bonus d'impôt du mois (21.5), au taux choisi : une part de l'impôt des habitants des quartiers illuminés.
static func bonus_d_impot(ville: Ville, quartiers: Array[Dictionary]) -> int:
	var habitants := habitants_illumines(ville, quartiers)
	return floori(ReglesDepenses.impot_pour(habitants, ville.taux_d_impot) * DonneesQuartiers.BONUS_D_IMPOT)


## Compte les quartiers illuminés de la ville et les range dans la ville (fin de mois, 21.5).
static func compter(ville: Ville, couverture: Dictionary = {}) -> void:
	var quartiers := bilan(ville, couverture, false)
	var n := 0
	for q in quartiers:
		if q["illumine"]:
			n += 1
	ville.quartiers_illumines = n
	ville.habitants_illumines = habitants_illumines(ville, quartiers)
	ville.quartiers_record = maxi(ville.quartiers_record, n)
