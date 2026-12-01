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
