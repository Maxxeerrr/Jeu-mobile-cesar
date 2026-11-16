extends GutTest
## REGLES.md, section 20 (nuit 4) : mettre un bâtiment au repos.


func _ville_avec_un_marche() -> Ville:
	var ville := AidesDeTest.ville_neuve()
	ville.tresor = 100000
	ReglesVille.construire(ville, "marche", 10, 10)
	return ville


func test_seul_un_batiment_qui_emploie_des_travailleurs_peut_dormir() -> void:
	var ville := _ville_avec_un_marche()
	ReglesVille.construire(ville, "route", 12, 10)
	ReglesVille.construire(ville, "puits", 14, 10)
	assert_true(ReglesVille.peut_mettre_au_repos(ville, 10, 10), "le marché emploie des travailleurs")
	assert_false(ReglesVille.peut_mettre_au_repos(ville, 12, 10), "un chemin, non")
	assert_false(ReglesVille.peut_mettre_au_repos(ville, 14, 10), "le puits n'emploie personne")
	assert_false(ReglesVille.peut_mettre_au_repos(ville, 20, 20), "une case vide, non")
	assert_false(ReglesVille.basculer_le_repos(ville, 12, 10))


func test_au_repos_il_s_arrete_et_ne_prend_aucun_travailleur() -> void:
	var ville := _ville_avec_un_marche()
	var c := ReglesCarte.lire_case(ville.carte, 10, 10)
	assert_true(ReglesVille.basculer_le_repos(ville, 10, 10))
	assert_true(c.au_repos)
	assert_true(c.est_a_l_arret(), "il ne fonctionne plus")
	var bilan := ReglesMainDOeuvre.repartir(ville)
	assert_eq(int(bilan["utilises"]), 0, "aucun travailleur pris")
	assert_eq(c.travailleurs_manquants, 0, "il ne réclame personne")
	assert_eq(int(ReglesMainDOeuvre.bilan(ville)["batiments_a_l_arret"]), 0, "il n'est pas compté comme en manque")


func test_son_entretien_est_divise_par_deux_arrondi_au_dessus() -> void:
	var ville := _ville_avec_un_marche()
	var plein := ReglesDepenses.entretien_du_mois(ville)
	ReglesVille.basculer_le_repos(ville, 10, 10)
	var entretien := int(DonneesBatiments.BATIMENTS["marche"]["entretien"])
	assert_eq(ReglesDepenses.entretien_du_mois(ville), plein - entretien + ceili(entretien * DonneesBatiments.PART_DE_L_ENTRETIEN_AU_REPOS))


func test_le_reveil_et_retour() -> void:
	var ville := _ville_avec_un_marche()
	var c := ReglesCarte.lire_case(ville.carte, 10, 10)
	var tresor := ville.tresor
	ReglesVille.basculer_le_repos(ville, 10, 10)
	assert_eq(ville.tresor, tresor, "gratuit")
	assert_true(ReglesVille.annuler_la_derniere_action(ville), "Retour défait la mise au repos")
	assert_false(c.au_repos)
	assert_eq(c.batiment, "marche", "le bâtiment est toujours là")
	ReglesVille.basculer_le_repos(ville, 10, 10)
	ReglesVille.basculer_le_repos(ville, 10, 10)
	assert_false(c.au_repos, "deux clics : réveillé")


func test_demolir_efface_le_repos() -> void:
	var ville := _ville_avec_un_marche()
	ReglesVille.basculer_le_repos(ville, 10, 10)
	ReglesVille.demolir(ville, 10, 10)
	assert_false(ReglesCarte.lire_case(ville.carte, 10, 10).au_repos)


func test_la_sauvegarde_garde_le_repos_et_lit_les_anciennes() -> void:
	var ville := _ville_avec_un_marche()
	ReglesVille.basculer_le_repos(ville, 10, 10)
	var donnees := Sauvegarde.vers_dictionnaire(ville)
	var relue := Sauvegarde.depuis_dictionnaire(donnees)
	assert_true(ReglesCarte.lire_case(relue.carte, 10, 10).au_repos)
	# Une sauvegarde d'avant la nuit 4 n'a pas la clé : le bâtiment est éveillé.
	for entree in donnees["cases"]:
		entree.erase("au_repos")
	assert_false(ReglesCarte.lire_case(Sauvegarde.depuis_dictionnaire(donnees).carte, 10, 10).au_repos)
