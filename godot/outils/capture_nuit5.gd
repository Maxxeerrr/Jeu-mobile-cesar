extends "res://outils/capture_hud.gd"
## Outil de contrôle (pas une partie du jeu), nuit 5 : le HUD refait, le parchemin du Roi, la fenêtre des
## finances et les alertes, en pleine partie (le joueur automatique joue jusqu'au mois 40). Rien n'est sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1280x720 -s outils/capture_nuit5.gd -- <dossier>


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_nuit5"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_plan = PlanDuJoueur.plan()
	_hasard = Hasard.du_jeu()
	seed(7)
	_etapes = [
		# Audit PC : la taille de l'interface à photographier (2e argument : petite, moyenne, grande ; grande par défaut).
		func() -> void: root.content_scale_factor = Affichage.echelle_pour(arguments[1] if arguments.size() > 1 else "grande", float(root.size.y)),
		func() -> void: _scene.ranger(),
		func() -> void: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _scene.changer_la_vitesse("pause"),
		# Assez d'or pour que le joueur automatique ne fasse jamais faillite (les photos doivent montrer une partie).
		func() -> void: _scene.ville.tresor += 30000,
		func() -> void: _jouer_jusqu_a(40),
		func() -> void: _scene.commandes.centrer_sur(Affichage.centre_sol(_centre_de_la_ville().x, _centre_de_la_ville().y)),
		func() -> void: _scene.passer_un_mois(),
		# Le vrai parchemin de l'année (s'il s'est ouvert) cacherait les photos suivantes.
		func() -> void: _scene.edit_du_roi.tout_effacer(),
		func() -> void: _scene.changer_la_vitesse("pause"),
		func() -> void: _attendre(30),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _capturer_et_verifier("hud"),
		func() -> void: _faire_des_ruines(),
		func() -> void: _attendre(20),
		func() -> void: _capturer_et_verifier("ruines_et_marques"),
		func() -> void: _scene.ouvrir_les_alertes(),
		func() -> void: _attendre(20),
		func() -> void: _capturer_et_verifier("fenetre_des_alertes"),
		func() -> void: _scene.fenetre_des_alertes.fermer(),
		func() -> void: _attendre(20),
		func() -> void: _scene.alertes.action_demandee.emit("ruines"),
		func() -> void: _attendre(20),
		func() -> void: _capturer_et_verifier("fenetre_des_ruines"),
		func() -> void: _scene.ruines_a_rebatir.fermer(),
		func() -> void: _scene.reconstruire_les_ruines(),
		func() -> void: _attendre(10),
		func() -> void: print("ruines après « Reconstruire » : ", _scene.ville.ruines.size()),
		func() -> void: _scene.changer_la_vitesse("x1"),
		func() -> void: _touche(KEY_F),
		func() -> void: _attendre(20),
		func() -> void: _capturer_et_verifier("finances"),
		func() -> void: print("vitesse pendant les finances : ", _scene._vitesse),
		func() -> void: _touche(KEY_ESCAPE),
		func() -> void: _attendre(20),
		func() -> void: print("vitesse après les finances : ", _scene._vitesse),
		func() -> void: _scene.montrer_le_parchemin(AnnoncesDuRegne.exemple_de_jugement()),
		func() -> void: _scene.montrer_le_parchemin(AnnoncesDuRegne.nouveau_decret(_scene.ville.decret, _scene.ville)),
		func() -> void: _attendre(30),
		func() -> void: _capturer_et_verifier("parchemin_jugement"),
		func() -> void: print("vitesse pendant le parchemin : ", _scene._vitesse),
		func() -> void: _touche(KEY_ESCAPE),
		func() -> void: _attendre(30),
		func() -> void: _capturer_et_verifier("parchemin_decret"),
		func() -> void: _touche(KEY_ESCAPE),
		func() -> void: _attendre(20),
		func() -> void: print("vitesse après : ", _scene._vitesse),
		# L'offrande d'or (le trésor est gonflé plus haut : elle est toujours possible ici).
		func() -> void: _scene.ville.derniere_demande = "",
		func() -> void: ReglesDemandes.annoncer(_scene.ville, func() -> float: return 0.999),
		func() -> void: _scene.montrer_le_parchemin(AnnoncesDuRegne.nouvelle_demande(_scene.ville)),
		func() -> void: _attendre(30),
		func() -> void: _capturer_et_verifier("parchemin_demande"),
		func() -> void: _touche(KEY_ESCAPE),
		func() -> void: _scene.rafraichir_l_interface(),
		func() -> void: _attendre(20),
		func() -> void: _capturer_et_verifier("objectifs_avec_demande"),
		func() -> void: _scene.ouvrir_les_objectifs(),
		func() -> void: _attendre(20),
		func() -> void: _capturer_et_verifier("fenetre_des_objectifs"),
		func() -> void: _scene.fenetre_des_objectifs.fermer(),
		func() -> void: _attendre(20),
		# Nouvelles terres : la fenêtre, puis la carte vue de loin après un achat.
		func() -> void: _scene.ouvrir_les_terres(),
		func() -> void: _attendre(20),
		func() -> void: _capturer_et_verifier("terres_du_roi"),
		func() -> void: _scene.acheter_une_terre("est"),
		func() -> void: _scene.fenetre_des_terres.fermer(),
		func() -> void: _attendre(20),
		func() -> void: _scene.commandes.zoomer_autour_de(_scene.commandes.zoom_pour_voir(Affichage.taille_du_monde(64, 64).y, 1.0), root.get_visible_rect().size / 2.0),
		func() -> void: _attendre(20),
		func() -> void: _capturer_et_verifier("carte_avec_une_terre"),
		# La fenêtre des options (la même que sur l'écran de titre).
		func() -> void: _scene._ouvrir_les_options(),
		func() -> void: _attendre(20),
		func() -> void: _capturer_et_verifier("options"),
		func() -> void: quit(),
	]


## Trois services près du centre disparaissent comme sous un imprévu (pour voir l'alerte et les marques rouges).
func _faire_des_ruines() -> void:
	var ville := _scene.ville
	var centre := _centre_de_la_ville()
	var faites := 0
	for rayon in range(0, 12):
		for dy in range(-rayon, rayon + 1):
			for dx in range(-rayon, rayon + 1):
				var p := centre + Vector2i(dx, dy)
				var c := ReglesCarte.lire_case(ville.carte, p.x, p.y)
				if faites < 3 and c != null and c.batiment not in [Case.AUCUN_BATIMENT, "route", "parcelle"] and not _scene.ville.ruines.has(p):
					var id := c.batiment
					if ReglesVille.demolir(ville, p.x, p.y).ok:
						_scene.ville.ruines[p] = id
						faites += 1
	ville.historique.clear()
	_scene.dessin.rafraichir()
	_scene.rafraichir_l_interface()
