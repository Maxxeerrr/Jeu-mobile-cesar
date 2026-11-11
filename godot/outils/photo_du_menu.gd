extends SceneTree
## Outil de contrôle (pas une partie du jeu) : ouvre le jeu, attend le menu principal et le photographie.
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/photo_du_menu.gd -- <fichier.png>

var _images := 0
var _scene: Node


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)


func _process(_delta: float) -> bool:
	_images += 1
	if _images == 40:
		# La sauvegarde étant coupée, le menu ne s'ouvre pas seul : on l'ouvre comme au retour de la pause.
		_scene._au_dessus(_scene.ecran_titre)
		_scene.ecran_titre.montrer(true, root.get_visible_rect().size, "An 3, mois 7\n412 âmes · 1280 oboles")
	if _images < 150:
		return false
	var arguments := OS.get_cmdline_user_args()
	var chemin: String = arguments[0] if not arguments.is_empty() else "user://menu.png"
	root.get_texture().get_image().save_png(chemin)
	print("Photo : ", ProjectSettings.globalize_path(chemin))
	return true
