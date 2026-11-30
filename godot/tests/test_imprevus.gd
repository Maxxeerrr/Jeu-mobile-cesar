extends GutTest
## Tests des imprévus (traduction de src/sim/imprevus.test.ts).

const C := AidesDeTest.CENTRE_ESSAI

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()
	# L'an 2 (le feu n'existe pas en l'an 1), mois 2 : ni tirage de crue (mois 4) ni de récolte (mois 1).
	ville.date = DateJeu.new(2, 2)


## Une ville d'essai avec une rivière verticale en x = 0.
func _ville_avec_riviere() -> Ville:
	var dessin: Array[String] = []
	for i in 12:
		dessin.append("~" + ".".repeat(11))
	var nouvelle := AidesDeTest.ville_d_essai()
	nouvelle.carte = ReglesCarte.creer_carte_depuis_dessin(dessin)
	nouvelle.date = DateJeu.new(2, 2)
	return nouvelle


func _construire(batiment: String, x: int, y: int) -> void:
	ReglesVille.construire(ville, batiment, x, y)


func _case(x: int, y: int) -> Case:
	return ReglesCarte.lire_case(ville.carte, x, y)


func _poser_une_tente(x: int, y: int) -> void:
	_construire("parcelle", x, y)
	_case(x, y).maison.niveau = "tente"


func _imprevus(hasard: Callable) -> Dictionary:
	return ReglesImprevus.subir_les_imprevus(ville, hasard)


# ─── ce qui peut brûler (REGLES.md, 11.1) ───

func test_tout_batiment_et_toute_habitation_occupee_mais_ni_route_ni_parcelle_vide() -> void:
	_construire("route", 0, 0)
	_construire("parcelle", 1, 0)
	_construire("temple", 2, 0)
	_poser_une_tente(3, 0)

	assert_false(ReglesImprevus.peut_bruler(_case(0, 0)))
	assert_false(ReglesImprevus.peut_bruler(_case(1, 0)))
	assert_true(ReglesImprevus.peut_bruler(_case(2, 0)))
	assert_true(ReglesImprevus.peut_bruler(_case(3, 0)))


# ─── risque de feu (REGLES.md, 11.1) ───

func test_1_pourcent_par_mois_loin_de_toute_eau() -> void:
	_construire("temple", C, C)

	assert_eq(ReglesImprevus.chance_de_feu(ville, C, C), 0.01)


func test_divise_par_2_dans_le_rayon_d_un_puits() -> void:
	_construire("temple", C, C)
	_construire("puits", C + 3, C)

	assert_eq(ReglesImprevus.chance_de_feu(ville, C, C), 0.005)


func test_divise_par_2_a_2_cases_de_la_riviere_pas_a_3() -> void:
	ville = _ville_avec_riviere()

	assert_eq(ReglesImprevus.chance_de_feu(ville, 2, 5), 0.005)
	assert_eq(ReglesImprevus.chance_de_feu(ville, 3, 5), 0.01)


func test_le_puits_et_la_riviere_ne_se_cumulent_pas() -> void:
	ville = _ville_avec_riviere()
	_construire("puits", 3, 5)

	assert_eq(ReglesImprevus.chance_de_feu(ville, 2, 5), 0.005)


# ─── incendies ───

func test_un_tirage_reussi_met_le_feu_au_batiment() -> void:
	_construire("temple", C, C)

	var imprevus := _imprevus(Hasard.toujours())

	assert_eq(imprevus["nouveaux_feux"], [Vector2i(C, C)] as Array[Vector2i])
	assert_true(_case(C, C).en_feu)


func test_aucun_feu_ne_demarre_la_premiere_annee() -> void:
	_construire("temple", C, C)
	ville.date = DateJeu.new(1, 6)

	var imprevus := _imprevus(Hasard.toujours())

	assert_eq(imprevus["nouveaux_feux"].size(), 0)
	assert_false(_case(C, C).en_feu)


func test_les_feux_reprennent_des_l_an_2() -> void:
	_construire("temple", C, C)
	ville.date = DateJeu.new(2, 1)

	assert_eq(_imprevus(Hasard.toujours())["nouveaux_feux"].size(), 1)


func test_sans_tirage_reussi_rien_ne_brule() -> void:
	_construire("temple", C, C)

	assert_eq(_imprevus(Hasard.jamais())["nouveaux_feux"].size(), 0)


func test_un_feu_sans_vigiles_detruit_le_batiment_le_mois_suivant() -> void:
	_construire("temple", C, C)
	_case(C, C).en_feu = true

	var imprevus := _imprevus(Hasard.jamais())

	assert_eq_deep(imprevus["batiments_brules"], [{"x": C, "y": C, "batiment": "temple"}])
	assert_eq(_case(C, C).batiment, Case.AUCUN_BATIMENT)
	assert_false(_case(C, C).en_feu)


func test_un_poste_de_vigiles_a_portee_eteint_le_feu() -> void:
	_construire("temple", C, C)
	_construire("vigiles", C + 4, C)
	_case(C, C).en_feu = true

	var imprevus := _imprevus(Hasard.jamais())

	assert_eq(imprevus["feux_eteints"], [Vector2i(C, C)] as Array[Vector2i])
	assert_eq(_case(C, C).batiment, "temple")
	assert_false(_case(C, C).en_feu)


func test_des_vigiles_trop_loin_5_cases_ne_sauvent_rien() -> void:
	_construire("temple", C, C)
	_construire("vigiles", C + 5, C)
	_case(C, C).en_feu = true

	_imprevus(Hasard.jamais())

	assert_eq(_case(C, C).batiment, Case.AUCUN_BATIMENT)


func test_le_feu_peut_gagner_les_4_voisins_du_batiment_brule() -> void:
	_construire("temple", C, C)
	_construire("ecole", C, C - 1) # en haut
	_construire("ecole", C + 1, C) # à droite
	_construire("ecole", C + 1, C + 1) # en diagonale : jamais touché
	_case(C, C).en_feu = true

	# Tirages de propagation : le haut (réussi), puis la droite (raté).
	var imprevus := _imprevus(Hasard.tirages_fixes([0.24, 0.25]))

	assert_eq(imprevus["nouveaux_feux"], [Vector2i(C, C - 1)] as Array[Vector2i])
	assert_true(_case(C, C - 1).en_feu)
	assert_false(_case(C + 1, C).en_feu)
	assert_false(_case(C + 1, C + 1).en_feu)


func test_en_jeu_on_a_un_mois_pour_poser_des_vigiles() -> void:
	_construire("temple", C, C)

	ReglesTemps.passer_un_mois(ville, Hasard.toujours())
	assert_true(_case(C, C).en_feu)

	_construire("vigiles", C + 1, C)
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(rapport["imprevus"]["feux_eteints"], [Vector2i(C, C)] as Array[Vector2i])
	assert_eq(_case(C, C).batiment, "temple")


func test_retour_apres_une_demolition_rend_aussi_le_feu() -> void:
	_construire("temple", C, C)
	_case(C, C).en_feu = true

	ReglesVille.demolir(ville, C, C)
	ReglesVille.annuler_la_derniere_action(ville)

	assert_true(_case(C, C).en_feu)


# ─── crue et fermes au bord de l'eau (REGLES.md, 11.2) ───

func test_une_ferme_qui_touche_l_eau_produit_20_les_autres_15() -> void:
	ville = _ville_avec_riviere()
	_construire("ferme", 1, 5)
	_construire("ferme", 2, 5)

	assert_true(ReglesImprevus.au_bord_de_l_eau(ville, 1, 5))
	assert_eq(ReglesImprevus.production_de_la_ferme(ville, 1, 5), 40)
	assert_eq(ReglesImprevus.production_de_la_ferme(ville, 2, 5), 30)


# ─── malédiction du Passeur (REGLES.md, 11.2, refaite le 2026-11-18) ───

func test_seuls_les_batiments_a_2_cases_de_l_eau_sont_maudissables() -> void:
	ville = _ville_avec_riviere()
	_construire("ferme", 1, 5)    # touche l'eau
	_construire("puits", 2, 7)    # à 2 cases de l'eau
	_construire("temple", 3, 3)   # à 3 cases : trop loin
	_construire("route", 1, 8)    # un chemin : jamais
	_poser_une_tente(2, 9)        # une habitation : jamais

	assert_eq(ReglesImprevus.batiments_maudissables(ville), [Vector2i(1, 5), Vector2i(2, 7)] as Array[Vector2i])

	_case(1, 5).mois_d_inondation = 2
	assert_eq(ReglesImprevus.batiments_maudissables(ville), [Vector2i(2, 7)] as Array[Vector2i], "pas deux fois le même")


func test_le_passeur_maudit_un_seul_batiment_tire_au_sort() -> void:
	ville = _ville_avec_riviere()
	_construire("ferme", 1, 5)
	_construire("ferme", 1, 8)

	# Deux tirages de feu (ratés), puis la malédiction (réussie : 0,07 < 0,2), puis le bâtiment (0,6 : le 2e).
	var imprevus := _imprevus(Hasard.tirages_fixes([0.99, 0.99, 0.07, 0.6]))

	assert_true(imprevus["crue"])
	assert_eq(imprevus["fermes_inondees"], [Vector2i(1, 8)] as Array[Vector2i])
	assert_eq(_case(1, 8).mois_d_inondation, DonneesImprevus.MOIS_D_INONDATION)
	assert_eq(ReglesImprevus.production_de_la_ferme(ville, 1, 8), 0)
	assert_eq(ReglesImprevus.production_de_la_ferme(ville, 1, 5), 40, "l'autre potager n'est pas touché")


func test_le_passeur_vise_d_abord_les_jardins() -> void:
	ville = _ville_avec_riviere()
	_construire("puits", 1, 3)
	_construire("ferme", 1, 5)
	_construire("marche", 2, 7)

	assert_eq(ReglesImprevus.cibles_du_passeur(ville), [Vector2i(1, 5)] as Array[Vector2i], "le potager seul")
	# Même un tirage qui tomberait sur le dernier bâtiment de la liste vise le jardin.
	var imprevus := _imprevus(Hasard.tirages_fixes([0.99, 0.99, 0.99, 0.0, 0.99]))
	assert_eq(imprevus["fermes_inondees"], [Vector2i(1, 5)] as Array[Vector2i])


func test_sans_jardin_pres_du_fleuve_il_vise_les_autres_batiments() -> void:
	ville = _ville_avec_riviere()
	_construire("puits", 1, 3)
	_construire("marche", 2, 7)
	_construire("ferme", 6, 5)   # trop loin du fleuve

	assert_eq(ReglesImprevus.cibles_du_passeur(ville), [Vector2i(1, 3), Vector2i(2, 7)] as Array[Vector2i])
	# Le jardin déjà maudit ne compte plus : les autres redeviennent des cibles.
	_construire("ferme", 1, 5)
	_case(1, 5).mois_d_inondation = 2
	assert_eq(ReglesImprevus.cibles_du_passeur(ville), [Vector2i(1, 3), Vector2i(2, 7)] as Array[Vector2i])


func test_20_pourcent_par_mois_pas_plus() -> void:
	assert_eq(DonneesImprevus.CHANCE_DE_MALEDICTION, 0.2, "comme dans REGLES.md 11.2")
	assert_eq(DonneesImprevus.MOIS_D_INONDATION, 4)
	ville = _ville_avec_riviere()
	_construire("ferme", 1, 5)

	assert_false(_imprevus(Hasard.tirages_fixes([0.99, 0.2]))["crue"], "0,2 n'est pas sous 0,2")


func test_pas_de_malediction_la_premiere_annee() -> void:
	ville = _ville_avec_riviere()
	ville.date = DateJeu.new(1, 6)
	_construire("ferme", 1, 5)

	assert_false(_imprevus(Hasard.toujours())["crue"])


func test_sans_rien_pres_du_fleuve_le_passeur_ne_frappe_pas() -> void:
	ville = _ville_avec_riviere()
	_construire("ferme", 6, 5)

	assert_false(_imprevus(Hasard.tirages_fixes([0.99, 0.0, 0.0]))["crue"])


func test_un_batiment_maudit_est_a_l_arret_et_libere_ses_travailleurs() -> void:
	ville = AidesDeTest.ville_d_essai(AidesDeTest.COTE_ESSAI, true)
	_construire("marche", 4, 4)
	ville.main_d_oeuvre_ignoree = true
	assert_true(ReglesRayons.services_qui_couvrent(ville, 5, 5)["nourriture"], "avant : il nourrit")
	ville.main_d_oeuvre_ignoree = false
	_case(4, 4).mois_d_inondation = 2

	assert_true(_case(4, 4).est_a_l_arret())
	ReglesMainDOeuvre.repartir(ville)
	assert_eq(_case(4, 4).travailleurs_manquants, 0, "il ne demande personne")
	assert_eq(ReglesMainDOeuvre.bilan(ville)["batiments_a_l_arret"], 0, "pas compté comme « il manque des habitants »")
	assert_false(ReglesRayons.services_qui_couvrent(ville, 5, 5)["nourriture"], "il ne sert plus personne")


func test_une_ferme_inondee_ne_produit_rien_pendant_3_mois_puis_repart() -> void:
	ville = _ville_avec_riviere()
	_construire("ferme", 1, 5)
	_construire("grenier", 5, 5)
	ville.ble = 0
	_case(1, 5).mois_d_inondation = 3

	var productions := []
	for i in 4:
		productions.append(ReglesTemps.passer_un_mois(ville, Hasard.jamais())["ble_produit"])

	assert_eq(productions, [0, 0, 0, 40])


# ─── mauvaise récolte (REGLES.md, 11.3) ───

func test_se_tire_au_mois_1_avec_15_pourcent_de_chance() -> void:
	ville.date = DateJeu.new(2, 1)

	assert_true(_imprevus(Hasard.tirages_fixes([0.14]))["mauvaise_recolte_annoncee"])
	assert_true(ville.mauvaise_recolte)


func test_une_bonne_annee_efface_la_mauvaise_recolte_de_l_annee_d_avant() -> void:
	ville.date = DateJeu.new(2, 1)
	ville.mauvaise_recolte = true

	_imprevus(Hasard.tirages_fixes([0.15]))

	assert_false(ville.mauvaise_recolte)


func test_dure_toute_l_annee_pas_de_nouveau_tirage_les_autres_mois() -> void:
	ville.mauvaise_recolte = true

	_imprevus(Hasard.jamais())

	assert_true(ville.mauvaise_recolte)


func test_divise_la_production_par_2_arrondi_vers_le_bas() -> void:
	ville = _ville_avec_riviere()
	_construire("ferme", 1, 5)
	_construire("ferme", 3, 5)
	ville.mauvaise_recolte = true

	assert_eq(ReglesImprevus.production_de_la_ferme(ville, 3, 5), 15)
	assert_eq(ReglesImprevus.production_de_la_ferme(ville, 1, 5), 20)


# ─── épidémie (REGLES.md, 11.4) ───

## Un carré de 3 × 3 tentes : chacune a 8 voisines à 2 cases ou moins.
func _poser_un_quartier(x0: int, y0: int) -> void:
	for y in range(y0, y0 + 3):
		for x in range(x0, x0 + 3):
			_poser_une_tente(x, y)


func test_un_quartier_est_dense_a_partir_de_8_voisines() -> void:
	_poser_un_quartier(0, 0)

	assert_true(ReglesImprevus.est_dans_un_quartier_dense(ville, 0, 0))

	_case(2, 2).maison.niveau = "parcelle"

	assert_false(ReglesImprevus.est_dans_un_quartier_dense(ville, 0, 0))


func test_une_epidemie_vide_l_habitation_et_ses_voisines_sans_hygiene() -> void:
	_poser_un_quartier(0, 0)
	# Une tente à 2 cases du quartier, mais hors du rayon de l'épidémie
	# de la première tente touchée (0, 0) : elle est à 4 cases.
	_poser_une_tente(4, 0)

	# 10 tirages de feu (ratés), puis l'épidémie sur la tente (0, 0).
	var tirages := []
	for i in 10:
		tirages.append(0.99)
	tirages.append(0.01)
	var imprevus := _imprevus(Hasard.tirages_fixes(tirages))

	assert_eq(imprevus["epidemie"].size(), 9)
	assert_eq(_case(4, 0).maison.niveau, "tente")
	assert_eq(ReglesMaisons.population(ville), 5)


func test_l_hygiene_protege_pas_d_epidemie_pres_de_thermes() -> void:
	_poser_un_quartier(0, 0)
	_construire("thermes", 3, 3)

	assert_eq(_imprevus(Hasard.toujours())["epidemie"].size(), 0)


func test_les_habitations_exposees_a_la_contagion_sont_denses_et_sans_hygiene() -> void:
	_poser_un_quartier(0, 0)
	_poser_une_tente(6, 0)

	var exposees := ReglesImprevus.habitations_exposees_a_la_contagion(ville)

	assert_eq(exposees.size(), 9, "les 9 tentes du quartier, pas la tente isolée")
	assert_false(exposees.has(Vector2i(6, 0)))
	assert_eq(ReglesMaisons.population(ville) > 0, true, "rien n'a changé")


func test_des_thermes_a_portee_retirent_le_quartier_des_exposees() -> void:
	_poser_un_quartier(0, 0)
	_construire("thermes", 3, 3)

	assert_eq(ReglesImprevus.habitations_exposees_a_la_contagion(ville).size(), 0)


# ─── effondrement (REGLES.md, 11.5) ───

func test_un_batiment_est_vieux_au_dela_de_60_mois() -> void:
	_construire("temple", C, C)
	var temple := _case(C, C)

	temple.age = 60
	assert_false(ReglesImprevus.est_vieux(temple))

	temple.age = 61
	assert_true(ReglesImprevus.est_vieux(temple))


func test_jeune_et_sans_dette_aucun_risque_vieux_2_pourcent() -> void:
	_construire("temple", C, C)
	var temple := _case(C, C)

	assert_eq(ReglesImprevus.chance_d_effondrement(ville, temple), 0.0)

	temple.age = 61
	assert_eq(ReglesImprevus.chance_d_effondrement(ville, temple), 0.01)


func test_en_dette_2_pourcent_pour_un_jeune_4_pourcent_pour_un_vieux() -> void:
	_construire("temple", C, C)
	var temple := _case(C, C)
	ville.tresor = -1

	assert_eq(ReglesImprevus.chance_d_effondrement(ville, temple), 0.02)

	temple.age = 61
	assert_eq(ReglesImprevus.chance_d_effondrement(ville, temple), 0.02)


func test_les_routes_et_les_habitations_ne_s_effondrent_jamais() -> void:
	_construire("route", 0, 0)
	_poser_une_tente(1, 0)
	ville.tresor = -1
	_case(0, 0).age = 100
	_case(1, 0).age = 100

	assert_eq(ReglesImprevus.chance_d_effondrement(ville, _case(0, 0)), 0.0)
	assert_eq(ReglesImprevus.chance_d_effondrement(ville, _case(1, 0)), 0.0)


func test_un_effondrement_detruit_le_batiment() -> void:
	_construire("temple", C, C)
	_case(C, C).age = 61

	# Le tirage de feu (raté), puis l'effondrement (réussi).
	var imprevus := _imprevus(Hasard.tirages_fixes([0.99, 0.005]))

	assert_eq_deep(imprevus["effondrements"], [{"x": C, "y": C, "batiment": "temple"}])
	assert_eq(_case(C, C).batiment, Case.AUCUN_BATIMENT)


# ─── vieillissement ───

func test_chaque_mois_les_batiments_prennent_1_mois_et_les_inondations_reculent() -> void:
	_construire("ferme", C, C)
	_case(C, C).mois_d_inondation = 2

	ReglesImprevus.vieillir_la_ville(ville)

	assert_eq(_case(C, C).age, 1)
	assert_eq(_case(C, C).mois_d_inondation, 1)


func test_un_batiment_neuf_a_0_mois_et_vieillit_avec_le_temps() -> void:
	_construire("temple", C, C)
	assert_eq(_case(C, C).age, 0)

	for i in 12:
		ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(_case(C, C).age, 12)


func test_reconstruire_remet_l_age_a_0() -> void:
	_construire("temple", C, C)
	_case(C, C).age = 70

	ReglesVille.demolir(ville, C, C)
	_construire("temple", C, C)

	assert_eq(_case(C, C).age, 0)



func test_la_carte_des_cases_pres_de_la_riviere_suit_la_regle_case_par_case() -> void:
	var ville := ReglesVille.creer_ville()
	var carte := ReglesImprevus.cases_pres_de_la_riviere(ville)
	for index in ville.carte.cases.size():
		var x := index % ville.carte.largeur
		var y := index / ville.carte.largeur
		assert_eq(carte[index] == 1, ReglesImprevus.pres_de_la_riviere(ville, x, y), "case %d, %d" % [x, y])
