extends "res://outils/capture_belle_ville.gd"
## Outil de contrôle (pas une partie du jeu) : les cartes d'annonce des temps forts du règne (mission 2,
## 2026-11-22) : début du règne, premier décret, décret tenu (le sceau qui tombe), décret raté, étage du Colosse
## bâti, puis « Voir le Colosse ». `avant` coupe les cartes (le journal reprend ses bulles, comme avant).
##
## Rien n'est sauvegardé : la vraie partie et les réglages du joueur ne sont jamais touchés.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_temps_forts.gd -- <dossier> [avant]

var _avant := false


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false # ne jamais toucher à la vraie partie
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0]
	_avant = arguments.size() > 1 and arguments[1] == "avant"
	DirAccess.make_dir_recursive_absolute(_dossier)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 40
	_etapes = [
		func() -> void: if _scene.tutoriel.visible: _cliquer_bouton(_scene.tutoriel._bouton_quitter),
		func() -> void: _couper_si_avant(),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _attendre(60),
		func() -> void: _capturer("1_debut_du_regne"),
		# Fin de l'an 1 : le premier décret.
		func() -> void: _fermer_tout(),
		func() -> void: _scene.ville.date = DateJeu.new(1, 12),
		func() -> void: _scene.passer_un_mois(),
		func() -> void: _attendre(50),
		func() -> void: _capturer("2_premier_decret"),
		# Fin de l'an 2 : décret tenu (Silence), sceau apposé, puis le décret de l'an 3.
		func() -> void: _fermer_tout(),
		func() -> void: _preparer("silence", DateJeu.new(2, 12)),
		func() -> void: _scene.passer_un_mois(),
		func() -> void: _attendre(14),
		func() -> void: _capturer("3a_sceau_qui_tombe"),
		func() -> void: _attendre(50),
		func() -> void: _capturer("3b_decret_tenu"),
		func() -> void: _fermer_la_carte(),
		func() -> void: _attendre(30),
		func() -> void: _capturer("3c_decret_de_l_an_3"),
		# Fin de l'an 3 : décret raté (Gardiens).
		func() -> void: _fermer_tout(),
		func() -> void: _preparer("gardiens", DateJeu.new(3, 12)),
		func() -> void: _scene.passer_un_mois(),
		func() -> void: _attendre(60),
		func() -> void: _capturer("4_decret_rate"),
		# Un étage du Colosse, puis « Voir le Colosse ».
		func() -> void: _fermer_tout(),
		func() -> void: _scene.ville.tresor = 9000,
		func() -> void: _scene.batir_l_etage_du_colosse(),
		func() -> void: _attendre(60),
		func() -> void: _capturer("5_etage_du_colosse"),
		func() -> void: _cliquer_l_action(),
		func() -> void: _attendre(40),
		func() -> void: _capturer("6_voir_le_colosse"),
		# Le tout premier sacrifice approche (an 2, mois 9) : la déclaration expliquée.
		func() -> void: _fermer_tout(),
		func() -> void: _scene.ville.date = DateJeu.new(2, 8),
		func() -> void: _scene.ville.decret = DonneesDecrets.AUCUN,
		func() -> void: _scene.passer_un_mois(),
		func() -> void: _attendre(50),
		func() -> void: _capturer("6b_premier_sacrifice"),
		# Le trésor passe sous zéro : la carte de la dette.
		func() -> void: _fermer_tout(),
		func() -> void: _scene.ville.tresor = -350,
		func() -> void: _scene.passer_un_mois(),
		func() -> void: _attendre(50),
		func() -> void: _capturer("6c_entree_en_dette"),
		# En cours d'année : « Silence » est rompu par un bassin posé (la carte le dit, la miniature est barrée).
		func() -> void: _fermer_tout(),
		func() -> void: _preparer("silence", DateJeu.new(5, 3)),
		func() -> void: _scene.rafraichir_l_interface(),
		func() -> void: _poser_un_bassin(),
		func() -> void: _scene.rafraichir_l_interface(),
		func() -> void: _attendre(50),
		func() -> void: _capturer("7_decret_plus_rempli"),
		# Un palier atteint, sur une vraie ville (celle de capture_belle_ville) : la carte, et l'onde de lumière.
		func() -> void: _fermer_tout(),
		func() -> void: _scene.ville.decret = DonneesDecrets.AUCUN,
		func() -> void: _composer(),
		func() -> void: _attendre(60),
		func() -> void: _scene.commandes.regarder(Affichage.centre_sol(CENTRE.x, CENTRE.y), 1.6),
		func() -> void: _ecarter_le_curseur(),
		func() -> void: _attendre(20),
		func() -> void: _scene.ville.palier = 1,
		func() -> void: _scene._celebrer_le_palier(1),
		func() -> void: if _scene.proclamation != null: _scene.proclamation.annoncer(AnnoncesDuRegne.palier_atteint(1, _scene.ville)),
		func() -> void: _attendre(45),
		func() -> void: _capturer("8_palier_atteint"),
		func() -> void: _attendre(30),
		func() -> void: _capturer("9_onde_du_palier"),
		# La frise des sceaux du panneau des objectifs, et la bulle d'une pastille au survol.
		func() -> void: _fermer_tout(),
		func() -> void: _scene.rafraichir_l_interface(),
		func() -> void: _attendre(10),
		func() -> void: _survoler_la_frise(1),
		func() -> void: _attendre(10),
		func() -> void: _capturer("10_bulle_de_la_frise"),
		func() -> void: quit(),
	]


func _couper_si_avant() -> void:
	if _scene.ecran_titre != null and _scene.ecran_titre.visible:
		_scene._fermer_l_ecran_titre()
	_scene.changer_la_vitesse("pause")
	if not _avant:
		# Sans sauvegarde, la scène ne sait pas que c'est une vraie partie neuve : la carte du début est posée ici.
		_scene.proclamation.annoncer(AnnoncesDuRegne.debut_de_regne())
	if _avant:
		_scene.proclamation.tout_effacer()
		_scene.proclamation.visible = false
		_scene.proclamation = null
		# Avant la mission 2, le but du règne était une bulle du journal.
		_scene.journal.ajouter(SceneJeu.message_du_debut_de_regne(), Journal.GRAVITE_INFO, "An 1, mois 1")


func _fermer_tout() -> void:
	if _scene.proclamation != null:
		_scene.proclamation.tout_effacer()


func _fermer_la_carte() -> void:
	if _scene.proclamation != null:
		_scene.proclamation.fermer()


func _preparer(decret: String, date: DateJeu) -> void:
	var ville := _scene.ville
	ville.date = date
	ville.decret = decret
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	ville.tresor = 6000


## Un bassin sur la première case libre près du milieu de la carte (les cadenas sont levés pour l'outil).
func _poser_un_bassin() -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true
	var milieu := Vector2i(ville.carte.largeur / 2, ville.carte.hauteur / 2)
	for rayon in range(0, 20):
		for dy in range(-rayon, rayon + 1):
			for dx in range(-rayon, rayon + 1):
				var p := milieu + Vector2i(dx, dy)
				if ReglesVille.construire(ville, "bassin", p.x, p.y).ok:
					return


## Met la souris sur la pastille `rang` (0 : l'an 2) de la frise du panneau des objectifs.
func _survoler_la_frise(rang: int) -> void:
	var frise := _scene.objectifs.find_child("FriseDesSceaux", true, false) as Control
	if frise == null:
		return
	var r := frise.get_global_rect()
	var pas := r.size.x / FriseDesSceaux.nombre_d_annees()
	_bouger(r.position + Vector2(pas * (rang + 0.5), r.size.y / 2.0))


func _cliquer_l_action() -> void:
	if _scene.proclamation == null:
		return
	var bouton := _scene.proclamation.find_child("Action", true, false) as Control
	if bouton != null:
		_cliquer_bouton(bouton)
