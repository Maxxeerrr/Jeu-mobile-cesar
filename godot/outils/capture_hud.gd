extends "res://outils/capture_partie_jouee.gd"
## Outil de contrôle (pas une partie du jeu) : le HUD en pleine partie. Le joueur automatique joue
## jusqu'au mois 40, puis la scène fait passer quelques mois elle-même (le journal se remplit), et on
## photographie l'écran, panneau des objectifs ouvert, puis la liste du journal ouverte. Rien n'est sauvegardé.
##
## Refonte du HUD (2026-11-24) : à chaque photo, il vérifie aussi les textes de l'interface affichés : aucun
## sous 10 points (Affichage.TEXTE_HUD_MIN), aucun coupé (texte plus large que sa place).
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_hud.gd -- <dossier>

var _problemes_de_texte: Array[String] = []


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_hud"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_plan = PlanDuJoueur.plan()
	_hasard = Hasard.du_jeu()
	seed(7)
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _scene.changer_la_vitesse("pause"),
		func() -> void: _jouer_jusqu_a(40),
		func() -> void: _scene.commandes.centrer_sur(Affichage.centre_sol(_centre_de_la_ville().x, _centre_de_la_ville().y)),
	]
	for i in 4:
		_etapes.append(func() -> void: _scene.passer_un_mois())
		_etapes.append(func() -> void: _attendre(20))
	_etapes.append(func() -> void: _ecarter_le_curseur())
	_etapes.append(func() -> void: _attendre(30))
	_etapes.append(func() -> void: _capturer_et_verifier("hud_partie"))
	_etapes.append(func() -> void: if not _scene.objectifs.visible: _scene.basculer_les_objectifs())
	_etapes.append(func() -> void: _attendre(10))
	_etapes.append(func() -> void: _capturer_et_verifier("hud_objectifs_ouverts"))
	_etapes.append(func() -> void: _scene.basculer_le_journal())
	_etapes.append(func() -> void: _attendre(10))
	_etapes.append(func() -> void: _capturer_et_verifier("hud_journal_ouvert"))
	_etapes.append(func() -> void: _scene.basculer_le_journal())
	_etapes.append(func() -> void: _dire_les_problemes())
	_etapes.append(func() -> void: quit())


func _capturer_et_verifier(nom: String) -> void:
	_capturer(nom)
	_verifier_les_textes(nom)


## Les textes de l'interface affichés : trop petits ? coupés ?
func _verifier_les_textes(nom: String) -> void:
	var ecran := root.get_visible_rect()
	for noeud in _scene._interface.find_children("*", "Control", true, false):
		var c := noeud as Control
		if not c.is_visible_in_tree() or c.modulate.a < 0.05:
			continue
		if not (c is Label or c is Button):
			continue
		var texte: String = c.get("text")
		if texte.strip_edges() == "":
			continue
		var taille := c.get_theme_font_size("font_size")
		if taille < Affichage.TEXTE_HUD_MIN:
			_problemes_de_texte.append("%s : « %s » en %d points (moins de %d)" % [nom, texte.left(40), taille, Affichage.TEXTE_HUD_MIN])
		# Coupé : un texte sur une ligne, plus large que sa place (les textes qui passent à la ligne ne comptent pas).
		var a_la_ligne: bool = c is Label and (c as Label).autowrap_mode != TextServer.AUTOWRAP_OFF
		if a_la_ligne or texte.contains("\n"):
			continue
		var police := c.get_theme_font("font")
		var largeur := police.get_string_size(texte, HORIZONTAL_ALIGNMENT_LEFT, -1, taille).x
		var place := c.size.x
		if c is Button:
			var style := c.get_theme_stylebox("normal")
			place -= style.get_margin(SIDE_LEFT) + style.get_margin(SIDE_RIGHT)
			var icone := (c as Button).icon
			if icone != null:
				place -= minf(icone.get_width(), float(c.get_theme_constant("icon_max_width")) if c.get_theme_constant("icon_max_width") > 0 else icone.get_width()) + c.get_theme_constant("h_separation")
			if (c as Bouton).marge_gauche >= 0.0 if c is Bouton else false:
				pass
		if largeur > place + 1.0:
			_problemes_de_texte.append("%s : « %s » coupé (%.0f points pour %.0f de place)" % [nom, texte.left(40), largeur, place])
		# Hors de l'écran (sauf dans une liste qui défile : le bas de la liste est caché exprès).
		var dans_une_liste := false
		var parent := c.get_parent()
		while parent != null and not dans_une_liste:
			dans_une_liste = parent is ScrollContainer
			parent = parent.get_parent()
		if not dans_une_liste and not ecran.encloses(c.get_global_rect().grow(-1.0)) and c.get_global_rect().size.x > 0:
			_problemes_de_texte.append("%s : « %s » dépasse de l'écran" % [nom, texte.left(40)])


func _dire_les_problemes() -> void:
	if _problemes_de_texte.is_empty():
		print("Textes : aucun sous %d points, aucun coupé, aucun hors de l'écran." % Affichage.TEXTE_HUD_MIN)
	else:
		print("Textes à revoir (%d) :" % _problemes_de_texte.size())
		for p in _problemes_de_texte:
			print("  ", p)
