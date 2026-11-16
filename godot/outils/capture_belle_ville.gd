extends "res://outils/capture.gd"
## Outil de contrôle (pas une partie du jeu) : compose une belle ville (quartiers de tous les
## niveaux, services, fermes, chemins) et enregistre trois vues (large, moyenne, rapprochée).
## Sert à fabriquer les images de `docs/apercu/`.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_belle_ville.gd -- <dossier>

const NIVEAUX: Array[String] = ["tente", "maison", "villa", "domus", "palais"]
const CENTRE := Vector2i(19, 16)
const CASE_DE_POSE := Vector2i(17, 23)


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
		func() -> void: _composer(),
		func() -> void: _attendre(240),
		# Le zoom de départ est déjà près du maximum : on dézoome à fond pour la vue large
		# (le zoom minimal cadre la carte entière), puis on rapproche par étapes.
		func() -> void: _molette(_point_de_case(CENTRE), false, 10),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _attendre(60),
		func() -> void: _capturer("ville_large"),
		func() -> void: _molette(_point_de_case(CENTRE), true, 5),
		func() -> void: _ecarter_le_curseur(),
		# Nuit 3 : un vol de chauves-souris passe pendant la vue moyenne.
		func() -> void: _scene.dessin.chauves_souris.lancer_maintenant(),
		func() -> void: _attendre(200),
		func() -> void: _capturer("ville_moyenne"),
		func() -> void: _molette(_point_de_case(CENTRE), true, 10),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _attendre(40),
		func() -> void: _capturer("ville_rapprochee"),
		# Pendant la pose : un puits en main, le curseur sur une case libre au sud de la ville
		# (le quadrillage n'apparaît qu'à ce moment-là, autour du curseur).
		func() -> void: _molette(_point_de_case(CENTRE), false, 4),
		func() -> void: _scene.barre.outil = "puits",
		func() -> void: _bouger(_point_de_case(CASE_DE_POSE)),
		func() -> void: _attendre(20),
		func() -> void: _capturer("pendant_la_pose"),
		func() -> void: quit(),
	]


## Nombre d'images à attendre après l'étape en cours (la base remet sinon 6).
var _pause_demandee: int = -1


func _attendre(images: int) -> void:
	_pause_demandee = images


func _process(_delta: float) -> bool:
	if _attente > 0:
		_attente -= 1
		return false
	if _etapes.is_empty():
		return false
	var etape: Callable = _etapes.pop_front()
	_pause_demandee = -1
	etape.call()
	_attente = _pause_demandee if _pause_demandee >= 0 else 6
	return false


## Met la souris dans un coin vide (sans infobulle) pour ne rien cacher.
func _ecarter_le_curseur() -> void:
	_bouger(Vector2(1800, 900))


func _composer() -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
	ville.tresor = 100000000
	# Le temps est arrêté : sinon les maisons perdent leurs niveaux pendant les captures.
	_scene.changer_la_vitesse("pause")
	# Une grille de chemins (lignes et colonnes) et des blocs d'habitations entre eux.
	for x in range(13, 26):
		for y in [11, 15, 19]:
			ReglesVille.construire(ville, "route", x, y)
	for y in range(11, 20):
		for x in [13, 17, 21, 25]:
			ReglesVille.construire(ville, "route", x, y)
	for bloc_x in [14, 18, 22]:
		for bloc_y in [12, 16]:
			for dx in 3:
				for dy in 3:
					var x: int = bloc_x + dx
					var y: int = bloc_y + dy
					if dx == 1 and dy == 1:
						continue
					if ReglesVille.construire(ville, "parcelle", x, y).ok:
						ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = NIVEAUX[(x * 3 + y * 5 + bloc_x) % NIVEAUX.size()]
	# Un service au milieu de chaque bloc, et des bâtiments autour.
	var services := {
		Vector2i(15, 13): "puits", Vector2i(19, 13): "fontaine", Vector2i(23, 13): "marche",
		Vector2i(15, 17): "temple", Vector2i(19, 17): "theatre", Vector2i(23, 17): "vigiles",
		Vector2i(27, 13): "ferme", Vector2i(27, 15): "grenier", Vector2i(27, 17): "ecole",
		Vector2i(11, 13): "thermes", Vector2i(11, 15): "bassin", Vector2i(11, 17): "petitAutel",
		Vector2i(15, 9): "forum", Vector2i(19, 9): "arene", Vector2i(23, 9): "grandTemple", Vector2i(19, 21): "bains",
		Vector2i(15, 21): "odeon", Vector2i(23, 21): "puits",
	}
	for p in services:
		var verdict := ReglesVille.construire(ville, services[p], p.x, p.y)
		if not verdict.ok:
			print("Pas posé : ", services[p], " ", p, " ", verdict.message)
	_scene.dessin.rafraichir()
	_scene.rafraichir_l_interface()
