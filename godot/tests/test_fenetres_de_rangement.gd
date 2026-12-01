extends GutTest
## 2026-12-01 : les fenêtres qui rangent l'information (Max : « toutes les infos sont à l'écran »), dans le vrai jeu
## (game/main.tscn chargé en entier). Rien n'est sauvegardé (sauvegarde coupée).

var _sauvegarde_avant: bool
var scene: SceneJeu


func before_all() -> void:
	_sauvegarde_avant = SceneJeu.sauvegarde_active
	SceneJeu.sauvegarde_active = false


func after_all() -> void:
	SceneJeu.sauvegarde_active = _sauvegarde_avant


func before_each() -> void:
	scene = load("res://game/main.tscn").instantiate()
	add_child_autofree(scene)
	await wait_process_frames(3)
	scene.proclamation.tout_effacer()
	scene.tutoriel.visible = false


## Trois cases d'herbe libres, retenues comme ruines : deux habitations et un puits.
func _des_ruines() -> Array[Vector2i]:
	var cases := AidesDeTest.positions_du_terrain(scene.ville.carte, "herbe", true)
	scene.ville.ruines = {cases[0]: "ferme", cases[5]: "parcelle", cases[10]: "parcelle"}
	scene.ville.tresor = 100000
	scene.ville.cadenas_ignores = true # une ruine vient toujours d'un bâtiment déjà ouvert
	scene.ville.terres_achetees.assign(DonneesTerres.TERRES)
	return [cases[0], cases[5], cases[10]]


func test_les_ruines_sont_rangees_par_sorte_le_plus_urgent_d_abord() -> void:
	_des_ruines()
	var sortes := FenetreDesRuines.par_sorte(scene.ville)
	assert_eq(sortes.size(), 2)
	assert_eq(sortes[0]["batiment"], "ferme", "la nourriture avant les maisons")
	assert_eq((sortes[1]["cases"] as Array).size(), 2)
	assert_eq(sortes[1]["cout"], 2 * ReglesVille.cout_de("parcelle"))


func test_le_bouton_de_l_alerte_ouvre_la_fenetre_et_arrete_le_temps() -> void:
	_des_ruines()
	scene.changer_la_vitesse("x1")
	scene.alertes.action_demandee.emit("ruines")
	await wait_process_frames(2)
	assert_true(scene.ruines_a_rebatir.est_ouverte())
	assert_eq(scene._vitesse, "pause")
	scene.ruines_a_rebatir.fermer()
	await wait_seconds(0.6)
	assert_eq(scene._vitesse, "x1", "le temps reprend à la fermeture")


func test_reconstruire_une_sorte_ne_rebatit_qu_elle() -> void:
	var cases := _des_ruines()
	scene.ouvrir_les_ruines()
	scene.ruines_a_rebatir.sorte_a_reconstruire.emit("ferme")
	await wait_process_frames(2)
	assert_eq(ReglesCarte.lire_case(scene.ville.carte, cases[0].x, cases[0].y).batiment, "ferme")
	assert_eq(scene.ville.ruines.size(), 2, "les habitations attendent")
	assert_true(scene.ruines_a_rebatir.est_ouverte(), "la fenêtre reste ouverte pour la suite")
	scene.ruines_a_rebatir.tout_reconstruire.emit()
	await wait_seconds(0.6)
	assert_true(scene.ville.ruines.is_empty())
	assert_false(scene.ruines_a_rebatir.est_ouverte(), "plus rien à rebâtir : elle se ferme")


func test_une_sorte_trop_chere_a_son_bouton_eteint() -> void:
	_des_ruines()
	scene.ville.tresor = 0
	scene.ouvrir_les_ruines()
	await wait_process_frames(1)
	var bouton := scene.ruines_a_rebatir.find_child("Reconstruire_ferme", true, false) as Bouton
	assert_not_null(bouton)
	assert_false(bouton.est_disponible())


func test_beaucoup_de_sortes_defilent_au_lieu_de_deborder() -> void:
	var cases := AidesDeTest.positions_du_terrain(scene.ville.carte, "herbe", true)
	var ids := ["parcelle", "ferme", "puits", "fontaine", "bassin", "marche", "grenier", "vigiles", "temple", "ecole", "theatre", "bains"]
	scene.ville.ruines = {}
	for i in ids.size():
		scene.ville.ruines[cases[i * 3]] = ids[i]
	scene.ouvrir_les_ruines()
	await wait_process_frames(2)
	assert_not_null(scene.ruines_a_rebatir.find_child("*ScrollContainer*", true, false))
	assert_lte(scene.ruines_a_rebatir.panneau.size.y, 480.0, "tient dans un écran 1280 × 720")


## 2026-12-01 : le panneau des objectifs du jeu n'est qu'un résumé ; « Tout voir » ouvre la fenêtre complète.
func test_le_panneau_du_jeu_est_un_resume_et_tout_voir_ouvre_la_fenetre() -> void:
	scene.ville.date = DateJeu.new(3, 2)
	scene.rafraichir_l_interface()
	await wait_process_frames(2)
	assert_true(scene.objectifs.resume)
	assert_null(scene.objectifs.find_child("FriseDesSceaux", true, false), "le Colosse n'est pas dans le résumé")
	var tout_voir := scene.objectifs.find_child("ToutVoir", true, false) as Bouton
	assert_not_null(tout_voir)
	scene.changer_la_vitesse("x1")
	tout_voir.pressed.emit()
	await wait_process_frames(2)
	assert_true(scene.fenetre_des_objectifs.est_ouverte())
	assert_eq(scene._vitesse, "pause")
	var complet := scene.fenetre_des_objectifs.panneau_complet
	assert_true(complet.dans_une_fenetre)
	assert_null(complet.find_child("ToutVoir", true, false))
	scene.fenetre_des_objectifs.fermer()
	await wait_seconds(0.6)
	assert_eq(scene._vitesse, "x1")


## 2026-12-01 (Max) : chaque menu ouvert met le jeu en pause ; il reprend comme il était à la fermeture.
func test_le_journal_ouvert_met_en_pause_et_le_temps_reprend_a_la_fermeture() -> void:
	scene.changer_la_vitesse("x2")
	scene.basculer_le_journal()
	await wait_process_frames(2)
	assert_true(scene.journal.fenetre_ouverte())
	assert_eq(scene._vitesse, "pause")
	scene.basculer_le_journal()
	await wait_process_frames(2)
	assert_eq(scene._vitesse, "x2", "reprend à la vitesse d'avant")


func test_une_fenetre_ouverte_en_pause_laisse_le_jeu_en_pause() -> void:
	scene.changer_la_vitesse("pause")
	scene.ouvrir_les_finances()
	await wait_process_frames(2)
	scene.finances.fermer()
	await wait_seconds(0.6)
	assert_eq(scene._vitesse, "pause")


func test_plus_de_deux_alertes_un_bouton_ouvre_la_fenetre_de_toutes_les_alertes() -> void:
	_des_ruines()
	scene.ville.mois_de_famine = 1
	scene.ville.mois_de_dette = 2
	scene.rafraichir_l_interface()
	await wait_process_frames(2)
	var bouton := scene.alertes.find_child("ToutesLesAlertes", true, false) as Bouton
	assert_not_null(bouton, "plus de 2 alertes : le bouton « +N »")
	scene.changer_la_vitesse("x1")
	bouton.pressed.emit()
	await wait_process_frames(2)
	assert_true(scene.fenetre_des_alertes.est_ouverte())
	assert_eq(scene._vitesse, "pause")
	assert_not_null(scene.fenetre_des_alertes.find_child("Alerte_ruines", true, false))
	# Le bouton « Reconstruire… » de la fenêtre ouvre la fenêtre des bâtiments détruits.
	(scene.fenetre_des_alertes.find_child("Alerte_ruines", true, false).find_child("Action", true, false) as Bouton).pressed.emit()
	await wait_process_frames(2)
	assert_true(scene.ruines_a_rebatir.est_ouverte())


## 2026-12-01 : les marques de danger ne couvrent plus la carte ; seulement celles de l'alerte regardée, un moment.
func test_les_marques_n_apparaissent_que_pour_l_alerte_regardee() -> void:
	_des_ruines()
	scene.rafraichir_l_interface()
	await wait_process_frames(2)
	assert_true(scene.dessin.marques_des_dangers.is_empty(), "rien tant qu'on ne regarde pas")
	scene.regarder_l_alerte("ruines", 10.0)
	assert_eq(scene.dessin.marques_des_dangers.size(), 3)
	scene.regarder_l_alerte("ruines", 0.0)
	scene._regard_jusqu_a = 0
	await wait_process_frames(2)
	assert_true(scene.dessin.marques_des_dangers.is_empty(), "le temps passé, elles s'effacent")


## Audit PC (2026-12-01) : « Nouvelle partie » dans l'aide ouvre la vraie fenêtre de confirmation.
func test_nouvelle_partie_dans_l_aide_demande_confirmation() -> void:
	scene.ouvrir_l_aide()
	await wait_process_frames(2)
	scene.aide._bouton_nouvelle_partie.pressed.emit()
	await wait_process_frames(2)
	assert_true(scene.confirmation.est_ouverte(), "une fenêtre « Effacer la partie en cours ? »")
	assert_eq(scene.aide._bouton_nouvelle_partie.text, "Nouvelle partie", "le bouton ne change plus de texte")


func _appui(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	return e


## Audit PC : les touches ouvrent les catégories, les objectifs et le journal.
func test_les_touches_ouvrent_les_categories_et_les_fenetres() -> void:
	scene._touche_du_clavier(_appui(KEY_N))
	await wait_process_frames(1)
	assert_true(scene.barre.a_une_categorie_ouverte(), "N ouvre la Nourriture")
	scene._touche_du_clavier(_appui(KEY_O))
	await wait_process_frames(2)
	assert_true(scene.fenetre_des_objectifs.est_ouverte(), "O ouvre les objectifs")
	scene._touche_du_clavier(_appui(KEY_O))
	await wait_seconds(0.6)
	assert_false(scene.fenetre_des_objectifs.est_ouverte(), "et les referme")
	scene._touche_du_clavier(_appui(KEY_J))
	await wait_process_frames(2)
	assert_true(scene.journal.fenetre_ouverte(), "J ouvre le journal")


## Nouvelles terres (REGLES.md, 23) : la touche T ouvre les terres du Roi ; « Acheter » lève la brume.
func test_t_ouvre_les_terres_et_acheter_leve_la_brume() -> void:
	scene.ville.date = DateJeu.new(4, 1)
	scene.ville.tresor = 50000
	scene.changer_la_vitesse("x1")
	scene._touche_du_clavier(_appui(KEY_T))
	await wait_process_frames(2)
	assert_true(scene.fenetre_des_terres.est_ouverte())
	assert_eq(scene._vitesse, "pause", "le temps s'arrête")
	var ligne := scene.fenetre_des_terres.find_child("Terre_nord", true, false)
	var acheter := ligne.find_child("Acheter", true, false) as Bouton
	assert_true(acheter.est_disponible())
	acheter.pressed.emit()
	await wait_process_frames(2)
	assert_eq(scene.ville.terres_achetees, ["nord"] as Array[String])
	assert_eq(scene.ville.tresor, 35000)
	assert_false(ReglesTerres.est_scellee(scene.ville, 20, 2))
	# La 2e attend l'an 5 : son bouton est éteint.
	var est := scene.fenetre_des_terres.find_child("Terre_est", true, false).find_child("Acheter", true, false) as Bouton
	assert_false(est.est_disponible())


func test_finances_mene_aux_terres() -> void:
	scene.ouvrir_les_finances()
	await wait_process_frames(2)
	var bouton := scene.finances.find_child("VoirLesTerres", true, false) as Bouton
	assert_not_null(bouton)
	bouton.pressed.emit()
	await wait_seconds(0.6)
	assert_true(scene.fenetre_des_terres.est_ouverte())
	assert_false(scene.finances.est_ouverte())


func test_le_roi_annonce_une_terre_a_vendre_au_debut_de_l_an_4() -> void:
	scene.ville.date = DateJeu.new(3, 12)
	scene.ville.tresor = 50000
	scene._annoncer_les_terres()
	scene.passer_un_mois()
	await wait_process_frames(3)
	var vu := false
	for m in scene.journal.messages:
		if String(m["texte"]).begins_with("Le Roi vend une nouvelle terre"):
			vu = true
	assert_true(vu)


## Nouvelles terres : une terre à vendre et payable s'affiche dans le panneau en bref, avec son bouton.
func test_le_panneau_montre_une_terre_a_vendre() -> void:
	scene.ville.date = DateJeu.new(4, 2)
	scene.ville.tresor = 50000
	scene.rafraichir_l_interface()
	await wait_process_frames(2)
	var bouton := scene.objectifs.find_child("VoirLesTerres", true, false) as Bouton
	assert_not_null(bouton)
	bouton.pressed.emit()
	await wait_process_frames(2)
	assert_true(scene.fenetre_des_terres.est_ouverte())
	scene.fenetre_des_terres.fermer()
	scene.ville.tresor = 1000
	scene.rafraichir_l_interface()
	await wait_process_frames(2)
	assert_null(scene.objectifs.find_child("VoirLesTerres", true, false), "pas assez d'or : rien ne s'affiche")
