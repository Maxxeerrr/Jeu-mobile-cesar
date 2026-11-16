extends "res://outils/capture.gd"
## Outil de contrôle (pas une partie du jeu) : le Colosse sur son îlot (2026-11-16), à 0, 2, 4 et 6 étages,
## en vue moyenne près de lui, puis une vue large. Rien n'est sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_colosse.gd -- <dossier>


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_colosse"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	var pres := Vector2i(0, 16)
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _scene.changer_la_vitesse("pause"),
		func() -> void: _molette(_point_de_case(pres), false, 6),
		func() -> void: _attendre_images(30),
	]
	for etages in [0, 2, 4, 6]:
		var e: int = etages
		_etapes.append(func() -> void: _scene.dessin.colosse.changer(e))
		_etapes.append(func() -> void: _attendre_images(10))
		_etapes.append(func() -> void: _capturer("colosse_%d_etages" % e))
	_etapes.append(func() -> void: _molette(_point_de_case(Vector2i(24, 24)), false, 8))
	_etapes.append(func() -> void: _attendre_images(30))
	_etapes.append(func() -> void: _capturer("colosse_vue_large"))
