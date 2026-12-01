extends SceneTree
## Outil de contrôle (pas une partie du jeu) : lance la partie d'apprentissage (bouton « Tutoriel ») et
## enregistre une capture de l'écran titre, puis de plusieurs étapes de la bulle (2026-11-21).
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_etapes_du_tuto.gd -- <dossier>

var _scene: SceneJeu
var _dossier: String
var _image: int = 0
var _etapes: Array[Callable] = []
var _attente: int = 0


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false # ne jamais toucher à la vraie partie
	SceneJeu.lancer_le_tuto = true
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_tuto"
	DirAccess.make_dir_recursive_absolute(_dossier)

	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)

	_attente = 40
	_etapes = [
		func() -> void: _scene.ecran_titre.montrer(false, _scene.get_viewport().get_visible_rect().size, "", true),
		func() -> void: _capturer("titre_premier_lancement"),
		func() -> void: _scene.ecran_titre.cacher(),
	]
	for id in ["accueil", "barre", "camera", "route", "maisons", "arrivee", "ble", "patience", "fiche", "quartiers", "roi", "terres", "illumines", "conseils"]:
		_etapes.append(_etape_du_tuto.bind(id))
		_etapes.append(_capturer.bind("tuto_" + id))
	_etapes.append(func() -> void: quit())


func _process(_delta: float) -> bool:
	if _attente > 0:
		_attente -= 1
		return false
	if _etapes.is_empty():
		return false
	var etape: Callable = _etapes.pop_front()
	etape.call()
	_attente = 20
	return false


func _etape_du_tuto(id: String) -> void:
	# Le parchemin d'exemple de l'étape du Roi est lu (fermé) avant l'étape suivante.
	_scene.edit_du_roi.tout_effacer()
	for i in DonneesTuto.ETAPES.size():
		if DonneesTuto.ETAPES[i]["id"] == id:
			_scene.ville.tuto_etape = i
	# Comme « Suivant » en jeu : l'étape du Roi montre ses exemples sur le parchemin (2026-12-01).
	_scene._apres_un_changement_du_tuto()
	_scene._rafraichir_le_tuto()


func _capturer(nom: String) -> void:
	_image += 1
	var chemin := "%s/%02d_%s.png" % [_dossier, _image, nom]
	root.get_texture().get_image().save_png(chemin)
	print("Capture : ", chemin)
