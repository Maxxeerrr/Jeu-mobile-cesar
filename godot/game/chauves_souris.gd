class_name ChauvesSouris
extends Node2D
## Nuit 3 : de temps en temps, un petit vol de chauves-souris traverse le ciel au-dessus de l'île
## (une ombre qui bat des ailes). C'est un décor : il a son propre hasard (jamais celui du jeu),
## ne décide rien et ne capte pas la souris.

## Secondes entre deux vols (au hasard dans cet intervalle).
const ATTENTE_MIN: float = 18.0
const ATTENTE_MAX: float = 40.0
## Durée de la traversée.
const DUREE: float = 9.0

var _monde: Vector2
var _hasard := RandomNumberGenerator.new()
var _prochain: float = 6.0
## Le vol en cours : { depart, arrivee, naissance, membres: [{ decalage, phase }] } ou {}.
var _vol: Dictionary = {}


func _init(taille_du_monde: Vector2) -> void:
	_monde = taille_du_monde
	_hasard.seed = 1031
	z_index = 6


func _process(delta: float) -> void:
	var maintenant := Time.get_ticks_msec() / 1000.0
	if _vol.is_empty():
		_prochain -= delta
		if _prochain <= 0.0:
			_lancer(maintenant)
		return
	if maintenant - float(_vol["naissance"]) > DUREE:
		_vol = {}
		_prochain = _hasard.randf_range(ATTENTE_MIN, ATTENTE_MAX)
	queue_redraw()


func _lancer(maintenant: float) -> void:
	var de_gauche := _hasard.randf() < 0.5
	var y := _hasard.randf_range(0.1, 0.55) * _monde.y
	var depart := Vector2(-40.0 if de_gauche else _monde.x + 40.0, y)
	var arrivee := Vector2(_monde.x + 40.0 if de_gauche else -40.0, y + _hasard.randf_range(-0.2, 0.2) * _monde.y)
	var membres: Array[Dictionary] = []
	for i in _hasard.randi_range(4, 7):
		membres.append({"decalage": Vector2(_hasard.randf_range(-18, 18), _hasard.randf_range(-9, 9)), "phase": _hasard.randf() * TAU,
				"vitesse": _hasard.randf_range(9.0, 13.0)})
	_vol = {"depart": depart, "arrivee": arrivee, "naissance": maintenant, "membres": membres}


## Un vol est-il en train de passer ? (pour les tests et les captures)
func en_vol() -> bool:
	return not _vol.is_empty()


func lancer_maintenant() -> void:
	_lancer(Time.get_ticks_msec() / 1000.0)


func _draw() -> void:
	if _vol.is_empty():
		return
	var maintenant := Time.get_ticks_msec() / 1000.0
	var t := (maintenant - float(_vol["naissance"])) / DUREE
	var centre: Vector2 = (_vol["depart"] as Vector2).lerp(_vol["arrivee"], t)
	var sens := signf((_vol["arrivee"] as Vector2).x - (_vol["depart"] as Vector2).x)
	for m in _vol["membres"]:
		var ou: Vector2 = centre + m["decalage"] + Vector2(0, sin(maintenant * 2.0 + float(m["phase"])) * 3.0)
		var battement := sin(maintenant * float(m["vitesse"]) + float(m["phase"]))
		var aile := Vector2(4.6, -2.2 - battement * 2.6)
		# Des chauves-souris d'os pâle, cernées d'encre : elles se lisent sur le sol sombre.
		var contour := Color(0.03, 0.04, 0.05, 0.8)
		var corps := Color(0.85, 0.82, 0.74, 0.85)
		var ailes := PackedVector2Array([ou + Vector2(-aile.x, aile.y), ou + Vector2(-1.8, -0.4 * battement), ou,
				ou + Vector2(1.8, -0.4 * battement), ou + aile])
		draw_polyline(ailes, contour, 2.2, true)
		draw_polyline(ailes, corps, 1.0, true)
		draw_circle(ou + Vector2(0.3 * sens, 0.2), 1.1, contour)
		draw_circle(ou + Vector2(0.3 * sens, 0.2), 0.7, corps)
