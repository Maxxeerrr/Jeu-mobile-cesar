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


## Fait paraître la barque tout de suite (quand la malédiction du Passeur tombe), sauf si elle
## est déjà sur le fleuve.
func apparaitre() -> void:
	if _avancement < 0.0 and _chemin.size() >= 2:
		_avancement = 0.0
		queue_redraw()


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


## La barque du passeur : une gravure (assets/vie/passeur.png, générée le 2026-11-11) qui glisse
## dans le sens du courant, avec son ombre sur l'eau, des rides et la lueur de sa lanterne.
## L'image regarde vers le bas à droite ; elle est retournée quand la barque part vers la gauche.
const IMAGE: String = "res://assets/vie/passeur.png"
## Le côté du dessin dans le monde (une case fait 32 de large).
const COTE: float = 44.0
## Dans l'image (0 à 1) : le milieu de la coque, posé sur l'eau, et la lanterne.
const MILIEU_DE_LA_COQUE := Vector2(0.47, 0.70)
const LANTERNE := Vector2(0.84, 0.63)

static var _image: Texture2D


func _init_image() -> Texture2D:
	if _image == null and ResourceLoader.exists(IMAGE):
		_image = load(IMAGE)
	return _image


func _draw() -> void:
	if _avancement < 0.0:
		return
	var image := _init_image()
	if image == null:
		return
	var temps := Time.get_ticks_msec() / 1000.0
	var pd := _position_et_direction()
	var centre: Vector2 = pd[0] + Vector2(0, sin(temps * 1.6) * 0.5)
	var d: Vector2 = pd[1]
	var sens := -1.0 if d.x < 0.0 else 1.0
	var halo := Affichage.disque_flou(32)
	# Sur l'eau : l'ombre de la coque, puis deux rides de sillage derrière elle.
	draw_set_transform(centre + Vector2(0, 2.0), 0.0, Vector2(1.0, 0.45))
	draw_texture_rect(halo, Rect2(Vector2(-COTE * 0.42, -COTE * 0.3), Vector2(COTE * 0.84, COTE * 0.6)), false, Color(0, 0.03, 0.05, 0.55))
	# Des rides qui s'élargissent autour de la coque et s'effacent (toujours sur l'eau, à plat).
	for k in 2:
		var age := fposmod(temps * 0.45 + k * 0.5, 1.0)
		draw_arc(Vector2.ZERO, COTE * (0.3 + 0.28 * age), 0.0, TAU, 28, Color(Affichage.COULEUR_FLEUVE_REFLET, 0.4 * (1.0 - age)), 0.6, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# La barque, retournée si elle part vers la gauche (le milieu de la coque reste sur `centre`).
	draw_set_transform(centre, 0.0, Vector2(sens, 1.0))
	draw_texture_rect(image, Rect2(-MILIEU_DE_LA_COQUE * COTE, Vector2(COTE, COTE)), false)
	# La lanterne respire.
	var lueur := (LANTERNE - MILIEU_DE_LA_COQUE) * COTE
	var rayon := COTE * (0.2 + 0.03 * sin(temps * 3.1))
	draw_texture_rect(halo, Rect2(lueur - Vector2(rayon, rayon), Vector2(rayon, rayon) * 2.0), false, Color(0.4, 1.0, 0.9, 0.55))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
