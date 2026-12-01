extends "res://outils/capture_belle_ville.gd"
## Outil de contrôle (pas une partie du jeu) : le joueur automatique de `simuler_partie.gd` joue une vraie
## partie (mêmes règles, même plan), et on photographie sa ville à plusieurs moments (vue moyenne et
## vue large) : une ville peu développée, puis plus grande, avec ses quartiers servis et oubliés tels
## que la partie les a faits. Rien n'est sauvegardé.
##
## Utilisation (depuis godot/, avec une fenêtre, pas en --headless) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/capture_partie_jouee.gd -- <dossier>

const PlanDuJoueur := preload("res://outils/plan_du_joueur.gd")
## Les mois où l'on photographie.
const MOIS_PHOTOGRAPHIES: Array[int] = [8, 24, 48]

var _plan: Array = []
var _etape_du_plan: int = 0
var _prochaine_ferme: int = 0
var _hasard: Callable
var _mois_joues: int = 0


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var arguments := OS.get_cmdline_user_args()
	_dossier = arguments[0] if arguments.size() > 0 else "user://captures_partie"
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
	]
	for mois in MOIS_PHOTOGRAPHIES:
		var m: int = mois
		_etapes.append(func() -> void: _jouer_jusqu_a(m))
		_etapes.append(func() -> void: _attendre(150))
		# Dézoomer à fond (toute la carte), puis zoomer sur la ville : deux étapes, pour que le point
		# visé soit relu après le dézoom.
		_etapes.append(func() -> void: _molette(_point_de_case(_centre_de_la_ville()), false, 10))
		_etapes.append(func() -> void: _molette(_point_de_case(_centre_de_la_ville()), true, 6))
		_etapes.append(func() -> void: _ecarter_le_curseur())
		_etapes.append(func() -> void: _scene.commandes.centrer_sur(Affichage.centre_sol(_centre_de_la_ville().x, _centre_de_la_ville().y)))
		_etapes.append(func() -> void: _ecarter_le_curseur())
		_etapes.append(func() -> void: _attendre(60))
		_etapes.append(func() -> void: _capturer("mois_%d_moyenne" % m))
		_etapes.append(func() -> void: _molette(_point_de_case(_centre_de_la_ville()), false, 3))
		_etapes.append(func() -> void: _scene.commandes.centrer_sur(Affichage.centre_sol(_centre_de_la_ville().x, _centre_de_la_ville().y)))
		_etapes.append(func() -> void: _attendre(30))
		_etapes.append(func() -> void: _capturer("mois_%d_large" % m))
		_etapes.append(func() -> void: _dire_les_etats(m))
	_etapes.append(func() -> void: quit())


## Le joueur automatique, mois par mois (copie de la boucle de simuler_partie.gd).
func _jouer_jusqu_a(mois_vise: int) -> void:
	var ville := _scene.ville
	ville.cadenas_ignores = true # outil d'image : pas de cadenas (REGLES.md, 18)
	while _mois_joues < mois_vise:
		_mois_joues += 1
		var reserve := ReglesDepenses.entretien_du_mois(ville) + 30
		var cout_ferme := ReglesVille.cout_de("ferme")
		var assez_de_bras: bool = ReglesMainDOeuvre.travailleurs_disponibles(ville) >= 6 + ReglesMainDOeuvre.bilan(ville)["utilises"]
		while _prochaine_ferme < PlanDuJoueur.fermes().size() and ville.tresor > cout_ferme + reserve and assez_de_bras \
				and ReglesTemps.production_du_mois(ville) < ReglesTemps.consommation_du_mois(ville) * 1.25 + 10:
			var f: Array = PlanDuJoueur.fermes()[_prochaine_ferme]
			_prochaine_ferme += 1
			if ReglesVille.construire(ville, "ferme", f[0], f[1]).ok:
				ReglesMainDOeuvre.repartir(ville)
				assez_de_bras = false
		if ReglesDepenses.tribut_en_approche(ville.date) and ville.date.an >= 1:
			reserve += ReglesDepenses.tribut_prevu(ville)
		while _etape_du_plan < _plan.size():
			var p: Array = _plan[_etape_du_plan]
			var res := ReglesVille.peut_construire(ville, p[0], p[1], p[2])
			if res.raison == Resultat.FONDS_INSUFFISANTS or ville.tresor - ReglesVille.cout_de(p[0]) < reserve:
				break
			if res.ok:
				ReglesVille.construire(ville, p[0], p[1], p[2])
			_etape_du_plan += 1
		ReglesTemps.passer_un_mois(ville, _hasard)
	_scene.dessin.rafraichir()
	_scene.rafraichir_l_interface()


func _centre_de_la_ville() -> Vector2i:
	var somme := Vector2.ZERO
	var n := 0
	var carte := _scene.ville.carte
	for i in carte.cases.size():
		if carte.cases[i].maison != null:
			somme += Vector2(i % carte.largeur, i / carte.largeur)
			n += 1
	return Vector2i(somme / maxi(n, 1)) if n > 0 else Vector2i(24, 24)


func _dire_les_etats(mois: int) -> void:
	var compte := {}
	if _scene.dessin.get("lumiere") == null:
		print("MOIS ", mois, " ames ", ReglesMaisons.population(_scene.ville))
		return
	for etat in _scene.dessin.lumiere.etats.values():
		compte[etat] = compte.get(etat, 0) + 1
	print("MOIS ", mois, " ames ", ReglesMaisons.population(_scene.ville), " etats ", compte)
