extends GutTest
## La bulle du tutoriel à l'écran (audit du 2026-11-25) : « Quitter » demande un second clic et disparaît à la
## dernière étape, Entrée fait « Suivant », la barre du haut brille à son étape ; dans le vrai jeu (main.tscn),
## une étape à lire arrête le temps et une attente le relance, bouger la vue valide « La vue ».

var bulle: Tutoriel
var ville: Ville
var _suivants := 0
var _quittes := 0


func before_each() -> void:
	ville = ReglesTuto.creer_partie_de_tuto()
	bulle = Tutoriel.new()
	add_child_autofree(bulle)
	bulle.placer(1920.0 / 2.25, 30.0, 400.0)
	_suivants = 0
	_quittes = 0
	bulle.suivant_demande.connect(func() -> void: _suivants += 1)
	bulle.quitter_demande.connect(func() -> void: _quittes += 1)
	bulle.rafraichir(ville)


func _aller_a(id: String) -> void:
	for i in DonneesTuto.ETAPES.size():
		if DonneesTuto.ETAPES[i]["id"] == id:
			ville.tuto_etape = i
	bulle.rafraichir(ville)


func test_quitter_demande_un_second_clic() -> void:
	bulle._clic_sur_quitter()
	assert_eq(_quittes, 0, "le premier clic ne quitte pas")
	assert_true(bulle.quitter_attend_confirmation())
	bulle._clic_sur_quitter()
	assert_eq(_quittes, 1, "le second clic quitte")


func test_une_nouvelle_etape_desarme_quitter() -> void:
	bulle._clic_sur_quitter()
	_aller_a("camera")
	assert_false(bulle.quitter_attend_confirmation())
	bulle._clic_sur_quitter()
	assert_eq(_quittes, 0, "il faut de nouveau deux clics")


func test_quitter_est_cache_a_la_derniere_etape() -> void:
	assert_true(bulle.propose_quitter(), "proposé pendant le tuto")
	_aller_a("conseils")
	assert_false(bulle.propose_quitter(), "à la fin, « Terminer » suffit")
	_aller_a("roi")
	assert_true(bulle.propose_quitter(), "il revient avant la fin")


func test_entree_fait_suivant_seulement_aux_etapes_de_lecture() -> void:
	assert_true(bulle.suivant_au_clavier(), "« Bienvenue » se lit")
	assert_eq(_suivants, 1)
	_aller_a("route")
	assert_false(bulle.suivant_au_clavier(), "le chemin se pose, il ne se passe pas")
	assert_eq(_suivants, 1)


func test_entree_ne_fait_rien_quand_la_bulle_est_reduite() -> void:
	bulle._basculer_le_repli()
	assert_false(bulle.suivant_au_clavier())
	assert_eq(_suivants, 0)


func test_seule_l_etape_de_la_barre_montre_la_barre_du_haut() -> void:
	for e in DonneesTuto.ETAPES:
		assert_eq(Tutoriel.montre_la_barre_du_haut(e["id"]), e["id"] == "barre", e["id"])


func test_la_barre_du_haut_brille_puis_s_eteint() -> void:
	var haut := BarreDuHaut.new()
	add_child_autofree(haut)
	haut.montrer_pour_le_tuto(true)
	assert_true(haut.est_montree_par_le_tuto())
	assert_true(haut._bouton_impot.est_surligne(), "le bouton de l'impôt pulse")
	haut.montrer_pour_le_tuto(false)
	assert_false(haut.est_montree_par_le_tuto())
	assert_false(haut._bouton_impot.est_surligne())
	assert_eq(haut._oboles.modulate, Color.WHITE, "l'or reprend sa couleur")


# ─── dans le vrai jeu ───

var _sauvegarde_avant: bool


func before_all() -> void:
	_sauvegarde_avant = SceneJeu.sauvegarde_active
	SceneJeu.sauvegarde_active = false # ne jamais toucher à la vraie partie


func after_all() -> void:
	SceneJeu.sauvegarde_active = _sauvegarde_avant


func _scene_de_tuto() -> SceneJeu:
	var scene: SceneJeu = load("res://game/main.tscn").instantiate()
	add_child_autofree(scene)
	await wait_process_frames(3)
	scene.ville.est_un_tutoriel = true
	scene.ville.tuto_etape = 0
	return scene


func _rang(id: String) -> int:
	for i in DonneesTuto.ETAPES.size():
		if DonneesTuto.ETAPES[i]["id"] == id:
			return i
	return -1


func test_une_etape_a_lire_arrete_le_temps_et_une_attente_le_relance() -> void:
	var scene := await _scene_de_tuto()
	scene.ville.tuto_etape = _rang("marche")
	scene.ville.cadenas_ouverts = 9
	scene.changer_la_vitesse("x1")
	scene.ville.tuto_etape = _rang("fiche")
	scene._apres_un_changement_du_tuto()
	assert_eq(scene._vitesse, "pause", "« La fiche » se lit : le temps s'arrête")
	scene._tuto_suivant()
	assert_eq(ReglesTuto.etape_actuelle(scene.ville)["id"], "evoluer")
	assert_eq(scene._vitesse, "x2", "on attend que l'habitation grandisse : le temps repart")


func test_bouger_la_vue_valide_l_etape_de_la_vue() -> void:
	var scene := await _scene_de_tuto()
	scene._la_vue_a_bouge()
	assert_eq(ReglesTuto.etape_actuelle(scene.ville)["id"], "accueil", "pas à l'accueil")
	scene.ville.tuto_etape = _rang("camera")
	scene._la_vue_a_bouge()
	assert_eq(ReglesTuto.etape_actuelle(scene.ville)["id"], "route")


func test_l_etape_de_la_barre_fait_briller_la_barre_du_haut() -> void:
	var scene := await _scene_de_tuto()
	scene.ville.tuto_etape = _rang("barre")
	scene._rafraichir_le_tuto()
	assert_true(scene.barre_haut.est_montree_par_le_tuto())
	scene._tuto_suivant()
	assert_false(scene.barre_haut.est_montree_par_le_tuto(), "plus à l'étape suivante")


func test_la_lueur_de_la_barre_du_haut_bouge_vraiment() -> void:
	var haut := BarreDuHaut.new()
	add_child_autofree(haut)
	haut.montrer_pour_le_tuto(true)
	assert_true(haut.is_processing(), "la barre s'anime pendant l'étape")
	await wait_seconds(0.3)
	assert_ne(haut._oboles.modulate, Color.WHITE, "l'or brille")
	haut.montrer_pour_le_tuto(false)
	assert_false(haut.is_processing(), "plus d'animation après")
