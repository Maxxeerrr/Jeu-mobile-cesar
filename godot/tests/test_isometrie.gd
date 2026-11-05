extends GutTest
## La vue isométrique (game/affichage.gd) : passer d'une case à un point du
## monde et inversement, et l'ordre de dessin. Des calculs purs, sans écran.

const L: int = DonneesCarte.LARGEUR_CARTE
const H: int = DonneesCarte.HAUTEUR_CARTE


func test_chaque_case_fait_l_aller_retour() -> void:
	for y in H:
		for x in L:
			var case_trouvee := Affichage.case_sous(Affichage.centre_sol(x, y))
			if case_trouvee != Vector2i(x, y):
				fail_test("la case (%d, %d) revient en %s" % [x, y, case_trouvee])
				return
	pass_test("toutes les cases reviennent sur elles-mêmes")


func test_un_point_juste_a_l_interieur_de_chaque_pointe_reste_sur_la_case() -> void:
	var x := 7
	var y := 12
	var coins := Affichage.losange(x, y)
	var centre := Affichage.centre_sol(x, y)
	for coin in coins:
		# Un point à 5 % du chemin entre la pointe et le milieu.
		var point := coin.lerp(centre, 0.05)
		assert_eq(Affichage.case_sous(point), Vector2i(x, y), "près de la pointe %s" % coin)


func test_un_point_juste_derriere_un_bord_tombe_sur_la_case_voisine() -> void:
	var centre := Affichage.centre_sol(10, 10)
	var l := Affichage.TAILLE_CASE / 2.0
	var h := Affichage.HAUTEUR_CASE / 2.0
	# Les quatre voisins touchent les quatre bords : en bas à droite, x + 1 ; en
	# bas à gauche, y + 1 ; en haut à gauche, x - 1 ; en haut à droite, y - 1.
	assert_eq(Affichage.case_sous(centre + Vector2(l, h) * 0.55), Vector2i(11, 10), "bas droite")
	assert_eq(Affichage.case_sous(centre + Vector2(-l, h) * 0.55), Vector2i(10, 11), "bas gauche")
	assert_eq(Affichage.case_sous(centre + Vector2(-l, -h) * 0.55), Vector2i(9, 10), "haut gauche")
	assert_eq(Affichage.case_sous(centre + Vector2(l, -h) * 0.55), Vector2i(10, 9), "haut droite")


func test_le_losange_est_deux_fois_plus_large_que_haut() -> void:
	var coins := Affichage.losange(3, 4)
	var largeur := coins[1].x - coins[3].x
	var hauteur := coins[2].y - coins[0].y
	assert_almost_eq(largeur, Affichage.TAILLE_CASE, 0.001)
	assert_almost_eq(largeur / hauteur, 2.0, 0.001)


func test_toute_la_carte_tient_dans_le_monde() -> void:
	var monde := Affichage.taille_du_monde(L, H)
	var cadre := Rect2(Vector2.ZERO, monde)
	for coin in [Vector2i(0, 0), Vector2i(L - 1, 0), Vector2i(0, H - 1), Vector2i(L - 1, H - 1)]:
		for point in Affichage.losange(coin.x, coin.y):
			assert_true(cadre.grow(0.001).has_point(point), "la case %s dépasse du monde : %s" % [coin, point])
		# Les bâtiments debout aussi (la marge du haut est faite pour ça).
		assert_true(cadre.grow(0.001).encloses(Affichage.rect_debout(coin.x, coin.y)), "le bâtiment de %s dépasse" % coin)


func test_un_batiment_debout_pose_son_pied_sur_la_pointe_du_bas() -> void:
	var debout := Affichage.rect_debout(5, 6)
	var bas := Affichage.losange(5, 6)[2]
	assert_almost_eq(debout.end.y, bas.y, 0.001)
	assert_almost_eq(debout.get_center().x, bas.x, 0.001)


func test_l_ordre_de_dessin_passe_par_chaque_case_une_fois() -> void:
	var ordre := Affichage.ordre_de_dessin(L, H)
	assert_eq(ordre.size(), L * H)
	var vues := {}
	for p in ordre:
		vues[p] = true
	assert_eq(vues.size(), L * H, "aucune case en double")


func test_une_case_est_dessinee_apres_celles_qui_sont_derriere_elle() -> void:
	var ordre := Affichage.ordre_de_dessin(L, H)
	var rang := {}
	for i in ordre.size():
		rang[ordre[i]] = i
	for p in ordre:
		# Derrière une case : celle d'en haut à gauche (x - 1) et celle d'en
		# haut à droite (y - 1).
		for derriere in [p - Vector2i(1, 0), p - Vector2i(0, 1)]:
			if rang.has(derriere) and rang[derriere] > rang[p]:
				fail_test("%s est dessinée avant %s, qui est pourtant derrière" % [p, derriere])
				return
	pass_test("l'ordre respecte la profondeur")


func test_l_ordre_marche_aussi_sur_une_carte_pas_carree() -> void:
	var ordre := Affichage.ordre_de_dessin(5, 3)
	assert_eq(ordre.size(), 15)
	assert_eq(ordre[0], Vector2i(0, 0), "on commence par le fond")
	assert_eq(ordre[ordre.size() - 1], Vector2i(4, 2), "on finit par l'avant")
