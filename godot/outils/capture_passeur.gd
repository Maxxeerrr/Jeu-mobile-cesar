extends "res://outils/capture_partie_jouee.gd"
## Outil de contrôle (pas une partie du jeu) : le Passeur qui rôde sur le fleuve (trois instants), puis
## la malédiction : il reparaît face à un jardin au bord de l'eau et frappe de sa lanterne. Rien n'est
## sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_passeur.gd -- <dossier>

var _jardin := Vector2i(-1, -1)


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_passeur"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _scene.changer_la_vitesse("pause"),
		func() -> void: _suivre(),
		func() -> void: _molette(get_root().get_visible_rect().size / 2.0, true, 5),
		func() -> void: _suivre(),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _attendre(20),
		func() -> void: _capturer("passeur_1"),
		func() -> void: _attendre(90),
		func() -> void: _suivre(),
		func() -> void: _capturer("passeur_2"),
		func() -> void: _attendre(240),
		func() -> void: _suivre(),
		func() -> void: _capturer("passeur_3"),
		func() -> void: _maudire_un_jardin(),
		func() -> void: _attendre(20),
		func() -> void: _etat("malediction_reapparition"),
		func() -> void: _attendre_la_frappe(0.25),
		func() -> void: _etat("malediction_frappe"),
		func() -> void: _attendre_la_frappe(0.6),
		func() -> void: _etat("malediction_onde"),
		func() -> void: _attendre(150),
		func() -> void: _capturer("malediction_apres"),
		func() -> void: quit(),
	]


func _suivre() -> void:
	_scene.commandes.centrer_sur(_scene.dessin.passeur._position())


## Un jardin sur la première case de terre qui touche le fleuve, loin du Passeur, puis maudit.
func _maudire_un_jardin() -> void:
	var ville: Ville = _scene.ville
	var passeur: Passeur = _scene.dessin.passeur
	for p in AidesDeTest.positions_du_terrain(ville.carte, "herbe", true):
		if p.x > 6 and p.y > 6 and p.x < ville.carte.largeur - 8 and p.y < ville.carte.hauteur - 8 \
				and ReglesCarte.est_dans_la_carte(ville.carte, p.x - 1, p.y) and ReglesCarte.lire_case(ville.carte, p.x - 1, p.y).terrain == "eau" \
				and absf(passeur._distance_la_plus_proche(Affichage.centre_sol(p.x, p.y)) - passeur._s) > 150.0:
			_jardin = p
			break
	ville.cadenas_ignores = true
	ReglesVille.construire(ville, "ferme", _jardin.x, _jardin.y)
	ReglesVille.construire(ville, "ferme", _jardin.x + 1, _jardin.y)
	for x in [_jardin.x, _jardin.x + 1]:
		ReglesCarte.lire_case(ville.carte, x, _jardin.y).mois_d_inondation = DonneesImprevus.MOIS_D_INONDATION
	_scene.commandes.centrer_sur(Affichage.centre_sol(_jardin.x, _jardin.y))
	_scene.dessin.rafraichir()


func _etat(nom: String) -> void:
	var p: Passeur = _scene.dessin.passeur
	print(nom, " opacite ", p._opacite, " fondu ", p._fondu, " frappe ", (Time.get_ticks_msec() / 1000.0 - _scene.dessin._debut_de_la_malediction) / DessinDeLaCarte.DUREE_DE_LA_FRAPPE,
			" lanterne ", p.lanterne(), " jardin ", Affichage.centre_sol(_jardin.x, _jardin.y))
	_capturer(nom)


## Attend que la frappe en soit à `avancee` (0 : elle part, 1 : finie) : l'étape se remet en tête de la
## liste tant que ce n'est pas le moment.
func _attendre_la_frappe(avancee: float) -> void:
	var dessin: DessinDeLaCarte = _scene.dessin
	if Time.get_ticks_msec() / 1000.0 < dessin._debut_de_la_malediction + avancee * DessinDeLaCarte.DUREE_DE_LA_FRAPPE \
			or not dessin.passeur.pret_a_frapper():
		_etapes.push_front(func() -> void: _attendre_la_frappe(avancee))
		_attendre(1)
