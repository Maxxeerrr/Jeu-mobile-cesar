extends "res://outils/capture_belle_ville.gd"
## Outil de contrôle (session « jouable », pas une partie du jeu) : les captures avant / après de
## `docs/jouable/`. Une vraie partie neuve sur la carte classique ; le joueur automatique **prudent**
## (`simuler_partie_prudente.gd`, mêmes règles, cadenas compris) la joue, et on photographie :
##   1. le début de la partie (ce que voit le joueur à la seconde 0) ;
##   2. la ville à 1 500 habitants ;
##   3. une alerte (un incendie dans la ville) ;
##   4. la ville pleine (an 7) ;
##   5. l'écran de fin (après le mois 12 de l'an 10).
## L'écran titre se photographie à part avec `photo_du_menu.gd`. Rien n'est sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_jouable.gd -- <dossier> [difficulte]

const JoueurPrudent := preload("res://outils/simuler_partie_prudente.gd")

var _joueur: Object
var _plan: Array = []
var _construit: Array[bool] = []
var _prochaine_ferme: int = 0
var _hasard: Callable
var _mois_joues: int = 0


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_jouable"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_hasard = Hasard.du_jeu()
	seed(1)
	_etapes = [
		func() -> void: _commencer_comme_une_vraie_partie(),
		func() -> void: _attendre(120),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _capturer("debut_de_partie"),
		func() -> void: _scene.proclamation.tout_effacer(),
		func() -> void: _jouer_jusqu_aux_habitants(1500, 60),
		func() -> void: _cadrer_la_ville(4),
		func() -> void: _attendre(90),
		func() -> void: _capturer("ville_1500_habitants"),
		func() -> void: _allumer_un_incendie(),
		func() -> void: _attendre(60),
		func() -> void: _capturer("alerte_incendie"),
		func() -> void: _jouer_jusqu_au_mois(78),
		func() -> void: _cadrer_la_ville(2),
		func() -> void: _attendre(90),
		func() -> void: _capturer("ville_pleine"),
		func() -> void: _jouer_jusqu_au_mois(119),
		func() -> void: _scene.passer_un_mois(),
		func() -> void: _attendre(150),
		func() -> void: _capturer("ecran_de_fin"),
		func() -> void: print("Fin : %d habitants, score %d" % [ReglesMaisons.population(_scene.ville), ReglesScenario.score(_scene.ville)]),
		func() -> void: quit(),
	]


## Ce que fait le jeu pour une vraie partie neuve quand la sauvegarde est active (SceneJeu._ready) : le temps
## arrêté, la carte d'annonce du début du règne et son message dans le journal.
func _commencer_comme_une_vraie_partie() -> void:
	var difficulte: String = OS.get_cmdline_user_args()[1] if OS.get_cmdline_user_args().size() > 1 else ""
	if difficulte != "" and difficulte != _scene.ville.difficulte:
		print("(difficulté demandée : %s — la partie de l'outil reste celle de la scène)" % difficulte)
	_scene.changer_la_vitesse("pause")
	var carte: bool = _scene._temps_forts_actifs()
	if carte:
		_scene.proclamation.annoncer(AnnoncesDuRegne.debut_de_regne())
	_scene.journal.ajouter(SceneJeu.message_du_debut_de_regne(), Journal.GRAVITE_INFO, "An 1, mois 1", not carte, "debut")
	_joueur = JoueurPrudent.new()
	_plan = _joueur._plan_etendu()
	_joueur._terres_a_jardins = _joueur._terres_de_l_ouest(_scene.ville, _plan)
	_construit.resize(_plan.size())
	_construit.fill(false)


func _un_mois() -> void:
	var ville: Ville = _scene.ville
	_mois_joues += 1
	_prochaine_ferme = _joueur._jouer_le_tour(ville, _plan, _construit, _prochaine_ferme, _mois_joues)
	ReglesTemps.passer_un_mois(ville, _hasard)


func _jouer_jusqu_aux_habitants(habitants: int, mois_au_plus: int) -> void:
	while ReglesMaisons.population(_scene.ville) < habitants and _mois_joues < mois_au_plus:
		_un_mois()
	_rafraichir()


func _jouer_jusqu_au_mois(mois: int) -> void:
	while _mois_joues < mois and _scene.ville.fin == DonneesScenario.FIN_AUCUNE:
		_un_mois()
	_rafraichir()


func _rafraichir() -> void:
	_scene.dessin.rafraichir()
	_scene.rafraichir_l_interface()
	print("Mois %d : %d habitants, trésor %d" % [_mois_joues, ReglesMaisons.population(_scene.ville), _scene.ville.tresor])


func _cadrer_la_ville(crans_de_zoom: int) -> void:
	var centre := _centre_de_la_ville()
	_molette(_point_de_case(centre), false, 10)
	_molette(_point_de_case(centre), true, crans_de_zoom)
	_scene.commandes.centrer_sur(Affichage.centre_sol(centre.x, centre.y))
	_ecarter_le_curseur()


func _allumer_un_incendie() -> void:
	var ville: Ville = _scene.ville
	var centre := _centre_de_la_ville()
	for rayon in 12:
		for dy in range(-rayon, rayon + 1):
			for dx in range(-rayon, rayon + 1):
				var x := centre.x + dx
				var y := centre.y + dy
				if ReglesCarte.est_dans_la_carte(ville.carte, x, y):
					var c := ReglesCarte.lire_case(ville.carte, x, y)
					if ReglesImprevus.peut_bruler(c) and c.maison != null:
						c.en_feu = true
						_scene.dessin.rafraichir()
						_scene.rafraichir_l_interface()
						return


func _centre_de_la_ville() -> Vector2i:
	var somme := Vector2.ZERO
	var n := 0
	var carte: Carte = _scene.ville.carte
	for i in carte.cases.size():
		if carte.cases[i].maison != null:
			somme += Vector2(i % carte.largeur, i / carte.largeur)
			n += 1
	return Vector2i(somme / maxi(n, 1)) if n > 0 else Vector2i(24, 24)
