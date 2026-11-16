extends GutTest
## Un bâtiment qu'on pose surgit du sol (game/effets_de_la_carte.gd) : petit et transparent
## au début, à sa taille ensuite. Un décor : rien ne change dans la simulation.

var ville: Ville
var dessin: DessinDeLaCarte
var case_libre: Vector2i


func before_each() -> void:
	ville = AidesDeTest.ville_neuve()
	ville.tresor = 100000
	dessin = DessinDeLaCarte.new(ville)
	add_child_autofree(dessin)
	dessin.rafraichir() # la première photo : les animations partent de là
	case_libre = AidesDeTest.premiere_case(ville.carte, "herbe")


func test_un_batiment_pose_surgit_petit_et_transparent() -> void:
	assert_true(ReglesVille.construire(ville, "puits", case_libre.x, case_libre.y).ok)
	dessin.rafraichir()
	assert_lt(dessin.effets.echelle_de_rebond(case_libre), 0.9, "petit au début")
	assert_lt(dessin.effets.opacite_de_pose(case_libre), 1.0, "transparent au début")
	assert_true(dessin.effets.a_des_batiments_animes())


func test_apres_la_pose_il_est_a_sa_taille_normale() -> void:
	ReglesVille.construire(ville, "puits", case_libre.x, case_libre.y)
	dessin.rafraichir()
	dessin.effets._poses[case_libre] = Time.get_ticks_msec() / 1000.0 - 10.0
	assert_almost_eq(dessin.effets.echelle_de_rebond(case_libre), 1.0, 0.001)
	assert_eq(dessin.effets.opacite_de_pose(case_libre), 1.0)
	assert_false(dessin.effets.a_des_batiments_animes(), "plus rien à animer")


func test_une_case_sans_pose_n_est_pas_animee() -> void:
	assert_eq(dessin.effets.echelle_de_rebond(case_libre), 1.0)
	assert_eq(dessin.effets.opacite_de_pose(case_libre), 1.0)


func test_demolir_ne_lance_pas_de_pose() -> void:
	ReglesVille.construire(ville, "puits", case_libre.x, case_libre.y)
	dessin.rafraichir()
	dessin.effets._poses.clear()
	ReglesVille.raser(ville, case_libre.x, case_libre.y)
	dessin.rafraichir()
	assert_false(dessin.effets._poses.has(case_libre))


func test_le_dernier_anneau_de_pose_est_efface() -> void:
	ReglesVille.construire(ville, "puits", case_libre.x, case_libre.y)
	dessin.rafraichir()
	assert_true(dessin.effets._poses.has(case_libre))
	# L'anneau a fini de s'étendre : la pose est retirée, et un redessin efface l'anneau.
	dessin.effets._poses[case_libre] = Time.get_ticks_msec() / 1000.0 - EffetsDeLaCarte.DUREE_TOTALE_DE_LA_POSE - 0.1
	dessin.effets._process(0.016)
	assert_false(dessin.effets._poses.has(case_libre), "la pose finie est retirée")


func test_il_s_etire_en_montant_puis_s_ecrase_a_l_impact() -> void:
	ReglesVille.construire(ville, "puits", case_libre.x, case_libre.y)
	dessin.rafraichir()
	var maintenant := Time.get_ticks_msec() / 1000.0
	# En montée : plus haut que large, par rapport à l'échelle de base.
	dessin.effets._poses[case_libre] = maintenant - EffetsDeLaCarte.MOMENT_DE_L_IMPACT * 0.5
	var monte := dessin.effets.deformation_de_pose(case_libre)
	assert_gt(monte.y, monte.x, "étiré en hauteur en montant")
	# Juste après l'impact : plus large que haut.
	var milieu := (EffetsDeLaCarte.MOMENT_DE_L_IMPACT + EffetsDeLaCarte.DUREE_DE_LA_POSE) / 2.0
	dessin.effets._poses[case_libre] = maintenant - milieu
	var ecrase := dessin.effets.deformation_de_pose(case_libre)
	assert_lt(ecrase.y, ecrase.x, "écrasé à l'impact")
	# Fini : forme normale.
	dessin.effets._poses[case_libre] = maintenant - 10.0
	assert_eq(dessin.effets.deformation_de_pose(case_libre), Vector2.ONE)


func test_pas_d_anneau_ni_de_poussiere_avant_l_impact() -> void:
	ReglesVille.construire(ville, "puits", case_libre.x, case_libre.y)
	var avant := dessin.effets.get_child_count()
	dessin.rafraichir()
	assert_eq(dessin.effets.get_child_count(), avant, "pas de poussière tout de suite")


func test_une_pose_en_serie_est_decalee_case_par_case() -> void:
	var libres := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true)
	assert_gte(libres.size(), 3, "il faut trois cases libres")
	for i in 3:
		assert_true(ReglesVille.construire(ville, "puits", libres[i].x, libres[i].y).ok)
	dessin.rafraichir()
	var debuts: Array[float] = []
	for i in 3:
		debuts.append(float(dessin.effets._poses[libres[i]]))
	assert_gt(debuts[1], debuts[0], "la deuxième démarre après la première")
	assert_gt(debuts[2], debuts[1], "la troisième après la deuxième")
	assert_lte(debuts[2] - debuts[0], 2.0 * EffetsDeLaCarte.DECALAGE_PAR_CASE + 0.05)
