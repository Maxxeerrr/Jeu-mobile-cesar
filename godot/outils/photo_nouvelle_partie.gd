extends SceneTree
## Outil de contrôle (session « jouable », pas une partie du jeu) : photographie la fenêtre « Nouvelle partie » (choix
## de la difficulté et de la carte), après un clic sur le bouton de difficulté (Normal → Exigeant).
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1280x720 -s outils/photo_nouvelle_partie.gd -- <fichier.png>

var _images := 0
var _scene: Node


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)


func _process(_delta: float) -> bool:
	_images += 1
	if _images == 40:
		_scene._choisir_la_carte()
	if _images == 60:
		var bouton := _scene.choix_de_la_carte.find_child("Difficulte", true, false) as Button
		bouton.pressed.emit()
	if _images < 120:
		return false
	var arguments := OS.get_cmdline_user_args()
	var chemin: String = arguments[0] if not arguments.is_empty() else "user://nouvelle_partie.png"
	root.get_texture().get_image().save_png(chemin)
	print("Photo : ", chemin, " ; difficulté voulue : ", SceneJeu.difficulte_voulue)
	return true
