extends GutTest
## Un bâtiment qu'on pose surgit du sol (game/effets_de_la_carte.gd) : petit et transparent
## au début, à sa taille ensuite. Un décor : rien ne change dans la simulation.

var ville: Ville
var dessin: DessinDeLaCarte
var case_libre: Vector2i


func before_each() -> void:
	ville = ReglesVille.creer_ville()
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
	dessin.effets._poses[case_libre] = Time.get_ticks_msec() / 1000.0 - EffetsDeLaCarte.DUREE_DE_L_ANNEAU - 0.1
	dessin.effets._process(0.016)
	assert_false(dessin.effets._poses.has(case_libre), "la pose finie est retirée")
