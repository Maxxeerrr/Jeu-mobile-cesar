extends GutTest
## Tests des difficultés et des réglages d'une partie (REGLES.md, section 21 ; session « jouable »).


func test_chaque_difficulte_a_tous_les_reglages() -> void:
	var cles: Array = DonneesDifficulte.REGLAGES[DonneesDifficulte.NORMAL].keys()
	for difficulte in DonneesDifficulte.DIFFICULTES:
		assert_true(DonneesDifficulte.REGLAGES.has(difficulte), difficulte)
		assert_true(DonneesDifficulte.NOMS.has(difficulte), "nom de %s" % difficulte)
		assert_true(DonneesDifficulte.EXPLICATIONS.has(difficulte), "explication de %s" % difficulte)
		for cle in cles:
			assert_true(DonneesDifficulte.REGLAGES[difficulte].has(cle), "%s : %s" % [difficulte, cle])
		assert_eq((DonneesDifficulte.REGLAGES[difficulte]["couts_des_etages"] as Array).size(), ReglesColosse.nombre_d_etages())


func test_le_tresor_de_depart_suit_la_difficulte() -> void:
	for difficulte in DonneesDifficulte.DIFFICULTES:
		var ville := ReglesVille.creer_ville(DonneesGeneration.NUMERO_CLASSIQUE, difficulte)
		assert_eq(ville.difficulte, difficulte)
		assert_eq(ville.tresor, int(DonneesDifficulte.REGLAGES[difficulte]["tresor_de_depart"]), difficulte)


func test_une_partie_neuve_est_en_normal_par_defaut() -> void:
	assert_eq(ReglesVille.creer_ville().difficulte, DonneesDifficulte.NORMAL)


func test_une_difficulte_inconnue_vaut_normal() -> void:
	var ville := ReglesVille.creer_ville(DonneesGeneration.NUMERO_CLASSIQUE, "impossible")
	assert_eq(ville.difficulte, DonneesDifficulte.NORMAL)


func test_un_reglage_d_essai_passe_avant_la_difficulte() -> void:
	var ville := ReglesVille.creer_ville(DonneesGeneration.NUMERO_CLASSIQUE, DonneesDifficulte.NORMAL, {"tresor_de_depart": 123})
	assert_eq(ville.tresor, 123)
	assert_eq(ReglesDifficulte.valeur(ville, "tresor_de_depart"), 123)


func test_la_taxe_du_roi_suit_l_humeur_du_roi() -> void:
	var ville := ReglesVille.creer_ville(DonneesGeneration.NUMERO_CLASSIQUE, DonneesDifficulte.NORMAL,
			{"taxe_par_habitant": [3.0, 4.0, 5.0]})
	ville.date = DateJeu.new(2, 12)
	assert_eq(ReglesDifficulte.taxe_par_habitant(ville), 3.0)
	ville.date = DateJeu.new(5, 12)
	assert_eq(ReglesDifficulte.taxe_par_habitant(ville), 4.0)
	ville.date = DateJeu.new(10, 12)
	assert_eq(ReglesDifficulte.taxe_par_habitant(ville), 5.0)


func test_la_taxe_prevue_utilise_la_taxe_de_l_annee() -> void:
	var ville := AidesDeTest.ville_d_essai(AidesDeTest.COTE_ESSAI, true)
	ville.reglages_d_essai = {"taxe_par_habitant": [3.0, 4.0, 5.0]}
	var c := AidesDeTest.CENTRE_ESSAI
	ReglesVille.construire(ville, "route", c, c)
	ReglesVille.construire(ville, "parcelle", c, c + 1)
	ReglesCarte.lire_case(ville.carte, c, c + 1).maison.niveau = "tente"
	var habitants := ReglesMaisons.population(ville)
	assert_gt(habitants, 0)
	ville.date = DateJeu.new(8, 10)
	assert_eq(ReglesDepenses.tribut_prevu(ville), habitants * 5)


func test_les_frais_sont_multiplies_et_arrondis_vers_le_haut() -> void:
	var ville := ReglesVille.creer_ville()
	ville.reglages_d_essai = {"facteur_des_frais": 1.5}
	assert_eq(ReglesDifficulte.frais(ville, 0), 0)
	assert_eq(ReglesDifficulte.frais(ville, 1), 2)
	assert_eq(ReglesDifficulte.frais(ville, 4), 6)
	ville.reglages_d_essai = {"facteur_des_frais": 1.0}
	assert_eq(ReglesDifficulte.frais(ville, 3), 3)


func test_le_prix_des_etages_suit_la_difficulte() -> void:
	var ville := ReglesVille.creer_ville()
	ville.reglages_d_essai = {"couts_des_etages": [10, 20, 30, 40, 50, 60]}
	assert_eq(ReglesColosse.cout_du_prochain_etage(ville), 10)
	ville.etages_du_colosse = 5
	assert_eq(ReglesColosse.cout_du_prochain_etage(ville), 60)
	ville.etages_du_colosse = 6
	assert_eq(ReglesColosse.cout_du_prochain_etage(ville), -1)


func test_la_difficulte_est_sauvegardee() -> void:
	var ville := ReglesVille.creer_ville(DonneesGeneration.NUMERO_CLASSIQUE, DonneesDifficulte.EXIGEANT)
	ville.graces_utilisees = 1
	var relue := Sauvegarde.depuis_dictionnaire(Sauvegarde.vers_dictionnaire(ville))
	assert_eq(relue.difficulte, DonneesDifficulte.EXIGEANT)
	assert_eq(relue.graces_utilisees, 1)


func test_une_ancienne_sauvegarde_est_en_normal() -> void:
	var donnees := Sauvegarde.vers_dictionnaire(ReglesVille.creer_ville(DonneesGeneration.NUMERO_CLASSIQUE, DonneesDifficulte.DOUX))
	donnees.erase("difficulte")
	donnees.erase("graces_utilisees")
	var relue := Sauvegarde.depuis_dictionnaire(donnees)
	assert_not_null(relue)
	assert_eq(relue.difficulte, DonneesDifficulte.NORMAL)
	assert_eq(relue.graces_utilisees, 0)


func test_les_reglages_d_essai_ne_sont_jamais_sauvegardes() -> void:
	var ville := ReglesVille.creer_ville(DonneesGeneration.NUMERO_CLASSIQUE, DonneesDifficulte.NORMAL, {"tresor_de_depart": 7})
	assert_false(Sauvegarde.vers_dictionnaire(ville).has("reglages_d_essai"))


## Une petite ville habitée, au mois 12 de l'an 2 (la taxe du Roi tombe à la fin du mois), presque sans or.
func _ville_au_mois_de_la_taxe(graces: int) -> Ville:
	var ville := AidesDeTest.ville_d_essai(AidesDeTest.COTE_ESSAI, true)
	var c := AidesDeTest.CENTRE_ESSAI
	ReglesVille.construire(ville, "route", c, c)
	for x in range(c - 2, c + 3):
		ReglesVille.construire(ville, "parcelle", x, c + 1)
		ReglesCarte.lire_case(ville.carte, x, c + 1).maison.niveau = "tente"
	ville.reglages_d_essai = {"graces_du_roi": graces}
	ville.date = DateJeu.new(2, 12)
	ville.tresor = 5
	ville.ble = 100
	return ville


func test_sans_grace_la_taxe_impayee_met_en_dette() -> void:
	var ville := _ville_au_mois_de_la_taxe(0)
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_true(rapport["tribut_impaye"])
	assert_eq(rapport["grace_du_roi"], 0)
	assert_lt(ville.tresor, 0)


func test_la_grace_du_roi_efface_ce_qui_manque_une_fois() -> void:
	var ville := _ville_au_mois_de_la_taxe(1)
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_false(rapport["tribut_impaye"], "la taxe n'est pas comptée impayée")
	assert_gt(int(rapport["grace_du_roi"]), 0)
	assert_eq(ville.tresor, 0, "le Roi prend ce qui reste, sans dette")
	assert_eq(ville.graces_utilisees, 1)
	# L'année suivante, plus de grâce : la dette revient.
	ville.date = DateJeu.new(3, 12)
	ville.tresor = 5
	var rapport2 := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_true(rapport2["tribut_impaye"])
	assert_eq(rapport2["grace_du_roi"], 0)
	assert_lt(ville.tresor, 0)


func test_la_grace_ne_sert_pas_quand_le_tresor_suffit() -> void:
	var ville := _ville_au_mois_de_la_taxe(1)
	ville.tresor = 100000
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_eq(rapport["grace_du_roi"], 0)
	assert_eq(ville.graces_utilisees, 0)


func test_une_sauvegarde_aux_nouvelles_cles_abimees_se_charge_quand_meme() -> void:
	var donnees := Sauvegarde.vers_dictionnaire(ReglesVille.creer_ville())
	donnees["difficulte"] = 42
	donnees["graces_utilisees"] = -3
	donnees["quartiers_illumines"] = -1
	donnees["quartiers_record"] = -5
	donnees["habitants_illumines"] = -10
	donnees["jalons"] = "pas une liste"
	var relue := Sauvegarde.depuis_dictionnaire(donnees)
	assert_not_null(relue)
	assert_eq(relue.difficulte, DonneesDifficulte.NORMAL)
	assert_eq(relue.graces_utilisees, 0)
	assert_eq(relue.quartiers_illumines, 0)
	assert_eq(relue.habitants_illumines, 0)
	assert_eq(relue.quartiers_record, 0)
	assert_eq(relue.jalons, ReglesJalons.deja_remplis(relue), "pas une liste : comme une ancienne sauvegarde")
