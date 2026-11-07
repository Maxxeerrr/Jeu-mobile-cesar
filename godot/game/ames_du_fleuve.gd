class_name AmesDuFleuve
extends Node2D
## G1 « moins de cubes » : de temps en temps, une âme perdue (un visage pâle) remonte
## doucement à la surface du fleuve d'Oubli, puis se dissout. C'est un décor : elle ne porte
## aucune règle et ne change rien à la simulation.

## Jamais plus de trois âmes perdues visibles à la fois : rare, pour rester discret.
const MAXIMUM: int = 3
## Durée de la remontée d'une âme, en secondes.
const DUREE: float = 3.0
## Attente entre deux remontées, en secondes.
const ATTENTE_MINIMALE: float = 4.0
const ATTENTE_MAXIMALE: float = 9.0
## Hauteur dont une âme monte avant de se dissoudre (dans le monde).
const MONTEE: float = 4.0

var _ville: Ville
var _eau: Array[Vector2i] = []
## Chaque âme : {case, age, decalage}.
var _ames: Array[Dictionary] = []
var _attente: float = 0.0
var _hasard := RandomNumberGenerator.new()
## G2 : pendant un débordement du fleuve, les âmes perdues remontent deux fois plus souvent.
var agite: bool = false


func _init(ville: Ville) -> void:
	_ville = ville
	_hasard.seed = 20261107
	_attente = _hasard.randf_range(1.0, ATTENTE_MINIMALE)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


## Relit les cases du fleuve (après un changement de la carte).
func rafraichir() -> void:
	_eau.clear()
	for y in _ville.carte.hauteur:
		for x in _ville.carte.largeur:
			if ReglesCarte.lire_case(_ville.carte, x, y).terrain == DonneesCarte.TERRAIN_EAU:
				_eau.append(Vector2i(x, y))
	_ames = _ames.filter(func(ame: Dictionary) -> bool: return _eau.has(ame["case"]))
	queue_redraw()


func cases_d_eau() -> Array[Vector2i]:
	return _eau


func nombre_d_ames() -> int:
	return _ames.size()


func _process(delta: float) -> void:
	for ame in _ames:
		ame["age"] = float(ame["age"]) + delta
	_ames = _ames.filter(func(ame: Dictionary) -> bool: return float(ame["age"]) < DUREE)
	_attente -= delta
	if _attente <= 0.0:
		_attente = _prochaine_attente()
		if not _eau.is_empty() and _ames.size() < MAXIMUM:
			_ames.append({
				"case": _eau[_hasard.randi() % _eau.size()],
				"age": 0.0,
				"decalage": Vector2(_hasard.randf_range(-5.0, 5.0), _hasard.randf_range(-1.5, 1.5)),
			})
	queue_redraw()


## L'attente avant la prochaine remontée (deux fois plus courte quand le fleuve déborde).
func _prochaine_attente() -> float:
	var attente := _hasard.randf_range(ATTENTE_MINIMALE, ATTENTE_MAXIMALE)
	return attente / 2.0 if agite else attente


func _draw() -> void:
	var halo := Affichage.disque_flou(32)
	for ame in _ames:
		var t := float(ame["age"]) / DUREE
		# Elle apparaît, puis se dissout : son opacité monte et redescend.
		var a := sin(PI * t)
		var case_ame: Vector2i = ame["case"]
		var p := Affichage.centre_sol(case_ame.x, case_ame.y) + Vector2(ame["decalage"]) + Vector2(0, -MONTEE * t)
		draw_texture_rect(halo, Rect2(p - Vector2(6, 5), Vector2(12, 10)), false, Color(0.55, 1.0, 0.92, 0.35 * a))
		# Un visage pâle étiré vers le bas (une goutte), deux yeux et une bouche sombres.
		var visage := PackedVector2Array()
		for k in 12:
			var angle := TAU * k / 12.0
			var etirement := 1.0 + 0.9 * maxf(0.0, sin(angle))
			visage.append(p + Vector2(cos(angle) * 1.7, sin(angle) * 1.6 * etirement))
		draw_colored_polygon(visage, Color(0.86, 1.0, 0.97, 0.6 * a))
		var sombre := Color(0.12, 0.25, 0.25, 0.65 * a)
		draw_circle(p + Vector2(-0.65, -0.3), 0.32, sombre)
		draw_circle(p + Vector2(0.65, -0.3), 0.32, sombre)
		draw_circle(p + Vector2(0, 0.75), 0.36, sombre)
