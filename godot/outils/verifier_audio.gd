extends "res://outils/capture.gd"
## Outil de contrôle (mission audio, pas une partie du jeu) : joue la vraie scène avec une fenêtre et
## vérifie que les sons partent au bon moment : morceau de l'écran titre puis de la ville (calme,
## crise immédiate, fin de crise à la fin du morceau), sélection d'une case, fenêtre, repos, étage du Colosse, mois qui passent ; mesure le temps
## par image avec le son en marche. Ne touche pas à la vraie partie (sauvegarde coupée).
## Utilisation (depuis godot/) :
##   Godot_v4.7.1-stable_win64_console.exe -s outils/verifier_audio.gd

const CASE := Vector2i(20, 20)

var _bilan: Array[String] = []
var _erreurs: int = 0
var _temps_des_images: Array[float] = []
var _mesurer: bool = false
var _avant: int = 0


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	_dossier = "user://verifier_audio"
	var sans_son := OS.get_cmdline_user_args().has("--sans-son")
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void:
			_scene.sons.coupe = sans_son
			_scene.sons._appliquer()
			if sans_son:
				_scene.sons.tout_arreter()
			_cliquer_bouton(_scene.tutoriel._bouton_quitter)
			_scene.ecran_titre.montrer(true, _scene.get_viewport().get_visible_rect().size, ""),
		func() -> void: _attendre_images(40),
		func() -> void: _verifier("thème de l'écran titre", _scene.sons._musique.theme == Musique.THEME_TITRE),
		func() -> void: _verifier("morceau de l'écran titre", _scene.sons._musique.piste == "piste_titre" and _scene.sons._musique._lecteurs[_scene.sons._musique._actif].playing),
		func() -> void: _scene._fermer_l_ecran_titre(),
		func() -> void: _attendre_images(30),
		func() -> void: _verifier("thème de la ville", _scene.sons._musique.theme == Musique.THEME_VILLE),
		func() -> void: _verifier("morceau calme au début (palier %d)" % _scene.ville.palier, _scene.ville.palier > 0 or _scene.sons._musique.piste == "piste_calme"),
		func() -> void:
			_scene.sons.regler_l_humeur(Musique.HUMEUR_CRISE),
		func() -> void: _verifier("la crise arrive tout de suite", _scene.sons._musique.piste == "piste_crise"),
		func() -> void:
			_scene.sons.regler_l_humeur(Musique.HUMEUR_VIE),
		func() -> void: _verifier("la fin de la crise attend la fin du morceau", _scene.sons._musique.piste == "piste_crise" and _scene.sons._musique.humeur == Musique.HUMEUR_VIE),
		func() -> void: _verifier("vent et fleuve en marche", _scene.sons._ambiance._nappes.all(func(l: AudioStreamPlayer) -> bool: return l.playing)),
		func() -> void: _poser(),
		func() -> void: _scene.cliquer_la_carte(_ecran_de(CASE)),
		func() -> void: _verifier_le_son("sélection d'un service", "selection_service"),
		func() -> void: _cliquer_bouton(_scene.fiche._bouton_repos),
		func() -> void: _verifier_le_son("mise au repos", "repos"),
		func() -> void: _cliquer_bouton(_scene.fiche._bouton_repos),
		func() -> void: _verifier_le_son("réveil", "reveil"),
		func() -> void: _scene.ouvrir_le_menu(),
		func() -> void: _verifier_le_son("fenêtre qui s'ouvre", "fenetre_ouvre"),
		func() -> void: _scene.reprendre(),
		func() -> void: _verifier_le_son("fenêtre qui se ferme", "fenetre_ferme"),
		func() -> void:
			_scene.ville.sceaux = _scene.ville.etages_du_colosse + 1
			_scene.batir_l_etage_du_colosse(),
		func() -> void: _attendre_images(10),
		func() -> void: _verifier("motif du Colosse", _scene.sons._musique._motif.playing and _scene.sons._musique._motif.stream != null
				and String(_scene.sons._musique._motif.stream.resource_path).ends_with("motif_colosse.wav")),
		func() -> void: _mois(12 - _scene.ville.date.mois + 1),
		func() -> void: _verifier("on est au mois 1", _scene.ville.date.mois == 1),
		func() -> void: _verifier_le_son("nouvelle année", "nouvel_an"),
		func() -> void:
			_mesurer = true
			_avant = Time.get_ticks_usec(),
		func() -> void: _attendre_images(600),
		func() -> void: _finir(),
	]


func _process(delta: float) -> bool:
	if _mesurer:
		var maintenant := Time.get_ticks_usec()
		_temps_des_images.append((maintenant - _avant) / 1000.0)
		_avant = maintenant
	return super(delta)


func _poser() -> void:
	_scene.ville.tresor = 100000
	_scene.ville.main_d_oeuvre_ignoree = true
	_scene.ville.cadenas_ignores = true
	ReglesVille.construire(_scene.ville, "marche", CASE.x, CASE.y)
	_scene.dessin.rafraichir()
	_scene.rafraichir_l_interface()


## Un point de l'écran au centre de la case (l'inverse de `ecran_vers_monde`).
func _ecran_de(case_: Vector2i) -> Vector2:
	var c = _scene.commandes
	return (Affichage.centre_sol(case_.x, case_.y) - c._defilement) * c._zoom + c._zone.position


func _mois(n: int) -> void:
	for i in n:
		_scene.passer_un_mois()


func _verifier_le_son(quoi: String, nom: String) -> void:
	var depart := float(_scene.sons._dernier_depart.get(nom, -100.0))
	if depart < 0.0:
		print("  (jamais joué : %s ; joués : %s)" % [nom, _scene.sons._dernier_depart.keys()])
	_verifier(quoi + " (« %s »)" % nom, Time.get_ticks_msec() / 1000.0 - depart < 2.0)


func _verifier(quoi: String, ok: bool) -> void:
	_bilan.append(("OK      " if ok else "ÉCHEC   ") + quoi)
	if not ok:
		_erreurs += 1


func _finir() -> void:
	_temps_des_images.sort()
	var mediane: float = _temps_des_images[_temps_des_images.size() / 2] if not _temps_des_images.is_empty() else 0.0
	var pire: float = _temps_des_images.back() if not _temps_des_images.is_empty() else 0.0
	print("\n=== Vérification audio ===")
	for ligne in _bilan:
		print(ligne)
	print("Temps par image, son en marche : médiane %.1f ms, pire %.1f ms (%d images)" % [mediane, pire, _temps_des_images.size()])
	print("%d échec(s)" % _erreurs)
	_scene.sons.tout_arreter()
	_etapes = [func() -> void: quit(1 if _erreurs > 0 else 0)]
