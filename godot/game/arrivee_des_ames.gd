class_name ArriveeDesAmes
extends Node2D
## G4 : quand la ville gagne des âmes, de petites lueurs descendent du ciel et se posent sur les
## maisons qui les accueillent. Un décor : il regarde la ville et ne décide rien.

## Une lueur pour 5 âmes gagnées, jamais plus de 12 à la fois.
const AMES_PAR_LUEUR: int = 5
const MAXIMUM: int = 12
## Durée de la descente (secondes) et hauteur de départ au-dessus du toit (dans le monde).
const DUREE: float = 2.2
const HAUTEUR: float = 60.0

var _ville: Ville
var _population: int = -1
## Les habitants de chaque maison au dernier passage : case → nombre.
var _habitants: Dictionary = {}
## Chaque lueur : {case, age, decalage}.
var _ames: Array[Dictionary] = []
var _hasard := RandomNumberGenerator.new()


static func nombre_d_arrivees(avant: int, apres: int) -> int:
	if apres <= avant:
		return 0
	return mini(MAXIMUM, (apres - avant) / AMES_PAR_LUEUR)


func _init(ville: Ville) -> void:
	_ville = ville
	_hasard.seed = 711
	material = Affichage.materiau_additif()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


func nombre_en_vol() -> int:
	return _ames.size()


## Compare la ville à la dernière fois : les maisons qui ont gagné des habitants reçoivent des lueurs.
func rafraichir() -> void:
	var gagnantes: Array[Vector2i] = []
	var habitants := {}
	var population := 0
	var cases := _ville.carte.cases
	var largeur := _ville.carte.largeur
	for y in _ville.carte.hauteur:
		for x in largeur:
			var c := cases[y * largeur + x]
			if c.maison == null:
				continue
			var n: int = ReglesMaisons.habitants_de(c.maison)
			var p := Vector2i(x, y)
			habitants[p] = n
			population += n
			if n > int(_habitants.get(p, 0)):
				gagnantes.append(p)
	var nombre := 0 if _population < 0 else nombre_d_arrivees(_population, population)
	_population = population
	_habitants = habitants
	for i in nombre:
		if gagnantes.is_empty() or _ames.size() >= MAXIMUM:
			break
		_ames.append({"case": gagnantes[_hasard.randi() % gagnantes.size()], "age": -_hasard.randf_range(0.0, 0.5),
				"decalage": Vector2(_hasard.randf_range(-4.0, 4.0), 0)})
	set_process(not _ames.is_empty())


func _process(delta: float) -> void:
	for ame in _ames:
		ame["age"] = float(ame["age"]) + delta
	_ames = _ames.filter(func(ame: Dictionary) -> bool: return float(ame["age"]) < DUREE)
	set_process(not _ames.is_empty())
	queue_redraw()


func _draw() -> void:
	var halo := Affichage.disque_flou(16)
	for ame in _ames:
		var t := float(ame["age"]) / DUREE
		if t < 0.0:
			continue
		var p: Vector2i = ame["case"]
		var arrivee := Affichage.centre_sol(p.x, p.y) - Vector2(0, Affichage.TAILLE_CASE * 0.6)
		# Elle descend en ralentissant, en ondulant un peu, et s'éteint en se posant.
		var chute := 1.0 - pow(1.0 - t, 2.0)
		var pos := arrivee + Vector2(ame["decalage"]) * (1.0 - chute) + Vector2(sin(t * 9.0) * 1.2 * (1.0 - t), -HAUTEUR * (1.0 - chute))
		var a := sin(PI * minf(t * 1.2, 1.0))
		for k in 3:
			var trace := pos - Vector2(0, (k + 1) * 2.5)
			draw_texture_rect(halo, Rect2(trace - Vector2(2, 2), Vector2(4, 4)), false, Color(0.4, 1.0, 0.9, 0.25 * a / (k + 1)))
		draw_texture_rect(halo, Rect2(pos - Vector2(6, 6), Vector2(12, 12)), false, Color(0.4, 1.0, 0.9, 0.8 * a))
		draw_circle(pos, 1.1, Color(0.9, 1.0, 0.97, a))
