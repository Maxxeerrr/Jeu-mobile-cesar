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


# --- La bulle reste à l'écran (mission 2 : la bulle d'un bâtiment fermé sortait de l'écran) ---

## Deux tailles d'écran, en points d'interface : celle du jeu (853 × 480 points, en 1920 × 1080 comme en 1280 × 720,
## l'image étant seulement réduite), et une bien plus petite (569 × 320 points), par sécurité (fenêtre étroite).
const ECRANS: Array[Vector2] = [Vector2(1920, 1080) / Affichage.ECHELLE_INTERFACE, Vector2(1280, 720) / Affichage.ECHELLE_INTERFACE]


## Une bulle posée dans un écran de cette taille.
func _bulle_dans_un_ecran(taille: Vector2) -> Infobulle:
	var ecran := SubViewport.new()
	ecran.size = Vector2i(taille)
	add_child_autofree(ecran)
	var bulle := Infobulle.new()
	ecran.add_child(bulle)
	return bulle


## Le texte le plus long que montre une carte du menu : celui d'un bâtiment fermé.
func _bulle_du_cadenas(id: String) -> String:
	return "%s\n%s" % [BarreDeConstruction.comment_l_ouvrir(id), BarreDeConstruction.description(id)]


func _tient_dans(bulle: Infobulle, taille: Vector2) -> bool:
	var rect := Rect2(bulle.position, bulle.size)
	return Rect2(Vector2.ZERO, taille).encloses(rect)


func test_la_bulle_d_un_batiment_ferme_tient_dans_l_ecran_au_bord_gauche_et_au_bord_droit() -> void:
	for taille in ECRANS:
		var bulle := _bulle_dans_un_ecran(taille)
		for id: String in DonneesBatiments.BATIMENTS:
			# Une carte tout à gauche, puis tout à droite, en bas de l'écran (là où est le menu).
			for x in [0.0, taille.x - 20.0]:
				bulle.montrer_au_dessus(_bulle_du_cadenas(id), Rect2(x, taille.y - 50.0, 20.0, 40.0))
				assert_true(_tient_dans(bulle, taille), "%s, écran %s, carte à x = %d : bulle %s" % [id, taille, x, Rect2(bulle.position, bulle.size)])


func test_une_longue_ligne_passe_a_la_ligne_et_ne_depasse_pas_la_largeur_permise() -> void:
	var bulle := _bulle_dans_un_ecran(ECRANS[0])
	var longue := "une phrase bien trop longue pour une seule ligne ".repeat(6)
	bulle.montrer_pres_du_curseur(longue, Vector2(10, 10))
	assert_lte(bulle.size.x, Infobulle.LARGEUR_MAX + 0.5, "la bulle ne s'élargit pas au-delà de LARGEUR_MAX")
	assert_gt(bulle.size.y, 30.0, "le texte s'est replié sur plusieurs lignes")
	assert_true(_tient_dans(bulle, ECRANS[0]))


func test_une_bulle_courte_garde_la_taille_de_son_texte() -> void:
	var bulle := _bulle_dans_un_ecran(ECRANS[0])
	bulle.montrer_pres_du_curseur("Puits", Vector2(10, 10))
	assert_lt(bulle.size.x, 80.0, "une bulle courte n'est pas élargie")
	assert_eq(bulle.autowrap_mode, TextServer.AUTOWRAP_OFF)


func test_la_bulle_pres_du_curseur_ne_sort_pas_dans_le_coin_bas_droit() -> void:
	for taille in ECRANS:
		var bulle := _bulle_dans_un_ecran(taille)
		bulle.montrer_pres_du_curseur(_bulle_du_cadenas("bains"), taille - Vector2(2, 2))
		assert_true(_tient_dans(bulle, taille), "écran %s : %s" % [taille, Rect2(bulle.position, bulle.size)])
