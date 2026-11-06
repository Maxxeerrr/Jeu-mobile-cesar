extends "res://outils/capture.gd"
## Outil de contrôle (pas une partie du jeu) : joue dix ans dans la vraie scène, avec le vrai
## hasard (incendies, crues, épidémies, éboulements, ruines…), en posant des bâtiments au fil
## des mois, et enregistre trois captures. Sert à repérer une erreur d'exécution dans l'affichage :
## on regarde ensuite si la sortie contient « ERROR » ou « SCRIPT ERROR ».
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/endurance.gd -- <dossier>

const MOIS_A_JOUER: int = 120
var _mois: int = 0
var _en_jeu := false


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _poser_une_ville(),
		func() -> void: _en_jeu = true,
	]


func _process(_delta: float) -> bool:
	if _attente > 0:
		_attente -= 1
		return false
	if not _etapes.is_empty():
		var etape: Callable = _etapes.pop_front()
		etape.call()
		_attente = 6
		return false
	if _en_jeu:
		_mois += 1
		# Du hasard pour de vrai : on remet le hasard du jeu.
		_scene.hasard = Hasard.du_jeu()
		if _mois % 4 == 0:
			_poser_au_hasard()
		_scene.passer_un_mois()
		if _mois == 1 or _mois == 60 or _mois == MOIS_A_JOUER:
			_capturer("mois_%d" % _mois)
		if _mois >= MOIS_A_JOUER:
			var ville := _scene.ville
			print("Fin : an %d, %d âmes, %d oboles, %d bâtiments, fin=%s" % [ville.date.an, ReglesMaisons.population(ville), ville.tresor,
					ville.carte.cases.filter(func(c: Case) -> bool: return c.batiment != Case.AUCUN_BATIMENT).size(), ville.fin])
			quit()
	return false


## Pose un bâtiment au hasard sur une case libre (route, habitation ou service).
func _poser_au_hasard() -> void:
	var ville := _scene.ville
	ville.tresor = maxi(ville.tresor, 3000)
	var choix := ["route", "parcelle", "parcelle", "puits", "marche", "ferme", "grenier", "temple", "vigiles", "fontaine"]
	for essai in 6:
		var x := randi() % ville.carte.largeur
		var y := randi() % ville.carte.hauteur
		if ReglesVille.construire(ville, choix[randi() % choix.size()], x, y).ok:
			break
	_scene.dessin.rafraichir()
