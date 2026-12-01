class_name ReglesMecontentement
extends RefCounted
## Famine, mécontentement et révolte (REGLES.md, sections 10.5 à 10.7)
## — traduction de src/sim/mecontentement.ts.
##
## Les « causes du mois » sont un dictionnaire { "famine": bool, "tribut_impaye": bool } :
## ce qui s'est passé ce mois-ci et que la ville ne peut pas deviner seule.
##
## Un « bâtiment détruit » est un dictionnaire { "x", "y", "batiment" }.


## Les habitations où vit quelqu'un : de la tente au palais.
static func habitations_occupees(ville: Ville) -> Array[Dictionary]:
	var occupees: Array[Dictionary] = []
	for m in ReglesMaisons.maisons_de_la_ville(ville):
		if (m["etat"] as EtatMaison).niveau != DonneesMaisons.NIVEAU_LE_PLUS_BAS:
			occupees.append(m)
	return occupees


## Compte un mois de famine (ou remet le compteur à zéro), et fait abandonner
## des habitations au-delà des mois tolérés.
##
## Les habitations abandonnées sont prises dans l'ordre de lecture de la carte
## (de haut en bas, de gauche à droite) : aucun hasard.
##
## Renvoie le nombre d'habitations abandonnées.
static func compter_la_famine(ville: Ville, famine: bool) -> int:
	if not famine:
		ville.mois_de_famine = 0
		return 0

	ville.mois_de_famine += 1

	if ville.mois_de_famine <= DonneesEconomie.MOIS_DE_FAMINE_TOLERES:
		return 0

	var occupees := habitations_occupees(ville)

	if occupees.is_empty():
		return 0

	var nombre := mini(
		occupees.size(),
		maxi(
			DonneesEconomie.HABITATIONS_ABANDONNEES_AU_MINIMUM,
			ceili(occupees.size() * DonneesEconomie.PART_DES_HABITATIONS_ABANDONNEES),
		),
	)

	for m in occupees.slice(0, nombre):
		var etat: EtatMaison = m["etat"]
		etat.niveau = DonneesMaisons.NIVEAU_LE_PLUS_BAS
		etat.mois_de_patience = 0

	return nombre


## Les habitations occupées qu'aucun bâtiment n'approvisionne en eau.
## `couverture` : celle de la ville si on l'a déjà (voir ReglesRayons.couverture_ou_calcul), sinon {}.
static func habitations_sans_eau(ville: Ville, couverture: Dictionary = {}) -> int:
	var nombre := 0
	# Les points d'eau de toute la ville, calculés une seule fois.
	var eau: PackedByteArray = ReglesRayons.couverture_ou_calcul(ville, couverture)["eau"]
	# (Les cases lues directement : même résultat que la liste des habitations occupées, sans la fabriquer.)
	var cases := ville.carte.cases
	for index in cases.size():
		var etat := cases[index].maison
		if etat != null and etat.niveau != DonneesMaisons.NIVEAU_LE_PLUS_BAS and eau[index] == 0:
			nombre += 1
	return nombre


## Le nombre d'habitations occupées (même compte que habitations_occupees(ville).size(), sans fabriquer la liste).
static func nombre_d_habitations_occupees(ville: Ville) -> int:
	var nombre := 0
	for c in ville.carte.cases:
		if c.maison != null and c.maison.niveau != DonneesMaisons.NIVEAU_LE_PLUS_BAS:
			nombre += 1
	return nombre


## La colère du mois due aux habitations sans eau (10.6, adoucie en 21.2) : +1 par habitation, au plus +10, et
## jamais plus que +1 par tranche commencée de 2 % des habitations occupées (une grande ville ne s'enrage plus
## pour une poignée de maisons). `sans_eau` : le nombre si on l'a déjà (-1 : on le compte ici).
static func colere_du_manque_d_eau(ville: Ville, couverture: Dictionary = {}, sans_eau: int = -1) -> int:
	var nombre := sans_eau if sans_eau >= 0 else habitations_sans_eau(ville, couverture)
	if nombre <= 0:
		return 0
	var occupees := maxi(1, nombre_d_habitations_occupees(ville))
	var par_la_part := ceili(nombre * 100.0 / occupees / DonneesEconomie.POURCENT_SANS_EAU_PAR_POINT)
	return mini(DonneesEconomie.MECONTENTEMENT_SANS_EAU_AU_PLUS,
			mini(nombre * DonneesEconomie.MECONTENTEMENT_PAR_HABITATION_SANS_EAU, par_la_part))


## Garde la jauge entre 0 et 100.
static func _borner(valeur: int) -> int:
	return clampi(valeur, DonneesEconomie.MECONTENTEMENT_MINIMUM, DonneesEconomie.MECONTENTEMENT_MAXIMUM)


## De combien la jauge bouge ce mois-ci : on additionne toutes les causes.
## Si aucune cause ne l'a fait monter, la ville se calme un peu.
## `couverture` : celle de la ville si on l'a déjà (voir ReglesRayons.couverture_ou_calcul), sinon {}.
static func variation_du_mecontentement(ville: Ville, causes: Dictionary, couverture: Dictionary = {}) -> int:
	var du_taux: int = DonneesEconomie.MECONTENTEMENT_DU_TAUX[ville.taux_d_impot]
	var hausses: Array[int] = [
		DonneesEconomie.MECONTENTEMENT_FAMINE if causes["famine"] else 0,
		maxi(0, du_taux),
		DonneesEconomie.MECONTENTEMENT_TRESOR_NEGATIF if ville.tresor < 0 else 0,
		colere_du_manque_d_eau(ville, couverture),
		DonneesEconomie.MECONTENTEMENT_TRIBUT_IMPAYE if causes["tribut_impaye"] else 0,
		DonneesEconomie.MECONTENTEMENT_DU_CONTROLE if causes.get("controle", false) else 0,
	]
	var total_des_hausses := 0
	for hausse in hausses:
		total_des_hausses += hausse
	var baisse_du_taux := mini(0, du_taux)

	# Quatrième étage du Colosse (17.4) : la ville se calme un peu plus chaque mois.
	return total_des_hausses + baisse_du_taux + (0 if total_des_hausses > 0 else DonneesEconomie.MECONTENTEMENT_CALME) - ReglesColosse.calme_en_plus(ville)


## Met la jauge à jour pour le mois écoulé.
static func mettre_a_jour_le_mecontentement(ville: Ville, causes: Dictionary) -> void:
	ville.mecontentement = _borner(ville.mecontentement + variation_du_mecontentement(ville, causes))


## À partir de 80, les habitants refusent de payer l'impôt.
static func refus_de_l_impot(ville: Ville) -> bool:
	return ville.mecontentement >= DonneesEconomie.SEUIL_DE_REFUS_DE_L_IMPOT


## Les bâtiments que viserait une émeute : les plus chers, hors routes et
## habitations. À prix égal, le premier dans l'ordre de lecture de la carte.
## Combien de bâtiments une révolte détruit : au moins BATIMENTS_DETRUITS_PAR_EMEUTE, et PART_DETRUITE_PAR_EMEUTE des
## bâtiments de la ville (routes exceptées, maisons comprises), arrondi au-dessus (2026-12-01, REGLES.md 10.7).
static func batiments_detruits_par_l_emeute(ville: Ville) -> int:
	var batiments := 0
	for c in ville.carte.cases:
		if c.batiment != Case.AUCUN_BATIMENT and c.batiment != DonneesBatiments.BATIMENT_ROUTE:
			batiments += 1
	return maxi(DonneesEconomie.BATIMENTS_DETRUITS_PAR_EMEUTE, ceili(batiments * DonneesEconomie.PART_DETRUITE_PAR_EMEUTE))


static func cibles_de_l_emeute(ville: Ville) -> Array[Dictionary]:
	var largeur := ville.carte.largeur
	var cibles: Array[Dictionary] = []

	for index in ville.carte.cases.size():
		var batiment := ville.carte.cases[index].batiment
		if batiment != Case.AUCUN_BATIMENT \
				and batiment != DonneesBatiments.BATIMENT_ROUTE \
				and batiment != DonneesMaisons.BATIMENT_HABITATION:
			@warning_ignore("integer_division")
			var y: int = index / largeur
			cibles.append({"x": index % largeur, "y": y, "batiment": batiment, "_ordre": index})

	# Piège GDScript : sort_custom ne garde pas forcément l'ordre des égalités.
	# On départage donc explicitement par l'ordre de lecture.
	cibles.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var cout_a: int = DonneesBatiments.BATIMENTS[a["batiment"]]["cout"]
		var cout_b: int = DonneesBatiments.BATIMENTS[b["batiment"]]["cout"]
		if cout_a != cout_b:
			return cout_a > cout_b
		return a["_ordre"] < b["_ordre"]
	)

	var retenues: Array[Dictionary] = []
	for cible in cibles.slice(0, batiments_detruits_par_l_emeute(ville)):
		retenues.append({"x": cible["x"], "y": cible["y"], "batiment": cible["batiment"]})
	return retenues


## Si la jauge est à 100 : émeute. Les bâtiments les plus chers sont rasés et
## la jauge retombe. Renvoie ce qui a été détruit (rien s'il n'y a pas d'émeute).
static func declencher_l_emeute(ville: Ville) -> Array[Dictionary]:
	if ville.mecontentement < DonneesEconomie.SEUIL_D_EMEUTE:
		return []

	var cibles := cibles_de_l_emeute(ville)

	for cible in cibles:
		ReglesVille.raser(ville, cible["x"], cible["y"])

	ville.mecontentement = DonneesEconomie.MECONTENTEMENT_APRES_EMEUTE

	return cibles
