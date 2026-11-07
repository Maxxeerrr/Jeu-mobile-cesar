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

## Combien de temps (en secondes) une ruine reste noircie et fumante.
const DUREE_DES_RUINES: float = 20.0
## Durée d'un rebond de montée de niveau, en secondes.
const DUREE_DU_REBOND: float = 0.45

var _ville: Ville
## Ce qu'on a vu la dernière fois : case → [bâtiment, rang du niveau].
var _vu: Dictionary = {}
var _premiere_fois := true
## Les feux en cours : case → [flammes, fumée].
var _feux: Dictionary = {}
## Les ruines : case → instant de la destruction (secondes).
var _ruines: Dictionary = {}
## Les bâtiments qui viennent d'être posés : case → instant de la pose (secondes).
var _poses: Dictionary = {}
## Les rebonds : case → instant du début (secondes).
var _rebonds: Dictionary = {}
## Les cases détruites par un imprévu ce mois-ci (pas de poussière en plus).
var _detruites_par_un_imprevu: Dictionary = {}
## Combien d'habitations sont montées de niveau au dernier rafraîchissement (pour le son).
var montees: int = 0


func _init(ville: Ville) -> void:
	_ville = ville


func _maintenant() -> float:
	return Time.get_ticks_msec() / 1000.0


## Un incendie ou un effondrement vient de détruire ces cases.
func signaler_des_destructions(cases: Array[Vector2i]) -> void:
	for p in cases:
		_ruines[p] = _maintenant()
		_detruites_par_un_imprevu[p] = true
		_lancer(_fumee_de_ruine(), _haut_du_batiment(p))


## Compare la ville à la dernière fois et anime ce qui a changé.
func synchroniser() -> void:
	var feux_actuels := {}
	montees = 0

	for y in _ville.carte.hauteur:
		for x in _ville.carte.largeur:
			var p := Vector2i(x, y)
			var c := ReglesCarte.lire_case(_ville.carte, x, y)
			var rang := -1 if c.maison == null else ReglesMaisons.rang_de(c.maison.niveau)
			var avant: Array = _vu.get(p, [Case.AUCUN_BATIMENT, -1])

			if c.en_feu:
				feux_actuels[p] = true

			# Une ruine disparaît dès qu'on reconstruit dessus.
			if c.batiment != Case.AUCUN_BATIMENT:
				_ruines.erase(p)

			if not _premiere_fois:
				var change_de_batiment: bool = avant[0] != c.batiment
				if change_de_batiment and not _detruites_par_un_imprevu.has(p):
					_lancer(_poussiere(), Affichage.centre_sol(x, y))
					if c.batiment != Case.AUCUN_BATIMENT:
						_poses[p] = _maintenant()
				elif rang > avant[1] and avant[1] >= 0 and rang > 0:
					_rebonds[p] = _maintenant()
					montees += 1
					_lancer(_etincelles(), _haut_du_batiment(p))

			_vu[p] = [c.batiment, rang]

	_premiere_fois = false
	_detruites_par_un_imprevu.clear()

	# Les feux : on allume ceux qui démarrent, on éteint ceux qui sont finis.
	for p in feux_actuels:
		if not _feux.has(p):
			var flammes := _flammes()
			var fumee := _fumee()
			flammes.position = _haut_du_batiment(p) + Vector2(0, Affichage.TAILLE_CASE * 0.25)
			fumee.position = _haut_du_batiment(p)
			add_child(fumee)
			add_child(flammes)
			_feux[p] = [flammes, fumee]
	for p in _feux.keys():
		if not feux_actuels.has(p):
			for emetteur in _feux[p]:
				_eteindre(emetteur)
			_feux.erase(p)

	queue_redraw()


## Y a-t-il un bâtiment à redessiner à chaque image (feu, rebond) ?
func a_des_batiments_animes() -> bool:
	if not _feux.is_empty():
		return true
	for p in _poses.keys():
		if _maintenant() - float(_poses[p]) > DUREE_DE_L_ANNEAU:
			_poses.erase(p)
	if not _poses.is_empty():
		return true
	for p in _rebonds.keys():
		if _maintenant() - float(_rebonds[p]) > DUREE_DU_REBOND:
			_rebonds.erase(p)
	return not _rebonds.is_empty()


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


func _process(_delta: float) -> void:
	# On retire les poses finies (leur anneau a fini de s'étendre) ; un dernier redessin efface le dernier anneau.
	var avait_des_poses := not _poses.is_empty()
	for p in _poses.keys():
		if _maintenant() - float(_poses[p]) > DUREE_DE_L_ANNEAU:
			_poses.erase(p)
	if not _ruines.is_empty() or not _poses.is_empty() or avait_des_poses:
		queue_redraw()


## Les ruines : un tas de cendres et d'os, avec des braises qui palpitent, qui s'efface doucement.
func _draw() -> void:
	var maintenant := _maintenant()
	_dessiner_les_anneaux(maintenant)
	for p in _ruines.keys():
		var age := maintenant - float(_ruines[p])
		if age > DUREE_DES_RUINES:
			_ruines.erase(p)
			continue
		var force := 1.0 - age / DUREE_DES_RUINES
		var coins := Affichage.losange_retreci(p.x, p.y, 2.0)
		draw_colored_polygon(coins, Color(0.07, 0.08, 0.08, 0.8 * force))
		var centre := Affichage.centre_sol(p.x, p.y)
		for i in 7:
			var graine := absi(hash(Vector3i(p.x, p.y, i)))
			var u := 0.2 + (graine % 60) / 100.0
			var v := 0.2 + ((graine >> 8) % 60) / 100.0
			var point := coins[0] + (coins[1] - coins[0]) * u + (coins[3] - coins[0]) * v
			if i % 3 == 0:
				# Un éclat d'os : un petit triangle pâle à contour noir.
				var a := PackedVector2Array([point + Vector2(-1.6, 0.6), point + Vector2(0.2, -1.4), point + Vector2(1.7, 0.7)])
				draw_colored_polygon(a, Color(0.85, 0.82, 0.72, force))
				a.append(a[0])
				draw_polyline(a, Color(0.05, 0.05, 0.05, force), 0.4)
			else:
				# Une braise : un point chaud qui palpite.
				var braise := 0.5 + 0.5 * sin(maintenant * 4.0 + graine)
				draw_circle(point, 0.9 + 0.5 * braise, Color(1.0, 0.45, 0.12, force * (0.4 + 0.6 * braise)))
		draw_circle(centre, 5.0, Color(0.1, 0.1, 0.1, 0.25 * force))


## Un anneau de lumière turquoise qui s'élargit sur le sol autour d'un bâtiment qu'on vient de poser.
func _dessiner_les_anneaux(maintenant: float) -> void:
	for p in _poses.keys():
		var age := maintenant - float(_poses[p])
		if age > DUREE_DE_L_ANNEAU:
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
	var rect := Affichage.rect_debout(p.x, p.y, Affichage.echelle_de_la_case(c))
	var nom := ""
	if c.maison != null:
		nom = c.maison.niveau
	elif c.batiment != Case.AUCUN_BATIMENT:
		nom = c.batiment
	# Un tiers de la hauteur du bâtiment sous son sommet : le sommet change d'un sprite à l'autre.
	var haut := Affichage.haut_visible_du_sprite(Affichage.variante(nom, p.x, p.y))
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


func _flammes() -> CPUParticles2D:
	var e := _emetteur(56, 0.9)
	e.emission_rect_extents = Vector2(11, 5)
	e.spread = 12.0
	e.gravity = Vector2(0, -60)
	e.initial_velocity_min = 25.0
	e.initial_velocity_max = 45.0
	e.scale_amount_min = 3.0 * TAILLE_DU_DISQUE
	e.scale_amount_max = 6.0 * TAILLE_DU_DISQUE
	e.color_ramp = _degrade([Color(1, 0.95, 0.55), Color(1, 0.6, 0.12), Color(0.85, 0.2, 0.05, 0.8), Color(0.3, 0.05, 0.0, 0.0)])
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
	e.color_ramp = _degrade([Color(0.12, 0.16, 0.17, 0.35), Color(0.2, 0.25, 0.26, 0.75), Color(0.4, 0.46, 0.46, 0.0)])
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
