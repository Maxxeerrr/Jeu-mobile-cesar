extends GutTest
## G4 : l'horizon derrière la carte (game/horizon.gd) et la cascade du fleuve (game/cascade.gd).


func test_la_cascade_tombe_la_ou_l_eau_touche_un_bord_visible() -> void:
	var ville := ReglesVille.creer_ville()
	var carte := ville.carte
	for p in Cascade.cases_de_cascade(carte):
		assert_eq(ReglesCarte.lire_case(carte, p.x, p.y).terrain, DonneesCarte.TERRAIN_EAU)
		assert_true(p.x == carte.largeur - 1 or p.y == carte.hauteur - 1, "%s n'est pas au bord du bas" % p)


func test_la_carte_de_depart_a_une_cascade() -> void:
	var ville := ReglesVille.creer_ville()
	assert_gt(Cascade.cases_de_cascade(ville.carte).size(), 0)


func test_sans_eau_au_bord_il_n_y_a_pas_de_cascade() -> void:
	var ville := ReglesVille.creer_ville()
	for c in ville.carte.cases:
		c.terrain = "herbe"
	assert_eq(Cascade.cases_de_cascade(ville.carte).size(), 0)


func test_l_horizon_est_derriere_la_carte() -> void:
	var horizon := Horizon.new()
	add_child_autofree(horizon)
	assert_lt(horizon.layer, 0)
	horizon.appliquer_la_lumiere(8.0)
	assert_eq(horizon.teinte, LumiereDuRoyaume.teinte(8.0))


func test_les_cases_voisines_forment_une_seule_chute() -> void:
	var ville := ReglesVille.creer_ville()
	var cascade := Cascade.new(ville.carte)
	add_child_autofree(cascade)
	# Le fleuve de la carte de départ touche le bord sur plusieurs cases d'affilée : une seule chute.
	assert_gt(Cascade.cases_de_cascade(ville.carte).size(), 1)
	assert_eq(cascade.nombre_de_chutes(), 1)
