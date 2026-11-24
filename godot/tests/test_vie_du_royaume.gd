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


## 2026-11-18 : il rôde en permanence (avant, il traversait puis disparaissait 40 à 90 secondes).
func test_le_passeur_rode_sur_le_fleuve_sans_jamais_en_sortir() -> void:
	var passeur := Passeur.new(ville.carte)
	add_child_autofree(passeur)
	assert_true(passeur.en_route(), "présent dès le début")
	var depart := passeur._s
	var a_bouge := false
	for i in 600:
		passeur._process(0.1)
		assert_true(passeur._s >= 0.0 and passeur._s <= passeur._longueur)
		assert_true(absf(passeur._v) <= Passeur.VITESSE + 0.01, "jamais plus vite que sa croisière")
		a_bouge = a_bouge or absf(passeur._s - depart) > 20.0
	assert_true(a_bouge, "il a glissé ailleurs")
	assert_true(passeur.en_route())


func test_le_trajet_du_passeur_est_lisse_et_reste_sur_l_eau() -> void:
	var trace := Passeur.trace_lisse(ville.carte, Passeur.chemin_sur_le_fleuve(ville.carte))
	assert_gt(trace.size(), 10)
	# Pas d'angle vif : deux pas de suite ne tournent jamais de plus de 60°.
	for i in range(2, trace.size()):
		var a := trace[i - 1] - trace[i - 2]
		var b := trace[i] - trace[i - 1]
		if a.length() > 0.5 and b.length() > 0.5:
			assert_true(absf(a.angle_to(b)) < deg_to_rad(60.0), "virage trop vif au point %d" % i)
	# Chaque point est au-dessus d'une case d'eau (à une demi-case près).
	for p in trace:
		var proche_de_l_eau := false
		for c in AidesDeTest.positions_du_terrain(ville.carte, "eau"):
			if Affichage.centre_sol(c.x, c.y).distance_to(p) < Affichage.TAILLE_CASE * 0.75:
				proche_de_l_eau = true
				break
		assert_true(proche_de_l_eau, "point %s loin de l'eau" % p)


func test_quand_la_malediction_tombe_il_reparait_face_aux_jardins() -> void:
	var passeur := Passeur.new(ville.carte)
	add_child_autofree(passeur)
	# Une case de terre au bord du fleuve, loin de là où il est.
	var jardin := Vector2i(-1, -1)
	for p in AidesDeTest.positions_du_terrain(ville.carte, "herbe"):
		if ReglesCarte.est_dans_la_carte(ville.carte, p.x + 1, p.y) and ReglesCarte.lire_case(ville.carte, p.x + 1, p.y).terrain == "eau":
			jardin = p
			if absf(passeur._distance_la_plus_proche(Affichage.centre_sol(p.x, p.y)) - passeur._s) > 100.0:
				break
	var cases: Array[Vector2i] = [jardin]
	passeur.apparaitre(cases)
	for i in roundi(Passeur.DELAI_AVANT_LA_FRAPPE / 0.05) + 5:
		passeur._process(0.05)
	assert_true(passeur.en_route(), "il a reparu")
	assert_lt(passeur.lanterne().distance_to(Affichage.centre_sol(jardin.x, jardin.y)), Affichage.TAILLE_CASE * 4.0, "face au potager")
	assert_gt(passeur._lieu_maudit, -1.0)
	passeur.lever_la_malediction()
	assert_eq(passeur._lieu_maudit, -1.0)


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


func test_sans_fleuve_le_passeur_ne_fait_rien() -> void:
	for c in ville.carte.cases:
		c.terrain = "herbe"
	var passeur := Passeur.new(ville.carte)
	add_child_autofree(passeur)
	passeur._process(0.1)
	assert_false(passeur.en_route())
	assert_eq(passeur.lanterne(), Vector2.ZERO)
