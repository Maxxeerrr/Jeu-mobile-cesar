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


## Nuit 2 (gravure) : les 32 x 32 du pixel art ne sont plus la règle. Chaque sprite de
## bâtiment doit être une vraie image : RGBA, carrée, assez grande, transparente aux coins.
## (L'herbe, l'eau, le rocher, la route et la parcelle sont d'anciennes images 32 x 32
## que le jeu ne dessine plus : elles ne sont pas des sprites de bâtiment.)
func test_les_sprites_de_batiments_sont_de_vraies_images_carrees_et_transparentes() -> void:
	for nom in Affichage.IMAGES_DE_BATIMENTS:
		var texture := Affichage.image(nom)
		assert_not_null(texture, nom)
		if texture == null:
			continue
		var taille := texture.get_size()
		assert_eq(taille.x, taille.y, "%s doit être carrée" % nom)
		assert_gte(taille.x, 128.0, "%s est trop petite pour la gravure" % nom)
		var image := texture.get_image()
		assert_ne(image.detect_alpha(), Image.ALPHA_NONE, "%s doit avoir un canal de transparence" % nom)
		var dernier := int(taille.x) - 1
		for coin in [Vector2i(0, 0), Vector2i(dernier, 0), Vector2i(0, dernier), Vector2i(dernier, dernier)]:
			assert_eq(image.get_pixelv(coin).a, 0.0, "%s : le coin %s doit être transparent" % [nom, coin])


func test_chaque_sprite_de_batiment_est_liste_et_les_autres_non() -> void:
	for nom in Affichage.IMAGES_DE_BATIMENTS:
		assert_true(Affichage.IMAGES.has(nom), "%s n'est pas dans IMAGES" % nom)
	for sol in ["herbe", "eau", "rocher", "route", "parcelle"]:
		assert_false(Affichage.IMAGES_DE_BATIMENTS.has(sol), "%s est du sol, dessiné par le code" % sol)
	# Tous les bâtiments debout du jeu ont un sprite (la route et la parcelle sont à plat).
	for id in DonneesBatiments.BATIMENTS:
		if id in Affichage.POSES_A_PLAT:
			continue
		assert_true(Affichage.IMAGES_DE_BATIMENTS.has(id), "%s n'a pas de sprite de gravure" % id)
	for niveau in DonneesMaisons.HABITANTS_PAR_NIVEAU:
		if niveau == "parcelle":
			continue
		assert_true(Affichage.IMAGES_DE_BATIMENTS.has(niveau), "%s n'a pas de sprite de gravure" % niveau)


## Le pied de chaque bâtiment touche le bas de l'image (outils/preparer_sprites.py) :
## sans cela, il flotterait au-dessus de son losange.
func test_le_pied_de_chaque_sprite_touche_le_bas_de_l_image() -> void:
	for nom in Affichage.IMAGES_DE_BATIMENTS:
		var image := Affichage.image(nom).get_image()
		var dernier := image.get_height() - 1
		var vu := false
		for x in image.get_width():
			if image.get_pixel(x, dernier).a >= 0.5:
				vu = true
				break
		assert_true(vu, "%s : rien de visible sur la dernière ligne (le pied ne touche pas le bas)" % nom)
