extends GutTest
## Tests des premiers pas du règne (REGLES.md, 21.7 ; session « jouable »).

const C := AidesDeTest.CENTRE_ESSAI


func test_le_premier_pas_se_coche_des_le_chemin_et_une_seule_fois() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.jalons.clear()
	assert_eq(ReglesJalons.prochain(ville)["id"], "chemin")
	for x in 3:
		ReglesVille.construire(ville, "route", C + x, C)
	var nouveaux := ReglesJalons.verifier(ville)
	assert_eq(nouveaux.size(), 1)
	assert_eq(nouveaux[0]["id"], "chemin")
	assert_eq(ReglesJalons.verifier(ville).size(), 0, "une seule fois")
	assert_eq(ReglesJalons.prochain(ville)["id"], "habitations")


func test_un_pas_rempli_verse_son_or() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.jalons.clear()
	for x in 6:
		ReglesVille.construire(ville, "parcelle", C + x, C + 1)
	var avant := ville.tresor
	var nouveaux := ReglesJalons.verifier(ville)
	var attendu := 0
	for j in nouveaux:
		attendu += int(j["or"])
	assert_true(nouveaux.any(func(j: Dictionary) -> bool: return j["id"] == "habitations"))
	assert_eq(ville.tresor, avant + attendu)


func test_les_pas_se_cochent_dans_le_desordre_mais_le_prochain_suit_la_liste() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.jalons.clear()
	ReglesVille.construire(ville, "puits", C, C)
	ReglesJalons.verifier(ville)
	assert_true(ville.jalons.has("eau"))
	assert_eq(ReglesJalons.prochain(ville)["id"], "chemin")


func test_pas_de_premiers_pas_dans_le_tutoriel() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.jalons.clear()
	ville.est_un_tutoriel = true
	ReglesVille.construire(ville, "route", C, C)
	assert_eq(ReglesJalons.verifier(ville).size(), 0)
	assert_eq(ReglesJalons.prochain(ville), {})


func test_le_mois_coche_les_pas_et_les_dit() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.jalons.clear()
	for x in 3:
		ReglesVille.construire(ville, "route", C + x, C)
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_true((rapport["jalons"] as Array).any(func(j: Dictionary) -> bool: return j["id"] == "chemin"))


func test_les_pas_sont_sauvegardes_et_une_ancienne_sauvegarde_ne_redonne_pas_d_or() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.jalons.clear()
	for x in 3:
		ReglesVille.construire(ville, "route", C + x, C)
	ReglesJalons.verifier(ville)
	var donnees := Sauvegarde.vers_dictionnaire(ville)
	assert_eq(Sauvegarde.depuis_dictionnaire(donnees).jalons, ville.jalons)
	donnees.erase("jalons")
	var ancienne := Sauvegarde.depuis_dictionnaire(donnees)
	assert_true(ancienne.jalons.has("chemin"), "déjà rempli : coché")
	var avant := ancienne.tresor
	ReglesJalons.verifier(ancienne)
	assert_eq(ancienne.tresor, avant, "pas d'or pour ce qui était déjà fait")


func test_chaque_pas_a_un_texte_court_et_un_genre_connu() -> void:
	for jalon in DonneesJalons.JALONS:
		assert_true(String(jalon["texte"]).length() <= 45, jalon["texte"])
		assert_true(jalon["genre"] in ["batiments", "tous", "habitants", "niveau", "allumee"], jalon["id"])



func test_une_sauvegarde_abimee_ne_garde_que_les_pas_connus_une_fois() -> void:
	var ville := AidesDeTest.ville_d_essai()
	var donnees := Sauvegarde.vers_dictionnaire(ville)
	donnees["jalons"] = ["chemin", "chemin", "inconnu", 12]
	assert_eq(Sauvegarde.depuis_dictionnaire(donnees).jalons, ["chemin"] as Array[String])



func test_retour_reprend_l_or_et_decoche_le_premier_pas() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.jalons.clear()
	for x in 6:
		ReglesVille.construire(ville, "parcelle", C + x, C + 1)
	ReglesJalons.verifier(ville, true)
	assert_true(ville.jalons.has("habitations"))
	var apres := ville.tresor
	assert_true(ReglesVille.annuler_la_derniere_action(ville))
	assert_false(ville.jalons.has("habitations"), "décoché")
	var or_du_pas := 0
	for j in DonneesJalons.JALONS:
		if j["id"] == "habitations":
			or_du_pas = int(j["or"])
	assert_eq(ville.tresor, apres + ReglesVille.cout_de("parcelle") - or_du_pas, "la pose remboursée, l'or du pas repris")



func test_un_pas_coche_sans_action_ne_se_rattache_a_rien() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.jalons.clear()
	for x in 6:
		ReglesVille.construire(ville, "parcelle", C + x, C + 1)
	ReglesJalons.verifier(ville)
	assert_true(ReglesVille.annuler_la_derniere_action(ville))
	assert_true(ville.jalons.has("habitations"), "« Retour » ne décoche pas un pas qu'il n'a pas fait cocher")


func test_une_partie_vide_va_au_bout_des_dix_ans_avec_les_nouvelles_regles() -> void:
	for difficulte in DonneesDifficulte.DIFFICULTES:
		var ville := ReglesVille.creer_ville(DonneesGeneration.NUMERO_CLASSIQUE, difficulte)
		var hasard := Hasard.du_jeu()
		seed(3)
		for mois in 120:
			ReglesTemps.passer_un_mois(ville, hasard)
		assert_eq(ville.fin, DonneesScenario.FIN_VICTOIRE, "%s : le règne va au bout" % difficulte)
		assert_eq(ville.quartiers_illumines, 0)
		assert_true(ville.jalons.is_empty(), "rien de bâti : aucun premier pas")
		assert_false(ville.jugements.any(func(j: Dictionary) -> bool: return j["decret"] == "deuil"), "pas de deuil sans temple")
