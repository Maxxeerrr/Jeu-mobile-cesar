extends GutTest
## Les cartes différentes à chaque partie (REGLES.md, section 19).


func test_le_numero_0_est_la_carte_classique() -> void:
	var classique := ReglesCarte.creer_carte_de_depart()
	var carte := ReglesGeneration.carte_du_numero(0)
	for i in classique.cases.size():
		if classique.cases[i].terrain != carte.cases[i].terrain:
			fail_test("case %d différente" % i)
			return
	assert_eq(ReglesVille.creer_ville().numero_de_carte, 0)


func test_le_meme_numero_donne_toujours_la_meme_carte() -> void:
	assert_eq(ReglesGeneration.dessin_retenu(4213), ReglesGeneration.dessin_retenu(4213))
	assert_ne(ReglesGeneration.dessin_retenu(4213), ReglesGeneration.dessin_retenu(4214))


func test_une_carte_a_la_bonne_taille_et_tient_les_garanties() -> void:
	for numero in [1, 2, 77, 4213, 99999]:
		var dessin := ReglesGeneration.dessin_retenu(numero)
		# Le dessin d'un numéro est le cœur (48 × 48) ; la carte entière est agrandie à 64 × 64 (REGLES.md, 23).
		assert_eq(dessin.size(), DonneesCarte.COTE_DU_COEUR)
		assert_eq(dessin[0].length(), DonneesCarte.COTE_DU_COEUR)
		assert_true(ReglesGeneration.tient_les_garanties(dessin), "carte %d" % numero)


func test_cinquante_cartes_tiennent_toutes_les_garanties() -> void:
	for numero in range(1, 51):
		assert_true(ReglesGeneration.tient_les_garanties(ReglesGeneration.dessin_retenu(numero)), "carte %d" % numero)


func test_aucun_rocher_ne_touche_l_eau() -> void:
	for numero in range(1, 21):
		var d := ReglesGeneration.dessin_retenu(numero)
		for y in d.size():
			for x in d[y].length():
				if d[y][x] != "#":
					continue
				for dy in range(-1, 2):
					for dx in range(-1, 2):
						var nx := x + dx
						var ny := y + dy
						if nx >= 0 and ny >= 0 and nx < d[y].length() and ny < d.size():
							assert_ne(d[ny][nx], "~", "carte %d, rocher (%d, %d)" % [numero, x, y])


func test_le_fleuve_traverse_la_carte() -> void:
	for numero in range(1, 21):
		var d := ReglesGeneration.dessin_retenu(numero)
		var haut := d[0].contains("~") and d[d.size() - 1].contains("~")
		var gauche := false
		var droite := false
		for ligne in d:
			gauche = gauche or ligne[0] == "~"
			droite = droite or ligne[ligne.length() - 1] == "~"
		assert_true(haut or (gauche and droite), "carte %d : le fleuve va d'un bord à l'autre" % numero)


func test_une_ville_sur_une_carte_numerotee() -> void:
	var ville := ReglesVille.creer_ville(4213)
	assert_eq(ville.numero_de_carte, 4213)
	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART)
	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))
	assert_eq(relue.numero_de_carte, 4213)
	var donnees := Sauvegarde.vers_dictionnaire(ville)
	donnees.erase("numero_de_carte")
	assert_eq(Sauvegarde.depuis_dictionnaire(donnees).numero_de_carte, 0, "ancienne sauvegarde : carte classique")


func test_un_numero_au_hasard_est_dans_les_bornes() -> void:
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 12
	for i in 50:
		var n := ReglesGeneration.numero_au_hasard(hasard)
		assert_between(n, 1, DonneesGeneration.NUMERO_MAXIMUM)
