extends GutTest
## Les demandes du Roi (REGLES.md, section 22, nuit 5) : annoncées au mois 6 (ans 3 à 10), jugées à la fin du mois 9.


func _ville() -> Ville:
	var ville := AidesDeTest.ville_d_essai()
	ville.tresor = 100000
	return ville


func test_les_valeurs_sont_celles_de_regles_md() -> void:
	assert_eq(DonneesDemandes.PREMIER_AN, 3)
	assert_eq(DonneesDemandes.MOIS_D_ANNONCE, 6)
	assert_eq(DonneesDemandes.MOIS_DU_VERDICT, 9)
	assert_eq(DonneesDemandes.POINTS_D_UNE_DEMANDE_TENUE, 1000)
	assert_eq(DonneesDemandes.CALME_D_UNE_DEMANDE_TENUE, 10)


func test_une_demande_seulement_au_mois_6_des_ans_3_a_10() -> void:
	assert_false(ReglesDemandes.est_le_mois_d_annonce(DateJeu.new(2, 6)))
	assert_true(ReglesDemandes.est_le_mois_d_annonce(DateJeu.new(3, 6)))
	assert_false(ReglesDemandes.est_le_mois_d_annonce(DateJeu.new(3, 7)))
	assert_true(ReglesDemandes.est_le_mois_d_annonce(DateJeu.new(10, 6)))


func test_le_mois_qui_entre_en_juin_de_l_an_3_annonce_une_demande() -> void:
	var ville := _ville()
	ville.date = DateJeu.new(3, 5)
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_ne(String(rapport["demande_annoncee"]), DonneesDemandes.AUCUNE)
	assert_eq(ville.demande, rapport["demande_annoncee"])
	assert_true(ville.demande_depart.has("cible"))


func test_rien_quand_les_decrets_sont_coupes() -> void:
	var ville := _ville()
	ville.decrets_ignores = true
	ville.date = DateJeu.new(3, 5)
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_eq(String(rapport["demande_annoncee"]), DonneesDemandes.AUCUNE)


func test_le_calme_n_est_demande_qu_a_une_ville_en_colere_et_jamais_deux_fois_la_meme() -> void:
	var ville := _ville()
	ville.mecontentement = 0
	assert_false(ReglesDemandes.sortes_possibles(ville).has("calme"))
	ville.mecontentement = 50
	assert_true(ReglesDemandes.sortes_possibles(ville).has("calme"))
	ville.derniere_demande = "ames"
	assert_false(ReglesDemandes.sortes_possibles(ville).has("ames"))


func test_batir_ne_demande_qu_un_batiment_que_la_ville_a_deja() -> void:
	var ville := _ville()
	assert_false(ReglesDemandes.sortes_possibles(ville).has("batir"), "rien de la liste n'est bâti")
	var q := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true)[0]
	assert_true(ReglesVille.construire(ville, "vigiles", q.x, q.y).ok)
	assert_eq(ReglesDemandes.batiments_possibles(ville), ["vigiles"] as Array[String])


func test_une_demande_tenue_donne_des_points_et_du_calme() -> void:
	var ville := _ville()
	ville.mecontentement = 30
	ville.demande = "reserve"
	ville.demande_depart = {"sorte": "reserve", "cible": 50}
	ville.ble = 80
	var score_avant := ReglesScenario.score(ville)
	var verdict := ReglesDemandes.juger(ville)
	assert_true(verdict["tenue"])
	assert_eq(ville.demandes_tenues, 1)
	assert_eq(ville.mecontentement, 20)
	assert_eq(ReglesScenario.score(ville), score_avant + DonneesDemandes.POINTS_D_UNE_DEMANDE_TENUE)
	assert_eq(ville.demande, DonneesDemandes.AUCUNE, "la demande est oubliée après le verdict")


func test_une_demande_ratee_ne_coute_rien() -> void:
	var ville := _ville()
	ville.mecontentement = 30
	ville.demande = "ames"
	ville.demande_depart = {"sorte": "ames", "cible": 999999}
	var tresor := ville.tresor
	var verdict := ReglesDemandes.juger(ville)
	assert_false(verdict["tenue"])
	assert_eq(ville.demandes_tenues, 0)
	assert_eq(ville.mecontentement, 30)
	assert_eq(ville.tresor, tresor)


func test_le_verdict_tombe_a_la_fin_du_mois_9() -> void:
	var ville := _ville()
	ville.date = DateJeu.new(4, 9)
	ville.demande = "calme"
	ville.demande_depart = {"sorte": "calme", "cible": 100}
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_true((rapport["demande_jugee"] as Dictionary).get("tenue", false))


func test_la_demande_est_sauvegardee() -> void:
	var ville := _ville()
	ville.demande = "batir"
	ville.demande_depart = {"sorte": "batir", "batiment": "temple", "avant": 2, "cible": 4, "ames": 300, "colere": 10}
	ville.derniere_demande = "batir"
	ville.demandes_tenues = 3
	var relue := Sauvegarde.depuis_dictionnaire(JSON.parse_string(JSON.stringify(Sauvegarde.vers_dictionnaire(ville))))
	assert_eq(relue.demande, "batir")
	assert_eq(relue.demande_depart["batiment"], "temple")
	assert_eq(relue.demande_depart["cible"], 4)
	assert_eq(relue.derniere_demande, "batir")
	assert_eq(relue.demandes_tenues, 3)


## Nuit 5 : les ruines à reconstruire sont retenues par la ville, oubliées une fois rebâties, et sauvegardées.
func test_les_ruines_sont_retenues_puis_oubliees_une_fois_rebaties() -> void:
	var ville := _ville()
	var q := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true)[0]
	ReglesTemps.noter_les_ruines(ville, [[{"x": q.x, "y": q.y, "batiment": "temple"}]])
	assert_eq(ville.ruines, {q: "temple"})
	assert_true(ReglesVille.construire(ville, "temple", q.x, q.y).ok)
	ReglesTemps.noter_les_ruines(ville, [])
	assert_true(ville.ruines.is_empty(), "rebâtie : la ruine est oubliée")


func test_les_ruines_sont_sauvegardees() -> void:
	var ville := _ville()
	ville.ruines = {Vector2i(3, 4): "ferme"}
	var relue := Sauvegarde.depuis_dictionnaire(JSON.parse_string(JSON.stringify(Sauvegarde.vers_dictionnaire(ville))))
	assert_eq(relue.ruines, {Vector2i(3, 4): "ferme"})


## Nuit 5, suite : l'offrande d'or, pour l'or qui dort en fin de partie.
func test_l_offrande_n_est_demandee_qu_a_un_tresor_bien_rempli() -> void:
	var ville := _ville()
	ville.tresor = 19999
	assert_false(ReglesDemandes.sortes_possibles(ville).has("offrande"))
	ville.tresor = 20000
	assert_true(ReglesDemandes.sortes_possibles(ville).has("offrande"))


func test_l_offrande_vaut_le_quart_du_tresor_arrondi() -> void:
	var ville := _ville()
	ville.tresor = 41234
	ville.derniere_demande = ""
	# Le hasard tombe sur la dernière sorte possible : l'offrande.
	assert_eq(ReglesDemandes.annoncer(ville, func() -> float: return 0.999), "offrande")
	assert_eq(ville.demande_depart["cible"], 10000)


func test_une_offrande_tenue_prend_l_or_et_une_ratee_ne_prend_rien() -> void:
	var ville := _ville()
	ville.tresor = 30000
	ville.demande = "offrande"
	ville.demande_depart = {"sorte": "offrande", "cible": 7500}
	assert_true(ReglesDemandes.juger(ville)["tenue"])
	assert_eq(ville.tresor, 22500)
	ville.tresor = 5000
	ville.demande = "offrande"
	ville.demande_depart = {"sorte": "offrande", "cible": 7500}
	assert_false(ReglesDemandes.juger(ville)["tenue"])
	assert_eq(ville.tresor, 5000)


func test_l_offrande_se_lit_sur_le_parchemin_et_dans_le_panneau() -> void:
	var ville := _ville()
	ville.tresor = 40000
	ville.demande = "offrande"
	ville.demande_depart = {"sorte": "offrande", "cible": 10000}
	assert_string_contains(AnnoncesDuRegne.texte_de_la_demande(ville), "10 000 or")
	assert_eq(AnnoncesDuRegne.court_de_la_demande(ville), "Garder 10 000 or")
	var verdict := ReglesDemandes.juger(ville)
	var carte := AnnoncesDuRegne.verdict_de_la_demande(verdict, ville)
	assert_string_contains(str(carte["lignes"]), "Le Roi a pris 10 000 or")


func test_plus_d_habitants_n_est_plus_demande_apres_l_an_6() -> void:
	var ville := _ville()
	ville.date = DateJeu.new(6, 6)
	assert_true(ReglesDemandes.sortes_possibles(ville).has("ames"))
	ville.date = DateJeu.new(7, 6)
	assert_false(ReglesDemandes.sortes_possibles(ville).has("ames"), "la carte est presque pleine")
