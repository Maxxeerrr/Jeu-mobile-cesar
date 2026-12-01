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

## Dit au joueur que sa partie n'a pas pu être relue (fichier abîmé ou trop ancien).
const MESSAGE_DE_SAUVEGARDE_ILLISIBLE: String = "La partie enregistrée n'a pas pu être relue : une copie est gardée, une nouvelle partie commence."
## Le premier message d'une vraie partie neuve : le but du règne (REGLES.md, 17) et comment lancer le temps.
static func message_du_debut_de_regne() -> String:
	# Mission 2 : « chaque année » était faux pour l'an 1 (les décrets commencent à DonneesDecrets.PREMIER_AN).
	return ("Votre règne dure %d ans : faites grandir la ville des morts pour faire le plus gros score. " \
			+ "Dès l'an %d, le Roi donne chaque année un ordre : le tenir vous permet de bâtir un étage de son Colosse. " \
			+ "Évitez la dette. Le temps est arrêté : cliquez ▶ en haut (ou Espace) quand vous êtes prêt.") \
			% [DonneesScenario.AN_LIMITE, DonneesDecrets.PREMIER_AN]


## L'annonce du journal quand des cadenas s'ouvrent (REGLES.md, 18) : trois noms au plus, le reste est dans
## les menus du bas (2026-11-22 : jusqu'à 17 noms d'un coup remplissaient l'écran).
## `de` et `a` : les numéros des ouvertures annoncées (DonneesOuverture.OUVERTURES), bornes comprises.
static func texte_des_ouvertures(de: int, a: int) -> String:
	var noms: Array[String] = []
	for i in range(de, a + 1):
		for batiment: String in DonneesOuverture.OUVERTURES[i]["batiments"]:
			noms.append(String(DonneesBatiments.BATIMENTS[batiment]["nom"]))
	if noms.size() > 3:
		return "Nouveaux bâtiments : %s et %d autres (menus du bas)." % [", ".join(noms.slice(0, 3)), noms.size() - 3]
	return "Nouveau : %s." % ", ".join(noms)


## L'écran titre ne s'affiche qu'au lancement de l'appli, pas après « Nouvelle partie ».
static var titre_deja_montre: bool = false
## Le numéro de carte choisi pour la prochaine partie neuve (REGLES.md, 19.5) ; garde sa valeur pendant le rechargement.
static var numero_de_carte_voulu: int = DonneesGeneration.NUMERO_CLASSIQUE
## La difficulté choisie pour la prochaine partie neuve (REGLES.md, 21.1) ; garde sa valeur pendant le rechargement.
static var difficulte_voulue: String = DonneesDifficulte.DIFFICULTE_DE_DEPART
## Le prochain chargement de la scène lance la partie d'apprentissage (bouton « Tutoriel ») au lieu de la vraie
## partie (2026-11-21). Elle n'est jamais sauvegardée : la vraie partie reste intacte.
static var lancer_le_tuto: bool = false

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
## Nuit 3 : l'étalonnage de tout l'écran de jeu (nuit, ombres colorées, halo).
var etalonnage: Etalonnage
## Combien de mois passent par tour d'horloge (pour que la lumière glisse sans sauter à ×2).
var _mois_par_tour: int = 1
## Nuit 3 : le HUD compact (mini-carte, objectifs, journal).
var mini_carte: MiniCarte
var objectifs: PanneauObjectifs
var journal: Journal
## Les dangers en cours, au centre sous la barre du haut (2026-11-18).
var alertes: BandeauDesAlertes
## Mission 2 : la carte d'annonce des temps forts du règne (AnnoncesDuRegne pour les mots).
var proclamation: Proclamation
var edit_du_roi: EditDuRoi
var _vitesse_avant_l_edit: String = ""
var finances: FenetreDesFinances
var _vitesse_avant_les_finances: String = ""
## 2026-12-01 : les bâtiments détruits, triés par sorte (le temps s'arrête tant qu'elle est ouverte).
var ruines_a_rebatir: FenetreDesRuines
var _vitesse_avant_les_ruines: String = ""
## 2026-12-01 : tous les objectifs, avec leurs explications (le panneau du jeu n'en montre qu'un résumé).
var fenetre_des_objectifs: FenetreDesObjectifs
var _vitesse_avant_les_objectifs: String = ""
## 2026-12-01 : toutes les alertes (le bandeau n'en montre que 2), et la dernière liste reçue.
var fenetre_des_alertes: FenetreDesAlertes
var _dernieres_alertes: Array[Dictionary] = []
## Nouvelles terres (REGLES.md, 23) : la fenêtre des terres du Roi, et combien de terres le Roi permettait au dernier
## message (-1 : pas encore lu ; au chargement, on ne réannonce pas).
var fenetre_des_terres: FenetreDesTerres
var _terres_permises_annoncees: int = -1
## 2026-12-01 (Max : « toutes les infos sont à l'écran ») : les marques d'eau, de maladie et de ruines ne sont plus
## toujours sur la carte ; seulement celles de l'alerte regardée (survol 3 s, clic ou « Voir » 10 s).
var _alerte_regardee: String = ""
var _regard_jusqu_a: int = 0
## Le joueur veut voir les objectifs (le bouton du haut les ouvre et les ferme).
var _objectifs_voulus := true
var _variations: Dictionary = {}
var sons: Sons
var ecran_titre: EcranTitre
var _vitesse_avant_le_titre: String = ""
## Nuit 3 : les fenêtres des menus (pause, options, crédits, confirmation) et le calque de l'interface.
var menu_pause: Fenetre
var options: Fenetre
var credits: Fenetre
var confirmation: Fenetre
## Le choix de la carte d'une nouvelle partie (REGLES.md, 19.5).
var choix_de_la_carte: Fenetre
var _interface: CanvasLayer
var _partie_neuve := false
## La vitesse d'avant l'ouverture du menu de pause.
var _vitesse_avant_le_menu: String = ""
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
## Le joueur a cliqué « Quitter le tutoriel » (il ne l'a pas fini).
var _tuto_abandonne := false


func _ready() -> void:
	sons = Sons.new()
	add_child(sons)
	Reglages.actuels = Reglages.lire() if sauvegarde_active else Reglages.new()
	Reglages.actuels.appliquer(get_window() if sauvegarde_active else null)

	randomize()
	RenderingServer.set_default_clear_color(Affichage.COULEUR_FOND)
	# Tout l'écran (interface et carte) est agrandi d'un seul coup. Audit PC : selon la taille choisie dans les
	# Options et la hauteur de la fenêtre ; les tests (sauvegarde coupée) gardent l'ancienne échelle de référence.
	if sauvegarde_active:
		Reglages.actuels.appliquer_l_echelle(get_window())
		get_window().size_changed.connect(func() -> void: Reglages.actuels.appliquer_l_echelle(get_window()))
	else:
		get_window().content_scale_factor = Affichage.ECHELLE_INTERFACE
	get_window().min_size = Affichage.TAILLE_FENETRE_MINIMALE
	# Le titre de la fenêtre (le nom du projet, qui fixe le dossier de sauvegarde, ne change pas).
	get_window().title = Affichage.NOM_DU_JEU
	Raccourcis.installer()
	Curseur.installer()
	# On reprend la partie sauvegardée, ou on en commence une neuve.
	var partie_neuve := false
	var sauvegarde_illisible := false
	if lancer_le_tuto:
		ville = ReglesTuto.creer_partie_de_tuto()
		partie_neuve = true
		# Audit du 2026-11-25 : dans la partie d'apprentissage, on ne peut ni démolir ni reconstruire. Pas
		# d'imprévus (feu, crue, maladie…) : ils pouvaient ruiner la ville sans recours. On les apprend en vraie partie.
		hasard = Hasard.jamais()
	elif sauvegarde_active:
		ville = Stockage.lire()
		if ville == null:
			sauvegarde_illisible = Stockage.mettre_de_cote_si_illisible()
	# Une vraie partie ne lance plus le tutoriel toute seule : il a son bouton dans le menu principal.
	if ville == null:
		ville = ReglesVille.creer_ville(numero_de_carte_voulu, difficulte_voulue)
		partie_neuve = true

	dessin = DessinDeLaCarte.new(ville)
	add_child(dessin)
	# Première photo de la ville : les animations partent de là.
	dessin.rafraichir()
	var rien: Array[Vector2i] = []
	dessin.meteo.changer(Meteo.meteo_du_mois(ville.date.an, ville.date.mois, Meteo.imprevu_visible(ville, rien)))

	horizon = Horizon.new()
	add_child(horizon)
	# Nuit 3 : l'étalonnage de l'écran (la ville et le néant) ; l'interface est au-dessus, intacte.
	etalonnage = Etalonnage.new()
	add_child(etalonnage)
	var interface := CanvasLayer.new()
	interface.layer = 2
	add_child(interface)

	# Le voile des bords de l'écran passe sous toute l'interface.
	vignette = Vignette.new()
	interface.add_child(vignette)

	fiche = FicheDInformation.new(ville)
	fiche.fermee.connect(_rafraichir_la_selection)
	fiche.repos_demande.connect(_basculer_le_repos)
	interface.add_child(fiche)

	mini_carte = MiniCarte.new(ville)
	interface.add_child(mini_carte)
	mini_carte.vue_demandee.connect(func() -> void:
		dessin.basculer_la_vue_des_besoins()
		mini_carte.marquer_la_vue(dessin.vue_des_besoins)
		mini_carte.marquer_le_service(dessin.service_montre))
	mini_carte.service_choisi.connect(_montrer_le_service)
	objectifs = PanneauObjectifs.new()
	objectifs.resume = true
	objectifs.tout_voir_demande.connect(ouvrir_les_objectifs)
	objectifs.fermeture_demandee.connect(basculer_les_objectifs)
	objectifs.declaration_suivante_demandee.connect(passer_a_la_declaration_suivante)
	objectifs.etage_du_colosse_demande.connect(batir_l_etage_du_colosse)
	# Session « jouable » : « Voir le quartier » centre la vue sur le quartier presque illuminé.
	objectifs.terres_demandees.connect(func() -> void: ouvrir_les_terres())
	objectifs.quartier_demande.connect(func(case_: Vector2i) -> void:
		commandes.centrer_sur(Affichage.centre_sol(case_.x, case_.y)))
	interface.add_child(objectifs)
	journal = Journal.new()
	journal.fermeture_demandee.connect(basculer_le_journal)
	interface.add_child(journal)

	tutoriel = Tutoriel.new()
	tutoriel.suivant_demande.connect(_tuto_suivant)
	tutoriel.quitter_demande.connect(_tuto_quitter)
	interface.add_child(tutoriel)
	# Les objectifs cèdent la place à la bulle du tutoriel, quel que soit ce qui l'a montrée.
	tutoriel.visibility_changed.connect(func() -> void:
		if objectifs != null:
			_ranger_le_cote_droit())

	barre_haut = BarreDuHaut.new()
	barre_haut.vitesse_choisie.connect(changer_la_vitesse)
	barre_haut.defaire_demande.connect(defaire)
	barre_haut.impot_change.connect(changer_l_impot)
	barre_haut.aide_demandee.connect(ouvrir_l_aide)
	barre_haut.taille_changee.connect(ranger)
	barre_haut.objectifs_demandes.connect(basculer_les_objectifs)
	barre_haut.journal_demande.connect(basculer_le_journal)
	barre_haut.menu_demande.connect(ouvrir_le_menu)
	interface.add_child(barre_haut)
	alertes = BandeauDesAlertes.new()
	interface.add_child(alertes)
	alertes.action_demandee.connect(func(cle: String) -> void:
		_agir_depuis_une_alerte(cle))
	alertes.toutes_demandees.connect(ouvrir_les_alertes)
	alertes.alerte_regardee.connect(regarder_l_alerte)
	alertes.nouveau_danger.connect(func() -> void: sons.jouer("alerte"))

	barre = BarreDeConstruction.new()
	barre.outil_change.connect(func() -> void:
		Curseur.choisir("normal" if barre.outil == BarreDeConstruction.AUCUN_OUTIL \
				else ("demolir" if barre.outil == BarreDeConstruction.DEMOLIR else "poser"))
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

	# Mission 2 : les temps forts du règne (début, décrets, paliers, Colosse) sur une carte d'annonce.
	proclamation = Proclamation.new()
	proclamation.action_demandee.connect(_agir_depuis_une_annonce)
	interface.add_child(proclamation)
	# Nuit 5 : l'ordre du Roi et son jugement arrivent sur un grand parchemin qui arrête le temps.
	edit_du_roi = EditDuRoi.new()
	edit_du_roi.action_demandee.connect(_agir_depuis_une_annonce)
	edit_du_roi.tous_lus.connect(func() -> void:
		if _vitesse_avant_l_edit != "":
			changer_la_vitesse(_vitesse_avant_l_edit)
			_vitesse_avant_l_edit = "")
	interface.add_child(edit_du_roi)
	# Refonte du HUD : la carte d'annonce affichée prend une place du plafond des pastilles (docs/HUD.md).
	proclamation.affichage_change.connect(func() -> void:
		journal.reserver_des_places(1 if proclamation.est_ouverte() else 0))
	journal.non_lus_change.connect(barre_haut.marquer_les_non_lus)

	aide = Aide.new()
	aide.fermee.connect(_a_la_fermeture_de_l_aide)
	# Audit PC : la vraie fenêtre de confirmation (« Effacer la partie en cours ? »), par-dessus l'aide.
	aide.nouvelle_partie_demandee.connect(func() -> void: _ouvrir(confirmation))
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
	fin_de_partie.nouvelle_partie_demandee.connect(_choisir_la_carte)

	_raison_apercu = ThemeHud.texte(Affichage.TEXTE_HUD + 1, Affichage.HUD_TEXTE)
	_raison_apercu.add_theme_stylebox_override("normal", ThemeHud.bulle())
	_raison_apercu.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_raison_apercu.visible = false
	interface.add_child(_raison_apercu)

	infobulle = Infobulle.new()
	interface.add_child(infobulle)
	barre.batiment_ferme_touche.connect(func(batiment: String) -> void:
		journal.ajouter("%s : %s" % [DonneesBatiments.BATIMENTS[batiment]["nom"], BarreDeConstruction.comment_l_ouvrir(batiment).trim_prefix("Fermé : ")],
				Journal.GRAVITE_INFO, "An %d, mois %d" % [ville.date.an, ville.date.mois], true, "ferme"))
	barre.survol_commence.connect(func(texte: String, rect: Rect2) -> void:
		_case_de_l_infobulle = Vector2i(-1, -1)
		# La souris a quitté la carte : la zone d'un service survolé doit s'effacer aussi.
		if dessin.survol.x >= 0:
			dessin.survol = Vector2i(-1, -1)
			dessin.rafraichir_les_marques()
		infobulle.montrer_au_dessus(texte, rect))
	barre.survol_fini.connect(_cacher_l_infobulle)
	# Mission 2 : le panneau des objectifs aussi (les pastilles de la frise des sceaux).
	for source in [barre_haut, mini_carte, alertes, objectifs, proclamation]:
		source.survol_commence.connect(func(texte: String, rect: Rect2) -> void:
			_case_de_l_infobulle = Vector2i(-1, -1)
			infobulle.montrer_en_dessous(texte, rect) if source != mini_carte else infobulle.montrer_au_dessus(texte, rect))
		source.survol_fini.connect(_cacher_l_infobulle)
	alertes.case_demandee.connect(func(case_: Vector2i) -> void:
		commandes.centrer_sur(Affichage.centre_sol(case_.x, case_.y))
		var a_montrer: Array[Vector2i] = [case_]
		dessin.montrer_les_cases(a_montrer))
	interface.add_child(fin_de_partie)

	_partie_neuve = partie_neuve
	_interface = interface
	ecran_titre = EcranTitre.new()
	ecran_titre.continuer_demande.connect(_fermer_l_ecran_titre)
	ecran_titre.nouvelle_partie_demandee.connect(_nouvelle_partie_depuis_le_menu)
	ecran_titre.tutoriel_demande.connect(_lancer_la_partie_de_tuto)
	ecran_titre.comment_jouer_demande.connect(func() -> void:
		_au_dessus(aide)
		aide.montrer())
	ecran_titre.options_demandees.connect(_ouvrir_les_options)
	ecran_titre.credits_demandes.connect(func() -> void: _ouvrir(credits))
	ecran_titre.quitter_demande.connect(quitter)
	interface.add_child(ecran_titre)
	# Sur le menu principal, le HUD du jeu s'efface : seule la ville vit derrière.
	ecran_titre.visibility_changed.connect(func() -> void:
		_regler_l_humeur_de_la_musique()
		sons.jouer_le_theme(Musique.THEME_TITRE if ecran_titre.visible else Musique.THEME_VILLE)
		_regler_le_decor()
		for noeud in [barre_haut, barre, mini_carte, journal]:
			(noeud as CanvasItem).visible = not ecran_titre.visible
		_rafraichir_le_tuto()
		_ranger_le_cote_droit())

	menu_pause = Menus.pause(reprendre, _ouvrir_les_options, _comment_jouer_depuis_la_pause, _retour_au_menu_principal, quitter)
	interface.add_child(menu_pause)
	options = Menus.options(Reglages.actuels, get_window(), func() -> void: options.fermer())
	interface.add_child(options)
	credits = Menus.credits(func() -> void: credits.fermer())
	interface.add_child(credits)
	# Nuit 5 : la fenêtre des finances (impôt, taxe du Roi, Colosse) ; le temps s'arrête tant qu'elle est ouverte.
	finances = FenetreDesFinances.new()
	finances.taux_choisi.connect(func(taux: String) -> void:
		ReglesDepenses.changer_le_taux_d_impot(ville, taux)
		sauvegarder()
		rafraichir_l_interface())
	finances.declaration_choisie.connect(func(declaration: String) -> void:
		if ReglesDepenses.changer_la_declaration(ville, declaration):
			sauvegarder()
			_ecrire_les_finances())
	finances.etage_demande.connect(batir_l_etage_du_colosse)
	finances.terres_demandees.connect(func() -> void:
		finances.fermer()
		ouvrir_les_terres())
	finances.visibility_changed.connect(func() -> void:
		if not finances.visible and _vitesse_avant_les_finances != "":
			changer_la_vitesse(_vitesse_avant_les_finances)
			_vitesse_avant_les_finances = "")
	interface.add_child(finances)
	ruines_a_rebatir = FenetreDesRuines.new()
	ruines_a_rebatir.sorte_a_reconstruire.connect(reconstruire_les_ruines)
	ruines_a_rebatir.tout_reconstruire.connect(func() -> void: reconstruire_les_ruines())
	ruines_a_rebatir.case_demandee.connect(func(case_: Vector2i) -> void:
		regarder_l_alerte("ruines", 10.0)
		ruines_a_rebatir.fermer()
		commandes.centrer_sur(Affichage.centre_sol(case_.x, case_.y))
		var a_montrer: Array[Vector2i] = [case_]
		dessin.montrer_les_cases(a_montrer))
	ruines_a_rebatir.visibility_changed.connect(func() -> void:
		if not ruines_a_rebatir.visible and _vitesse_avant_les_ruines != "":
			changer_la_vitesse(_vitesse_avant_les_ruines)
			_vitesse_avant_les_ruines = "")
	interface.add_child(ruines_a_rebatir)
	fenetre_des_objectifs = FenetreDesObjectifs.new()
	var complet := fenetre_des_objectifs.panneau_complet
	complet.declaration_suivante_demandee.connect(passer_a_la_declaration_suivante)
	complet.etage_du_colosse_demande.connect(batir_l_etage_du_colosse)
	complet.terres_demandees.connect(func() -> void:
		fenetre_des_objectifs.fermer()
		ouvrir_les_terres())
	complet.quartier_demande.connect(func(case_: Vector2i) -> void:
		fenetre_des_objectifs.fermer()
		commandes.centrer_sur(Affichage.centre_sol(case_.x, case_.y)))
	fenetre_des_objectifs.visibility_changed.connect(func() -> void:
		if not fenetre_des_objectifs.visible and _vitesse_avant_les_objectifs != "":
			changer_la_vitesse(_vitesse_avant_les_objectifs)
			_vitesse_avant_les_objectifs = "")
	interface.add_child(fenetre_des_objectifs)
	fenetre_des_alertes = FenetreDesAlertes.new()
	fenetre_des_alertes.case_demandee.connect(func(case_: Vector2i) -> void:
		fenetre_des_alertes.fermer()
		commandes.centrer_sur(Affichage.centre_sol(case_.x, case_.y))
		var a_montrer: Array[Vector2i] = [case_]
		dessin.montrer_les_cases(a_montrer))
	fenetre_des_alertes.alerte_regardee.connect(regarder_l_alerte)
	fenetre_des_alertes.action_demandee.connect(func(cle: String) -> void:
		fenetre_des_alertes.fermer()
		_agir_depuis_une_alerte(cle))
	interface.add_child(fenetre_des_alertes)
	fenetre_des_terres = FenetreDesTerres.new()
	fenetre_des_terres.achat_demande.connect(acheter_une_terre)
	fenetre_des_terres.terre_a_voir.connect(func(terre: String) -> void:
		fenetre_des_terres.fermer()
		var cases := ReglesTerres.cases_de(terre)
		var milieu := Vector2.ZERO
		for p in cases:
			milieu += Vector2(p)
		milieu /= maxf(1.0, cases.size())
		commandes.centrer_sur(Affichage.centre_sol(roundi(milieu.x), roundi(milieu.y))))
	interface.add_child(fenetre_des_terres)
	barre_haut.finances_demandees.connect(ouvrir_les_finances)
	confirmation = Menus.confirmation("Effacer la partie en cours ?",
			"La ville actuelle sera perdue pour de bon. Les réglages sont gardés.",
			"Effacer et recommencer", _choisir_la_carte, "Garder ma partie", func() -> void: confirmation.fermer())
	interface.add_child(confirmation)
	choix_de_la_carte = Menus.choix_de_la_carte(_lancer_la_carte, func() -> void: choix_de_la_carte.fermer())
	interface.add_child(choix_de_la_carte)

	commandes = CommandesDeCamera.new(dessin, dessin.largeur(), dessin.hauteur())
	# Mission 2 : la vue peut aller jusqu'à centrer le Colosse, sur son îlot au bord de la carte (« Voir le Colosse »).
	commandes.point_a_atteindre = dessin.colosse.point_a_regarder()
	mini_carte.brancher(commandes)

	ranger()
	commandes.cadrer_au_depart()
	barre_haut.marquer_la_vitesse(_vitesse)
	rafraichir_l_interface()

	_horloge = Timer.new()
	_horloge.wait_time = DonneesTemps.DUREE_DUN_MOIS_MS / 1000.0
	_horloge.timeout.connect(_au_top_d_horloge)
	add_child(_horloge)
	_horloge.start()
	changer_la_vitesse(_vitesse) # règle le battement de l'horloge sur la vitesse

	get_viewport().size_changed.connect(ranger)

	# Une partie déjà terminée (sauvegardée sur l'écran de fin) le montre de nouveau.
	if ville.fin != DonneesScenario.FIN_AUCUNE:
		_bilan_ecrit = true # déjà écrit quand la partie s'est terminée
		_montrer_la_fin()
	# Le tutoriel d'une partie neuve commence le temps arrêté : on lit d'abord.
	elif partie_neuve and ReglesTuto.est_actif(ville):
		changer_la_vitesse("pause")
	# Une vraie partie neuve aussi (2026-11-21, retour du testeur : « but pas compris », « beaucoup trop
	# vite ») : le temps attend le joueur, et le journal dit le but du règne.
	elif partie_neuve and sauvegarde_active:
		changer_la_vitesse("pause")
		# Mission 2 : le but du règne sur une carte d'annonce ; le journal le garde, sans bulle en double.
		var carte := _temps_forts_actifs()
		if carte:
			proclamation.annoncer(AnnoncesDuRegne.debut_de_regne())
		journal.ajouter(message_du_debut_de_regne(), Journal.GRAVITE_INFO, "An %d, mois %d" % [ville.date.an, ville.date.mois], not carte, "debut")

	_ames_au_debut_de_l_an = ReglesMaisons.population(ville)
	_score_au_debut_de_l_an = ReglesScenario.score(ville)
	if sauvegarde_illisible:
		journal.ajouter(MESSAGE_DE_SAUVEGARDE_ILLISIBLE, Journal.GRAVITE_ATTENTION,
				"An %d, mois %d" % [ville.date.an, ville.date.mois], true, "sauvegarde")

	# Au lancement de l'appli : l'écran titre, le temps arrêté.
	if sauvegarde_active and not titre_deja_montre:
		titre_deja_montre = true
		_vitesse_avant_le_titre = _vitesse
		changer_la_vitesse("pause")
		ecran_titre.montrer(not partie_neuve, get_viewport().get_visible_rect().size, _resume_de_la_partie(), not Stockage.tuto_deja_vu())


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
				_arreter_le_vol_de_la_vue()
				_bouton_de_camera = clic.button_index
				commandes.commencer_le_glisse(clic.position)
			MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN:
				_arreter_le_vol_de_la_vue()
				commandes.a_la_molette(clic.button_index == MOUSE_BUTTON_WHEEL_UP, clic.position)
				_survoler(clic.position)
				_la_vue_a_bouge()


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
			elif not simple_clic:
				_la_vue_a_bouge()


## Les flèches (ou ZQSD) déplacent la carte tant qu'on les tient.
func _process(delta: float) -> void:
	# La sauvegarde demandée par une action est écrite ici, sur une image suivante (phase 2).
	_sauvegarde.tic(Time.get_ticks_msec(), Engine.get_process_frames())
	_pause_des_menus()
	# Audit PC : la taille de l'interface a changé (Options) : tout est replacé.
	if not is_equal_approx(get_window().content_scale_factor, _echelle_rangee):
		_echelle_rangee = get_window().content_scale_factor
		ranger()
	if _alerte_regardee != "" and Time.get_ticks_msec() > _regard_jusqu_a:
		_alerte_regardee = ""
		_montrer_les_marques()
	# Le temps du décor (âmes, brume, fleuve, ciel…) : il s'arrête en pause.
	HorlogeDuDecor.avancer(delta)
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
		etalonnage.appliquer(mois_de_l_annee)
		horizon.eclairer(dessin.meteo.eclair)
	if mini_carte != null:
		mini_carte.suivre_la_camera()
	if commandes == null or _un_ecran_couvre_le_jeu():
		return
	# Ctrl+Z est un raccourci : la touche Z ne doit pas en plus bouger la carte.
	if Input.is_key_pressed(KEY_CTRL):
		return
	var direction := Input.get_vector(Raccourcis.GAUCHE, Raccourcis.DROITE, Raccourcis.HAUT, Raccourcis.BAS)
	if direction != Vector2.ZERO:
		# Le joueur reprend la caméra au clavier : le vol vers le Colosse s'arrête (comme pour la molette).
		_arreter_le_vol_de_la_vue()
		# On tire la carte dans l'autre sens : la vue part vers la flèche.
		commandes.deplacer_de(-direction * Affichage.VITESSE_CLAVIER * delta)
		_survoler(_position_souris)
		_la_vue_a_bouge()


## Un écran plein (titre, aide, fin de partie) est-il ouvert par-dessus le jeu ?
func _un_ecran_couvre_le_jeu() -> bool:
	return ecran_titre.visible or aide.visible or fin_de_partie.visible or _fenetre_du_dessus() != null


## La fenêtre de menu ouverte la plus haute (confirmation, options, crédits, pause), ou null.
## 2026-12-01 (Max) : à chaque menu ou fenêtre ouvert, le jeu se met en pause ; à la fermeture il reprend comme il
## était à l'ouverture (en pause s'il l'était). Une seule règle pour toutes les fenêtres, l'aide et le journal.
var _vitesse_avant_les_menus: String = ""
## Audit PC : la vitesse d'avant un Alt+Tab (voir _notification).
var _vitesse_avant_le_focus: String = ""
## L'échelle de l'interface quand l'écran a été rangé pour la dernière fois.
var _echelle_rangee: float = 0.0
var _menus_en_pause := false


func _pause_des_menus() -> void:
	if menu_pause == null or journal == null or ecran_titre == null or fin_de_partie == null:
		return
	if ecran_titre.visible or fin_de_partie.visible:
		# L'écran de titre et la fin de partie ont leur propre pause.
		_menus_en_pause = false
		_vitesse_avant_les_menus = ""
		return
	var ouvert := _fenetre_du_dessus() != null or aide.visible or journal.fenetre_ouverte()
	if ouvert and not _menus_en_pause:
		_menus_en_pause = true
		if _vitesse != "pause":
			_vitesse_avant_les_menus = _vitesse
			changer_la_vitesse("pause")
	elif not ouvert and _menus_en_pause:
		_menus_en_pause = false
		if _vitesse_avant_les_menus != "" and _vitesse == "pause":
			changer_la_vitesse(_vitesse_avant_les_menus)
		_vitesse_avant_les_menus = ""


func _fenetre_du_dessus() -> Fenetre:
	if menu_pause == null:
		return null
	for f in [choix_de_la_carte, confirmation, options, credits, menu_pause, edit_du_roi, finances, ruines_a_rebatir, fenetre_des_objectifs, fenetre_des_alertes, fenetre_des_terres]:
		if (f as Fenetre).est_ouverte():
			return f
	return null


## Audit PC : la catégorie de construction de cette touche (B, N, H, C, G), ou "".
func _categorie_de_la_touche(touche: InputEventKey) -> String:
	if touche.ctrl_pressed or touche.alt_pressed:
		return ""
	for nom: String in Raccourcis.TOUCHES_DES_CATEGORIES:
		if touche.is_action_pressed(Raccourcis.categorie(nom)):
			return nom
	return ""


## Rien à annuler (pas de tracé, rien en main, pas de fiche, pas de catégorie ouverte) : Échap
## ouvre alors le menu de pause.
func rien_a_annuler() -> bool:
	return not _trace_en_cours and barre.outil == BarreDeConstruction.AUCUN_OUTIL \
			and not fiche.visible and not barre.a_une_categorie_ouverte()


func _touche_du_clavier(touche: InputEventKey) -> void:
	if touche.is_action_pressed(Raccourcis.PLEIN_ECRAN):
		_basculer_le_plein_ecran()
		return
	if touche.is_action_pressed(Raccourcis.FINANCES) and (finances.est_ouverte() or _fenetre_du_dessus() == null):
		ouvrir_les_finances()
		return
	# Nouvelles terres : T ouvre ou ferme la fenêtre des terres du Roi.
	if touche.is_action_pressed(Raccourcis.TERRES) and (fenetre_des_terres.est_ouverte() or _fenetre_du_dessus() == null):
		if fenetre_des_terres.est_ouverte():
			fenetre_des_terres.fermer()
		else:
			ouvrir_les_terres()
		return
	# Audit PC : O ouvre ou ferme la fenêtre des objectifs, J le journal, F1 l'aide.
	if touche.is_action_pressed(Raccourcis.OBJECTIFS) and (fenetre_des_objectifs.est_ouverte() or _fenetre_du_dessus() == null):
		if fenetre_des_objectifs.est_ouverte():
			fenetre_des_objectifs.fermer()
		else:
			ouvrir_les_objectifs()
		return
	if touche.is_action_pressed(Raccourcis.JOURNAL) and _fenetre_du_dessus() == null and not ecran_titre.visible:
		basculer_le_journal()
		return
	if touche.is_action_pressed(Raccourcis.AIDE) and _fenetre_du_dessus() == null and not ecran_titre.visible:
		if aide.visible:
			aide.cacher()
		else:
			ouvrir_l_aide()
		return
	# Échap, dans l'ordre : la fenêtre du dessus recule, puis l'aide se ferme, puis on annule ce qui
	# est en cours (tracé, bâtiment en main, fiche, catégorie) ; s'il n'y a plus rien, le menu s'ouvre.
	if touche.is_action_pressed(Raccourcis.ANNULER):
		var dessus := _fenetre_du_dessus()
		if dessus != null:
			dessus.retour_demande.emit()
		elif aide.visible:
			aide.cacher()
		# Mission 2 : une carte d'annonce ouverte se ferme comme une petite fenêtre.
		elif proclamation != null and proclamation.est_ouverte() and not (ecran_titre.visible or fin_de_partie.visible):
			proclamation.fermer()
		elif ecran_titre.visible or fin_de_partie.visible:
			pass
		elif rien_a_annuler():
			ouvrir_le_menu()
		else:
			annuler()
		return
	if _un_ecran_couvre_le_jeu():
		return

	# Entrée : « Suivant » dans la bulle du tutoriel (audit du 2026-11-25).
	if touche.pressed and not touche.echo and touche.keycode in [KEY_ENTER, KEY_KP_ENTER]:
		if tutoriel.suivant_au_clavier():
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
	elif touche.is_action_pressed(Raccourcis.DEMOLIR):
		barre._choisir(BarreDeConstruction.DEMOLIR)
	elif _categorie_de_la_touche(touche) != "":
		barre._ouvrir_la_categorie(_categorie_de_la_touche(touche))
	elif touche.pressed and not touche.echo and touche.physical_keycode == KEY_V and not touche.ctrl_pressed:
		# Session « jouable » (J2.3) : le service suivant (puis plus aucun).
		var liste: Array = DonneesServices.NOM_DU_SERVICE.keys()
		var i := liste.find(dessin.service_montre)
		_montrer_le_service(liste[i + 1] if i + 1 < liste.size() else "")
	elif touche.is_action_pressed(Raccourcis.ZOOM_PLUS, true):
		commandes.zoomer_au_milieu(true)
		_survoler(_position_souris)
	elif touche.is_action_pressed(Raccourcis.ZOOM_MOINS, true):
		commandes.zoomer_au_milieu(false)
		_survoler(_position_souris)


## Session « jouable » (J2.3) : montre un service sur la carte ("" : aucun), et allume la vue et son bouton.
func _montrer_le_service(service: String) -> void:
	dessin.montrer_le_service(service)
	mini_carte.marquer_la_vue(dessin.vue_des_besoins)
	mini_carte.marquer_le_service(dessin.service_montre)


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
	# Le choix est aussi celui des options (sinon un réglage de volume remettrait l'ancien mode).
	Reglages.actuels.plein_ecran = fenetre.mode == Window.MODE_FULLSCREEN
	if sauvegarde_active:
		Reglages.actuels.ecrire()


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
		var nom := String(DonneesCarte.NOM_DU_TERRAIN.get(c.terrain, String(c.terrain).capitalize()))
		if c.terrain == DonneesCarte.TERRAIN_ROCHER:
			return "%s\nDémolir : le déblayer (%d or)" % [nom, DonneesCarte.COUT_DU_DEBLAIEMENT]
		return nom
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
	for zone in zones_de_l_interface():
		if zone.has_point(position_ecran):
			return false
	return true


## Tous les rectangles de l'interface qui arrêtent la souris : un clic dedans ne vise jamais la carte.
func zones_de_l_interface() -> Array[Rect2]:
	var zones: Array[Rect2] = []
	zones.append_array(barre_haut.zones_occupees())
	zones.append_array(barre.zones_occupees())
	zones.append_array(mini_carte.zones_occupees())
	zones.append_array(journal.zones_occupees())
	zones.append_array(alertes.zones_occupees())
	if proclamation != null:
		zones.append_array(proclamation.zones_occupees())
	if tutoriel.visible:
		zones.append(tutoriel.get_global_rect())
	if fiche.visible:
		zones.append(fiche.get_global_rect())
	if objectifs.visible:
		zones.append(objectifs.get_global_rect())
	return zones


## Un clic sur la carte, à cet endroit de l'écran.
func cliquer_la_carte(position_ecran: Vector2) -> void:
	var case_cliquee := Affichage.case_sous(commandes.ecran_vers_monde(position_ecran))
	var x := case_cliquee.x
	var y := case_cliquee.y

	# Sans outil en main, cliquer la carte ouvre la fiche d'info.
	if barre.outil == BarreDeConstruction.AUCUN_OUTIL:
		abandonner_l_apercu()
		if ReglesCarte.est_dans_la_carte(ville.carte, x, y):
			var batiment := ReglesCarte.lire_case(ville.carte, x, y).batiment
			var a_un_service := batiment not in [Case.AUCUN_BATIMENT, DonneesBatiments.BATIMENT_ROUTE, DonneesMaisons.BATIMENT_HABITATION]
			sons.jouer("selection_service" if a_un_service else "selection")
		fiche.montrer(x, y)
		_rafraichir_la_selection()
		# Étape « La fiche » du tutoriel : ouvrir celle d'une habitation la valide.
		if ReglesCarte.est_dans_la_carte(ville.carte, x, y) \
				and ReglesCarte.lire_case(ville.carte, x, y).batiment == DonneesMaisons.BATIMENT_HABITATION \
				and ReglesTuto.signaler(ville, "fiche"):
			_apres_un_changement_du_tuto()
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
		_raison_apercu.text = "Relâchez pour construire %d case%s : %d or%s" % [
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

	var rocher := ReglesVille.est_un_rocher_a_deblayer(ville, x, y)
	if verdict.ok:
		if outil != BarreDeConstruction.DEMOLIR:
			_raison_apercu.text = "Clic : construire (%d or)" % ReglesVille.cout_de(outil)
		elif rocher:
			_raison_apercu.text = "Clic : déblayer le rocher (%d or)" % DonneesCarte.COUT_DU_DEBLAIEMENT
		else:
			_raison_apercu.text = "Clic : démolir"
	elif rocher and verdict.raison == Resultat.FONDS_INSUFFISANTS:
		_raison_apercu.text = "Déblayer ce rocher coûte %d or." % DonneesCarte.COUT_DU_DEBLAIEMENT
	elif rocher:
		# Un outil de construction sur un rocher : dire comment s'en débarrasser.
		_raison_apercu.text = "Rocher : déblayez-le d'abord avec « Démolir » (%d or)." % DonneesCarte.COUT_DU_DEBLAIEMENT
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
			var posees := ReglesVille.construire_en_serie(ville, barre.outil, _serie)
			if posees > 0:
				_cocher_les_premiers_pas(true, _serie[_serie.size() - 1])
				sons.jouer("pose")
				var fin: Vector2i = _serie[_serie.size() - 1]
				dessin.chiffres.ajouter("−%d" % (posees * ReglesVille.cout_de(barre.outil)), Affichage.HUD_OR,
						Affichage.centre_sol(fin.x, fin.y) + Vector2(0, -10), 0.25)
		sauvegarder()
		abandonner_l_apercu()
		_rafraichir_en_trois_images()
		return

	var cible := dessin.case_visee
	var outil := barre.outil

	if cible.x < 0 or outil == BarreDeConstruction.AUCUN_OUTIL:
		return

	var deblaiement := outil == BarreDeConstruction.DEMOLIR and ReglesVille.est_un_rocher_a_deblayer(ville, cible.x, cible.y)
	var resultat := ReglesVille.demolir(ville, cible.x, cible.y) if outil == BarreDeConstruction.DEMOLIR \
			else ReglesVille.construire(ville, outil, cible.x, cible.y)

	sauvegarder()

	if resultat.ok:
		sons.jouer("demolition" if outil == BarreDeConstruction.DEMOLIR else "pose")
		if deblaiement:
			dessin.chiffres.ajouter("−%d" % DonneesCarte.COUT_DU_DEBLAIEMENT, Affichage.HUD_OR,
					Affichage.centre_sol(cible.x, cible.y) + Vector2(0, -Affichage.TAILLE_CASE * 0.9), 0.25)
		if outil != BarreDeConstruction.DEMOLIR:
			dessin.montrer_la_zone_posee(cible, outil)
			dessin.chiffres.ajouter("−%d" % ReglesVille.cout_de(outil), Affichage.HUD_OR,
					Affichage.centre_sol(cible.x, cible.y) + Vector2(0, -Affichage.TAILLE_CASE * 0.9), 0.25)
		abandonner_l_apercu()
	else:
		viser(cible.x, cible.y)

	if resultat.ok:
		_cocher_les_premiers_pas(true, cible)
	_rafraichir_en_trois_images()


## Session « jouable » (G10, TODO.md 38) : après une pose, le dessin de la carte (en deux moitiés), les chiffres, puis
## le reste de l'interface, chacun sur sa propre image, au lieu de tout dans la même (une pose figeait l'image ~60 ms sur une carte pleine).
## Si une autre pose arrive entre-temps, l'ancien rafraîchissement s'arrête : le nouveau refait tout.
var _numero_du_rafraichissement: int = 0
## Combien de fois les chiffres ont été écrits : une photo prise à l'image d'avant n'est pas écrite si une action les a
## réécrits entre-temps (ses chiffres à elle seraient périmés).
var _ecritures_des_finances: int = 0


func _rafraichir_en_trois_images() -> void:
	_numero_du_rafraichissement += 1
	var numero := _numero_du_rafraichissement
	dessin.rafraichir_debut_lumiere()
	if not await _image_suivante() or numero != _numero_du_rafraichissement:
		# Un rafraîchissement plus récent a commencé : il refera tout, préparation comprise.
		return
	dessin.rafraichir_debut_batiments()
	if not await _image_suivante() or numero != _numero_du_rafraichissement:
		return
	dessin.rafraichir_fin_sol_et_effets()
	if not await _image_suivante() or numero != _numero_du_rafraichissement:
		return
	dessin.rafraichir_fin_ames_et_calques(false)
	if not await _image_suivante() or numero != _numero_du_rafraichissement:
		return
	# La photo de la ville (le dessin vient de faire le bilan des quartiers sur cet état : elle le reprend)…
	var photo := TableauDeBord.photo(ville, dessin.quartiers)
	var ecritures := _ecritures_des_finances
	if not await _image_suivante() or numero != _numero_du_rafraichissement:
		return
	# … puis les chiffres qu'on en tire (sauf si une action vient de les réécrire), et enfin le reste de l'interface.
	if ecritures == _ecritures_des_finances:
		_ecrire_les_finances(photo)
	if not await _image_suivante() or numero != _numero_du_rafraichissement:
		return
	rafraichir_l_interface(false)


## Session « jouable » (REGLES.md 21.7) : les premiers pas que la pose vient de remplir sont cochés tout de suite (le
## joueur voit sa récompense au moment où il agit, pas un mois plus tard).
## `apres_une_action` : la pose vient de réussir (le pas se rattache à elle, pour « Retour »).
## `ou` : la case qui vient d'être posée ; un texte « Premier pas ! » y monte (Vector2i(-1, -1) : nulle part).
func _cocher_les_premiers_pas(apres_une_action: bool = false, ou: Vector2i = Vector2i(-1, -1)) -> void:
	var nouveaux := ReglesJalons.verifier(ville, apres_une_action)
	if nouveaux.is_empty():
		return
	if ou.x >= 0:
		var gain := 0
		for jalon in nouveaux:
			gain += int(jalon["or"])
		dessin.chiffres.ajouter("Premier pas !" + (" +%d or" % gain if gain > 0 else ""), Affichage.HUD_OR,
				Affichage.centre_sol(ou.x, ou.y) + Vector2(0, -Affichage.TAILLE_CASE * 1.6), 0.4)
	var date := "An %d, mois %d" % [ville.date.an, ville.date.mois]
	for jalon in nouveaux:
		journal.ajouter(Journal.texte_d_un_premier_pas(jalon, ville), Journal.GRAVITE_BON, date, true, "premier_pas")
	_surligner_le_menu_du_tuto()
	# Un son court (la montée d'un niveau, 1,5 s) : la fanfare du palier (9 s) était trop pour un petit objectif.
	sons.jouer("evolution")


## REGLES.md, section 20 (nuit 4) : le bouton « Mettre au repos » / « Réveiller » de la fiche.
func _basculer_le_repos(case_: Vector2i) -> void:
	if ReglesVille.basculer_le_repos(ville, case_.x, case_.y):
		sons.jouer("repos" if ReglesCarte.lire_case(ville.carte, case_.x, case_.y).au_repos else "reveil")
		# Session « jouable » : réveiller un bâtiment peut remplir un premier pas (une maison allumée).
		_cocher_les_premiers_pas(true)
		sauvegarder()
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

## En quittant le menu, la caméra part d'un peu plus haut et descend vers la ville (présentation).
const RECUL_DE_LA_PLONGEE: float = 0.72
const DUREE_DE_LA_PLONGEE: float = 1.1


func _plonger_vers_la_ville() -> void:
	if not is_inside_tree():
		return
	var arrivee := commandes.zoom()
	var centre := get_viewport().get_visible_rect().size / 2.0
	var plongee := create_tween()
	plongee.tween_method(func(z: float) -> void: commandes.zoomer_autour_de(z, centre),
			arrivee * RECUL_DE_LA_PLONGEE, arrivee, DUREE_DE_LA_PLONGEE).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func _fermer_l_ecran_titre() -> void:
	ecran_titre.cacher()
	_plonger_vers_la_ville()
	if _vitesse_avant_le_titre != "":
		changer_la_vitesse(_vitesse_avant_le_titre)
		_vitesse_avant_le_titre = ""
	aide.rafraichir_le_son()


# ─── La fin de partie ───

## Montre l'écran de victoire ou de défaite, et arrête le temps.
func _montrer_la_fin() -> void:
	changer_la_vitesse("pause")
	_cacher_l_infobulle()
	if proclamation != null:
		proclamation.tout_effacer()
	if edit_du_roi != null:
		edit_du_roi.tout_effacer()
		_vitesse_avant_l_edit = ""
	tutoriel.visible = false
	abandonner_l_apercu()
	fiche.cacher()
	if aide.visible:
		_vitesse_avant_l_aide = ""
		aide.cacher()
	# Le meilleur score n'est retenu que pour un règne mené jusqu'au bout (REGLES.md, 17.5).
	# La partie d'apprentissage ne compte ni pour le meilleur score ni pour le bilan.
	# Mission 2 : sauvegarde coupée (outils de contrôle, tests) : ni meilleur score ni bilan des parties, comme pour la
	# sauvegarde (deux règnes de vérification avaient ainsi écrit dans les vrais fichiers du joueur).
	var compte := sauvegarde_active and not ville.est_un_tutoriel
	var meilleur_avant := Stockage.retenir_le_score(ReglesScenario.score(ville), Stockage.chemin_du_meilleur_score(ville.numero_de_carte, ville.difficulte)) \
			if ville.fin == DonneesScenario.FIN_VICTOIRE and compte else -1
	# Le bilan de la partie, une seule fois (pas au relancement sur l'écran de fin déjà vu).
	if not _bilan_ecrit and compte:
		Stockage.ajouter_au_bilan(Stockage.ligne_du_bilan(ville, int(Time.get_ticks_msec() / 60000)))
		_bilan_ecrit = true
	fin_de_partie.montrer(ville, get_viewport().get_visible_rect().size, meilleur_avant)


## « Continuer à jouer » après la victoire : partie libre, sans objectif.
func continuer_a_jouer() -> void:
	if ReglesScenario.continuer_en_partie_libre(ville):
		sauvegarder()
		fin_de_partie.cacher()
		changer_la_vitesse("x1")
		rafraichir_l_interface()


# ─── La sauvegarde ───

## Le moment où la partie est écrite dans le fichier (plan des à-coups, phase 2 : voir SauvegardeDifferee).
var _sauvegarde := SauvegardeDifferee.new(_ecrire_la_partie)


## Après une action du joueur : la partie sera rangée dans le fichier sur une image suivante, au plus une fois
## toutes les 2 secondes (2026-11-24 : écrire au moment de l'action ajoutait ≈ 16 ms à chaque pose).
func sauvegarder() -> void:
	_sauvegarde.demander(Engine.get_process_frames())


## Range tout de suite ce qui attend : ouverture d'un menu, retour au menu principal, fermeture, perte de focus,
## sortie de la scène (rechargement, fin du jeu).
func sauvegarder_maintenant() -> void:
	_sauvegarde.forcer(Time.get_ticks_msec())


## Écrit la partie dans le fichier. La partie d'apprentissage n'est jamais rangée : la vraie partie reste dans le fichier.
func _ecrire_la_partie() -> void:
	if ville != null and sauvegarde_active and not ville.est_un_tutoriel:
		Stockage.ecrire(ville)


## Efface la sauvegarde et recommence une partie neuve.
func nouvelle_partie() -> void:
	lancer_le_tuto = false
	# Rien de ce qui attend ne doit réécrire l'ancienne partie par-dessus la sauvegarde effacée.
	_sauvegarde.oublier()
	if sauvegarde_active:
		Stockage.effacer()
	get_tree().reload_current_scene()


## Quand l'appli passe à l'arrière-plan ou se ferme (téléphone : on change
## d'appli, on éteint l'écran), on range la partie une dernière fois.
func _notification(quoi: int) -> void:
	# Audit PC (2026-12-01) : Alt+Tab met le jeu en pause (réglable) ; il reprend comme il était au retour.
	if quoi == NOTIFICATION_APPLICATION_FOCUS_OUT and sauvegarde_active and Reglages.actuels != null \
			and Reglages.actuels.pause_hors_fenetre and _vitesse != "pause" and ville != null:
		_vitesse_avant_le_focus = _vitesse
		changer_la_vitesse("pause")
	elif quoi == NOTIFICATION_APPLICATION_FOCUS_IN and _vitesse_avant_le_focus != "":
		if _vitesse == "pause":
			changer_la_vitesse(_vitesse_avant_le_focus)
		_vitesse_avant_le_focus = ""
	if quoi == NOTIFICATION_APPLICATION_PAUSED or quoi == NOTIFICATION_WM_CLOSE_REQUEST \
			or quoi == NOTIFICATION_APPLICATION_FOCUS_OUT or quoi == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		if ville != null:
			sauvegarder_maintenant()


## La scène quitte l'arbre (rechargement, fermeture du jeu) : rien de ce qui attend n'est perdu.
func _exit_tree() -> void:
	sauvegarder_maintenant()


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


## Le menu de pause (bouton « menu » ou Échap quand il n'y a rien à annuler) : le temps s'arrête.
func ouvrir_le_menu() -> void:
	if menu_pause.est_ouverte():
		reprendre()
		return
	# Le joueur peut quitter depuis le menu : la partie est rangée dès qu'il s'ouvre.
	sauvegarder_maintenant()
	# L'aide ouverte se ferme d'abord (elle rend la vitesse d'avant), puis le menu la retient.
	if aide.visible:
		aide.cacher()
	abandonner_l_apercu()
	_cacher_l_infobulle()
	_vitesse_avant_le_menu = _vitesse
	changer_la_vitesse("pause")
	_ouvrir(menu_pause)


## « Reprendre » : le menu se ferme, le temps repart à sa vitesse d'avant.
func reprendre() -> void:
	menu_pause.fermer()
	if _vitesse_avant_le_menu != "":
		changer_la_vitesse(_vitesse_avant_le_menu)
		_vitesse_avant_le_menu = ""


## Ouvre une fenêtre par-dessus tout le reste.
func _ouvrir(fenetre: Fenetre) -> void:
	_cacher_l_infobulle()
	_au_dessus(fenetre)
	fenetre.ouvrir(get_viewport().get_visible_rect().size)


## Passe un élément de l'interface au premier plan.
func _au_dessus(noeud: Node) -> void:
	_interface.move_child(noeud, -1)


func _ouvrir_les_options() -> void:
	if options.has_meta("rafraichir"):
		(options.get_meta("rafraichir") as Callable).call()
	_ouvrir(options)


func _comment_jouer_depuis_la_pause() -> void:
	menu_pause.fermer()
	_vitesse_avant_l_aide = _vitesse_avant_le_menu
	_vitesse_avant_le_menu = ""
	_au_dessus(aide)
	aide.montrer()


## « Retour au menu principal » : la partie est rangée, le menu principal revient (temps arrêté).
func _retour_au_menu_principal() -> void:
	menu_pause.fermer()
	if ville.est_un_tutoriel:
		_quitter_la_partie_de_tuto()
		return
	sauvegarder_maintenant()
	_vitesse_avant_le_titre = _vitesse_avant_le_menu
	_vitesse_avant_le_menu = ""
	_au_dessus(ecran_titre)
	ecran_titre.montrer(true, get_viewport().get_visible_rect().size, _resume_de_la_partie(), not Stockage.tuto_deja_vu())


## « Nouvelle partie » depuis le menu principal : une partie neuve jamais touchée se lance tout de
## suite ; sinon on demande d'abord (« Effacer la partie en cours ? »).
func _nouvelle_partie_depuis_le_menu() -> void:
	if not ecran_titre.a_une_partie():
		_choisir_la_carte()
	else:
		_ouvrir(confirmation)


## Ouvre le choix de la carte (REGLES.md, 19.5), par-dessus ce qui est ouvert.
func _choisir_la_carte() -> void:
	if confirmation.est_ouverte():
		confirmation.fermer()
	_ouvrir(choix_de_la_carte)


## Lance une partie neuve sur ce numéro de carte. Une ville neuve jamais touchée sur la même carte démarre sans rechargement.
func _lancer_la_carte(numero: int) -> void:
	numero_de_carte_voulu = numero
	choix_de_la_carte.fermer()
	if ecran_titre.visible and not ecran_titre.a_une_partie() and ville.numero_de_carte == numero \
			and ville.difficulte == ReglesDifficulte.difficulte_connue(difficulte_voulue):
		_fermer_l_ecran_titre()
		return
	nouvelle_partie()


## Une ligne qui résume la partie, sous « Continuer ».
func _resume_de_la_partie() -> String:
	return "%s · an %d, mois %d\n%s · %s or" % [Stockage.nom_de_la_carte(ville.numero_de_carte), ville.date.an, ville.date.mois, Affichage.ames(ReglesMaisons.population(ville)), Aide._milliers(ville.tresor)]


## « Quitter » : la partie est rangée, puis le jeu se ferme.
func quitter() -> void:
	sauvegarder_maintenant()
	# Les sons longs s'arrêtent une image avant la fermeture (voir Sons.tout_arreter).
	sons.tout_arreter()
	await get_tree().process_frame
	get_tree().quit()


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


## « Quitter le tutoriel » (cliqué deux fois). Abandonné, il n'est pas « vu » : le menu le conseille encore.
func _tuto_quitter() -> void:
	_tuto_abandonne = true
	ReglesTuto.quitter(ville)
	_apres_un_changement_du_tuto()


## Étape « La vue » : bouger la vue (clic droit glissé, flèches, molette) la valide.
func _la_vue_a_bouge() -> void:
	if ReglesTuto.signaler(ville, "camera"):
		_apres_un_changement_du_tuto()


## Depuis l'Aide : « Revoir le tutoriel » relance la partie d'apprentissage, depuis le début.
func relancer_le_tutoriel() -> void:
	aide.cacher()
	_lancer_la_partie_de_tuto()


## Lance la partie d'apprentissage (2026-11-21) : la vraie partie est rangée d'abord, puis la scène est
## rechargée sur une ville de tutoriel neuve. On peut la relancer autant qu'on veut.
func _lancer_la_partie_de_tuto() -> void:
	sauvegarder_maintenant()
	lancer_le_tuto = true
	titre_deja_montre = true
	get_tree().reload_current_scene()


## Fin de la partie d'apprentissage (terminée ou quittée) : retour au menu principal, sur la vraie partie.
## (Le tutoriel n'est noté « vu » que s'il est terminé : voir _apres_un_changement_du_tuto.)
func _quitter_la_partie_de_tuto() -> void:
	lancer_le_tuto = false
	titre_deja_montre = false
	get_tree().reload_current_scene()


## L'étape du Roi a-t-elle déjà montré ses exemples sur le parchemin ? (Une fois par partie de tutoriel.)
var _exemples_du_roi_montres := false
## L'étape des terres a-t-elle déjà reculé la vue ? (Une fois par partie de tutoriel.)
var _terres_montrees := false


## L'étape a changé (le joueur a fait ce qu'on demandait, ou touché un bouton).
func _apres_un_changement_du_tuto() -> void:
	ReglesTuto.mettre_a_jour(ville)
	# Les exemples du tutoriel (décret, puis jugement) ne vivent que le temps de l'étape du Roi.
	var hors_du_roi: bool = not ReglesTuto.est_actif(ville) or ReglesTuto.etape_actuelle(ville)["id"] != "roi"
	if proclamation != null and proclamation.montre_un_exemple() and hors_du_roi:
		proclamation.tout_effacer()

	if not ReglesTuto.est_actif(ville):
		# Terminé : le menu principal ne le conseille plus. Quitté en route : il le conseille encore.
		if sauvegarde_active and not _tuto_abandonne:
			Stockage.marquer_tuto_vu()
		# La partie d'apprentissage finie, on revient au menu principal.
		if ville.est_un_tutoriel:
			_quitter_la_partie_de_tuto()
			return
	elif ReglesTuto.etape_actuelle(ville)["id"] in ["patience", "evoluer"] and _vitesse == "pause":
		# On attend (les habitants, puis la première habitation qui grandit) : le temps repart (×2).
		changer_la_vitesse("x2")
	elif ReglesTuto.etape_actuelle(ville)["id"] == "roi" and not _exemples_du_roi_montres:
		# Mission 2 : l'étape du Roi montre un exemple, celui du premier vrai décret, puis celui de son jugement.
		# 2026-12-01 : sur le grand parchemin, comme en vraie partie (avant : la petite carte d'annonce).
		_exemples_du_roi_montres = true
		montrer_le_parchemin(AnnoncesDuRegne.exemple_de_decret())
		montrer_le_parchemin(AnnoncesDuRegne.exemple_de_jugement())
	elif ReglesTuto.etape_actuelle(ville)["id"] == "terres" and not _terres_montrees and ReglesTerres.a_des_terres(ville):
		# 2026-12-01 : l'étape des terres recule la vue sur toute la carte, pour montrer la brume autour de la ville.
		_terres_montrees = true
		var monde := Affichage.taille_du_monde(ville.carte.largeur, ville.carte.hauteur)
		commandes.centrer_sur(monde / 2.0)
		commandes.zoomer_autour_de(commandes.zoom_pour_voir(monde.y, 0.9), get_viewport().get_visible_rect().size / 2.0)
	# Audit du 2026-11-25 : une étape à lire arrête le temps, pour la lire tranquillement.
	if ReglesTuto.est_actif(ville) and ReglesTuto.etape_actuelle(ville).get("manuelle", false) and _vitesse != "pause":
		changer_la_vitesse("pause")

	sauvegarder()
	_rafraichir_le_tuto()


## Écrit l'étape en cours, sauf quand un écran (Aide, fin de partie) est ouvert.
func _rafraichir_le_tuto() -> void:
	tutoriel.rafraichir(ville)
	if aide.visible or fin_de_partie.visible or (ecran_titre != null and ecran_titre.visible):
		tutoriel.visible = false
	if objectifs != null:
		_ranger_le_cote_droit()
	_surligner_le_menu_du_tuto()
	_montrer_les_cases_du_tuto()


## Partie d'apprentissage (retour de testeur du 2026-11-24) : les cases où poser brillent sur la carte, et la vue
## glisse jusqu'à elles quand une étape en fait poser de nouvelles. Affichage seul : les cases viennent de ReglesTuto.
func _montrer_les_cases_du_tuto() -> void:
	if dessin == null:
		return
	var cases: Array[Vector2i] = []
	for c in ReglesTuto.cases_a_poser(ville):
		cases.append(c["case"])
	if cases == dessin.cases_du_tuto:
		return
	var nouvelles := not cases.is_empty() and not cases.any(func(p: Vector2i) -> bool: return dessin.cases_du_tuto.has(p))
	dessin.cases_du_tuto = cases
	dessin.rafraichir_les_marques()
	if nouvelles and commandes != null and not (ecran_titre != null and ecran_titre.visible):
		var centre := Vector2.ZERO
		for p in cases:
			centre += Affichage.centre_sol(p.x, p.y)
		_glisser_la_vue(centre / cases.size(), commandes.zoom())


## Pendant le tutoriel, le bouton à cliquer pulse en turquoise.
func _surligner_le_menu_du_tuto() -> void:
	if barre == null:
		return
	var id_de_l_etape: String = ReglesTuto.etape_actuelle(ville).get("id", "")
	if barre_haut != null:
		barre_haut.montrer_pour_le_tuto(Tutoriel.montre_la_barre_du_haut(id_de_l_etape))
	var menu := {} if not ReglesTuto.est_actif(ville) else Tutoriel.menu_a_montrer(ReglesTuto.etape_actuelle(ville)["id"])
	# Session « jouable » (REGLES.md 21.7) : en vraie partie, le menu du prochain premier pas brille.
	if menu.is_empty() and not ReglesTuto.est_actif(ville):
		var pas := ReglesJalons.prochain(ville)
		if pas.has("menu"):
			menu = {"categorie": pas["menu"], "batiments": pas.get("batiments", [])}
	var batiments: Array[String] = []
	batiments.assign(menu.get("batiments", []))
	barre.surligner(String(menu.get("categorie", "")), batiments)


# ─── Le temps ───

func changer_la_vitesse(vitesse: String) -> void:
	_vitesse = vitesse
	barre_haut.marquer_la_vitesse(vitesse)
	# Une carte d'annonce ne s'efface pas pendant que le temps est arrêté : on a tout le temps de la lire.
	if proclamation != null:
		proclamation.temps_en_marche = vitesse != "pause"
	_regler_le_decor()
	if _horloge != null:
		_horloge.paused = vitesse == "pause"
		# ×2 : l'horloge bat deux fois plus vite, un mois à chaque battement (2026-11-21 : avant, deux mois
		# passaient dans la même image, ce qui doublait l'à-coup). Le jeu va exactement aussi vite.
		var mois_par_duree := int(DonneesTemps.VITESSES[vitesse])
		if mois_par_duree > 0:
			var attente := DonneesTemps.DUREE_DUN_MOIS_MS / 1000.0 / mois_par_duree
			if not is_equal_approx(_horloge.wait_time, attente):
				_horloge.wait_time = attente
				if not _horloge.is_stopped() and _horloge.time_left > attente:
					_horloge.start(attente)


## Retour de testeur du 2026-11-24 : en pause, tout se fige, décor compris. Sur le menu principal, la ville
## continue de vivre derrière (le temps du jeu y est pourtant arrêté).
func _regler_le_decor() -> void:
	if dessin != null:
		dessin.figer_le_decor(_vitesse == "pause" and not (ecran_titre != null and ecran_titre.visible))


## Le bouton d'impôt fait tourner les taux : bas, normal, haut, bas…
func changer_l_impot() -> void:
	var taux := DonneesEconomie.TAUX_D_IMPOT
	var rang := taux.find(ville.taux_d_impot)
	ReglesDepenses.changer_le_taux_d_impot(ville, taux[(rang + 1) % taux.size()])
	sauvegarder()
	rafraichir_l_interface()


## Un tour d'horloge : à ×2, deux mois passent d'un coup.
func _au_top_d_horloge() -> void:
	if int(DonneesTemps.VITESSES[_vitesse]) > 0 and not _mois_en_cours:
		passer_un_mois(true)


## Un mois étalé est-il encore en train de s'afficher ? (Il dure quelques images.)
var _mois_en_cours := false


## Mission audio : le motif du Roi attend que la cloche de l'an ait sonné (secondes).
const DELAI_DU_MOTIF_APRES_LA_CLOCHE: float = 2.0


## Les sons du mois qui vient de passer : la fin de partie couvre tout le
## reste ; sinon les dangers (alerte, feu, destructions), puis les bonnes
## nouvelles (une maison qui monte).
func _jouer_les_sons_du_mois(detruites: Array[Vector2i]) -> void:
	var r := _dernier_rapport.duplicate()
	# L'alerte de famine ne sonne qu'au premier mois de famine.
	r["famine"] = r["famine"] and ville.mois_de_famine == 1
	var nouvel_an := ville.date.mois == 1 and ville.date.an > 1
	var noms := Sons.bruitages_du_mois(r, not detruites.is_empty(), dessin.effets.montees, ville.fin, nouvel_an)
	sons.jouer_en_suite(noms)
	# Mission 2 : quand sonnera le jugement du décret (le sceau tombe sur la carte d'annonce à ce moment-là).
	var retard := maxf(Sons.retard_du_bruitage(noms, "decret_tenu"), Sons.retard_du_bruitage(noms, "decret_rate"))
	_moment_du_jugement_sonore = Time.get_ticks_msec() + int(retard * 1000.0) if retard >= 0.0 else -1
	sons.jouer_un_motif(Sons.motif_du_mois(_dernier_rapport), DELAI_DU_MOTIF_APRES_LA_CLOCHE if nouvel_an else 0.0)
	_regler_l_humeur_de_la_musique()


## La musique suit la ville : calme avant le premier palier, vivante ensuite, sombre pendant une
## famine ou une révolte (l'affichage lit l'état, il ne décide rien).
func _regler_l_humeur_de_la_musique() -> void:
	var revolte := not _dernier_rapport.is_empty() and not (_dernier_rapport["emeute"] as Array).is_empty()
	sons.regler_l_humeur(Musique.humeur_de_la_ville(ville.palier, ville.mois_de_famine > 0 or revolte))


## Un mois passe : la simulation avance, l'écran suit.
## `etale` (2026-11-21, l'horloge du jeu) : le travail est réparti sur plusieurs images (la simulation,
## puis le dessin de la carte, puis l'interface et le journal, puis la sauvegarde), pour qu'aucune image
## ne fige l'écran. Sans `etale` (les outils de contrôle), tout est fait tout de suite, comme avant.
func passer_un_mois(etale: bool = false) -> void:
	# La partie est finie (gagnée ou perdue) : le temps s'arrête.
	if ville.fin != DonneesScenario.FIN_AUCUNE:
		changer_la_vitesse("pause")
		return
	# Session « jouable » (G10) : un rafraîchissement étalé encore en cours (pose) s'arrête : le mois refait tout.
	_numero_du_rafraichissement += 1

	var avant := _chiffres()
	_dernier_rapport = ReglesTemps.passer_un_mois(ville, hasard)
	# Le mois qui passe range toujours la partie, tout de suite (phase 2 : écriture forcée).
	if not etale:
		_sauvegarde.ecrire_maintenant(Time.get_ticks_msec())
	var apres := _chiffres()
	for cle in apres:
		_variations[cle] = int(apres[cle]) - int(avant[cle])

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

	if etale:
		_mois_en_cours = true
		# Session « jouable » (G10) : comme une pose, le dessin et l'interface en plusieurs images.
		if not await _image_suivante():
			return
		dessin.rafraichir_debut_lumiere()
		if not await _image_suivante():
			return
		dessin.rafraichir_debut_batiments()
		if not await _image_suivante():
			return
		dessin.rafraichir_fin_sol_et_effets()
		if not await _image_suivante():
			return
		dessin.rafraichir_fin_ames_et_calques(false)
		if not await _image_suivante():
			return
		var photo := TableauDeBord.photo(ville, dessin.quartiers)
		var ecritures := _ecritures_des_finances
		if not await _image_suivante():
			return
		if ecritures == _ecritures_des_finances:
			_ecrire_les_finances(photo)
		if not await _image_suivante():
			return
		rafraichir_l_interface(false)
	else:
		dessin.rafraichir()
		rafraichir_l_interface()
	if etale and not await _image_suivante():
		return
	_jouer_les_sons_du_mois(detruites)
	var temps_forts := _annoncer_les_temps_forts()
	_ecrire_le_journal_du_mois(temps_forts)
	_montrer_les_chiffres_du_mois()

	# Le trésor et le blé ont changé : un aperçu affiché peut être devenu
	# faux, on le recalcule.
	if dessin.case_visee.x >= 0:
		viser(dessin.case_visee.x, dessin.case_visee.y)
	elif not _serie.is_empty():
		_actualiser_l_apercu_de_la_serie()
	if etale:
		if not await _image_suivante():
			return
		_sauvegarde.ecrire_maintenant(Time.get_ticks_msec())
		_mois_en_cours = false


## Attend l'image suivante. Renvoie false si la scène a quitté l'arbre entre-temps (rechargement).
func _image_suivante() -> bool:
	if not is_inside_tree():
		return false
	await get_tree().process_frame
	return is_inside_tree()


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
	barre.placer(ecran)
	mini_carte.placer(ecran)

	var haut := barre_haut.hauteur()
	var zone := Rect2(0, haut, ecran.x, ecran.y - haut - barre.hauteur_occupee())
	commandes.definir_la_zone(zone)
	# L'aide s'arrête au-dessus de la mini-carte (sinon elle couvre ses boutons).
	aide.placer(Rect2(zone.position, Vector2(zone.size.x, ecran.y - MiniCarte.HAUTEUR - 2.0 * MiniCarte.ECART - zone.position.y)))
	tutoriel.placer(ecran.x, barre_haut.hauteur(), ecran.y - barre.hauteur_occupee())
	_ranger_le_cote_droit()
	if fin_de_partie.visible:
		fin_de_partie.placer(ecran)
	if ecran_titre.visible:
		ecran_titre.placer(ecran)
	for f in [menu_pause, options, credits, confirmation, choix_de_la_carte]:
		if f != null and (f as Fenetre).visible:
			(f as Fenetre).placer(ecran)
	_placer_la_raison()


## Le côté droit : objectifs (cachés sous le tutoriel ou la liste du journal), pastilles du journal.
func _ranger_le_cote_droit() -> void:
	var ecran := get_viewport().get_visible_rect().size
	objectifs.visible = _objectifs_voulus and not tutoriel.visible and not journal.fenetre_ouverte() \
			and not (ecran_titre != null and ecran_titre.visible)
	var bas_libre := ecran.y - barre.hauteur_occupee() - 6.0
	objectifs.placer(ecran, barre_haut.hauteur(), bas_libre)
	journal.placer(ecran, barre_haut.hauteur(), bas_libre)
	# Les pastilles du journal passent à gauche du panneau des objectifs, au lieu de le recouvrir.
	journal.decaler_les_pastilles(PanneauObjectifs.LARGEUR + 6.0 if objectifs.visible else 0.0)
	alertes.placer(ecran, barre_haut.hauteur())
	_placer_la_proclamation()
	barre_haut.marquer_les_panneaux(objectifs.visible, journal.fenetre_ouverte())
	_appeler_vers_les_objectifs()
	# Pendant le tutoriel, sa bulle prend la place des objectifs : le bouton est éteint.
	barre_haut.rendre_les_objectifs_disponibles(not tutoriel.visible)


## La vue glisse jusqu'au Colosse (bouton « Voir le Colosse » d'une carte d'annonce) : la statue entière,
## à peu près la moitié de la hauteur de l'écran, en 0,8 s. Affichage seul.
const DUREE_DU_VOL_VERS_LE_COLOSSE: float = 0.8
var _vol_de_la_vue: Tween


## `rejouer_la_montee` : un étage vient d'être bâti ; à l'arrivée, la statue rejoue sa montée sous les yeux du joueur.
func _glisser_vers_le_colosse(rejouer_la_montee: bool = false) -> void:
	var depart := commandes.centre_de_la_vue()
	var zoom_de_depart := commandes.zoom()
	var arrivee := dessin.colosse.point_a_regarder()
	var zoom_d_arrivee := commandes.zoom_pour_voir(ColosseSurLaCarte.HAUTEUR, 0.55)
	_arreter_le_vol_de_la_vue()
	_vol_de_la_vue = create_tween()
	_vol_de_la_vue.tween_method(func(t: float) -> void:
		commandes.regarder(depart.lerp(arrivee, t), lerpf(zoom_de_depart, zoom_d_arrivee, t)),
		0.0, 1.0, DUREE_DU_VOL_VERS_LE_COLOSSE).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if rejouer_la_montee:
		_vol_de_la_vue.tween_callback(dessin.colosse.celebrer)


## La vue glisse jusqu'à un point du monde (le tutoriel montre où poser). Affichage seul.
func _glisser_la_vue(arrivee: Vector2, zoom_d_arrivee: float) -> void:
	var depart := commandes.centre_de_la_vue()
	var zoom_de_depart := commandes.zoom()
	_arreter_le_vol_de_la_vue()
	_vol_de_la_vue = create_tween()
	_vol_de_la_vue.tween_method(func(t: float) -> void:
		commandes.regarder(depart.lerp(arrivee, t), lerpf(zoom_de_depart, zoom_d_arrivee, t)),
		0.0, 1.0, DUREE_DU_VOL_VERS_LE_COLOSSE).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)


## Le joueur reprend la caméra (glissé, molette) : le vol vers le Colosse s'arrête là où il en est.
func _arreter_le_vol_de_la_vue() -> void:
	if _vol_de_la_vue != null and _vol_de_la_vue.is_valid():
		_vol_de_la_vue.kill()


## Un étage du Colosse attend et le trésor le paie, mais le panneau des objectifs (et son bouton « Bâtir ») est fermé :
## le bouton des objectifs de la barre du haut pulse (mission 2). Affichage seul : la règle vient de ReglesColosse.
func _appeler_vers_les_objectifs() -> void:
	if barre_haut != null and objectifs != null:
		barre_haut.appeler_vers_les_objectifs(ReglesColosse.peut_batir_l_etage(ville) and not objectifs.visible)


## La carte d'annonce : sous la barre du haut et les alertes, à gauche du panneau ouvert à droite
## (objectifs, journal ou bulle du tutoriel).
func _placer_la_proclamation() -> void:
	if proclamation == null:
		return
	var ecran := get_viewport().get_visible_rect().size
	var haut := barre_haut.hauteur()
	for zone in alertes.zones_occupees():
		haut = maxf(haut, zone.end.y)
	var droite := ecran.x
	for panneau: Control in [objectifs, tutoriel]:
		if panneau.visible:
			droite = minf(droite, panneau.get_global_rect().position.x)
	for zone in journal.zones_occupees():
		if zone.position.x > ecran.x / 2.0:
			droite = minf(droite, zone.position.x)
	proclamation.placer(ecran, haut, droite)


func basculer_les_objectifs() -> void:
	if tutoriel.visible:
		return
	_objectifs_voulus = not _objectifs_voulus
	if _objectifs_voulus and journal.fenetre_ouverte():
		journal.montrer_la_fenetre(false)
	_ranger_le_cote_droit()


func basculer_le_journal() -> void:
	journal.montrer_la_fenetre(not journal.fenetre_ouverte())
	_ranger_le_cote_droit()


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


## `avec_finances` : false quand les chiffres (barre du haut, panneau) viennent d'être écrits à l'image d'avant
## (session « jouable », pose étalée).
func rafraichir_l_interface(avec_finances: bool = true) -> void:
	# Le joueur a peut-être fait ce que demandait l'étape du tutoriel.
	if ReglesTuto.mettre_a_jour(ville):
		_apres_un_changement_du_tuto()
	_rafraichir_le_tuto()
	if avec_finances:
		_ecrire_les_finances()
	_suivre_le_decret()
	barre_haut.rendre_le_defaire_disponible(ReglesVille.peut_annuler(ville))
	fiche.rafraichir()
	_rafraichir_la_selection()
	mini_carte.lumiere = dessin.lumiere
	mini_carte.quartiers = dessin.quartiers
	mini_carte.rafraichir()
	barre.rafraichir_les_cadenas(ville)
	barre.marquer_les_prix(ville.tresor)
	_annoncer_les_ouvertures()
	_annoncer_les_terres()
	_ranger_le_cote_droit()


## L'audit : le joueur passe à la déclaration suivante (honnête → arrangée → truquée → honnête).
func passer_a_la_declaration_suivante() -> void:
	var toutes := DonneesEconomie.DECLARATIONS
	var suivante: String = toutes[(toutes.find(ville.declaration) + 1) % toutes.size()]
	if ReglesDepenses.changer_la_declaration(ville, suivante):
		sauvegarder()
		_ecrire_les_finances()


## Le joueur bâtit l'étage suivant du Colosse (REGLES.md, 17.3) ; le journal le note.
func batir_l_etage_du_colosse() -> void:
	var etage := ville.etages_du_colosse
	if ReglesColosse.batir_l_etage(ville):
		var carte := _temps_forts_actifs()
		if carte:
			proclamation.annoncer(AnnoncesDuRegne.etage_bati(etage))
		journal.ajouter("%s du Colosse bâti. Bonus : %s." % [DonneesColosse.NOMS_DES_ETAGES[etage], DonneesColosse.BONUS_EXPLIQUES[etage]],
				Journal.GRAVITE_BON, "An %d, mois %d" % [ville.date.an, ville.date.mois], not carte, "colosse")
		dessin.colosse.changer(ville.etages_du_colosse)
		sons.jouer_un_motif("colosse")
		sauvegarder()
		_ecrire_les_finances()


## La barre du haut et le panneau des objectifs (voir TableauDeBord).
## `photo` : la photo de la ville si elle vient d'être prise sur l'état actuel (pose étalée), sinon {} (prise ici).
func _ecrire_les_finances(photo: Dictionary = {}) -> void:
	_ecritures_des_finances += 1
	if photo.is_empty():
		photo = TableauDeBord.photo(ville)
	barre_haut.mettre_a_jour(TableauDeBord.barre_du_haut(ville, _dernier_rapport, _variations, photo))
	if finances != null and finances.est_ouverte():
		finances.remplir(ville, _dernier_rapport)
	var donnees_des_objectifs := TableauDeBord.objectifs(ville, photo)
	objectifs.mettre_a_jour(donnees_des_objectifs)
	if fenetre_des_objectifs != null and fenetre_des_objectifs.est_ouverte():
		fenetre_des_objectifs.remplir(donnees_des_objectifs)
	if fenetre_des_terres != null and fenetre_des_terres.est_ouverte():
		fenetre_des_terres.remplir(ville)
	_appeler_vers_les_objectifs()
	# Le décret affiché, gardé pour le suivi du décret (pas calculé deux fois : mesuré à 0,5 à 4 ms sur une grande ville).
	_decret_affiche = donnees_des_objectifs.get("decret", {})
	var les_alertes := TableauDeBord.alertes(ville, photo)
	_ajouter_les_ruines(les_alertes)
	alertes.mettre_a_jour(les_alertes)
	_dernieres_alertes = les_alertes
	if fenetre_des_alertes != null and fenetre_des_alertes.est_ouverte():
		fenetre_des_alertes.remplir(les_alertes)
	_montrer_les_marques()
	# Ce que le bandeau dit déjà ne refait pas de pastille au journal (docs/HUD.md).
	journal.alertes_en_cours.clear()
	for a in les_alertes:
		journal.alertes_en_cours.append(String(a["cle"]))
	# Les alertes ont pu changer de nombre : la carte d'annonce se pose sous elles.
	_placer_la_proclamation()


## Le joueur regarde une alerte : ses marques restent sur la carte `secondes` secondes.
func regarder_l_alerte(cle: String, secondes: float) -> void:
	var fin := Time.get_ticks_msec() + int(secondes * 1000.0)
	if cle == _alerte_regardee and fin <= _regard_jusqu_a:
		return
	_alerte_regardee = cle
	_regard_jusqu_a = fin
	_montrer_les_marques()


## Nuit 5 : les dangers marqués sur la carte (eau, maladie, ruines) ; depuis le 2026-12-01, seulement l'alerte regardée.
func _montrer_les_marques() -> void:
	if dessin == null:
		return
	var marques := {}
	for a in _dernieres_alertes:
		if String(a["cle"]) != _alerte_regardee:
			continue
		var sorte := ""
		match String(a["cle"]):
			"sans_eau": sorte = DessinDeLaCarte.MARQUE_EAU
			"contagion": sorte = DessinDeLaCarte.MARQUE_MALADIE
			"ruines": sorte = DessinDeLaCarte.MARQUE_RUINE
		if sorte != "":
			for p in a["cases"]:
				marques[p] = sorte
	dessin.montrer_les_dangers(marques)


## Les âmes au début de l'année en cours (pour le bilan annuel du journal). Affichage seul :
## au relancement du jeu, on repart des âmes du moment.
var _ames_au_debut_de_l_an: int = 0
## Mission 2 : le score au début de l'année en cours (le bilan de la carte du jugement dit ce que l'année a rapporté).
var _score_au_debut_de_l_an: int = -1
## Les bâtiments à l'arrêt le mois dernier (pour n'alerter que quand il y en a de plus). Affichage seul.
var _batiments_a_l_arret_avant: int = 0
## Le bilan de la partie a-t-il déjà été écrit pendant cette séance ? (Affichage seul.)
var _bilan_ecrit: bool = false
## La plus haute ouverture des cadenas déjà annoncée (REGLES.md, 18) ; -1 : pas encore lue (au chargement,
## on ne réannonce pas ce qui était déjà ouvert). Affichage seul.
var _ouverture_annoncee: int = -1


## Quand des bâtiments s'ouvrent (section 18) : « Nouveau : … » dans le journal, avec le son d'évolution.
func _annoncer_les_ouvertures() -> void:
	if _ouverture_annoncee < 0:
		_ouverture_annoncee = ville.cadenas_ouverts
		return
	if ville.cadenas_ouverts <= _ouverture_annoncee:
		return
	var texte := texte_des_ouvertures(_ouverture_annoncee + 1, ville.cadenas_ouverts)
	# Audit PC : un point d'or sur les onglets et les bâtiments nouveaux (plus de pastille ; le journal le garde).
	var nouveaux: Array[String] = []
	for id: String in DonneesBatiments.BATIMENTS:
		var ouverture := ReglesOuverture.ouverture_de(id)
		if ouverture > _ouverture_annoncee and ouverture <= ville.cadenas_ouverts:
			nouveaux.append(id)
	barre.marquer_nouveaux(nouveaux)
	_ouverture_annoncee = ville.cadenas_ouverts
	journal.ajouter(texte, Journal.GRAVITE_BON, "An %d, mois %d" % [ville.date.an, ville.date.mois], true, "ouverture")
	sons.jouer("evolution")


## Les événements du mois, dans le journal (et ses pastilles).
## Mission 2 : les temps forts du mois (jugement, décret, palier) sur la carte d'annonce. Renvoie true s'il y
## en a eu : le journal les garde alors sans bulle (elle dirait la même chose, en plus petit, à côté).
func _annoncer_les_temps_forts() -> bool:
	# L'onde du palier est sur la carte : elle passe même quand les cartes d'annonce sont coupées.
	if not ville.est_un_tutoriel:
		_celebrer_le_palier(int(_dernier_rapport.get("palier_atteint", 0)))
	# Les deux défaites qui approchent entrent aussi au journal (l'historique), sans bulle si une carte les montre.
	_noter_les_defaites_qui_approchent()
	if not _temps_forts_actifs():
		return false
	var cartes := AnnoncesDuRegne.cartes_du_mois(_dernier_rapport, ville, _ames_au_debut_de_l_an, _score_au_debut_de_l_an)
	# Le premier mois d'une dette : la défaite approche, une carte dit comment remonter (une fois par dette).
	if ville.mois_de_dette == 1 and ville.fin == DonneesScenario.FIN_AUCUNE:
		cartes.push_front(AnnoncesDuRegne.entree_en_dette(ville))
	# De même pour l'autre défaite : le premier mois où la ville tombe sous le seuil des âmes.
	if ville.mois_de_ville_videe == 1 and ville.fin == DonneesScenario.FIN_AUCUNE:
		cartes.push_front(AnnoncesDuRegne.ville_qui_se_vide(ville))
	for carte in cartes:
		# Le décret se suit dans le panneau des objectifs : s'il est fermé, la carte propose de le rouvrir.
		if carte["genre"] == AnnoncesDuRegne.GENRE_DECRET and not _objectifs_voulus and String(carte.get("action", "")) == "":
			carte["action"] = AnnoncesDuRegne.ACTION_OUVRIR_LES_OBJECTIFS
			carte["texte_de_l_action"] = "Ouvrir les objectifs"
		if carte["genre"] == AnnoncesDuRegne.GENRE_JUGEMENT and _moment_du_jugement_sonore >= 0:
			carte["moment_du_sceau"] = _moment_du_jugement_sonore
		if carte["genre"] in [AnnoncesDuRegne.GENRE_DECRET, AnnoncesDuRegne.GENRE_JUGEMENT, AnnoncesDuRegne.GENRE_DEMANDE]:
			montrer_le_parchemin(carte)
		else:
			proclamation.annoncer(carte)
	return not cartes.is_empty()


## Nuit 5 : un ordre du Roi (ou son jugement) sur le grand parchemin ; le temps s'arrête jusqu'à sa lecture.
func montrer_le_parchemin(carte: Dictionary) -> void:
	if not edit_du_roi.est_ouverte() and _vitesse != "pause":
		_vitesse_avant_l_edit = _vitesse
		changer_la_vitesse("pause")
	abandonner_l_apercu()
	_cacher_l_infobulle()
	_au_dessus(edit_du_roi)
	edit_du_roi.annoncer(carte, get_viewport().get_visible_rect().size)



## L'alerte des ruines (avec « Reconstruire ») ; oublie les cases où quelque chose a été rebâti.
func _ajouter_les_ruines(les_alertes: Array[Dictionary]) -> void:
	for p: Vector2i in ville.ruines.keys():
		if ReglesCarte.lire_case(ville.carte, p.x, p.y).batiment != Case.AUCUN_BATIMENT:
			ville.ruines.erase(p)
	if ville.ruines.is_empty():
		return
	var cout := 0
	var noms := {}
	for p in ville.ruines:
		cout += ReglesVille.cout_de(ville.ruines[p])
		var nom := String(DonneesBatiments.BATIMENTS[ville.ruines[p]]["nom"])
		noms[nom] = int(noms.get(nom, 0)) + 1
	var liste: Array[String] = []
	for nom in noms:
		liste.append("%s%s" % [nom, "" if noms[nom] == 1 else " (×%d)" % noms[nom]])
	var cases: Array[Vector2i] = []
	cases.assign(ville.ruines.keys())
	# Juste après les dangers : la seule alerte qui se règle d'un clic ne doit pas passer sous la limite d'affichage.
	var place := 0
	while place < les_alertes.size() and les_alertes[place]["gravite"] == TableauDeBord.ALERTE_DANGER:
		place += 1
	les_alertes.insert(place, {"cle": "ruines", "gravite": TableauDeBord.ALERTE_ATTENTION, "cases": cases,
			"texte": "%s à reconstruire" % Journal.accorde(ville.ruines.size(), "bâtiment détruit", "bâtiments détruits"),
			"details": "Perdus : %s.\nClic : aller voir (ils apparaissent en rouge sur la carte). « Reconstruire… » : la liste par sorte, avec les prix." % ", ".join(liste),
			"action": "Reconstruire…"})


## Nouvelles terres (REGLES.md, 23) : ouvre la fenêtre des terres du Roi (le temps s'arrête : pause des menus).
func ouvrir_les_terres() -> void:
	if ecran_titre.visible or fin_de_partie.visible or not ReglesTerres.a_des_terres(ville):
		return
	abandonner_l_apercu()
	fenetre_des_terres.remplir(ville)
	_ouvrir(fenetre_des_terres)


## Achète une terre (bouton de la fenêtre) : la brume se lève, la partie est rangée.
func acheter_une_terre(terre: String) -> void:
	if ReglesTerres.acheter(ville, terre) != ReglesTerres.ACHAT_POSSIBLE:
		return
	sons.jouer("evolution")
	journal.ajouter("%s achetées : la brume se lève, on peut y bâtir." % DonneesTerres.NOM_DE_LA_TERRE[terre], Journal.GRAVITE_BON,
			"An %d, mois %d" % [ville.date.an, ville.date.mois], true, "terres")
	dessin.rafraichir()
	mini_carte.rafraichir()
	sauvegarder()
	rafraichir_l_interface()


## Une nouvelle terre est à vendre (une de plus chaque année dès l'an 4) : un message au journal, une seule fois.
func _annoncer_les_terres() -> void:
	if not ReglesTerres.a_des_terres(ville):
		return
	var permises := ReglesTerres.nombre_permis(ville)
	if _terres_permises_annoncees < 0:
		_terres_permises_annoncees = permises
		return
	if permises <= _terres_permises_annoncees:
		return
	_terres_permises_annoncees = permises
	var prix := ReglesTerres.prix_de_la_prochaine(ville)
	if prix < 0 or ville.terres_achetees.size() >= permises:
		return
	journal.ajouter("Le Roi vend une nouvelle terre autour de la ville : %s or (Finances, ou touche T)." % Aide._milliers(prix),
			Journal.GRAVITE_ATTENTION, "An %d, mois %d" % [ville.date.an, ville.date.mois], true, "terres")


## Le bouton d'une alerte (dans le bandeau ou dans la fenêtre des alertes).
func _agir_depuis_une_alerte(cle: String) -> void:
	if cle == "ruines":
		ouvrir_les_ruines()


## Ouvre la fenêtre de toutes les alertes (le temps s'arrête : pause des menus).
func ouvrir_les_alertes() -> void:
	if ecran_titre.visible or fin_de_partie.visible:
		return
	abandonner_l_apercu()
	fenetre_des_alertes.remplir(_dernieres_alertes)
	_ouvrir(fenetre_des_alertes)


## Ouvre la fenêtre de tous les objectifs ; le temps s'arrête tant qu'elle est ouverte.
func ouvrir_les_objectifs() -> void:
	if ecran_titre.visible or fin_de_partie.visible:
		return
	abandonner_l_apercu()
	if _vitesse != "pause":
		_vitesse_avant_les_objectifs = _vitesse
		changer_la_vitesse("pause")
	fenetre_des_objectifs.remplir(TableauDeBord.objectifs(ville))
	_ouvrir(fenetre_des_objectifs)


## Ouvre la fenêtre des bâtiments détruits ; le temps s'arrête tant qu'elle est ouverte.
func ouvrir_les_ruines() -> void:
	if ecran_titre.visible or fin_de_partie.visible:
		return
	abandonner_l_apercu()
	if _vitesse != "pause":
		_vitesse_avant_les_ruines = _vitesse
		changer_la_vitesse("pause")
	ruines_a_rebatir.remplir(ville)
	_ouvrir(ruines_a_rebatir)


## Rebâtit au même endroit ce qui a été détruit (tant que l'or suffit) : une seule sorte (`sorte`), ou tout ("").
func reconstruire_les_ruines(sorte: String = "") -> void:
	var faites := 0
	# Le plus urgent d'abord (nourriture, eau, pompiers), si l'or ne suffit pas pour tout.
	var urgents := ["ferme", "grenier", "marche", "puits", "fontaine", "bassin", "vigiles"]
	var ordre: Array = ville.ruines.keys()
	ordre.sort_custom(func(a: Vector2i, b: Vector2i) -> bool:
		var ra := urgents.find(ville.ruines[a])
		var rb := urgents.find(ville.ruines[b])
		return (ra if ra >= 0 else 99) < (rb if rb >= 0 else 99))
	for p: Vector2i in ordre:
		if sorte != "" and String(ville.ruines[p]) != sorte:
			continue
		if ReglesVille.construire(ville, String(ville.ruines[p]), p.x, p.y).ok:
			ville.ruines.erase(p)
			faites += 1
	if faites > 0:
		sons.jouer("pose")
		sauvegarder()
	if ruines_a_rebatir.est_ouverte():
		if ville.ruines.is_empty():
			ruines_a_rebatir.fermer()
		else:
			ruines_a_rebatir.remplir(ville)
	_rafraichir_en_trois_images()


## Nuit 5 : ouvre (ou ferme) la fenêtre des finances ; le temps s'arrête tant qu'elle est ouverte.
func ouvrir_les_finances() -> void:
	if finances.est_ouverte():
		finances.fermer()
		return
	if ecran_titre.visible or fin_de_partie.visible:
		return
	abandonner_l_apercu()
	if _vitesse != "pause":
		_vitesse_avant_les_finances = _vitesse
		changer_la_vitesse("pause")
	finances.remplir(ville, _dernier_rapport)
	_ouvrir(finances)


## Le bouton d'une carte d'annonce ou d'un parchemin du Roi.
func _agir_depuis_une_annonce(action: String) -> void:
	if action in [AnnoncesDuRegne.ACTION_VOIR_LE_COLOSSE, AnnoncesDuRegne.ACTION_VOIR_L_ETAGE]:
		_glisser_vers_le_colosse(action == AnnoncesDuRegne.ACTION_VOIR_L_ETAGE)
	elif action == AnnoncesDuRegne.ACTION_OUVRIR_LES_OBJECTIFS and not _objectifs_voulus:
		basculer_les_objectifs()
	elif action == AnnoncesDuRegne.ACTION_BATIR_L_ETAGE:
		# La même chose que le bouton « Bâtir » du panneau ; la carte de l'étage suit, avec « Voir le Colosse ».
		batir_l_etage_du_colosse()


## Le premier mois d'une dette, ou d'une ville qui se vide : une ligne au journal (une bulle seulement si les cartes
## d'annonce sont coupées, sinon la carte le dit déjà).
func _noter_les_defaites_qui_approchent() -> void:
	if ville.fin != DonneesScenario.FIN_AUCUNE:
		return
	var date := "An %d, mois %d" % [ville.date.an, ville.date.mois]
	var bulle := not _temps_forts_actifs()
	if ville.mois_de_dette == 1:
		journal.ajouter("Le trésor est en dette : le Roi vous laisse %d mois pour remonter." % (DonneesEconomie.MOIS_DE_DETTE_AVANT_DEFAITE - 1),
				Journal.GRAVITE_DANGER, date, bulle, "dette")
	if ville.mois_de_ville_videe == 1:
		journal.ajouter("La ville se vide : moins de %d habitants ; le Roi vous laisse %d mois pour la repeupler." % [
				DonneesScenario.SEUIL_DE_VILLE_VIDE, DonneesScenario.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE - 1], Journal.GRAVITE_DANGER, date, bulle, "ville_videe")


## Mission 2 : la mémoire du suivi du décret de l'année (AnnoncesDuRegne.suivre_le_decret), et le décret tel que le
## panneau des objectifs vient de l'afficher (TableauDeBord.decret_affiche).
var _suivi_du_decret: Dictionary = {}
var _decret_affiche: Dictionary = {}


## Après chaque mois, pose ou démolition : le décret vient-il d'être rempli, ou ne l'est-il plus ? On le dit
## (carte d'annonce, et une ligne au journal) une fois par décret et par sorte de nouvelle.
func _suivre_le_decret() -> void:
	var sorte := AnnoncesDuRegne.suivre_le_decret(_suivi_du_decret, ville.decret, ville.date.an, bool(_decret_affiche.get("rempli", false)))
	if sorte == "" or ville.fin != DonneesScenario.FIN_AUCUNE:
		return
	var rempli := sorte == AnnoncesDuRegne.DECRET_REMPLI
	var carte := _temps_forts_actifs()
	if carte:
		proclamation.annoncer(AnnoncesDuRegne.avancee_du_decret(ville, rempli))
	var ligne := AnnoncesDuRegne.avancee_pour_le_journal(ville, rempli)
	journal.ajouter(ligne["texte"], ligne["gravite"], "An %d, mois %d" % [ville.date.an, ville.date.mois], not carte, "avancee_decret")


## Un palier atteint : l'onde de lumière traverse la ville, et son nouveau nom monte au-dessus (affichage seul).
func _celebrer_le_palier(palier: int) -> void:
	if palier <= 0 or ville.fin != DonneesScenario.FIN_AUCUNE:
		return
	var centre := MiniCarte.centre_de_la_ville(ville, Vector2(dessin.largeur(), dessin.hauteur()))
	dessin.onde_du_palier.lancer(ville, centre)
	dessin.chiffres.ajouter("« %s »" % ReglesScenario.nom_du_palier(palier), Affichage.HUD_OR.lightened(0.2), centre + Vector2(0, -40), 0.4)


## L'instant (Time.get_ticks_msec) où sonne le jugement du décret de ce mois ; -1 s'il ne sonne pas.
var _moment_du_jugement_sonore: int = -1


## La partie d'apprentissage a sa propre bulle (le tutoriel) : pas de carte d'annonce. Le joueur peut aussi
## les couper dans les Options (« Annonces : Journal seul ») ; le journal reprend alors ses bulles.
func _temps_forts_actifs() -> bool:
	return proclamation != null and not ville.est_un_tutoriel \
			and (Reglages.actuels == null or Reglages.actuels.annonces)


## `temps_forts` : une carte d'annonce vient de dire le décret, son jugement ou le palier ; ces messages
## (marqués « temps_fort » par le journal) et le bilan de l'an entrent alors au journal sans bulle.
func _ecrire_le_journal_du_mois(temps_forts: bool = false) -> void:
	var date := "An %d, mois %d" % [ville.date.an, ville.date.mois]
	for m in Journal.messages_du_mois(_dernier_rapport, ville):
		journal.ajouter(m["texte"], m["gravite"], date, not (temps_forts and m.get("temps_fort", false)), String(m.get("sorte", "")))
	# Plus de bâtiments à l'arrêt que le mois dernier : on le dit, avec la façon d'en sortir.
	var arret := ReglesMainDOeuvre.bilan(ville)["batiments_a_l_arret"] as int
	if arret > _batiments_a_l_arret_avant:
		var message := Journal.message_des_batiments_a_l_arret(ville)
		if not message.is_empty():
			journal.ajouter(message["texte"], message["gravite"], date, true, String(message.get("sorte", "")))
			# Session « jouable » : le bâtiment conseillé est cerclé sur la carte.
			var a_reposer: Vector2i = message.get("case", Vector2i(-1, -1))
			if a_reposer.x >= 0:
				var a_montrer: Array[Vector2i] = [a_reposer]
				dessin.montrer_les_cases(a_montrer)
	_batiments_a_l_arret_avant = arret
	var rappel := Journal.rappel_de_la_declaration(ville)
	if not rappel.is_empty():
		# Mission 2 : le tout premier sacrifice a sa carte, qui explique la déclaration ; ensuite, le journal suffit.
		var premiere_fois := ville.date.an == DonneesEconomie.PREMIER_AN_DU_TRIBUT and _temps_forts_actifs()
		if premiere_fois:
			proclamation.annoncer(AnnoncesDuRegne.sacrifice_en_approche(ville))
		journal.ajouter(rappel["texte"], rappel["gravite"], date, not premiere_fois, String(rappel.get("sorte", "")))
	# Le mois 12 vient de passer : le bilan de l'année, à la date de son dernier mois.
	var ames := ReglesMaisons.population(ville)
	if ville.date.mois == 1 and ville.date.an > 1:
		var bilan := Journal.bilan_de_l_an(ville.date.an - 1, ames, _ames_au_debut_de_l_an, ville.tresor,
				ReglesScenario.score(ville), _score_au_debut_de_l_an)
		journal.ajouter(bilan["texte"], bilan["gravite"], "An %d, mois %d" % [ville.date.an - 1, DonneesTemps.MOIS_PAR_AN], not temps_forts, String(bilan.get("sorte", "")))
		_ames_au_debut_de_l_an = ames
		_score_au_debut_de_l_an = ReglesScenario.score(ville)
	var montees: int = dessin.effets.montees
	if montees > 0:
		journal.ajouter("%d habitation%s monte%s d'un niveau." % [montees, "s" if montees > 1 else "", "nt" if montees > 1 else ""], Journal.GRAVITE_BON, date, false)


const CHIFFRES_DE_RANG_PAR_MOIS: int = 4


## Nuit 3 : ce qui a changé ce mois-ci, en chiffres qui montent de la carte et sous les oboles.
func _montrer_les_chiffres_du_mois() -> void:
	# Quatre « + rang » au plus (le journal dit le nombre) : au-delà, un nuage de textes illisible.
	var montees: Array[Vector2i] = dessin.effets.cases_montees
	for k in mini(montees.size(), CHIFFRES_DE_RANG_PAR_MOIS):
		var p: Vector2i = montees[k * montees.size() / mini(montees.size(), CHIFFRES_DE_RANG_PAR_MOIS)]
		dessin.chiffres.ajouter("+ niveau", Affichage.ETAT_BON, Affichage.centre_sol(p.x, p.y) + Vector2(0, -Affichage.TAILLE_CASE * 1.1), k * 0.15)
	if not _dernier_rapport.is_empty() and _dernier_rapport["tribut"] > 0:
		var centre := MiniCarte.centre_de_la_ville(ville, Vector2(dessin.largeur(), dessin.hauteur()))
		dessin.chiffres.ajouter("Taxe −%d" % (int(_dernier_rapport["tribut"]) + int(_dernier_rapport.get("amende", 0))), Affichage.ETAT_DANGER.lightened(0.2), centre + Vector2(0, -24))
	barre_haut.signaler_les_oboles(int(_variations.get("oboles", 0)))


## Les chiffres du moment (pour calculer la variation d'un mois à l'autre).
func _chiffres() -> Dictionary:
	return {"oboles": ville.tresor, "ames": ReglesMaisons.population(ville), "offrandes": ville.ble}
