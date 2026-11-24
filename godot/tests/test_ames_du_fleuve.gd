extends GutTest
## G1 « moins de cubes » : de temps en temps, une âme perdue remonte du fleuve d'Oubli et se
## dissout (game/ames_du_fleuve.gd). C'est un décor : rien ne change dans la simulation.

var ville: Ville
var ames: AmesDuFleuve


func before_each() -> void:
	ville = AidesDeTest.ville_neuve()
	ames = AmesDuFleuve.new(ville)
	add_child_autofree(ames)
	ames.rafraichir()


func test_les_ames_perdues_ne_remontent_que_dans_l_eau() -> void:
	assert_false(ames.cases_d_eau().is_empty(), "la carte de départ a un fleuve")
	for i in 40:
		ames._process(1.0)
		for ame in ames._ames:
			assert_true(ames.cases_d_eau().has(ame["case"]), "%s n'est pas de l'eau" % ame["case"])


func test_jamais_plus_de_trois_ames_perdues() -> void:
	var vues := 0
	for i in 60:
		ames._process(1.0)
		assert_lte(ames.nombre_d_ames(), AmesDuFleuve.MAXIMUM)
		vues = maxi(vues, ames.nombre_d_ames())
	assert_gt(vues, 0, "en une minute, au moins une habitant est remontée")
	assert_eq(AmesDuFleuve.MAXIMUM, 3)


func test_sans_eau_aucune_ame_perdue() -> void:
	for p in AidesDeTest.positions_du_terrain(ville.carte, DonneesCarte.TERRAIN_EAU):
		ReglesCarte.lire_case(ville.carte, p.x, p.y).terrain = "herbe"
	ames.rafraichir()
	for i in 30:
		ames._process(1.0)
	assert_eq(ames.nombre_d_ames(), 0)
