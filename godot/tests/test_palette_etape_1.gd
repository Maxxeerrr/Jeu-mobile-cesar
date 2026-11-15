extends GutTest
## Étape 1 de la refonte visuelle (palette et sol) : les couleurs gardent un seul sens, les saisons
## restent douces, les routes restent plus claires que la lande. Rien ici ne touche au jeu.


func test_la_culture_n_est_plus_violette() -> void:
	var c: Color = Affichage.COULEUR_DE_CATEGORIE["culture"]
	# Le violet (rouge et bleu forts, vert faible) est réservé à la malédiction.
	assert_true(c.g >= c.r - 0.01 and c.g >= c.b - 0.2, "la culture n'est pas violette")


func test_sante_et_culture_se_separent_par_la_clarte() -> void:
	var sante: Color = Affichage.COULEUR_DE_CATEGORIE["sante"]
	var culture: Color = Affichage.COULEUR_DE_CATEGORIE["culture"]
	# Même en niveaux de gris (joueur daltonien), les deux restent distinctes.
	assert_gt(culture.get_luminance() - sante.get_luminance(), 0.15)


func test_chaque_canal_des_saisons_reste_entre_90_et_100_pour_cent() -> void:
	for saison in LumiereDuRoyaume.SAISONS:
		var t: Color = saison[1]
		for canal in [t.r, t.g, t.b]:
			assert_between(canal, 0.9 - 0.0001, 1.0 + 0.0001)


func test_la_route_pavee_reste_plus_claire_que_la_lande_et_ses_joints_plus_sombres() -> void:
	assert_gt(Affichage.COULEUR_SABLE.get_luminance(), Affichage.COULEUR_TERRE_DES_MORTS.get_luminance())
	assert_lt(Affichage.COULEUR_JOINT.get_luminance(), Affichage.COULEUR_SABLE_GRAIN.get_luminance())
	assert_lt(Affichage.COULEUR_SABLE.get_luminance(), 0.4)


func test_le_socle_est_neutre_et_seuls_les_services_ont_un_lisere() -> void:
	assert_eq(Affichage.CATEGORIES_A_LISERE, ["sante", "culture", "securite"] as Array[String])
	assert_false(Affichage.CATEGORIES_A_LISERE.has("habitation"))


func test_l_encens_de_la_culture_suit_la_couleur_de_la_culture_et_n_est_pas_violet() -> void:
	var fumee: Color = Fumees.SORTES["culture"]["couleur"]
	var culture: Color = Affichage.COULEUR_DE_CATEGORIE["culture"]
	assert_almost_eq(fumee.r, culture.r, 0.01)
	assert_almost_eq(fumee.g, culture.g, 0.01)
	assert_almost_eq(fumee.b, culture.b, 0.01)
	assert_true(fumee.g >= fumee.r, "pas de violet dans l'encens")


func test_la_lande_est_plus_sombre_que_la_route_pavee() -> void:
	# Les routes se lisent par leur pavé clair et leur bordure ; la lande reste un fond calme.
	assert_lt(Affichage.COULEUR_TERRE_DES_MORTS.get_luminance(), Affichage.COULEUR_SABLE.get_luminance())
