extends "res://outils/mesure_perf.gd"
## Outil de contrôle : comme mesure_perf.gd, mais sépare le temps passé dans les scripts, dans la
## préparation du rendu (processeur) et dans la carte graphique, et compte les appels de dessin
## en moyenne (pas seulement sur la dernière image).
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/mesure_detail.gd
## Options après « -- » : celles de mesure_perf.gd, plus « rafraichir » (chronomètre dessin.rafraichir()),
##   « sansdessin » (cache toute la carte), « sanshud » (cache l'interface), « arbre » (liste les nœuds).

var _script_ms: Array[float] = []
var _cpu_ms: Array[float] = []
var _gpu_ms: Array[float] = []
var _appels: Array[float] = []


func _demarrer() -> void:
	var arguments := OS.get_cmdline_user_args()
	if arguments.has("sansdessin"):
		_scene.dessin.visible = false
		_scene.dessin.process_mode = Node.PROCESS_MODE_DISABLED
	if arguments.has("sanshud"):
		for enfant in _scene.get_children():
			if enfant is CanvasLayer:
				enfant.visible = false
	if arguments.has("arbre"):
		_lister(_scene, 0)
	RenderingServer.viewport_set_measure_render_time(root.get_viewport_rid(), true)
	super()


func _lister(noeud: Node, niveau: int) -> void:
	if niveau > 2:
		return
	print("  ".repeat(niveau), noeud.name, " (", noeud.get_class(), ") enfants=", noeud.get_child_count(),
			" process=", noeud.is_processing())
	for enfant in noeud.get_children():
		_lister(enfant, niveau + 1)


## « -- parcouche » : cache tour à tour chaque enfant de la carte et note ce que l'image y gagne.
## « -- parhud » : pareil pour chaque panneau de l'interface.
var _couche := -2
var _calme := false
var _images_de_la_couche := 0
var _gpu_de_la_couche: Array[float] = []
var _appels_de_la_couche: Array[float] = []


func _nom_de_la_couche(noeud: Node) -> String:
	for proprietaire: Node in [_scene.dessin, _scene]:
		for propriete in proprietaire.get_property_list():
			if propriete["type"] == TYPE_OBJECT and proprietaire.get(propriete["name"]) == noeud:
				return propriete["name"]
	var script: Script = noeud.get_script()
	return noeud.get_class() + ("" if script == null else " " + script.resource_path.get_file())


func _mesurer_par_couche() -> bool:
	var dessin: Node = _parent_des_couches()
	var vue := root.get_viewport_rid()
	_images_de_la_couche += 1
	if _images_de_la_couche > 3:
		_gpu_de_la_couche.append(RenderingServer.viewport_get_measured_render_time_gpu(vue))
		_appels_de_la_couche.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	if _images_de_la_couche < 6:
		return false
	var nom := "TOUT" if _couche < 0 else _nom_de_la_couche(dessin.get_child(_couche))
	print("%-34s carte graphique %.2f ms ; appels %.0f" % [nom, _mediane(_gpu_de_la_couche), _mediane(_appels_de_la_couche)])
	if _couche >= 0:
		(dessin.get_child(_couche) as Node).set("visible", true)
	_couche += 1
	_images_de_la_couche = 0
	_gpu_de_la_couche.clear()
	_appels_de_la_couche.clear()
	if _couche >= dessin.get_child_count():
		return true
	if _couche >= 0:
		(dessin.get_child(_couche) as Node).set("visible", false)
	return false


func _process(delta: float) -> bool:
	# L'outil pose des centaines de bâtiments d'un coup : on attend la fin de leurs animations
	# de pose (jamais autant à la fois dans une vraie partie) avant de mesurer.
	if _mesure_en_cours and _attente > 0:
		return super(delta)
	if _mesure_en_cours and not _calme:
		# … et la fin des nuages de poussière (un émetteur de particules par bâtiment posé).
		if _scene.dessin.effets.a_des_batiments_animes() or _scene.dessin.effets.get_child_count() > 0:
			return false
		_calme = true
		_derniere = Time.get_ticks_usec()
		if OS.get_cmdline_user_args().has("etapes"):
			_chronometrer_les_etapes()
		if OS.get_cmdline_user_args().has("rafraichir"):
			# Ce que coûte un changement de la ville (un clic de construction, un mois qui passe).
			for i in 8:
				var depart := Time.get_ticks_usec()
				_scene.dessin.rafraichir()
				print("Rafraîchir la carte : %.1f ms" % ((Time.get_ticks_usec() - depart) / 1000.0))
		return false
	if _mesure_en_cours and (OS.get_cmdline_user_args().has("parcouche") or OS.get_cmdline_user_args().has("parhud")):
		return _mesurer_par_couche()
	if _mesure_en_cours:
		var vue := root.get_viewport_rid()
		# « rafraichir » : la ville change trois fois pendant la mesure (voir les images lentes).
		if OS.get_cmdline_user_args().has("rafraichir") and _temps.size() in [60, 120, 180]:
			_scene.dessin.rafraichir()
		# Les images lentes, une par une : pour voir à quoi elles correspondent.
		var duree := (Time.get_ticks_usec() - _derniere) / 1000.0
		if duree > 15.0:
			print("Image lente n° %d : %.1f ms" % [_temps.size(), duree])
		_script_ms.append(Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0)
		_cpu_ms.append(RenderingServer.viewport_get_measured_render_time_cpu(vue) + RenderingServer.get_frame_setup_time_cpu())
		_gpu_ms.append(RenderingServer.viewport_get_measured_render_time_gpu(vue))
		_appels.append(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	return super(delta)


func _rapport() -> void:
	super()
	var dessin: Node = _scene.dessin
	if OS.get_cmdline_user_args().has("photo"):
		root.get_texture().get_image().save_png("user://mesure_detail.png")
		print("Photo : ", ProjectSettings.globalize_path("user://mesure_detail.png"))
	print("État — météo « %s » ; feux %d ; crue %s ; bâtiments animés %s ; traces %s" % [
			dessin.meteo.sorte, _scene.ville.carte.cases.filter(func(c: Case) -> bool: return c.en_feu).size(),
			dessin._il_y_a_une_malediction, dessin.effets.a_des_batiments_animes(), dessin.effets.a_des_traces()])
	if OS.get_cmdline_user_args().has("noeuds"):
		var compte := {}
		_compter(dessin, compte)
		print("Nœuds de la carte : ", compte)
	print("Médianes — script %.2f ms ; rendu processeur %.2f ms ; carte graphique %.2f ms ; appels de dessin %.0f" % [
			_mediane(_script_ms), _mediane(_cpu_ms), _mediane(_gpu_ms), _mediane(_appels)])


func _mediane(valeurs: Array[float]) -> float:
	var trie := valeurs.duplicate()
	trie.sort()
	return trie[trie.size() / 2]


## Combien de nœuds de chaque sorte sous ce nœud (« -- noeuds »).
func _compter(noeud: Node, compte: Dictionary) -> void:
	var script: Script = noeud.get_script()
	var nom := noeud.get_class() if script == null else script.resource_path.get_file()
	if noeud is CPUParticles2D:
		nom += " actif" if (noeud as CPUParticles2D).emitting else " éteint"
	compte[nom] = int(compte.get(nom, 0)) + 1
	for enfant in noeud.get_children():
		_compter(enfant, compte)


## Le nœud dont on cache les enfants un par un : la carte, ou la couche d'interface la plus garnie.
func _parent_des_couches() -> Node:
	if not OS.get_cmdline_user_args().has("parhud"):
		return _scene.dessin
	var hud: Node = null
	for enfant in _scene.get_children():
		if enfant is CanvasLayer and (hud == null or enfant.get_child_count() > hud.get_child_count()):
			hud = enfant
	return hud


## « -- etapes » : ce que coûte chaque étape de dessin.rafraichir() (moyenne de 20 passages).
func _chronometrer_les_etapes() -> void:
	var d: Node = _scene.dessin
	var etapes := {
		"classes du sol": d._calculer_les_classes,
		"décor": func() -> void: d.decor = DecorDeLaVille.calculer(_scene.ville.carte),
		"décor éclairé": func() -> void: d._decor_eclaire = d._decor_et_jardins(),
		"fiches des bâtiments": func() -> void: d._dessin_des_batiments.preparer(d._ville, d._ordre, d.decor),
		"fumées": d.fumees.rafraichir,
		"recuire le sol": d._recuire_si_besoin,
		"effets": d.effets.synchroniser,
		"âmes errantes": d.ames.rafraichir,
		"âmes du fleuve": d.ames_du_fleuve.rafraichir,
		"arrivée des âmes": d.arrivee_des_ames.rafraichir,
		"TOUT": d.rafraichir,
	}
	for nom: String in etapes:
		var depart := Time.get_ticks_usec()
		for i in 20:
			(etapes[nom] as Callable).call()
		print("Étape %-22s %.2f ms" % [nom, (Time.get_ticks_usec() - depart) / 20000.0])
