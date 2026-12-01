extends GutTest
## Tests de la famine, du mécontentement et de la révolte
## (traduction de src/sim/mecontentement.test.ts).

const C := AidesDeTest.CENTRE_ESSAI
const CALME := {"famine": false, "tribut_impaye": false}

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()


func _construire(batiment: String, x: int, y: int) -> void:
	ReglesVille.construire(ville, batiment, x, y)


func _case(x: int, y: int) -> Case:
	return ReglesCarte.lire_case(ville.carte, x, y)


func _mois() -> Dictionary:
	return ReglesTemps.passer_un_mois(ville, Hasard.jamais())


## Pose une rangée de tentes déjà occupées, sur la ligne y.
func _poser_des_tentes(nombre: int, y: int = C) -> void:
	for i in nombre:
		_construire("parcelle", i, y)
		_case(i, y).maison.niveau = "tente"


func _variation(causes: Dictionary = CALME) -> int:
	return ReglesMecontentement.variation_du_mecontentement(ville, causes)


# ─── famine (REGLES.md, 10.5) ───

func test_les_3_premiers_mois_de_famine_n_abandonnent_rien() -> void:
	_poser_des_tentes(5)

	assert_eq(ReglesMecontentement.compter_la_famine(ville, true), 0)
	assert_eq(ReglesMecontentement.compter_la_famine(ville, true), 0)
	assert_eq(ReglesMecontentement.compter_la_famine(ville, true), 0)
	assert_eq(ville.mois_de_famine, 3)


func test_au_4e_mois_10_pourcent_des_habitations_sont_abandonnees_arrondi_vers_le_haut() -> void:
	_poser_des_tentes(15)
	ville.mois_de_famine = 3

	assert_eq(ReglesMecontentement.compter_la_famine(ville, true), 2)
	assert_eq(ReglesMaisons.population(ville), 13 * 5)
	# Ordre de lecture : les deux premières de la rangée.
	assert_eq(_case(0, C).maison.niveau, "parcelle")
	assert_eq(_case(1, C).maison.niveau, "parcelle")
	assert_eq(_case(2, C).maison.niveau, "tente")


func test_au_moins_une_habitation_meme_dans_une_toute_petite_ville() -> void:
	_poser_des_tentes(3)
	ville.mois_de_famine = 3

	assert_eq(ReglesMecontentement.compter_la_famine(ville, true), 1)


func test_chaque_mois_de_famine_suivant_continue_d_abandonner() -> void:
	_poser_des_tentes(10)
	ville.mois_de_famine = 3

	ReglesMecontentement.compter_la_famine(ville, true)
	ReglesMecontentement.compter_la_famine(ville, true)

	assert_eq(ReglesMaisons.population(ville), 8 * 5)


func test_un_mois_sans_manque_remet_le_compteur_a_zero() -> void:
	ville.mois_de_famine = 5

	ReglesMecontentement.compter_la_famine(ville, false)

	assert_eq(ville.mois_de_famine, 0)


func test_en_jeu_4_mois_sans_ble_font_abandonner_une_habitation() -> void:
	_poser_des_tentes(3)
	# Une route au-dessus, sinon les tentes se vident dès le premier mois.
	for x in 3:
		_construire("route", x, C - 1)
	ville.ble = 0

	for i in 3:
		assert_eq(_mois()["habitations_abandonnees"], 0)

	var rapport := _mois()

	assert_true(rapport["famine"])
	assert_eq(rapport["habitations_abandonnees"], 1)


# ─── mécontentement (REGLES.md, 10.6) ───

func test_part_de_0() -> void:
	assert_eq(ville.mecontentement, 0)


func test_se_calme_de_3_par_mois_sans_cause_sans_descendre_sous_0() -> void:
	ville.mecontentement = 10

	assert_eq(_variation(), -3)

	ville.mecontentement = 1
	ReglesMecontentement.mettre_a_jour_le_mecontentement(ville, CALME)

	assert_eq(ville.mecontentement, 0)


func test_famine_plus_10() -> void:
	assert_eq(_variation({"famine": true, "tribut_impaye": false}), 10)


func test_taux_haut_plus_5_taux_bas_moins_5_en_plus_du_calme() -> void:
	ville.taux_d_impot = "haut"
	assert_eq(_variation(), 5)

	ville.taux_d_impot = "bas"
	assert_eq(_variation(), -5 - 3)


func test_tresor_negatif_plus_5() -> void:
	ville.tresor = -1

	assert_eq(_variation(), 5)


func test_tribut_impaye_plus_20() -> void:
	assert_eq(_variation({"famine": false, "tribut_impaye": true}), 20)


func test_habitations_sans_eau_plus_1_chacune_au_plus_10() -> void:
	_poser_des_tentes(4)
	assert_eq(ReglesMecontentement.habitations_sans_eau(ville), 4)
	assert_eq(_variation(), 4)

	_poser_des_tentes(15, C + 5)
	assert_eq(_variation(), 10)


func test_une_parcelle_vide_ne_compte_pas_une_habitation_pres_d_un_puits_non_plus() -> void:
	_construire("parcelle", C, C)
	_poser_des_tentes(1, C + 5)
	_construire("puits", 1, C + 5)

	assert_eq(ReglesMecontentement.habitations_sans_eau(ville), 0)


func test_les_causes_s_additionnent() -> void:
	ville.tresor = -10
	ville.taux_d_impot = "haut"

	assert_eq(_variation({"famine": true, "tribut_impaye": true}), 10 + 5 + 5 + 20)


func test_ne_depasse_jamais_100() -> void:
	ville.mecontentement = 95

	ReglesMecontentement.mettre_a_jour_le_mecontentement(ville, {"famine": true, "tribut_impaye": false})

	assert_eq(ville.mecontentement, 100)


# ─── révolte (REGLES.md, 10.7) ───

func test_a_partir_de_80_l_impot_est_refuse_mais_l_entretien_reste_du() -> void:
	_poser_des_tentes(2)
	_construire("puits", 0, C + 1)
	ville.mecontentement = 80
	ville.tresor = 100

	assert_true(ReglesMecontentement.refus_de_l_impot(ville))

	var rapport := _mois()

	assert_true(rapport["impot_refuse"])
	assert_eq(rapport["impots"], 0)
	assert_eq(ville.tresor, 99)


func test_a_79_l_impot_rentre_encore() -> void:
	ville.mecontentement = 79

	assert_false(ReglesMecontentement.refus_de_l_impot(ville))


func _noms(cibles: Array) -> Array:
	return cibles.map(func(cible: Dictionary) -> String: return cible["batiment"])


func test_l_emeute_vise_les_2_batiments_les_plus_chers_hors_routes_et_habitations() -> void:
	_construire("route", 0, 0)
	_poser_des_tentes(1, 1)
	_construire("puits", 2, 0)
	_construire("arene", 3, 0)
	_construire("temple", 4, 0)
	_construire("grandTemple", 5, 0)

	assert_eq(_noms(ReglesMecontentement.cibles_de_l_emeute(ville)), ["arene", "grandTemple"])


func test_a_prix_egal_le_premier_dans_l_ordre_de_lecture() -> void:
	_construire("temple", 5, 5)
	_construire("temple", 1, 2)
	_construire("temple", 3, 2)

	var positions := ReglesMecontentement.cibles_de_l_emeute(ville).map(
		func(cible: Dictionary) -> Array: return [cible["x"], cible["y"]]
	)
	assert_eq(positions, [[1, 2], [3, 2]])


func test_a_100_les_batiments_sont_rases_et_la_jauge_retombe_a_60() -> void:
	_construire("arene", 3, 0)
	_construire("temple", 4, 0)
	_construire("puits", 5, 0)
	ville.mecontentement = 100

	var detruits := ReglesMecontentement.declencher_l_emeute(ville)

	assert_eq(detruits.size(), 2)
	assert_eq(_case(3, 0).batiment, Case.AUCUN_BATIMENT)
	assert_eq(_case(4, 0).batiment, Case.AUCUN_BATIMENT)
	assert_eq(_case(5, 0).batiment, "puits")
	assert_eq(ville.mecontentement, 60)


func test_sous_100_aucune_emeute() -> void:
	_construire("arene", 3, 0)
	ville.mecontentement = 99

	assert_eq(ReglesMecontentement.declencher_l_emeute(ville).size(), 0)
	assert_eq(_case(3, 0).batiment, "arene")


func test_un_batiment_rase_ne_peut_pas_etre_defait_pour_recuperer_son_prix() -> void:
	_construire("arene", 3, 0)
	var tresor := ville.tresor
	ville.mecontentement = 100

	ReglesMecontentement.declencher_l_emeute(ville)

	assert_false(ReglesVille.annuler_la_derniere_action(ville))
	assert_eq(ville.tresor, tresor)


func test_raser_un_grenier_detruit_le_ble_qu_il_gardait() -> void:
	_construire("grenier", 0, 0)
	ville.ble = 300
	ville.mecontentement = 100

	ReglesMecontentement.declencher_l_emeute(ville)

	assert_eq(ville.ble, 0)


func test_en_jeu_la_jauge_monte_jusqu_a_l_emeute() -> void:
	_construire("arene", 3, 0)
	ville.mecontentement = 95
	ville.taux_d_impot = "haut"

	var rapport := _mois()

	assert_eq(_noms(rapport["emeute"]), ["arene"])
	assert_eq(rapport["mecontentement"], 60)


# ─── dette et défaite (REGLES.md, 10.2) ───

func test_6_mois_d_affilee_sous_zero_defaite() -> void:
	_construire("arene", 3, 0)
	ville.tresor = 0

	for i in 5:
		assert_false(_mois()["defaite"])

	var rapport := _mois()

	assert_eq(rapport["mois_de_dette"], 6)
	assert_true(rapport["defaite"])
	assert_true(ReglesTemps.est_vaincue_par_la_dette(ville))


func test_le_compteur_repart_a_zero_des_que_le_tresor_redevient_positif_ou_nul() -> void:
	_construire("arene", 3, 0)
	ville.tresor = 0

	_mois()
	_mois()
	assert_eq(ville.mois_de_dette, 2)

	ville.tresor = 20
	_mois()

	assert_eq(ville.tresor, 10)
	assert_eq(ville.mois_de_dette, 0)


# ─── session « jouable » : la colère de l'eau suit la part des habitations sans eau (REGLES.md, 21.2) ───

func test_dans_une_grande_ville_quelques_maisons_sans_eau_ne_font_pas_le_maximum() -> void:
	var grande := AidesDeTest.ville_d_essai(48)
	var occupees := 0
	# 6 rangées de 16 tentes, avec des puits : 96 habitations, dont 3 sans eau.
	for y in [2, 3, 10, 11, 18, 19]:
		for x in 16:
			ReglesVille.construire(grande, "parcelle", x, y)
			ReglesCarte.lire_case(grande.carte, x, y).maison.niveau = "tente"
			occupees += 1
	var sans_eau := ReglesMecontentement.habitations_sans_eau(grande)
	assert_eq(sans_eau, occupees, "sans puits, toutes sont sans eau")
	assert_eq(ReglesMecontentement.colere_du_manque_d_eau(grande), DonneesEconomie.MECONTENTEMENT_SANS_EAU_AU_PLUS)
	# Le même calcul avec 3 maisons sans eau sur 96 : 3,1 % → 2 tranches de 2 %.
	assert_eq(ReglesMecontentement.colere_du_manque_d_eau(grande, {}, 3), 2)
	# Avec 1 maison sans eau : +1 (jamais plus que 1 par maison).
	assert_eq(ReglesMecontentement.colere_du_manque_d_eau(grande, {}, 1), 1)


func test_dans_une_petite_ville_la_regle_d_avant_ne_change_pas() -> void:
	_poser_des_tentes(4)
	assert_eq(ReglesMecontentement.colere_du_manque_d_eau(ville), 4)


## 2026-12-01 (décision de Max) : une révolte détruit 3 % des bâtiments de la ville (routes exceptées, maisons
## comprises), arrondi au-dessus, et au moins 2.
func test_la_revolte_detruit_3_pourcent_des_batiments_et_au_moins_2() -> void:
	assert_eq(DonneesEconomie.PART_DETRUITE_PAR_EMEUTE, 0.03)
	assert_eq(ReglesMecontentement.batiments_detruits_par_l_emeute(ville), 2, "une ville vide : au moins 2")
	var libres := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true)
	for i in 101:
		ReglesCarte.lire_case(ville.carte, libres[i].x, libres[i].y).batiment = "temple"
	for i in range(101, 131):
		ReglesCarte.lire_case(ville.carte, libres[i].x, libres[i].y).batiment = DonneesBatiments.BATIMENT_ROUTE
	assert_eq(ReglesMecontentement.batiments_detruits_par_l_emeute(ville), 4, "101 bâtiments (routes exceptées) : 3,03 → 4")
	assert_eq(ReglesMecontentement.cibles_de_l_emeute(ville).size(), 4)
