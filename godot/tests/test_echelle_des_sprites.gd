extends GutTest
## Nuit 2 : l'échelle des sprites de la gravure (game/affichage.gd). Un bâtiment
## typique (65 % de la largeur de son image) doit avoir la largeur de son losange,
## fois le facteur choisi ; son pied est sur la pointe du bas.


func test_un_batiment_typique_a_la_largeur_du_losange_fois_le_facteur() -> void:
	var largeur_du_batiment := Affichage.COTE_DU_SPRITE * Affichage.LARGEUR_BATIMENT_DANS_L_IMAGE
	assert_almost_eq(largeur_du_batiment, Affichage.TAILLE_CASE * Affichage.FACTEUR_DE_LARGEUR_DU_BATIMENT, 0.001)


func test_le_sprite_debout_est_un_carre_de_la_bonne_taille() -> void:
	var debout := Affichage.rect_debout(3, 4)
	assert_almost_eq(debout.size.x, Affichage.COTE_DU_SPRITE, 0.001)
	assert_almost_eq(debout.size.y, Affichage.COTE_DU_SPRITE, 0.001)


func test_la_cible_d_emprise_est_au_milieu_de_55_a_75_pour_cent() -> void:
	assert_almost_eq(Affichage.LARGEUR_BATIMENT_DANS_L_IMAGE, 0.65, 0.001)


func test_les_batiments_des_quatre_coins_tiennent_dans_le_monde() -> void:
	# Un sprite est plus large que son losange : le monde a des marges pour eux.
	var monde := Rect2(Vector2.ZERO, Affichage.taille_du_monde(DonneesCarte.LARGEUR_CARTE, DonneesCarte.HAUTEUR_CARTE))
	for coin in [Vector2i(0, 0), Vector2i(DonneesCarte.LARGEUR_CARTE - 1, 0),
			Vector2i(0, DonneesCarte.HAUTEUR_CARTE - 1), Vector2i(DonneesCarte.LARGEUR_CARTE - 1, DonneesCarte.HAUTEUR_CARTE - 1)]:
		assert_true(monde.grow(0.001).encloses(Affichage.rect_debout(coin.x, coin.y)), "le sprite de %s dépasse" % coin)


func test_le_clic_exact_est_inchange_avec_les_marges() -> void:
	for p in [Vector2i(0, 0), Vector2i(10, 20), Vector2i(31, 31), Vector2i(31, 0)]:
		assert_eq(Affichage.case_sous(Affichage.centre_sol(p.x, p.y)), p)


func test_les_couleurs_du_sol_sont_des_aplats_opaques() -> void:
	for couleur in [Affichage.COULEUR_TERRE_DES_MORTS, Affichage.COULEUR_FLEUVE, Affichage.COULEUR_CHEMIN,
			Affichage.COULEUR_TERRAIN_NU, Affichage.COULEUR_ROCHER, Affichage.COULEUR_CONTOUR_SOL]:
		assert_eq(couleur.a, 1.0)
	# Le contour est sombre, le chemin d'ombre est clair (os pâle) : on les distingue.
	assert_lt(Affichage.COULEUR_CONTOUR_SOL.get_luminance(), 0.1)
	assert_gt(Affichage.COULEUR_CHEMIN.get_luminance(), 0.6)
