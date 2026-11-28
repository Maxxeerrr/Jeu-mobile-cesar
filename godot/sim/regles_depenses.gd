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
	# Le multiplicateur de la difficulté, lu une fois (même calcul que ReglesDifficulte.frais, bâtiment par bâtiment).
	var facteur := float(ReglesDifficulte.valeur(ville, "facteur_des_frais"))
	var sans_facteur := is_equal_approx(facteur, 1.0)
	for c in ville.carte.cases:
		if c.batiment != Case.AUCUN_BATIMENT:
			var de_base := int(DonneesBatiments.BATIMENTS[c.batiment]["entretien"])
			var entretien := de_base if sans_facteur else ceili(de_base * facteur)
			# REGLES.md, section 20 : au repos, la moitié (arrondie au-dessus).
			total += ceili(entretien * DonneesBatiments.PART_DE_L_ENTRETIEN_AU_REPOS) if c.au_repos else entretien
	return total


## Le joueur change le taux d'impôt : il prend effet dès le mois en cours.
static func changer_le_taux_d_impot(ville: Ville, taux: String) -> void:
	ville.taux_d_impot = taux


## Le tribut tombe-t-il pendant ce mois-ci ?
static func est_le_mois_du_tribut(date: DateJeu) -> bool:
	return date.mois == DonneesEconomie.MOIS_DU_TRIBUT and date.an >= DonneesEconomie.PREMIER_AN_DU_TRIBUT


## Le tribut que Rome prendrait si l'échéance tombait maintenant.
static func tribut_prevu(ville: Ville) -> int:
	# Troisième étage du Colosse (17.4) : sacrifice moins cher.
	return floori(ReglesMaisons.population(ville) * ReglesDifficulte.taxe_par_habitant(ville) * ReglesColosse.facteur_du_sacrifice(ville))


## Le joueur peut-il choisir sa déclaration maintenant ? Seulement pendant les
## mois d'avertissement d'une année où le tribut est dû (section 14.1).
static func peut_declarer(ville: Ville) -> bool:
	return ville.date.an >= DonneesEconomie.PREMIER_AN_DU_TRIBUT and tribut_en_approche(ville.date)


## Le joueur choisit sa déclaration. Renvoie false si ce n'est pas le moment
## ou si la déclaration n'existe pas.
static func changer_la_declaration(ville: Ville, declaration: String) -> bool:
	if not peut_declarer(ville) or not DonneesEconomie.DECLARATIONS.has(declaration):
		return false
	ville.declaration = declaration
	return true


## Le tribut payé avec cette déclaration, s'il n'y a pas de contrôle : on ne
## paie que pour les âmes déclarées (arrondies vers le bas). Le bonus du troisième étage du Colosse
## (17.4, sacrifice moins cher) s'applique aussi : avant le 2026-11-22 (mission 2), il ne jouait que
## sur le sacrifice d'un contrôle, jamais sur celui qu'on paie vraiment.
static func tribut_declare(ville: Ville, declaration: String) -> int:
	return floori(ames_declarees(ville, declaration) * ReglesDifficulte.taxe_par_habitant(ville) * ReglesColosse.facteur_du_sacrifice(ville))


## Les âmes que compte le Roi avec cette déclaration (arrondies vers le bas).
static func ames_declarees(ville: Ville, declaration: String) -> int:
	var part: int = DonneesEconomie.DECLARATION[declaration]["part"]
	return ReglesMaisons.population(ville) * part / 100


## La chance d'être contrôlé avec cette déclaration (entre 0 et 1).
static func chance_de_controle(declaration: String) -> float:
	return DonneesEconomie.DECLARATION[declaration]["controle"]


## L'amende d'un contrôle : un multiple de la somme cachée.
static func amende_du_controle(ville: Ville, declaration: String) -> int:
	return (tribut_prevu(ville) - tribut_declare(ville, declaration)) * DonneesEconomie.AMENDE_PAR_OBOLE_CACHEE


## Le nombre de mois à passer avant que le tribut soit prélevé.
## 0 : il tombe à la fin du mois en cours.
static func mois_avant_le_tribut(date: DateJeu) -> int:
	var an_de_l_echeance := maxi(date.an, DonneesEconomie.PREMIER_AN_DU_TRIBUT)

	return (an_de_l_echeance - date.an) * DonneesTemps.MOIS_PAR_AN + (DonneesEconomie.MOIS_DU_TRIBUT - date.mois)


## Faut-il prévenir le joueur que le tribut approche ?
static func tribut_en_approche(date: DateJeu) -> bool:
	return mois_avant_le_tribut(date) <= DonneesEconomie.MOIS_D_AVERTISSEMENT_DU_TRIBUT
