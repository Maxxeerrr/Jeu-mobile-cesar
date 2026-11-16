extends "res://outils/capture.gd"
## Outil de contrôle (nuit 4, pas une partie du jeu) : ouvre la fiche d'un marché, le met au repos, photographie.
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_repos.gd -- <dossier>

const CASE := Vector2i(20, 20)


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_repos"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _poser(),
		func() -> void: _scene.fiche.montrer(CASE.x, CASE.y),
		func() -> void: _attendre_images(20),
		func() -> void: _capturer("fiche_eveille"),
		func() -> void: _cliquer_bouton(_scene.fiche._bouton_repos),
		func() -> void: _attendre_images(30),
		func() -> void: _capturer("fiche_au_repos"),
	]


func _poser() -> void:
	_scene.ville.tresor = 100000
	_scene.ville.main_d_oeuvre_ignoree = true
	_scene.ville.cadenas_ignores = true
	ReglesVille.construire(_scene.ville, "marche", CASE.x, CASE.y)
	_scene.dessin.rafraichir()
	_scene.rafraichir_l_interface()
