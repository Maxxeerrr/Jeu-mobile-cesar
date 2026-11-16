extends GutTest
## Tests des nuisances (REGLES.md, section 12.1).

const C := AidesDeTest.CENTRE_ESSAI

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()


func _construire(batiment: String, x: int, y: int) -> void:
	assert_true(ReglesVille.construire(ville, batiment, x, y).ok, "%s en (%d, %d)" % [batiment, x, y])


func _niveau() -> String:
	return ReglesCarte.lire_case(ville.carte, C, C).maison.niveau


func _passer_des_mois(nombre: int) -> void:
	for i in nombre:
		ReglesMaisons.faire_evoluer_les_maisons(ville)


## Une habitation en (C, C) avec tout ce qu'il faut pour devenir palais.
## Les services sont posés à gauche, loin de la droite où vont les nuisances.
func _tout_pour_un_palais() -> void:
	_construire("parcelle", C, C)
	_construire("route", C, C - 1)
	_construire("puits", C - 1, C)
	_construire("marche", C - 3, C)
	_construire("temple", C - 4, C)
	_construire("theatre", C - 5, C)
	_construire("thermes", C - 1, C + 1)
	_construire("ecole", C - 2, C + 1)


func test_sans_nuisance_l_habitation_monte_jusqu_au_palais() -> void:
	_tout_pour_un_palais()
	_passer_des_mois(20)

	assert_eq(_niveau(), "palais")


func test_une_ferme_a_2_cases_bloque_au_niveau_maison() -> void:
	_tout_pour_un_palais()
	_construire("ferme", C + 2, C)
	_passer_des_mois(20)

	assert_eq(_niveau(), "maison")


func test_une_ferme_a_3_cases_ne_gene_pas() -> void:
	_tout_pour_un_palais()
	_construire("ferme", C + 3, C)
	_passer_des_mois(20)

	assert_eq(_niveau(), "palais")


func test_la_distance_se_mesure_en_carre_la_diagonale_compte() -> void:
	_tout_pour_un_palais()
	_construire("grenier", C + 2, C + 2)
	_passer_des_mois(20)

	assert_eq(_niveau(), "maison")


func test_un_grenier_a_2_cases_bloque_au_niveau_maison() -> void:
	_tout_pour_un_palais()
	_construire("grenier", C + 2, C)
	_passer_des_mois(20)

	assert_eq(_niveau(), "maison")


func test_un_marche_colle_bloque_au_niveau_villa() -> void:
	_tout_pour_un_palais()
	_construire("marche", C + 1, C)
	_passer_des_mois(20)

	assert_eq(_niveau(), "villa")


func test_un_marche_a_2_cases_ne_gene_pas() -> void:
	_tout_pour_un_palais()
	_construire("marche", C + 2, C)
	_passer_des_mois(20)

	assert_eq(_niveau(), "palais")


func test_la_nuisance_la_plus_severe_l_emporte() -> void:
	_tout_pour_un_palais()
	_construire("marche", C + 1, C)
	_construire("ferme", C + 2, C + 1)
	_passer_des_mois(20)

	assert_eq(_niveau(), "maison")


func test_une_habitation_trop_haute_redescend_d_un_niveau_par_mois() -> void:
	_tout_pour_un_palais()
	_passer_des_mois(20)
	assert_eq(_niveau(), "palais")

	_construire("ferme", C + 1, C)
	_passer_des_mois(1)
	assert_eq(_niveau(), "domus")

	_passer_des_mois(2)
	assert_eq(_niveau(), "maison")


func test_quand_la_nuisance_disparait_elle_peut_remonter() -> void:
	_tout_pour_un_palais()
	_construire("ferme", C + 1, C)
	_passer_des_mois(20)
	assert_eq(_niveau(), "maison")

	ReglesVille.demolir(ville, C + 1, C)
	_passer_des_mois(20)

	assert_eq(_niveau(), "palais")


func test_la_fiche_dit_quel_batiment_bloque() -> void:
	_tout_pour_un_palais()
	_construire("grenier", C + 2, C)
	_passer_des_mois(20)

	var diagnostic: Dictionary = ReglesMaisons.diagnostic_de_la_maison(ville, C, C)

	assert_eq(diagnostic["bloquee_par"], "grenier")
	assert_eq(diagnostic["niveau_max"], "maison")
	assert_false(diagnostic["prete_pour_monter"])
	assert_eq(diagnostic["mois_avant_montee"], 0)


func test_la_fiche_ne_parle_pas_d_une_nuisance_qui_ne_gene_pas_encore() -> void:
	# Une tente près d'une ferme : la ferme bloquera plus tard, pas maintenant.
	_construire("parcelle", C, C)
	_construire("route", C, C - 1)
	_construire("ferme", C + 2, C)
	_passer_des_mois(2)
	assert_eq(_niveau(), "tente")

	assert_eq(ReglesMaisons.diagnostic_de_la_maison(ville, C, C)["bloquee_par"], "")


func test_les_valeurs_sont_celles_de_regles() -> void:
	assert_eq_deep(DonneesBatiments.NUISANCES, {
		"ferme": {"rayon": 2, "niveau_max": "maison"},
		"grenier": {"rayon": 2, "niveau_max": "maison"},
		"marche": {"rayon": 1, "niveau_max": "villa"},
	})
