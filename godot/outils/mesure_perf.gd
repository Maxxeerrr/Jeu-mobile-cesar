extends "res://outils/capture.gd"
## Outil de contrôle (pas une partie du jeu) : remplit la carte (chemins, habitations, services)
## et mesure combien de temps prend chaque image du jeu, pour voir si l'affichage reste fluide.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/mesure_perf.gd

const IMAGES_A_MESURER: int = 240
var _temps: Array[float] = []
var _mesure_en_cours := false
var _derniere := 0
## Combien de fois chaque calque lourd est redessiné pendant la mesure.
var _redessins: Dictionary = {}


func _initialize() -> void:
	# Sans synchronisation verticale : sinon les temps sautent par paliers de la fréquence de l'écran.
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	SceneJeu.sauvegarde_active = false
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _remplir_la_carte(),
		func() -> void: _demarrer(),
	]


func _remplir_la_carte() -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
	ville.tresor = 100000000
	# Nouvelles terres (REGLES.md, 23) : toute la carte de 64 × 64 est bâtie, le pire cas pour l'affichage.
	ville.terres_achetees.assign(DonneesTerres.TERRES)
	var niveaux := ["tente", "maison", "villa", "domus", "palais"]
	var services := ["puits", "fontaine", "temple", "marche", "ferme", "grenier", "vigiles", "theatre"]
	var compte := 0
	for y in ville.carte.hauteur:
		for x in ville.carte.largeur:
			var p := Vector2i(x, y)
			# « -- quartier » : une ville de taille réaliste (un carré de 20 × 20 cases) au lieu de la carte pleine.
			if OS.get_cmdline_user_args().has("quartier") and (x >= 20 or y >= 20):
				continue
			if (x % 3 == 0) or (y % 3 == 0):
				ReglesVille.construire(ville, "route", x, y)
			elif (x + y) % 7 == 0:
				ReglesVille.construire(ville, services[compte % services.size()], x, y)
				compte += 1
			else:
				# « -- parcelles » : les habitations restent des parcelles vides (stèles), comme en
				# début de partie quand on trace les lots avant les chemins.
				if ReglesVille.construire(ville, "parcelle", x, y).ok and not OS.get_cmdline_user_args().has("parcelles"):
					ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = niveaux[(x * 7 + y * 3) % niveaux.size()]
	# « -- gatees » : une année d'offrandes gâtées (chaque jardin lâche des spores, G2).
	ville.mauvaise_recolte = OS.get_cmdline_user_args().has("gatees")
	# « -- cendres » / « -- cristaux » : une météo en cours (G4).
	for sorte in Meteo.SORTES:
		if OS.get_cmdline_user_args().has(sorte):
			_scene.dessin.meteo.changer(sorte)
	_scene.dessin.rafraichir()
	_scene.rafraichir_l_interface()
	print("Cases bâties : ", ville.carte.cases.filter(func(c: Case) -> bool: return c.batiment != Case.AUCUN_BATIMENT).size(), " ; âmes errantes : ", _scene.dessin.ames.nombre_d_ames())


## « -- calme » : mesure après la fin des animations du remplissage (fondu de lumière, rebonds).
## Pour trouver ce qui coûte : « -- lueurs ames rochers brume lucioles marques batiments eau » coupe ces couches.
func _couper_les_couches_demandees() -> void:
	var dessin: Node = _scene.dessin
	for nom in OS.get_cmdline_user_args():
		match nom:
			# Session « jouable » : les rayons et le sol des quartiers illuminés.
			"quartiers":
				dessin._phares.visible = false
				dessin._quartiers.visible = false
			"lueurs":
				dessin._lueurs.visible = false
				dessin._cases_a_lueur.clear()
			"ames":
				dessin.ames.visible = false
				dessin.ames.set_process(false)
			"rochers":
				for enfant in dessin.get_children():
					if enfant is RochersFlottants:
						enfant.visible = false
						enfant.set_process(false)
			"horizon":
				_scene.horizon.visible = false
			"cascade":
				for enfant in dessin.get_children():
					if enfant is Cascade:
						enfant.visible = false
			"passeur":
				dessin.passeur.visible = false
				dessin.passeur.set_process(false)
			"brume":
				dessin._brume.visible = false
			"lucioles":
				for enfant in dessin.get_children():
					if enfant is CPUParticles2D:
						enfant.visible = false
			"batiments":
				dessin._batiments.visible = false
			"eau":
				dessin._eau.visible = false
			"sol":
				for carreau in dessin._carreaux_du_sol:
					(carreau["image"] as Sprite2D).visible = false
				dessin._vue_des_contours.get_parent().get_child(dessin._vue_des_contours.get_index() + 1).visible = false
			"contours":
				dessin._vue_des_contours.get_parent().get_child(dessin._vue_des_contours.get_index() + 1).visible = false
			"solseul":
				for carreau in dessin._carreaux_du_sol:
					(carreau["image"] as Sprite2D).visible = false
			"falaise":
				dessin._falaise.visible = false
			"vignette":
				_scene.vignette.visible = false


func _demarrer() -> void:
	_couper_les_couches_demandees()
	var dessin: Node = _scene.dessin
	for nom in ["_sol", "_eau", "_contours", "_lueurs", "_batiments", "_marques", "_malediction", "_traces"]:
		# Un calque qui n'existe plus (le sol est maintenant fait de carreaux) est ignoré, sans planter.
		var calque: Node2D = dessin.get(nom)
		if calque == null:
			continue
		_redessins[nom] = 0
		calque.draw.connect(func() -> void: _redessins[nom] += 1)
	_mesure_en_cours = true
	_derniere = Time.get_ticks_usec()


func _process(delta: float) -> bool:
	if _attente > 0:
		_attente -= 1
		# L'attente ne compte pas dans la première image mesurée.
		_derniere = Time.get_ticks_usec()
		return false
	if not _etapes.is_empty() and not _mesure_en_cours:
		var etape: Callable = _etapes.pop_front()
		etape.call()
		_attente = 20
		return false
	# « -- calme » : on attend que le fondu de la lumière et les rebonds des maisons du remplissage soient finis
	# (sans cela la mesure tombe dans l'animation qui suit la pose de toute la carte).
	if _mesure_en_cours and _temps.is_empty() and OS.get_cmdline_user_args().has("calme") \
			and (_scene.dessin._melange_de_lumiere < 1.0 or _scene.dessin.effets.a_des_batiments_animes()):
		_derniere = Time.get_ticks_usec()
		for nom in _redessins:
			_redessins[nom] = 0
		return false
	if _mesure_en_cours:
		var maintenant := Time.get_ticks_usec()
		_temps.append((maintenant - _derniere) / 1000.0)
		_derniere = maintenant
		if _temps.size() >= IMAGES_A_MESURER:
			_rapport()
			quit()
	return false


func _rapport() -> void:
	var trie := _temps.duplicate()
	trie.sort()
	var somme := 0.0
	for t in _temps:
		somme += t
	print("Images mesurées : ", _temps.size())
	print("Temps moyen d'une image : %.2f ms (%.0f i/s)" % [somme / _temps.size(), 1000.0 * _temps.size() / somme])
	print("Médiane %.2f ms ; 95e centile %.2f ms ; pire %.2f ms" % [trie[trie.size() / 2], trie[int(trie.size() * 0.95)], trie[trie.size() - 1]])
	print("Temps de script par image : %.2f ms" % (Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0))
	print("Appels de dessin : ", Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	print("Redessins pendant la mesure : ", _redessins)
