extends "res://outils/capture_palais.gd"
## Outil de contrôle (pas une partie du jeu) : porte G3 de la refonte (validation des silhouettes dans une ville
## pleine, 15 novembre 2026). Bâtit avec les règles du jeu (ReglesVille.construire) une ville dense de 3 × 3
## quartiers (6 × 6 cases chacun) : îlots de deux rangées de maisons entre les chemins, tous les rangs mêlés, deux ou
## trois palais par quartier, entourés de maisons. Passage A : chaque quartier a cinq services (ville servie).
## Photographie au dézoom maximal, en vue large (avec et sans images lointaines), en vue moyenne et chaque palais
## signature en gros plan ; puis passage B : tous les services font place à des maisons (les rayons des services
## couvrent toute une petite ville : sans cela aucun quartier n'est vraiment froid) et les mêmes vues sont reprises.
## Chaque monument est ainsi vu servi puis froid, au même cadrage. Rien n'est sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_g3.gd -- <dossier>

## La ville : NOMBRE × NOMBRE quartiers.
const NOMBRE: int = 3
## Les rangées de maisons d'un quartier (0 et 3 sont des chemins) : deux îlots de deux rangées.
const RANGEES: Array[int] = [1, 2, 4, 5]
## Les places des services d'un quartier servi (dans un quartier froid, ce sont des maisons).
const PLACES_DES_SERVICES: Dictionary = {Vector2i(1, 1): "puits", Vector2i(5, 2): "temple", Vector2i(1, 4): "marche",
		Vector2i(5, 5): "fontaine", Vector2i(3, 5): "ecole"}
## Les rangs tirés pour les maisons (sur 20) : quelques abris, beaucoup de maisons moyennes, des palais rares.
const TIRAGE: Array[String] = ["tente", "tente", "maison", "maison", "maison", "maison", "villa", "villa", "villa",
		"villa", "villa", "domus", "domus", "domus", "domus", "domus", "palais", "palais", "villa", "maison"]

var _coin: Vector2i
var _servis_d_abord: Dictionary = {}


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_g3"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_coin = _region_des_quatre_familles()
	var centre := _coin * COTE + Vector2i.ONE * (NOMBRE * COTE / 2)
	if "scintillement" in arguments:
		_preparer_l_essai_de_scintillement(centre)
		return
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _composer(),
		func() -> void: _attendre_images(240),
	]
	for passage in ["A", "B"]:
		_etapes.append_array([
			func() -> void: _molette(_point_de_case(centre), false, 14),
			func() -> void: _bouger(Vector2(1800, 900)),
			func() -> void: _attendre_images(60),
			func() -> void: _capturer_avec_la_page("%s_dezoom_maximal" % passage),
			func() -> void: _molette(_point_de_case(centre), true, 3),
			func() -> void: _bouger(Vector2(1800, 900)),
			func() -> void: _attendre_images(40),
			func() -> void: _capturer_avec_la_page("%s_vue_large" % passage),
		])
		if passage == "A":
			_etapes.append_array([
				func() -> void: _scene.dessin.page_imposee = 0,
				func() -> void: _attendre_images(20),
				func() -> void: _capturer_avec_la_page("A_vue_large_sans_images_lointaines"),
				func() -> void: _scene.dessin.page_imposee = -1,
			])
		_etapes.append_array([
			func() -> void: _molette(_point_de_case(centre), true, 4),
			func() -> void: _bouger(Vector2(1800, 900)),
			func() -> void: _attendre_images(60),
			func() -> void: _capturer_avec_la_page("%s_vue_moyenne" % passage),
		])
		_etapes.append(func() -> void: _ajouter_les_monuments(passage))
		if passage == "A":
			_etapes.append(func() -> void: _inverser_les_quartiers_servis())
			_etapes.append(func() -> void: _attendre_images(240))
	_etapes.append(func() -> void: quit())


## Le coin (en blocs) d'un carré de NOMBRE × NOMBRE quartiers où les quatre familles sont présentes, la moins
## représentée l'étant le plus possible (équilibre), puis le plus près du milieu de la carte.
func _region_des_quatre_familles() -> Vector2i:
	var meilleur := Vector2i(-1, -1)
	var blocs := DonneesCarte.LARGEUR_CARTE / COTE
	var milieu := Vector2(blocs - NOMBRE, blocs - NOMBRE) / 2.0
	var meilleure_note := -INF
	for by in range(1, blocs - NOMBRE):
		for bx in range(1, blocs - NOMBRE):
			var familles := {}
			for dy in NOMBRE:
				for dx in NOMBRE:
					var f := Affichage.famille_du_quartier((bx + dx) * COTE, (by + dy) * COTE)
					familles[f] = familles.get(f, 0) + 1
			if familles.size() < 4:
				continue
			var note: float = familles.values().min() * 100.0 - Vector2(bx, by).distance_to(milieu)
			if note > meilleure_note:
				meilleure_note = note
				meilleur = Vector2i(bx, by)
	assert(meilleur.x >= 0, "aucune région avec les quatre familles")
	return meilleur


func _composer() -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
	ville.tresor = 100000000
	_scene.changer_la_vitesse("pause")
	var o := _coin * COTE
	var cote := NOMBRE * COTE
	for i in range(cote + 1):
		for j in range(0, cote + 1, 3):
			ReglesVille.construire(ville, "route", o.x + i, o.y + j)
		for j in range(0, cote + 1, COTE):
			ReglesVille.construire(ville, "route", o.x + j, o.y + i)
	for dy in NOMBRE:
		for dx in NOMBRE:
			var bloc := _coin + Vector2i(dx, dy)
			var servi := true
			_servis_d_abord[bloc] = servi
			for y in RANGEES:
				for x in range(1, COTE):
					var p := bloc * COTE + Vector2i(x, y)
					if servi and PLACES_DES_SERVICES.has(Vector2i(x, y)):
						_poser_un_service(p, PLACES_DES_SERVICES[Vector2i(x, y)])
					else:
						_poser_une_maison(p)
	for c in ville.carte.cases:
		c.travailleurs_manquants = 0
	_scene.dessin.rafraichir()
	_scene.rafraichir_l_interface()
	_decrire()


func _poser_une_maison(p: Vector2i) -> void:
	if ReglesVille.construire(_scene.ville, "parcelle", p.x, p.y).ok:
		ReglesCarte.lire_case(_scene.ville.carte, p.x, p.y).maison.niveau = TIRAGE[absi(hash(Vector2i(p.x, p.y * 7 + 3))) % TIRAGE.size()]


func _poser_un_service(p: Vector2i, nom: String) -> void:
	var verdict := ReglesVille.construire(_scene.ville, nom, p.x, p.y)
	if not verdict.ok:
		print("Pas posé : ", nom, " ", p, " ", verdict.message)


## Les quartiers servis deviennent froids (leurs services font place à des maisons) et l'inverse (ici : tous froids).
func _inverser_les_quartiers_servis() -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
	for bloc: Vector2i in _servis_d_abord:
		for place: Vector2i in PLACES_DES_SERVICES:
			var p := bloc * COTE + place
			ReglesCarte.vider_la_case(ReglesCarte.lire_case(ville.carte, p.x, p.y))
			if _servis_d_abord[bloc]:
				_poser_une_maison(p)
			else:
				_poser_un_service(p, PLACES_DES_SERVICES[place])
	for c in ville.carte.cases:
		c.travailleurs_manquants = 0
	_scene.dessin.rafraichir()
	_decrire()


## Écrit dans la console ce que contient la ville (familles, rangs, monuments, états).
func _decrire() -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
	var familles := {}
	var rangs := {}
	var etats := {}
	for y in range(_coin.y * COTE, (_coin.y + NOMBRE) * COTE):
		for x in range(_coin.x * COTE, (_coin.x + NOMBRE) * COTE):
			var c := ReglesCarte.lire_case(ville.carte, x, y)
			if c.maison == null:
				continue
			var f := Affichage.famille_de_la_case(x, y)
			familles[f] = familles.get(f, 0) + 1
			rangs[c.maison.niveau] = rangs.get(c.maison.niveau, 0) + 1
			var e: String = _scene.dessin.lumiere.etat(Vector2i(x, y))
			etats[e] = etats.get(e, 0) + 1
	for dy in NOMBRE:
		for dx in NOMBRE:
			var bloc := _coin + Vector2i(dx, dy)
			print("Quartier ", bloc, " : ", Affichage.famille_du_quartier(bloc.x * COTE, bloc.y * COTE))
	print("Maisons par famille : ", familles, " ; par rang : ", rangs, " ; par état : ", etats)
	print("Palais signatures : ", Affichage.palais_signatures())


## Le gros plan de chaque palais signature (écran entier et cadre à l'échelle réelle).
func _ajouter_les_monuments(passage: String) -> void:
	var suite: Array[Callable] = []
	var signatures := Affichage.palais_signatures()
	for p: Vector2i in signatures:
		var nom := "%s_monument_%s_%d_%d" % [passage, Affichage.famille_du_quartier(p.x, p.y), p.x, p.y]
		suite.append(func() -> void: _molette(_point_de_case(p), false, 14))
		suite.append(func() -> void: _attendre_images(10))
		suite.append(func() -> void: _molette(_point_de_case(p), true, 14))
		suite.append(func() -> void: _bouger(Vector2(1800, 900)))
		suite.append(func() -> void: _attendre_images(40))
		suite.append(func() -> void: _capturer_autour(nom, p))
	# Les étapes déjà prévues viennent après les gros plans.
	suite.append_array(_etapes)
	_etapes = suite


# ─── Essai de scintillement (« -- <dossier> scintillement ») ───
# Une image fixe ne montre pas le scintillement : il naît quand la carte bouge. On décale la caméra d'un tiers de
# pixel d'écran, on compare les deux images et on compte les pixels de la ville dont la clarté saute de plus de
# 24 / 255 : une image bien filtrée bouge à peine, une image crénelée « fourmille ». Mesuré avec la page choisie par
# le jeu puis avec l'original imposé, au dézoom maximal et en vue large.

var _avant: Image


func _preparer_l_essai_de_scintillement(centre: Vector2i) -> void:
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _composer(),
		func() -> void: _attendre_images(240),
		func() -> void: _molette(_point_de_case(centre), false, 14),
		func() -> void: _bouger(Vector2(1800, 900)),
	]
	for vue in ["dezoom_maximal", "vue_large"]:
		if vue == "vue_large":
			_etapes.append(func() -> void: _molette(_point_de_case(centre), true, 3))
			_etapes.append(func() -> void: _bouger(Vector2(1800, 900)))
		for page in [-1, 0]:
			_etapes.append_array([
				func() -> void: _scene.dessin.page_imposee = page,
				func() -> void: _attendre_images(30),
				func() -> void: _avant = root.get_texture().get_image(),
				func() -> void: _decaler(1.0 / 3.0),
				func() -> void: _attendre_images(10),
				func() -> void: _mesurer(vue, page),
				func() -> void: _decaler(-1.0 / 3.0),
			])
	_etapes.append(func() -> void: quit())


## Décale la caméra de cette fraction de pixel d'écran, vers la droite.
func _decaler(pixels: float) -> void:
	var commandes = _scene.commandes
	commandes._defilement.x += pixels / (commandes.zoom() * root.get_final_transform().get_scale().x)
	commandes._appliquer()


func _mesurer(vue: String, page: int) -> void:
	var apres := root.get_texture().get_image()
	var changes := 0
	var comptes := 0
	var l := mini(_avant.get_width(), apres.get_width())
	var h := mini(_avant.get_height(), apres.get_height())
	for y in range(int(h * 0.1), int(h * 0.9), 2):
		for x in range(int(l * 0.1), int(l * 0.9), 2):
			var a := _avant.get_pixel(x, y)
			if a.r - a.b < 0.05 and a.get_luminance() < 0.18:
				continue  # la lande et le vide : on ne compte que la ville (bâtiments éclairés)
			comptes += 1
			if absf(a.get_luminance() - apres.get_pixel(x, y).get_luminance()) > 24.0 / 255.0:
				changes += 1
	print("SCINTILLEMENT ", vue, " page ", "jeu (%d)" % _scene.dessin.page_des_batiments() if page < 0 else "originale (0)",
			" : ", snappedf(100.0 * changes / maxi(1, comptes), 0.1), " % des pixels de la ville sautent (", comptes, " pixels comptés)")
