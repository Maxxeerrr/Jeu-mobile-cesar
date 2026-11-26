extends GutTest
## Tests de la main-d'œuvre (REGLES.md, section 12.2).
##
## Ici, la ville d'essai applique la main-d'œuvre (avec_main_d_oeuvre = true).
## Les habitants sont des villas posées sur la rangée du haut (25 habitants,
## donc 12 travailleurs chacune, arrondi vers le bas pour toute la ville).

const C := AidesDeTest.CENTRE_ESSAI

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai(AidesDeTest.COTE_ESSAI, true)


func _construire(batiment: String, x: int, y: int) -> void:
	assert_true(ReglesVille.construire(ville, batiment, x, y).ok, "%s en (%d, %d)" % [batiment, x, y])


func _case(x: int, y: int) -> Case:
	return ReglesCarte.lire_case(ville.carte, x, y)


## Des habitants : `nombre` habitations du niveau voulu, en haut de la carte.
func _poser_des_habitants(nombre: int, niveau: String = "villa") -> void:
	var x := 0
	for i in nombre:
		while _case(x, 0).batiment != Case.AUCUN_BATIMENT:
			x += 1
		_construire("parcelle", x, 0)
		_case(x, 0).maison.niveau = niveau


func _repartir() -> Dictionary:
	return ReglesMainDOeuvre.repartir(ville)


# ─── combien de travailleurs ───

func test_la_moitie_des_habitants_travaille_arrondi_vers_le_bas() -> void:
	_poser_des_habitants(1) # 25 habitants

	assert_eq(ReglesMainDOeuvre.travailleurs_disponibles(ville), 12)

	_poser_des_habitants(1) # 50 habitants en tout
	assert_eq(ReglesMainDOeuvre.travailleurs_disponibles(ville), 25)


func test_les_besoins_sont_ceux_de_regles() -> void:
	var besoins := {}
	for id in DonneesBatiments.IDENTIFIANTS_BATIMENTS:
		besoins[id] = DonneesBatiments.BATIMENTS[id]["travailleurs"]

	assert_eq_deep(besoins, {
		"route": 0, "parcelle": 0, "puits": 0, "bassin": 0, "petitAutel": 0,
		"ferme": 6, "grenier": 3, "marche": 4, "fontaine": 2, "thermes": 6, "bains": 10,
		"temple": 4, "grandTemple": 10, "ecole": 5, "forum": 12, "theatre": 6, "odeon": 3,
		"arene": 12, "vigiles": 4,
	})


func test_part_des_habitants_qui_travaillent() -> void:
	assert_eq(DonneesEconomie.PART_DES_HABITANTS_QUI_TRAVAILLENT, 0.5)


# ─── qui est à l'arrêt ───

func test_sans_habitants_tout_ce_qui_demande_des_travailleurs_est_a_l_arret() -> void:
	_construire("ferme", C, C)
	_construire("puits", C + 1, C)

	_repartir()

	assert_true(_case(C, C).est_a_l_arret())
	assert_eq(_case(C, C).travailleurs_manquants, 6)
	# Le puits n'a besoin de personne.
	assert_false(_case(C + 1, C).est_a_l_arret())


func test_avec_assez_de_travailleurs_rien_n_est_a_l_arret() -> void:
	_poser_des_habitants(1) # 12 travailleurs
	_construire("ferme", C, C)
	_construire("marche", C + 1, C)

	var bilan := _repartir()

	assert_false(_case(C, C).est_a_l_arret())
	assert_false(_case(C + 1, C).est_a_l_arret())
	assert_eq(bilan["disponibles"], 12)
	assert_eq(bilan["utilises"], 10)
	assert_eq(bilan["batiments_a_l_arret"], 0)


func test_les_vivres_passent_avant_la_culture_meme_plus_loin_sur_la_carte() -> void:
	_poser_des_habitants(1) # 12 travailleurs
	_construire("theatre", C, C) # 6, culture, plus haut sur la carte
	_construire("ferme", C, C + 3) # 6, vivres
	_construire("grenier", C + 1, C + 3) # 3, vivres

	_repartir()

	assert_false(_case(C, C + 3).est_a_l_arret(), "la ferme d'abord")
	assert_false(_case(C + 1, C + 3).est_a_l_arret(), "puis le grenier")
	assert_true(_case(C, C).est_a_l_arret(), "le théâtre n'a plus que 3 travailleurs")
	assert_eq(_case(C, C).travailleurs_manquants, 3)


func test_l_ordre_eau_securite_hygiene_culture() -> void:
	_poser_des_habitants(1) # 12 travailleurs
	_construire("temple", C, C) # 4, culture
	_construire("thermes", C + 1, C) # 6, hygiène
	_construire("vigiles", C + 2, C) # 4, sécurité
	_construire("fontaine", C + 3, C) # 2, eau

	_repartir()

	assert_false(_case(C + 3, C).est_a_l_arret(), "fontaine")
	assert_false(_case(C + 2, C).est_a_l_arret(), "vigiles")
	assert_false(_case(C + 1, C).est_a_l_arret(), "thermes")
	assert_true(_case(C, C).est_a_l_arret(), "temple : il ne reste plus personne")


func test_a_priorite_egale_l_ordre_de_lecture_de_la_carte() -> void:
	_poser_des_habitants(1) # 12 travailleurs
	_construire("ferme", C + 2, C + 2) # plus bas
	_construire("ferme", C + 5, C) # plus haut, à droite
	_construire("ferme", C, C) # le plus haut à gauche

	_repartir()

	assert_false(_case(C, C).est_a_l_arret())
	assert_false(_case(C + 5, C).est_a_l_arret())
	assert_true(_case(C + 2, C + 2).est_a_l_arret())


func test_un_petit_batiment_plus_loin_peut_encore_tourner() -> void:
	_poser_des_habitants(1) # 12 travailleurs
	_construire("ferme", C, C) # 6
	_construire("arene", C + 1, C) # 12 : il n'en reste que 6, à l'arrêt
	_construire("odeon", C + 2, C) # 3 : il reste 6, ça passe

	_repartir()

	assert_false(_case(C, C).est_a_l_arret())
	assert_true(_case(C + 1, C).est_a_l_arret())
	assert_false(_case(C + 2, C).est_a_l_arret())


# ─── ce que fait un bâtiment à l'arrêt ───

func test_une_ferme_a_l_arret_ne_produit_rien() -> void:
	_construire("ferme", C, C)
	_construire("grenier", C + 1, C)
	ville.ble = 0

	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(rapport["ble_produit"], 0)


func test_une_ferme_avec_ses_travailleurs_produit() -> void:
	_poser_des_habitants(1)
	_construire("ferme", C, C)
	_construire("grenier", C + 1, C)
	ville.ble = 0

	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(rapport["ble_produit"], DonneesEconomie.PRODUCTION_DUNE_FERME)


func test_un_grenier_a_l_arret_ne_recoit_pas_la_recolte_mais_garde_son_ble() -> void:
	_poser_des_habitants(1, "tente") # 5 habitants : 2 travailleurs, pas assez pour la ferme
	_construire("grenier", C, C)
	ville.ble = 50

	_repartir()
	assert_true(_case(C, C).est_a_l_arret())
	assert_eq(ReglesVille.capacite_de_reception(ville), 0)
	# Le blé déjà stocké reste là.
	assert_eq(ville.ble, 50)
	assert_eq(ReglesVille.capacite_de_stockage(ville), DonneesEconomie.CAPACITE_DUN_GRENIER)


func test_la_recolte_est_perdue_si_aucun_grenier_ne_tourne() -> void:
	# 6 travailleurs : la ferme les prend tous (elle passe avant le grenier
	# dans l'ordre de lecture), le grenier s'arrête.
	_poser_des_habitants(1, "maison") # 12 habitants : 6 travailleurs
	_construire("ferme", C, C)
	_construire("grenier", C + 1, C)
	ville.ble = 0

	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(rapport["ble_produit"], DonneesEconomie.PRODUCTION_DUNE_FERME)
	assert_eq(rapport["ble_stocke"], 0)
	assert_eq(rapport["ble_perdu"], DonneesEconomie.PRODUCTION_DUNE_FERME)


func test_un_service_a_l_arret_ne_couvre_personne() -> void:
	_construire("fontaine", C, C)

	assert_true(ReglesRayons.est_couvert_par(ville, "eau", C, C))

	_repartir()

	assert_false(ReglesRayons.est_couvert_par(ville, "eau", C, C))


func test_des_vigiles_a_l_arret_n_eteignent_pas_les_feux() -> void:
	_construire("temple", C, C)
	_construire("vigiles", C + 1, C)
	_repartir()
	_case(C, C).en_feu = true

	assert_false(ReglesImprevus.protege_par_les_vigiles(ville, C, C))


func test_l_entretien_reste_du_a_l_arret() -> void:
	_construire("arene", C, C)
	ville.tresor = 100

	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_true(_case(C, C).est_a_l_arret())
	assert_eq(rapport["entretien"], DonneesBatiments.BATIMENTS["arene"]["entretien"])


func test_le_rapport_du_mois_donne_le_bilan_du_travail() -> void:
	_poser_des_habitants(1)
	_construire("ferme", C, C)
	_construire("arene", C + 1, C)

	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(rapport["travail"]["disponibles"], 12)
	assert_eq(rapport["travail"]["utilises"], 6)
	assert_eq(rapport["travail"]["batiments_a_l_arret"], 1)


func test_la_fiche_d_une_habitation_dit_qu_un_service_manque_de_travailleurs() -> void:
	# Une tente (5 habitants, 2 travailleurs) : le puits n'a besoin de
	# personne, le marché en voudrait 4.
	_construire("parcelle", C, C)
	_construire("route", C, C - 1)
	_case(C, C).maison.niveau = "tente"
	_construire("puits", C + 1, C)
	_construire("marche", C + 2, C)
	_repartir()

	var besoins: Array = ReglesMaisons.diagnostic_de_la_maison(ville, C, C)["besoins"]

	assert_eq(besoins[0]["service"], "eau")
	assert_true(besoins[0]["couvert"])
	assert_eq(besoins[1]["service"], "nourriture")
	assert_false(besoins[1]["couvert"])
	assert_true(besoins[1]["arrete_faute_de_travailleurs"])
	assert_false(besoins[1]["arrete_par_le_grenier"])


func test_demolir_puis_defaire_ne_garde_pas_un_vieil_arret() -> void:
	_construire("ferme", C, C)
	_repartir()
	assert_true(_case(C, C).est_a_l_arret())

	ReglesVille.demolir(ville, C, C)
	assert_false(_case(C, C).est_a_l_arret(), "une case vide n'est pas à l'arrêt")


# ─── Session « jouable » (TODO.md, point 12) : quel bâtiment mettre en pause ? ───

func test_un_bâtiment_en_double_est_conseille_pour_la_pause() -> void:
	var ville := AidesDeTest.ville_d_essai()
	var c := AidesDeTest.CENTRE_ESSAI
	ReglesVille.construire(ville, "route", c, c)
	ReglesVille.construire(ville, "parcelle", c, c + 1)
	ReglesCarte.lire_case(ville.carte, c, c + 1).maison.niveau = "tente"
	# Deux fontaines couvrent la même habitation : l'une des deux suffit.
	ReglesVille.construire(ville, "fontaine", c + 2, c + 1)
	ReglesVille.construire(ville, "fontaine", c - 2, c + 1)
	assert_eq(ReglesMainDOeuvre.batiment_a_mettre_en_pause(ville), Vector2i(c - 2, c + 1), "la première dans l'ordre de lecture")


func test_un_bâtiment_seul_a_servir_n_est_pas_conseille() -> void:
	var ville := AidesDeTest.ville_d_essai()
	var c := AidesDeTest.CENTRE_ESSAI
	ReglesVille.construire(ville, "route", c, c)
	ReglesVille.construire(ville, "parcelle", c, c + 1)
	ReglesCarte.lire_case(ville.carte, c, c + 1).maison.niveau = "tente"
	ReglesVille.construire(ville, "fontaine", c + 2, c + 1)
	assert_eq(ReglesMainDOeuvre.batiment_a_mettre_en_pause(ville), Vector2i(-1, -1))
