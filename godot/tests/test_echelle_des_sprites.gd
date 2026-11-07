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
	for couleur in [Affichage.COULEUR_TERRE_DES_MORTS, Affichage.COULEUR_FLEUVE, Affichage.COULEUR_SABLE,
			Affichage.COULEUR_TERRE_RETOURNEE, Affichage.COULEUR_STELE, Affichage.COULEUR_ROCHER, Affichage.COULEUR_CONTOUR_SOL]:
		assert_eq(couleur.a, 1.0)
	assert_lt(Affichage.COULEUR_CONTOUR_SOL.get_luminance(), 0.1)
	# G1 : le chemin d'ombre est un sable des âmes sombre ; la terre retournée est plus sombre que l'herbe.
	assert_lt(Affichage.COULEUR_SABLE.get_luminance(), 0.4)
	assert_lt(Affichage.COULEUR_TERRE_RETOURNEE.get_luminance(), Affichage.COULEUR_TERRE_DES_MORTS.get_luminance())


# ─── G1 : la taille du dessin suit le niveau de la maison ───

func test_les_maisons_pauvres_sont_plus_petites_que_les_riches() -> void:
	var tailles: Array = []
	for n in ["tente", "maison", "villa", "domus", "palais"]:
		tailles.append(Affichage.echelle_du_dessin(n))
	assert_eq(tailles, [0.60, 0.72, 0.84, 0.95, 1.0])


func test_un_service_garde_sa_taille() -> void:
	assert_eq(Affichage.echelle_du_dessin("puits"), 1.0)


func test_a_l_echelle_1_le_rect_est_celui_d_avant() -> void:
	assert_eq(Affichage.rect_debout(3, 4, 1.0), Affichage.rect_debout(3, 4))
	var c := Affichage.centre_sol(3, 4)
	assert_almost_eq(Affichage.rect_debout(3, 4).end.y, c.y + Affichage.HAUTEUR_CASE / 2.0, 0.001)


func test_une_petite_maison_est_centree_et_son_pied_rentre_dans_la_case() -> void:
	var r := Affichage.rect_debout(3, 4, 0.6)
	var c := Affichage.centre_sol(3, 4)
	assert_almost_eq(r.get_center().x, c.x, 0.001)
	assert_almost_eq(r.size.x, Affichage.COTE_DU_SPRITE * 0.6, 0.001)
	assert_almost_eq(r.end.y, c.y + Affichage.HAUTEUR_CASE * 0.3, 0.001)


func _case_d_habitation(ville: Ville) -> Vector2i:
	ville.tresor = 100000
	var p := AidesDeTest.premiere_case(ville.carte, "herbe")
	assert_true(ReglesVille.construire(ville, "parcelle", p.x, p.y).ok)
	return p


func test_l_echelle_d_une_case_suit_le_niveau_de_sa_maison() -> void:
	var ville := ReglesVille.creer_ville()
	var p := _case_d_habitation(ville)
	var c := ReglesCarte.lire_case(ville.carte, p.x, p.y)
	c.maison.niveau = "tente"
	assert_eq(Affichage.echelle_de_la_case(c), 0.60)


func test_les_flammes_d_une_petite_maison_partent_de_son_toit() -> void:
	# Le haut d'un abri de brume est plus bas que celui d'un palais sur la même case.
	var ville := ReglesVille.creer_ville()
	var p := _case_d_habitation(ville)
	var effets := EffetsDeLaCarte.new(ville)
	add_child_autofree(effets)
	var c := ReglesCarte.lire_case(ville.carte, p.x, p.y)
	c.maison.niveau = "tente"
	var haut_tente: float = effets._haut_du_batiment(p).y
	c.maison.niveau = "palais"
	assert_lt(effets._haut_du_batiment(p).y, haut_tente)


func test_le_fleuve_est_laiteux_et_plus_bleu() -> void:
	# G1 : une eau gris-turquoise pâle, désaturée, plus claire qu'avant (1f4a52).
	assert_lt(Affichage.COULEUR_FLEUVE.s, 0.35)
	assert_gt(Affichage.COULEUR_FLEUVE.get_luminance(), 0.35)
