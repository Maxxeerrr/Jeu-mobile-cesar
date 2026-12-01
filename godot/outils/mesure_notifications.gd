extends SceneTree
## Outil de contrôle (pas une partie du jeu) : combien de choses « poppent » à l'écran pendant une partie.
##
## Le joueur automatique (plan de simuler_partie.gd) joue un règne entier dans la vraie scène, au rythme de
## la vitesse ×2 (un mois toutes les 7,5 s de jeu, images de 1/60 s). À chaque image, on compte ce qui est
## affiché par-dessus la ville : pastilles du journal, carte d'annonce, alertes. À la fin, une rafale
## artificielle (30 messages et 5 cartes d'un coup) vérifie le plafond même dans le pire cas.
## Rien n'est sauvegardé.
##
## Utilisation (depuis godot/) :
##   Godot_v4.7.1-stable_win64_console.exe --headless --fixed-fps 60 -s outils/mesure_notifications.gd
## Options (après --) : --mois N (défaut 120), --detail (une ligne par mois).

const PlanDuJoueur := preload("res://outils/plan_du_joueur.gd")
const IMAGES_PAR_MOIS: int = 450

var _scene: SceneJeu
var _images := 0
var _mois_joues := 0
var _mois_voulus := 120
var _detail := false
var _plan: Array = []
var _etape_du_plan := 0
var _prochaine_ferme := 0
var _deja_vues: Dictionary = {}
var _rafale_lancee := false
var _fin_de_la_rafale := -1

# Les mesures.
var _max_pops := 0
var _max_pastilles := 0
var _max_alertes := 0
var _images_comptees := 0
var _histogramme: Dictionary = {}
var _pops_par_annee: Dictionary = {}
var _messages_par_annee: Dictionary = {}
var _cartes_par_annee: Dictionary = {}
var _max_pops_rafale := 0
var _messages_avant := 0
var _derniere_carte: Object = null
## Les pastilles apparues, par sorte (début de leur texte).
var _sortes: Dictionary = {}


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	var args := OS.get_cmdline_user_args()
	for i in args.size():
		if args[i] == "--mois" and i + 1 < args.size():
			_mois_voulus = int(args[i + 1])
		if args[i] == "--detail":
			_detail = true
	_plan = PlanDuJoueur.plan()
	seed(7)
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)


func _process(_delta: float) -> bool:
	_images += 1
	if _images == 5:
		if _scene.tutoriel.visible:
			_scene._tuto_quitter()
		_scene.ville.cadenas_ignores = true
		# Le temps « passe » (les cartes et les pastilles s'écoulent), mais c'est l'outil qui fait les mois.
		_scene.changer_la_vitesse("x2")
		_scene._horloge.stop()
	if _images < 5:
		return false
	if not _rafale_lancee:
		if _images % IMAGES_PAR_MOIS == 0:
			if _mois_joues >= _mois_voulus or _scene.ville.fin != DonneesScenario.FIN_AUCUNE:
				_lancer_la_rafale()
			else:
				_jouer_un_mois()
	_compter()
	if _rafale_lancee and _images >= _fin_de_la_rafale:
		_bilan()
		return true
	return false


## Le joueur automatique (copie de capture_partie_jouee.gd), puis la scène fait passer le mois.
func _jouer_un_mois() -> void:
	var ville := _scene.ville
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
	# Un étage du Colosse dès qu'il se paie (comme un joueur attentif).
	if ReglesColosse.peut_batir_l_etage(ville):
		_scene.batir_l_etage_du_colosse()
	var an := ville.date.an
	var dernier: Variant = _scene.journal.messages[-1] if not _scene.journal.messages.is_empty() else null
	_scene.passer_un_mois()
	# Les nouveaux messages : ceux d'après le dernier connu (le journal n'en garde que 40).
	var nouveaux := 0
	for i in range(_scene.journal.messages.size() - 1, -1, -1):
		if dernier != null and is_same(_scene.journal.messages[i], dernier):
			break
		nouveaux += 1
	_messages_par_annee[an] = int(_messages_par_annee.get(an, 0)) + nouveaux
	if ville.date.mois == 1:
		print("An %d : %d âmes, %d alertes, trésor %d" % [ville.date.an, ReglesMaisons.population(ville), _scene.alertes.nombre(), ville.tresor])
	if _detail:
		print("An %d mois %d : %d âmes, %d messages au journal, %d alertes" % [ville.date.an, ville.date.mois,
				ReglesMaisons.population(ville), _scene.journal.messages.size() - _messages_avant, _scene.alertes.nombre()])


## Le pire cas : 30 messages de toutes gravités et 5 cartes d'annonce dans la même image.
func _lancer_la_rafale() -> void:
	_rafale_lancee = true
	_fin_de_la_rafale = _images + 60 * 40
	var gravites := [Journal.GRAVITE_DANGER, Journal.GRAVITE_ATTENTION, Journal.GRAVITE_BON, Journal.GRAVITE_INFO]
	for i in 30:
		_scene.journal.ajouter("Rafale d'essai n° %d" % i, gravites[i % 4], "An 9, mois 9")
	for i in 5:
		_scene.proclamation.annoncer(AnnoncesDuRegne.etage_bati(0))
	print("Rafale : 30 messages et 5 cartes d'un coup.")


func _pastilles_visibles() -> int:
	var n := 0
	for p: Dictionary in _scene.journal._pastilles:
		var noeud := p["noeud"] as Control
		if is_instance_valid(noeud) and noeud.visible and noeud.modulate.a > 0.01:
			n += 1
			# Une pastille regroupée (« ×2 ») garde son id dans la file : on ne la compte qu'une fois.
			var id: int = int(p["id"]) if p.has("id") else noeud.get_instance_id()
			if not _deja_vues.has(id):
				_deja_vues[id] = true
				var an := _scene.ville.date.an
				_pops_par_annee[an] = int(_pops_par_annee.get(an, 0)) + 1
				if not _rafale_lancee:
					var texte := ""
					for e in noeud.find_children("*", "Label", true, false):
						texte += (e as Label).text
					var sorte := texte.get_slice(":", 0).get_slice("(", 0).left(32).strip_edges()
					_sortes[sorte] = int(_sortes.get(sorte, 0)) + 1
	return n


func _compter() -> void:
	var pastilles := _pastilles_visibles()
	var carte := 1 if _scene.proclamation.est_ouverte() else 0
	if carte == 1 and _scene.proclamation._panneau != _derniere_carte:
		_derniere_carte = _scene.proclamation._panneau
		var an := _scene.ville.date.an
		_cartes_par_annee[an] = int(_cartes_par_annee.get(an, 0)) + 1
	var pops := pastilles + carte
	_images_comptees += 1
	_histogramme[pops] = int(_histogramme.get(pops, 0)) + 1
	_max_pops = maxi(_max_pops, pops)
	_max_pastilles = maxi(_max_pastilles, pastilles)
	_max_alertes = maxi(_max_alertes, _scene.alertes.nombre())
	if _rafale_lancee:
		_max_pops_rafale = maxi(_max_pops_rafale, pops)


func _bilan() -> void:
	var ville := _scene.ville
	print("— Bilan après %d mois (an %d, %d âmes, fin = %s) —" % [_mois_joues, ville.date.an, ReglesMaisons.population(ville), ville.fin])
	print("Au plus, en même temps : %d éléments qui poppent (dont %d pastilles), %d alertes." % [_max_pops, _max_pastilles, _max_alertes])
	print("Pendant la rafale : %d éléments au plus." % _max_pops_rafale)
	var lignes: Array[String] = []
	for k in _histogramme.keys():
		lignes.append("%d à l'écran : %.1f %% du temps" % [k, 100.0 * _histogramme[k] / _images_comptees])
	lignes.sort()
	print("\n".join(lignes))
	var sortes: Array = _sortes.keys()
	sortes.sort_custom(func(a: String, b: String) -> bool: return int(_sortes[a]) > int(_sortes[b]))
	for s in sortes:
		print("  pastille « %s » : %d fois" % [s, _sortes[s]])
	for an in range(1, 12):
		if _messages_par_annee.has(an) or _pops_par_annee.has(an):
			print("An %d : %d messages au journal, %d pastilles apparues, %d cartes d'annonce" % [an,
					_messages_par_annee.get(an, 0), _pops_par_annee.get(an, 0), _cartes_par_annee.get(an, 0)])
