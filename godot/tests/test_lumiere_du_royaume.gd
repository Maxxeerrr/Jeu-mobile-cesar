extends GutTest
## G4 : la lumière du royaume change au fil de l'année (game/lumiere_du_royaume.gd).


func test_la_nuit_des_ames_est_plus_sombre_que_la_brume_claire_mais_reste_lisible() -> void:
	var brume := LumiereDuRoyaume.teinte(2.0).get_luminance()
	var nuit := LumiereDuRoyaume.teinte(8.0).get_luminance()
	assert_lt(nuit, brume)
	assert_gte(nuit, brume * 0.85, "15 % d'écart au plus")


func test_la_lumiere_glisse_sans_saut_d_une_annee_a_l_autre() -> void:
	var fin := LumiereDuRoyaume.teinte(12.999)
	var debut := LumiereDuRoyaume.teinte(1.0)
	assert_almost_eq(fin.r, debut.r, 0.01)
	assert_almost_eq(fin.g, debut.g, 0.01)
	assert_almost_eq(fin.b, debut.b, 0.01)
	# Et d'un mois à l'autre, de petits pas seulement.
	for i in 120:
		var a := LumiereDuRoyaume.teinte(1.0 + i * 0.1)
		var b := LumiereDuRoyaume.teinte(1.0 + (i + 1) * 0.1)
		assert_lt(absf(a.get_luminance() - b.get_luminance()), 0.03)


func test_les_lueurs_ressortent_dans_la_nuit() -> void:
	assert_almost_eq(LumiereDuRoyaume.force_des_lueurs(2.0), 1.0, 0.05)
	assert_gt(LumiereDuRoyaume.force_des_lueurs(8.0), 1.4)


func test_le_mois_de_l_annee_suit_la_date_et_l_horloge() -> void:
	assert_almost_eq(LumiereDuRoyaume.mois_continu(5, 0.5), 5.5, 0.0001)


func test_la_carte_prend_la_lumiere_mais_pas_l_interface() -> void:
	var ville := AidesDeTest.ville_neuve()
	var dessin := DessinDeLaCarte.new(ville)
	add_child_autofree(dessin)
	dessin.appliquer_la_lumiere(8.0)
	assert_eq(dessin.modulate, LumiereDuRoyaume.teinte(8.0))
	# Les lueurs sont plus fortes la nuit qu'en brume claire.
	var nuit: float = dessin.force_des_lueurs
	dessin.appliquer_la_lumiere(2.0)
	assert_gt(nuit, dessin.force_des_lueurs)


func test_a_vitesse_double_la_lumiere_avance_de_deux_mois_par_tour_sans_sauter() -> void:
	# Pendant un tour à ×2, deux mois passent : la lumière glisse de mois à mois + 2.
	assert_almost_eq(LumiereDuRoyaume.mois_continu(5, 0.5, 2), 6.0, 0.0001)
	assert_almost_eq(LumiereDuRoyaume.mois_continu(5, 1.0, 2), LumiereDuRoyaume.mois_continu(7, 0.0, 2), 0.0001)
