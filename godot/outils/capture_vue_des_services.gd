extends "res://outils/capture_jouable.gd"
## Outil de contrôle (session « jouable », J2.3) : la vue des services. Le joueur automatique joue 30 mois, puis on
## montre l'eau, puis les loisirs (comme un clic sur leur bouton), et on photographie.
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_vue_des_services.gd -- <dossier>


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://vue_des_services"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_hasard = Hasard.du_jeu()
	seed(1)
	_etapes = [
		func() -> void: _commencer_comme_une_vraie_partie(),
		func() -> void: _scene.proclamation.tout_effacer(),
		func() -> void: _jouer_jusqu_au_mois(30),
		func() -> void: _cadrer_la_ville(5),
		func() -> void: _scene._montrer_le_service("eau"),
		func() -> void: _attendre(60),
		func() -> void: _capturer("service_eau"),
		func() -> void: _scene._montrer_le_service("divertissement"),
		func() -> void: _attendre(30),
		func() -> void: _capturer("service_loisirs"),
		func() -> void: quit(),
	]
