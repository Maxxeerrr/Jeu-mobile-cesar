extends GutTest
## Tests du hasard (traduction de src/sim/hasard.test.ts).


func _fixe(valeur: float) -> Callable:
	return func() -> float: return valeur


func test_un_tirage_sous_la_chance_fait_arriver_l_evenement() -> void:
	assert_true(Hasard.arrive(_fixe(0.009), 0.01))
	assert_false(Hasard.arrive(_fixe(0.01), 0.01))


func test_une_chance_nulle_n_arrive_jamais_meme_avec_un_tirage_a_0() -> void:
	assert_false(Hasard.arrive(Hasard.toujours(), 0.0))


func test_jamais_et_toujours_font_ce_qu_ils_disent() -> void:
	assert_false(Hasard.arrive(Hasard.jamais(), 0.99))
	assert_true(Hasard.arrive(Hasard.toujours(), 0.001))


func test_les_tirages_fixes_sont_rejoues_dans_l_ordre_puis_plus_rien_n_arrive() -> void:
	var hasard := Hasard.tirages_fixes([0.0, 0.5])

	assert_eq(hasard.call(), 0.0)
	assert_eq(hasard.call(), 0.5)
	assert_false(Hasard.arrive(hasard, 0.99))


func test_le_vrai_hasard_reste_entre_0_et_1() -> void:
	var hasard := Hasard.du_jeu()
	for i in 100:
		var tirage: float = hasard.call()

		assert_true(tirage >= 0.0 and tirage < 1.0, "tirage %f" % tirage)
