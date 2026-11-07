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
	queue_redraw()


func _position_et_direction() -> Array:
	var i := int(_avancement)
	var t := _avancement - i
	var a := Affichage.centre_sol(_chemin[i].x, _chemin[i].y)
	var b := Affichage.centre_sol(_chemin[mini(i + 1, _chemin.size() - 1)].x, _chemin[mini(i + 1, _chemin.size() - 1)].y)
	var doux := t * t * (3.0 - 2.0 * t)
	return [a.lerp(b, doux), (b - a).normalized()]


## La barque : une coque sombre allongée dans le sens du courant, le passeur (une silhouette pâle
## encapuchonnée) et sa lanterne turquoise au bout d'une perche, avec un petit sillage.
func _draw() -> void:
	if _avancement < 0.0:
		return
	var pd := _position_et_direction()
	var p: Vector2 = pd[0] + Vector2(0, sin(Time.get_ticks_msec() / 1000.0 * 1.6) * 0.3)
	var d: Vector2 = pd[1]
	var cote := Vector2(-d.y, d.x) * 0.5
	var long := d * 4.5
	draw_colored_polygon(PackedVector2Array([p - long * 0.6 + d * 0.5, p - long * 0.3 - cote * 2.0, p + long * 0.6 - cote * 1.4,
			p + long, p + long * 0.6 + cote * 1.4, p - long * 0.3 + cote * 2.0]), Color(0.12, 0.13, 0.14))
	# Le sillage.
	draw_line(p - long * 0.7 - cote * 1.6, p - long * 1.6 - cote * 3.0, Color(Affichage.COULEUR_FLEUVE_REFLET, 0.5), 0.5, true)
	draw_line(p - long * 0.7 + cote * 1.6, p - long * 1.6 + cote * 3.0, Color(Affichage.COULEUR_FLEUVE_REFLET, 0.5), 0.5, true)
	# Le passeur, debout à l'arrière.
	var pied := p - long * 0.25
	draw_colored_polygon(PackedVector2Array([pied + Vector2(-1.1, 0), pied + Vector2(-0.6, -4.2), pied + Vector2(0, -5.0),
			pied + Vector2(0.6, -4.2), pied + Vector2(1.1, 0)]), Color(0.86, 0.84, 0.78))
	draw_circle(pied + Vector2(0, -4.1), 0.45, Color(0.05, 0.05, 0.06))
	# La perche et la lanterne.
	var bout := pied + Vector2(2.6, -5.5)
	draw_line(pied + Vector2(0.8, -2.0), bout, Color(0.75, 0.72, 0.64), 0.35, true)
	var halo := Affichage.disque_flou(16)
	draw_texture_rect(halo, Rect2(bout - Vector2(3, 3), Vector2(6, 6)), false, Color(0.4, 1.0, 0.9, 0.7))
	draw_circle(bout, 0.6, Color(0.85, 1.0, 0.97))
