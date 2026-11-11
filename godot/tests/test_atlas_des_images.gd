extends GutTest
## L'atlas réunit plusieurs images dans une seule texture (voir game/atlas_des_images.gd).


func _image(largeur: int, hauteur: int, couleur: Color) -> ImageTexture:
	var image := Image.create(largeur, hauteur, false, Image.FORMAT_RGBA8)
	image.fill(couleur)
	return ImageTexture.create_from_image(image)


func test_chaque_image_garde_sa_taille_et_ses_couleurs() -> void:
	var atlas := AtlasDesImages.new()
	atlas.ajouter("rouge", _image(40, 30, Color.RED))
	atlas.ajouter("bleu", _image(16, 64, Color.BLUE))
	atlas.construire()
	assert_eq(atlas.region("rouge").size, Vector2(40, 30))
	assert_eq(atlas.region("bleu").size, Vector2(16, 64))
	var planche := atlas.texture.get_image()
	var rouge := atlas.region("rouge")
	var bleu := atlas.region("bleu")
	assert_eq(planche.get_pixelv(Vector2i(rouge.position)), Color.RED)
	assert_eq(planche.get_pixelv(Vector2i(rouge.end) - Vector2i.ONE), Color.RED)
	assert_eq(planche.get_pixelv(Vector2i(bleu.position)), Color.BLUE)


func test_les_images_ne_se_chevauchent_pas() -> void:
	var atlas := AtlasDesImages.new()
	var noms: Array[String] = []
	# Assez d'images pour remplir plusieurs rangées.
	for i in 40:
		noms.append("image_%d" % i)
		atlas.ajouter(noms[i], _image(256, 200 + i, Color.WHITE))
	atlas.construire()
	noms.append(AtlasDesImages.DISQUE)
	for i in noms.size():
		var place := atlas.region(noms[i])
		assert_true(Rect2(Vector2.ZERO, atlas.texture.get_size()).encloses(place), "%s dans la texture" % noms[i])
		for j in range(i + 1, noms.size()):
			# Une marge sépare deux images : même agrandies d'un pixel, elles ne se touchent pas.
			assert_false(place.grow(1).intersects(atlas.region(noms[j])), "%s et %s" % [noms[i], noms[j]])


func test_une_image_absente_est_ignoree() -> void:
	var atlas := AtlasDesImages.new()
	atlas.ajouter("rien", null)
	atlas.construire()
	assert_false(atlas.contient("rien"))
	assert_true(atlas.contient(AtlasDesImages.DISQUE), "le disque des ombres est toujours là")
