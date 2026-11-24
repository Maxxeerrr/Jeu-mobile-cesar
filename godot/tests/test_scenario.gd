extends GutTest
## Tests du scénario : victoire, défaites, partie libre (REGLES.md, section 13).

const C := AidesDeTest.CENTRE_ESSAI

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()


func _c(batiment: String, x: int, y: int) -> void:
	assert_true(ReglesVille.construire(ville, batiment, x, y).ok, "%s en (%d, %d)" % [batiment, x, y])


## Des palais posés à la main (sans services : on teste la règle de fin, pas
## l'évolution), pour avoir `habitants` habitants. Un palais loge 60 personnes.
func _poser_des_habitants(habitants: int) -> void:
	var restants := habitants
	var x := 0
	var y := 0
	while restants > 0:
		_c("parcelle", x, y)
		var niveau := "palais"
		if restants < 60:
			niveau = "tente" # 5 habitants
		ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = niveau
		restants -= 60 if niveau == "palais" else 5
		x += 1
		if x >= ville.carte.largeur:
			x = 0
			y += 1


func _verifier(an: int = 1, mois: int = 1) -> void:
	ReglesScenario.verifier_la_fin(ville, DateJeu.new(an, mois))


func test_les_valeurs_sont_celles_de_regles() -> void:
	assert_eq(DonneesScenario.AN_LIMITE, 10)
	assert_eq(DonneesScenario.PALIERS_D_AMES, [1500, 5000, 10000, 15000, 20000] as Array[int])
	assert_eq(DonneesScenario.NOMS_DES_PALIERS.size(), 5)
	assert_eq(DonneesScenario.POINTS_PAR_PALIER, 1000)
	assert_eq(DonneesScenario.POINTS_PAR_ETAGE_DU_COLOSSE, 2000)
	assert_eq(DonneesScenario.SEUIL_DE_VILLE_PEUPLEE, 100)
	assert_eq(DonneesScenario.SEUIL_DE_VILLE_VIDE, 10)
	assert_eq(DonneesScenario.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE, 6)


# ─── plus de victoire à un nombre d'âmes : paliers et score (REGLES.md, 17) ───

func test_une_ville_neuve_n_est_ni_finie_ni_perdue() -> void:
	_verifier()

	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)
	assert_eq(ville.palier, 0)


func test_5000_ames_ne_terminent_plus_la_partie() -> void:
	_poser_des_habitants(5000)

	_verifier(3, 7)

	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)
	assert_eq(ville.palier, 2, "Bourg des habitants")


func test_les_paliers_suivent_les_ames() -> void:
	assert_eq(ReglesScenario.palier_pour(1499), 0)
	assert_eq(ReglesScenario.palier_pour(1500), 1)
	assert_eq(ReglesScenario.palier_pour(9999), 2)
	assert_eq(ReglesScenario.palier_pour(20000), 5)
	assert_eq(ReglesScenario.palier_pour(99999), 5)
	assert_eq(ReglesScenario.nom_du_palier(0), "")
	assert_eq(ReglesScenario.nom_du_palier(1), "Hameau des ombres")
	assert_eq(ReglesScenario.nom_du_palier(5), "Capitale des morts")


func test_un_palier_reste_acquis_quand_la_ville_perd_des_ames() -> void:
	_poser_des_habitants(1560)
	_verifier()
	for c in ville.carte.cases:
		c.maison = null
		c.batiment = Case.AUCUN_BATIMENT

	_verifier()

	assert_eq(ville.palier, 1)


func test_le_score_additionne_ames_paliers_et_etages() -> void:
	_poser_des_habitants(5060)
	_verifier()
	ville.etages_du_colosse = 3

	assert_eq(ReglesScenario.score(ville), 5060 + 2 * 1000 + 3 * 2000)


func test_le_rapport_du_mois_annonce_le_palier_atteint() -> void:
	_poser_des_habitants(1500)
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	# Le mois a pu faire bouger les âmes : on compare au palier calculé par la règle.
	assert_eq(rapport["palier_atteint"], ville.palier if ville.palier > 0 else 0)
	var second := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_eq(second["palier_atteint"], 0, "un palier n'est annoncé qu'une fois")


func test_la_ville_retient_le_plus_gros_nombre_d_habitants() -> void:
	_poser_des_habitants(5060)

	_verifier()

	assert_eq(ville.population_max, 5060)


# ─── défaite par la dette ───

func test_la_dette_pendant_6_mois_fait_perdre() -> void:
	ville.mois_de_dette = 5
	ville.tresor = -1
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(ville.fin, DonneesScenario.FIN_DEFAITE)
	assert_eq(ville.raison_de_la_fin, DonneesScenario.RAISON_DETTE)
	assert_eq(rapport["fin"], DonneesScenario.FIN_DEFAITE)


func test_5_mois_de_dette_ne_font_pas_encore_perdre() -> void:
	ville.mois_de_dette = 4
	ville.tresor = -1

	ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(ville.mois_de_dette, 5)
	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)


func test_defaite_par_la_dette_apres_6_vrais_mois() -> void:
	_c("arene", C, C) # un entretien qui ronge le trésor
	ville.tresor = 0
	for i in 5:
		ReglesTemps.passer_un_mois(ville, Hasard.jamais())
		assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE, "mois %d" % i)

	ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(ville.raison_de_la_fin, DonneesScenario.RAISON_DETTE)


# ─── la fin du règne (17.1) ───

func test_l_an_10_termine_acheve_le_regne() -> void:
	ville.date = DateJeu.new(10, 12)

	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(ville.fin, DonneesScenario.FIN_VICTOIRE)
	assert_eq(ville.raison_de_la_fin, DonneesScenario.RAISON_FIN_DU_REGNE)
	assert_eq([ville.fin_an, ville.fin_mois], [10, 12], "le dernier mois joué")
	assert_eq(rapport["fin"], DonneesScenario.FIN_VICTOIRE)


func test_le_mois_11_de_l_an_10_on_joue_encore() -> void:
	ville.date = DateJeu.new(10, 11)

	ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)


func test_dette_et_fin_du_regne_le_meme_mois_c_est_la_dette() -> void:
	ville.mois_de_dette = 6

	_verifier(10, 12)

	assert_eq(ville.fin, DonneesScenario.FIN_DEFAITE)
	assert_eq(ville.raison_de_la_fin, DonneesScenario.RAISON_DETTE)


# ─── ville vidée ───

func test_ville_videe_apres_6_mois_sous_10_habitants() -> void:
	ville.population_max = 150

	for i in 5:
		_verifier()
		assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE, "mois %d" % i)
	_verifier(1, 6)

	assert_eq(ville.fin, DonneesScenario.FIN_DEFAITE)
	assert_eq(ville.raison_de_la_fin, DonneesScenario.RAISON_VILLE_VIDEE)


func test_une_ville_qui_n_a_jamais_depasse_100_habitants_n_est_pas_videe() -> void:
	ville.population_max = 100 # « dépasser » : il faut plus de 100

	for i in 12:
		_verifier()

	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)
	assert_eq(ville.mois_de_ville_videe, 0)


func test_un_depart_de_partie_a_zero_habitant_n_est_pas_une_ville_videe() -> void:
	for i in 24:
		ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)


func test_le_compteur_repart_a_zero_quand_la_ville_se_repeuple() -> void:
	ville.population_max = 150
	for i in 4:
		_verifier()
	assert_eq(ville.mois_de_ville_videe, 4)

	_poser_des_habitants(20)
	_verifier()

	assert_eq(ville.mois_de_ville_videe, 0)


func test_exactement_10_habitants_ne_comptent_pas_comme_vide() -> void:
	ville.population_max = 150
	_poser_des_habitants(10)
	assert_eq(ReglesMaisons.population(ville), 10)

	for i in 8:
		_verifier()

	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)


# ─── partie libre ───

func test_continuer_n_est_possible_qu_apres_une_victoire() -> void:
	assert_false(ReglesScenario.continuer_en_partie_libre(ville))

	ville.fin = DonneesScenario.FIN_DEFAITE
	assert_false(ReglesScenario.continuer_en_partie_libre(ville))
	assert_eq(ville.fin, DonneesScenario.FIN_DEFAITE)


func test_continuer_rend_la_partie_libre() -> void:
	_poser_des_habitants(5000)
	_verifier(10, 12)

	assert_true(ReglesScenario.continuer_en_partie_libre(ville))

	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)
	assert_true(ville.partie_libre)


func test_en_partie_libre_plus_de_victoire_ni_de_limite_de_temps() -> void:
	_poser_des_habitants(5000)
	_verifier(10, 12)
	ReglesScenario.continuer_en_partie_libre(ville)

	_verifier(2, 3)
	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE, "pas de nouvelle victoire")

	_verifier(10, 12)
	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE, "pas de défaite par le temps")
	_verifier(15, 12)
	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)


func test_en_partie_libre_la_dette_fait_encore_perdre() -> void:
	_poser_des_habitants(5000)
	_verifier(10, 12)
	ReglesScenario.continuer_en_partie_libre(ville)
	ville.mois_de_dette = 6

	_verifier()

	assert_eq(ville.raison_de_la_fin, DonneesScenario.RAISON_DETTE)


func test_en_partie_libre_la_ville_videe_fait_encore_perdre() -> void:
	_poser_des_habitants(5000)
	_verifier(10, 12)
	ReglesScenario.continuer_en_partie_libre(ville)
	for c in ville.carte.cases:
		c.maison = null
		c.batiment = Case.AUCUN_BATIMENT

	for i in 6:
		_verifier()

	assert_eq(ville.raison_de_la_fin, DonneesScenario.RAISON_VILLE_VIDEE)


# ─── ce que l'écran affiche ───

func test_mois_restants_avant_la_limite() -> void:
	ville.date = DateJeu.new(1, 1)
	assert_eq(ReglesScenario.mois_restants(ville), 9 * 12 + 11)

	ville.date = DateJeu.new(10, 12)
	assert_eq(ReglesScenario.mois_restants(ville), 0)

	ville.partie_libre = true
	assert_eq(ReglesScenario.mois_restants(ville), -1)


func test_l_objectif_est_en_alerte_pendant_les_12_derniers_mois() -> void:
	ville.date = DateJeu.new(9, 12)
	assert_false(ReglesScenario.objectif_en_alerte(ville), "13 mois restants")

	ville.date = DateJeu.new(10, 1)
	assert_true(ReglesScenario.objectif_en_alerte(ville), "12 mois restants, dont celui-ci")

	ville.date = DateJeu.new(10, 12)
	assert_true(ReglesScenario.objectif_en_alerte(ville))

	ville.partie_libre = true
	assert_false(ReglesScenario.objectif_en_alerte(ville))


# ─── la fin est sauvegardée ───

func test_la_fin_de_partie_survit_a_la_sauvegarde() -> void:
	_poser_des_habitants(5000)
	_verifier(10, 12)

	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))

	assert_eq(relue.fin, DonneesScenario.FIN_VICTOIRE)
	assert_eq([relue.fin_an, relue.fin_mois], [10, 12])
	assert_eq(relue.population_max, 5000)


func test_la_partie_libre_survit_a_la_sauvegarde() -> void:
	ville.partie_libre = true
	ville.mois_de_ville_videe = 3
	ville.population_max = 777

	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))

	assert_true(relue.partie_libre)
	assert_eq(relue.mois_de_ville_videe, 3)
	assert_eq(relue.population_max, 777)


func test_une_sauvegarde_d_avant_s12_se_relit() -> void:
	var donnees := Sauvegarde.vers_dictionnaire(ville)
	for cle in ["fin", "raison_de_la_fin", "fin_an", "fin_mois", "partie_libre", "population_max", "mois_de_ville_videe"]:
		donnees.erase(cle)

	var relue := Sauvegarde.depuis_dictionnaire(donnees)

	assert_not_null(relue)
	assert_eq(relue.fin, DonneesScenario.FIN_AUCUNE)
	assert_false(relue.partie_libre)


func test_refuse_une_fin_de_partie_inconnue() -> void:
	var donnees := Sauvegarde.vers_dictionnaire(ville)
	donnees["fin"] = "triomphe"

	assert_null(Sauvegarde.depuis_dictionnaire(donnees))
	assert_push_error_count(1)
