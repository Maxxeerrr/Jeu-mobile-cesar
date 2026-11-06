extends GutTest
## Le texte des infobulles du menu (game/barre_de_construction.gd) : tout
## vient de data/, rien n'est inventé.


func test_le_temple_dit_son_prix_son_entretien_son_service_et_ses_travailleurs() -> void:
	var temple: Dictionary = DonneesBatiments.BATIMENTS["temple"]
	var texte := BarreDeConstruction.description("temple")
	assert_string_contains(texte, "%s · %d oboles" % [temple["nom"], temple["cout"]])
	assert_string_contains(texte, "Entretien : %d oboles par mois" % temple["entretien"])
	assert_string_contains(texte, "%s, à %d cases" % [DonneesServices.NOM_DU_SERVICE[temple["service"]], temple["rayon"]])
	assert_string_contains(texte, "Travailleurs : %d" % temple["travailleurs"])


func test_la_ferme_et_le_grenier_disent_ce_qu_ils_font_du_ble() -> void:
	assert_string_contains(BarreDeConstruction.description(DonneesBatiments.BATIMENT_FERME),
			"Produit %d offrandes" % DonneesEconomie.PRODUCTION_DUNE_FERME)
	assert_string_contains(BarreDeConstruction.description(DonneesBatiments.BATIMENT_GRENIER),
			"%d offrandes" % DonneesEconomie.CAPACITE_DUN_GRENIER)


func test_la_route_n_a_ni_entretien_ni_travailleurs_et_se_trace() -> void:
	var texte := BarreDeConstruction.description("route")
	assert_false(texte.contains("Entretien"), "pas d'entretien affiché à 0")
	assert_false(texte.contains("Travailleurs"), "pas de travailleurs affichés à 0")
	assert_string_contains(texte, "Glissez")


func test_chaque_batiment_a_une_infobulle() -> void:
	for id in DonneesBatiments.BATIMENTS:
		assert_true(BarreDeConstruction.description(id).begins_with(DonneesBatiments.BATIMENTS[id]["nom"]), id)
