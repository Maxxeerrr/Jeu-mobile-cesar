extends "res://outils/capture.gd"
## Outil de contrôle (pas une partie du jeu) : ouvre une partie neuve sur un numéro de carte (REGLES.md, section 19)
## et la photographie en vue large. Rien n'est sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_carte.gd -- <dossier> <numéro>


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_cartes"
	var numero := int(arguments[1]) if arguments.size() > 1 else 1
	DirAccess.make_dir_recursive_absolute(_dossier)
	SceneJeu.numero_de_carte_voulu = numero
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _scene.changer_la_vitesse("pause"),
		func() -> void: _molette(_point_de_case(Vector2i(24, 24)), false, 8),
		func() -> void: _attendre_images(40),
		func() -> void: _capturer("carte_%d" % numero),
	]
