extends "res://outils/capture.gd"
## Outil de contrôle (pas une partie du jeu) : pose UN EXEMPLAIRE DE CHAQUE bâtiment et de
## chaque niveau d'habitation sur la carte, puis enregistre des captures (vue large, zoom,
## zoom fort). Sert à vérifier le pied, l'échelle et le recouvrement des sprites.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_catalogue.gd -- <dossier>

## Les bâtiments debout, dans l'ordre de la pose (3 colonnes de 8 bâtiments sur la carte).
const A_POSER: Array[String] = [
	"tente", "maison", "villa", "domus", "palais", "ferme", "grenier", "marche",
	"puits", "fontaine", "bassin", "thermes", "bains", "petitAutel", "temple", "grandTemple",
	"ecole", "forum", "theatre", "odeon", "arene", "vigiles",
]
const CASE_DE_DEPART := Vector2i(12, 12)
const COLONNES: int = 6
const ECART: int = 3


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
		func() -> void: _poser_le_catalogue(),
		func() -> void: _capturer("catalogue_vue_large"),
		func() -> void: _molette(_point_de_case(_milieu()), true, 5),
		func() -> void: _capturer("catalogue_zoom"),
		# Survoler un service (le puits) montre la zone qu'il couvre.
		func() -> void: _survoler(_point_de_case(CASE_DE_DEPART + Vector2i(2, 1) * ECART)),
		func() -> void: _capturer("survol_du_puits"),
		func() -> void: _molette(_point_de_case(_milieu()), true, 4),
		func() -> void: _capturer("catalogue_zoom_fort"),
		func() -> void: quit(),
	]


func _milieu() -> Vector2i:
	return CASE_DE_DEPART + Vector2i(COLONNES - 1, 3) * ECART / 2


func _poser_le_catalogue() -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
	ville.tresor = 1000000
	for i in A_POSER.size():
		var colonne := i % COLONNES
		@warning_ignore("integer_division")
		var rangee := i / COLONNES
		var p := CASE_DE_DEPART + Vector2i(colonne, rangee) * ECART
		var id := A_POSER[i]
		if DonneesMaisons.HABITANTS_PAR_NIVEAU.has(id):
			var verdict := ReglesVille.construire(ville, "parcelle", p.x, p.y)
			if not verdict.ok:
				print("Pas posé : ", id, " ", verdict.message)
				continue
			ReglesCarte.lire_case(ville.carte, p.x, p.y).maison.niveau = id
		else:
			var verdict := ReglesVille.construire(ville, id, p.x, p.y)
			if not verdict.ok:
				print("Pas posé : ", id, " ", verdict.message)
	_scene.dessin.rafraichir()
	_scene.rafraichir_l_interface()
