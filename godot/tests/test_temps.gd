extends GutTest
## Tests du temps qui passe (traduction de src/sim/temps.test.ts).

const C := AidesDeTest.CENTRE_ESSAI

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()
	ville.ble = 0


func _construire(batiment: String, x: int, y: int) -> void:
	ReglesVille.construire(ville, batiment, x, y)


func _case(x: int, y: int) -> Case:
	return ReglesCarte.lire_case(ville.carte, x, y)


func _mois() -> Dictionary:
	return ReglesTemps.passer_un_mois(ville, Hasard.jamais())


func _passer_des_mois(nombre: int) -> void:
	for i in nombre:
		_mois()


func _date() -> Array:
	return [ville.date.an, ville.date.mois]


## La petite ville de 12 mois : une route, une parcelle, un puits, un marché,
## une ferme et un grenier, tous alignés. Pas de temple ni de théâtre :
## l'habitation peut donc monter jusqu'à « maison », pas jusqu'à « villa ».
func _petite_ville() -> void:
	ville.tresor = 1500
	ville.ble = 0

	_construire("route", C, C - 1)
	_construire("parcelle", C, C)
	_construire("puits", C + 1, C)
	_construire("marche", C + 2, C)
	_construire("ferme", C + 3, C)
	_construire("grenier", C + 4, C)


## Une maison nourrie par un marché, sans ferme ni grenier.
func _maison_au_marche() -> void:
	_construire("route", C, C - 1)
	_construire("parcelle", C, C)
	_construire("puits", C + 1, C)
	_construire("marche", C + 2, C)
	_case(C, C).maison.niveau = "maison"


# ─── production des fermes ───

func test_ne_produit_rien_sans_ferme() -> void:
	assert_eq(ReglesTemps.production_du_mois(ville), 0)


func test_produit_15_unites_par_ferme() -> void:
	assert_eq(DonneesEconomie.PRODUCTION_DUNE_FERME, 15)

	_construire("ferme", C, C)
	assert_eq(ReglesTemps.production_du_mois(ville), 15)

	_construire("ferme", C + 1, C)
	_construire("ferme", C + 2, C)
	assert_eq(ReglesTemps.production_du_mois(ville), 45)


# ─── stockage au grenier ───

func test_sans_grenier_tout_le_ble_produit_est_perdu() -> void:
	_construire("ferme", C, C)

	var rapport := _mois()

	assert_eq(ReglesVille.capacite_de_stockage(ville), 0)
	assert_eq(rapport["ble_produit"], 15)
	assert_eq(rapport["ble_stocke"], 0)
	assert_eq(rapport["ble_perdu"], 15)
	assert_eq(ville.ble, 0)


func test_un_grenier_stocke_400_unites() -> void:
	assert_eq(DonneesEconomie.CAPACITE_DUN_GRENIER, 400)

	_construire("grenier", C, C)
	assert_eq(ReglesVille.capacite_de_stockage(ville), 400)

	_construire("grenier", C + 1, C)
	assert_eq(ReglesVille.capacite_de_stockage(ville), 800)


func test_jette_le_surplus_quand_le_grenier_est_plein() -> void:
	_construire("grenier", C, C)
	_construire("ferme", C + 1, C)
	ville.ble = 395

	var rapport := _mois()

	assert_eq(rapport["ble_stocke"], 5)
	assert_eq(rapport["ble_perdu"], 10)
	assert_eq(ville.ble, 400)


# ─── consommation ───

func test_ne_mange_rien_sans_habitant() -> void:
	assert_eq(ReglesTemps.consommation_du_mois(ville), 0)


func test_arrondit_au_superieur_25_habitants_mangent_3_unites() -> void:
	# On fabrique la villa à la main pour ne dépendre que du calcul.
	_construire("parcelle", C, C)
	_case(C, C).maison.niveau = "villa"

	assert_eq(ReglesMaisons.population(ville), 25)
	assert_eq(ReglesTemps.consommation_du_mois(ville), 3)


func test_mange_1_unite_pour_10_habitants() -> void:
	_construire("parcelle", C, C)
	_case(C, C).maison.niveau = "maison"
	_construire("parcelle", C + 2, C)
	_case(C + 2, C).maison.niveau = "maison"

	assert_eq(ReglesMaisons.population(ville), 24)
	assert_eq(ReglesTemps.consommation_du_mois(ville), 3)


func test_vide_le_grenier_sans_descendre_sous_zero_et_signale_ce_qui_manque() -> void:
	_construire("parcelle", C, C)
	_case(C, C).maison.niveau = "villa"
	ville.ble = 1

	var rapport := _mois()

	assert_eq(rapport["ble_consomme"], 1)
	assert_eq(rapport["ble_manquant"], 2)
	assert_eq(ville.ble, 0)


# ─── impôts ───

func test_rapportent_1_denier_par_habitant_au_taux_normal() -> void:
	_construire("parcelle", C, C)
	_case(C, C).maison.niveau = "villa"
	ville.tresor = 0

	var rapport := _mois()

	assert_eq(rapport["impots"], 25)
	assert_eq(ville.tresor, 25)


func test_ne_rapportent_rien_sans_habitant() -> void:
	ville.tresor = 0

	_mois()

	assert_eq(ville.tresor, 0)


# ─── la date ───

func test_commence_en_an_1_mois_1() -> void:
	assert_eq(_date(), [DonneesTemps.AN_DE_DEPART, DonneesTemps.MOIS_DE_DEPART])
	assert_eq(_date(), [1, 1])


func test_avance_d_un_mois_a_chaque_tick() -> void:
	_mois()

	assert_eq(_date(), [1, 2])


func test_change_d_annee_apres_le_douzieme_mois() -> void:
	ville.date = DateJeu.new(1, DonneesTemps.MOIS_PAR_AN)

	ReglesTemps.avancer_la_date(ville)

	assert_eq(_date(), [2, 1])


func test_compte_les_mois_ecoules_depuis_le_depart() -> void:
	_passer_des_mois(14)

	assert_eq(_date(), [2, 3])
	assert_eq(ReglesTemps.mois_ecoules(ville, DateJeu.new(1, 1)), 14)


# ─── la famine fait redescendre les maisons ───

func test_une_maison_retombe_en_tente_quand_le_ble_s_epuise() -> void:
	_construire("route", C, C - 1)
	_construire("parcelle", C, C)
	_construire("puits", C + 1, C)
	_construire("marche", C + 2, C)
	# Un petit stock, et aucune ferme pour le renouveler.
	ville.ble = 10

	# Deux mois pour la tente, deux de plus pour la maison.
	_passer_des_mois(4)
	assert_eq(_case(C, C).maison.niveau, "maison")
	assert_eq(ville.ble, 8)

	# Les 12 habitants mangent 2 unités par mois : au bout de 4 mois, ils
	# viennent de manger les 2 dernières unités.
	_passer_des_mois(4)

	assert_eq(ville.ble, 0)
	# Mais ce mois-là, les marchés ont distribué juste après la récolte, avant
	# le repas (REGLES.md, section 5) : la maison a été nourrie et tient.
	assert_eq(_case(C, C).maison.niveau, "maison")

	# Le mois suivant, le grenier est vide dès la récolte : c'est la famine.
	var rapport := _mois()

	assert_false(rapport["nourriture_distribuee"])
	assert_eq(_case(C, C).maison.niveau, "tente")


# ─── douze mois sur une petite ville ───

func test_a_bien_paye_ses_six_batiments_au_depart() -> void:
	_petite_ville()

	# 5 + 10 + 60 + 180 + 150 + 220 = 625
	assert_eq(ville.tresor, 1500 - 625)
	assert_eq(ReglesMaisons.population(ville), 0)


func test_monte_en_tente_au_2e_mois_puis_en_maison_au_4e() -> void:
	_petite_ville()

	_passer_des_mois(2)
	assert_eq(_case(C, C).maison.niveau, "tente")
	assert_eq(ReglesMaisons.population(ville), 5)

	_passer_des_mois(2)
	assert_eq(_case(C, C).maison.niveau, "maison")
	assert_eq(ReglesMaisons.population(ville), 12)


func test_arrive_a_l_an_2_mois_1_avec_les_bons_compteurs() -> void:
	_petite_ville()

	_passer_des_mois(12)

	assert_eq(_date(), [2, 1])
	assert_eq(ReglesMaisons.population(ville), 12)
	# 8 mois d'impôts à 12 habitants, 2 mois à 5 : 875 + 96 + 10,
	# moins 12 mois d'entretien (puits 1 + marché 2 + ferme 2 + grenier 3 = 8)
	assert_eq(ville.tresor, 981 - 12 * 8)
	# 12 × 15 produits, moins ce qui a été mangé
	assert_eq(ville.ble, 162)


func test_ne_perd_rien_le_grenier_n_est_jamais_plein_en_12_mois() -> void:
	_petite_ville()
	var perdu := 0

	for i in 12:
		perdu += int(_mois()["ble_perdu"])

	assert_eq(perdu, 0)


# ─── compter les bâtiments ───

func test_compte_ce_qui_est_pose_et_rien_d_autre() -> void:
	assert_eq(ReglesVille.compter_batiments(ville, "ferme"), 0)

	_construire("ferme", C, C)
	_construire("ferme", C + 1, C)
	_construire("grenier", C + 2, C)

	assert_eq(ReglesVille.compter_batiments(ville, "ferme"), 2)
	assert_eq(ReglesVille.compter_batiments(ville, "grenier"), 1)

	ReglesVille.demolir(ville, C, C)

	assert_eq(ReglesVille.compter_batiments(ville, "ferme"), 1)


# ─── cohérence du rapport du mois ───

func test_l_impot_et_la_consommation_comptent_les_memes_habitants() -> void:
	_construire("parcelle", C, C)
	_case(C, C).maison.niveau = "villa"
	_construire("parcelle", C + 2, C)
	_case(C + 2, C).maison.niveau = "tente"
	ville.ble = 100

	var rapport := _mois()

	assert_eq(rapport["population"], 30)
	assert_eq(rapport["impots"], 30)
	assert_eq(rapport["ble_consomme"], ReglesTemps.consommation_pour(30))
	assert_eq(rapport["ble_consomme"], 3)


func test_consommation_pour_arrondit_toujours_au_superieur() -> void:
	assert_eq(ReglesTemps.consommation_pour(0), 0)
	assert_eq(ReglesTemps.consommation_pour(1), 1)
	assert_eq(ReglesTemps.consommation_pour(10), 1)
	assert_eq(ReglesTemps.consommation_pour(11), 2)
	assert_eq(ReglesTemps.consommation_pour(120), 12)


func test_le_ble_perdu_plus_le_ble_stocke_font_le_ble_produit() -> void:
	_construire("ferme", C, C)
	_construire("grenier", C + 1, C)
	ville.ble = 395

	var rapport := _mois()

	assert_eq(rapport["ble_stocke"] + rapport["ble_perdu"], rapport["ble_produit"])


# ─── les marchés distribuent juste après la récolte (REGLES.md, section 5) ───

func test_la_recolte_du_mois_suffit_a_nourrir_meme_si_le_grenier_etait_vide() -> void:
	_maison_au_marche()
	_construire("ferme", C + 3, C)
	_construire("grenier", C + 4, C)
	ville.ble = 0

	var rapport := _mois()

	assert_true(rapport["nourriture_distribuee"])
	assert_eq(_case(C, C).maison.niveau, "maison")


func test_le_mois_ou_l_on_mange_la_derniere_unite_la_maison_tient_encore() -> void:
	_maison_au_marche()
	ville.ble = 2 # pile ce que mangent 12 habitants

	var rapport := _mois()

	assert_eq(ville.ble, 0)
	assert_true(rapport["nourriture_distribuee"])
	assert_eq(_case(C, C).maison.niveau, "maison")


func test_grenier_vide_des_la_recolte_pas_de_distribution_la_maison_redescend() -> void:
	_maison_au_marche()
	ville.ble = 0

	var rapport := _mois()

	assert_false(rapport["nourriture_distribuee"])
	assert_eq(_case(C, C).maison.niveau, "tente")
