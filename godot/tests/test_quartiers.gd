extends GutTest
## Tests des quartiers illuminés (REGLES.md, 21.5 ; session « jouable »).

const COTE := DonneesQuartiers.COTE


## Une ville de test de 20 × 20 cases (4 × 4 quartiers), tous les bâtiments en marche.
func _ville() -> Ville:
	var ville := AidesDeTest.ville_d_essai(20)
	return ville


## Remplit le quartier (qx, qy) : une rangée d'habitations au niveau donné sur chacune des lignes 0, 1, 3, 4 du
## quartier (20 habitations), un chemin sur la ligne 2.
func _remplir(ville: Ville, qx: int, qy: int, niveau: String) -> void:
	var x0 := qx * COTE
	var y0 := qy * COTE
	for dx in COTE:
		ReglesVille.construire(ville, "route", x0 + dx, y0 + 2)
	for dy in [0, 1, 3, 4]:
		for dx in COTE:
			ReglesVille.construire(ville, "parcelle", x0 + dx, y0 + dy)
			ReglesCarte.lire_case(ville.carte, x0 + dx, y0 + dy).maison.niveau = niveau


## Une couverture où toutes les cases reçoivent les services donnés (pour tester la règle sans poser 6 bâtiments).
func _couverture(ville: Ville, services: Array) -> Dictionary:
	var couverture := {}
	for service in DonneesServices.SERVICES:
		var cases := PackedByteArray()
		cases.resize(ville.carte.cases.size())
		if service in services:
			cases.fill(1)
		couverture[service] = cases
	return couverture


func test_la_carte_est_decoupee_en_carres_sans_les_bords() -> void:
	var ville := AidesDeTest.ville_d_essai(48)
	assert_eq(ReglesQuartiers.quartiers_en_largeur(ville), 9)
	assert_eq(ReglesQuartiers.bilan(ville).size(), 81)
	assert_eq(ReglesQuartiers.quartier_de(ville, 7, 12), Vector2i(1, 2))
	assert_eq(ReglesQuartiers.quartier_de(ville, 46, 0), Vector2i(-1, -1), "le bord de 3 cases n'est pas un quartier")


func test_un_quartier_de_maisons_allumees_est_illumine() -> void:
	var ville := _ville()
	_remplir(ville, 1, 1, "palais")
	var tout := _couverture(ville, DonneesServices.SERVICES)
	var bilan := ReglesQuartiers.bilan(ville, tout)
	var q: Dictionary = bilan[1 * 4 + 1]
	assert_eq(q["habitations"], 20)
	assert_eq(q["allumees"], 20)
	assert_true(q["illumine"])
	assert_eq(ReglesQuartiers.nombre_illumines(ville, tout), 1)


func test_sans_assez_de_services_le_quartier_reste_eteint() -> void:
	var ville := _ville()
	_remplir(ville, 0, 0, "maison")
	var trois := _couverture(ville, ["eau", "nourriture", "religion"])
	var q: Dictionary = ReglesQuartiers.bilan(ville, trois)[0]
	assert_eq(q["allumees"], 0)
	assert_false(q["illumine"])
	assert_eq(ReglesQuartiers.service_le_plus_manquant(q), "divertissement", "le premier service manquant, dans l'ordre")


func test_sans_nourriture_aucun_quartier_n_est_illumine() -> void:
	var ville := _ville()
	_remplir(ville, 0, 0, "palais")
	var sans_nourriture := _couverture(ville, ["eau", "religion", "divertissement", "hygiene", "education"])
	var q: Dictionary = ReglesQuartiers.bilan(ville, sans_nourriture)[0]
	assert_eq(q["allumees"], 20, "5 services : allumées")
	assert_eq(q["sans_nourriture"], 20)
	assert_false(q["illumine"], "mais personne ne mange")
	assert_eq(ReglesQuartiers.service_le_plus_manquant(q), DonneesServices.SERVICE_NOURRITURE)


func test_trop_peu_d_habitations_ne_font_pas_un_quartier() -> void:
	assert_false(ReglesQuartiers.est_illumine(DonneesQuartiers.HABITATIONS_MINIMUM - 1, DonneesQuartiers.HABITATIONS_MINIMUM - 1, 0))
	assert_true(ReglesQuartiers.est_illumine(DonneesQuartiers.HABITATIONS_MINIMUM, DonneesQuartiers.HABITATIONS_MINIMUM, 0))


func test_la_part_allumee_minimum() -> void:
	# 10 habitations : il en faut PART_ALLUMEE_MINIMUM % allumées.
	var il_faut := ceili(10 * DonneesQuartiers.PART_ALLUMEE_MINIMUM / 100.0)
	assert_false(ReglesQuartiers.est_illumine(10, il_faut - 1, 0))
	assert_true(ReglesQuartiers.est_illumine(10, il_faut, 0))
	var presque := {"habitations": 10, "allumees": il_faut - 2, "illumine": false, "sans_nourriture": 0, "manques": {}}
	assert_eq(ReglesQuartiers.maisons_a_allumer(presque), 2)
	assert_true(ReglesQuartiers.est_presque_illumine(presque))


func test_les_habitations_vides_ne_comptent_pas() -> void:
	var ville := _ville()
	_remplir(ville, 0, 0, "parcelle")
	var q: Dictionary = ReglesQuartiers.bilan(ville, _couverture(ville, DonneesServices.SERVICES))[0]
	assert_eq(q["habitations"], 0)


func test_compter_range_le_nombre_le_record_et_les_habitants() -> void:
	var ville := _ville()
	_remplir(ville, 1, 1, "palais")
	_remplir(ville, 2, 1, "palais")
	var tout := _couverture(ville, DonneesServices.SERVICES)
	ReglesQuartiers.compter(ville, tout)
	assert_eq(ville.quartiers_illumines, 2)
	assert_eq(ville.quartiers_record, 2)
	assert_eq(ville.habitants_illumines, 40 * int(DonneesMaisons.HABITANTS_PAR_NIVEAU["palais"]))
	ReglesQuartiers.compter(ville, _couverture(ville, []))
	assert_eq(ville.quartiers_illumines, 0)
	assert_eq(ville.quartiers_record, 2, "le record reste")


func test_le_bonus_d_impot_porte_sur_les_habitants_des_quartiers_illumines() -> void:
	var ville := _ville()
	_remplir(ville, 1, 1, "palais")
	var bilan := ReglesQuartiers.bilan(ville, _couverture(ville, DonneesServices.SERVICES))
	var habitants := 20 * int(DonneesMaisons.HABITANTS_PAR_NIVEAU["palais"])
	assert_eq(ReglesQuartiers.bonus_d_impot(ville, bilan), floori(habitants * DonneesQuartiers.BONUS_D_IMPOT))


func test_le_mois_paie_le_bonus_des_quartiers_du_mois_dernier() -> void:
	var ville := _ville()
	ville.habitants_illumines = 1000
	ville.ble = 0
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_eq(rapport["bonus_des_quartiers"], floori(1000 * DonneesQuartiers.BONUS_D_IMPOT))


func test_le_score_compte_les_quartiers_illumines() -> void:
	var ville := _ville()
	var avant := ReglesScenario.score(ville)
	ville.quartiers_illumines = 3
	assert_eq(ReglesScenario.score(ville), avant + 3 * DonneesQuartiers.POINTS_PAR_QUARTIER)


func test_les_quartiers_sont_sauvegardes_et_une_ancienne_sauvegarde_part_de_zero() -> void:
	var ville := _ville()
	ville.quartiers_illumines = 4
	ville.habitants_illumines = 900
	ville.quartiers_record = 5
	var donnees := Sauvegarde.vers_dictionnaire(ville)
	var relue := Sauvegarde.depuis_dictionnaire(donnees)
	assert_eq(relue.quartiers_illumines, 4)
	assert_eq(relue.habitants_illumines, 900)
	assert_eq(relue.quartiers_record, 5)
	donnees.erase("quartiers_illumines")
	donnees.erase("habitants_illumines")
	donnees.erase("quartiers_record")
	var ancienne := Sauvegarde.depuis_dictionnaire(donnees)
	assert_eq(ancienne.quartiers_illumines, 0)
	assert_eq(ancienne.quartiers_record, 0)


func test_le_calcul_est_le_meme_a_chaque_fois() -> void:
	var ville := _ville()
	_remplir(ville, 0, 0, "palais")
	_remplir(ville, 3, 3, "maison")
	var tout := _couverture(ville, ["eau", "nourriture", "religion", "divertissement"])
	assert_eq(ReglesQuartiers.bilan(ville, tout), ReglesQuartiers.bilan(ville, tout))



func test_un_grenier_vide_par_le_repas_n_eteint_pas_les_quartiers() -> void:
	var ville := _ville()
	_remplir(ville, 1, 1, "tente")
	assert_true(ReglesVille.construire(ville, "marche", 4, 7).ok)
	ville.ble = 0
	assert_gt((ReglesQuartiers.bilan(ville, ReglesRayons.couverture_de_la_ville(ville, false))[1 * 4 + 1] as Dictionary)["sans_nourriture"], 0,
			"grenier vide hors du mois : le marché ne sert pas")
	var bilan := ReglesQuartiers.bilan(ville, ReglesRayons.couverture_de_la_ville(ville, true))
	assert_eq((bilan[1 * 4 + 1] as Dictionary)["sans_nourriture"], 0, "le repas du mois a eu lieu")
