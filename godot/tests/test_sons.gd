extends GutTest
## Les sons du jeu (game/sons.gd). La musique d'ambiance synthétisée (S14) est retirée à la
## demande de Max (2026-11-07) en attendant G5 ; les bruitages restent.


func test_aucune_musique_ne_joue() -> void:
	var sons := Sons.new()
	add_child_autofree(sons)
	assert_null(sons._musique, "plus de lecteur de musique")
	sons.basculer()
	sons.basculer()
	assert_null(sons._musique, "remettre le son ne relance pas de musique")


func test_les_bruitages_restent() -> void:
	var sons := Sons.new()
	add_child_autofree(sons)
	assert_true(sons._flux.has("pose"))


func test_les_aleas_ont_leurs_bruitages() -> void:
	var sons := Sons.new()
	add_child_autofree(sons)
	for nom in ["eboulement", "contagion", "debordement", "feu_eteint"]:
		assert_true(sons._flux.has(nom), "bruitage manquant : %s" % nom)


func _rapport() -> Dictionary:
	return {"famine": false, "emeute": [], "imprevus": {"nouveaux_feux": [], "batiments_brules": [], "effondrements": [],
			"feux_eteints": [], "crue": false, "epidemie": []}}


func test_chaque_alea_a_son_bruitage_dans_le_mois() -> void:
	var r := _rapport()
	assert_eq(Sons.bruitages_du_mois(r, false, 0, DonneesScenario.FIN_AUCUNE), [])
	r["imprevus"]["effondrements"] = [{"x": 1, "y": 1}]
	r["imprevus"]["epidemie"] = [Vector2i(2, 2)]
	r["imprevus"]["crue"] = true
	r["imprevus"]["feux_eteints"] = [Vector2i(3, 3)]
	var sons := Sons.bruitages_du_mois(r, false, 0, DonneesScenario.FIN_AUCUNE)
	for nom in ["eboulement", "contagion", "debordement", "feu_eteint"]:
		assert_has(sons, nom)


func test_la_fin_de_partie_couvre_tout() -> void:
	var r := _rapport()
	r["imprevus"]["crue"] = true
	assert_eq(Sons.bruitages_du_mois(r, false, 0, DonneesScenario.FIN_VICTOIRE), ["victoire"])
