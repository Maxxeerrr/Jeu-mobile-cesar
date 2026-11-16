extends GutTest
## Les variantes des habitations (game/affichage.gd, outils/preparer_sprites.py) : plusieurs
## dessins pour un même niveau, choisis de façon stable case par case.


func test_chaque_variante_annoncee_existe_et_est_une_vraie_image() -> void:
	var total := 0
	for nom in Affichage.noms_des_variantes():
		total += 1
		var texture := Affichage.image(nom)
		assert_not_null(texture, "image manquante : %s" % nom)
		if texture == null:
			continue
		var taille := texture.get_size()
		assert_eq(taille.x, taille.y, "%s doit être carrée" % nom)
		assert_gte(taille.x, 128.0)
		var image := texture.get_image()
		assert_eq(image.get_pixelv(Vector2i(0, 0)).a, 0.0, "%s : coin transparent" % nom)
		var utilise := image.get_used_rect()
		# Comme pour les images principales : une tour (limitée par la hauteur) peut être plus étroite.
		if float(utilise.size.y) / taille.y < 0.94:
			assert_almost_eq(float(utilise.size.x) / taille.x, Affichage.LARGEUR_BATIMENT_DANS_L_IMAGE, 0.04, "%s : largeur normalisée" % nom)
		assert_gte(utilise.end.y, int(taille.y) - 1, "%s : le pied touche le bas" % nom)
	assert_eq(total, 23, "11 variantes la nuit 2, 7 de plus en G3, 5 petits services (étape 5) : puits_3, bassin_3, petitAutel_3, odeon_2, vigiles_3")


func test_les_variantes_ne_concernent_que_des_habitations_ou_des_batiments_connus() -> void:
	for nom in Affichage.VARIANTES:
		var connu: bool = DonneesMaisons.HABITANTS_PAR_NIVEAU.has(nom) or DonneesBatiments.BATIMENTS.has(nom)
		assert_true(connu, "%s n'est ni un niveau d'habitation ni un bâtiment" % nom)
		assert_gte(int(Affichage.VARIANTES[nom]), 2, "%s : au moins 2 dessins" % nom)


func test_le_choix_est_stable_pour_une_case() -> void:
	for nom in Affichage.VARIANTES:
		for case in [Vector2i(3, 4), Vector2i(17, 9), Vector2i(0, 0)]:
			assert_eq(Affichage.variante(nom, case.x, case.y), Affichage.variante(nom, case.x, case.y))


func test_un_quartier_montre_toutes_les_variantes() -> void:
	for nom in Affichage.VARIANTES:
		if Affichage.DESSIN_UNIQUE.has(nom) or Affichage.DESSINS_ALTERNES.has(nom):
			continue
		var vues := {}
		for x in 12:
			for y in 12:
				vues[Affichage.variante(nom, x, y)] = true
		assert_eq(vues.size(), int(Affichage.VARIANTES[nom]), "%s : toutes les variantes apparaissent" % nom)


func test_un_batiment_sans_variante_garde_son_nom() -> void:
	assert_eq(Affichage.variante("odeon", 5, 5), Affichage.variante("odeon", 5, 5))
	assert_eq(Affichage.variante("forum", 5, 5), "forum_n4", "nuit 4 : un seul dessin, le nouveau")
	assert_has(["puits_3", "puits_n4b"], Affichage.variante("puits", 5, 5), "nuit 4 : le puits n'a plus que ses deux dessins bas (DESSINS_ALTERNES)")
	assert_eq(Affichage.variante("parcelle", 5, 5), "parcelle")


func test_le_tableau_du_script_python_est_le_meme() -> void:
	var texte := FileAccess.get_file_as_string("res://outils/preparer_sprites.py")
	for nom in Affichage.VARIANTES:
		assert_true(texte.contains("\"%s\": %d" % [nom, Affichage.VARIANTES[nom]]), "%s dans preparer_sprites.py" % nom)


func test_g3_les_services_souvent_poses_ont_une_variante() -> void:
	for nom in ["fontaine", "bassin", "petitAutel", "temple", "thermes", "ecole", "theatre"]:
		assert_gte(int(Affichage.VARIANTES.get(nom, 1)), 2, "%s doit avoir au moins 2 dessins" % nom)


func test_les_dessins_de_la_nuit_4_existent() -> void:
	for nom in Affichage.DESSINS_DE_LA_NUIT_4:
		var texture := Affichage.image(nom)
		assert_not_null(texture, "image manquante : %s" % nom)
		if texture != null:
			assert_gte(texture.get_image().get_used_rect().end.y, int(texture.get_size().y) - 1, "%s : le pied touche le bas" % nom)
