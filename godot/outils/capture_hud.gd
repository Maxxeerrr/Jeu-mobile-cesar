extends "res://outils/capture_partie_jouee.gd"
## Outil de contrôle (pas une partie du jeu) : le HUD en pleine partie. Le joueur automatique joue
## jusqu'au mois 40, puis la scène fait passer quelques mois elle-même (le journal se remplit), et on
## photographie l'écran, panneau des objectifs ouvert. Rien n'est sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_hud.gd -- <dossier>


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_hud"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_plan = PlanDuJoueur.plan()
	_hasard = Hasard.du_jeu()
	seed(7)
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _scene.changer_la_vitesse("pause"),
		func() -> void: _jouer_jusqu_a(40),
		func() -> void: _scene.commandes.centrer_sur(Affichage.centre_sol(_centre_de_la_ville().x, _centre_de_la_ville().y)),
	]
	for i in 4:
		_etapes.append(func() -> void: _scene.passer_un_mois())
		_etapes.append(func() -> void: _attendre(20))
	_etapes.append(func() -> void: _ecarter_le_curseur())
	_etapes.append(func() -> void: _attendre(30))
	_etapes.append(func() -> void: _capturer("hud_partie"))
	_etapes.append(func() -> void: if not _scene.objectifs.visible: _scene.basculer_les_objectifs())
	_etapes.append(func() -> void: _attendre(10))
	_etapes.append(func() -> void: _capturer("hud_objectifs_ouverts"))
	_etapes.append(func() -> void: quit())
