extends "res://outils/capture_belle_ville.gd"
## Outil de contrôle (session « jouable », pas une partie du jeu) : les premières minutes d'une vraie partie, comme
## un joueur : un chemin, six habitations, un puits, puis deux mois. Une capture après chaque geste : on voit les
## premiers pas se cocher, le menu qui brille, les âmes qui attendent. Rien n'est sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_premieres_minutes.gd -- <dossier>

var _depart := Vector2i(-1, -1)


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://premieres_minutes"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void: _scene.changer_la_vitesse("pause"),
		func() -> void: _attendre(60),
		func() -> void: _capturer("0_seconde_0"),
		func() -> void: _poser_le_chemin(),
		func() -> void: _attendre(60),
		func() -> void: _capturer("1_chemin_trace"),
		func() -> void: _poser_les_habitations(),
		func() -> void: _attendre(60),
		func() -> void: _capturer("2_six_habitations"),
		func() -> void: _scene.passer_un_mois(),
		func() -> void: _attendre(30),
		func() -> void: _scene.passer_un_mois(),
		func() -> void: _attendre(90),
		func() -> void: _capturer("3_deux_mois_plus_tard"),
		func() -> void: quit(),
	]


func _poser(batiment: String, p: Vector2i) -> void:
	if ReglesVille.construire(_scene.ville, batiment, p.x, p.y).ok:
		_scene._cocher_les_premiers_pas(true)


func _poser_le_chemin() -> void:
	var attente: AmesEnAttente = _scene.dessin.find_children("*", "AmesEnAttente", true, false)[0]
	_depart = attente._case_de_terre_au_milieu()
	for dx in 5:
		_poser("route", _depart + Vector2i(dx, 0))
	_scene._rafraichir_en_trois_images()


func _poser_les_habitations() -> void:
	for dx in 3:
		_poser("parcelle", _depart + Vector2i(dx, -1))
		_poser("parcelle", _depart + Vector2i(dx, 1))
	_scene._rafraichir_en_trois_images()
