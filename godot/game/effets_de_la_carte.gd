class_name EffetsDeLaCarte
extends Node2D
## Les animations de la carte : flammes et fumée des bâtiments en feu, ruines
## fumantes, poussière des constructions, étincelles des montées de niveau.
##
## Il ne décide rien : à chaque rafraîchissement, il compare l'état de la
## ville à celui qu'il avait vu la fois d'avant, et anime ce qui a changé.

## Combien de temps (en secondes) un bâtiment met à surgir du sol, et son anneau de lumière à s'éteindre.
const DUREE_DE_LA_POSE: float = 0.5
const DUREE_DE_L_ANNEAU: float = 0.8
## L'instant de l'impact (secondes après le début de la pose) : le bâtiment touche le sol,
## c'est là que partent la poussière et l'anneau, pas avant.
const MOMENT_DE_L_IMPACT: float = 0.3
## Toute la vie d'une pose : l'impact, puis l'anneau qui s'éteint.
const DUREE_TOTALE_DE_LA_POSE: float = MOMENT_DE_L_IMPACT + DUREE_DE_L_ANNEAU
## Pose en série : chaque case démarre un peu après la précédente (petite vague), sans dépasser un maximum.
const DECALAGE_PAR_CASE: float = 0.03
const DECALAGE_MAXIMAL: float = 0.4
## Écrasement et étirement : part de la hauteur gagnée en montant, perdue à l'atterrissage.
const ETIREMENT_A_LA_MONTEE: float = 0.12
const ECRASEMENT_A_L_IMPACT: float = 0.14

## Durée d'un rebond de montée de niveau, en secondes.
const DUREE_DU_REBOND: float = 0.45

## G2 : pourquoi un bâtiment a été détruit (chaque cause a sa mise en scène).
const CAUSE_FEU: String = "feu"
const CAUSE_EBOULEMENT: String = "eboulement"
const CAUSE_REVOLTE: String = "revolte"
## Les traces laissées au sol, qui s'effacent en mois de jeu (pas pendant la pause).
const TRACE_BRULURE: String = "brulure"
const TRACE_GRAVATS: String = "gravats"
const TRACE_MOUILLE: String = "mouille"
const DUREE_DES_TRACES_EN_MOIS: float = 1.0

var _ville: Ville
## Ce qu'on a vu la dernière fois : case → [bâtiment, rang du niveau].
var _vu: Dictionary = {}
## Le même souvenir rangé par numéro de case (2026-11-21 : lu bien plus vite que le dictionnaire, pour sauter
## d'un coup les cases qui n'ont pas changé, presque toutes).
var _vu_batiment: PackedStringArray = PackedStringArray()
var _vu_rang: PackedInt32Array = PackedInt32Array()
var _premiere_fois := true
## Les feux en cours : case → {emetteurs: [flammes, fumée, cendres], naissance (temps de jeu)}.
var _feux: Dictionary = {}
## Les bâtiments qui s'effondrent : case → {image, echelle, debut (secondes réelles), cause}.
var _effondrements: Dictionary = {}
## Durée d'un effondrement (secondes réelles) ; un éboulement tremble d'abord TREMBLEMENT secondes.
const DUREE_DE_L_EFFONDREMENT: float = 0.8
const TREMBLEMENT: float = 0.5
## Le temps de jeu : mois écoulés depuis l'ouverture, et avancement du mois en cours (0..1),
## que la scène recopie de son horloge à chaque image (il ne bouge donc pas en pause).
var mois_ecoules: int = 0
var avancement_du_mois: float = 0.0
## Les traces au sol : case → {sorte, debut (temps de jeu)}.
var _traces: Dictionary = {}
## Le dernier dessin vu de chaque case bâtie : case → {image, echelle}. Quand on apprend
## qu'un bâtiment a été détruit, il a déjà disparu de la ville : on l'anime d'après ce souvenir.
var _dessins: Dictionary = {}
## Les cases inondées au dernier passage : quand l'eau se retire, la terre reste mouillée.
var _inondees: Dictionary = {}
## Les jardins d'une année d'offrandes gâtées qui lâchent des spores : case → émetteur.
var _spores: Dictionary = {}
## Contagion d'oubli : les maisons qui s'effacent (case → {image, echelle, debut}) et les vagues
## de brume grise ({centre, debut}), en secondes réelles.
var _effacements: Dictionary = {}
var _brumes: Array[Dictionary] = []
const DUREE_DE_L_EFFACEMENT: float = 1.5
const DUREE_DE_LA_BRUME: float = 2.2
## Les bâtiments qui viennent d'être posés : case → instant de la pose (secondes).
var _poses: Dictionary = {}
## Les rebonds : case → instant du début (secondes).
var _rebonds: Dictionary = {}
## Les cases détruites par un imprévu ce mois-ci (pas de poussière en plus).
var _detruites_par_un_imprevu: Dictionary = {}
## Combien d'habitations sont montées de niveau au dernier rafraîchissement (pour le son).
var montees: int = 0
## Nuit 3 : les cases des maisons qui viennent de monter (pour leur « + rang » flottant).
var cases_montees: Array[Vector2i] = []


func _init(ville: Ville) -> void:
	_ville = ville


func _maintenant() -> float:
	return Time.get_ticks_msec() / 1000.0


## Le temps de jeu, en mois (voir avancement_du_mois).
func temps_de_jeu() -> float:
	return float(mois_ecoules) + avancement_du_mois


## Un mois de jeu vient de passer (la scène l'appelle avant de prévenir des imprévus).
## À ×2, deux mois passent dans la même image : le temps des effets n'avance que d'un « top »
## d'horloge, sinon une trace née au premier mois disparaîtrait aussitôt.
func nouveau_mois() -> void:
	var image := Engine.get_process_frames()
	if image == _image_du_dernier_mois:
		return
	_image_du_dernier_mois = image
	mois_ecoules += 1
	avancement_du_mois = 0.0


var _image_du_dernier_mois: int = -1


func ajouter_une_trace(p: Vector2i, sorte: String) -> void:
	_traces[p] = {"sorte": sorte, "debut": temps_de_jeu()}


## 1 quand la trace vient d'apparaître, 0 quand elle a disparu (ou s'il n'y en a pas).
func force_de_la_trace(p: Vector2i) -> float:
	if not _traces.has(p):
		return 0.0
	var force := 1.0 - (temps_de_jeu() - float(_traces[p]["debut"])) / DUREE_DES_TRACES_EN_MOIS
	if force <= 0.0:
		_traces.erase(p)
		return 0.0
	return minf(force, 1.0)


func sorte_de_trace(p: Vector2i) -> String:
	return String(_traces[p]["sorte"]) if _traces.has(p) else ""


## Le dernier dessin vu sur cette case : {image, echelle}, ou vide.
func dessin_d_avant(p: Vector2i) -> Dictionary:
	return _dessins.get(p, {})


## Des imprévus (ou une révolte) viennent de détruire ces cases : le bâtiment (d'après son
## dernier dessin) s'effondre, une trace reste au sol. Un feu envoie des étincelles vers les
## voisins qu'il vient d'embraser.
func signaler_des_destructions(cases: Array[Vector2i], cause: String) -> void:
	for p in cases:
		_detruites_par_un_imprevu[p] = true
		ajouter_une_trace(p, TRACE_BRULURE if cause == CAUSE_FEU else TRACE_GRAVATS)
		if _dessins.has(p):
			_effondrements[p] = {"image": _dessins[p]["image"], "echelle": _dessins[p]["echelle"],
					"debut": _maintenant(), "cause": cause}
		if cause == CAUSE_FEU:
			_lancer(_braises(), _haut_d_avant(p))
			for voisine in [p + Vector2i(1, 0), p + Vector2i(-1, 0), p + Vector2i(0, 1), p + Vector2i(0, -1)]:
				if ReglesCarte.est_dans_la_carte(_ville.carte, voisine.x, voisine.y) \
						and ReglesCarte.lire_case(_ville.carte, voisine.x, voisine.y).en_feu:
					var vers := Affichage.centre_sol(voisine.x, voisine.y) - Affichage.centre_sol(p.x, p.y)
					_lancer(_etincelles_vers(vers), _haut_d_avant(p))
		elif cause == CAUSE_EBOULEMENT:
			# Le bâtiment tremble, puis tombe dans un nuage de poussière.
			var pied := Affichage.centre_sol(p.x, p.y)
			get_tree().create_timer(TREMBLEMENT).timeout.connect(func() -> void: _lancer(_poussiere_d_eboulement(), pied))
		elif cause == CAUSE_REVOLTE:
			_lancer(_fumee_de_ruine(), _haut_d_avant(p))


## La teinte des jardins : pâlis et brunis pendant une année d'offrandes gâtées, normaux sinon.
func teinte_d_un_jardin() -> Color:
	return Color(0.8, 0.72, 0.56) if _ville.mauvaise_recolte else Color.WHITE


func nombre_de_jardins_qui_sporulent() -> int:
	return _spores.size()


## Pendant une année gâtée, chaque jardin lâche de temps en temps une bouffée de spores grises ;
## elles s'arrêtent avec l'année (ou quand le jardin disparaît).
func _synchroniser_les_spores() -> void:
	for y in _ville.carte.hauteur:
		for x in _ville.carte.largeur:
			var p := Vector2i(x, y)
			var jardin := ReglesCarte.lire_case(_ville.carte, x, y).batiment == DonneesBatiments.BATIMENT_FERME
			if _ville.mauvaise_recolte and jardin and not _spores.has(p):
				var e := _spores_grises()
				e.position = _haut_du_batiment(p)
				add_child(e)
				_spores[p] = e
			elif _spores.has(p) and not (_ville.mauvaise_recolte and jardin):
				_eteindre(_spores[p])
				_spores.erase(p)


## Une contagion d'oubli vient d'abandonner ces maisons : une vague de brume grise part du
## centre du groupe, chaque maison se décolore et s'efface, ses âmes s'échappent en volutes.
func signaler_une_contagion(cases: Array[Vector2i]) -> void:
	if cases.is_empty():
		return
	var centre := Vector2.ZERO
	for p in cases:
		centre += Affichage.centre_sol(p.x, p.y)
		if _dessins.has(p):
			_effacements[p] = {"image": _dessins[p]["image"], "echelle": _dessins[p]["echelle"], "debut": _maintenant()}
		_lancer(_volutes_d_ames(), _haut_d_avant(p))
	_brumes.append({"centre": centre / cases.size(), "debut": _maintenant()})


func est_en_train_de_s_effacer(p: Vector2i) -> bool:
	return _effacements.has(p)


func centres_des_brumes() -> Array[Vector2]:
	var centres: Array[Vector2] = []
	for b in _brumes:
		centres.append(b["centre"])
	return centres


## Les gardiens ont éteint ces feux : une bouffée de brume turquoise.
func signaler_des_feux_eteints(cases: Array[Vector2i]) -> void:
	for p in cases:
		_lancer(_brume_d_extinction(), _haut_du_batiment(p))


func est_en_train_de_s_effondrer(p: Vector2i) -> bool:
	return _effondrements.has(p)


## La force d'un feu : 0,25 quand il prend, 1 à la fin du mois que le joueur a pour réagir.
## 0 s'il n'y a pas de feu.
func intensite_du_feu(p: Vector2i) -> float:
	if not _feux.has(p):
		return 0.0
	return clampf(0.25 + 0.75 * (temps_de_jeu() - float(_feux[p]["naissance"])), 0.25, 1.0)


## La teinte d'un bâtiment en feu : il noircit à mesure que le feu grandit, et vacille.
func teinte_du_feu(p: Vector2i) -> Color:
	var vacillement := 0.5 + 0.5 * sin(HorlogeDuDecor.secondes * 11.0 + p.x * 1.7 + p.y * 2.3)
	var teinte := Color.WHITE.lerp(Color(0.38, 0.33, 0.45), 0.85 * intensite_du_feu(p))
	var lueur := 0.92 + 0.08 * vacillement
	return Color(teinte.r * lueur, teinte.g * lueur, teinte.b * (lueur + 0.04), 1.0)


## Ce qu'on « a vu » sur une case jamais visitée : pas de bâtiment, pas de niveau.
const JAMAIS_VU: Array = [Case.AUCUN_BATIMENT, -1]


## Compare la ville à la dernière fois et anime ce qui a changé.
func synchroniser() -> void:
	var feux_actuels := {}
	montees = 0
	cases_montees.clear()
	# Combien de bâtiments sont posés dans ce passage (une pose en série les décale un peu).
	var poses_dans_ce_passage := 0

	var cases := _ville.carte.cases
	var largeur := _ville.carte.largeur
	if _vu_batiment.size() != cases.size():
		_vu_batiment.resize(cases.size())
		_vu_batiment.fill(Case.AUCUN_BATIMENT)
		_vu_rang.resize(cases.size())
		_vu_rang.fill(-1)
	for y in _ville.carte.hauteur:
		for x in largeur:
			var index := y * largeur + x
			var c := cases[index]
			var rang := -1 if c.maison == null else ReglesMaisons.rang_de(c.maison.niveau)
			# Rien de neuf sur cette case (le cas de presque toutes) : seuls le feu et l'eau comptent.
			var inchangee: bool = not _premiere_fois and _vu_batiment[index] == c.batiment and _vu_rang[index] == rang
			if inchangee and not c.en_feu and c.mois_d_inondation <= 0 and (_inondees.is_empty() or not _inondees.has(Vector2i(x, y))):
				continue
			var p := Vector2i(x, y)
			var avant: Array = _vu.get(p, JAMAIS_VU)

			if c.en_feu:
				feux_actuels[p] = true
			if c.mois_d_inondation > 0:
				_inondees[p] = true
			elif _inondees.has(p):
				_inondees.erase(p)
				ajouter_une_trace(p, TRACE_MOUILLE)
			if inchangee:
				continue

			# Une trace disparaît dès qu'on reconstruit dessus ; on retient le dessin de chaque
			# bâtiment debout, pour l'animer s'il est détruit.
			if c.batiment != Case.AUCUN_BATIMENT and avant[0] == Case.AUCUN_BATIMENT:
				_traces.erase(p)
			var nom := "" if c.batiment == Case.AUCUN_BATIMENT else (c.maison.niveau if c.maison != null else c.batiment)
			if nom == "" or nom in Affichage.POSES_A_PLAT:
				_dessins.erase(p)
			else:
				_dessins[p] = {"image": Affichage.dessin(nom, x, y), "echelle": Affichage.echelle_de_la_case(c, Vector2i(x, y))}

			if not _premiere_fois:
				var change_de_batiment: bool = avant[0] != c.batiment
				if change_de_batiment and not _detruites_par_un_imprevu.has(p):
					if c.batiment != Case.AUCUN_BATIMENT:
						# La poussière part à l'impact, pas au début de la pose.
						var decalage := minf(poses_dans_ce_passage * DECALAGE_PAR_CASE, DECALAGE_MAXIMAL)
						poses_dans_ce_passage += 1
						_poses[p] = _maintenant() + decalage
						_lancer_plus_tard(decalage + MOMENT_DE_L_IMPACT, Affichage.centre_sol(x, y))
					else:
						_lancer(_poussiere(), Affichage.centre_sol(x, y))
				elif rang > avant[1] and avant[1] >= 0 and rang > 0:
					_rebonds[p] = _maintenant()
					montees += 1
					cases_montees.append(p)
					_lancer(_etincelles(), _haut_du_batiment(p))

			_vu[p] = [c.batiment, rang]
			_vu_batiment[index] = c.batiment
			_vu_rang[index] = rang

	_premiere_fois = false
	_detruites_par_un_imprevu.clear()
	_synchroniser_les_spores()

	# Les feux : on allume ceux qui démarrent (même au premier passage : une partie rechargée
	# peut avoir un feu en cours), on éteint ceux qui sont finis.
	for p in feux_actuels:
		if not _feux.has(p):
			var haut := _haut_du_batiment(p)
			var flammes := _flammes_d_ame()
			var fumee := _fumee()
			var cendres := _cendres()
			flammes.position = haut + Vector2(0, Affichage.TAILLE_CASE * 0.25)
			fumee.position = haut
			cendres.position = haut
			add_child(fumee)
			add_child(cendres)
			add_child(flammes)
			_feux[p] = {"emetteurs": [flammes, fumee, cendres], "naissance": temps_de_jeu()}
	for p in _feux.keys():
		if not feux_actuels.has(p):
			for emetteur in _feux[p]["emetteurs"]:
				_eteindre(emetteur)
			_feux.erase(p)

	queue_redraw()


## Y a-t-il un bâtiment à redessiner à chaque image (feu, rebond) ?
func a_des_batiments_animes() -> bool:
	if not _feux.is_empty():
		return true
	_retirer_les_poses_finies()
	if not _poses.is_empty():
		return true
	for p in _rebonds.keys():
		if _maintenant() - float(_rebonds[p]) > DUREE_DU_REBOND:
			_rebonds.erase(p)
	return not _rebonds.is_empty()


## Oublie les poses terminées. Dès qu'une pose est retirée, on redessine : sans cela, le dernier
## anneau (devenu invisible) resterait en mémoire et serait dessiné pour rien à chaque image.
func _retirer_les_poses_finies() -> void:
	for p in _poses.keys():
		if _maintenant() - float(_poses[p]) > DUREE_TOTALE_DE_LA_POSE:
			_poses.erase(p)
			queue_redraw()


## L'opacité d'un bâtiment qui vient d'être posé : il apparaît en fondu (1 sinon).
func opacite_de_pose(p: Vector2i) -> float:
	if not _poses.has(p):
		return 1.0
	return clampf((_maintenant() - float(_poses[p])) / (DUREE_DE_LA_POSE * 0.4), 0.0, 1.0)


## L'échelle du bâtiment de cette case : plus de 1 pendant un rebond.
func echelle_de_rebond(p: Vector2i) -> float:
	# Un bâtiment qui vient d'être posé surgit du sol, avec un petit dépassement.
	if _poses.has(p):
		var t := clampf((_maintenant() - float(_poses[p])) / DUREE_DE_LA_POSE, 0.0, 1.0)
		var u := t - 1.0
		var rebond := 1.0 + 2.70158 * u * u * u + 1.70158 * u * u
		return 0.3 + 0.7 * rebond
	if not _rebonds.has(p):
		return 1.0
	var avancement := (_maintenant() - float(_rebonds[p])) / DUREE_DU_REBOND
	if avancement >= 1.0:
		return 1.0
	return 1.0 + 0.22 * sin(PI * avancement) * (1.0 - avancement * 0.5)


## La forme d'un bâtiment qu'on pose : (largeur, hauteur) en part de sa taille normale.
## Il s'étire en hauteur en surgissant, puis s'écrase à l'impact avant de se redresser
## (le volume reste à peu près le même : plus haut = plus étroit). Ailleurs : (1, 1).
func deformation_de_pose(p: Vector2i) -> Vector2:
	var echelle := echelle_de_rebond(p)
	if not _poses.has(p):
		return Vector2(echelle, echelle)
	var age := _maintenant() - float(_poses[p])
	var deformation := 0.0
	if age < MOMENT_DE_L_IMPACT:
		deformation = ETIREMENT_A_LA_MONTEE * sin(PI * clampf(age / MOMENT_DE_L_IMPACT, 0.0, 1.0))
	elif age < DUREE_DE_LA_POSE:
		deformation = -ECRASEMENT_A_L_IMPACT * sin(PI * (age - MOMENT_DE_L_IMPACT) / (DUREE_DE_LA_POSE - MOMENT_DE_L_IMPACT))
	return Vector2(echelle * (1.0 - deformation * 0.6), echelle * (1.0 + deformation))


## Lance de la poussière dans quelques instants (le bâtiment ne touche le sol qu'à l'impact).
func _lancer_plus_tard(delai: float, position_monde: Vector2) -> void:
	var minuteur := create_tween()
	minuteur.tween_interval(delai)
	minuteur.tween_callback(func() -> void: _lancer(_poussiere(), position_monde))


func _process(_delta: float) -> void:
	# On retire les poses finies (leur anneau a fini de s'étendre) ; un dernier redessin efface le dernier anneau.
	var avait_des_poses := not _poses.is_empty()
	_retirer_les_poses_finies()
	# Les feux grandissent avec le mois (plus de flammes, plus hautes, plus larges).
	for p in _feux:
		var i := intensite_du_feu(p)
		var flammes: CPUParticles2D = _feux[p]["emetteurs"][0]
		flammes.scale_amount_min = (2.0 + 2.0 * i) * TAILLE_DU_DISQUE
		flammes.scale_amount_max = (4.0 + 4.0 * i) * TAILLE_DU_DISQUE
		flammes.initial_velocity_min = 15.0 + 20.0 * i
		flammes.initial_velocity_max = 25.0 + 30.0 * i
		flammes.emission_rect_extents = Vector2(6.0 + 6.0 * i, 3.0 + 2.0 * i)
	var avait_des_effondrements := not _effondrements.is_empty()
	for p in _effondrements.keys():
		if _maintenant() - float(_effondrements[p]["debut"]) > _duree_de_l_effondrement(p):
			_effondrements.erase(p)
	var avait_de_l_oubli := not _effacements.is_empty() or not _brumes.is_empty()
	for p in _effacements.keys():
		if _maintenant() - float(_effacements[p]["debut"]) > DUREE_DE_L_EFFACEMENT:
			_effacements.erase(p)
	_brumes = _brumes.filter(func(b: Dictionary) -> bool: return _maintenant() - float(b["debut"]) <= DUREE_DE_LA_BRUME)
	if not _poses.is_empty() or avait_des_poses or not _feux.is_empty() or avait_des_effondrements or avait_de_l_oubli:
		queue_redraw()


func a_des_traces() -> bool:
	return not _traces.is_empty()


## Les traces au sol, dessinées SOUS les bâtiments (le calque `_traces` de la carte appelle
## cette fonction) : brûlure, gravats, terre mouillée. Formes organiques, sans losange.
func dessiner_les_traces(calque: CanvasItem) -> void:
	var maintenant := _maintenant()
	for p in _traces.keys():
		var force := force_de_la_trace(p)
		if force <= 0.0:
			continue
		var sorte: String = _traces[p]["sorte"]
		var centre := Affichage.centre_sol(p.x, p.y)
		var graine := absi(hash(p))
		var t := Affichage.TAILLE_CASE
		match sorte:
			TRACE_MOUILLE:
				calque.draw_colored_polygon(Affichage.tache_d_ancrage(centre, t * 0.55, graine), Color(0.16, 0.19, 0.19, 0.6 * force))
			TRACE_BRULURE:
				calque.draw_colored_polygon(Affichage.tache_d_ancrage(centre, t * 0.5, graine), Color(0.07, 0.06, 0.08, 0.8 * force))
				calque.draw_colored_polygon(Affichage.tache_d_ancrage(centre, t * 0.32, graine + 1), Color(0.13, 0.11, 0.14, 0.8 * force))
				for i in 6:
					var h := absi(hash(Vector3i(p.x, p.y, i)))
					var point := centre + Vector2((h % 19 - 9) * 0.9, ((h >> 8) % 9 - 4) * 0.8)
					var braise := 0.5 + 0.5 * sin(maintenant * 3.0 + h)
					calque.draw_circle(point, 0.7 + 0.4 * braise, Color(Affichage.COULEUR_FLAMME_D_AME, force * (0.35 + 0.5 * braise)))
			_:
				calque.draw_colored_polygon(Affichage.tache_d_ancrage(centre, t * 0.48, graine), Color(0.27, 0.25, 0.22, 0.85 * force))
				for i in 8:
					var h := absi(hash(Vector3i(p.x, p.y, 30 + i)))
					var point := centre + Vector2((h % 21 - 10) * 0.9, ((h >> 8) % 11 - 5) * 0.75)
					if i % 3 == 0:
						# Un éclat d'os pâle.
						calque.draw_colored_polygon(PackedVector2Array([point + Vector2(-1.4, 0.5), point + Vector2(0.2, -1.2), point + Vector2(1.5, 0.6)]),
								Color(0.85, 0.82, 0.72, force))
					else:
						# Une pierre.
						var cote := 1.0 + (h >> 12) % 3 * 0.4
						calque.draw_colored_polygon(PackedVector2Array([point + Vector2(-cote, 0), point + Vector2(0, -cote * 0.7),
								point + Vector2(cote, 0), point + Vector2(0, cote * 0.6)]), Color(Affichage.COULEUR_ROCHER, force))


func _draw() -> void:
	var maintenant := _maintenant()
	_dessiner_les_anneaux(maintenant)
	_dessiner_les_effondrements(maintenant)
	_dessiner_l_oubli(maintenant)
	_dessiner_les_reperes_de_feu(maintenant)


## La contagion d'oubli : les maisons touchées pâlissent vers le gris et s'effacent, sous une
## vague de brume grise qui s'étend sur deux cases autour du groupe.
func _dessiner_l_oubli(maintenant: float) -> void:
	for p in _effacements:
		var e: Dictionary = _effacements[p]
		var texture := Affichage.image(String(e["image"]))
		if texture == null:
			continue
		var t := clampf((maintenant - float(e["debut"])) / DUREE_DE_L_EFFACEMENT, 0.0, 1.0)
		var gris := Color(1, 1, 1).lerp(Affichage.COULEUR_BRUME_D_OUBLI, t)
		draw_texture_rect(texture, Affichage.rect_debout(p.x, p.y, float(e["echelle"])), false, Color(gris, 1.0 - t))
	var halo := Affichage.disque_flou(64)
	for b in _brumes:
		var t := clampf((maintenant - float(b["debut"])) / DUREE_DE_LA_BRUME, 0.0, 1.0)
		var rayon := Affichage.TAILLE_CASE * (0.6 + 2.0 * t)
		var force := sin(PI * t)
		var centre: Vector2 = b["centre"]
		draw_texture_rect(halo, Rect2(centre - Vector2(rayon, rayon * 0.6), Vector2(rayon * 2.0, rayon * 1.2)), false,
				Color(Affichage.COULEUR_BRUME_D_OUBLI, 0.85 * force))
		draw_set_transform(centre, 0.0, Vector2(1.0, 0.5))
		draw_arc(Vector2.ZERO, rayon * 0.9, 0.0, TAU, 40, Color(Affichage.COULEUR_BRUME_D_OUBLI, 0.8 * force), 2.6, true)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _duree_de_l_effondrement(p: Vector2i) -> float:
	var tremble: bool = _effondrements[p]["cause"] == CAUSE_EBOULEMENT
	return DUREE_DE_L_EFFONDREMENT + (TREMBLEMENT if tremble else 0.0)


## Un bâtiment détruit s'enfonce dans le sol en s'assombrissant (on n'en dessine que la partie
## encore au-dessus du sol). Un éboulement tremble et se fissure d'abord.
func _dessiner_les_effondrements(maintenant: float) -> void:
	for p in _effondrements:
		var e: Dictionary = _effondrements[p]
		var texture := Affichage.image(String(e["image"]))
		if texture == null:
			continue
		var age := maintenant - float(e["debut"])
		var tremble: bool = e["cause"] == CAUSE_EBOULEMENT
		var debut_de_la_chute := TREMBLEMENT if tremble else 0.0
		var chute := clampf((age - debut_de_la_chute) / DUREE_DE_L_EFFONDREMENT, 0.0, 1.0)
		var rect := Affichage.rect_debout(p.x, p.y, float(e["echelle"]))
		if tremble and age < TREMBLEMENT:
			rect.position.x += sin(age * 70.0) * 0.9
		var taille := texture.get_size()
		var reste := 1.0 - chute
		var dest := Rect2(rect.position + Vector2(0, rect.size.y * chute), Vector2(rect.size.x, rect.size.y * reste))
		var source := Rect2(Vector2.ZERO, Vector2(taille.x, taille.y * reste))
		var sombre := 1.0 - 0.6 * chute
		var teinte := Color(sombre * 0.75, sombre * 0.68, sombre * 0.85) if e["cause"] == CAUSE_FEU else Color(sombre, sombre, sombre)
		if reste > 0.01:
			draw_texture_rect_region(texture, dest, source, teinte)
		if tremble and age < TREMBLEMENT + 0.3:
			_dessiner_les_fissures(p, rect, minf(age / TREMBLEMENT, 1.0))


## Trois fissures sombres qui s'allongent sur la façade d'un bâtiment qui va s'ébouler.
func _dessiner_les_fissures(p: Vector2i, rect: Rect2, avancement: float) -> void:
	for i in 3:
		var h := absi(hash(Vector3i(p.x, p.y, 70 + i)))
		var depart := rect.position + Vector2(rect.size.x * (0.3 + (h % 40) / 100.0), rect.size.y * (0.45 + ((h >> 8) % 30) / 100.0))
		var points := PackedVector2Array([depart])
		for k in 3:
			var g := absi(hash(Vector3i(h, k, 3)))
			points.append(points[k] + Vector2((g % 7 - 3) * 0.6, 2.2) * avancement)
		draw_polyline(points, Color(0.05, 0.05, 0.06, 0.9), 0.5, true)


## Au-dessus de chaque bâtiment en feu, une petite flamme violette qui se voit même dézoomé :
## sa taille à l'écran reste à peu près la même quel que soit le zoom.
func _dessiner_les_reperes_de_feu(maintenant: float) -> void:
	if _feux.is_empty():
		return
	var zoom := maxf(get_global_transform().get_scale().x, 0.01)
	var k := clampf(11.0 / zoom, 4.0, 18.0)
	var halo := Affichage.disque_flou(32)
	for p in _feux:
		var flottement := sin(maintenant * 3.0 + p.x) * k * 0.15
		var base := _haut_du_batiment(p) - Vector2(0, k * 1.6 + flottement)
		draw_texture_rect(halo, Rect2(base - Vector2(k, k * 1.2), Vector2(k * 2.0, k * 2.0)), false, Color(Affichage.COULEUR_FLAMME_D_AME_SOMBRE, 0.55))
		var flamme := PackedVector2Array()
		for i in 14:
			var angle := TAU * i / 14.0
			# Une goutte renversée : ronde en bas, pointue en haut.
			var r := k * 0.42 * (1.0 - 0.55 * maxf(0.0, -sin(angle)))
			flamme.append(base + Vector2(cos(angle) * r, sin(angle) * r * 1.2 - maxf(0.0, -sin(angle)) * k * 0.55))
		draw_colored_polygon(flamme, Affichage.COULEUR_FLAMME_D_AME)
		var contour := flamme.duplicate()
		contour.append(flamme[0])
		draw_polyline(contour, Affichage.COULEUR_FLAMME_D_AME_SOMBRE, maxf(0.3, k * 0.08), true)
		draw_circle(base + Vector2(0, k * 0.1), k * 0.16, Color(1, 1, 1, 0.9))


## Un anneau de lumière turquoise qui s'élargit sur le sol autour d'un bâtiment qu'on vient de poser.
func _dessiner_les_anneaux(maintenant: float) -> void:
	for p in _poses.keys():
		# L'anneau naît à l'impact, pas au début de la pose.
		var age := maintenant - float(_poses[p]) - MOMENT_DE_L_IMPACT
		if age < 0.0 or age > DUREE_DE_L_ANNEAU:
			continue
		var avancement := age / DUREE_DE_L_ANNEAU
		draw_set_transform(Affichage.centre_sol(p.x, p.y), 0.0, Vector2(1.0, 0.5))
		draw_arc(Vector2.ZERO, Affichage.TAILLE_CASE * (0.25 + 0.75 * avancement), 0.0, TAU, 32,
				Color(0.45, 1.0, 0.92, 0.85 * (1.0 - avancement)), 1.6)
		draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# ─── Les émetteurs de particules (des disques flous) ───

## Le haut d'un bâtiment debout sur la case.
func _haut_du_batiment(p: Vector2i) -> Vector2:
	var c := ReglesCarte.lire_case(_ville.carte, p.x, p.y)
	var rect := Affichage.rect_debout(p.x, p.y, Affichage.echelle_de_la_case(c, p))
	var nom := ""
	if c.maison != null:
		nom = c.maison.niveau
	elif c.batiment != Case.AUCUN_BATIMENT:
		nom = c.batiment
	# Un tiers de la hauteur du bâtiment sous son sommet : le sommet change d'un sprite à l'autre.
	var haut := Affichage.haut_visible_du_sprite(Affichage.dessin(nom, p.x, p.y))
	return Vector2(rect.get_center().x, rect.position.y + rect.size.y * (haut + (1.0 - haut) * 0.35))


## Le haut du bâtiment qui se tenait sur la case avant sa destruction (d'après son dernier
## dessin) : braises, fumée et volutes partent de son toit, pas de celui d'un sprite par défaut.
func _haut_d_avant(p: Vector2i) -> Vector2:
	if not _dessins.has(p):
		return _haut_du_batiment(p)
	var rect := Affichage.rect_debout(p.x, p.y, float(_dessins[p]["echelle"]))
	var haut := Affichage.haut_visible_du_sprite(String(_dessins[p]["image"]))
	return Vector2(rect.get_center().x, rect.position.y + rect.size.y * (haut + (1.0 - haut) * 0.35))


## La taille d'un point de particule : le disque flou fait 16 px, on le ramène à 1 puis on l'agrandit.
const TAILLE_DU_DISQUE: float = 1.7 / 16.0


func _emetteur(nombre: int, duree: float) -> CPUParticles2D:
	var emetteur := CPUParticles2D.new()
	# Les particules suivent la carte quand on la fait glisser ou qu'on zoome.
	emetteur.local_coords = true
	emetteur.amount = nombre
	emetteur.lifetime = duree
	emetteur.direction = Vector2(0, -1)
	emetteur.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	# Des disques flous plutôt que des carrés : les tailles ci-dessous sont celles des disques.
	emetteur.texture = Affichage.disque_flou(16)
	emetteur.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	return emetteur


func _degrade(couleurs: Array[Color]) -> Gradient:
	# Un dégradé neuf a déjà deux points (début et fin) : on les colore, puis
	# on ajoute ceux du milieu.
	var degrade := Gradient.new()
	degrade.set_color(0, couleurs[0])
	degrade.set_color(1, couleurs[couleurs.size() - 1])
	for i in range(1, couleurs.size() - 1):
		degrade.add_point(float(i) / (couleurs.size() - 1), couleurs[i])
	return degrade


## La flamme errante : un feu d'âme, blanc au cœur, violet pâle puis violet sombre (G2).
func _flammes_d_ame() -> CPUParticles2D:
	var e := _emetteur(56, 0.9)
	e.emission_rect_extents = Vector2(8, 4)
	e.spread = 12.0
	e.gravity = Vector2(0, -60)
	e.initial_velocity_min = 20.0
	e.initial_velocity_max = 35.0
	e.scale_amount_min = 2.5 * TAILLE_DU_DISQUE
	e.scale_amount_max = 5.0 * TAILLE_DU_DISQUE
	# Mélange normal, pas additif : sur une façade claire, des flammes additives saturaient en
	# blanc et on perdait le violet.
	e.color_ramp = _degrade([Color(0.93, 0.88, 1.0, 0.95), Color(Affichage.COULEUR_FLAMME_D_AME, 0.9),
			Color(Affichage.COULEUR_FLAMME_D_AME_SOMBRE, 0.75), Color(0.25, 0.12, 0.45, 0.0)])
	return e


## Des flocons de cendre grise qui retombent autour d'un bâtiment en feu.
func _cendres() -> CPUParticles2D:
	var e := _emetteur(10, 2.6)
	e.emission_rect_extents = Vector2(14, 6)
	e.direction = Vector2(0, 1)
	e.spread = 30.0
	e.gravity = Vector2(2, 6)
	e.initial_velocity_min = 2.0
	e.initial_velocity_max = 6.0
	e.scale_amount_min = 0.8 * TAILLE_DU_DISQUE
	e.scale_amount_max = 1.5 * TAILLE_DU_DISQUE
	e.color_ramp = _degrade([Color(Affichage.COULEUR_CENDRE, 0.0), Color(Affichage.COULEUR_CENDRE, 0.85), Color(Affichage.COULEUR_CENDRE, 0.0)])
	return e


## Les braises violettes d'un bâtiment qui s'effondre dans les flammes.
func _braises() -> CPUParticles2D:
	var e := _etincelles()
	e.amount = 14
	e.lifetime = 1.0
	e.emission_rect_extents = Vector2(10, 6)
	e.color_ramp = _degrade([Color(1, 1, 1), Affichage.COULEUR_FLAMME_D_AME, Color(Affichage.COULEUR_FLAMME_D_AME_SOMBRE, 0.0)])
	return e


## Des étincelles qui sautent en arc vers une case voisine (celle qui prend feu à son tour).
func _etincelles_vers(vers: Vector2) -> CPUParticles2D:
	var e := _braises()
	e.amount = 10
	e.direction = (vers.normalized() + Vector2(0, -0.8)).normalized()
	e.spread = 12.0
	e.gravity = Vector2(0, 45)
	e.initial_velocity_min = vers.length() * 1.0
	e.initial_velocity_max = vers.length() * 1.4
	e.emission_rect_extents = Vector2(2, 2)
	return e


## La brume turquoise qui éteint un feu (les gardiens sont arrivés à temps).
func _brume_d_extinction() -> CPUParticles2D:
	var e := _emetteur(18, 1.4)
	e.one_shot = true
	e.explosiveness = 0.85
	e.emission_rect_extents = Vector2(10, 6)
	e.spread = 180.0
	e.gravity = Vector2(0, -8)
	e.initial_velocity_min = 6.0
	e.initial_velocity_max = 14.0
	e.scale_amount_min = 4.0 * TAILLE_DU_DISQUE
	e.scale_amount_max = 8.0 * TAILLE_DU_DISQUE
	e.color_ramp = _degrade([Color(0.55, 1.0, 0.92, 0.8), Color(0.45, 0.95, 0.88, 0.5), Color(0.4, 0.9, 0.85, 0.0)])
	e.material = Affichage.materiau_additif()
	return e


func _fumee() -> CPUParticles2D:
	var e := _emetteur(16, 2.4)
	e.emission_rect_extents = Vector2(8, 3)
	e.spread = 22.0
	e.gravity = Vector2(4, -12)
	e.initial_velocity_min = 8.0
	e.initial_velocity_max = 16.0
	e.scale_amount_min = 4.0 * TAILLE_DU_DISQUE
	e.scale_amount_max = 8.0 * TAILLE_DU_DISQUE
	e.initial_velocity_min = 15.0
	e.initial_velocity_max = 25.0
	# Une fumée de cendres grises (G2), plus de fumée bleutée.
	e.color_ramp = _degrade([Color(0.16, 0.16, 0.18, 0.35), Color(0.3, 0.3, 0.32, 0.75), Color(Affichage.COULEUR_CENDRE, 0.0)])
	return e


func _fumee_de_ruine() -> CPUParticles2D:
	var e := _fumee()
	e.amount = 18
	e.lifetime = 3.0
	e.one_shot = true
	e.explosiveness = 0.6
	e.emission_rect_extents = Vector2(12, 4)
	return e


func _poussiere() -> CPUParticles2D:
	var e := _emetteur(16, 0.7)
	e.one_shot = true
	e.explosiveness = 0.9
	e.emission_rect_extents = Vector2(12, 4)
	e.spread = 80.0
	e.gravity = Vector2(0, 20)
	e.initial_velocity_min = 15.0
	e.initial_velocity_max = 35.0
	e.scale_amount_min = 2.0 * TAILLE_DU_DISQUE
	e.scale_amount_max = 4.0 * TAILLE_DU_DISQUE
	e.color_ramp = _degrade([Color(0.82, 0.86, 0.82, 0.75), Color(0.62, 0.68, 0.66, 0.0)])
	return e


## Les âmes d'une maison abandonnée s'échappent : trois volutes pâles qui montent lentement.
func _volutes_d_ames() -> CPUParticles2D:
	var e := _emetteur(3, 2.2)
	e.one_shot = true
	e.explosiveness = 0.5
	e.emission_rect_extents = Vector2(6, 3)
	e.spread = 20.0
	e.gravity = Vector2(0, -6)
	e.initial_velocity_min = 6.0
	e.initial_velocity_max = 10.0
	e.scale_amount_min = 3.0 * TAILLE_DU_DISQUE
	e.scale_amount_max = 4.5 * TAILLE_DU_DISQUE
	e.color_ramp = _degrade([Color(0.85, 1.0, 0.97, 0.0), Color(0.85, 1.0, 0.97, 0.9), Color(0.5, 0.95, 0.88, 0.0)])
	e.material = Affichage.materiau_additif()
	return e


## Quelques spores grises qui s'échappent d'un jardin gâté, par bouffées (peu de particules :
## une ville peut avoir beaucoup de jardins).
func _spores_grises() -> CPUParticles2D:
	var e := _emetteur(4, 3.0)
	e.explosiveness = 0.7
	e.emission_rect_extents = Vector2(9, 4)
	e.spread = 50.0
	e.gravity = Vector2(1.5, -3)
	e.initial_velocity_min = 2.0
	e.initial_velocity_max = 5.0
	e.scale_amount_min = 1.2 * TAILLE_DU_DISQUE
	e.scale_amount_max = 2.4 * TAILLE_DU_DISQUE
	e.color_ramp = _degrade([Color(0.62, 0.66, 0.55, 0.0), Color(0.62, 0.66, 0.55, 0.7), Color(0.5, 0.52, 0.45, 0.0)])
	return e


## Le gros nuage de poussière d'un éboulement : plus large et plus long qu'à la construction.
func _poussiere_d_eboulement() -> CPUParticles2D:
	var e := _poussiere()
	e.name = "Poussiere"
	e.amount = 30
	e.lifetime = 1.4
	e.emission_rect_extents = Vector2(16, 6)
	e.scale_amount_min = 3.0 * TAILLE_DU_DISQUE
	e.scale_amount_max = 7.0 * TAILLE_DU_DISQUE
	e.color_ramp = _degrade([Color(0.72, 0.7, 0.64, 0.85), Color(0.55, 0.53, 0.48, 0.0)])
	return e


func _etincelles() -> CPUParticles2D:
	var e := _emetteur(8, 0.7)
	e.one_shot = true
	e.explosiveness = 0.8
	e.emission_rect_extents = Vector2(8, 5)
	e.spread = 40.0
	e.gravity = Vector2(0, -10)
	e.initial_velocity_min = 10.0
	e.initial_velocity_max = 25.0
	e.scale_amount_min = 1.0 * TAILLE_DU_DISQUE
	e.scale_amount_max = 2.0 * TAILLE_DU_DISQUE
	e.color_ramp = _degrade([Color(1, 1, 0.75), Color(1, 0.85, 0.3), Color(1, 0.75, 0.2, 0.0)])
	e.material = Affichage.materiau_additif()
	return e


## En pause, les flammes, fumées et cendres des feux et les spores des jardins se figent (les effets ponctuels
## d'un geste, eux, vont au bout). Les feux et les spores ne naissent qu'au passage d'un mois : pas en pause.
func figer_les_flammes(fige: bool) -> void:
	var mode := Node.PROCESS_MODE_DISABLED if fige else Node.PROCESS_MODE_INHERIT
	for p in _feux:
		for emetteur: Node in _feux[p]["emetteurs"]:
			if is_instance_valid(emetteur):
				emetteur.process_mode = mode
	for p in _spores:
		if is_instance_valid(_spores[p]):
			(_spores[p] as Node).process_mode = mode


## Lance un effet ponctuel, qui se range tout seul quand il est fini.
func _lancer(emetteur: CPUParticles2D, position_monde: Vector2) -> void:
	emetteur.position = position_monde
	add_child(emetteur)
	emetteur.emitting = true
	emetteur.finished.connect(emetteur.queue_free)


## Un feu éteint : les dernières flammes finissent leur vie, puis disparaissent.
func _eteindre(emetteur: CPUParticles2D) -> void:
	emetteur.emitting = false
	get_tree().create_timer(emetteur.lifetime + 0.2).timeout.connect(emetteur.queue_free)
