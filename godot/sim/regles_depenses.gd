class_name ReglesDepenses
extends RefCounted
## Ce que rapportent et coûtent les finances de la ville (REGLES.md, section 10)
## — traduction de src/sim/depenses.ts.


## L'impôt du mois pour un nombre d'habitants, au taux choisi.
static func impot_pour(habitants: int, taux: String) -> int:
	# Au taux bas (0,5 denier), on arrondit vers le bas pour la ville entière.
	return floori(habitants * float(DonneesEconomie.IMPOT_PAR_HABITANT[taux]))


## Ce que coûte l'entretien de tous les bâtiments de la ville, ce mois-ci.
static func entretien_du_mois(ville: Ville) -> int:
	var total := 0
	for c in ville.carte.cases:
		if c.batiment != Case.AUCUN_BATIMENT:
			total += int(DonneesBatiments.BATIMENTS[c.batiment]["entretien"])
	return total


## Le joueur change le taux d'impôt : il prend effet dès le mois en cours.
static func changer_le_taux_d_impot(ville: Ville, taux: String) -> void:
	ville.taux_d_impot = taux


## Le tribut tombe-t-il pendant ce mois-ci ?
static func est_le_mois_du_tribut(date: DateJeu) -> bool:
	return date.mois == DonneesEconomie.MOIS_DU_TRIBUT and date.an >= DonneesEconomie.PREMIER_AN_DU_TRIBUT


## Le tribut que Rome prendrait si l'échéance tombait maintenant.
static func tribut_prevu(ville: Ville) -> int:
	return ReglesMaisons.population(ville) * DonneesEconomie.TRIBUT_PAR_HABITANT


## Le nombre de mois à passer avant que le tribut soit prélevé.
## 0 : il tombe à la fin du mois en cours.
static func mois_avant_le_tribut(date: DateJeu) -> int:
	var an_de_l_echeance := maxi(date.an, DonneesEconomie.PREMIER_AN_DU_TRIBUT)

	return (an_de_l_echeance - date.an) * DonneesTemps.MOIS_PAR_AN + (DonneesEconomie.MOIS_DU_TRIBUT - date.mois)


## Faut-il prévenir le joueur que le tribut approche ?
static func tribut_en_approche(date: DateJeu) -> bool:
	return mois_avant_le_tribut(date) <= DonneesEconomie.MOIS_D_AVERTISSEMENT_DU_TRIBUT
