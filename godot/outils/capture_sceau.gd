extends "res://outils/capture_hud.gd"
## Outil de contrôle (pas une partie du jeu), 2026-12-01 : le grand parchemin du Roi avec le sceau et la signature
## de Polydegmon, dans ses trois états (nouvel ordre : cire rouge ; ordre tenu : cire d'or ; raté : cire fêlée).
## Une photo pendant la chute du sceau, puis une fois posé. Rien n'est sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1280x720 -s outils/capture_sceau.gd -- <dossier>


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_sceau"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	var rate := AnnoncesDuRegne.exemple_de_jugement()
	rate["sceau"] = AnnoncesDuRegne.SCEAU_RATE
	_etapes = [
		func() -> void: root.content_scale_factor = Affichage.echelle_pour("moyenne", float(root.size.y)),
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _scene.changer_la_vitesse("pause"),
		func() -> void: _scene.montrer_le_parchemin(AnnoncesDuRegne.exemple_de_decret()),
		func() -> void: _attendre(14),
		func() -> void: _capturer_et_verifier("1_sceau_en_chute"),
		func() -> void: _attendre(40),
		func() -> void: _capturer_et_verifier("2_ordre_cire_rouge"),
		func() -> void: _scene.edit_du_roi.tout_effacer(),
		func() -> void: _scene.montrer_le_parchemin(AnnoncesDuRegne.exemple_de_jugement()),
		func() -> void: _attendre(50),
		func() -> void: _capturer_et_verifier("3_tenu_cire_d_or"),
		func() -> void: _scene.edit_du_roi.tout_effacer(),
		func() -> void: _scene.montrer_le_parchemin(rate),
		func() -> void: _attendre(50),
		func() -> void: _capturer_et_verifier("4_rate_cire_felee"),
		func() -> void: quit(),
	]
