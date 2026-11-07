extends GutTest
## G4 : la météo du royaume (game/meteo.gd), un décor tiré de la date (jamais du hasard du jeu).


func test_la_meteo_est_toujours_la_meme_pour_une_date() -> void:
	for an in range(1, 6):
		for mois in range(1, 13):
			assert_eq(Meteo.meteo_du_mois(an, mois, false), Meteo.meteo_du_mois(an, mois, false))


func test_jamais_de_meteo_quand_un_imprevu_est_montre() -> void:
	for an in range(1, 30):
		for mois in range(1, 13):
			assert_eq(Meteo.meteo_du_mois(an, mois, true), "")


func test_la_meteo_est_rare_et_variee() -> void:
	var avec := 0
	var sortes := {}
	for an in range(1, 101):
		for mois in range(1, 13):
			var m := Meteo.meteo_du_mois(an, mois, false)
			if m != "":
				avec += 1
				sortes[m] = true
	assert_between(avec / 1200.0, 0.15, 0.35)
	assert_eq(sortes.size(), Meteo.SORTES.size())


func test_changer_de_meteo_allume_et_eteint_les_effets() -> void:
	var meteo := Meteo.new(Vector2(800, 400))
	add_child_autofree(meteo)
	meteo.changer("cendres")
	assert_eq(meteo.sorte, "cendres")
	assert_true(meteo.particules_actives())
	meteo.changer("")
	assert_false(meteo.particules_actives())


func test_la_pluie_suit_la_carte() -> void:
	# Comme les autres effets de la carte : sinon elle tombe hors de l'écran quand on zoome.
	var meteo := Meteo.new(Vector2(800, 400))
	add_child_autofree(meteo)
	assert_true(meteo._cendres.local_coords)
	assert_true(meteo._cristaux.local_coords)


func test_un_feu_ou_une_inondation_en_cours_compte_comme_un_imprevu_visible() -> void:
	var ville := ReglesVille.creer_ville()
	ville.tresor = 100000
	var vide: Array[Vector2i] = []
	assert_false(Meteo.imprevu_visible(ville, vide))
	var p := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true)[0]
	ReglesVille.construire(ville, "puits", p.x, p.y)
	ReglesCarte.lire_case(ville.carte, p.x, p.y).en_feu = true
	assert_true(Meteo.imprevu_visible(ville, vide))
	ReglesCarte.lire_case(ville.carte, p.x, p.y).en_feu = false
	ReglesCarte.lire_case(ville.carte, p.x, p.y).mois_d_inondation = 2
	assert_true(Meteo.imprevu_visible(ville, vide))
	ReglesCarte.lire_case(ville.carte, p.x, p.y).mois_d_inondation = 0
	var montrees: Array[Vector2i] = [p]
	assert_true(Meteo.imprevu_visible(ville, montrees))
