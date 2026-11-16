extends SceneTree
## Outil de contrôle (pas une partie du jeu) : lance le jeu, joue quelques
## gestes à la souris et au clavier comme un vrai joueur, et enregistre des
## captures d'écran.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture.gd -- <dossier>
##
## Les clics, la molette et les touches sont simulés par de vrais évènements :
## ils passent par le même chemin que ceux du joueur (boutons, carte, raccourcis).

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
		func() -> void: _scene.ecran_titre.montrer(true, _scene.get_viewport().get_visible_rect().size, "An 1, mois 1 · 0 âme"),
		func() -> void: _attendre_images(30),
		func() -> void: _capturer("ecran_titre"),
		func() -> void: _cliquer_bouton(_scene.ecran_titre._bouton_nouvelle_partie),
		func() -> void: _attendre_images(20),
		func() -> void: _capturer("ecran_titre_confirmation"),
		func() -> void: _cliquer_bouton(_scene.confirmation.contenu.get_child(2)),
		func() -> void: _attendre_images(20),
		func() -> void: _cliquer_bouton(_scene.ecran_titre._bouton_credits),
		func() -> void: _attendre_images(20),
		func() -> void: _capturer("credits"),
		func() -> void: _touche(KEY_ESCAPE),
		func() -> void: _attendre_images(20),
		func() -> void: _cliquer_bouton(_scene.ecran_titre._bouton_continuer),
		# Une catégorie, une maison : l'aperçu suit le curseur, un clic pose.
		func() -> void: _cliquer_bouton(_scene.barre._boutons_categorie["base"]),
		func() -> void: _capturer("categorie_base"),
		func() -> void: _survoler(_scene.barre._boutons_batiment["route"].get_global_rect().get_center()),
		func() -> void: _capturer("infobulle_du_menu_route"),
		func() -> void: _cliquer_bouton(_scene.barre._boutons_batiment["parcelle"]),
		func() -> void: _survoler(_point_de_case(Vector2i(20, 15))),
		func() -> void: _capturer("apercu_maison_vert_sous_le_curseur"),
		func() -> void: _cliquer(_point_de_case(Vector2i(20, 15))),
		func() -> void: _capturer("maison_posee_d_un_clic"),
		# Un bâtiment qui ne se trace pas : le puits. Un clic pose, il reste en main.
		func() -> void: _cliquer_bouton(_scene.barre._boutons_categorie["sante"]),
		func() -> void: _cliquer_bouton(_scene.barre._boutons_batiment["puits"]),
		func() -> void: _cliquer(_point_de_case(Vector2i(21, 15))),
		func() -> void: _capturer("puits_pose_apercu_rouge_dessus"),
		func() -> void: _cliquer(_point_de_case(Vector2i(21, 15))),
		func() -> void: _capturer("case_occupee_refusee"),
		func() -> void: _cliquer(_point_de_case(Vector2i(18, 15))),
		func() -> void: _cliquer(_point_de_case(Vector2i(16, 15))),
		func() -> void: _capturer("pose_en_serie_d_un_clic_chacun"),
		func() -> void: _ctrl_z(),
		func() -> void: _capturer("ctrl_z_defait_le_dernier"),
		func() -> void: _cliquer_bouton(_scene.barre._boutons_categorie["base"]),
		# Routes : on trace en glissant le clic gauche.
		func() -> void: _cliquer_bouton(_scene.barre._boutons_batiment["route"]),
		func() -> void: _appuyer(MOUSE_BUTTON_LEFT, _point_de_case(Vector2i(14, 17))),
		func() -> void: _glisser_jusqu_a(MOUSE_BUTTON_LEFT, _point_de_case(Vector2i(14, 17)), _point_de_case(Vector2i(20, 18))),
		func() -> void: _capturer("trace_route_en_cours"),
		func() -> void: _relacher(MOUSE_BUTTON_LEFT, _point_de_case(Vector2i(20, 18))),
		func() -> void: _capturer("trace_route_posee"),
		# Parcelles : un rectangle, puis Retour (le bouton) défait tout le tracé.
		func() -> void: _cliquer_bouton(_scene.barre._boutons_batiment["parcelle"]),
		func() -> void: _glisser(MOUSE_BUTTON_LEFT, _point_de_case(Vector2i(15, 19)), _point_de_case(Vector2i(18, 21))),
		func() -> void: _capturer("trace_parcelles_posees"),
		func() -> void: _cliquer_bouton(_scene.barre_haut._bouton_defaire),
		func() -> void: _capturer("trace_retour_defait_tout"),
		# Clic droit : on repose l'outil ; Échap : on referme la catégorie.
		func() -> void: _cliquer(_point_de_case(Vector2i(18, 12)), MOUSE_BUTTON_RIGHT),
		func() -> void: _capturer("clic_droit_repose_l_outil"),
		func() -> void: _touche(KEY_ESCAPE),
		func() -> void: _capturer("echap_ferme_la_categorie"),
		func() -> void: _poser_une_ville(),
		func() -> void: _capturer("ville"),
		func() -> void: _cliquer_bouton(_scene.mini_carte._boutons[3]),
		func() -> void: _capturer("vue_des_besoins"),
		func() -> void: _cliquer_bouton(_scene.mini_carte._boutons[3]),
		func() -> void: _survoler(_point_de_case(Vector2i(17, 16))),
		func() -> void: _capturer("infobulle_de_la_carte"),
		func() -> void: _survoler(_scene.barre_haut._oboles.get_global_rect().get_center()),
		func() -> void: _capturer("details_au_survol_des_oboles"),
		func() -> void: _survoler(_point_de_case(Vector2i(10, 20))),
		func() -> void: _cliquer_bouton(_scene.barre._boutons_categorie["culture"]),
		func() -> void: _survoler(_scene.barre._boutons_batiment["temple"].get_global_rect().get_center()),
		func() -> void: _capturer("infobulle_du_menu_temple"),
		func() -> void: _cliquer_bouton(_scene.barre._boutons_categorie["culture"]),
		func() -> void: _montrer_les_jauges(),
		func() -> void: _capturer("jauges_de_danger"),
		func() -> void: _cliquer(_point_de_case(Vector2i(17, 16)), MOUSE_BUTTON_RIGHT),
		func() -> void: _capturer("fiche_maison_au_clic_droit"),
		func() -> void: _mettre_le_feu(Vector2i(15, 18)),
		func() -> void: _capturer("feu_sur_la_ferme"),
		func() -> void: _bruler(Vector2i(17, 17)),
		func() -> void: _capturer("ruine_fumante"),
		func() -> void: _inonder(Vector2i(15, 18)),
		func() -> void: _capturer("ferme_inondee"),
		# La caméra : glissé au clic droit, à la molette, zoom, flèches, ZQSD.
		func() -> void: _glisser(MOUSE_BUTTON_RIGHT, Vector2(320, 200), Vector2(200, 150)),
		func() -> void: _capturer("apres_glisse_clic_droit"),
		func() -> void: _glisser(MOUSE_BUTTON_MIDDLE, Vector2(200, 150), Vector2(260, 200)),
		func() -> void: _capturer("apres_glisse_clic_molette"),
		func() -> void: _molette(Vector2(320, 200), true, 3),
		func() -> void: _capturer("apres_molette_zoom_avant"),
		func() -> void: _touche(KEY_NONE, KEY_MINUS),
		func() -> void: _touche(KEY_NONE, KEY_MINUS),
		func() -> void: _capturer("apres_touche_moins"),
		func() -> void: _tenir(KEY_RIGHT, true),
		func() -> void: _tenir(KEY_RIGHT, false),
		func() -> void: _capturer("apres_fleche_droite"),
		# La touche « S » d'un QWERTY est à la même place sur un AZERTY.
		func() -> void: _tenir(KEY_S, true),
		func() -> void: _tenir(KEY_S, false),
		func() -> void: _capturer("apres_touche_s_vers_le_bas"),
		# Le temps : Espace met en pause, 2 passe en ×2.
		func() -> void: _touche(KEY_SPACE),
		func() -> void: _capturer("pause_espace"),
		func() -> void: _touche(KEY_2),
		func() -> void: _capturer("vitesse_x2_touche_2"),
		func() -> void: _touche(KEY_1),
		# Le menu de pause (Échap, rien à annuler), puis les options, puis le journal.
		func() -> void: _touche(KEY_ESCAPE),
		func() -> void: _attendre_images(20),
		func() -> void: _capturer("menu_pause"),
		func() -> void: _cliquer_bouton(_scene.menu_pause.contenu.get_child(2)),
		func() -> void: _attendre_images(20),
		func() -> void: _capturer("options"),
		func() -> void: _touche(KEY_ESCAPE),
		func() -> void: _touche(KEY_ESCAPE),
		func() -> void: _attendre_images(20),
		func() -> void: _cliquer_bouton(_scene.barre_haut._bouton_journal),
		func() -> void: _capturer("journal"),
		func() -> void: _cliquer_bouton(_scene.barre_haut._bouton_journal),
		# L'aide : elle se fait défiler à la molette, Échap la ferme.
		func() -> void: _cliquer_bouton(_scene.barre_haut._bouton_aide),
		func() -> void: _capturer("aide"),
		func() -> void: _cliquer_bouton(_scene.aide._bouton_nouvelle_partie),
		func() -> void: _capturer("aide_confirmation"),
		func() -> void: _molette(Vector2(300, 200), false, 4),
		func() -> void: _capturer("aide_defilee"),
		func() -> void: _touche(KEY_ESCAPE),
		func() -> void: _capturer("aide_fermee_echap"),
		func() -> void: _scene.fin_de_partie.cacher(),
		func() -> void: _scene.aide.cacher(),
		func() -> void: _etape_du_tuto("accueil"),
		func() -> void: _capturer("tuto_accueil_reduit"),
		func() -> void: _cliquer(_scene.tutoriel.get_global_rect().get_center()),
		func() -> void: _capturer("tuto_accueil_ouvert"),
		func() -> void: _etape_du_tuto("route"),
		func() -> void: _capturer("tuto_route"),
		func() -> void: _etape_du_tuto("conseils"),
		func() -> void: _cliquer_bouton(_scene.barre._boutons_categorie["base"]),
		func() -> void: _capturer("tuto_menu_ouvert_texte_defilant"),
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_replier),
		func() -> void: _capturer("tuto_reduit"),
		func() -> void: _cliquer_bouton(_scene.barre._boutons_categorie["base"]),
		func() -> void: _cliquer(_scene.tutoriel.get_global_rect().get_center()),
		func() -> void: _etape_du_tuto("patience"),
		func() -> void: _capturer("tuto_patience"),
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_suivant),
		func() -> void: _capturer("tuto_apres_passer"),
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _capturer("tuto_quitte"),
		func() -> void: _cliquer(Vector2(150, 14)),
		func() -> void: _capturer("details_en_haut"),
		func() -> void: _cliquer(Vector2(150, 14)),
		func() -> void: _provoquer_la_fin(DonneesScenario.FIN_VICTOIRE, ""),
		func() -> void: _attendre_images(50),
		func() -> void: _capturer("ecran_victoire"),
		func() -> void: _cliquer_bouton(_scene.fin_de_partie._bouton_continuer),
		func() -> void: _capturer("partie_libre"),
		func() -> void: _provoquer_la_fin(DonneesScenario.FIN_DEFAITE, DonneesScenario.RAISON_DETTE),
		func() -> void: _attendre_images(50),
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
	_attente = maxi(_attente, 6)
	return false


## Laisse passer quelques images (fin d'un fondu de fenêtre) avant l'étape suivante.
func _attendre_images(images: int) -> void:
	_attente = images


## Enregistre l'écran tel que le joueur le voit.
func _capturer(nom: String) -> void:
	_image += 1
	var chemin := "%s/%02d_%s.png" % [_dossier, _image, nom]
	root.get_texture().get_image().save_png(chemin)
	print("Capture : ", chemin)


# ─── La souris ───

## Les évènements de souris sont en pixels de la fenêtre ; l'interface est
## en points (voir Affichage.ECHELLE_INTERFACE). On convertit.
func _vers_fenetre(point: Vector2) -> Vector2:
	return root.get_final_transform() * point


## Les boutons de la souris enfoncés pendant un glissé (pour les mouvements).
var _boutons_enfonces: int = 0


func _bouton(bouton: MouseButton, point: Vector2, appuye: bool) -> void:
	var masque := 1 << (bouton - 1)
	_boutons_enfonces = (_boutons_enfonces | masque) if appuye else (_boutons_enfonces & ~masque)
	var clic := InputEventMouseButton.new()
	clic.button_index = bouton
	clic.pressed = appuye
	clic.position = _vers_fenetre(point)
	clic.global_position = clic.position
	clic.button_mask = _boutons_enfonces
	Input.parse_input_event(clic)


func _bouger(point: Vector2, ecart: Vector2 = Vector2.ZERO) -> void:
	var mouvement := InputEventMouseMotion.new()
	mouvement.position = _vers_fenetre(point)
	mouvement.global_position = mouvement.position
	mouvement.relative = ecart
	mouvement.button_mask = _boutons_enfonces
	Input.parse_input_event(mouvement)


func _survoler(point: Vector2) -> void:
	_bouger(point)


func _appuyer(bouton: MouseButton, point: Vector2) -> void:
	_bouger(point)
	_bouton(bouton, point, true)


func _relacher(bouton: MouseButton, point: Vector2) -> void:
	_bouger(point)
	_bouton(bouton, point, false)


## Bouge la souris, bouton tenu, d'un point à l'autre (sans relâcher).
func _glisser_jusqu_a(_bouton_tenu: MouseButton, depart: Vector2, arrivee: Vector2) -> void:
	for i in range(1, 11):
		_bouger(depart.lerp(arrivee, i / 10.0), (arrivee - depart) / 10.0)


## Appuie, glisse et relâche.
func _glisser(bouton: MouseButton, depart: Vector2, arrivee: Vector2) -> void:
	_appuyer(bouton, depart)
	_glisser_jusqu_a(bouton, depart, arrivee)
	_relacher(bouton, arrivee)


func _cliquer(point: Vector2, bouton: MouseButton = MOUSE_BUTTON_LEFT) -> void:
	_appuyer(bouton, point)
	_bouton(bouton, point, false)


func _cliquer_bouton(bouton: Control) -> void:
	_cliquer(bouton.get_global_rect().get_center())


## Clique le milieu d'une case de la carte.
func _cliquer_case(case_visee: Vector2i) -> void:
	_cliquer(_point_de_case(case_visee))


## Des crans de molette, vers le haut (on se rapproche) ou vers le bas.
func _molette(point: Vector2, vers_le_haut: bool, crans: int) -> void:
	_bouger(point)
	var bouton := MOUSE_BUTTON_WHEEL_UP if vers_le_haut else MOUSE_BUTTON_WHEEL_DOWN
	for i in crans:
		_bouton(bouton, point, true)
		_bouton(bouton, point, false)


## Le point de l'écran où se trouve le milieu d'une case.
func _point_de_case(case_visee: Vector2i) -> Vector2:
	return _scene.dessin.get_global_transform() * Affichage.centre_sol(case_visee.x, case_visee.y)


# ─── Le clavier ───

func _evenement_de_touche(physique: Key, ecrite: Key, appuye: bool, ctrl: bool = false) -> InputEventKey:
	var touche := InputEventKey.new()
	touche.physical_keycode = physique
	touche.keycode = ecrite if ecrite != KEY_NONE else physique
	touche.ctrl_pressed = ctrl
	touche.pressed = appuye
	return touche


## Appuie et relâche une touche (repérée par sa place, ou par ce qui est écrit dessus).
func _touche(physique: Key, ecrite: Key = KEY_NONE) -> void:
	Input.parse_input_event(_evenement_de_touche(physique, ecrite, true))
	Input.parse_input_event(_evenement_de_touche(physique, ecrite, false))


## Enfonce ou relâche une touche qu'on tient (déplacement de la carte).
func _tenir(physique: Key, appuye: bool) -> void:
	Input.parse_input_event(_evenement_de_touche(physique, KEY_NONE, appuye))


## Ctrl+Z (la touche marquée « Z », où qu'elle soit).
func _ctrl_z() -> void:
	Input.parse_input_event(_evenement_de_touche(KEY_NONE, KEY_Z, true, true))
	Input.parse_input_event(_evenement_de_touche(KEY_NONE, KEY_Z, false, true))


## Des dangers qui montent : on règle la ville pour voir les trois jauges.
func _montrer_les_jauges() -> void:
	_scene.ville.mecontentement = 65
	_scene.ville.mois_de_famine = 2
	_scene.ville.mois_de_dette = 4
	_scene.rafraichir_l_interface()


## Une petite ville posée d'un coup (par la simulation, comme le joueur le
## ferait bouton par bouton), puis quelques mois qui passent.
func _poser_une_ville() -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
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
	_cliquer_case(case_visee)


## Un bâtiment brûle pour de bon : il disparaît et laisse une ruine fumante.
func _bruler(case_visee: Vector2i) -> void:
	var cases: Array[Vector2i] = [case_visee]
	_scene.dessin.effets.signaler_des_destructions(cases, EffetsDeLaCarte.CAUSE_FEU)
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
