extends GutTest
## Tests de la pose en série (S12.4) : les cases d'un tracé, la construction
## d'un lot, et « Retour » qui défait tout le lot d'un coup.

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()
	ville.tresor = 1000


func _v(x: int, y: int) -> Vector2i:
	return Vector2i(x, y)


func _case(x: int, y: int) -> Case:
	return ReglesCarte.lire_case(ville.carte, x, y)


# ─── les cases du tracé ───

func test_une_route_trace_une_ligne_horizontale() -> void:
	var cases := ReglesTrace.cases_du_trace("route", _v(2, 3), _v(5, 4))

	assert_eq(cases, [_v(2, 3), _v(3, 3), _v(4, 3), _v(5, 3)] as Array[Vector2i])


func test_une_route_trace_une_ligne_verticale_vers_le_haut() -> void:
	var cases := ReglesTrace.cases_du_trace("route", _v(4, 5), _v(3, 2))

	assert_eq(cases, [_v(4, 5), _v(4, 4), _v(4, 3), _v(4, 2)] as Array[Vector2i])


func test_une_route_tracee_vers_la_gauche_part_du_depart() -> void:
	var cases := ReglesTrace.cases_du_trace("route", _v(5, 1), _v(3, 1))

	assert_eq(cases, [_v(5, 1), _v(4, 1), _v(3, 1)] as Array[Vector2i])


func test_les_parcelles_tracent_un_rectangle_plein() -> void:
	var cases := ReglesTrace.cases_du_trace("parcelle", _v(1, 1), _v(3, 2))

	assert_eq(cases.size(), 6)
	assert_eq(cases[0], _v(1, 1))
	assert_true(cases.has(_v(3, 2)))
	assert_true(cases.has(_v(2, 2)))


func test_le_rectangle_marche_dans_tous_les_sens() -> void:
	var cases := ReglesTrace.cases_du_trace("parcelle", _v(3, 2), _v(1, 1))

	assert_eq(cases.size(), 6)
	assert_eq(cases[0], _v(3, 2))
	assert_true(cases.has(_v(1, 1)))


func test_un_seul_toucher_donne_une_seule_case() -> void:
	assert_eq(ReglesTrace.cases_du_trace("route", _v(2, 2), _v(2, 2)), [_v(2, 2)] as Array[Vector2i])
	assert_eq(ReglesTrace.cases_du_trace("parcelle", _v(2, 2), _v(2, 2)).size(), 1)


func test_seules_les_routes_et_les_parcelles_se_posent_en_serie() -> void:
	assert_true(ReglesTrace.est_en_serie("route"))
	assert_true(ReglesTrace.est_en_serie("parcelle"))
	assert_false(ReglesTrace.est_en_serie("temple"))
	assert_eq(ReglesTrace.cases_du_trace("temple", _v(1, 1), _v(4, 4)).size(), 1)


# ─── construire en série ───

func test_une_serie_pose_chaque_case_au_prix_normal() -> void:
	var cases := ReglesTrace.cases_du_trace("route", _v(1, 1), _v(5, 1))

	var posees := ReglesVille.construire_en_serie(ville, "route", cases)

	assert_eq(posees, 5)
	assert_eq(ville.tresor, 1000 - 5 * ReglesVille.cout_de("route"))
	assert_eq(_case(3, 1).batiment, "route")


func test_une_serie_saute_les_cases_occupees() -> void:
	ReglesVille.construire(ville, "temple", 3, 1)
	var cases := ReglesTrace.cases_du_trace("route", _v(1, 1), _v(5, 1))

	var posees := ReglesVille.construire_en_serie(ville, "route", cases)

	assert_eq(posees, 4)
	assert_eq(_case(3, 1).batiment, "temple")


func test_une_serie_s_arrete_quand_l_argent_manque() -> void:
	ville.tresor = ReglesVille.cout_de("route") * 3 + 1
	var cases := ReglesTrace.cases_du_trace("route", _v(1, 1), _v(8, 1))

	var posees := ReglesVille.construire_en_serie(ville, "route", cases)

	assert_eq(posees, 3)
	assert_eq(ville.tresor, 1)
	assert_eq(_case(3, 1).batiment, "route")
	assert_eq(_case(4, 1).batiment, Case.AUCUN_BATIMENT)


func test_cases_constructibles_ne_change_rien() -> void:
	var cases := ReglesTrace.cases_du_trace("route", _v(1, 1), _v(4, 1))
	var tresor := ville.tresor

	assert_eq(ReglesVille.cases_constructibles(ville, "route", cases).size(), 4)
	assert_eq(ville.tresor, tresor)
	assert_eq(_case(2, 1).batiment, Case.AUCUN_BATIMENT)


func test_une_serie_sans_aucune_case_posable_ne_pose_rien() -> void:
	ville.tresor = 0

	assert_eq(ReglesVille.construire_en_serie(ville, "route", [_v(1, 1)] as Array[Vector2i]), 0)
	assert_false(ReglesVille.peut_annuler(ville))


func test_une_case_donnee_deux_fois_n_est_payee_qu_une_fois() -> void:
	var cases: Array[Vector2i] = [_v(1, 1), _v(1, 1)]

	assert_eq(ReglesVille.construire_en_serie(ville, "route", cases), 1)


# ─── Retour ───

func test_retour_defait_toute_la_serie_d_un_coup_et_rend_l_argent() -> void:
	var cases := ReglesTrace.cases_du_trace("route", _v(1, 1), _v(5, 1))
	ReglesVille.construire_en_serie(ville, "route", cases)

	assert_true(ReglesVille.annuler_la_derniere_action(ville))

	assert_eq(ville.tresor, 1000)
	assert_eq(_case(3, 1).batiment, Case.AUCUN_BATIMENT)
	assert_false(ReglesVille.peut_annuler(ville))


func test_retour_ne_defait_pas_ce_qui_a_ete_pose_avant_la_serie() -> void:
	ReglesVille.construire(ville, "temple", 8, 8)
	ReglesVille.construire_en_serie(ville, "route", ReglesTrace.cases_du_trace("route", _v(1, 1), _v(3, 1)))

	ReglesVille.annuler_la_derniere_action(ville)

	assert_eq(_case(8, 8).batiment, "temple")
	assert_eq(_case(2, 1).batiment, Case.AUCUN_BATIMENT)


func test_deux_series_se_defont_une_par_une() -> void:
	ReglesVille.construire_en_serie(ville, "route", ReglesTrace.cases_du_trace("route", _v(1, 1), _v(3, 1)))
	ReglesVille.construire_en_serie(ville, "route", ReglesTrace.cases_du_trace("route", _v(1, 2), _v(3, 2)))

	ReglesVille.annuler_la_derniere_action(ville)

	assert_eq(_case(2, 2).batiment, Case.AUCUN_BATIMENT)
	assert_eq(_case(2, 1).batiment, "route")


func test_une_tres_grande_serie_reste_defaisable_en_entier() -> void:
	ville.tresor = 100000
	var cases := ReglesTrace.cases_du_trace("parcelle", _v(0, 0), _v(9, 9))

	assert_eq(ReglesVille.construire_en_serie(ville, "parcelle", cases), 100)
	assert_true(ReglesVille.annuler_la_derniere_action(ville))

	assert_eq(ville.tresor, 100000)
	assert_eq(_case(9, 9).batiment, Case.AUCUN_BATIMENT)
