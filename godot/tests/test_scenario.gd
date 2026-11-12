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
	assert_eq(DonneesScenario.OBJECTIF_DE_POPULATION, 5000)
	assert_eq(DonneesScenario.AN_LIMITE, 10)
	assert_eq(DonneesScenario.SEUIL_DE_VILLE_PEUPLEE, 100)
	assert_eq(DonneesScenario.SEUIL_DE_VILLE_VIDE, 10)
	assert_eq(DonneesScenario.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE, 6)


# ─── victoire ───

func test_une_ville_neuve_n_est_ni_gagnee_ni_perdue() -> void:
	_verifier()

	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)


func test_victoire_pile_a_l_objectif() -> void:
	_poser_des_habitants(5000)
	assert_eq(ReglesMaisons.population(ville), 5000)

	_verifier(3, 7)

	assert_eq(ville.fin, DonneesScenario.FIN_VICTOIRE)
	assert_eq(ville.raison_de_la_fin, "")
	assert_eq([ville.fin_an, ville.fin_mois], [3, 7], "le mois de la victoire")


func test_pas_de_victoire_un_habitant_en_dessous() -> void:
	_poser_des_habitants(4995)
	assert_eq(ReglesMaisons.population(ville), 4995)

	_verifier()

	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)


func test_la_victoire_retient_le_plus_gros_nombre_d_habitants() -> void:
	_poser_des_habitants(5060)

	_verifier()

	assert_eq(ville.population_max, 5060)


func test_la_fin_est_gardee_une_fois_atteinte() -> void:
	_poser_des_habitants(5000)
	_verifier(2, 4)
	# La ville se vide ensuite, mais la victoire reste.
	for c in ville.carte.cases:
		c.maison = null
		c.batiment = Case.AUCUN_BATIMENT

	_verifier(2, 5)

	assert_eq(ville.fin, DonneesScenario.FIN_VICTOIRE)
	assert_eq([ville.fin_an, ville.fin_mois], [2, 4])


func test_une_vraie_partie_monte_jusqu_a_la_victoire() -> void:
	# 84 maisons (4 rangées de 21, de part et d'autre de deux rues), avec tous
	# les services : elles montent de niveau mois après mois, jusqu'aux
	# palais, et la victoire tombe toute seule à la fin d'un mois.
	var ville_complete := AidesDeTest.ville_d_essai()
	ville = ville_complete
	for rue: int in [4, 8]:
		for x in ville.carte.largeur:
			_c("route", x, rue)
			_c("parcelle", x, rue - 1)
			_c("parcelle", x, rue + 1)
	# Deux bandes de services, au-dessus et au-dessous des maisons, placées pour
	# que chaque rayon couvre toute la largeur de la carte.
	for bande: Array in [[1, 0], [11, 12]]:
		var pres: int = bande[0]
		var loin: int = bande[1]
		for x: int in [5, 15]:
			_c("fontaine", x, pres)
			_c("marche", x, loin)
		for x: int in [4, 16]:
			_c("bains", x, pres)
		for x: int in [6, 14]:
			_c("grandTemple", x, pres)
		for x: int in [7, 13]:
			_c("arene", x, pres)
		_c("forum", 10, loin)
	ville.ble = 50000

	var hasard := Hasard.jamais()
	var rapport := {}
	for mois in 24:
		rapport = ReglesTemps.passer_un_mois(ville, hasard)
		if ville.fin != DonneesScenario.FIN_AUCUNE:
			break

	assert_eq(ville.fin, DonneesScenario.FIN_VICTOIRE, "victoire")
	assert_gte(ReglesMaisons.population(ville), 5000)
	assert_eq(rapport["fin"], DonneesScenario.FIN_VICTOIRE, "le rapport du mois l'annonce")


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


# ─── défaite par le temps ───

func test_l_an_10_termine_sans_objectif_fait_perdre() -> void:
	ville.date = DateJeu.new(10, 12)

	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(ville.fin, DonneesScenario.FIN_DEFAITE)
	assert_eq(ville.raison_de_la_fin, DonneesScenario.RAISON_TEMPS)
	assert_eq([ville.fin_an, ville.fin_mois], [10, 12], "le dernier mois joué")
	assert_eq(rapport["fin"], DonneesScenario.FIN_DEFAITE)


func test_le_mois_11_de_l_an_10_on_joue_encore() -> void:
	ville.date = DateJeu.new(10, 11)

	ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)


func test_gagner_le_dernier_mois_de_l_an_10_est_une_victoire() -> void:
	_poser_des_habitants(5000)

	_verifier(10, 12)

	assert_eq(ville.fin, DonneesScenario.FIN_VICTOIRE)


# ─── égalité : la victoire passe en premier ───

func test_victoire_et_dette_le_meme_mois_la_victoire_gagne() -> void:
	_poser_des_habitants(5000)
	ville.mois_de_dette = 6

	_verifier()

	assert_eq(ville.fin, DonneesScenario.FIN_VICTOIRE)


func test_victoire_et_temps_ecoule_le_meme_mois_la_victoire_gagne() -> void:
	_poser_des_habitants(5000)

	_verifier(10, 12)

	assert_eq(ville.fin, DonneesScenario.FIN_VICTOIRE)


func test_dette_et_temps_ecoule_le_meme_mois_c_est_la_dette() -> void:
	ville.mois_de_dette = 6

	_verifier(10, 12)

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
	_verifier()

	assert_true(ReglesScenario.continuer_en_partie_libre(ville))

	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)
	assert_true(ville.partie_libre)


func test_en_partie_libre_plus_de_victoire_ni_de_limite_de_temps() -> void:
	_poser_des_habitants(5000)
	_verifier()
	ReglesScenario.continuer_en_partie_libre(ville)

	_verifier(2, 3)
	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE, "pas de nouvelle victoire")

	_verifier(10, 12)
	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE, "pas de défaite par le temps")
	_verifier(15, 12)
	assert_eq(ville.fin, DonneesScenario.FIN_AUCUNE)


func test_en_partie_libre_la_dette_fait_encore_perdre() -> void:
	_poser_des_habitants(5000)
	_verifier()
	ReglesScenario.continuer_en_partie_libre(ville)
	ville.mois_de_dette = 6

	_verifier()

	assert_eq(ville.raison_de_la_fin, DonneesScenario.RAISON_DETTE)


func test_en_partie_libre_la_ville_videe_fait_encore_perdre() -> void:
	_poser_des_habitants(5000)
	_verifier()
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
	_verifier(4, 9)

	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))

	assert_eq(relue.fin, DonneesScenario.FIN_VICTOIRE)
	assert_eq([relue.fin_an, relue.fin_mois], [4, 9])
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
