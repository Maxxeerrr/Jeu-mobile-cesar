extends SceneTree
## Outil de contrôle (pas une partie du jeu) : met la barque du passeur sur le fleuve, cadre
## dessus et la photographie.
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/photo_du_passeur.gd -- <fichier.png>

var _images := 0
var _scene: Node


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)


func _process(_delta: float) -> bool:
	_images += 1
	if _images == 40:
		_scene.tutoriel.visible = false
		var passeur: Passeur = _scene.dessin.passeur
		passeur._avancement = 12.0
		var ou: Vector2 = passeur._position_et_direction()[0]
		# « -- malediction » : maudit trois jardins près de la barque pour voir l'animation.
		if OS.get_cmdline_user_args().has("malediction"):
			var ville: Ville = _scene.ville
			ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
			ville.tresor = 100000
			var poses := 0
			var centre := Affichage.case_sous(ou)
			for dy in range(-4, 5):
				for dx in range(-4, 5):
					var x := centre.x + dx
					var y := centre.y + dy
					if poses < 3 and ReglesVille.construire(ville, "ferme", x, y).ok:
						ReglesCarte.lire_case(ville.carte, x, y).mois_d_inondation = 3
						poses += 1
			_scene.dessin.rafraichir()
		_scene.commandes.zoomer_autour_de(Affichage.ZOOM_MAXIMUM, root.get_visible_rect().size / 2.0)
		_scene.commandes.centrer_sur(ou)
	if _images < 62:
		return false
	var arguments := OS.get_cmdline_user_args()
	var chemin: String = arguments[0] if not arguments.is_empty() else "user://passeur.png"
	root.get_texture().get_image().save_png(chemin)
	print("Photo : ", ProjectSettings.globalize_path(chemin))
	return true
