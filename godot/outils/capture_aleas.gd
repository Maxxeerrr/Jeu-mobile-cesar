extends "res://outils/capture_belle_ville.gd"
## Outil de contrôle (pas une partie du jeu) : G2 « aléas ». Compose la belle ville, met le
## jeu en pause, puis déclenche chaque imprévu à la main (sans passer par le hasard) et
## photographie chaque étape de sa mise en scène. Rien n'est sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_aleas.gd -- <dossier>

const EN_FEU: Array[Vector2i] = [Vector2i(15, 17), Vector2i(14, 12), Vector2i(23, 13)]
const BRULE := Vector2i(14, 12)
const ETEINT := Vector2i(23, 13)
const EBOULE := Vector2i(11, 13)
const JARDIN := Vector2i(27, 13)
const CONTAMINEES: Array[Vector2i] = [Vector2i(18, 16), Vector2i(18, 17), Vector2i(18, 18)]


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_aleas"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _composer(),
		func() -> void: _attendre(120),
		func() -> void: _molette(_point_de_case(CENTRE), false, 10),
		func() -> void: _molette(_point_de_case(CENTRE), true, 6),
		func() -> void: _ecarter_le_curseur(),
		# Flamme errante : au début, puis à la fin du mois que le joueur a pour réagir.
		func() -> void: _allumer(),
		func() -> void: _attendre(60),
		func() -> void: _capturer("feu_debut_du_mois"),
		func() -> void: _vieillir_les_feux(0.95),
		func() -> void: _attendre(40),
		func() -> void: _capturer("feu_fin_du_mois"),
		# Un feu éteint par les gardiens, un autre détruit (étincelles vers le voisin).
		func() -> void: _eteindre_et_bruler(),
		func() -> void: _attendre(10),
		func() -> void: _capturer("feu_eteint_et_effondrement"),
		func() -> void: _attendre(70),
		func() -> void: _capturer("brulure_et_halos"),
		# Éboulement : tremblement, chute, gravats.
		func() -> void: _ebouler(),
		func() -> void: _attendre(15),
		func() -> void: _capturer("eboulement_tremble"),
		func() -> void: _attendre(30),
		func() -> void: _capturer("eboulement_chute"),
		func() -> void: _attendre(70),
		func() -> void: _capturer("gravats"),
		# Débordement du fleuve, puis la terre mouillée quand l'eau se retire.
		func() -> void: _faire_deborder(3),
		func() -> void: _attendre(60),
		func() -> void: _capturer("debordement"),
		func() -> void: _faire_deborder(0),
		func() -> void: _attendre(20),
		func() -> void: _capturer("terre_mouillee"),
		# Offrandes gâtées.
		func() -> void: _gater(true),
		func() -> void: _attendre(150),
		func() -> void: _capturer("offrandes_gatees"),
		func() -> void: _gater(false),
		# Contagion d'oubli.
		func() -> void: _contaminer(),
		func() -> void: _attendre(40),
		func() -> void: _capturer("contagion"),
		func() -> void: _attendre(100),
		func() -> void: _capturer("apres_la_contagion"),
		func() -> void: quit(),
	]


func _allumer() -> void:
	for p in EN_FEU:
		ReglesCarte.lire_case(_scene.ville.carte, p.x, p.y).en_feu = true
	_scene.dessin.rafraichir()


func _vieillir_les_feux(mois: float) -> void:
	for p in _scene.dessin.effets._feux:
		_scene.dessin.effets._feux[p]["naissance"] = float(_scene.dessin.effets._feux[p]["naissance"]) - mois


func _eteindre_et_bruler() -> void:
	var effets: EffetsDeLaCarte = _scene.dessin.effets
	var carte := _scene.ville.carte
	ReglesCarte.lire_case(carte, ETEINT.x, ETEINT.y).en_feu = false
	ReglesVille.raser(_scene.ville, BRULE.x, BRULE.y)
	# Le voisin prend feu à son tour : les étincelles sautent vers lui.
	ReglesCarte.lire_case(carte, BRULE.x + 1, BRULE.y).en_feu = true
	effets.nouveau_mois()
	var eteints: Array[Vector2i] = [ETEINT]
	var brules: Array[Vector2i] = [BRULE]
	effets.signaler_des_feux_eteints(eteints)
	effets.signaler_des_destructions(brules, EffetsDeLaCarte.CAUSE_FEU)
	var a_montrer: Array[Vector2i] = [ETEINT, BRULE]
	_scene.dessin.montrer_les_cases(a_montrer)
	_scene.dessin.rafraichir()


func _ebouler() -> void:
	ReglesVille.raser(_scene.ville, EBOULE.x, EBOULE.y)
	var cases: Array[Vector2i] = [EBOULE]
	_scene.dessin.effets.signaler_des_destructions(cases, EffetsDeLaCarte.CAUSE_EBOULEMENT)
	_scene.dessin.montrer_les_cases(cases)
	_scene.dessin.rafraichir()


func _faire_deborder(mois: int) -> void:
	ReglesCarte.lire_case(_scene.ville.carte, JARDIN.x, JARDIN.y).mois_d_inondation = mois
	_scene.dessin.rafraichir()


func _gater(gatee: bool) -> void:
	_scene.ville.mauvaise_recolte = gatee
	_scene.dessin.rafraichir()


func _contaminer() -> void:
	for p in CONTAMINEES:
		var c := ReglesCarte.lire_case(_scene.ville.carte, p.x, p.y)
		if c.maison != null:
			c.maison.niveau = DonneesMaisons.NIVEAU_LE_PLUS_BAS
	_scene.dessin.effets.signaler_une_contagion(CONTAMINEES)
	_scene.dessin.montrer_les_cases(CONTAMINEES)
	_scene.dessin.rafraichir()
