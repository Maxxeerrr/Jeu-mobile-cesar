extends GutTest
## Le curseur de souris dessiné par le code (game/curseur.gd).


func test_l_image_du_curseur_a_la_bonne_taille() -> void:
	var image := Curseur.fabriquer_l_image()
	assert_eq(image.get_width(), Curseur.COTE)
	assert_eq(image.get_height(), Curseur.COTE)


func test_la_fleche_est_opaque_au_milieu_et_transparente_au_coin_oppose() -> void:
	var image := Curseur.fabriquer_l_image()
	assert_eq(image.get_pixel(6, 10).a, 1.0, "le corps de la flèche")
	assert_eq(image.get_pixel(Curseur.COTE - 1, Curseur.COTE - 1).a, 0.0, "le coin opposé")


func test_la_pointe_est_sur_la_fleche() -> void:
	var image := Curseur.fabriquer_l_image()
	assert_gt(image.get_pixelv(Vector2i(Curseur.POINTE)).a, 0.5, "le point qui clique doit tomber sur le dessin")
