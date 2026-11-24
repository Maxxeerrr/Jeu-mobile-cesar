extends GutTest
## Tests de l'évolution des habitations (traduction de src/sim/maisons.test.ts).

const C := AidesDeTest.CENTRE_ESSAI
const MOIS := DonneesMaisons.MOIS_POUR_MONTER_DUN_NIVEAU

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()


func _construire(batiment: String, x: int, y: int) -> void:
	ReglesVille.construire(ville, batiment, x, y)


func _demolir(x: int, y: int) -> void:
	ReglesVille.demolir(ville, x, y)


## Le niveau de l'habitation posée en (x, y).
func _niveau(x: int, y: int) -> String:
	return ReglesCarte.lire_case(ville.carte, x, y).maison.niveau


## Fait passer plusieurs mois d'évolution d'affilée.
func _passer_des_mois(nombre: int) -> void:
	for i in nombre:
		ReglesMaisons.faire_evoluer_les_maisons(ville)


## Pose tout ce qu'il faut pour qu'une habitation en (C, C) puisse devenir villa.
func _poser_tous_les_services() -> void:
	_construire("route", C, C - 1)
	_construire("puits", C + 1, C)
	_construire("marche", C + 2, C)
	_construire("temple", C + 3, C)
	_construire("theatre", C + 4, C)


## Tout ce qu'il faut pour un palais, serré autour de (C, C).
func _poser_tout_pour_un_palais() -> void:
	_poser_tous_les_services()
	_construire("thermes", C - 1, C)
	_construire("ecole", C - 2, C)


func _diagnostic(x: int = C, y: int = C) -> Variant:
	return ReglesMaisons.diagnostic_de_la_maison(ville, x, y)


# ─── un chemin assez proche (3 cases, carré autour) ───

func test_compte_les_quatre_cotes() -> void:
	for d in [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]:
		ville = AidesDeTest.ville_d_essai()
		_construire("route", C + d.x, C + d.y)

		assert_true(ReglesMaisons.touche_une_route(ville, C, C))


func test_compte_une_route_posee_en_diagonale() -> void:
	_construire("route", C + 1, C + 1)

	assert_true(ReglesMaisons.touche_une_route(ville, C, C))


func test_compte_une_route_a_trois_cases() -> void:
	var portee := DonneesMaisons.DISTANCE_MAX_AU_CHEMIN
	for d in [Vector2i(portee, 0), Vector2i(0, -portee), Vector2i(-portee, portee), Vector2i(portee, -portee)]:
		ville = AidesDeTest.ville_d_essai()
		_construire("route", C + d.x, C + d.y)

		assert_true(ReglesMaisons.touche_une_route(ville, C, C), "chemin en %s" % d)


func test_ne_compte_pas_une_route_a_quatre_cases() -> void:
	var loin := DonneesMaisons.DISTANCE_MAX_AU_CHEMIN + 1
	for d in [Vector2i(loin, 0), Vector2i(0, loin), Vector2i(loin, loin), Vector2i(-loin, 1)]:
		ville = AidesDeTest.ville_d_essai()
		_construire("route", C + d.x, C + d.y)

		assert_false(ReglesMaisons.touche_une_route(ville, C, C), "chemin en %s" % d)


func test_une_habitation_au_bord_de_la_carte_ne_plante_pas() -> void:
	_construire("route", 1, 0)

	assert_true(ReglesMaisons.touche_une_route(ville, 0, 0))


func test_ne_confond_pas_la_route_avec_un_autre_batiment() -> void:
	_construire("temple", C, C - 1)

	assert_false(ReglesMaisons.touche_une_route(ville, C, C))


# ─── niveau atteignable ───

func test_reste_une_parcelle_sans_route() -> void:
	assert_eq(ReglesMaisons.niveau_atteignable(ville, C, C), "parcelle")


func test_atteint_la_tente_avec_une_route_seule() -> void:
	_construire("route", C, C - 1)

	assert_eq(ReglesMaisons.niveau_atteignable(ville, C, C), "tente")


func test_atteint_la_maison_avec_route_eau_nourriture() -> void:
	_construire("route", C, C - 1)
	_construire("puits", C + 1, C)
	_construire("marche", C + 2, C)

	assert_eq(ReglesMaisons.niveau_atteignable(ville, C, C), "maison")


func test_atteint_la_villa_avec_les_quatre_services() -> void:
	_poser_tous_les_services()

	assert_eq(ReglesMaisons.niveau_atteignable(ville, C, C), "villa")


func test_retombe_a_la_tente_si_la_nourriture_manque() -> void:
	_poser_tous_les_services()
	_demolir(C + 2, C)

	assert_eq(ReglesMaisons.niveau_atteignable(ville, C, C), "tente")


func test_retombe_a_la_parcelle_sans_route_meme_avec_tous_les_services() -> void:
	_poser_tous_les_services()
	_demolir(C, C - 1)

	assert_eq(ReglesMaisons.niveau_atteignable(ville, C, C), "parcelle")


# ─── montée d'un niveau ───

func test_commence_en_parcelle_sans_habitant() -> void:
	_construire("parcelle", C, C)

	assert_eq(_niveau(C, C), "parcelle")
	assert_eq(ReglesMaisons.population(ville), 0)


func test_met_le_delai_a_devenir_une_tente() -> void:
	_construire("parcelle", C, C)
	_construire("route", C, C - 1)

	_passer_des_mois(MOIS - 1)
	assert_eq(_niveau(C, C), "parcelle")

	_passer_des_mois(1)
	assert_eq(_niveau(C, C), "tente")


func test_ne_monte_que_d_un_seul_niveau_a_la_fois() -> void:
	_construire("parcelle", C, C)
	_poser_tous_les_services()

	_passer_des_mois(MOIS)
	assert_eq(_niveau(C, C), "tente")

	_passer_des_mois(MOIS)
	assert_eq(_niveau(C, C), "maison")

	_passer_des_mois(MOIS)
	assert_eq(_niveau(C, C), "villa")


func test_ne_monte_plus_une_fois_au_sommet() -> void:
	_construire("parcelle", C, C)
	_poser_tous_les_services()
	_passer_des_mois(20)

	assert_eq(_niveau(C, C), "villa")


func test_remet_le_compteur_a_zero_si_les_conditions_sont_perdues_en_route() -> void:
	_construire("parcelle", C, C)
	_construire("route", C, C - 1)
	_passer_des_mois(MOIS - 1)

	_demolir(C, C - 1)
	_passer_des_mois(1)
	assert_eq(_niveau(C, C), "parcelle")

	# On remet la route : il faut de nouveau attendre le délai complet.
	_construire("route", C, C - 1)
	_passer_des_mois(MOIS - 1)
	assert_eq(_niveau(C, C), "parcelle")

	_passer_des_mois(1)
	assert_eq(_niveau(C, C), "tente")


# ─── descente ───

func _partir_d_une_villa() -> void:
	_construire("parcelle", C, C)
	_poser_tous_les_services()
	_passer_des_mois(3 * MOIS)


func test_part_bien_d_une_villa() -> void:
	_partir_d_une_villa()

	assert_eq(_niveau(C, C), "villa")


func test_descend_des_le_mois_suivant_sans_sursis() -> void:
	_partir_d_une_villa()
	_demolir(C + 3, C) # le temple

	_passer_des_mois(1)

	assert_eq(_niveau(C, C), "maison")


func test_descend_d_un_niveau_par_mois_si_tout_disparait() -> void:
	# Session J3 (REGLES.md, section 4) : avant, la villa tombait en tente d'un coup.
	_partir_d_une_villa()
	_demolir(C + 1, C) # le puits
	_demolir(C + 2, C) # le marché

	_passer_des_mois(1)
	assert_eq(_niveau(C, C), "maison")

	_passer_des_mois(1)
	assert_eq(_niveau(C, C), "tente")

	_passer_des_mois(1)
	assert_eq(_niveau(C, C), "tente", "elle s'arrête au niveau qu'elle mérite encore")


func test_retombe_en_parcelle_si_la_route_disparait() -> void:
	_partir_d_une_villa()
	_demolir(C, C - 1)

	_passer_des_mois(1)
	assert_eq(_niveau(C, C), "maison")

	_passer_des_mois(2)
	assert_eq(_niveau(C, C), "parcelle")


func test_peut_remonter_ensuite_apres_le_delai() -> void:
	_partir_d_une_villa()
	_demolir(C + 3, C)
	_passer_des_mois(1)
	assert_eq(_niveau(C, C), "maison")

	_construire("temple", C + 3, C)
	_passer_des_mois(MOIS)

	assert_eq(_niveau(C, C), "villa")


# ─── population ───

func test_vaut_zero_sur_une_ville_vide() -> void:
	assert_eq(ReglesMaisons.population(ville), 0)


func test_suit_les_habitants_de_chaque_niveau() -> void:
	assert_eq_deep(DonneesMaisons.HABITANTS_PAR_NIVEAU, {
		"parcelle": 0,
		"tente": 5,
		"maison": 12,
		"villa": 25,
		"domus": 40,
		"palais": 60,
	})


func test_additionne_toutes_les_habitations() -> void:
	_construire("route", C, C - 1)
	_construire("parcelle", C - 1, C - 1)
	_construire("parcelle", C + 1, C - 1)
	_passer_des_mois(MOIS)

	# Deux tentes de 5 habitants.
	assert_eq(ReglesMaisons.population(ville), 10)


func test_compte_une_villa_pour_25() -> void:
	_partir_d_une_villa()

	assert_eq(ReglesMaisons.population(ville), 25)


func test_retombe_quand_une_habitation_est_demolie() -> void:
	_construire("route", C, C - 1)
	_construire("parcelle", C, C)
	_passer_des_mois(MOIS)
	assert_eq(ReglesMaisons.population(ville), 5)

	_demolir(C, C)

	assert_eq(ReglesMaisons.population(ville), 0)
	assert_eq(ReglesMaisons.maisons_de_la_ville(ville).size(), 0)


func test_ne_compte_pas_les_batiments_qui_ne_sont_pas_des_habitations() -> void:
	_construire("temple", C, C)

	assert_eq(ReglesMaisons.maisons_de_la_ville(ville).size(), 0)
	assert_eq(ReglesMaisons.population(ville), 0)


# ─── habitants d'une habitation ───

func test_donne_le_nombre_du_niveau() -> void:
	assert_eq(ReglesMaisons.habitants_de(EtatMaison.new("tente", 0)), 5)
	assert_eq(ReglesMaisons.habitants_de(EtatMaison.new("villa", 0)), 25)


# ─── position des habitations ───

func test_donne_les_bonnes_coordonnees_sans_confondre_x_et_y() -> void:
	_construire("parcelle", 3, 9)

	var maisons := ReglesMaisons.maisons_de_la_ville(ville)
	assert_eq(maisons.size(), 1)
	assert_eq([maisons[0]["x"], maisons[0]["y"]], [3, 9])


# ─── les niveaux ajoutés : domus et palais ───

func test_s_arrete_a_la_villa_sans_thermes() -> void:
	_construire("parcelle", C, C)
	_poser_tous_les_services()

	_passer_des_mois(20)

	assert_eq(_niveau(C, C), "villa")


func test_atteint_la_domus_avec_les_thermes() -> void:
	_construire("parcelle", C, C)
	_poser_tout_pour_un_palais()
	_demolir(C - 2, C) # on retire l'école

	_passer_des_mois(20)

	assert_eq(_niveau(C, C), "domus")


func test_atteint_le_palais_avec_l_ecole_en_plus() -> void:
	_construire("parcelle", C, C)
	_poser_tout_pour_un_palais()

	_passer_des_mois(20)

	assert_eq(_niveau(C, C), "palais")
	assert_eq(ReglesMaisons.population(ville), 60)


func test_monte_un_niveau_a_la_fois_jusqu_en_haut() -> void:
	_construire("parcelle", C, C)
	_poser_tout_pour_un_palais()

	for attendu in ["tente", "maison", "villa", "domus", "palais"]:
		_passer_des_mois(MOIS)
		assert_eq(_niveau(C, C), attendu)


func test_un_palais_prive_de_thermes_retombe_en_villa_pas_en_domus() -> void:
	_construire("parcelle", C, C)
	_poser_tout_pour_un_palais()
	_passer_des_mois(20)
	assert_eq(_niveau(C, C), "palais")

	_demolir(C - 1, C) # les thermes

	_passer_des_mois(1)
	assert_eq(_niveau(C, C), "domus", "un niveau par mois (session J3)")

	# Sans hygiène, ni la domus ni le palais ne tiennent : on s'arrête au plus haut niveau tenable.
	_passer_des_mois(2)
	assert_eq(_niveau(C, C), "villa")


func test_une_fontaine_remplace_le_puits_pour_tenir_le_palais() -> void:
	_construire("parcelle", C, C)
	_poser_tout_pour_un_palais()
	_passer_des_mois(20)

	_demolir(C + 1, C) # le puits
	_construire("fontaine", C + 1, C)

	_passer_des_mois(2)

	assert_eq(_niveau(C, C), "palais")


# ─── diagnostic d'une habitation ───

func test_diagnostic_ne_repond_rien_sur_une_case_sans_habitation() -> void:
	assert_null(_diagnostic())

	_construire("route", C, C)

	assert_null(_diagnostic())


func test_diagnostic_ne_repond_rien_hors_de_la_carte() -> void:
	assert_null(_diagnostic(-1, 0))


func test_une_parcelle_sans_route_a_besoin_d_une_route_pour_devenir_tente() -> void:
	_construire("parcelle", C, C)

	var diagnostic: Dictionary = _diagnostic()

	assert_eq(diagnostic["niveau"], "parcelle")
	assert_eq(diagnostic["niveau_suivant"], "tente")
	assert_true(diagnostic["route_exigee"])
	assert_false(diagnostic["touche_une_route"])
	assert_false(diagnostic["prete_pour_monter"])
	assert_eq(diagnostic["mois_avant_montee"], 0)


func test_compte_les_mois_restants_une_fois_les_conditions_reunies() -> void:
	_construire("parcelle", C, C)
	_construire("route", C, C - 1)

	assert_true(_diagnostic()["prete_pour_monter"])
	assert_eq(_diagnostic()["mois_avant_montee"], MOIS)

	ReglesMaisons.faire_evoluer_les_maisons(ville)

	assert_eq(_diagnostic()["mois_avant_montee"], MOIS - 1)


## Audit (T2) : une habitation prête à monter, dont la patience a déjà atteint (ou dépassé) le délai, annonce « 1 mois »
## (la montée se fait au prochain passage), jamais « 0 » ni un nombre négatif. Sans le « maxi(1, …) » du diagnostic,
## la fiche afficherait « 0 mois » pour une maison qui n'a pas encore monté.
func test_les_mois_restants_ne_tombent_jamais_sous_un_pour_une_maison_prete() -> void:
	_construire("parcelle", C, C)
	_construire("route", C, C - 1)
	var maison := ReglesCarte.lire_case(ville.carte, C, C).maison

	for patience in [MOIS, MOIS + 3]:
		maison.mois_de_patience = patience

		var diagnostic: Dictionary = _diagnostic()

		assert_true(diagnostic["prete_pour_monter"], "patience %d : toujours prête" % patience)
		assert_eq(diagnostic["mois_avant_montee"], 1, "patience %d : un mois, pas zéro ni moins" % patience)


func test_liste_les_services_du_niveau_suivant_presents_ou_manquants() -> void:
	_construire("parcelle", C, C)
	_construire("route", C, C - 1)
	_passer_des_mois(MOIS)
	_construire("puits", C + 1, C)

	var diagnostic: Dictionary = _diagnostic()

	assert_eq(diagnostic["niveau"], "tente")
	assert_eq(diagnostic["niveau_suivant"], "maison")
	assert_eq_deep(diagnostic["besoins"], [
		{"service": "eau", "couvert": true, "arrete_par_le_grenier": false, "arrete_faute_de_travailleurs": false},
		{"service": "nourriture", "couvert": false, "arrete_par_le_grenier": false, "arrete_faute_de_travailleurs": false},
	])
	assert_false(diagnostic["prete_pour_monter"])


func test_distingue_pas_de_marche_de_marche_arrete_par_un_grenier_vide() -> void:
	_construire("parcelle", C, C)
	_construire("route", C, C - 1)
	_passer_des_mois(MOIS)
	_construire("marche", C + 2, C)

	assert_eq_deep(_diagnostic()["besoins"][1], {
		"service": "nourriture",
		"couvert": true,
		"arrete_par_le_grenier": false,
		"arrete_faute_de_travailleurs": false,
	})

	ville.ble = 0

	assert_eq_deep(_diagnostic()["besoins"][1], {
		"service": "nourriture",
		"couvert": false,
		"arrete_par_le_grenier": true,
		"arrete_faute_de_travailleurs": false,
	})


func test_annonce_qu_une_habitation_va_redescendre_quand_un_service_disparait() -> void:
	_poser_tous_les_services()
	_construire("parcelle", C, C)
	_passer_des_mois(MOIS * 3)

	assert_eq(_niveau(C, C), "villa")
	assert_false(_diagnostic()["va_redescendre"])

	_demolir(C + 1, C)

	assert_true(_diagnostic()["va_redescendre"])


func test_ne_propose_plus_de_niveau_suivant_au_niveau_maximum() -> void:
	_construire("parcelle", C, C)
	ReglesCarte.lire_case(ville.carte, C, C).maison.niveau = "palais"

	var diagnostic: Dictionary = _diagnostic()

	assert_eq(diagnostic["niveau_suivant"], "")
	assert_eq(diagnostic["besoins"], [])
	assert_false(diagnostic["prete_pour_monter"])


func test_donne_les_habitants_du_niveau_actuel() -> void:
	_construire("parcelle", C, C)
	_construire("route", C, C - 1)
	_passer_des_mois(MOIS)

	assert_eq(_diagnostic()["habitants"], DonneesMaisons.HABITANTS_PAR_NIVEAU["tente"])
