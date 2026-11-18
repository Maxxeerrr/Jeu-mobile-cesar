extends "res://outils/capture_partie_jouee.gd"
## Outil de contrôle (pas une partie du jeu) : un massif de rochers, avant puis après l'avoir déblayé
## avec « Démolir » (REGLES.md, 1.1), en passant par la scène comme un vrai clic. Rien n'est sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_rocher.gd -- <dossier>

var _rochers: Array[Vector2i] = []


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_rocher"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _scene.changer_la_vitesse("pause"),
		func() -> void: _trouver_un_massif(),
		func() -> void: _scene.commandes.centrer_sur(Affichage.centre_sol(_rochers[0].x, _rochers[0].y)),
		func() -> void: _molette(_point_de_case(_rochers[0]), true, 4),
		func() -> void: _scene.commandes.centrer_sur(Affichage.centre_sol(_rochers[0].x, _rochers[0].y)),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _attendre(30),
		func() -> void: _capturer("rochers_avant"),
		func() -> void: _scene.barre._choisir(BarreDeConstruction.DEMOLIR),
		func() -> void: _scene.viser(_rochers[0].x, _rochers[0].y),
		func() -> void: _attendre(10),
		func() -> void: _capturer("apercu_deblayer"),
		func() -> void: _deblayer_tout(),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _attendre(30),
		func() -> void: _capturer("rochers_apres"),
		func() -> void: print("tresor ", _scene.ville.tresor, " cases ", _rochers.size()),
		func() -> void: quit(),
	]


## Le premier massif de la carte : toutes les cases de rocher autour de la première trouvée.
func _trouver_un_massif() -> void:
	var carte := _scene.ville.carte
	var premier := AidesDeTest.premiere_case(carte, "rocher")
	for y in range(premier.y - 2, premier.y + 4):
		for x in range(premier.x - 3, premier.x + 4):
			if ReglesCarte.est_dans_la_carte(carte, x, y) and ReglesCarte.lire_case(carte, x, y).terrain == "rocher":
				_rochers.append(Vector2i(x, y))


func _deblayer_tout() -> void:
	for p in _rochers:
		_scene.viser(p.x, p.y)
		_scene.valider()
