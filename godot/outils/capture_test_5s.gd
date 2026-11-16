extends "res://outils/capture_belle_ville.gd"
## Outil de contrôle (pas une partie du jeu) : fabrique l'image du test des 5 secondes, version 4.
##
## Une ville du VRAI jeu (lumière de l'étape 2) : un quartier servi à l'est, des quartiers oubliés
## ailleurs, quelques terrains nus au nord-ouest. La statue du Roi n'existe pas encore dans le jeu :
## pour la photo seulement, l'image du prototype (colosse_6) est posée au centre, sur une place vide,
## avec son halo d'or (décision de Max, 2026-11-14 : « jeu + statue posée »). Rien n'est sauvegardé.
##
## Écrit dans <dossier> : image_du_test.png (sans interface) et donnees_cle.txt (position en pixels et
## état de chaque habitation, rectangle de la statue) : la clé de correction en est tirée par
## experimentation_visuelle/outils/fabriquer_cle_test5s_v4.py.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_test_5s.gd -- <dossier>

## La ville occupe ce carré de cases (bords compris).
const DEBUT := Vector2i(11, 9)
const FIN := Vector2i(37, 35)
## La statue : 3 × 3 cases, et une place vide de 2 cases autour.
const STATUE := Rect2i(23, 21, 3, 3)
const PLACE: int = 2
## Le quartier servi (à l'est de l'écran) et ses services : eau, souvenir, veillées, purification, registres.
const SERVICES_DU_QUARTIER_SERVI: Dictionary = {
	Vector2i(29, 15): "fontaine", Vector2i(33, 17): "temple", Vector2i(31, 21): "theatre",
	Vector2i(34, 22): "thermes", Vector2i(29, 19): "ecole", Vector2i(35, 15): "fontaine",
	Vector2i(32, 25): "fontaine", Vector2i(28, 23): "petitAutel", Vector2i(35, 26): "ecole",
	Vector2i(27, 11): "petitAutel",
}
## Ailleurs, un seul service par endroit (une maison n'y reçoit que l'eau : elle reste froide).
const SERVICES_ISOLES: Dictionary = {
	Vector2i(15, 27): "puits", Vector2i(21, 33): "puits", Vector2i(15, 16): "puits", Vector2i(27, 31): "puits",
}
const STATUE_IMAGE: String = "../experimentation_visuelle/prototype_v2/images/colosse_6.png"
const COULEUR_DU_HALO := Color("e6b85c")


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://test_5s"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _composer_la_ville(),
		func() -> void: _poser_la_statue(),
		func() -> void: _cacher_l_interface(),
		func() -> void: _cadrer(),
		func() -> void: _attendre(240),
		func() -> void: _photographier(),
		func() -> void: quit(),
	]


func _composer_la_ville() -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
	ville.tresor = 100000000
	_scene.changer_la_vitesse("pause")
	var centre := Vector2(STATUE.position) + Vector2(STATUE.size) / 2.0 - Vector2(0.5, 0.5)
	for y in range(DEBUT.y, FIN.y + 1):
		for x in range(DEBUT.x, FIN.x + 1):
			var p := Vector2i(x, y)
			if _distance_a_la_statue(p) <= PLACE:
				continue
			if x % 6 == 0 or y % 6 == 0:
				ReglesVille.construire(ville, "route", x, y)
	var tous := SERVICES_DU_QUARTIER_SERVI.duplicate()
	tous.merge(SERVICES_ISOLES)
	for p: Vector2i in tous:
		var verdict := ReglesVille.construire(ville, tous[p], p.x, p.y)
		if not verdict.ok:
			print("PAS POSE ", tous[p], " ", p, " ", verdict.message)
	for y in range(DEBUT.y, FIN.y + 1):
		for x in range(DEBUT.x, FIN.x + 1):
			var p := Vector2i(x, y)
			if _distance_a_la_statue(p) <= PLACE or x % 6 == 0 or y % 6 == 0:
				continue
			if not ReglesVille.construire(ville, "parcelle", x, y).ok:
				continue
			var h := absi(hash(Vector3i(x, y, 5)))
			# Quelques terrains nus (personne n'y vit) au nord-ouest, comme dans l'image de la version 3.
			if x < 18 and y < 15 and h % 100 < 35:
				continue
			var d := Vector2(p).distance_to(centre)
			var niveau := "tente"
			if d < 6.5:
				niveau = "domus" if h % 100 < 60 else "palais"
			elif d < 9.5:
				niveau = "villa" if h % 100 < 55 else "domus"
			elif d < 12.5:
				niveau = "maison" if h % 100 < 50 else "villa"
			else:
				niveau = "tente" if h % 100 < 50 else "maison"
			ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = niveau
	# Une photo : tous les services tournent (personne ne manque).
	for c in ville.carte.cases:
		c.travailleurs_manquants = 0
	_scene.dessin.rafraichir()
	_scene.rafraichir_l_interface()


func _distance_a_la_statue(p: Vector2i) -> int:
	var dx := maxi(0, maxi(STATUE.position.x - p.x, p.x - (STATUE.end.x - 1)))
	var dy := maxi(0, maxi(STATUE.position.y - p.y, p.y - (STATUE.end.y - 1)))
	return maxi(dx, dy)


var _statue: Sprite2D


## L'image du prototype, posée comme le prototype la posait : pied au coin bas de sa dernière case,
## largeur utile = 92 % de la largeur des 3 × 3 cases.
func _poser_la_statue() -> void:
	var chemin := ProjectSettings.globalize_path("res://").path_join(STATUE_IMAGE)
	var image := Image.load_from_file(chemin)
	var utile := image.get_used_rect()
	var dessin: Node2D = _scene.dessin
	var t := Affichage.TAILLE_CASE
	var pied := Affichage.centre_sol(STATUE.end.x - 1, STATUE.end.y - 1) + Vector2(0, Affichage.HAUTEUR_CASE / 2.0)
	var echelle := (STATUE.size.x + STATUE.size.y) * t / 2.0 * 0.92 / float(utile.size.x)
	# Le halo d'or du Roi (stable), sous la statue.
	var halo := Sprite2D.new()
	halo.texture = Affichage.disque_flou(64)
	halo.material = Affichage.materiau_additif()
	halo.modulate = Color(COULEUR_DU_HALO, 0.26)
	var centre := Affichage.centre_sol(STATUE.position.x + 1, STATUE.position.y + 1)
	halo.position = centre
	halo.scale = Vector2(4.5 * t * 2.0 / 64.0, 4.5 * t / 64.0)
	_statue = Sprite2D.new()
	_statue.texture = ImageTexture.create_from_image(image)
	_statue.centered = false
	_statue.offset = Vector2(-(utile.position.x + utile.size.x / 2.0), -utile.end.y)
	_statue.scale = Vector2(echelle, echelle)
	_statue.position = pied
	_statue.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# Juste après les lampes : la brume haute et les fumées passent devant, comme pour un bâtiment.
	var apres: Node = dessin._lampes
	dessin.add_child(halo)
	dessin.move_child(halo, apres.get_index() + 1)
	dessin.add_child(_statue)
	dessin.move_child(_statue, halo.get_index() + 1)


## Une image du monde seul : pas de barres, pas de mini-carte, pas de fenêtre (le voile des bords reste).
func _cacher_l_interface() -> void:
	for enfant in _scene.get_children():
		if enfant is CanvasLayer and (enfant as CanvasLayer).layer > 0:
			for c in enfant.get_children():
				if c != _scene.vignette and c is CanvasItem:
					(c as CanvasItem).visible = false
	_ecarter_le_curseur()


func _cadrer() -> void:
	var points := root.get_visible_rect().size
	var commandes: CommandesDeCamera = _scene.commandes
	commandes.definir_la_zone(Rect2(Vector2.ZERO, points))
	var haut := Affichage.centre_sol(DEBUT.x, DEBUT.y)
	var bas := Affichage.centre_sol(FIN.x, FIN.y)
	var gauche := Affichage.centre_sol(DEBUT.x, FIN.y)
	var droite := Affichage.centre_sol(FIN.x, DEBUT.y)
	var largeur := droite.x - gauche.x + Affichage.TAILLE_CASE * 2.0
	var hauteur := bas.y - haut.y + Affichage.TAILLE_CASE * 2.5
	# Un peu moins que « toute la ville » : la statue doit tenir dans UNE ligne de la grille 8 × 4 de la clé
	# (comme en version 3 : seules les cases D2 et E2 sont celles de la statue).
	var zoom := minf(points.x / largeur, points.y / hauteur) * 0.9
	commandes.zoomer_autour_de(zoom, points / 2.0)
	# La statue au milieu de la largeur (entre les colonnes D et E) et au milieu de la 2e ligne (y = 37,5 %).
	var utile := (_statue.texture as ImageTexture).get_image().get_used_rect()
	var centre_statue := _statue.transform * (_statue.offset + Vector2(utile.get_center()))
	var vue := points / zoom
	commandes.centrer_sur(Vector2(centre_statue.x, centre_statue.y + vue.y * (0.5 - 0.375)))


func _photographier() -> void:
	var image := root.get_texture().get_image()
	image.save_png(_dossier.path_join("image_du_test.png"))
	var dessin: Node2D = _scene.dessin
	# Du monde aux pixels de l'image : la transformation du dessin, puis celle de la fenêtre (points → pixels).
	var vers_pixels := root.get_final_transform() * dessin.get_global_transform_with_canvas()
	var lignes := PackedStringArray()
	lignes.append("IMAGE|%d|%d" % [image.get_width(), image.get_height()])
	var lumiere: CarteDeLumiere = dessin.lumiere
	for p: Vector2i in lumiere.etats:
		var px := vers_pixels * Affichage.centre_sol(p.x, p.y)
		lignes.append("MAISON|%d|%d|%s|%.1f|%.1f" % [p.x, p.y, lumiere.etats[p], px.x, px.y])
	var r := _statue.get_rect()
	var a := vers_pixels * (_statue.transform * r.position)
	var b := vers_pixels * (_statue.transform * r.end)
	# Le rectangle utile (sans le vide transparent de l'image).
	var utile := (_statue.texture as ImageTexture).get_image().get_used_rect()
	var ua := vers_pixels * (_statue.transform * (_statue.offset + Vector2(utile.position)))
	var ub := vers_pixels * (_statue.transform * (_statue.offset + Vector2(utile.end)))
	lignes.append("STATUE|%.0f|%.0f|%.0f|%.0f" % [ua.x, ua.y, ub.x, ub.y])
	var f := FileAccess.open(_dossier.path_join("donnees_cle.txt"), FileAccess.WRITE)
	f.store_string("\n".join(lignes) + "\n")
	f.close()
	var compte := {}
	for e in lumiere.etats.values():
		compte[e] = compte.get(e, 0) + 1
	print("TEST5S image %dx%d ; habitations %s ; statue %s → %s" % [image.get_width(), image.get_height(), compte, ua, ub])
