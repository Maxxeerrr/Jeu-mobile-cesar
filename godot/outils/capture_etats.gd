extends "res://outils/capture_belle_ville.gd"
## Outil de contrôle (pas une partie du jeu) : étape 2 de la refonte visuelle. Compose quatre
## quartiers côte à côte, un par état d'habitation (experimentation_visuelle/10_PALETTE_ET_ECLAIRAGE.md §4) :
##   allumé (4 services ou plus), tiède (2 ou 3), froid (0 ou 1), éteint (terrain nu, sans âme),
## puis photographie la vue large, la vue moyenne et deux vues rapprochées. Rien n'est sauvegardé.
## Les services sont mis en marche à la main (personne ne manque) : c'est une scène de démonstration.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_etats.gd -- <dossier> [mois]
## Avec un mois (1 à 12), la vue moyenne est prise à ce moment de l'année (par exemple 8 : nuit des âmes).

const ROUTES_Y: Array[int] = [14, 18]
## Quartier : [x de début, x de fin (exclu), niveaux des maisons, services {case: bâtiment}].
const QUARTIERS: Array = [
	[7, 14, ["villa", "domus", "palais", "domus"], {Vector2i(8, 16): "puits", Vector2i(10, 16): "petitAutel",
			Vector2i(12, 16): "odeon", Vector2i(10, 13): "ecole", Vector2i(10, 19): "thermes"}],
	[18, 26, ["maison", "villa", "maison"], {Vector2i(22, 16): "petitAutel", Vector2i(22, 19): "fontaine"}],
	[29, 36, ["tente", "maison", "tente"], {Vector2i(32, 16): "puits"}],
]
## Le quartier éteint : des terrains nus le long d'un chemin, au sud.
const ETEINT_Y: int = 22
const ETEINT_X: Vector2i = Vector2i(16, 23)
const CENTRE_DES_QUARTIERS := Vector2i(21, 17)


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_etats"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _composer_les_quartiers(),
		func() -> void: _changer_de_mois(),
		func() -> void: _attendre(240),
		func() -> void: _molette(_point_de_case(CENTRE_DES_QUARTIERS), false, 10),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _attendre(60),
		func() -> void: _capturer("etats_large"),
		func() -> void: _molette(_point_de_case(CENTRE_DES_QUARTIERS), true, 6),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _attendre(90),
		func() -> void: _capturer("etats_moyenne"),
		func() -> void: _molette(_point_de_case(Vector2i(14, 16)), true, 5),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _attendre(60),
		func() -> void: _capturer("etats_rapprochee_allume_tiede"),
		func() -> void: _molette(_point_de_case(Vector2i(14, 16)), false, 5),
		func() -> void: _molette(_point_de_case(Vector2i(29, 18)), true, 5),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _attendre(60),
		func() -> void: _capturer("etats_rapprochee_froid_eteint"),
		# On sert le quartier froid (quatre services de plus) : sa lumière s'allume en fondu.
		func() -> void: _servir_le_quartier_froid(),
		func() -> void: _attendre(30),
		func() -> void: _capturer("allumage_pendant_le_fondu"),
		func() -> void: _attendre(150),
		func() -> void: _capturer("allumage_quartier_servi"),
		func() -> void: quit(),
	]


func _composer_les_quartiers() -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
	ville.tresor = 100000000
	_scene.changer_la_vitesse("pause")
	for y in ROUTES_Y:
		for x in range(6, 37):
			ReglesVille.construire(ville, "route", x, y)
	for q: Array in QUARTIERS:
		var services: Dictionary = q[3]
		var niveaux: Array = q[2]
		for x in range(q[0], q[1]):
			for y in [13, 15, 16, 17, 19]:
				if services.has(Vector2i(x, y)):
					continue
				if (y == 13 or y == 19) and (x + y) % 2 == 0:
					continue
				if ReglesVille.construire(ville, "parcelle", x, y).ok:
					ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = niveaux[(x * 3 + y) % niveaux.size()]
		for p: Vector2i in services:
			var verdict := ReglesVille.construire(ville, services[p], p.x, p.y)
			if not verdict.ok:
				print("Pas posé : ", services[p], " ", p, " ", verdict.message)
	for x in range(ETEINT_X.x, ETEINT_X.y):
		ReglesVille.construire(ville, "route", x, ETEINT_Y)
		ReglesVille.construire(ville, "parcelle", x, ETEINT_Y + 1)
		if x % 2 == 0:
			ReglesVille.construire(ville, "parcelle", x, ETEINT_Y + 2)
	# Démonstration : tous les services tournent (personne ne manque).
	for c in ville.carte.cases:
		c.travailleurs_manquants = 0
	_scene.dessin.rafraichir()
	_scene.rafraichir_l_interface()


func _servir_le_quartier_froid() -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
	for p: Vector2i in [Vector2i(30, 16), Vector2i(34, 16), Vector2i(32, 13), Vector2i(32, 19)]:
		ReglesCarte.vider_la_case(ReglesCarte.lire_case(ville.carte, p.x, p.y))
	ReglesVille.construire(ville, "petitAutel", 30, 16)
	ReglesVille.construire(ville, "odeon", 34, 16)
	ReglesVille.construire(ville, "ecole", 32, 13)
	ReglesVille.construire(ville, "thermes", 32, 19)
	for c in ville.carte.cases:
		c.travailleurs_manquants = 0
	_scene.dessin.rafraichir()


func _changer_de_mois() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.size() > 1:
		_scene.ville.date.mois = int(arguments[1])
