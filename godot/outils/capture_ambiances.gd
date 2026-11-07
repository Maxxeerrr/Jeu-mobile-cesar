extends "res://outils/capture_belle_ville.gd"
## Outil de contrôle (pas une partie du jeu) : G4 « ambiances ». Compose la belle ville, met le jeu
## en pause, puis photographie les quatre lumières de l'année, les quatre météos, la barque du
## passeur et les âmes qui arrivent. Rien n'est sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_ambiances.gd -- <dossier>


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_ambiances"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _composer(),
		func() -> void: _attendre(120),
		func() -> void: _molette(_point_de_case(CENTRE), false, 10),
		func() -> void: _molette(_point_de_case(CENTRE), true, 3),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _meteo(""),
		func() -> void: _mois(2),
		func() -> void: _attendre(40),
		func() -> void: _capturer("lumiere_brume_claire"),
		func() -> void: _mois(5),
		func() -> void: _attendre(20),
		func() -> void: _capturer("lumiere_crepuscule"),
		func() -> void: _mois(8),
		func() -> void: _attendre(20),
		func() -> void: _capturer("lumiere_nuit_des_ames"),
		func() -> void: _mois(11),
		func() -> void: _attendre(20),
		func() -> void: _capturer("lumiere_aube_pale"),
		func() -> void: _mois(2),
		func() -> void: _meteo("cendres"),
		func() -> void: _attendre(120),
		func() -> void: _capturer("meteo_cendres"),
		func() -> void: _meteo("brume"),
		func() -> void: _attendre(240),
		func() -> void: _capturer("meteo_brume"),
		func() -> void: _meteo("cristaux"),
		func() -> void: _attendre(120),
		func() -> void: _capturer("meteo_cristaux"),
		func() -> void: _meteo("eclairs"),
		func() -> void: _attendre(10),
		func() -> void: _eclair(),
		func() -> void: _attendre(2),
		func() -> void: _capturer("meteo_eclair"),
		func() -> void: _meteo(""),
		func() -> void: _attendre(400),
		func() -> void: _passeur(),
		func() -> void: _molette(_point_de_la_barque(), true, 6),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _attendre(20),
		func() -> void: _capturer("barque_du_passeur"),
		func() -> void: _molette(_point_de_case(CENTRE), false, 10),
		func() -> void: _molette(_point_de_case(CENTRE), true, 6),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _ames(),
		func() -> void: _attendre(75),
		func() -> void: _capturer("ames_qui_arrivent"),
		func() -> void: quit(),
	]


func _mois(mois: int) -> void:
	_scene.ville.date.mois = mois


func _meteo(sorte: String) -> void:
	_scene.dessin.meteo.changer(sorte)


func _eclair() -> void:
	_scene.dessin.meteo.eclair = 1.0


func _passeur() -> void:
	var passeur: Passeur = _scene.dessin.passeur
	passeur._avancement = passeur._chemin.size() * 0.62


func _point_de_la_barque() -> Vector2:
	var passeur: Passeur = _scene.dessin.passeur
	return _point_de_case(passeur._chemin[int(passeur._avancement)])


func _ames() -> void:
	var arrivee: ArriveeDesAmes = _scene.dessin.arrivee_des_ames
	arrivee._habitants.clear()
	arrivee._population = maxi(0, arrivee._population - 200)
	arrivee.rafraichir()
