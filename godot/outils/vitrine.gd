extends SceneTree
## Outil de contrôle (pas une partie du jeu) : construit une ville au bord de
## la rivière et prend des captures d'écran « vitrine » (feu, ruines, crue…).
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe -s outils/vitrine.gd -- <dossier>

var _scene: SceneJeu
var _dossier: String
var _image: int = 0
var _etapes: Array = []
var _attente: int = 30


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false # ne jamais toucher à la vraie partie
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://vitrine"
	DirAccess.make_dir_recursive_absolute(_dossier)

	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)

	_etapes = [
		[10, _batir],
		[90, func() -> void: _cadrer(Vector2(15, 14), 1.3)],
		[20, func() -> void: _capturer("ville_au_bord_de_la_riviere")],
		[5, func() -> void: _cadrer(Vector2(13, 13), 0.7)],
		[20, func() -> void: _capturer("vue_d_ensemble")],
		[5, _incendie],
		[90, func() -> void: _cadrer(Vector2(17, 14), 1.875)],
		[20, func() -> void: _capturer("incendie_de_pres")],
		[5, _ruine],
		[50, func() -> void: _capturer("ruine_fumante")],
		[5, _crue],
		[5, func() -> void: _cadrer(Vector2(8, 14), 1.6)],
		[40, func() -> void: _capturer("ferme_inondee_et_riviere")],
		[5, func() -> void: _cadrer(Vector2(7, 13), 1.875)],
		[30, func() -> void: _capturer("ferme_inondee_de_pres")],
		[5, func() -> void: _cadrer(Vector2(17, 15), 1.3)],
		[5, func() -> void: _scene.fiche.montrer(14, 15)],
		[10, func() -> void: _capturer("fiche_maison_bloquee")],
		[5, func() -> void: _scene.fiche.montrer(21, 17)],
		[10, func() -> void: _capturer("fiche_batiment_a_l_arret")],
		[5, func() -> void: _scene.fiche.cacher()],
		[5, func() -> void: _scene.barre._ouvrir_la_categorie("culture")],
		[5, func() -> void: _cadrer(Vector2(17, 15), 1.3)],
		[20, func() -> void: _capturer("menu_culture")],
		[5, func() -> void: _scene.barre._ouvrir_la_categorie("culture")],
		[5, _batiments_de_s13],
		[120, func() -> void: _cadrer(Vector2(22.5, 21), 1.875)],
		[20, func() -> void: _capturer("batiments_dessines_en_s13")],
		[5, func() -> void: quit()],
	]


func _process(_delta: float) -> bool:
	if _attente > 0:
		_attente -= 1
		return false
	if _etapes.is_empty():
		return false
	var etape: Array = _etapes.pop_front()
	(etape[1] as Callable).call()
	_attente = etape[0]
	return false


func _capturer(nom: String) -> void:
	_image += 1
	var chemin := "%s/%02d_%s.png" % [_dossier, _image, nom]
	root.get_texture().get_image().save_png(chemin)
	print("Capture : ", chemin)


## Centre la vue sur une case, au zoom voulu.
func _cadrer(case_visee: Vector2, zoom: float) -> void:
	var c := _scene.commandes
	c._zoom = clampf(zoom, c._zoom_minimal, Affichage.ZOOM_MAXIMUM)
	var centre := Affichage.centre_sol(int(case_visee.x), int(case_visee.y))
	c._defilement = centre - c._zone.size / c._zoom / 2.0
	c._ramener_la_vue_dans_la_carte()


func _c(batiment: String, x: int, y: int) -> void:
	ReglesVille.construire(_scene.ville, batiment, x, y)


## Une ville au bord de la rivière, qu'on laisse vivre quelques mois.
func _batir() -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
	ville.tresor = 50000
	_scene.hasard = Hasard.jamais()
	_scene.changer_la_vitesse("pause")

	# Deux rues, des maisons de part et d'autre.
	for x in range(10, 24):
		_c("route", x, 12)
		_c("route", x, 16)
	for x in range(11, 23):
		_c("parcelle", x, 11)
		_c("parcelle", x, 13)
		_c("parcelle", x, 15)
	for y in range(13, 16):
		_c("route", 10, y)
		_c("route", 23, y)
	# Les services, sur la rangée du bas.
	for b in [["puits", 12, 14], ["fontaine", 16, 14], ["marche", 14, 14], ["temple", 18, 14],
			["theatre", 20, 14], ["thermes", 22, 14], ["ecole", 13, 17], ["grandTemple", 17, 17],
			["arene", 21, 17], ["grenier", 11, 17], ["grenier", 15, 17], ["vigiles", 19, 17],
			["forum", 23, 17], ["bains", 24, 14]]:
		_c(b[0], b[1], b[2])
	# Les fermes au bord de l'eau.
	for p in [[7, 13], [6, 15], [6, 17], [9, 11], [7, 19]]:
		_c("ferme", p[0], p[1])
	ville.ble = 600
	for i in 12:
		_scene.passer_un_mois()


func _incendie() -> void:
	for p in [Vector2i(16, 13), Vector2i(17, 13)]:
		ReglesCarte.lire_case(_scene.ville.carte, p.x, p.y).en_feu = true
	_scene.dessin.rafraichir()


func _ruine() -> void:
	var cases: Array[Vector2i] = [Vector2i(17, 13)]
	_scene.dessin.effets.signaler_des_destructions(cases, EffetsDeLaCarte.CAUSE_FEU)
	ReglesVille.raser(_scene.ville, 17, 13)
	_scene.dessin.rafraichir()


func _crue() -> void:
	for p in [Vector2i(7, 13), Vector2i(6, 15), Vector2i(9, 11)]:
		ReglesCarte.lire_case(_scene.ville.carte, p.x, p.y).mois_d_inondation = 3
	_scene.dessin.rafraichir()


## Les six bâtiments dessinés en S13, côte à côte le long d'une route.
func _batiments_de_s13() -> void:
	# Vitrine seulement : tous tournent, sinon ils seraient grisés (à l'arrêt).
	_scene.ville.main_d_oeuvre_ignoree = true
	for x in range(17, 29):
		_c("route", x, 22)
	var x := 17
	for id in ["petitAutel", "bassin", "bains", "forum", "odeon", "vigiles"]:
		_c(id, x, 21)
		x += 2
	_scene.dessin.rafraichir()
