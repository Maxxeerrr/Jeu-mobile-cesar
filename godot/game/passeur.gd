class_name Passeur
extends Node2D
## G4 : de temps en temps, la barque du passeur glisse lentement sur le fleuve d'Oubli, d'un bout
## à l'autre, sa lanterne turquoise allumée. Un décor : aucune règle.

## Cases parcourues par seconde, et attente entre deux passages (secondes).
const VITESSE: float = 0.45
const ATTENTE_MINIMALE: float = 40.0
const ATTENTE_MAXIMALE: float = 90.0

var _chemin: Array[Vector2i] = []
## Où en est la barque sur son chemin (en cases), ou -1 quand elle n'est pas sur l'eau.
var _avancement: float = -1.0
var _attente: float = 0.0
var _hasard := RandomNumberGenerator.new()


## Le plus long trajet sur l'eau, de case voisine en case voisine : du bord de la carte où le
## fleuve entre jusqu'à la case d'eau la plus éloignée. Vide s'il n'y a pas de fleuve.
static func chemin_sur_le_fleuve(carte: Carte) -> Array[Vector2i]:
	var depart := Vector2i(-1, -1)
	for y in carte.hauteur:
		for x in carte.largeur:
			var au_bord := x == 0 or y == 0 or x == carte.largeur - 1 or y == carte.hauteur - 1
			if au_bord and ReglesCarte.lire_case(carte, x, y).terrain == DonneesCarte.TERRAIN_EAU:
				if depart.x < 0 or x + y < depart.x + depart.y:
					depart = Vector2i(x, y)
	var vide: Array[Vector2i] = []
	if depart.x < 0:
		return vide
	# Parcours en largeur : la case la plus éloignée du départ, et d'où l'on vient pour y aller.
	var venue := {depart: depart}
	var file: Array[Vector2i] = [depart]
	var derniere := depart
	while not file.is_empty():
		var p: Vector2i = file.pop_front()
		derniere = p
		for d in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(0, -1)]:
			var v: Vector2i = p + d
			if venue.has(v) or not ReglesCarte.est_dans_la_carte(carte, v.x, v.y):
				continue
			if ReglesCarte.lire_case(carte, v.x, v.y).terrain == DonneesCarte.TERRAIN_EAU:
				venue[v] = p
				file.append(v)
	var chemin: Array[Vector2i] = [derniere]
	while chemin[0] != depart:
		chemin.push_front(venue[chemin[0]])
	return chemin


func _init(carte: Carte) -> void:
	_hasard.seed = 1107
	_chemin = chemin_sur_le_fleuve(carte)
	_attente = _hasard.randf_range(8.0, 20.0)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


func en_route() -> bool:
	return _avancement >= 0.0


func _process(delta: float) -> void:
	if _chemin.size() < 2:
		return
	if _avancement < 0.0:
		_attente -= delta
		if _attente <= 0.0:
			_avancement = 0.0
	else:
		_avancement += delta * VITESSE
		if _avancement >= _chemin.size() - 1:
			_avancement = -1.0
			_attente = _hasard.randf_range(ATTENTE_MINIMALE, ATTENTE_MAXIMALE)
			_vient_d_arriver = true
	if _doit_redessiner():
		queue_redraw()
		_vient_d_arriver = false


## La barque vient d'arriver au bout : un dernier redessin pour l'effacer.
var _vient_d_arriver: bool = false


## Pendant l'attente, rien à dessiner : on ne redessine que la barque en route (et une fois à l'arrivée).
func _doit_redessiner() -> bool:
	return en_route() or _vient_d_arriver


func _position_et_direction() -> Array:
	var i := int(_avancement)
	var t := _avancement - i
	var a := Affichage.centre_sol(_chemin[i].x, _chemin[i].y)
	var b := Affichage.centre_sol(_chemin[mini(i + 1, _chemin.size() - 1)].x, _chemin[mini(i + 1, _chemin.size() - 1)].y)
	var doux := t * t * (3.0 - 2.0 * t)
	return [a.lerp(b, doux), (b - a).normalized()]


## La barque : une coque sombre allongée dans le sens du courant, le passeur (une silhouette pâle
## encapuchonnée) debout à l'arrière, et sa lanterne turquoise au bout d'une perche, avec un sillage.
## Elle est dessinée un peu plus grande que nature, pour se voir à distance.
const TAILLE: float = 1.8


func _draw() -> void:
	if _avancement < 0.0:
		return
	var pd := _position_et_direction()
	var centre: Vector2 = pd[0] + Vector2(0, sin(Time.get_ticks_msec() / 1000.0 * 1.6) * 0.3)
	var d: Vector2 = pd[1]
	# Au sol (aplati comme une case) : sillage puis coque, tournés dans le sens du courant.
	var sol := Transform2D(d.angle(), Vector2.ONE * TAILLE, 0.0, Vector2.ZERO)
	sol = Transform2D(0.0, Vector2(1.0, 0.5), 0.0, centre) * sol
	draw_set_transform_matrix(sol)
	draw_line(Vector2(-3.0, -1.0), Vector2(-7.5, -2.6), Color(Affichage.COULEUR_FLEUVE_REFLET, 0.6), 0.6, true)
	draw_line(Vector2(-3.0, 1.0), Vector2(-7.5, 2.6), Color(Affichage.COULEUR_FLEUVE_REFLET, 0.6), 0.6, true)
	var coque := PackedVector2Array()
	for k in 16:
		var angle := TAU * k / 16.0
		# Une coque en amande : pointue à l'avant, arrondie à l'arrière.
		var x := cos(angle) * (4.5 if cos(angle) > 0.0 else 3.2)
		coque.append(Vector2(x, sin(angle) * 1.5 * (1.0 - 0.35 * maxf(0.0, cos(angle)))))
	draw_colored_polygon(coque, Color(0.11, 0.12, 0.13))
	var bord := coque.duplicate()
	bord.append(coque[0])
	draw_polyline(bord, Color(0.32, 0.3, 0.27), 0.35, true)
	# Debout : le passeur à l'arrière, sa perche et sa lanterne.
	draw_set_transform(centre - d * Vector2(1.0, 0.5) * TAILLE * 1.4, 0.0, Vector2.ONE * TAILLE)
	draw_colored_polygon(PackedVector2Array([Vector2(-1.0, 0), Vector2(-0.6, -3.8), Vector2(0, -4.6),
			Vector2(0.6, -3.8), Vector2(1.0, 0)]), Color(0.86, 0.84, 0.78))
	draw_circle(Vector2(0, -3.7), 0.42, Color(0.05, 0.05, 0.06))
	var bout := Vector2(2.4, -5.2)
	draw_line(Vector2(0.7, -1.8), bout, Color(0.75, 0.72, 0.64), 0.3, true)
	var halo := Affichage.disque_flou(16)
	draw_texture_rect(halo, Rect2(bout - Vector2(2.5, 2.5), Vector2(5, 5)), false, Color(0.4, 1.0, 0.9, 0.75))
	draw_circle(bout, 0.5, Color(0.85, 1.0, 0.97))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
