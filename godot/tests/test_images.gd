extends GutTest
## S13 : plus aucun carré de couleur à l'écran. Chaque bâtiment, chaque niveau
## d'habitation et chaque terrain a son image, et elle est bien déclarée.


func test_chaque_batiment_a_son_image() -> void:
	for id in DonneesBatiments.BATIMENTS:
		assert_true(Affichage.IMAGES.has(id), "%s n'est pas dans Affichage.IMAGES" % id)
		assert_not_null(Affichage.image(id), "image manquante : %s" % id)


func test_chaque_niveau_d_habitation_a_son_image() -> void:
	for niveau in DonneesMaisons.HABITANTS_PAR_NIVEAU:
		assert_not_null(Affichage.image(niveau), "image manquante : %s" % niveau)


func test_les_images_font_32_sur_32() -> void:
	for nom in Affichage.IMAGES:
		var texture := Affichage.image(nom)
		assert_not_null(texture, nom)
		if texture != null:
			assert_eq(texture.get_size(), Vector2(32, 32), nom)
