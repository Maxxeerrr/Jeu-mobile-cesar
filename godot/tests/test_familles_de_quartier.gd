extends GutTest
## Étape 3 de la refonte (game/affichage.gd, « familles de quartier ») : les habitations sont dessinées
## dans la famille de leur quartier (os, ardoise, cuivre). Pur affichage.


func test_chaque_image_des_familles_existe_et_est_preparee() -> void:
	var noms := Affichage.noms_des_familles()
	assert_eq(noms.size(), 46, "4 familles × 5 rangs, 2 ou 3 dessins")
	for nom in noms:
		var texture := Affichage.image(nom)
		assert_not_null(texture, nom)
		if texture == null:
			continue
		assert_eq(texture.get_size(), Vector2(256, 256), nom)
		var image := texture.get_image()
		assert_eq(image.get_pixelv(Vector2i(0, 0)).a, 0.0, "%s : coin transparent" % nom)
		var utilise := image.get_used_rect()
		assert_gte(utilise.end.y, 255, "%s : le pied touche le bas" % nom)
		assert_lte(float(utilise.size.x), 256.0 * 0.70, "%s : pas plus large que la case" % nom)


func test_chaque_rang_existe_dans_chaque_famille() -> void:
	for famille in Affichage.FAMILLES:
		for rang in Affichage.RANG_DE_L_HABITATION.values():
			assert_gte(int(Affichage.DESSINS_PAR_FAMILLE[famille][rang]), 1, "%s %s" % [famille, rang])


func test_une_habitation_prend_un_dessin_de_famille_et_un_service_garde_le_sien() -> void:
	for niveau in Affichage.RANG_DE_L_HABITATION:
		var nom := Affichage.dessin(niveau, 7, 9)
		assert_true(nom.begins_with(Affichage.DOSSIER_DES_FAMILLES), nom)
		assert_true(nom.contains("_" + String(Affichage.RANG_DE_L_HABITATION[niveau]) + "_"), nom)
	assert_eq(Affichage.dessin("puits", 5, 5), Affichage.variante("puits", 5, 5))
	assert_eq(Affichage.dessin("parcelle", 5, 5), "parcelle", "un terrain nu n'a pas de famille")


func test_le_choix_est_stable_et_un_quartier_a_une_famille_dominante() -> void:
	assert_eq(Affichage.dessin("villa", 13, 21), Affichage.dessin("villa", 13, 21))
	var familles_vues := {}
	for bx in 4:
		for by in 4:
			var compte := {}
			for dx in Affichage.COTE_D_UN_QUARTIER:
				for dy in Affichage.COTE_D_UN_QUARTIER:
					var x := bx * Affichage.COTE_D_UN_QUARTIER + dx
					var y := by * Affichage.COTE_D_UN_QUARTIER + dy
					var f := Affichage.famille_de_la_case(x, y)
					compte[f] = compte.get(f, 0) + 1
			var dominante := Affichage.famille_du_quartier(bx * Affichage.COTE_D_UN_QUARTIER, by * Affichage.COTE_D_UN_QUARTIER)
			familles_vues[dominante] = true
			assert_gt(float(compte[dominante]), 36.0 * 0.7, "le quartier (%d, %d) est surtout %s" % [bx, by, dominante])
	assert_eq(familles_vues.size(), Affichage.FAMILLES.size(), "toutes les familles apparaissent sur la carte")


# ─── Fin de l'étape 3 (2026-11-15) : les palais signatures ───

func _carte_de_palais(cote: int, niveau: String) -> Carte:
	var cases: Array[Case] = []
	for i in cote * cote:
		var c := Case.new("herbe")
		c.batiment = "parcelle"
		c.maison = EtatMaison.new(niveau)
		cases.append(c)
	return Carte.new(cote, cote, cases)


func after_each() -> void:
	# Le choix des monuments est mémorisé par Affichage : on le remet à zéro pour les autres tests.
	Affichage.designer_les_palais_signatures(_carte_de_palais(1, "tente"))


func test_chaque_famille_a_son_palais_signature_plus_large() -> void:
	var noms := Affichage.noms_des_palais_signatures()
	assert_eq(noms.size(), Affichage.FAMILLES.size())
	for nom in noms:
		var texture := Affichage.image(nom)
		assert_not_null(texture, nom)
		if texture == null:
			continue
		assert_eq(texture.get_size(), Vector2(256, 256), nom)
		var utilise := texture.get_image().get_used_rect()
		assert_gte(utilise.end.y, 255, "%s : le pied touche le bas" % nom)
		assert_lte(float(utilise.size.x), 256.0 * 0.85, "%s : remplit sa case sans déborder" % nom)


func test_un_seul_palais_par_quartier_devient_le_monument() -> void:
	var cote := Affichage.COTE_D_UN_QUARTIER * 2
	var carte := _carte_de_palais(cote, "palais")
	assert_true(Affichage.designer_les_palais_signatures(carte), "le choix change")
	var signatures := Affichage.palais_signatures()
	assert_eq(signatures.size(), 4, "quatre quartiers, un monument chacun")
	var blocs := {}
	for p: Vector2i in signatures:
		var bloc := p / Affichage.COTE_D_UN_QUARTIER
		assert_false(blocs.has(bloc), "un seul par quartier")
		blocs[bloc] = true
		var famille := Affichage.famille_du_quartier(p.x, p.y)
		assert_eq(Affichage.famille_de_la_case(p.x, p.y), famille, "pas une maison venue d'ailleurs")
		assert_eq(Affichage.dessin("palais", p.x, p.y), Affichage.nom_du_palais_signature(famille))
		# Aucun palais de la famille du quartier n'est plus près du centre.
		var centre := (Vector2(bloc) + Vector2(0.5, 0.5)) * Affichage.COTE_D_UN_QUARTIER - Vector2(0.5, 0.5)
		for y in range(bloc.y * Affichage.COTE_D_UN_QUARTIER, (bloc.y + 1) * Affichage.COTE_D_UN_QUARTIER):
			for x in range(bloc.x * Affichage.COTE_D_UN_QUARTIER, (bloc.x + 1) * Affichage.COTE_D_UN_QUARTIER):
				if Affichage.famille_de_la_case(x, y) == famille:
					assert_true(Vector2(x, y).distance_squared_to(centre) >= Vector2(p).distance_squared_to(centre) - 0.001)
	assert_false(Affichage.designer_les_palais_signatures(carte), "même ville : rien ne change")


func test_sans_palais_aucun_monument_et_les_autres_dessins_ne_changent_pas() -> void:
	var carte := _carte_de_palais(Affichage.COTE_D_UN_QUARTIER, "domus")
	var avant := Affichage.dessin("domus", 2, 2)
	Affichage.designer_les_palais_signatures(carte)
	assert_eq(Affichage.palais_signatures().size(), 0, "une domus n'est pas un palais")
	assert_eq(Affichage.dessin("domus", 2, 2), avant)
	assert_false(Affichage.dessin("palais", 2, 2).ends_with("signature"), "pas désigné : palais ordinaire")
