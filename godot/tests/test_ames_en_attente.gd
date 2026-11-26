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
