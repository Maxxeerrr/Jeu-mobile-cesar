extends GutTest
## Tests de la sauvegarde (session S11) : la ville écrite en JSON puis relue
## doit être identique, et une sauvegarde abîmée doit être refusée.

const C := AidesDeTest.CENTRE_ESSAI
const FICHIER_DE_TEST: String = "user://sauvegarde_de_test.json"


func after_each() -> void:
	Stockage.effacer(FICHIER_DE_TEST)
	Stockage.effacer(FICHIER_DE_TEST + ".tmp")


func _c(ville: Ville, batiment: String, x: int, y: int) -> void:
	assert_true(ReglesVille.construire(ville, batiment, x, y).ok, "%s en (%d, %d)" % [batiment, x, y])


## Une petite ville bien remplie : maisons de plusieurs niveaux, services,
## ferme et grenier, un feu, une inondation, un impôt haut…
func _une_ville_bien_remplie() -> Ville:
	var ville := AidesDeTest.ville_d_essai(AidesDeTest.COTE_ESSAI, true)
	for x in range(C - 4, C + 6):
		_c(ville, "route", x, C)
		_c(ville, "parcelle", x, C - 1)
		_c(ville, "parcelle", x, C + 1)
	_c(ville, "puits", C - 2, C - 3)
	_c(ville, "marche", C, C - 3)
	_c(ville, "temple", C + 2, C - 3)
	_c(ville, "ferme", C - 4, C + 4)
	_c(ville, "grenier", C - 3, C + 4)
	_c(ville, "vigiles", C + 4, C + 4)
	ville.ble = 1000
	ville.taux_d_impot = "bas" # la ville reste calme : pas d'émeute pendant le test
	var hasard := Hasard.jamais()
	for i in 8:
		ReglesTemps.passer_un_mois(ville, hasard)
	# Des états particuliers, à ne pas perdre. (Posés après les mois : un impôt
	# haut provoquerait des émeutes qui détruiraient les bâtiments.)
	ville.taux_d_impot = "haut"
	ville.mauvaise_recolte = true
	ReglesCarte.lire_case(ville.carte, C + 2, C - 3).en_feu = true
	ReglesCarte.lire_case(ville.carte, C - 4, C + 4).mois_d_inondation = 2
	return ville


func test_aller_retour_donne_exactement_la_meme_ville() -> void:
	var ville := _une_ville_bien_remplie()

	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))

	assert_not_null(relue)
	assert_eq_deep(Sauvegarde.vers_dictionnaire(relue), Sauvegarde.vers_dictionnaire(ville))
	assert_eq(relue.tresor, ville.tresor)
	assert_eq(relue.ble, ville.ble)
	assert_eq([relue.date.an, relue.date.mois], [ville.date.an, ville.date.mois])
	assert_eq(relue.taux_d_impot, "haut")
	assert_true(relue.mauvaise_recolte)
	assert_eq(ReglesMaisons.population(relue), ReglesMaisons.population(ville))


func test_la_partie_reprise_continue_exactement_comme_l_originale() -> void:
	var ville := _une_ville_bien_remplie()
	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))

	# Même hasard (reproductible) des deux côtés : 24 mois de plus.
	var hasard_a := Hasard.tirages_fixes([0.5, 0.004, 0.9, 0.3, 0.001, 0.7, 0.2, 0.05])
	var hasard_b := Hasard.tirages_fixes([0.5, 0.004, 0.9, 0.3, 0.001, 0.7, 0.2, 0.05])
	for i in 24:
		ReglesTemps.passer_un_mois(ville, hasard_a)
		ReglesTemps.passer_un_mois(relue, hasard_b)
		assert_eq(Sauvegarde.vers_dictionnaire(relue), Sauvegarde.vers_dictionnaire(ville), "mois %d" % i)


func test_les_etats_particuliers_sont_gardes() -> void:
	var ville := _une_ville_bien_remplie()
	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))

	assert_true(ReglesCarte.lire_case(relue.carte, C + 2, C - 3).en_feu, "le feu")
	assert_eq(ReglesCarte.lire_case(relue.carte, C - 4, C + 4).mois_d_inondation, 2, "l'inondation")
	var niveaux := {}
	for m in ReglesMaisons.maisons_de_la_ville(relue):
		niveaux[(m["etat"] as EtatMaison).niveau] = true
	assert_gt(niveaux.size(), 1, "plusieurs niveaux d'habitation différents")
	assert_eq(ReglesCarte.lire_case(relue.carte, C, C - 3).age, ReglesCarte.lire_case(ville.carte, C, C - 3).age, "l'âge")


func test_le_travail_manquant_est_garde() -> void:
	var ville := AidesDeTest.ville_d_essai(AidesDeTest.COTE_ESSAI, true)
	_c(ville, "arene", C, C)
	ReglesMainDOeuvre.repartir(ville)
	assert_true(ReglesCarte.lire_case(ville.carte, C, C).est_a_l_arret())

	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))

	assert_eq(ReglesCarte.lire_case(relue.carte, C, C).travailleurs_manquants, 12)


func test_la_carte_de_depart_garde_son_terrain() -> void:
	var ville := ReglesVille.creer_ville()
	_c(ville, "route", 20, 20)

	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))

	assert_eq(relue.carte.largeur, 48)
	assert_eq(relue.carte.hauteur, 48)
	for i in ville.carte.cases.size():
		assert_eq(relue.carte.cases[i].terrain, ville.carte.cases[i].terrain)
	assert_eq(ReglesCarte.lire_case(relue.carte, 20, 20).batiment, "route")
	assert_eq(relue.tresor, DonneesBatiments.TRESOR_DE_DEPART - 5)


func test_une_ville_neuve_fait_une_petite_sauvegarde() -> void:
	# Seules les cases occupées sont écrites : une carte vide reste légère.
	var texte := Sauvegarde.vers_texte(ReglesVille.creer_ville())

	# Le terrain seul fait 48 × 48 = 2304 caractères (carte agrandie le 2026-11-11).
	assert_lt(texte.length(), 3500)


func test_le_bouton_retour_n_est_pas_garde() -> void:
	var ville := AidesDeTest.ville_d_essai()
	_c(ville, "route", C, C)
	assert_true(ReglesVille.peut_annuler(ville))

	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))

	assert_false(ReglesVille.peut_annuler(relue))


# ─── les sauvegardes abîmées sont refusées ───

## Une sauvegarde valide, modifiée par `abimer`, doit être refusée.
func _refusee(abimer: Callable) -> bool:
	var donnees := Sauvegarde.vers_dictionnaire(_une_ville_bien_remplie())
	abimer.call(donnees)
	var ville := Sauvegarde.depuis_dictionnaire(donnees)
	assert_push_error_count(1, "une seule erreur expliquée")
	return ville == null


func test_refuse_un_texte_qui_n_est_pas_du_json() -> void:
	assert_null(Sauvegarde.depuis_texte("ceci n'est pas du json {"))
	assert_push_error("illisible")


func test_refuse_un_json_qui_n_est_pas_un_dictionnaire() -> void:
	assert_null(Sauvegarde.depuis_texte("[1, 2, 3]"))
	assert_push_error("illisible")


func test_refuse_un_fichier_vide() -> void:
	assert_null(Sauvegarde.depuis_texte(""))
	assert_push_error("illisible")


func test_refuse_quand_il_manque_une_information() -> void:
	assert_true(_refusee(func(d: Dictionary) -> void: d.erase("tresor")))


func test_refuse_une_version_inconnue() -> void:
	assert_true(_refusee(func(d: Dictionary) -> void: d["version"] = 999))


func test_refuse_un_tresor_qui_n_est_pas_un_nombre() -> void:
	assert_true(_refusee(func(d: Dictionary) -> void: d["tresor"] = "beaucoup"))


func test_refuse_un_taux_d_impot_inconnu() -> void:
	assert_true(_refusee(func(d: Dictionary) -> void: d["taux_d_impot"] = "enorme"))


func test_refuse_une_date_impossible() -> void:
	assert_true(_refusee(func(d: Dictionary) -> void: d["mois"] = 13))


func test_refuse_un_terrain_inconnu() -> void:
	assert_true(_refusee(func(d: Dictionary) -> void: d["terrain"][0] = "X".repeat(d["terrain"][0].length())))


func test_refuse_des_rangees_de_longueurs_differentes() -> void:
	assert_true(_refusee(func(d: Dictionary) -> void: d["terrain"][0] = "..."))


func test_refuse_un_batiment_inconnu() -> void:
	assert_true(_refusee(func(d: Dictionary) -> void: d["cases"][0]["batiment"] = "chateau"))


func test_refuse_un_batiment_hors_de_la_carte() -> void:
	assert_true(_refusee(func(d: Dictionary) -> void: d["cases"][0]["x"] = 999))


func test_refuse_deux_batiments_sur_la_meme_case() -> void:
	assert_true(_refusee(func(d: Dictionary) -> void: d["cases"].append(d["cases"][0].duplicate())))


func test_refuse_un_batiment_sur_l_eau() -> void:
	var donnees := Sauvegarde.vers_dictionnaire(ReglesVille.creer_ville())
	var eau := AidesDeTest.premiere_case(ReglesVille.creer_ville().carte, "eau")
	donnees["cases"].append({"x": eau.x, "y": eau.y, "batiment": "route", "age": 0,
			"en_feu": false, "mois_d_inondation": 0, "travailleurs_manquants": 0})

	assert_null(Sauvegarde.depuis_dictionnaire(donnees))
	assert_push_error_count(1)


func test_refuse_une_parcelle_sans_habitation() -> void:
	assert_true(_refusee(func(d: Dictionary) -> void:
		for entree in d["cases"]:
			if entree["batiment"] == "parcelle":
				entree.erase("niveau")
				return
	))


func test_refuse_un_niveau_d_habitation_inconnu() -> void:
	assert_true(_refusee(func(d: Dictionary) -> void:
		for entree in d["cases"]:
			if entree.has("niveau"):
				entree["niveau"] = "forteresse"
				return
	))


# ─── le fichier ───

func test_ecrire_puis_lire_redonne_la_ville() -> void:
	var ville := _une_ville_bien_remplie()

	assert_true(Stockage.ecrire(ville, FICHIER_DE_TEST))
	var relue := Stockage.lire(FICHIER_DE_TEST)

	assert_not_null(relue)
	assert_eq_deep(Sauvegarde.vers_dictionnaire(relue), Sauvegarde.vers_dictionnaire(ville))


func test_lire_sans_fichier_donne_null_sans_erreur() -> void:
	assert_null(Stockage.lire(FICHIER_DE_TEST))


func test_une_nouvelle_ecriture_remplace_l_ancienne() -> void:
	var ville := _une_ville_bien_remplie()
	Stockage.ecrire(ville, FICHIER_DE_TEST)
	ville.tresor = 123

	Stockage.ecrire(ville, FICHIER_DE_TEST)

	assert_eq(Stockage.lire(FICHIER_DE_TEST).tresor, 123)
	assert_false(FileAccess.file_exists(FICHIER_DE_TEST + ".tmp"), "pas de fichier temporaire oublié")


func test_un_fichier_abime_donne_null() -> void:
	var fichier := FileAccess.open(FICHIER_DE_TEST, FileAccess.WRITE)
	fichier.store_string("{ pas fini")
	fichier.close()

	assert_null(Stockage.lire(FICHIER_DE_TEST))
	assert_push_error("illisible")


func test_effacer_supprime_la_sauvegarde() -> void:
	Stockage.ecrire(_une_ville_bien_remplie(), FICHIER_DE_TEST)

	Stockage.effacer(FICHIER_DE_TEST)

	assert_false(FileAccess.file_exists(FICHIER_DE_TEST))
	assert_null(Stockage.lire(FICHIER_DE_TEST))


func test_une_sauvegarde_illisible_est_mise_de_cote() -> void:
	var copie := FICHIER_DE_TEST + ".abimee"
	var fichier := FileAccess.open(FICHIER_DE_TEST, FileAccess.WRITE)
	fichier.store_string("{ pas fini")
	fichier.close()

	assert_true(Stockage.mettre_de_cote_si_illisible(FICHIER_DE_TEST, copie))
	assert_push_error("illisible")
	assert_eq(FileAccess.get_file_as_string(copie), "{ pas fini", "la copie garde le fichier tel quel")
	DirAccess.remove_absolute(copie)


func test_une_bonne_sauvegarde_ou_aucune_n_est_pas_mise_de_cote() -> void:
	var copie := FICHIER_DE_TEST + ".abimee"
	assert_false(Stockage.mettre_de_cote_si_illisible(FICHIER_DE_TEST, copie), "aucun fichier")

	Stockage.ecrire(_une_ville_bien_remplie(), FICHIER_DE_TEST)
	assert_false(Stockage.mettre_de_cote_si_illisible(FICHIER_DE_TEST, copie), "fichier sain")
	assert_false(FileAccess.file_exists(copie))
