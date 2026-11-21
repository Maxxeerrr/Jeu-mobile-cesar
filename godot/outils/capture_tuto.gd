extends "res://outils/capture.gd"
## Outil de contrôle (pas une partie du jeu) : une toute première partie, avec le tutoriel,
## pour voir le bouton qui pulse (étapes « route » puis « maisons »).
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_tuto.gd -- <dossier>

func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	# Une partie neuve avec le tutoriel : on le démarre à la main (le jeu ne le fait que pour une vraie première partie).
	root.add_child(_scene)
	_attente = 40
	_etapes = [
		func() -> void: _scene.ville.tuto_etape = 0,
		func() -> void: _scene._rafraichir_le_tuto(),
		func() -> void: _capturer("etape_accueil"),
		func() -> void: _scene._tuto_suivant(),
		func() -> void: _scene._tuto_suivant(), # 2026-11-21 : l'étape « Regarder la carte » vient avant le chemin
		func() -> void: _scene._rafraichir_le_tuto(),
		func() -> void: _capturer("etape_route_categorie_qui_pulse"),
		func() -> void: _cliquer_bouton(_scene.barre._boutons_categorie["base"]),
		func() -> void: _scene._rafraichir_le_tuto(),
		func() -> void: pass,
		func() -> void: pass,
		func() -> void: pass,
		func() -> void: pass,
		func() -> void: _capturer("etape_route_bouton_qui_pulse"),
		func() -> void: quit(),
	]
