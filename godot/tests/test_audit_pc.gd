extends GutTest
## Audit « héritage mobile » (2026-12-01, docs/AUDIT_PC.md) : ce qui change pour un jeu PC.

const CHEMIN_D_ESSAI: String = "user://test_reglages_audit_pc.cfg"


func after_each() -> void:
	if FileAccess.file_exists(CHEMIN_D_ESSAI):
		DirAccess.remove_absolute(CHEMIN_D_ESSAI)


func test_la_taille_de_l_interface_suit_le_choix_et_reste_lisible() -> void:
	assert_eq(Affichage.echelle_pour("moyenne", 1080), 1.75)
	assert_eq(Affichage.echelle_pour("petite", 1080), 1.5)
	assert_eq(Affichage.echelle_pour("grande", 1080), 2.25, "l'ancienne taille")
	assert_eq(Affichage.echelle_pour("moyenne", 1440), 1.75)
	# En 1280 × 720, un point ne descend pas sous 1,5 pixel : l'interface garde l'ancienne taille.
	assert_almost_eq(Affichage.echelle_pour("petite", 720), 2.25, 0.001)
	assert_eq(Affichage.echelle_pour("inconnue", 1080), 1.75, "une valeur abîmée : la taille par défaut")


func test_taille_de_l_interface_et_pause_hors_fenetre_sont_gardees() -> void:
	var r := Reglages.new()
	assert_eq(r.taille_interface, "moyenne")
	assert_true(r.pause_hors_fenetre)
	r.taille_interface = "petite"
	r.pause_hors_fenetre = false
	assert_eq(r.ecrire(CHEMIN_D_ESSAI), OK)
	var lu := Reglages.lire(CHEMIN_D_ESSAI)
	assert_eq(lu.taille_interface, "petite")
	assert_false(lu.pause_hors_fenetre)
	lu.retablir()
	assert_eq(lu.taille_interface, "moyenne")


func test_les_options_proposent_la_taille_de_l_interface() -> void:
	var r := Reglages.new()
	var f := Menus.options(r, null, func() -> void: pass, CHEMIN_D_ESSAI)
	add_child_autofree(f)
	var petite := f.find_child("Interface_petite", true, false) as Bouton
	assert_not_null(petite)
	petite.pressed.emit()
	assert_eq(r.taille_interface, "petite")
	assert_eq(Reglages.lire(CHEMIN_D_ESSAI).taille_interface, "petite", "enregistré tout de suite")
	assert_not_null(f.find_child("PauseHorsFenetre", true, false))


func test_un_batiment_nouveau_porte_un_point_d_or_jusqu_au_survol() -> void:
	var barre := BarreDeConstruction.new()
	add_child_autofree(barre)
	barre.marquer_nouveaux(["puits"] as Array[String])
	assert_true(barre.est_nouveau("puits"))
	var carte: Bouton = barre._boutons_batiment["puits"]
	assert_true((carte.find_child("PointNouveau", false, false) as Control).visible)
	var categorie := String(DonneesBatiments.BATIMENTS["puits"]["categorie"])
	assert_true((barre._boutons_categorie[categorie].find_child("PointNouveau", false, false) as Control).visible, "et son onglet")
	carte.mouse_entered.emit()
	assert_false(barre.est_nouveau("puits"))
	assert_false((barre._boutons_categorie[categorie].find_child("PointNouveau", false, false) as Control).visible)


func test_l_ouverture_de_batiments_ne_fait_plus_de_pastille() -> void:
	assert_eq(Journal.PRIORITE_DES_SORTES["ouverture"], FileDesNotifications.INFO)


func test_les_variations_des_habitants_et_de_la_nourriture_passent_dans_la_bulle() -> void:
	assert_eq(BarreDuHaut._avec_la_variation("Habitants : 1 200", 40, true), "Le mois dernier : +40\nHabitants : 1 200")
	assert_eq(BarreDuHaut._avec_la_variation("", -12, true), "Le mois dernier : −12")
	assert_eq(BarreDuHaut._avec_la_variation("x", 0, true), "x")


func _appui(code: Key) -> InputEventKey:
	var e := InputEventKey.new()
	e.keycode = code
	e.pressed = true
	return e


func test_chaque_categorie_et_chaque_fenetre_a_sa_touche() -> void:
	Raccourcis.installer()
	for nom in DonneesBatiments.CATEGORIES:
		assert_true(InputMap.has_action(Raccourcis.categorie(nom)), nom)
		assert_true(Raccourcis.NOM_DES_TOUCHES.has(nom))
	assert_true(_appui(KEY_B).is_action_pressed(Raccourcis.categorie("base")))
	assert_true(_appui(KEY_X).is_action_pressed(Raccourcis.DEMOLIR))
	assert_true(_appui(KEY_J).is_action_pressed(Raccourcis.JOURNAL))
	assert_true(_appui(KEY_O).is_action_pressed(Raccourcis.OBJECTIFS))
	# Aucune lettre de construction ne tombe sur Z Q S D ni W A S D (elles déplacent la carte).
	for nom: String in Raccourcis.TOUCHES_DES_CATEGORIES:
		assert_false(Raccourcis.TOUCHES_DES_CATEGORIES[nom] in [KEY_Z, KEY_Q, KEY_S, KEY_D, KEY_W, KEY_A, KEY_V, KEY_F])
