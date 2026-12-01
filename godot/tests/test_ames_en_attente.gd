extends GutTest
## Session « jouable » (G8) : les âmes qui attendent une maison au début de la partie (décor).


func test_elles_sont_la_dans_une_ville_vide_et_pas_dans_une_ville_peuplee() -> void:
	var vide := ReglesVille.creer_ville()
	var attente: AmesEnAttente = autofree(AmesEnAttente.new(vide))
	assert_true(attente.visible, "une ville neuve : elles attendent")
	var peuplee := AidesDeTest.ville_d_essai()
	for x in 10:
		ReglesVille.construire(peuplee, "parcelle", x, 2)
		ReglesCarte.lire_case(peuplee.carte, x, 2).maison.niveau = "tente"
	assert_gte(ReglesMaisons.population(peuplee), AmesEnAttente.HABITANTS_POUR_PARTIR)
	var parties: AmesEnAttente = autofree(AmesEnAttente.new(peuplee))
	assert_false(parties.visible, "une ville déjà habitée (partie rechargée) : personne n'attend")


func test_elles_attendent_sur_une_case_de_terre() -> void:
	var ville := ReglesVille.creer_ville()
	var attente: AmesEnAttente = autofree(AmesEnAttente.new(ville))
	var p := attente._case_de_terre_au_milieu()
	assert_true(ReglesVille._peut_poser(ville, p.x, p.y).ok)


func test_elles_attendent_sur_un_terrain_degage() -> void:
	var ville := ReglesVille.creer_ville()
	var attente: AmesEnAttente = autofree(AmesEnAttente.new(ville))
	assert_true(attente._degagee(attente._case_de_terre_au_milieu()), "un carré de 5 × 5 libre autour d'elles")


func test_les_nouvelles_mecaniques_tiennent_sur_les_cartes_a_numero() -> void:
	for numero in [1, 42, 777, 4213, 99999]:
		var ville := ReglesVille.creer_ville(numero)
		var attente: AmesEnAttente = autofree(AmesEnAttente.new(ville))
		var p := attente._case_de_terre_au_milieu()
		assert_true(ReglesVille._peut_poser(ville, p.x, p.y).ok, "carte %d : elles attendent sur une case libre" % numero)
		assert_eq(ReglesQuartiers.bilan(ville).size(), 144, "carte %d : 144 quartiers (64 × 64)" % numero)
		assert_eq(ReglesImprevus.cases_pres_de_la_riviere(ville).size(), ville.carte.cases.size())
		assert_eq(ReglesJalons.prochain(ville)["id"], "chemin")
		for mois in 14:
			ReglesTemps.passer_un_mois(ville, Hasard.du_jeu())
		assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE, "carte %d : la partie continue" % numero)
