extends GutTest
## Les bâtiments sous cadenas (REGLES.md, section 18).

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()
	ville.cadenas_ignores = false


func _maison(x: int, y: int, niveau: String) -> void:
	assert_true(ReglesVille.construire(ville, "parcelle", x, y).ok)
	ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = niveau


func test_chaque_batiment_est_dans_une_seule_ouverture() -> void:
	var vus: Array[String] = []
	for o in DonneesOuverture.OUVERTURES:
		for b: String in o["batiments"]:
			assert_false(vus.has(b), "%s en double" % b)
			vus.append(b)
	vus.sort()
	var tous := DonneesBatiments.IDENTIFIANTS_BATIMENTS.duplicate()
	tous.sort()
	assert_eq(vus, tous)


func test_les_ouvertures_sont_celles_de_regles() -> void:
	var niveaux: Array = DonneesOuverture.OUVERTURES.map(func(o: Dictionary) -> String: return o["niveau"])
	assert_eq(niveaux, ["", "parcelle", "maison", "villa", "domus"])
	assert_eq(DonneesOuverture.OUVERTURES[0]["batiments"], ["route", "parcelle"])
	assert_eq(DonneesOuverture.OUVERTURES[4]["batiments"], ["ecole", "forum"])


func test_au_depart_seuls_chemin_et_terrain_sont_ouverts() -> void:
	assert_eq(ville.cadenas_ouverts, 0)
	assert_true(ReglesOuverture.est_ouvert(ville, "route"))
	assert_true(ReglesOuverture.est_ouvert(ville, "parcelle"))
	assert_false(ReglesOuverture.est_ouvert(ville, "puits"))
	assert_false(ReglesOuverture.est_ouvert(ville, "temple"))


func test_construire_un_batiment_ferme_est_refuse() -> void:
	var tresor := ville.tresor
	var verdict := ReglesVille.construire(ville, "puits", 3, 3)
	assert_false(verdict.ok)
	assert_eq(verdict.raison, Resultat.BATIMENT_FERME)
	assert_eq(ville.tresor, tresor)
	assert_eq(ReglesVille.cases_constructibles(ville, "puits", [Vector2i(3, 3)] as Array[Vector2i]).size(), 0)


func test_poser_un_terrain_ouvre_la_premiere_ouverture() -> void:
	assert_true(ReglesVille.construire(ville, "parcelle", 3, 3).ok)
	assert_eq(ville.cadenas_ouverts, 1)
	assert_true(ReglesOuverture.est_ouvert(ville, "puits"))
	assert_true(ReglesOuverture.est_ouvert(ville, "vigiles"))
	assert_false(ReglesOuverture.est_ouvert(ville, "temple"))


func test_plusieurs_ouvertures_d_un_coup() -> void:
	_maison(3, 3, "villa")
	ReglesOuverture.mettre_a_jour(ville)
	assert_eq(ville.cadenas_ouverts, 3)
	assert_true(ReglesOuverture.est_ouvert(ville, "thermes"))
	assert_false(ReglesOuverture.est_ouvert(ville, "ecole"))


func test_ne_se_referme_ni_apres_demolition_ni_apres_retour() -> void:
	assert_true(ReglesVille.construire(ville, "parcelle", 3, 3).ok)
	ReglesVille.annuler_la_derniere_action(ville)
	assert_eq(ville.cadenas_ouverts, 1, "Retour ne referme pas")
	_maison(4, 4, "maison")
	ReglesOuverture.mettre_a_jour(ville)
	ReglesVille.demolir(ville, 4, 4)
	assert_eq(ville.cadenas_ouverts, 2, "démolir ne referme pas")


func test_un_mois_qui_passe_ouvre_ce_que_les_habitations_meritent() -> void:
	_maison(3, 3, "parcelle")
	ReglesCarte.lire_case(ville.carte, 3, 3).maison.niveau = "maison"
	assert_eq(ville.cadenas_ouverts, 1)
	ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_gte(ville.cadenas_ouverts, 1)
	assert_eq(ville.cadenas_ouverts, ReglesOuverture.ouverture_meritee(ville) if ReglesOuverture.ouverture_meritee(ville) > 1 else 1)


func test_cadenas_ignores_ouvre_tout() -> void:
	ville.cadenas_ignores = true
	assert_true(ReglesOuverture.est_ouvert(ville, "forum"))


func test_la_sauvegarde_garde_les_cadenas_et_une_ancienne_les_recalcule() -> void:
	_maison(3, 3, "villa")
	ReglesOuverture.mettre_a_jour(ville)
	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))
	assert_eq(relue.cadenas_ouverts, 3)
	var donnees := Sauvegarde.vers_dictionnaire(ville)
	donnees.erase("cadenas_ouverts")
	assert_eq(Sauvegarde.depuis_dictionnaire(donnees).cadenas_ouverts, 3, "recalculé d'après la villa")


func test_les_batiments_du_tutoriel_sont_ouverts_a_temps() -> void:
	assert_true(ReglesVille.construire(ville, "parcelle", 3, 3).ok)
	for b in ["puits", "ferme", "grenier", "marche", "vigiles"]:
		assert_true(ReglesOuverture.est_ouvert(ville, b), b)
