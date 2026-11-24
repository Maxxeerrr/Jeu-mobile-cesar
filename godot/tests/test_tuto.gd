extends GutTest
## Tests du tutoriel du début (session S12.1) : les étapes avancent quand le
## joueur fait ce qu'on lui demande, et l'ouverture enseignée donne une ville
## qui tient vraiment.

const FICHIER_TUTO_DE_TEST: String = "user://tutoriel_vu_de_test"

var ville: Ville


func before_each() -> void:
	ville = ReglesVille.creer_ville()
	ville.tuto_etape = 0


func after_each() -> void:
	Stockage.oublier_le_tuto(FICHIER_TUTO_DE_TEST)


func _c(batiment: String, x: int, y: int) -> void:
	assert_true(ReglesVille.construire(ville, batiment, x, y).ok, "%s en (%d, %d)" % [batiment, x, y])


func _id() -> String:
	return ReglesTuto.etape_actuelle(ville).get("id", "")


func _aller_a(id: String) -> void:
	for i in DonneesTuto.ETAPES.size():
		if DonneesTuto.ETAPES[i]["id"] == id:
			ville.tuto_etape = i
			# Sauter les étapes « route » et « maisons » : on ouvre les cadenas (REGLES.md, 18) comme l'aurait fait
			# le premier terrain posé dans une vraie partie.
			if i > 3:
				ville.cadenas_ouverts = maxi(ville.cadenas_ouverts, 1)
			return
	fail_test("étape inconnue : " + id)


# ─── les étapes ───

func test_les_etapes_sont_dans_le_bon_ordre() -> void:
	var ids := []
	for e in DonneesTuto.ETAPES:
		ids.append(e["id"])

	assert_eq(ids, ["accueil", "camera", "route", "maisons", "arrivee", "eau", "ble", "patience", "marche", "fiche", "evoluer", "vigiles", "quartiers", "roi", "conseils"])


func test_chaque_etape_a_un_titre_et_un_texte_complet() -> void:
	for e in DonneesTuto.ETAPES:
		assert_ne(Tutoriel.titre_de_l_etape(e["id"]), e["id"], "titre de " + e["id"])
		var texte := Tutoriel.texte_de_l_etape(e["id"])
		assert_gt(texte.length(), 40, "texte de " + e["id"])
		assert_false(texte.contains("%"), "un « %% » est resté dans le texte de " + e["id"])


func test_les_textes_donnent_les_vrais_chiffres_du_jeu() -> void:
	assert_true(Tutoriel.texte_de_l_etape("accueil").contains(str(DonneesBatiments.TRESOR_DE_DEPART)), "le trésor de départ")
	assert_true(Tutoriel.texte_de_l_etape("patience").contains("9 travailleurs"), "ferme 6 + grenier 3")
	assert_true(Tutoriel.texte_de_l_etape("patience").contains("18 habitants"), "la moitié travaille")
	assert_true(Tutoriel.texte_de_l_etape("accueil").contains("10 ans"), "la durée du règne")
	assert_true(Tutoriel.texte_de_l_etape("conseils").contains("score"), "le but")
	assert_true(Tutoriel.texte_de_l_etape("roi").contains("Colosse"), "le Colosse")


func test_sans_tutoriel_il_n_y_a_pas_d_etape() -> void:
	ville.tuto_etape = DonneesTuto.ETAPE_AUCUNE

	assert_false(ReglesTuto.est_actif(ville))
	assert_eq(ReglesTuto.etape_actuelle(ville), {})
	assert_false(ReglesTuto.mettre_a_jour(ville))


func test_une_ville_d_essai_n_a_pas_de_tutoriel() -> void:
	assert_false(ReglesTuto.est_actif(AidesDeTest.ville_d_essai()))


func test_la_progression_donne_l_etape_sur_le_total() -> void:
	assert_eq(ReglesTuto.progression(ville), Vector2i(1, DonneesTuto.ETAPES.size()))

	_aller_a("marche")
	assert_eq(ReglesTuto.progression(ville), Vector2i(9, DonneesTuto.ETAPES.size()))


# ─── ce qui fait avancer ───

func test_l_accueil_attend_qu_on_touche_suivant() -> void:
	assert_false(ReglesTuto.mettre_a_jour(ville))
	assert_eq(_id(), "accueil")

	ReglesTuto.suivant(ville)

	assert_eq(_id(), "camera")
	assert_false(ReglesTuto.mettre_a_jour(ville), "la vue attend « Suivant »")
	ReglesTuto.suivant(ville)
	assert_eq(_id(), "route")


func test_la_route_se_valide_a_6_cases_pas_a_5() -> void:
	_aller_a("route")
	for x in range(14, 19):
		_c("route", x, 15)

	assert_false(ReglesTuto.mettre_a_jour(ville))
	assert_eq(_id(), "route")
	assert_eq(ReglesTuto.avancement(ville, ReglesTuto.etape_actuelle(ville)), Vector2i(5, 6))

	_c("route", 19, 15)
	assert_true(ReglesTuto.mettre_a_jour(ville))
	assert_eq(_id(), "maisons")


func test_les_maisons_se_valident_a_6() -> void:
	_aller_a("maisons")
	for x in range(14, 19):
		_c("parcelle", x, 14)
	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "maisons")

	_c("parcelle", 19, 14)
	ReglesTuto.mettre_a_jour(ville)

	assert_eq(_id(), "arrivee")


func test_l_arrivee_attend_un_premier_abri_de_brume() -> void:
	_aller_a("arrivee")
	_c("route", 14, 15)
	_c("parcelle", 14, 14)
	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "arrivee", "une habitation vide ne suffit pas")

	ReglesCarte.lire_case(ville.carte, 14, 14).maison.niveau = "tente"
	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "eau")


func test_n_importe_quelle_source_d_eau_valide_l_etape_eau() -> void:
	for batiment in ["puits", "fontaine", "bassin"]:
		ville = ReglesVille.creer_ville()
		ville.tuto_etape = 0
		_aller_a("eau")
		_c(batiment, 16, 12)

		ReglesTuto.mettre_a_jour(ville)

		assert_eq(_id(), "ble", "avec un " + batiment)


func test_le_ble_demande_une_ferme_ET_un_grenier() -> void:
	_aller_a("ble")
	_c("ferme", 11, 11)
	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "ble")

	_c("grenier", 11, 9)
	ReglesTuto.mettre_a_jour(ville)

	assert_eq(_id(), "patience")


func test_la_patience_attend_que_ferme_et_grenier_tournent() -> void:
	_aller_a("ble")
	_c("ferme", 11, 11)
	_c("grenier", 11, 9)
	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "patience")

	# Sans habitant : les deux bâtiments sont à l'arrêt, même après des mois.
	for i in 3:
		ReglesTemps.passer_un_mois(ville, Hasard.jamais())
		ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "patience", "à l'arrêt : l'étape ne se valide pas")


func test_la_patience_se_valide_quand_ils_tournent() -> void:
	_aller_a("route")
	for x in range(14, 20):
		_c("route", x, 15)
		_c("parcelle", x, 14)
	_c("puits", 16, 12)
	_c("ferme", 11, 11)
	_c("grenier", 11, 9)
	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "arrivee", "les habitations sont encore vides")

	var mois := 0
	while (_id() == "arrivee" or _id() == "patience") and mois < 12:
		ReglesTemps.passer_un_mois(ville, Hasard.jamais())
		ReglesTuto.mettre_a_jour(ville)
		mois += 1

	assert_eq(_id(), "marche")
	assert_lt(mois, 8, "quelques mois suffisent")


func test_marche_vigiles_et_evolution() -> void:
	_aller_a("marche")
	_c("marche", 18, 12)
	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "fiche", "la fiche attend « Suivant »")
	ReglesTuto.suivant(ville)
	assert_eq(_id(), "evoluer")

	_c("parcelle", 14, 14)
	ReglesCarte.lire_case(ville.carte, 14, 14).maison.niveau = "tente"
	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "evoluer", "une tente ne suffit pas")

	ReglesCarte.lire_case(ville.carte, 14, 14).maison.niveau = "maison"
	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "vigiles")

	_c("vigiles", 14, 11)
	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "quartiers", "l'étape des quartiers serrés attend « Suivant »")

	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "quartiers", "elle ne passe pas toute seule")
	ReglesTuto.suivant(ville)
	assert_eq(_id(), "roi")
	ReglesTuto.suivant(ville)
	assert_eq(_id(), "conseils")


func test_l_etape_des_quartiers_donne_les_vrais_chiffres_et_le_remede() -> void:
	var texte := Tutoriel.texte_de_l_etape("quartiers")
	assert_true(texte.contains("%d habitations" % DonneesImprevus.VOISINES_POUR_UN_QUARTIER_DENSE), "le seuil d'un quartier serré")
	assert_true(texte.contains(String(DonneesBatiments.BATIMENTS["thermes"]["nom"])), "le bâtiment qui protège")
	assert_true(texte.contains("bandeau"), "où regarder")


func test_plusieurs_etapes_deja_faites_sont_sautees_d_un_coup() -> void:
	_aller_a("route")
	for x in range(14, 20):
		_c("route", x, 15)
		_c("parcelle", x, 14)
	_c("puits", 16, 12)
	for x in range(14, 20):
		ReglesCarte.lire_case(ville.carte, x, 14).maison.niveau = "tente"

	ReglesTuto.mettre_a_jour(ville)

	assert_eq(_id(), "ble", "route, maisons, arrivée et eau sont déjà faites")


func test_les_conseils_finissent_le_tutoriel() -> void:
	_aller_a("conseils")

	ReglesTuto.suivant(ville)

	assert_false(ReglesTuto.est_actif(ville))
	assert_eq(ville.tuto_etape, DonneesTuto.ETAPE_AUCUNE)


func test_passer_l_etape_marche_a_chaque_etape() -> void:
	_aller_a("eau")

	ReglesTuto.suivant(ville)

	assert_eq(_id(), "ble")


func test_quitter_arrete_le_tutoriel() -> void:
	_aller_a("ble")

	ReglesTuto.quitter(ville)

	assert_false(ReglesTuto.est_actif(ville))


func test_relancer_repart_du_debut_et_saute_ce_qui_est_fait() -> void:
	ville.tuto_etape = DonneesTuto.ETAPE_AUCUNE
	for x in range(14, 20):
		_c("route", x, 15)

	ReglesTuto.relancer(ville)

	assert_eq(_id(), "accueil", "l'accueil attend toujours le joueur")
	ReglesTuto.suivant(ville)
	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "camera", "la vue attend « Suivant »")
	ReglesTuto.suivant(ville)
	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "maisons", "la route est déjà posée")


# ─── la partie d'apprentissage (2026-11-21) ───

func test_la_partie_de_tuto_est_neuve_et_commence_a_l_accueil() -> void:
	var tuto := ReglesTuto.creer_partie_de_tuto()
	assert_true(tuto.est_un_tutoriel)
	assert_eq(ReglesTuto.etape_actuelle(tuto)["id"], "accueil")
	assert_eq(tuto.numero_de_carte, DonneesTuto.CARTE_DU_TUTO)
	assert_eq(tuto.tresor, DonneesBatiments.TRESOR_DE_DEPART)
	assert_eq(ReglesMaisons.population(tuto), 0)


func test_la_partie_de_tuto_se_relance_a_neuf() -> void:
	var premiere := ReglesTuto.creer_partie_de_tuto()
	assert_true(ReglesVille.construire(premiere, "route", 14, 15).ok)
	var seconde := ReglesTuto.creer_partie_de_tuto()
	assert_eq(ReglesVille.compter_batiments(seconde, "route"), 0, "chaque relance repart d'une ville vide")


func test_une_vraie_partie_n_est_pas_un_tutoriel() -> void:
	assert_false(ReglesVille.creer_ville().est_un_tutoriel)
	assert_eq(ReglesVille.creer_ville().tuto_etape, DonneesTuto.ETAPE_AUCUNE, "une vraie partie ne lance plus le tuto")


func test_chaque_etape_a_une_action_et_les_etapes_a_faire_un_pourquoi() -> void:
	for e in DonneesTuto.ETAPES:
		assert_gt(Tutoriel.action_de_l_etape(e["id"]).length(), 20, "action de " + e["id"])
		if not e.get("manuelle", false):
			assert_ne(Tutoriel.pourquoi_de_l_etape(e["id"]), "", "pourquoi de " + e["id"])
		assert_lt(Tutoriel.texte_de_l_etape(e["id"]).length(), 480, "texte court pour " + e["id"])


# ─── la sauvegarde et le fichier « déjà vu » ───

func test_l_etape_survit_a_la_sauvegarde() -> void:
	_aller_a("ble")

	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))

	assert_eq(relue.tuto_etape, ville.tuto_etape)


func test_une_sauvegarde_d_avant_le_tutoriel_n_en_lance_pas() -> void:
	var donnees := Sauvegarde.vers_dictionnaire(ville)
	donnees.erase("tuto_etape")

	var relue := Sauvegarde.depuis_dictionnaire(donnees)

	assert_eq(relue.tuto_etape, DonneesTuto.ETAPE_AUCUNE)


func test_refuse_une_etape_de_tutoriel_illisible() -> void:
	var donnees := Sauvegarde.vers_dictionnaire(ville)
	donnees["tuto_etape"] = "trois"

	assert_null(Sauvegarde.depuis_dictionnaire(donnees))
	assert_push_error_count(1)


func test_le_tutoriel_vu_se_retient() -> void:
	assert_false(Stockage.tuto_deja_vu(FICHIER_TUTO_DE_TEST))

	Stockage.marquer_tuto_vu(FICHIER_TUTO_DE_TEST)

	assert_true(Stockage.tuto_deja_vu(FICHIER_TUTO_DE_TEST))

	Stockage.oublier_le_tuto(FICHIER_TUTO_DE_TEST)
	assert_false(Stockage.tuto_deja_vu(FICHIER_TUTO_DE_TEST))


# ─── l'ouverture enseignée tient vraiment ───

## Joue l'ouverture du tutoriel à la lettre (mêmes cases que dans
## outils/_ouverture : route, 6 maisons, puits, ferme et grenier près de la
## ville, marché puis vigiles quand la ferme tourne) et rend la ville au bout
## de 36 mois, avec le nombre d'émeutes.
func _jouer_l_ouverture(hasard: Callable) -> Dictionary:
	var v := ReglesVille.creer_ville()
	for x in range(14, 20):
		ReglesVille.construire(v, "route", x, 15)
	for x in range(14, 20):
		ReglesVille.construire(v, "parcelle", x, 14)
	ReglesVille.construire(v, "puits", 16, 12)
	ReglesVille.construire(v, "ferme", 11, 11)
	ReglesVille.construire(v, "grenier", 11, 9)

	var marche_pose := false
	var emeutes := 0
	for mois in 36:
		var rapport := ReglesTemps.passer_un_mois(v, hasard)
		emeutes += rapport["emeute"].size()
		var ferme := ReglesCarte.lire_case(v.carte, 11, 11)
		var grenier := ReglesCarte.lire_case(v.carte, 11, 9)
		if not marche_pose and ferme.batiment == "ferme" and grenier.batiment == "grenier" \
				and ferme.age >= 1 and not ferme.est_a_l_arret() and not grenier.est_a_l_arret():
			ReglesVille.construire(v, "marche", 18, 12)
			ReglesVille.construire(v, "vigiles", 14, 11)
			marche_pose = true

	return {"ville": v, "emeutes": emeutes, "marche_pose": marche_pose}


func test_l_ouverture_du_tutoriel_donne_une_ville_qui_tient_sans_hasard() -> void:
	var resultat := _jouer_l_ouverture(Hasard.jamais())
	var v: Ville = resultat["ville"]

	assert_true(resultat["marche_pose"], "la ferme finit par tourner")
	assert_eq(v.fin, DonneesScenario.FIN_AUCUNE)
	assert_eq(resultat["emeutes"], 0)
	assert_eq(ReglesMaisons.population(v), 72, "6 maisons de 12 habitants")
	assert_gt(v.tresor, 1000, "l'argent ne manque pas")
	assert_eq(v.mois_de_famine, 0)


func test_l_ouverture_du_tutoriel_tient_dans_la_plupart_des_parties_avec_le_vrai_hasard() -> void:
	# 20 parties avec des incendies, crues… (graines fixées : toujours les mêmes).
	var viables := 0
	for graine in 20:
		seed(graine)
		var resultat := _jouer_l_ouverture(Hasard.du_jeu())
		var v: Ville = resultat["ville"]
		if v.fin == DonneesScenario.FIN_AUCUNE and resultat["emeutes"] == 0 and ReglesMaisons.population(v) >= 60:
			viables += 1

	gut.p("  → %d parties sur 20 tiennent 3 ans en suivant le tutoriel" % viables)
	assert_gte(viables, 14, "au moins 70 %% des parties")
