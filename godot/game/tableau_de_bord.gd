class_name TableauDeBord
extends RefCounted
## Ce que montrent la barre du haut (ressources, date, sacrifice) et le panneau des objectifs
## (objectif, sacrifice, travailleurs, entretien, menaces). Tout est lu dans la simulation ; rien
## n'est calculé ici sauf la variation des ressources depuis le début du mois (simple différence de
## chiffres). (Sorti de scene_jeu.gd le 2026-11-11.)


## Les données de la barre du haut. `rapport` : le rapport du dernier mois (vide au début) ;
## `variations` : { oboles, ames, offrandes } depuis le début du mois (vide si rien à montrer).
static func barre_du_haut(ville: Ville, rapport: Dictionary, variations: Dictionary) -> Dictionary:
	var habitants := ReglesMaisons.population(ville)
	var travail := ReglesMainDOeuvre.bilan(ville)
	var entretien := ReglesDepenses.entretien_du_mois(ville)
	var mois := ReglesDepenses.mois_avant_le_tribut(ville.date)
	var tribut_proche := ReglesDepenses.tribut_en_approche(ville.date)
	var montant := ReglesDepenses.tribut_declare(ville, ville.declaration)

	var details_oboles: Array[String] = ["Trésor : %d oboles" % ville.tresor]
	if not rapport.is_empty():
		details_oboles.append("Impôts du dernier mois : +%d" % rapport["impots"])
	details_oboles.append("Entretien : −%d par mois" % entretien)
	details_oboles.append("Sacrifice au Roi Sans-Tête %s : %d" % ["ce mois-ci" if mois == 0 else "dans %d mois" % mois, montant])
	if ville.mois_de_dette > 0:
		details_oboles.append("Dette depuis %d mois !" % ville.mois_de_dette)

	var details_ames: Array[String] = ["Âmes : %d (record : %d)" % [habitants, ville.population_max],
			"Travailleurs : %d / %d" % [travail["utilises"], travail["disponibles"]]]
	if not ville.partie_libre:
		details_ames.append("Objectif : %d âmes avant la fin de l'an %d" % [DonneesScenario.OBJECTIF_DE_POPULATION, DonneesScenario.AN_LIMITE])

	var details_offrandes: Array[String] = ["Offrandes : %d (entrepôts : %d au plus)" % [ville.ble, ReglesVille.capacite_de_stockage(ville)]]
	if not rapport.is_empty():
		details_offrandes.append("Le dernier mois : +%d produites, −%d données aux âmes" % [rapport["ble_stocke"], rapport["ble_consomme"]])
	if ville.mois_de_famine > 0:
		details_offrandes.append("Disette d'offrandes depuis %d mois !" % ville.mois_de_famine)

	return {
		"oboles": ville.tresor, "ames": habitants, "offrandes": ville.ble,
		"avec_variations": not variations.is_empty(),
		"oboles_var": variations.get("oboles", 0), "ames_var": variations.get("ames", 0), "offrandes_var": variations.get("offrandes", 0),
		"details_oboles": "\n".join(details_oboles), "details_ames": "\n".join(details_ames), "details_offrandes": "\n".join(details_offrandes),
		"date": "An %d, mois %d" % [ville.date.an, ville.date.mois],
		"sacrifice": ("Sacrifice : %d, ce mois-ci" % montant if mois == 0 else "Sacrifice dans %d mois" % mois),
		"sacrifice_proche": tribut_proche,
		"sacrifice_ce_mois": tribut_proche and mois == 0,
		"details_date": "Un mois passe toutes les %d secondes (à ×1).\nSacrifice au Roi Sans-Tête %s : %d oboles." % [
				int(DonneesTemps.DUREE_DUN_MOIS_MS / 1000.0), "ce mois-ci" if mois == 0 else "dans %d mois" % mois, montant],
		"impot": String(DonneesEconomie.NOM_DU_TAUX[ville.taux_d_impot]),
	}


## Les données du panneau des objectifs.
static func objectifs(ville: Ville) -> Dictionary:
	var travail := ReglesMainDOeuvre.bilan(ville)
	var mois := ReglesDepenses.mois_avant_le_tribut(ville.date)
	var eco := DonneesEconomie
	return {
		"ames": ReglesMaisons.population(ville), "objectif": DonneesScenario.OBJECTIF_DE_POPULATION, "an_limite": DonneesScenario.AN_LIMITE,
		"partie_libre": ville.partie_libre, "objectif_en_alerte": ReglesScenario.objectif_en_alerte(ville),
		"sacrifice_mois": mois, "sacrifice_montant": ReglesDepenses.tribut_declare(ville, ville.declaration),
		"declaration_possible": ReglesDepenses.peut_declarer(ville),
		"declaration_nom": eco.DECLARATION[ville.declaration]["nom"],
		"declaration_controle": roundi(ReglesDepenses.chance_de_controle(ville.declaration) * 100.0),
		"declaration_amende": ReglesDepenses.amende_du_controle(ville, ville.declaration),
		"travailleurs_utilises": travail["utilises"], "travailleurs_disponibles": travail["disponibles"],
		"a_l_arret": travail["batiments_a_l_arret"], "entretien": ReglesDepenses.entretien_du_mois(ville),
		"menaces": [
			{"nom": "Mécontentement" + (" : impôt refusé !" if ReglesMecontentement.refus_de_l_impot(ville) else ""), "valeur": ville.mecontentement, "maximum": eco.MECONTENTEMENT_MAXIMUM, "seuil": eco.SEUIL_DE_REFUS_DE_L_IMPOT},
			{"nom": "Disette", "valeur": ville.mois_de_famine, "maximum": eco.MOIS_DE_FAMINE_TOLERES + 1, "seuil": -1},
			{"nom": "Dette", "valeur": ville.mois_de_dette, "maximum": eco.MOIS_DE_DETTE_AVANT_DEFAITE, "seuil": -1},
		],
	}
