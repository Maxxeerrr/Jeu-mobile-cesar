class_name Menus
extends RefCounted
## Les petites fenêtres des menus (nuit 3), toutes faites avec `Fenetre` : pause, options,
## crédits et confirmation. Elles ne décident rien : elles préviennent la scène par des signaux
## (ou des fonctions qu'on leur donne) et la scène agit.


## Le menu de pause : Reprendre, Options, Comment jouer, Retour au menu principal, Quitter.
static func pause(reprendre: Callable, options: Callable, comment_jouer: Callable, menu_principal: Callable, quitter: Callable) -> Fenetre:
	var f := Fenetre.new("Pause", 220.0)
	f.ajouter_un_texte("Le temps est arrêté au royaume.", Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
	f.ajouter_un_bouton("Reprendre", reprendre, true)
	f.ajouter_un_bouton("Options", options)
	f.ajouter_un_bouton("Comment jouer", comment_jouer)
	f.ajouter_un_bouton("Retour au menu principal", menu_principal)
	f.ajouter_un_bouton("Quitter le jeu", quitter)
	f.retour_demande.connect(reprendre)
	return f


## « Effacer la partie en cours ? » : deux choix, le prudent en premier (il a le focus).
static func confirmation(question: String, detail: String, texte_oui: String, oui: Callable, texte_non: String, non: Callable) -> Fenetre:
	var f := Fenetre.new(question, 250.0)
	f.ajouter_un_texte(detail, Affichage.TEXTE_HUD, Affichage.HUD_TEXTE_DISCRET)
	f.ajouter_un_espace(3.0)
	f.ajouter_un_bouton(texte_non, non, true)
	var danger := f.ajouter_un_bouton(texte_oui, oui)
	danger.add_theme_color_override("font_color", Affichage.ETAT_DANGER.lightened(0.25))
	danger.add_theme_color_override("font_hover_color", Affichage.ETAT_DANGER.lightened(0.4))
	f.retour_demande.connect(non)
	return f


## Les crédits : courts, sans nom de jeu existant (source : CREDITS.md).
static func credits(fermer: Callable) -> Fenetre:
	var f := Fenetre.new("Crédits", 260.0)
	f.ajouter_un_texte(Affichage.NOM_DU_JEU, Affichage.TEXTE_HUD_TITRE, Affichage.HUD_OR)
	f.ajouter_un_texte("Un city-builder du royaume des morts.", Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
	f.ajouter_un_texte("Idée, direction et choix : Max", Affichage.TEXTE_HUD, Affichage.HUD_TEXTE)
	f.ajouter_un_texte("Code : écrit avec Claude Code", Affichage.TEXTE_HUD, Affichage.HUD_TEXTE)
	f.ajouter_un_texte("Moteur : Godot Engine 4.7 (licence MIT)", Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE)
	f.ajouter_un_texte("Tests : GUT (licence MIT)", Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE)
	f.ajouter_un_texte("Images, icônes et bruitages : générés avec Scenario, choisis par Max", Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE)
	f.ajouter_un_texte("Ambiance sonore : synthèse par le code", Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE)
	f.ajouter_un_espace()
	f.ajouter_un_bouton("Retour", fermer, true)
	f.retour_demande.connect(fermer)
	return f


## Les options : volumes (général, musique, effets, ambiance), plein écran, cartes d'annonce (mission 2), Rétablir. Chaque changement
## est appliqué tout de suite et rangé dans `user://reglages.cfg`.
## `chemin` : où ranger les réglages (les tests en donnent un autre, pour ne jamais toucher aux vrais réglages du joueur).
static func options(reglages: Reglages, fenetre_du_jeu: Window, fermer: Callable, chemin: String = Reglages.CHEMIN) -> Fenetre:
	var f := Fenetre.new("Options", 290.0)
	var curseurs: Dictionary = {}
	var enregistrer := func() -> void:
		reglages.appliquer(fenetre_du_jeu)
		reglages.ecrire(chemin)
	for v in [["volume_general", "Volume général"], ["volume_musique", "Musique"], ["volume_effets", "Effets"], ["volume_ambiance", "Ambiance"]]:
		var cle: String = v[0]
		var ligne := HBoxContainer.new()
		ligne.add_theme_constant_override("separation", 6)
		var nom := ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TEXTE)
		nom.text = v[1]
		nom.custom_minimum_size = Vector2(88, 0)
		ligne.add_child(nom)
		var curseur := curseur_de_volume()
		curseur.value = float(reglages.get(cle))
		curseur.value_changed.connect(func(valeur: float) -> void:
			reglages.set(cle, valeur)
			enregistrer.call()
			# On entend le réglage : un petit tintement, plus aigu quand le volume monte.
			Sons.jouer_si_possible("curseur", 0.8 + 0.4 * valeur))
		curseurs[cle] = curseur
		ligne.add_child(curseur)
		f.contenu.add_child(ligne)

	var ecran := HBoxContainer.new()
	ecran.add_theme_constant_override("separation", 5)
	var nom_ecran := ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TEXTE)
	nom_ecran.text = "Affichage"
	nom_ecran.custom_minimum_size = Vector2(88, 0)
	ecran.add_child(nom_ecran)
	var fenetre := Bouton.new("Fenêtre").accepter_le_clavier()
	var plein := Bouton.new("Plein écran").accepter_le_clavier()
	for b in [fenetre, plein]:
		(b as Bouton).clip_text = false
		(b as Bouton).custom_minimum_size = Vector2(0, Fenetre.HAUTEUR_BOUTON)
		(b as Bouton).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ecran.add_child(b)
	var marquer := func() -> void:
		fenetre.marquer_choisi(not reglages.plein_ecran)
		plein.marquer_choisi(reglages.plein_ecran)
	fenetre.pressed.connect(func() -> void:
		Sons.jouer_si_possible("clic")
		reglages.plein_ecran = false
		marquer.call()
		enregistrer.call())
	plein.pressed.connect(func() -> void:
		Sons.jouer_si_possible("clic")
		reglages.plein_ecran = true
		marquer.call()
		enregistrer.call())
	f.contenu.add_child(ecran)

	# Audit PC (2026-12-01) : la taille de l'interface (le téléphone imposait la plus grande).
	var interface := HBoxContainer.new()
	interface.add_theme_constant_override("separation", 5)
	var nom_interface := ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TEXTE)
	nom_interface.text = "Interface"
	nom_interface.custom_minimum_size = Vector2(88, 0)
	interface.add_child(nom_interface)
	var boutons_de_taille: Dictionary = {}
	for t in [["petite", "Petite"], ["moyenne", "Moyenne"], ["grande", "Grande"]]:
		var taille: String = t[0]
		var b := Bouton.new(t[1]).accepter_le_clavier()
		b.name = "Interface_" + taille
		b.clip_text = false
		b.custom_minimum_size = Vector2(0, Fenetre.HAUTEUR_BOUTON)
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		boutons_de_taille[taille] = b
		interface.add_child(b)
	var marquer_la_taille := func() -> void:
		for taille: String in boutons_de_taille:
			(boutons_de_taille[taille] as Bouton).marquer_choisi(reglages.taille_interface == taille)
	for taille: String in boutons_de_taille:
		(boutons_de_taille[taille] as Bouton).pressed.connect(func() -> void:
			Sons.jouer_si_possible("clic")
			reglages.taille_interface = taille
			marquer_la_taille.call()
			enregistrer.call()
			if f.visible:
				f.placer(f.get_viewport_rect().size))
	marquer_la_taille.call()
	f.contenu.add_child(interface)

	# Audit PC : la pause quand on passe à une autre fenêtre (Alt+Tab).
	var hors := HBoxContainer.new()
	hors.add_theme_constant_override("separation", 5)
	var nom_hors := ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TEXTE)
	nom_hors.text = "Alt+Tab"
	nom_hors.custom_minimum_size = Vector2(88, 0)
	hors.add_child(nom_hors)
	var met_en_pause := Bouton.new("Met en pause").accepter_le_clavier()
	met_en_pause.name = "PauseHorsFenetre"
	var continue_ := Bouton.new("Le jeu continue").accepter_le_clavier()
	continue_.name = "ContinueHorsFenetre"
	for b in [met_en_pause, continue_]:
		(b as Bouton).clip_text = false
		(b as Bouton).custom_minimum_size = Vector2(0, Fenetre.HAUTEUR_BOUTON)
		(b as Bouton).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hors.add_child(b)
	var marquer_hors := func() -> void:
		met_en_pause.marquer_choisi(reglages.pause_hors_fenetre)
		continue_.marquer_choisi(not reglages.pause_hors_fenetre)
	met_en_pause.pressed.connect(func() -> void:
		Sons.jouer_si_possible("clic")
		reglages.pause_hors_fenetre = true
		marquer_hors.call()
		enregistrer.call())
	continue_.pressed.connect(func() -> void:
		Sons.jouer_si_possible("clic")
		reglages.pause_hors_fenetre = false
		marquer_hors.call()
		enregistrer.call())
	marquer_hors.call()
	f.contenu.add_child(hors)

	# Mission 2 : les cartes d'annonce des temps forts du règne (sinon, le journal seul les raconte).
	var annonces := HBoxContainer.new()
	annonces.add_theme_constant_override("separation", 5)
	var nom_annonces := ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TEXTE)
	nom_annonces.text = "Annonces"
	nom_annonces.custom_minimum_size = Vector2(88, 0)
	annonces.add_child(nom_annonces)
	var cartes := Bouton.new("Grandes annonces").accepter_le_clavier()
	cartes.name = "AnnoncesCartes"
	var journal_seul := Bouton.new("Journal seul").accepter_le_clavier()
	journal_seul.name = "AnnoncesJournal"
	for b in [cartes, journal_seul]:
		(b as Bouton).clip_text = false
		(b as Bouton).custom_minimum_size = Vector2(0, Fenetre.HAUTEUR_BOUTON)
		(b as Bouton).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		annonces.add_child(b)
	f.contenu.add_child(annonces)
	var marquer_tout := func() -> void:
		marquer.call()
		marquer_la_taille.call()
		marquer_hors.call()
		cartes.marquer_choisi(reglages.annonces)
		journal_seul.marquer_choisi(not reglages.annonces)
	cartes.pressed.connect(func() -> void:
		Sons.jouer_si_possible("clic")
		reglages.annonces = true
		marquer_tout.call()
		enregistrer.call())
	journal_seul.pressed.connect(func() -> void:
		Sons.jouer_si_possible("clic")
		reglages.annonces = false
		marquer_tout.call()
		enregistrer.call())
	marquer_tout.call()
	# La scène rafraîchit les boutons à l'ouverture (F11 a pu changer le mode entre-temps).
	f.set_meta("rafraichir", marquer_tout)

	var bas := HBoxContainer.new()
	bas.add_theme_constant_override("separation", 5)
	var retablir := Bouton.new("Rétablir", func() -> void:
		reglages.retablir()
		for cle in curseurs:
			(curseurs[cle] as HSlider).set_value_no_signal(float(reglages.get(cle)))
		marquer_tout.call()
		enregistrer.call()).accepter_le_clavier()
	var retour := Bouton.new("Retour", fermer).accepter_le_clavier().principal()
	for b in [retablir, retour]:
		(b as Bouton).custom_minimum_size = Vector2(0, Fenetre.HAUTEUR_BOUTON)
		(b as Bouton).size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bas.add_child(b)
	f.contenu.add_child(bas)
	f.retour_demande.connect(fermer)
	return f


## Un curseur de volume dans la matière de l'interface : rainure creuse, remplissage turquoise,
## pommeau d'os.
static func curseur_de_volume() -> HSlider:
	var curseur := HSlider.new()
	curseur.min_value = 0.0
	curseur.max_value = 1.0
	curseur.step = 0.05
	curseur.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	curseur.custom_minimum_size = Vector2(120, 18)
	curseur.focus_mode = Control.FOCUS_ALL
	var rainure := ThemeHud.creux()
	rainure.content_margin_top = 2
	rainure.content_margin_bottom = 2
	var plein := StyleBoxFlat.new()
	plein.bg_color = Affichage.HUD_ACTIF.darkened(0.15)
	plein.set_corner_radius_all(1)
	plein.content_margin_top = 2
	plein.content_margin_bottom = 2
	curseur.add_theme_stylebox_override("slider", rainure)
	curseur.add_theme_stylebox_override("grabber_area", plein)
	curseur.add_theme_stylebox_override("grabber_area_highlight", plein)
	var pommeau := pommeau_d_os(false)
	curseur.add_theme_icon_override("grabber", pommeau)
	curseur.add_theme_icon_override("grabber_highlight", pommeau_d_os(true))
	return curseur


static var _pommeaux: Dictionary = {}


## Le pommeau rond du curseur (dessiné une fois) ; `vif` : au survol, cerclé de turquoise.
static func pommeau_d_os(vif: bool) -> Texture2D:
	if _pommeaux.has(vif):
		return _pommeaux[vif]
	var cote := 30
	var image := Image.create(cote, cote, false, Image.FORMAT_RGBA8)
	var centre := Vector2(cote, cote) / 2.0
	for y in cote:
		for x in cote:
			var d := Vector2(x + 0.5, y + 0.5).distance_to(centre)
			var couleur := Color(0, 0, 0, 0)
			if d < 13.5:
				couleur = (Affichage.HUD_ACTIF if vif else Affichage.HUD_CREUX)
			if d < 11.5:
				var lumiere := clampf(1.0 - (y / float(cote)), 0.0, 1.0)
				couleur = Affichage.HUD_OS.darkened(0.25).lerp(Affichage.HUD_OS.lightened(0.2), lumiere)
			couleur.a *= clampf(14.0 - d, 0.0, 1.0)
			image.set_pixel(x, y, couleur)
	var texture := ImageTexture.create_from_image(image)
	# Dessiné fin (30 px), montré à 12 points : net une fois l'écran agrandi.
	texture.set_size_override(Vector2i(12, 12))
	_pommeaux[vif] = texture
	return texture


## Le choix de la carte d'une nouvelle partie (REGLES.md, 19.5) : la carte classique, une carte au hasard, ou un numéro.
## `lancer` reçoit le numéro choisi (0 = classique). Le champ n'accepte que des chiffres ; un numéro hors bornes est refusé.
static func choix_de_la_carte(lancer: Callable, fermer: Callable) -> Fenetre:
	var f := Fenetre.new("Nouvelle partie", 250.0)
	# Session « jouable » : la difficulté (REGLES.md, 21.1). Un clic passe à la suivante ; la phrase dit ce qu'elle change.
	# (Un dictionnaire : une fonction anonyme garde une copie des variables simples, pas des dictionnaires.)
	var elements := {}
	var montrer := func() -> void:
		var d := ReglesDifficulte.difficulte_connue(SceneJeu.difficulte_voulue)
		(elements["bouton"] as Bouton).text = "Difficulté : %s" % ReglesDifficulte.nom(d)
		(elements["explication"] as Label).text = String(DonneesDifficulte.EXPLICATIONS[d])
	var bouton_difficulte := f.ajouter_un_bouton("", func() -> void:
		var liste := DonneesDifficulte.DIFFICULTES
		SceneJeu.difficulte_voulue = liste[(liste.find(ReglesDifficulte.difficulte_connue(SceneJeu.difficulte_voulue)) + 1) % liste.size()]
		montrer.call())
	bouton_difficulte.name = "Difficulte"
	bouton_difficulte.tooltip_text = "Clic : changer de difficulté"
	elements["bouton"] = bouton_difficulte
	elements["explication"] = f.ajouter_un_texte("", Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
	montrer.call()
	f.ajouter_un_espace(3.0)
	f.ajouter_un_texte("Quelle carte ? Même numéro, même carte : donnez-le à un ami pour comparer vos scores.", Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
	f.ajouter_un_espace(3.0)
	# Session « jouable » : Entrée lance toujours la carte classique (le bouton de difficulté, en tête, ne prend pas le
	# focus : sinon Entrée changerait la difficulté au lieu de lancer la partie).
	f.bouton_du_focus = f.ajouter_un_bouton("Carte classique", func() -> void: lancer.call(DonneesGeneration.NUMERO_CLASSIQUE), true)
	f.ajouter_un_bouton("Carte au hasard", func() -> void:
		var hasard := RandomNumberGenerator.new()
		hasard.randomize()
		lancer.call(ReglesGeneration.numero_au_hasard(hasard)))
	var champ := LineEdit.new()
	champ.name = "NumeroDeCarte"
	champ.placeholder_text = "Numéro (1 à %d)" % DonneesGeneration.NUMERO_MAXIMUM
	champ.max_length = str(DonneesGeneration.NUMERO_MAXIMUM).length()
	champ.alignment = HORIZONTAL_ALIGNMENT_CENTER
	champ.add_theme_font_size_override("font_size", Affichage.TEXTE_HUD + 1)
	champ.custom_minimum_size = Vector2(0, Fenetre.HAUTEUR_BOUTON)
	f.contenu.add_child(champ)
	var jouer_le_numero := func() -> void:
		var texte := champ.text.strip_edges()
		if texte.is_valid_int() and int(texte) >= 1 and int(texte) <= DonneesGeneration.NUMERO_MAXIMUM:
			lancer.call(int(texte))
		else:
			champ.text = ""
			champ.placeholder_text = "Un nombre de 1 à %d" % DonneesGeneration.NUMERO_MAXIMUM
	champ.text_submitted.connect(func(_t: String) -> void: jouer_le_numero.call())
	f.ajouter_un_bouton("Jouer ce numéro", jouer_le_numero)
	f.ajouter_un_espace(3.0)
	f.ajouter_un_bouton("Retour", fermer)
	f.retour_demande.connect(fermer)
	return f
