extends GutTest
## G4 : la barque du passeur (game/passeur.gd) et les âmes qui arrivent du ciel
## (game/arrivee_des_ames.gd). Des décors : rien ne change dans la simulation.

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_neuve()
	ville.tresor = 100000


func test_le_chemin_du_passeur_ne_quitte_pas_l_eau() -> void:
	var chemin := Passeur.chemin_sur_le_fleuve(ville.carte)
	assert_gt(chemin.size(), 5)
	for p in chemin:
		assert_eq(ReglesCarte.lire_case(ville.carte, p.x, p.y).terrain, DonneesCarte.TERRAIN_EAU)
	# Pas à pas, de case en case voisine.
	for i in range(1, chemin.size()):
		assert_eq(absi(chemin[i].x - chemin[i - 1].x) + absi(chemin[i].y - chemin[i - 1].y), 1)


func test_sans_fleuve_pas_de_passeur() -> void:
	for c in ville.carte.cases:
		c.terrain = "herbe"
	assert_eq(Passeur.chemin_sur_le_fleuve(ville.carte).size(), 0)


func test_le_passeur_finit_par_passer() -> void:
	var passeur := Passeur.new(ville.carte)
	add_child_autofree(passeur)
	var vu := false
	for i in 200:
		passeur._process(0.5)
		vu = vu or passeur.en_route()
	assert_true(vu)


func test_les_ames_arrivent_quand_la_ville_grandit() -> void:
	assert_eq(ArriveeDesAmes.nombre_d_arrivees(100, 150), 10)
	assert_eq(ArriveeDesAmes.nombre_d_arrivees(0, 1000), ArriveeDesAmes.MAXIMUM)
	assert_eq(ArriveeDesAmes.nombre_d_arrivees(150, 100), 0)
	assert_eq(ArriveeDesAmes.nombre_d_arrivees(100, 100), 0)


func test_les_ames_descendent_vers_des_maisons_occupees() -> void:
	var p := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true)[0]
	ReglesVille.construire(ville, "parcelle", p.x, p.y)
	ReglesCarte.lire_case(ville.carte, p.x, p.y).maison.niveau = "maison"
	var arrivee := ArriveeDesAmes.new(ville)
	add_child_autofree(arrivee)
	arrivee.rafraichir()
	ReglesCarte.lire_case(ville.carte, p.x, p.y).maison.niveau = "palais"
	arrivee.rafraichir()
	assert_gt(arrivee.nombre_en_vol(), 0)
	for ame in arrivee._ames:
		assert_eq(ame["case"], p)


func test_le_passeur_ne_redessine_pas_quand_il_attend() -> void:
	var passeur := Passeur.new(ville.carte)
	add_child_autofree(passeur)
	passeur._attente = 1000.0
	passeur._process(0.1)
	assert_false(passeur.en_route())
	assert_false(passeur._doit_redessiner(), "pas de redessin pendant l'attente")
