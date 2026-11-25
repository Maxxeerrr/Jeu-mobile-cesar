extends GutTest
## Le tutoriel fait pulser le bouton à cliquer (game/tutoriel.gd, game/barre_de_construction.gd).


func test_chaque_etape_qui_demande_de_construire_montre_un_menu() -> void:
	for id in ["route", "maisons", "eau", "ble", "marche", "vigiles"]:
		var menu := Tutoriel.menu_a_montrer(id)
		assert_false(menu.is_empty(), "%s doit montrer un bouton" % id)
		for batiment in menu["batiments"]:
			assert_true(DonneesBatiments.BATIMENTS.has(batiment), "%s : bâtiment inconnu" % batiment)
			assert_eq(DonneesBatiments.BATIMENTS[batiment]["categorie"], menu["categorie"], "%s : mauvaise catégorie" % batiment)


func test_les_autres_etapes_ne_montrent_rien() -> void:
	for id in ["accueil", "barre", "camera", "arrivee", "patience", "fiche", "evoluer", "roi", "conseils", "n_importe_quoi"]:
		assert_true(Tutoriel.menu_a_montrer(id).is_empty(), id)


func test_la_barre_fait_pulser_la_categorie_puis_le_batiment() -> void:
	var barre := BarreDeConstruction.new()
	add_child_autofree(barre)
	var batiments: Array[String] = ["puits"]
	barre.surligner("sante", batiments)
	assert_true(barre._boutons_categorie["sante"].est_surligne(), "la catégorie pulse d'abord")
	assert_false(barre._boutons_batiment["puits"].est_surligne())
	barre._ouvrir_la_categorie("sante")
	barre.surligner("sante", batiments)
	assert_false(barre._boutons_categorie["sante"].est_surligne(), "la catégorie ouverte ne pulse plus")
	assert_true(barre._boutons_batiment["puits"].est_surligne(), "le bouton du bâtiment pulse")


func test_surligner_rien_arrete_tout() -> void:
	var barre := BarreDeConstruction.new()
	add_child_autofree(barre)
	var batiments: Array[String] = []
	barre.surligner("base", batiments)
	assert_true(barre._boutons_categorie["base"].est_surligne())
	barre.surligner("", batiments)
	for cle in barre._boutons_categorie:
		assert_false(barre._boutons_categorie[cle].est_surligne())


func test_un_bouton_deja_choisi_ne_pulse_pas() -> void:
	var barre := BarreDeConstruction.new()
	add_child_autofree(barre)
	barre._ouvrir_la_categorie("sante")
	barre._choisir("puits")
	var batiments: Array[String] = ["puits"]
	barre.surligner("sante", batiments)
	assert_false(barre._boutons_batiment["puits"].est_surligne(), "déjà en main")


func test_le_chemin_et_le_terrain_ont_une_miniature_dessinee() -> void:
	for id in ["route", "parcelle"]:
		var texture := Affichage.miniature_du_menu(id)
		assert_not_null(texture, id)
		assert_eq(Affichage.miniature_du_menu(id), texture, "%s : la même texture à chaque fois" % id)
		var image := texture.get_image()
		assert_eq(image.get_pixel(0, 0).a, 0.0, "%s : le coin est transparent" % id)
		assert_eq(image.get_pixel(texture.get_width() / 2, texture.get_height() / 2).a, 1.0, "%s : le milieu est plein" % id)


func test_un_batiment_sans_miniature_n_en_invente_pas() -> void:
	assert_null(Affichage.miniature_du_menu("n_importe_quoi"))
	assert_not_null(Affichage.miniature_du_menu("puits"))
