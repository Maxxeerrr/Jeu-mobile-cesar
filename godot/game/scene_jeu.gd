class_name SceneJeu
extends Node2D
## La scène principale (traduction de src/game/SceneJeu.ts) : elle affiche la
## carte, fait tourner le temps, laisse construire à la souris et explique ce
## qu'on clique.
##
## Elle ne contient aucune règle de jeu : elle demande à la simulation ce qui
## est possible, et se contente de montrer sa réponse.

## La partie est-elle sauvegardée et reprise au lancement ? (Les outils de
## contrôle le coupent avant de lancer le jeu, pour ne pas toucher à la vraie
## partie du joueur.)
static var sauvegarde_active: bool = true
## L'écran titre ne s'affiche qu'au lancement de l'appli, pas après « Nouvelle partie ».
static var titre_deja_montre: bool = false

var ville: Ville
var dessin: DessinDeLaCarte
var commandes: CommandesDeCamera
var barre_haut: BarreDuHaut
var barre: BarreDeConstruction
var fiche: FicheDInformation
var aide: Aide
var fin_de_partie: FinDePartie
var tutoriel: Tutoriel
var vignette: Vignette
## G4 : le néant autour de l'île (fond fixe, derrière la carte).
var horizon: Horizon
## Combien de mois passent par tour d'horloge (pour que la lumière glisse sans sauter à ×2).
var _mois_par_tour: int = 1
var jauges: JaugesDeDanger
var sons: Sons
var ecran_titre: EcranTitre
var _vitesse_avant_le_titre: String = ""
## La vitesse d'avant l'ouverture de l'aide, remise à sa fermeture.
var _vitesse_avant_l_aide: String = ""
var _raison_apercu: Label
## La bulle du survol (bâtiment du menu, case de la carte).
var infobulle: Infobulle
## La case dont la bulle parle (-1 : aucune).
var _case_de_l_infobulle := Vector2i(-1, -1)
var _horloge: Timer
var _vitesse: String = "x1"
## Ce qui s'est passé le mois dernier, pour l'expliquer au joueur (ou {}).
var _dernier_rapport: Dictionary = {}

## Pose en série (S12.4) : un tracé est-il en cours, d'où il est parti, et les cases tracées.
var _trace_en_cours := false
var _trace_depart := Vector2i(-1, -1)
var _trace_arrivee := Vector2i(-1, -1)
var _serie: Array[Vector2i] = []
## Le clic gauche en cours sur la carte : où il a commencé, et s'il a glissé.
var _gauche_enfonce := false
var _gauche_depart := Vector2.ZERO
var _gauche_a_glisse := false
## Le bouton qui fait glisser la carte (clic droit ou clic molette).
var _bouton_de_camera: int = MOUSE_BUTTON_NONE
## La dernière position connue du curseur (pour l'aperçu quand la carte bouge).
var _position_souris := Vector2.ZERO
## La vitesse à remettre quand on relance le temps avec Espace.
var _vitesse_avant_la_pause: String = "x1"
## Le hasard de la partie. (Les outils de contrôle peuvent le remplacer.)
var hasard: Callable = Hasard.du_jeu()


func _ready() -> void:
	sons = Sons.new()
	add_child(sons)

	randomize()
	RenderingServer.set_default_clear_color(Affichage.COULEUR_FOND)
	# Tout l'écran (interface et carte) est agrandi d'un seul coup.
	get_window().content_scale_factor = Affichage.ECHELLE_INTERFACE
	get_window().min_size = Affichage.TAILLE_FENETRE_MINIMALE
	Raccourcis.installer()
	Curseur.installer()
	# On reprend la partie sauvegardée, ou on en commence une neuve.
	var partie_neuve := false
	if sauvegarde_active:
		ville = Stockage.lire()
	if ville == null:
		ville = ReglesVille.creer_ville()
		partie_neuve = true
		# La toute première partie commence par le tutoriel (pas les outils de
		# contrôle, pas les parties d'après).
		if sauvegarde_active and not Stockage.tuto_deja_vu():
			ville.tuto_etape = 0

	dessin = DessinDeLaCarte.new(ville)
	add_child(dessin)
	# Première photo de la ville : les animations partent de là.
	dessin.rafraichir()
	var rien: Array[Vector2i] = []
	dessin.meteo.changer(Meteo.meteo_du_mois(ville.date.an, ville.date.mois, Meteo.imprevu_visible(ville, rien)))

	horizon = Horizon.new()
	add_child(horizon)
	var interface := CanvasLayer.new()
	add_child(interface)

	# Le voile des bords de l'écran passe sous toute l'interface.
	vignette = Vignette.new()
	interface.add_child(vignette)

	fiche = FicheDInformation.new(ville)
	fiche.fermee.connect(_rafraichir_la_selection)
	interface.add_child(fiche)

	jauges = JaugesDeDanger.new()
	interface.add_child(jauges)

	tutoriel = Tutoriel.new()
	tutoriel.suivant_demande.connect(_tuto_suivant)
	tutoriel.quitter_demande.connect(_tuto_quitter)
	interface.add_child(tutoriel)

	barre_haut = BarreDuHaut.new()
	barre_haut.vitesse_choisie.connect(changer_la_vitesse)
	barre_haut.defaire_demande.connect(defaire)
	barre_haut.impot_change.connect(changer_l_impot)
	barre_haut.aide_demandee.connect(ouvrir_l_aide)
	barre_haut.taille_changee.connect(ranger)
	interface.add_child(barre_haut)

	barre = BarreDeConstruction.new()
	barre.outil_change.connect(func() -> void:
		abandonner_l_apercu()
		fiche.cacher()
		if _case_de_l_infobulle.x >= 0:
			_cacher_l_infobulle()
		# Ouvrir une catégorie ajoute une rangée de boutons : la carte doit
		# se replier pour ne pas passer dessous.
		ranger()
		_surligner_le_menu_du_tuto()
	)
	interface.add_child(barre)

	aide = Aide.new()
	aide.fermee.connect(_a_la_fermeture_de_l_aide)
	aide.nouvelle_partie_demandee.connect(nouvelle_partie)
	aide.tutoriel_demande.connect(relancer_le_tutoriel)
	interface.add_child(aide)

	# À l'ouverture, un rideau noir s'efface doucement.
	var rideau := ColorRect.new()
	rideau.color = Color(0.03, 0.05, 0.06, 1.0)
	rideau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rideau.set_anchors_preset(Control.PRESET_FULL_RECT) # couvre tout l'écran, quelle que soit sa taille
	interface.add_child(rideau)
	var fondu := create_tween()
	fondu.tween_property(rideau, "modulate:a", 0.0, 0.9).set_ease(Tween.EASE_OUT)
	fondu.tween_callback(rideau.queue_free)

	# L'écran de fin passe par-dessus tout le reste.
	fin_de_partie = FinDePartie.new()
	fin_de_partie.continuer_demande.connect(continuer_a_jouer)
	fin_de_partie.nouvelle_partie_demandee.connect(nouvelle_partie)

	_raison_apercu = Affichage.texte(14)
	_raison_apercu.add_theme_stylebox_override("normal", Affichage.boite(Color(0, 0, 0, 0.6)))
	_raison_apercu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_raison_apercu.visible = false
	interface.add_child(_raison_apercu)

	infobulle = Infobulle.new()
	interface.add_child(infobulle)
	barre.survol_commence.connect(func(texte: String, rect: Rect2) -> void:
		_case_de_l_infobulle = Vector2i(-1, -1)
		# La souris a quitté la carte : la zone d'un service survolé doit s'effacer aussi.
		if dessin.survol.x >= 0:
			dessin.survol = Vector2i(-1, -1)
			dessin.rafraichir_les_marques()
		infobulle.montrer_au_dessus(texte, rect))
	barre.survol_fini.connect(_cacher_l_infobulle)
	interface.add_child(fin_de_partie)

	ecran_titre = EcranTitre.new()
	ecran_titre.continuer_demande.connect(_fermer_l_ecran_titre)
	ecran_titre.nouvelle_partie_demandee.connect(func() -> void:
		if partie_neuve:
			_fermer_l_ecran_titre()
		else:
			nouvelle_partie()
	)
	interface.add_child(ecran_titre)

	commandes = CommandesDeCamera.new(dessin, dessin.largeur(), dessin.hauteur())

	ranger()
	commandes.cadrer_au_depart()
	barre_haut.marquer_la_vitesse(_vitesse)
	rafraichir_l_interface()

	_horloge = Timer.new()
	_horloge.wait_time = DonneesTemps.DUREE_DUN_MOIS_MS / 1000.0
	_horloge.timeout.connect(_au_top_d_horloge)
	add_child(_horloge)
	_horloge.start()

	get_viewport().size_changed.connect(ranger)

	# Une partie déjà terminée (sauvegardée sur l'écran de fin) le montre de nouveau.
	if ville.fin != DonneesScenario.FIN_AUCUNE:
		_montrer_la_fin()
	# Le tutoriel d'une partie neuve commence le temps arrêté : on lit d'abord.
	elif partie_neuve and ReglesTuto.est_actif(ville):
		changer_la_vitesse("pause")

	# Au lancement de l'appli : l'écran titre, le temps arrêté.
	if sauvegarde_active and not titre_deja_montre:
		titre_deja_montre = true
		_vitesse_avant_le_titre = _vitesse
		changer_la_vitesse("pause")
		ecran_titre.montrer(not partie_neuve, get_viewport().get_visible_rect().size)


# ─── La souris et le clavier ───
#
# Les appuis arrivent par _unhandled_input : un clic sur un bouton de
# l'interface ne touche donc jamais la carte. Les relâchements et les
# mouvements arrivent par _input, avant l'interface : un tracé ou un glissé
# qui finit au-dessus d'une barre se termine quand même.

func _unhandled_input(evenement: InputEvent) -> void:
	# Godot peut imiter un clic de souris à partir d'un toucher d'écran : on
	# l'ignore, sinon un même geste compterait deux fois.
	if evenement.device == InputEvent.DEVICE_ID_EMULATION:
		return

	if evenement is InputEventKey:
		_touche_du_clavier(evenement as InputEventKey)
	elif evenement is InputEventMouseButton:
		var clic := evenement as InputEventMouseButton
		if not clic.pressed:
			return
		match clic.button_index:
			MOUSE_BUTTON_LEFT:
				_appui_gauche(clic.position)
			MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_MIDDLE:
				_bouton_de_camera = clic.button_index
				commandes.commencer_le_glisse(clic.position)
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				commandes.a_la_molette(clic.button_index == MOUSE_BUTTON_WHEEL_UP, clic.position)
				_survoler(clic.position)


func _input(evenement: InputEvent) -> void:
	if evenement.device == InputEvent.DEVICE_ID_EMULATION:
		return

	if evenement is InputEventMouseMotion:
		_souris_bouge((evenement as InputEventMouseMotion).position)
	elif evenement is InputEventMouseButton and not (evenement as InputEventMouseButton).pressed:
		var clic := evenement as InputEventMouseButton
		if clic.button_index == MOUSE_BUTTON_LEFT:
			_relache_gauche(clic.position)
		elif clic.button_index == _bouton_de_camera and commandes.glisse_en_cours():
			# Un clic droit bref (sans glisser) annule ; un glissé a déplacé la carte.
			var simple_clic := commandes.finir_le_glisse()
			if simple_clic and clic.button_index == MOUSE_BUTTON_RIGHT:
				annuler(clic.position)


## Les flèches (ou ZQSD) déplacent la carte tant qu'on les tient.
func _process(delta: float) -> void:
	# Le temps de jeu des effets (traces, feux qui grandissent) suit l'horloge : il ne bouge
	# pas en pause.
	if dessin != null and _horloge != null and _horloge.wait_time > 0.0:
		dessin.effets.avancement_du_mois = 1.0 - _horloge.time_left / _horloge.wait_time
		# En pause, on garde le pas de la dernière vitesse (sinon la lumière sauterait).
		if _vitesse != "pause":
			_mois_par_tour = int(DonneesTemps.VITESSES[_vitesse])
		var mois_de_l_annee := LumiereDuRoyaume.mois_continu(ville.date.mois, dessin.effets.avancement_du_mois, _mois_par_tour)
		dessin.appliquer_la_lumiere(mois_de_l_annee)
		horizon.appliquer_la_lumiere(mois_de_l_annee)
		horizon.eclairer(dessin.meteo.eclair)
	if commandes == null or _un_ecran_couvre_le_jeu():
		return
	# Ctrl+Z est un raccourci : la touche Z ne doit pas en plus bouger la carte.
	if Input.is_key_pressed(KEY_CTRL):
		return
	var direction := Input.get_vector(Raccourcis.GAUCHE, Raccourcis.DROITE, Raccourcis.HAUT, Raccourcis.BAS)
	if direction != Vector2.ZERO:
		# On tire la carte dans l'autre sens : la vue part vers la flèche.
		commandes.deplacer_de(-direction * Affichage.VITESSE_CLAVIER * delta)
		_survoler(_position_souris)


## Un écran plein (titre, aide, fin de partie) est-il ouvert par-dessus le jeu ?
func _un_ecran_couvre_le_jeu() -> bool:
	return ecran_titre.visible or aide.visible or fin_de_partie.visible


func _touche_du_clavier(touche: InputEventKey) -> void:
	if touche.is_action_pressed(Raccourcis.PLEIN_ECRAN):
		_basculer_le_plein_ecran()
		return
	if ecran_titre.visible or fin_de_partie.visible:
		return
	if touche.is_action_pressed(Raccourcis.ANNULER):
		if aide.visible:
			aide.cacher()
		else:
			annuler()
		return
	if aide.visible:
		return

	if touche.is_action_pressed(Raccourcis.PAUSE):
		_basculer_la_pause()
	elif touche.is_action_pressed(Raccourcis.VITESSE_1):
		changer_la_vitesse("x1")
	elif touche.is_action_pressed(Raccourcis.VITESSE_2):
		changer_la_vitesse("x2")
	elif touche.is_action_pressed(Raccourcis.RETOUR):
		if ReglesVille.peut_annuler(ville):
			defaire()
	elif touche.is_action_pressed(Raccourcis.ZOOM_PLUS, true):
		commandes.zoomer_au_milieu(true)
		_survoler(_position_souris)
	elif touche.is_action_pressed(Raccourcis.ZOOM_MOINS, true):
		commandes.zoomer_au_milieu(false)
		_survoler(_position_souris)


## Espace : arrête le temps, ou le relance à la vitesse d'avant.
func _basculer_la_pause() -> void:
	if _vitesse == "pause":
		changer_la_vitesse(_vitesse_avant_la_pause)
	else:
		_vitesse_avant_la_pause = _vitesse
		changer_la_vitesse("pause")


func _basculer_le_plein_ecran() -> void:
	var fenetre := get_window()
	fenetre.mode = Window.MODE_WINDOWED if fenetre.mode == Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN


## Clic droit bref ou Échap : on recule d'un pas (tracé en cours, bâtiment en
## main, fiche ouverte, catégorie ouverte, dans cet ordre). Un clic droit sur
## la carte quand il n'y a plus rien à annuler ouvre la fiche de la case.
func annuler(clic_droit_sur: Variant = null) -> void:
	if _trace_en_cours:
		_gauche_enfonce = false
		abandonner_l_apercu()
	elif barre.outil != BarreDeConstruction.AUCUN_OUTIL:
		barre.reposer_l_outil()
	elif fiche.visible:
		fiche.cacher()
		_rafraichir_la_selection()
	elif barre.a_une_categorie_ouverte():
		barre.fermer_la_categorie()
	elif clic_droit_sur is Vector2 and _est_sur_la_carte(clic_droit_sur):
		cliquer_la_carte(clic_droit_sur)


func _appui_gauche(position_ecran: Vector2) -> void:
	# Un clic sur une barre ou la fiche ne touche pas la carte.
	if not _est_sur_la_carte(position_ecran):
		return
	_gauche_enfonce = true
	_gauche_a_glisse = false
	_gauche_depart = position_ecran
	# Routes et parcelles : le glissé trace une ligne ou un rectangle.
	if ReglesTrace.est_en_serie(barre.outil):
		_commencer_le_trace(position_ecran)


func _souris_bouge(position_ecran: Vector2) -> void:
	_position_souris = position_ecran
	if commandes.glisse_en_cours():
		commandes.suivre_le_glisse(position_ecran)
		return
	if _trace_en_cours:
		_suivre_le_trace(position_ecran)
		return
	if _gauche_enfonce and position_ecran.distance_to(_gauche_depart) >= Affichage.GLISSEMENT_MINIMAL:
		_gauche_a_glisse = true
	_survoler(position_ecran)
	_bulle_de_la_carte(position_ecran)


## Sans rien en main, la bulle dit ce qu'il y a sous le curseur.
func _bulle_de_la_carte(position_ecran: Vector2) -> void:
	if barre.outil != BarreDeConstruction.AUCUN_OUTIL or not _est_sur_la_carte(position_ecran):
		if _case_de_l_infobulle.x >= 0:
			_cacher_l_infobulle()
		return
	var case_survolee := Affichage.case_sous(commandes.ecran_vers_monde(position_ecran))
	if not ReglesCarte.est_dans_la_carte(ville.carte, case_survolee.x, case_survolee.y):
		if _case_de_l_infobulle.x >= 0:
			_cacher_l_infobulle()
		return
	if case_survolee != dessin.survol:
		dessin.survol = case_survolee
		dessin.rafraichir_les_marques()
	_case_de_l_infobulle = case_survolee
	infobulle.montrer_pres_du_curseur(_decrire_la_case(case_survolee), position_ecran)


func _cacher_l_infobulle() -> void:
	_case_de_l_infobulle = Vector2i(-1, -1)
	infobulle.cacher()
	if dessin.survol.x >= 0:
		dessin.survol = Vector2i(-1, -1)
		dessin.rafraichir_les_marques()


## Ce qu'il y a sur une case, en une à trois lignes.
func _decrire_la_case(case_visee: Vector2i) -> String:
	var c := ReglesCarte.lire_case(ville.carte, case_visee.x, case_visee.y)
	if c.batiment == Case.AUCUN_BATIMENT:
		return String(DonneesCarte.NOM_DU_TERRAIN.get(c.terrain, String(c.terrain).capitalize()))
	var diagnostic: Variant = ReglesMaisons.diagnostic_de_la_maison(ville, case_visee.x, case_visee.y)
	var lignes: Array[String] = []
	if diagnostic != null:
		lignes.append("%s · %s" % [DonneesMaisons.NOM_DU_NIVEAU[diagnostic["niveau"]], Affichage.ames(diagnostic["habitants"])])
	else:
		lignes.append(DonneesBatiments.BATIMENTS[c.batiment]["nom"])
	if c.en_feu:
		lignes.append("EN FEU")
	elif c.est_a_l_arret():
		lignes.append("À l'arrêt : il manque des travailleurs")
	lignes.append("Clic : fiche détaillée")
	return "\n".join(lignes)


func _relache_gauche(position_ecran: Vector2) -> void:
	if not _gauche_enfonce:
		return
	_gauche_enfonce = false

	if _trace_en_cours:
		_suivre_le_trace(position_ecran)
		_trace_en_cours = false
		valider()
		_survoler(position_ecran)
		return

	# Un clic qui a glissé n'est pas un clic : on ne pose rien.
	if _gauche_a_glisse or not _est_sur_la_carte(position_ecran):
		return
	cliquer_la_carte(position_ecran)


## Avec un bâtiment en main, l'aperçu (vert ou rouge) suit le curseur.
## Le survol ne fait qu'informer : rien n'est construit sans clic.
func _survoler(position_ecran: Vector2) -> void:
	if barre == null or barre.outil == BarreDeConstruction.AUCUN_OUTIL or _trace_en_cours:
		return
	if not _est_sur_la_carte(position_ecran):
		if dessin.case_visee.x >= 0:
			abandonner_l_apercu()
		return
	var case_survolee := Affichage.case_sous(commandes.ecran_vers_monde(position_ecran))
	if not ReglesCarte.est_dans_la_carte(ville.carte, case_survolee.x, case_survolee.y):
		if dessin.case_visee.x >= 0:
			abandonner_l_apercu()
		return
	if case_survolee != dessin.case_visee:
		viser(case_survolee.x, case_survolee.y)


## Le point de l'écran tombe-t-il sur la carte, et pas sur l'interface ?
func _est_sur_la_carte(position_ecran: Vector2) -> bool:
	if not commandes.est_dans_la_zone(position_ecran):
		return false
	if _un_ecran_couvre_le_jeu():
		return false
	if barre_haut.get_global_rect().has_point(position_ecran):
		return false
	if tutoriel.visible and tutoriel.get_global_rect().has_point(position_ecran):
		return false
	if fiche.visible and fiche.get_global_rect().has_point(position_ecran):
		return false
	for zone in barre.zones_occupees():
		if zone.has_point(position_ecran):
			return false
	return true


## Un clic sur la carte, à cet endroit de l'écran.
func cliquer_la_carte(position_ecran: Vector2) -> void:
	var case_cliquee := Affichage.case_sous(commandes.ecran_vers_monde(position_ecran))
	var x := case_cliquee.x
	var y := case_cliquee.y

	# Sans outil en main, cliquer la carte ouvre la fiche d'info.
	if barre.outil == BarreDeConstruction.AUCUN_OUTIL:
		abandonner_l_apercu()
		fiche.montrer(x, y)
		_rafraichir_la_selection()
		return

	if not ReglesCarte.est_dans_la_carte(ville.carte, x, y):
		return

	# Un clic pose (ou démolit) tout de suite ; le bâtiment reste en main pour
	# en poser un autre, et l'aperçu reprend sous le curseur.
	viser(x, y)
	valider()
	viser(x, y)


# ─── Construire en série ───

func _commencer_le_trace(position_ecran: Vector2) -> void:
	fiche.cacher()
	_trace_en_cours = true
	_trace_depart = _case_du_curseur(position_ecran)
	_trace_arrivee = Vector2i(-1, -1)
	_suivre_le_trace(position_ecran)


## La case sous le curseur, ramenée dans la carte (on peut déborder en glissant).
func _case_du_curseur(position_ecran: Vector2) -> Vector2i:
	var c := Affichage.case_sous(commandes.ecran_vers_monde(position_ecran))
	return Vector2i(clampi(c.x, 0, ville.carte.largeur - 1), clampi(c.y, 0, ville.carte.hauteur - 1))


func _suivre_le_trace(position_ecran: Vector2) -> void:
	var arrivee := _case_du_curseur(position_ecran)
	if arrivee == _trace_arrivee:
		return
	_trace_arrivee = arrivee
	_serie = ReglesTrace.cases_du_trace(barre.outil, _trace_depart, arrivee)
	_actualiser_l_apercu_de_la_serie()


## Colore les cases tracées (vert : posable, rouge : refusée) et dit le prix.
func _actualiser_l_apercu_de_la_serie() -> void:
	var outil := barre.outil
	var posables := ReglesVille.cases_constructibles(ville, outil, _serie)
	var refusees: Array[Vector2i] = []
	for p in _serie:
		if not posables.has(p):
			refusees.append(p)

	dessin.case_visee = Vector2i(-1, -1)
	dessin.serie_posable = posables
	dessin.serie_refusee = refusees
	dessin.rafraichir_les_marques()

	if posables.is_empty():
		_raison_apercu.text = ReglesVille.peut_construire(ville, outil, _serie[0].x, _serie[0].y).message
	else:
		_raison_apercu.text = "Relâchez pour construire %d case%s : %d oboles%s" % [
			posables.size(), "" if posables.size() == 1 else "s",
			posables.size() * ReglesVille.cout_de(outil),
			"" if refusees.is_empty() else " (%d ignorée%s)" % [refusees.size(), "" if refusees.size() == 1 else "s"]]
	_raison_apercu.visible = true
	_placer_la_raison()


# ─── Construire ───

## Montre l'aperçu vert ou rouge sur la case visée.
func viser(x: int, y: int) -> void:
	var outil := barre.outil

	if outil == BarreDeConstruction.AUCUN_OUTIL:
		return

	var verdict := ReglesVille.peut_demolir(ville, x, y) if outil == BarreDeConstruction.DEMOLIR \
			else ReglesVille.peut_construire(ville, outil, x, y)

	dessin.case_visee = Vector2i(x, y)
	dessin.outil_apercu = "" if outil == BarreDeConstruction.DEMOLIR else outil
	dessin.couleur_apercu = Affichage.COULEUR_APERCU_POSSIBLE if verdict.ok else Affichage.COULEUR_APERCU_REFUSE
	dessin.rafraichir_les_marques()

	if verdict.ok:
		_raison_apercu.text = "Clic : démolir" if outil == BarreDeConstruction.DEMOLIR \
				else "Clic : construire (%d oboles)" % ReglesVille.cout_de(outil)
	else:
		_raison_apercu.text = verdict.message
	_raison_apercu.visible = true
	_placer_la_raison()


## Le joueur confirme : on construit ou on démolit pour de bon.
##
## On redemande à la simulation au lieu de croire l'aperçu : un mois a pu
## passer entre-temps et changer le trésor ou le blé. Si elle refuse, on
## montre la nouvelle raison plutôt que de ne rien faire en silence.
func valider() -> void:
	if not _serie.is_empty():
		if barre.outil != BarreDeConstruction.AUCUN_OUTIL:
			if ReglesVille.construire_en_serie(ville, barre.outil, _serie) > 0:
				sons.jouer("pose")
		sauvegarder()
		abandonner_l_apercu()
		dessin.rafraichir()
		rafraichir_l_interface()
		return

	var cible := dessin.case_visee
	var outil := barre.outil

	if cible.x < 0 or outil == BarreDeConstruction.AUCUN_OUTIL:
		return

	var resultat := ReglesVille.demolir(ville, cible.x, cible.y) if outil == BarreDeConstruction.DEMOLIR \
			else ReglesVille.construire(ville, outil, cible.x, cible.y)

	sauvegarder()

	if resultat.ok:
		sons.jouer("demolition" if outil == BarreDeConstruction.DEMOLIR else "pose")
		abandonner_l_apercu()
	else:
		viser(cible.x, cible.y)

	dessin.rafraichir()
	rafraichir_l_interface()


func defaire() -> void:
	ReglesVille.annuler_la_derniere_action(ville)
	sauvegarder()
	abandonner_l_apercu()
	dessin.rafraichir()
	rafraichir_l_interface()


func abandonner_l_apercu() -> void:
	_trace_en_cours = false
	_serie.clear()
	dessin.serie_posable = []
	dessin.serie_refusee = []
	dessin.case_visee = Vector2i(-1, -1)
	dessin.outil_apercu = ""
	dessin.rafraichir_les_marques()
	_raison_apercu.visible = false


# ─── L'écran titre ───

func _fermer_l_ecran_titre() -> void:
	ecran_titre.cacher()
	if _vitesse_avant_le_titre != "":
		changer_la_vitesse(_vitesse_avant_le_titre)
		_vitesse_avant_le_titre = ""
	aide.rafraichir_le_son()


# ─── La fin de partie ───

## Montre l'écran de victoire ou de défaite, et arrête le temps.
func _montrer_la_fin() -> void:
	changer_la_vitesse("pause")
	tutoriel.visible = false
	abandonner_l_apercu()
	fiche.cacher()
	if aide.visible:
		_vitesse_avant_l_aide = ""
		aide.cacher()
	fin_de_partie.montrer(ville, get_viewport().get_visible_rect().size)


## « Continuer à jouer » après la victoire : partie libre, sans objectif.
func continuer_a_jouer() -> void:
	if ReglesScenario.continuer_en_partie_libre(ville):
		sauvegarder()
		fin_de_partie.cacher()
		changer_la_vitesse("x1")
		rafraichir_l_interface()


# ─── La sauvegarde ───

## Range la partie dans le fichier. Appelé après chaque action du joueur et
## chaque mois qui passe.
func sauvegarder() -> void:
	if sauvegarde_active:
		Stockage.ecrire(ville)


## Efface la sauvegarde et recommence une partie neuve.
func nouvelle_partie() -> void:
	if sauvegarde_active:
		Stockage.effacer()
	get_tree().reload_current_scene()


## Quand l'appli passe à l'arrière-plan ou se ferme (téléphone : on change
## d'appli, on éteint l'écran), on range la partie une dernière fois.
func _notification(quoi: int) -> void:
	if quoi == NOTIFICATION_APPLICATION_PAUSED or quoi == NOTIFICATION_WM_CLOSE_REQUEST 			or quoi == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if ville != null:
			sauvegarder()


# ─── L'aide ───

## Ouvre le mini tuto (ou le referme) ; le jeu se met en pause pendant la lecture.
func ouvrir_l_aide() -> void:
	if aide.visible:
		aide.cacher()
		return
	abandonner_l_apercu()
	fiche.cacher()
	_vitesse_avant_l_aide = _vitesse
	changer_la_vitesse("pause")
	aide.montrer()


func _a_la_fermeture_de_l_aide() -> void:
	if _vitesse_avant_l_aide != "":
		changer_la_vitesse(_vitesse_avant_l_aide)
		_vitesse_avant_l_aide = ""
	_rafraichir_le_tuto()


# ─── Le tutoriel ───

## « Suivant » ou « Passer l'étape ».
func _tuto_suivant() -> void:
	ReglesTuto.suivant(ville)
	_apres_un_changement_du_tuto()


## « Quitter le tutoriel ».
func _tuto_quitter() -> void:
	ReglesTuto.quitter(ville)
	_apres_un_changement_du_tuto()


## Depuis l'Aide : « Revoir le tutoriel ».
func relancer_le_tutoriel() -> void:
	ReglesTuto.relancer(ville)
	aide.cacher()
	_apres_un_changement_du_tuto()


## L'étape a changé (le joueur a fait ce qu'on demandait, ou touché un bouton).
func _apres_un_changement_du_tuto() -> void:
	ReglesTuto.mettre_a_jour(ville)

	if not ReglesTuto.est_actif(ville):
		# Terminé ou quitté : une nouvelle partie ne le relancera pas toute seule.
		if sauvegarde_active:
			Stockage.marquer_tuto_vu()
	elif ReglesTuto.etape_actuelle(ville)["id"] == "patience" and _vitesse == "pause":
		# On attend que les habitants arrivent : le temps repart (×2).
		changer_la_vitesse("x2")

	sauvegarder()
	_rafraichir_le_tuto()


## Écrit l'étape en cours, sauf quand un écran (Aide, fin de partie) est ouvert.
func _rafraichir_le_tuto() -> void:
	tutoriel.rafraichir(ville)
	if aide.visible or fin_de_partie.visible:
		tutoriel.visible = false
	_surligner_le_menu_du_tuto()


## Pendant le tutoriel, le bouton à cliquer pulse en turquoise.
func _surligner_le_menu_du_tuto() -> void:
	if barre == null:
		return
	var menu := {} if not ReglesTuto.est_actif(ville) else Tutoriel.menu_a_montrer(ReglesTuto.etape_actuelle(ville)["id"])
	var batiments: Array[String] = []
	batiments.assign(menu.get("batiments", []))
	barre.surligner(String(menu.get("categorie", "")), batiments)


# ─── Le temps ───

func changer_la_vitesse(vitesse: String) -> void:
	_vitesse = vitesse
	barre_haut.marquer_la_vitesse(vitesse)
	if _horloge != null:
		_horloge.paused = vitesse == "pause"


## Le bouton d'impôt fait tourner les taux : bas, normal, haut, bas…
func changer_l_impot() -> void:
	var taux := DonneesEconomie.TAUX_D_IMPOT
	var rang := taux.find(ville.taux_d_impot)
	ReglesDepenses.changer_le_taux_d_impot(ville, taux[(rang + 1) % taux.size()])
	sauvegarder()
	rafraichir_l_interface()


## Un tour d'horloge : à ×2, deux mois passent d'un coup.
func _au_top_d_horloge() -> void:
	for i in int(DonneesTemps.VITESSES[_vitesse]):
		passer_un_mois()


## Les sons du mois qui vient de passer : la fin de partie couvre tout le
## reste ; sinon les dangers (alerte, feu, destructions), puis les bonnes
## nouvelles (une maison qui monte).
func _jouer_les_sons_du_mois(detruites: Array[Vector2i]) -> void:
	var r := _dernier_rapport
	if ville.fin != DonneesScenario.FIN_AUCUNE:
		sons.jouer("victoire" if ville.fin == DonneesScenario.FIN_VICTOIRE else "defaite")
		return
	var famine_qui_commence: bool = r["famine"] and ville.mois_de_famine == 1
	if famine_qui_commence or not r["emeute"].is_empty():
		sons.jouer("alerte")
	if not r["imprevus"]["nouveaux_feux"].is_empty():
		sons.jouer("feu")
	if not detruites.is_empty():
		sons.jouer("demolition")
	if dessin.effets.montees > 0:
		sons.jouer("evolution")


## Un mois passe : la simulation avance, l'écran suit.
func passer_un_mois() -> void:
	# La partie est finie (gagnée ou perdue) : le temps s'arrête.
	if ville.fin != DonneesScenario.FIN_AUCUNE:
		changer_la_vitesse("pause")
		return

	_dernier_rapport = ReglesTemps.passer_un_mois(ville, hasard)
	sauvegarder()

	var imprevus: Dictionary = _dernier_rapport["imprevus"]
	dessin.effets.nouveau_mois()
	var detruites: Array[Vector2i] = []
	for cause in [[imprevus["batiments_brules"], EffetsDeLaCarte.CAUSE_FEU],
			[imprevus["effondrements"], EffetsDeLaCarte.CAUSE_EBOULEMENT],
			[_dernier_rapport["emeute"], EffetsDeLaCarte.CAUSE_REVOLTE]]:
		var cases: Array[Vector2i] = []
		for perdu in cause[0]:
			cases.append(Vector2i(perdu["x"], perdu["y"]))
		dessin.effets.signaler_des_destructions(cases, cause[1])
		detruites.append_array(cases)
	dessin.effets.signaler_des_feux_eteints(imprevus["feux_eteints"])
	dessin.effets.signaler_une_contagion(imprevus["epidemie"])

	var a_montrer: Array[Vector2i] = detruites.duplicate()
	a_montrer.append_array(imprevus["feux_eteints"])
	a_montrer.append_array(imprevus["fermes_inondees"])
	a_montrer.append_array(imprevus["epidemie"])
	dessin.montrer_les_cases(a_montrer)
	dessin.meteo.changer(Meteo.meteo_du_mois(ville.date.an, ville.date.mois, Meteo.imprevu_visible(ville, a_montrer)))

	if ville.fin != DonneesScenario.FIN_AUCUNE:
		_montrer_la_fin()

	dessin.rafraichir()
	rafraichir_l_interface()
	_jouer_les_sons_du_mois(detruites)

	# Le trésor et le blé ont changé : un aperçu affiché peut être devenu
	# faux, on le recalcule.
	if dessin.case_visee.x >= 0:
		viser(dessin.case_visee.x, dessin.case_visee.y)
	elif not _serie.is_empty():
		_actualiser_l_apercu_de_la_serie()


# ─── L'écran ───

## Range l'interface pour la taille d'écran actuelle.
##
## La carte occupe l'espace entre les deux barres : sans cela, les dernières
## rangées seraient cachées dessous et on ne pourrait pas y construire. La
## barre du bas grandit quand une catégorie est ouverte, donc on relit sa
## hauteur à chaque fois.
func ranger() -> void:
	var ecran := get_viewport().get_visible_rect().size

	vignette.placer(ecran)
	horizon.placer(ecran)
	barre_haut.placer(ecran.x)
	fiche.placer(barre_haut.hauteur())
	jauges.placer(ecran.x, barre_haut.hauteur())
	barre.placer(ecran)

	var haut := Affichage.HAUTEUR_BARRE_HAUT
	var zone := Rect2(0, haut, ecran.x, ecran.y - haut - barre.hauteur_occupee())
	commandes.definir_la_zone(zone)
	aide.placer(zone)
	tutoriel.placer(ecran.x, barre_haut.hauteur(), ecran.y - barre.hauteur_occupee())
	if fin_de_partie.visible:
		fin_de_partie.placer(ecran)
	if ecran_titre.visible:
		ecran_titre.placer(ecran)
	_placer_la_raison()


func _placer_la_raison() -> void:
	var ecran := get_viewport().get_visible_rect().size
	_raison_apercu.size = Vector2.ZERO
	var taille := _raison_apercu.get_combined_minimum_size()
	_raison_apercu.size = taille
	_raison_apercu.position = Vector2((ecran.x - taille.x) / 2.0,
			ecran.y - barre.hauteur_occupee() - 40.0 - taille.y - 6.0)


func _rafraichir_la_selection() -> void:
	dessin.case_choisie = fiche.case_choisie
	dessin.rafraichir_les_marques()


func rafraichir_l_interface() -> void:
	# Le joueur a peut-être fait ce que demandait l'étape du tutoriel.
	if ReglesTuto.mettre_a_jour(ville):
		_apres_un_changement_du_tuto()
	_rafraichir_le_tuto()
	barre_haut.ecrire_l_impot("Impôt : %s" % DonneesEconomie.NOM_DU_TAUX[ville.taux_d_impot])
	_ecrire_les_finances()
	barre_haut.rendre_le_defaire_disponible(ReglesVille.peut_annuler(ville))
	var eco := DonneesEconomie
	jauges.mettre_a_jour([
		{"nom": "Mécontent.", "valeur": ville.mecontentement, "maximum": eco.MECONTENTEMENT_MAXIMUM, "seuil": eco.SEUIL_DE_REFUS_DE_L_IMPOT},
		{"nom": "Disette", "valeur": ville.mois_de_famine, "maximum": eco.MOIS_DE_FAMINE_TOLERES + 1, "seuil": -1},
		{"nom": "Dette", "valeur": ville.mois_de_dette, "maximum": eco.MOIS_DE_DETTE_AVANT_DEFAITE, "seuil": -1},
	])
	fiche.rafraichir()
	_rafraichir_la_selection()


## La barre du haut. Sur la ligne principale : date, oboles, âmes, offrandes,
## tribut et imprévus du mois. Dans les détails : objectif, révolte, famine,
## émeute, travailleurs et dépenses.
func _ecrire_les_finances() -> void:
	var rapport := _dernier_rapport
	var morceaux: Array[String] = []
	var revolte := ReglesMecontentement.refus_de_l_impot(ville)
	var tribut_proche := ReglesDepenses.tribut_en_approche(ville.date)

	# L'objectif, et le temps qu'il reste pour l'atteindre.
	var habitants := ReglesMaisons.population(ville)
	if ville.partie_libre:
		morceaux.append("Partie libre : %s" % Affichage.ames(habitants))
	else:
		morceaux.append("Objectif %d/%d (fin an %d)" % [
			habitants, DonneesScenario.OBJECTIF_DE_POPULATION, DonneesScenario.AN_LIMITE])

	# Le mécontentement et la dette ont leur jauge ; reste le message de révolte.
	var alertes: Array[String] = []
	if revolte:
		alertes.append("TROUBLES : impôt refusé")

	var travail := ReglesMainDOeuvre.bilan(ville)
	var manque_de_bras: bool = travail["batiments_a_l_arret"] > 0
	morceaux.append("Travailleurs %d/%d%s" % [travail["utilises"], travail["disponibles"],
			" (%d bâtiment(s) à l'arrêt)" % travail["batiments_a_l_arret"] if manque_de_bras else ""])

	var depenses := "Entretien %d/mois" % ReglesDepenses.entretien_du_mois(ville)
	if not rapport.is_empty() and rapport["tribut"] > 0:
		depenses += " · Tribut payé : %d%s" % [rapport["tribut"], " (impayé !)" if rapport["tribut_impaye"] else ""]
	morceaux.append(depenses)

	var mois := ReglesDepenses.mois_avant_le_tribut(ville.date)
	var tribut := "Tribut au Roi Pâle %s : %d" % ["ce mois-ci" if mois == 0 else "dans %d mois" % mois, ReglesDepenses.tribut_prevu(ville)] \
			if tribut_proche else "Tribut dans %d mois" % mois

	# Les alertes passent en premier : la ligne est courte, la fin peut être coupée.
	var imprevus_decrits: Array[String] = []
	if not rapport.is_empty():
		if rapport["famine"]:
			var abandons: int = rapport["habitations_abandonnees"]
			alertes.append("Disette d'offrandes (%d mois)%s" % [ville.mois_de_famine, " : %d habitation(s) abandonnée(s)" % abandons if abandons > 0 else ""])

		imprevus_decrits = _decrire_les_imprevus(rapport)

		if not rapport["emeute"].is_empty():
			alertes.append("TROUBLES DES OMBRES : %s détruit(s)" % _noms(rapport["emeute"]))

	var alerte: bool = ReglesScenario.objectif_en_alerte(ville) or revolte or manque_de_bras \
			or (not rapport.is_empty() and (rapport["famine"] or not rapport["emeute"].is_empty()))

	var principale: Array[String] = ["An %d, mois %d" % [ville.date.an, ville.date.mois],
			Affichage.coloree("%d oboles" % ville.tresor, Affichage.COULEUR_OBOLES),
			Affichage.coloree(Affichage.ames(habitants), Affichage.COULEUR_AMES),
			Affichage.coloree("%d offrandes" % ville.ble, Affichage.COULEUR_OFFRANDES), tribut]
	principale.append_array(imprevus_decrits)
	barre_haut.ecrire(" · ".join(principale), tribut_proche or not imprevus_decrits.is_empty())

	alertes.append_array(morceaux)
	barre_haut.ecrire_les_finances("  ·  ".join(alertes), alerte)


## Les noms des bâtiments perdus, séparés par des virgules.
func _noms(perdus: Array) -> String:
	var noms: Array[String] = []
	for perdu in perdus:
		noms.append(DonneesBatiments.BATIMENTS[perdu["batiment"]]["nom"])
	return ", ".join(noms)


## Les imprévus du mois, en quelques mots chacun.
func _decrire_les_imprevus(rapport: Dictionary) -> Array[String]:
	var imprevus: Dictionary = rapport["imprevus"]
	var messages: Array[String] = []
	var en_feu := 0
	for c in ville.carte.cases:
		if c.en_feu:
			en_feu += 1

	if en_feu > 0:
		messages.append("FLAMME ERRANTE : %d bâtiment(s) en feu, gardiens !" % en_feu)
	if not imprevus["batiments_brules"].is_empty():
		messages.append("Flamme errante : %s détruit(s)" % _noms(imprevus["batiments_brules"]))
	if not imprevus["feux_eteints"].is_empty():
		messages.append("%d feu(x) éteint(s) par les gardiens" % imprevus["feux_eteints"].size())
	if imprevus["crue"]:
		messages.append("DÉBORDEMENT DU FLEUVE : %d jardin(s) inondé(s)" % imprevus["fermes_inondees"].size())
	if ville.mauvaise_recolte:
		messages.append("OFFRANDES GÂTÉES cette année !" if imprevus["mauvaise_recolte_annoncee"] else "Offrandes gâtées")
	if not imprevus["epidemie"].is_empty():
		messages.append("CONTAGION D'OUBLI : %d habitation(s) abandonnée(s)" % imprevus["epidemie"].size())
	if not imprevus["effondrements"].is_empty():
		messages.append("Éboulement : %s" % _noms(imprevus["effondrements"]))

	return messages
