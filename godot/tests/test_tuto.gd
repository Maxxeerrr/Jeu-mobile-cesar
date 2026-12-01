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


## Les positions de ces tests sont écrites sur le cœur de la carte (48 × 48) ; nouvelles terres : décalées de 8.
func _c(batiment: String, x: int, y: int) -> void:
	var p := Vector2i(x, y) + DonneesCarte.DECALAGE
	assert_true(ReglesVille.construire(ville, batiment, p.x, p.y).ok, "%s en (%d, %d)" % [batiment, x, y])


## Le texte d'une étape, espaces insécables remis en espaces simples (pour comparer).
func _texte(id: String) -> String:
	return Tutoriel.texte_de_l_etape(id).replace("\u00a0", " ")


func _id() -> String:
	return ReglesTuto.etape_actuelle(ville).get("id", "")


func _rang_de(id: String) -> int:
	for i in DonneesTuto.ETAPES.size():
		if DonneesTuto.ETAPES[i]["id"] == id:
			return i
	return -1


func _aller_a(id: String) -> void:
	for i in DonneesTuto.ETAPES.size():
		if DonneesTuto.ETAPES[i]["id"] == id:
			ville.tuto_etape = i
			# Sauter les étapes « route » et « maisons » : on ouvre les cadenas (REGLES.md, 18) comme l'aurait fait
			# le premier terrain posé dans une vraie partie.
			if i > _rang_de("maisons"):
				ville.cadenas_ouverts = maxi(ville.cadenas_ouverts, 1)
			return
	fail_test("étape inconnue : " + id)


# ─── les étapes ───

func test_les_etapes_sont_dans_le_bon_ordre() -> void:
	var ids := []
	for e in DonneesTuto.ETAPES:
		ids.append(e["id"])

	assert_eq(ids, ["accueil", "barre", "camera", "route", "maisons", "arrivee", "eau", "ble", "patience", "marche", "fiche", "evoluer", "vigiles", "quartiers", "roi", "terres", "illumines", "conseils"])


func test_chaque_etape_a_un_titre_et_un_texte_complet() -> void:
	for e in DonneesTuto.ETAPES:
		assert_ne(Tutoriel.titre_de_l_etape(e["id"]), e["id"], "titre de " + e["id"])
		var texte := _texte(e["id"])
		assert_gt(texte.length(), 40, "texte de " + e["id"])
		assert_false(texte.contains("%"), "un « %% » est resté dans le texte de " + e["id"])


func test_les_textes_donnent_les_vrais_chiffres_du_jeu() -> void:
	assert_true(_texte("barre").contains(Aide._milliers(DonneesBatiments.TRESOR_DE_DEPART).replace("\u00a0", " ")), "le trésor de départ")
	assert_true(_texte("patience").contains("9 travailleurs"), "ferme 6 + grenier 3")
	assert_true(_texte("patience").contains("18 habitants"), "la moitié travaille")
	assert_true(_texte("accueil").contains("10 ans"), "la durée du règne")
	assert_true(_texte("conseils").contains("score"), "le but")
	assert_true(_texte("roi").contains("Colosse"), "le Colosse")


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
	assert_eq(ReglesTuto.progression(ville), Vector2i(_rang_de("marche") + 1, DonneesTuto.ETAPES.size()))


# ─── ce qui fait avancer ───

func test_l_accueil_attend_qu_on_touche_suivant() -> void:
	assert_false(ReglesTuto.mettre_a_jour(ville))
	assert_eq(_id(), "accueil")

	ReglesTuto.suivant(ville)

	assert_eq(_id(), "barre")
	assert_false(ReglesTuto.mettre_a_jour(ville), "la barre du haut attend « Suivant »")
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

	ReglesCarte.lire_case(ville.carte, 22, 22).maison.niveau = "tente"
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
	ReglesCarte.lire_case(ville.carte, 22, 22).maison.niveau = "tente"
	ReglesTuto.mettre_a_jour(ville)
	assert_eq(_id(), "evoluer", "une tente ne suffit pas")

	ReglesCarte.lire_case(ville.carte, 22, 22).maison.niveau = "maison"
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
	assert_eq(_id(), "terres", "2026-12-01 : les nouvelles terres")
	ReglesTuto.suivant(ville)
	assert_eq(_id(), "illumines")
	ReglesTuto.suivant(ville)
	assert_eq(_id(), "conseils")


func test_l_etape_des_quartiers_donne_les_vrais_chiffres_et_le_remede() -> void:
	var texte := _texte("quartiers")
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
		ReglesCarte.lire_case(ville.carte, x + 8, 22).maison.niveau = "tente"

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
	assert_eq(_id(), "barre", "la barre du haut attend « Suivant »")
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
	var premiere := _tuto_a("route")
	assert_true(ReglesVille.construire(premiere, "route", 22, 23).ok)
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
		assert_lt(_texte(e["id"]).length(), 480, "texte court pour " + e["id"])


# ─── le plan imposé de la partie d'apprentissage (retour de testeur du 2026-11-24) ───

func _tuto_a(id: String) -> Ville:
	var tuto := ReglesTuto.creer_partie_de_tuto()
	while ReglesTuto.etape_actuelle(tuto)["id"] != id:
		ReglesTuto.suivant(tuto)
	return tuto


func test_hors_du_tuto_rien_n_est_impose() -> void:
	assert_false(ReglesTuto.plan_impose(ville), "une ville qui n'est pas la partie d'apprentissage")
	assert_true(ReglesTuto.pose_permise(ville, "route", 3, 3))
	assert_eq(ReglesTuto.cases_a_poser(ville), [] as Array[Dictionary])


func test_dans_le_tuto_on_ne_pose_rien_pendant_une_etape_de_lecture() -> void:
	var tuto := ReglesTuto.creer_partie_de_tuto()
	assert_eq(ReglesTuto.etape_actuelle(tuto)["id"], "accueil")
	var verdict := ReglesVille.peut_construire(tuto, "route", 22, 23)
	assert_false(verdict.ok)
	assert_eq(verdict.raison, Resultat.HORS_DU_TUTO)


func test_dans_le_tuto_on_pose_exactement_les_6_chemins_prevus() -> void:
	var tuto := _tuto_a("route")
	assert_eq(ReglesTuto.cases_a_poser(tuto).size(), 6)
	assert_false(ReglesVille.construire(tuto, "route", 22, 24).ok, "à côté du tracé : refusé")
	assert_false(ReglesVille.construire(tuto, "parcelle", 22, 22).ok, "pas encore les habitations")
	# Un long tracé ne pose que les cases prévues.
	var trace: Array[Vector2i] = []
	for x in range(10, 24):
		trace.append(Vector2i(x, 15) + DonneesCarte.DECALAGE)
	assert_eq(ReglesVille.construire_en_serie(tuto, "route", trace), 6, "6 chemins, pas un de plus")
	assert_eq(ReglesVille.compter_batiments(tuto, "route"), 6)
	assert_true(ReglesTuto.mettre_a_jour(tuto))
	assert_eq(ReglesTuto.etape_actuelle(tuto)["id"], "maisons")
	assert_false(ReglesVille.construire(tuto, "route", 28, 23).ok, "l'étape des chemins est finie")


func test_dans_le_tuto_on_ne_demolit_ni_ne_defait() -> void:
	var tuto := _tuto_a("route")
	assert_true(ReglesVille.construire(tuto, "route", 22, 23).ok)
	assert_eq(ReglesVille.peut_demolir(tuto, 22, 23).raison, Resultat.DEMOLITION_DU_TUTO)
	assert_false(ReglesVille.peut_annuler(tuto))
	assert_false(ReglesVille.annuler_la_derniere_action(tuto))
	assert_eq(ReglesVille.compter_batiments(tuto, "route"), 1)


func test_apres_le_tuto_tout_redevient_libre() -> void:
	var tuto := _tuto_a("conseils")
	ReglesTuto.suivant(tuto)
	assert_false(ReglesTuto.plan_impose(tuto))
	assert_true(ReglesVille.peut_construire(tuto, "route", 22, 24).ok)


func test_la_bulle_dit_ce_qui_bloque_pendant_l_attente() -> void:
	var tuto := _tuto_a("route")
	_suivre_le_tuto_jusqu_a(tuto, "patience")
	var lignes := Tutoriel.ce_qui_manque(tuto, "patience")
	assert_true(lignes[0].begins_with("Travailleurs : "), "les travailleurs, en chiffres")
	assert_true(lignes[1].begins_with(String(DonneesBatiments.BATIMENTS["ferme"]["nom"])), "l'état du potager")
	_suivre_le_tuto_jusqu_a(tuto, "evoluer")
	var texte := "\n".join(Tutoriel.ce_qui_manque(tuto, "evoluer"))
	assert_true(texte.contains("Nourriture :"), "la nourriture, besoin de la petite maison : " + texte)
	assert_true(texte.contains("Eau :"), "l'eau aussi")
	assert_eq(Tutoriel.ce_qui_manque(tuto, "route"), [] as Array[String], "rien à dire pendant une pose")


func _suivre_le_tuto_jusqu_a(tuto: Ville, id: String) -> void:
	var garde := 0
	while ReglesTuto.etape_actuelle(tuto).get("id", "") != id and garde < 80:
		garde += 1
		var etape := ReglesTuto.etape_actuelle(tuto)
		var a_poser := ReglesTuto.cases_a_poser(tuto)
		if etape.get("manuelle", false):
			ReglesTuto.suivant(tuto)
		elif not a_poser.is_empty():
			for c in a_poser:
				ReglesVille.construire(tuto, c["batiment"], c["case"].x, c["case"].y)
		else:
			ReglesTemps.passer_un_mois(tuto, Hasard.jamais())
		ReglesTuto.mettre_a_jour(tuto)
	assert_eq(ReglesTuto.etape_actuelle(tuto).get("id", ""), id)


## Joue la partie d'apprentissage comme un joueur qui suit la bulle : il pose les cases qui brillent, lance le
## temps quand il faut attendre, et touche « Suivant » sur les étapes de lecture. Rend le nombre de mois joués.
func _suivre_le_tuto(tuto: Ville, hasard: Callable) -> int:
	var mois := 0
	while ReglesTuto.est_actif(tuto) and mois < 48:
		var etape := ReglesTuto.etape_actuelle(tuto)
		var a_poser := ReglesTuto.cases_a_poser(tuto)
		if etape.get("manuelle", false):
			ReglesTuto.suivant(tuto)
		elif not a_poser.is_empty():
			for c in a_poser:
				assert_true(ReglesVille.construire(tuto, c["batiment"], c["case"].x, c["case"].y).ok,
						"%s en %s (étape %s)" % [c["batiment"], c["case"], etape["id"]])
		else:
			ReglesTemps.passer_un_mois(tuto, hasard)
			mois += 1
		ReglesTuto.mettre_a_jour(tuto)
	return mois


func test_en_suivant_les_cases_qui_brillent_on_finit_le_tuto() -> void:
	var tuto := ReglesTuto.creer_partie_de_tuto()
	var mois := _suivre_le_tuto(tuto, Hasard.jamais())
	assert_false(ReglesTuto.est_actif(tuto), "le tuto va au bout")
	assert_lt(mois, 24, "en moins de deux ans de jeu")
	assert_eq(tuto.fin, DonneesScenario.FIN_AUCUNE)
	assert_eq(ReglesVille.compter_batiments(tuto, "route"), 6)
	assert_eq(ReglesVille.compter_batiments(tuto, DonneesMaisons.BATIMENT_HABITATION), 6)


func test_le_tuto_guide_va_au_bout_avec_le_vrai_hasard() -> void:
	var finis := 0
	for graine in 10:
		seed(graine)
		var tuto := ReglesTuto.creer_partie_de_tuto()
		_suivre_le_tuto(tuto, Hasard.du_jeu())
		if not ReglesTuto.est_actif(tuto) and tuto.fin == DonneesScenario.FIN_AUCUNE:
			finis += 1
	gut.p("  → %d tutoriels guidés sur 10 vont au bout avec les imprévus" % finis)
	assert_gte(finis, 9)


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
		ReglesVille.construire(v, "route", x + 8, 23)
	for x in range(14, 20):
		ReglesVille.construire(v, "parcelle", x + 8, 22)
	ReglesVille.construire(v, "puits", 24, 20)
	ReglesVille.construire(v, "ferme", 19, 19)
	ReglesVille.construire(v, "grenier", 19, 17)

	var marche_pose := false
	var emeutes := 0
	for mois in 36:
		var rapport := ReglesTemps.passer_un_mois(v, hasard)
		emeutes += rapport["emeute"].size()
		var ferme := ReglesCarte.lire_case(v.carte, 19, 19)
		var grenier := ReglesCarte.lire_case(v.carte, 19, 17)
		if not marche_pose and ferme.batiment == "ferme" and grenier.batiment == "grenier" \
				and ferme.age >= 1 and not ferme.est_a_l_arret() and not grenier.est_a_l_arret():
			ReglesVille.construire(v, "marche", 26, 20)
			ReglesVille.construire(v, "vigiles", 22, 19)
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


# ─── audit du 2026-11-25 ───

func test_signaler_un_geste_ne_passe_que_l_etape_qui_le_demande() -> void:
	_aller_a("camera")
	assert_false(ReglesTuto.signaler(ville, "fiche"), "pas l'étape de la fiche")
	assert_eq(_id(), "camera")

	assert_true(ReglesTuto.signaler(ville, "camera"), "bouger la vue valide « La vue »")
	assert_eq(_id(), "route")
	assert_false(ReglesTuto.signaler(ville, "camera"), "une seule fois")

	_aller_a("fiche")
	assert_true(ReglesTuto.signaler(ville, "fiche"), "ouvrir une fiche valide « La fiche »")
	assert_eq(_id(), "evoluer")


func test_sans_tutoriel_signaler_ne_fait_rien() -> void:
	ville.tuto_etape = DonneesTuto.ETAPE_AUCUNE
	assert_false(ReglesTuto.signaler(ville, "camera"))
	assert_false(ReglesTuto.est_actif(ville))



func test_l_etape_des_quartiers_illumines_donne_les_chiffres_de_data() -> void:
	var texte := _texte("illumines")
	assert_true(texte.contains("%d services" % DonneesMaisons.SERVICES_POUR_UNE_MAISON_ALLUMEE), texte)
	assert_true(texte.contains("%d points" % DonneesQuartiers.POINTS_PAR_QUARTIER), texte)
	assert_true(texte.contains("touche V"), texte)
	assert_true(_texte("conseils").contains("quartiers illuminés"), "le score compte les quartiers")
	assert_true(_texte("conseils").contains(DonneesDifficulte.NOMS[DonneesDifficulte.DOUX]), "la difficulté pour apprendre")


## 2026-12-01 : l'étape des terres dit les vrais chiffres (combien de terres, dès quel an, la touche).
func test_l_etape_des_terres_donne_les_vrais_chiffres() -> void:
	var texte := _texte("terres")
	assert_true(texte.contains("%d terres" % DonneesTerres.TERRES.size()))
	assert_true(texte.contains("l'an %d" % DonneesTerres.PREMIER_AN))
	assert_true(texte.contains("Touche T"))

