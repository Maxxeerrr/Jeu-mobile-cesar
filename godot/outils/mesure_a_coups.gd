extends "res://outils/mesure_perf.gd"
## Outil de contrôle (2026-11-21, retour du premier testeur : baisses d'images aux montées de niveau
## et au déblaiement des rochers). Remplit la carte comme mesure_perf.gd, puis provoque chaque
## « à-coup » plusieurs fois et chronomètre : le script (dessin.rafraichir(), la sauvegarde) et les
## 3 images qui suivent (le dessin du sol recuit, entre autres).
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/mesure_a_coups.gd

const ESSAIS: int = 6
var _cas: Array[String] = ["rien", "sauvegarde", "rafraichir_sans_changement", "montee_de_niveau", "deblaiement", "pose_d_un_puits", "pose_comme_le_joueur", "mois_d_un_coup", "mois_etale"]
var _rapport_des_cas: Dictionary = {}
var _file: Array = []
var _apres: Array[float] = []
var _cas_en_cours := ""
var _script_ms := 0.0
var _images_restantes := 0
var _derniere_image := 0


func _initialize() -> void:
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps = 0
	SceneJeu.sauvegarde_active = false
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void: _remplir_la_carte(),
		func() -> void: _ajouter_des_rochers(),
		func() -> void: _preparer(),
	]


## Garde des rochers à déblayer : remet du rocher sur quelques cases vides.
func _ajouter_des_rochers() -> void:
	var carte := _scene.ville.carte
	var n := 0
	for c in carte.cases:
		if n >= ESSAIS * 2:
			break
		if c.batiment == Case.AUCUN_BATIMENT and c.terrain == "herbe":
			c.terrain = DonneesCarte.TERRAIN_ROCHER
			n += 1
	_scene.dessin.rafraichir()


func _preparer() -> void:
	for cas in _cas:
		_rapport_des_cas[cas] = {"script": [], "image_max": []}
		for i in ESSAIS:
			_file.append(cas)
	_derniere_image = Time.get_ticks_usec()


func _process(delta: float) -> bool:
	if _attente > 0:
		_attente -= 1
		_derniere_image = Time.get_ticks_usec()
		return false
	if not _etapes.is_empty():
		_etapes.pop_front().call()
		_attente = 20
		return false
	var maintenant := Time.get_ticks_usec()
	var image_ms := (maintenant - _derniere_image) / 1000.0
	_derniere_image = maintenant
	if _images_restantes > 0:
		_apres.append(image_ms)
		_images_restantes -= 1
		if _images_restantes == 0:
			_rapport_des_cas[_cas_en_cours]["script"].append(_script_ms)
			_rapport_des_cas[_cas_en_cours]["image_max"].append(_apres.max())
			if not _rapport_des_cas[_cas_en_cours].has("images"):
				_rapport_des_cas[_cas_en_cours]["images"] = []
			_rapport_des_cas[_cas_en_cours]["images"].append(_apres.duplicate())
			_attente = 10
		return false
	if _file.is_empty():
		_ecrire_le_rapport()
		quit()
		return false
	_cas_en_cours = _file.pop_front()
	var debut := Time.get_ticks_usec()
	_provoquer(_cas_en_cours)
	_script_ms = (Time.get_ticks_usec() - debut) / 1000.0
	_apres.clear()
	_images_restantes = 8
	_derniere_image = Time.get_ticks_usec()
	return false


func _provoquer(cas: String) -> void:
	var ville := _scene.ville
	match cas:
		"rien":
			pass
		"sauvegarde":
			Stockage.ecrire(ville, "user://mesure_a_coups.json")
		"rafraichir_sans_changement":
			_scene.dessin.rafraichir()
		"montee_de_niveau":
			for c in ville.carte.cases:
				if c.maison != null and c.maison.niveau == "tente":
					c.maison.niveau = "maison"
					break
			_scene.dessin.rafraichir()
		"deblaiement":
			for y in ville.carte.hauteur:
				for x in ville.carte.largeur:
					if ReglesVille.est_un_rocher_a_deblayer(ville, x, y):
						ReglesVille.demolir(ville, x, y)
						_scene.dessin.rafraichir()
						return
		"pose_d_un_puits":
			# Comme pour la pose du joueur : un puits démoli puis reposé (la carte peut être pleine).
			for y in ville.carte.hauteur:
				for x in ville.carte.largeur:
					if ReglesCarte.lire_case(ville.carte, x, y).batiment == "puits":
						ReglesVille.demolir(ville, x, y)
						if ReglesVille.construire(ville, "puits", x, y).ok:
							_scene.dessin.rafraichir()
							_scene.rafraichir_l_interface()
							return
		# Session « jouable » (G10) : la pose telle que le joueur la fait (le rafraîchissement étalé sur 3 images).
		"pose_comme_le_joueur":
			# La carte est pleine : on démolit un puits et on le repose (la pose rafraîchit comme celle du joueur).
			for y in ville.carte.hauteur:
				for x in ville.carte.largeur:
					if ReglesCarte.lire_case(ville.carte, x, y).batiment == "puits":
						ReglesVille.demolir(ville, x, y)
						if ReglesVille.construire(ville, "puits", x, y).ok:
							_scene._rafraichir_en_trois_images()
							return
		"mois_d_un_coup":
			_scene.passer_un_mois()
		"mois_etale":
			# Le premier morceau (la simulation) seulement : le reste vient dans les images suivantes.
			_scene._vitesse = "x1"
			_scene._au_top_d_horloge()


func _ecrire_le_rapport() -> void:
	print("\n%-28s %14s %22s" % ["cas", "script (ms)", "pire des 6 images après (ms)"])
	for cas in _cas:
		var r: Dictionary = _rapport_des_cas[cas]
		print("%-28s %14.1f %22.1f" % [cas, _mediane(r["script"]), _mediane(r["image_max"])])
	# Le mois étalé et la pose du joueur, image par image (médiane de chaque rang) : où tombe le travail.
	for cas_etale in ["mois_etale", "pose_comme_le_joueur"]:
		var series: Array = _rapport_des_cas[cas_etale].get("images", [])
		if not series.is_empty():
			var rangs: Array[String] = []
			for k in (series[0] as Array).size():
				var valeurs := []
				for serie in series:
					valeurs.append(serie[k])
				rangs.append("%.0f" % _mediane(valeurs))
			print("%s, image par image (ms) : " % cas_etale, ", ".join(rangs))


func _mediane(valeurs: Array) -> float:
	if valeurs.is_empty():
		return 0.0
	var triees := valeurs.duplicate()
	triees.sort()
	return float(triees[triees.size() / 2])
