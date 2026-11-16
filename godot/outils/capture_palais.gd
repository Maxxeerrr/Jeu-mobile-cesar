extends "res://outils/capture.gd"
## Outil de contrôle (pas une partie du jeu) : fin de l'étape 3 de la refonte (15 novembre 2026).
## Compose quatre quartiers voisins, un par famille (ossuaire, ardoise et fer, vert-de-gris, roc), chacun avec
## des palais au centre : deux quartiers servis (illuminés), deux sans service (froids). Photographie :
## la vue large avec et sans images lointaines, la vue moyenne, un gros plan de chaque palais signature et un
## quartier oublié du roc dans la lande. Rien n'est sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_palais.gd -- <dossier>

const COTE: int = Affichage.COTE_D_UN_QUARTIER
## Les niveaux des maisons d'un quartier : le centre est un palais, quelques autres palais ailleurs, le reste
## des maisons plus basses (comme dans une partie : les palais sont rares).
const COURONNE: Array[String] = ["maison", "villa", "domus", "villa", "domus", "tente", "palais", "villa", "maison", "domus", "villa"]
## Les services d'un quartier servi (coins de la couronne et milieu d'un côté).
const SERVICES: Array = [[Vector2i(1, 1), "puits"], [Vector2i(5, 1), "temple"], [Vector2i(1, 5), "marche"],
		[Vector2i(5, 5), "fontaine"], [Vector2i(3, 5), "ecole"]]

## Le coin (en blocs) des quatre quartiers retenus, et les blocs dans l'ordre.
var _blocs: Array[Vector2i] = []


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_palais"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_blocs = _quatre_quartiers()
	var centre := (_blocs[0] + Vector2i.ONE) * COTE
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _composer(),
		func() -> void: _attendre_images(240),
		func() -> void: _molette(_point_de_case(centre), false, 12),
		func() -> void: _bouger(Vector2(1800, 900)),
		func() -> void: _attendre_images(60),
		func() -> void: _capturer_avec_la_page("quatre_familles_large"),
		func() -> void: _scene.dessin.page_imposee = 0,
		func() -> void: _attendre_images(20),
		func() -> void: _capturer_avec_la_page("quatre_familles_large_sans_images_lointaines"),
		func() -> void: _scene.dessin.page_imposee = -1,
		func() -> void: _molette(_point_de_case(centre), true, 6),
		func() -> void: _bouger(Vector2(1800, 900)),
		func() -> void: _attendre_images(60),
		func() -> void: _capturer_avec_la_page("quatre_familles_moyenne"),
	]
	_etapes.append(func() -> void: _ajouter_les_gros_plans())


## Quatre blocs en carré (2 × 2) qui ont chacun une famille différente, le plus près du milieu de la carte.
func _quatre_quartiers() -> Array[Vector2i]:
	var meilleur := Vector2i(-1, -1)
	var nombre := DonneesCarte.LARGEUR_CARTE / COTE
	for by in range(1, nombre - 2):
		for bx in range(1, nombre - 2):
			var familles := {}
			for d in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1)]:
				familles[Affichage.famille_du_quartier((bx + d.x) * COTE, (by + d.y) * COTE)] = true
			if familles.size() < 4:
				continue
			var milieu := Vector2(nombre, nombre) / 2.0 - Vector2.ONE
			if meilleur.x < 0 or Vector2(bx, by).distance_to(milieu) < Vector2(meilleur).distance_to(milieu):
				meilleur = Vector2i(bx, by)
	assert(meilleur.x >= 0, "aucun carré de quatre familles")
	return [meilleur, meilleur + Vector2i(1, 0), meilleur + Vector2i(0, 1), meilleur + Vector2i(1, 1)]


func _composer() -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
	ville.tresor = 100000000
	_scene.changer_la_vitesse("pause")
	var coin := _blocs[0] * COTE
	for i in range(0, 2 * COTE + 1):
		for j in [0, COTE, 2 * COTE]:
			ReglesVille.construire(ville, "route", coin.x + i, coin.y + j)
			ReglesVille.construire(ville, "route", coin.x + j, coin.y + i)
	for numero in _blocs.size():
		var o := _blocs[numero] * COTE
		# Les quartiers 0 et 3 (en diagonale) sont servis, les deux autres restent froids.
		var servi := numero == 0 or numero == 3
		var services := {}
		if servi:
			for s: Array in SERVICES:
				services[o + (s[0] as Vector2i)] = s[1]
		for dy in range(1, COTE):
			for dx in range(1, COTE):
				var p := o + Vector2i(dx, dy)
				if services.has(p):
					continue
				var coeur := dx == 3 and dy == 3
				var niveau: String = "palais" if coeur else COURONNE[(dx * 3 + dy * 5) % COURONNE.size()]
				# Devant le palais du centre (les cases dessinées par-dessus lui), des abris bas : le monument se voit.
				if Vector2i(dx, dy) in [Vector2i(4, 3), Vector2i(3, 4), Vector2i(4, 4)]:
					niveau = "tente"
				if ReglesVille.construire(ville, "parcelle", p.x, p.y).ok:
					ReglesCarte.lire_case(ville.carte, p.x, p.y).maison.niveau = niveau
		for p: Vector2i in services:
			var verdict := ReglesVille.construire(ville, services[p], p.x, p.y)
			if not verdict.ok:
				print("Pas posé : ", services[p], " ", p, " ", verdict.message)
	for c in ville.carte.cases:
		c.travailleurs_manquants = 0
	_scene.dessin.rafraichir()
	_scene.rafraichir_l_interface()
	for numero in _blocs.size():
		var o := _blocs[numero] * COTE
		print("Quartier ", _blocs[numero], " : ", Affichage.famille_du_quartier(o.x, o.y), " (servi)" if numero == 0 or numero == 3 else " (froid)")
	print("Palais signatures : ", Affichage.palais_signatures())


## Un gros plan de chaque palais signature, puis les ruines du roc dans la lande.
func _ajouter_les_gros_plans() -> void:
	var signatures := Affichage.palais_signatures()
	for p: Vector2i in signatures:
		var famille := Affichage.famille_du_quartier(p.x, p.y)
		_etapes.append(func() -> void: _molette(_point_de_case(p), false, 12))
		_etapes.append(func() -> void: _attendre_images(10))
		_etapes.append(func() -> void: _molette(_point_de_case(p), true, 12))
		_etapes.append(func() -> void: _bouger(Vector2(1800, 900)))
		_etapes.append(func() -> void: _attendre_images(40))
		_etapes.append(func() -> void: _capturer_autour("palais_signature_" + famille, p))
	var ruines := _coeur_d_un_quartier_oublie_du_roc()
	if ruines.x >= 0:
		_etapes.append(func() -> void: _molette(_point_de_case(ruines), false, 12))
		_etapes.append(func() -> void: _attendre_images(10))
		_etapes.append(func() -> void: _molette(_point_de_case(ruines), true, 9))
		_etapes.append(func() -> void: _bouger(Vector2(1800, 900)))
		_etapes.append(func() -> void: _attendre_images(40))
		_etapes.append(func() -> void: _capturer_autour("ruines_du_roc", ruines))
	else:
		print("Aucun quartier oublié du roc sur cette carte.")
	_etapes.append(func() -> void: quit())


## Le cœur d'un lieu « quartier oublié du roc » de la lande, à l'écart de la ville composée.
func _coeur_d_un_quartier_oublie_du_roc() -> Vector2i:
	var trouve := Vector2i(-1, -1)
	var decor: Dictionary = _scene.dessin.decor
	for p: Vector2i in decor:
		var lieu := DecorDeLaVille.lieu_du_bloc(p.x, p.y)
		if lieu.is_empty() or lieu["coeur"] != p or lieu["lieu"]["nom"] != "quartier_oublie_roc":
			continue
		# À l'écart des quartiers composés (sinon la ville les recouvre), mais pas au bord de la carte.
		var ville := Vector2((_blocs[0] + Vector2i.ONE) * COTE)
		if Vector2(p).distance_to(ville) < 2.0 * COTE:
			continue
		if trouve.x < 0 or Vector2(p).distance_to(ville) < Vector2(trouve).distance_to(ville):
			trouve = p
	print("Ruines du roc : ", trouve)
	return trouve


func _capturer_avec_la_page(nom: String) -> void:
	print("Page de l'atlas pour ", nom, " : ", _scene.dessin.page_des_batiments(),
			" (un bâtiment fait ", snappedf(Affichage.COTE_DU_SPRITE * _scene.dessin.echelle_a_l_ecran(), 0.1), " px)")
	_capturer(nom)


## Enregistre aussi un cadre de l'écran autour de cette case (le bâtiment et ses voisins), à l'échelle réelle.
func _capturer_autour(nom: String, case_visee: Vector2i) -> void:
	_capturer_avec_la_page(nom)
	var ecran := root.get_texture().get_image()
	var vers_l_ecran: Transform2D = root.get_final_transform() * _scene.dessin.get_global_transform_with_canvas()
	var pied := vers_l_ecran * Affichage.centre_sol(case_visee.x, case_visee.y)
	var cadre := Rect2i(int(pied.x) - 450, int(pied.y) - 520, 900, 700).intersection(Rect2i(Vector2i.ZERO, ecran.get_size()))
	_image += 1
	ecran.get_region(cadre).save_png("%s/%02d_%s_gros_plan.png" % [_dossier, _image, nom])
