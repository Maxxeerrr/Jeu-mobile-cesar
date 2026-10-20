extends SceneTree
## Outil de contrôle (pas une partie du jeu) : lance le jeu, joue quelques
## gestes au doigt comme un vrai joueur, et enregistre des captures d'écran.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe -s outils/capture.gd -- <dossier>
##
## Les doigts sont simulés par de vrais évènements tactiles : ils passent par
## le même chemin que sur le téléphone (boutons, carte, glissé, pincement).

var _scene: SceneJeu
var _dossier: String
var _image: int = 0
var _etapes: Array[Callable] = []
var _attente: int = 0


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false # ne jamais toucher à la vraie partie
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures"
	DirAccess.make_dir_recursive_absolute(_dossier)

	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)

	_attente = 30
	_etapes = [
		func() -> void: _capturer("depart"),
		func() -> void: _scene.ecran_titre.montrer(true, _scene.get_viewport().get_visible_rect().size),
		func() -> void: _capturer("ecran_titre"),
		func() -> void: _toucher_bouton(_scene.ecran_titre._bouton_nouvelle_partie),
		func() -> void: _capturer("ecran_titre_confirmation"),
		func() -> void: _toucher_bouton(_scene.ecran_titre._bouton_continuer),
		func() -> void: _toucher_bouton(_scene.barre._boutons_categorie["base"]),
		func() -> void: _capturer("categorie_base"),
		func() -> void: _toucher_bouton(_scene.barre._boutons_batiment["parcelle"]),
		func() -> void: _toucher_case(Vector2i(20, 15)),
		func() -> void: _capturer("apercu_parcelle"),
		func() -> void: _toucher_bouton(_scene.barre.bouton_valider),
		func() -> void: _toucher_case(Vector2i(20, 15)),
		func() -> void: _capturer("apercu_refuse_case_occupee"),
		func() -> void: _toucher_bouton(_scene.barre.bouton_annuler),
		# Pose en série : parcelles en rectangle, puis routes en ligne.
		func() -> void: _toucher_bouton(_scene.barre.bouton_tracer),
		func() -> void: _glisser(_point_de_case(Vector2i(22, 16)), _point_de_case(Vector2i(25, 18))),
		func() -> void: _capturer("trace_parcelles"),
		func() -> void: _toucher_bouton(_scene.barre.bouton_valider),
		func() -> void: _capturer("trace_parcelles_posees"),
		func() -> void: _toucher_bouton(_scene.barre_haut._bouton_defaire),
		func() -> void: _capturer("trace_retour_defait_tout"),
		func() -> void: _toucher_bouton(_scene.barre._boutons_batiment["route"]),
		func() -> void: _glisser(_point_de_case(Vector2i(22, 16)), _point_de_case(Vector2i(28, 17))),
		func() -> void: _capturer("trace_route"),
		func() -> void: _toucher_bouton(_scene.barre.bouton_annuler),
		func() -> void: _toucher_bouton(_scene.barre._boutons_categorie["base"]),
		func() -> void: _poser_une_ville(),
		func() -> void: _capturer("ville"),
		func() -> void: _montrer_les_jauges(),
		func() -> void: _capturer("jauges_de_danger"),
		func() -> void: _toucher_case(Vector2i(17, 16)),
		func() -> void: _capturer("fiche_maison"),
		func() -> void: _mettre_le_feu(Vector2i(15, 18)),
		func() -> void: _capturer("feu_sur_la_ferme"),
		func() -> void: _bruler(Vector2i(17, 17)),
		func() -> void: _capturer("ruine_fumante"),
		func() -> void: _inonder(Vector2i(15, 18)),
		func() -> void: _capturer("ferme_inondee"),
		func() -> void: _glisser(Vector2(320, 200), Vector2(200, 150)),
		func() -> void: _capturer("apres_glisse"),
		func() -> void: _pincer(Vector2(320, 200), 120.0, 40.0),
		func() -> void: _capturer("apres_pincement"),
		func() -> void: _toucher_bouton(_scene.barre_haut._bouton_aide),
		func() -> void: _capturer("aide"),
		func() -> void: _toucher_bouton(_scene.aide._bouton_nouvelle_partie),
		func() -> void: _capturer("aide_confirmation"),
		func() -> void: _glisser(Vector2(300, 280), Vector2(300, 120)),
		func() -> void: _capturer("aide_defilee"),
		func() -> void: _scene.fin_de_partie.cacher(),
		func() -> void: _scene.aide.cacher(),
		func() -> void: _etape_du_tuto("accueil"),
		func() -> void: _capturer("tuto_accueil_reduit"),
		func() -> void: _toucher(_scene.tutoriel.get_global_rect().get_center()),
		func() -> void: _capturer("tuto_accueil_ouvert"),
		func() -> void: _etape_du_tuto("route"),
		func() -> void: _capturer("tuto_route"),
		func() -> void: _etape_du_tuto("conseils"),
		func() -> void: _toucher_bouton(_scene.barre._boutons_categorie["base"]),
		func() -> void: _capturer("tuto_menu_ouvert_texte_defilant"),
		func() -> void: _toucher_bouton(_scene.tutoriel._bouton_replier),
		func() -> void: _capturer("tuto_reduit"),
		func() -> void: _toucher_bouton(_scene.barre._boutons_categorie["base"]),
		func() -> void: _toucher(_scene.tutoriel.get_global_rect().get_center()),
		func() -> void: _etape_du_tuto("patience"),
		func() -> void: _capturer("tuto_patience"),
		func() -> void: _toucher_bouton(_scene.tutoriel._bouton_suivant),
		func() -> void: _capturer("tuto_apres_passer"),
		func() -> void: _toucher_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _capturer("tuto_quitte"),
		func() -> void: _toucher(Vector2(150, 14)),
		func() -> void: _capturer("details_en_haut"),
		func() -> void: _toucher(Vector2(150, 14)),
		func() -> void: _provoquer_la_fin(DonneesScenario.FIN_VICTOIRE, ""),
		func() -> void: _capturer("ecran_victoire"),
		func() -> void: _toucher_bouton(_scene.fin_de_partie._bouton_continuer),
		func() -> void: _capturer("partie_libre"),
		func() -> void: _provoquer_la_fin(DonneesScenario.FIN_DEFAITE, DonneesScenario.RAISON_DETTE),
		func() -> void: _capturer("ecran_defaite_dette"),
		func() -> void: quit(),
	]


func _process(_delta: float) -> bool:
	if _attente > 0:
		_attente -= 1
		return false
	if _etapes.is_empty():
		return false
	var etape: Callable = _etapes.pop_front()
	etape.call()
	_attente = 6
	return false


## Enregistre l'écran tel que le joueur le voit.
func _capturer(nom: String) -> void:
	_image += 1
	var chemin := "%s/%02d_%s.png" % [_dossier, _image, nom]
	root.get_texture().get_image().save_png(chemin)
	print("Capture : ", chemin)


## Les évènements tactiles sont en pixels de la fenêtre ; l'interface est
## en points (écran de base 640 × 360). On convertit.
func _vers_fenetre(point: Vector2) -> Vector2:
	return root.get_final_transform() * point


func _doigt(index: int, point: Vector2, appuye: bool) -> void:
	var toucher := InputEventScreenTouch.new()
	toucher.index = index
	toucher.position = _vers_fenetre(point)
	toucher.pressed = appuye
	Input.parse_input_event(toucher)


func _deplacer_doigt(index: int, point: Vector2, ecart: Vector2) -> void:
	var glisse := InputEventScreenDrag.new()
	glisse.index = index
	glisse.position = _vers_fenetre(point)
	glisse.relative = ecart
	Input.parse_input_event(glisse)


func _toucher(point: Vector2) -> void:
	_doigt(0, point, true)
	_doigt(0, point, false)


func _toucher_bouton(bouton: Control) -> void:
	_toucher(bouton.get_global_rect().get_center())


## Des dangers qui montent : on règle la ville pour voir les trois jauges.
func _montrer_les_jauges() -> void:
	_scene.ville.mecontentement = 65
	_scene.ville.mois_de_famine = 2
	_scene.ville.mois_de_dette = 4
	_scene.rafraichir_l_interface()


## Le point de l'écran où se trouve le milieu d'une case.
func _point_de_case(case_visee: Vector2i) -> Vector2:
	return _scene.dessin.get_global_transform() * Affichage.centre_sol(case_visee.x, case_visee.y)


## Touche le milieu d'une case de la carte.
func _toucher_case(case_visee: Vector2i) -> void:
	_toucher(_scene.dessin.get_global_transform() * Affichage.centre_sol(case_visee.x, case_visee.y))


func _glisser(depart: Vector2, arrivee: Vector2) -> void:
	_doigt(0, depart, true)
	for i in range(1, 11):
		var point := depart.lerp(arrivee, i / 10.0)
		_deplacer_doigt(0, point, (arrivee - depart) / 10.0)
	_doigt(0, arrivee, false)


## Deux doigts autour d'un centre, qui passent d'un écart à un autre.
func _pincer(centre: Vector2, ecart_depart: float, ecart_arrivee: float) -> void:
	var direction := Vector2(1, 0)
	_doigt(0, centre - direction * ecart_depart / 2.0, true)
	_doigt(1, centre + direction * ecart_depart / 2.0, true)
	for i in range(1, 11):
		var ecart := lerpf(ecart_depart, ecart_arrivee, i / 10.0)
		_deplacer_doigt(0, centre - direction * ecart / 2.0, Vector2.ZERO)
		_deplacer_doigt(1, centre + direction * ecart / 2.0, Vector2.ZERO)
	_doigt(0, centre - direction * ecart_arrivee / 2.0, false)
	_doigt(1, centre + direction * ecart_arrivee / 2.0, false)


## Une petite ville posée d'un coup (par la simulation, comme le joueur le
## ferait bouton par bouton), puis quelques mois qui passent.
func _poser_une_ville() -> void:
	var ville := _scene.ville
	ville.tresor = 20000
	for x in range(14, 23):
		ReglesVille.construire(ville, "route", x, 15)
		ReglesVille.construire(ville, "parcelle", x, 14)
		ReglesVille.construire(ville, "parcelle", x, 16)
	for b in [["puits", 16, 13], ["marche", 18, 17], ["temple", 20, 17], ["theatre", 22, 13],
			["ferme", 15, 18], ["grenier", 14, 17], ["vigiles", 19, 13], ["thermes", 17, 17],
			["ecole", 21, 13], ["forum", 23, 16], ["fontaine", 16, 17]]:
		ReglesVille.construire(ville, b[0], b[1], b[2])
	ville.ble = 300
	_scene.hasard = Hasard.jamais()
	for i in 10:
		_scene.passer_un_mois()


## Un bâtiment prend feu (pour voir le contour orange et la fiche).
func _mettre_le_feu(case_visee: Vector2i) -> void:
	ReglesCarte.lire_case(_scene.ville.carte, case_visee.x, case_visee.y).en_feu = true
	_scene.dessin.rafraichir()
	_toucher_case(case_visee)


## Un bâtiment brûle pour de bon : il disparaît et laisse une ruine fumante.
func _bruler(case_visee: Vector2i) -> void:
	var cases: Array[Vector2i] = [case_visee]
	_scene.dessin.effets.signaler_des_destructions(cases)
	ReglesVille.raser(_scene.ville, case_visee.x, case_visee.y)
	_scene.dessin.rafraichir()


## Une ferme inondée (et le feu éteint, pour y voir clair).
func _inonder(case_visee: Vector2i) -> void:
	var c := ReglesCarte.lire_case(_scene.ville.carte, case_visee.x, case_visee.y)
	c.en_feu = false
	c.mois_d_inondation = 2
	_scene.fiche.cacher()
	_scene.dessin.rafraichir()


## Termine la partie comme si le dernier mois venait de la gagner ou de la perdre.
func _provoquer_la_fin(fin: String, raison: String) -> void:
	var v := _scene.ville
	v.fin = fin
	v.raison_de_la_fin = raison
	v.fin_an = v.date.an
	v.fin_mois = v.date.mois
	v.population_max = maxi(v.population_max, ReglesMaisons.population(v))
	_scene._montrer_la_fin()


## Met le tutoriel à cette étape (pour la capture) ; la ville de démonstration a
## déjà plein de bâtiments, donc on n'appelle pas mettre_a_jour.
func _etape_du_tuto(id: String) -> void:
	for i in DonneesTuto.ETAPES.size():
		if DonneesTuto.ETAPES[i]["id"] == id:
			_scene.ville.tuto_etape = i
	_scene.tutoriel.rafraichir(_scene.ville)
