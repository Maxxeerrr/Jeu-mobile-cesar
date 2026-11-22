class_name CourbeDuRegne
extends Control
## La courbe du règne (mission 2, 2026-11-22) : les âmes à la fin de chaque année, en une petite ligne d'or, sur
## l'écran de fin. On voit d'un coup d'œil si la ville a grandi d'un trait, plafonné ou chuté (une disette, une
## contagion). Elle lit `ville.ames_par_an` (sim/) ; dessinée par le code, aucune image.

var _ames: Array[int] = []


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## `ames_par_an` : ville.ames_par_an (une valeur par année finie).
func lire(ames_par_an: Array[int]) -> void:
	_ames = ames_par_an.duplicate()
	queue_redraw()


## Y a-t-il de quoi tracer une courbe (au moins deux années) ?
func a_une_courbe() -> bool:
	return _ames.size() >= 2


## Le point de l'année `rang` (0 : la première), dans le rectangle du dessin.
func point_de(rang: int) -> Vector2:
	var haut := 0
	for n in _ames:
		haut = maxi(haut, n)
	var largeur := size.x - 8.0
	var hauteur := size.y - 8.0
	var x := 4.0 + largeur * (float(rang) / float(maxi(_ames.size() - 1, 1)))
	var y := 4.0 + hauteur * (1.0 - float(_ames[rang]) / float(maxi(haut, 1)))
	return Vector2(x, y)


func _draw() -> void:
	if not a_une_courbe():
		return
	# Une ligne de fond (zéro âme), puis la courbe, puis un point par année (le plus haut en plus gros).
	draw_line(Vector2(4, size.y - 4), Vector2(size.x - 4, size.y - 4), Color(Affichage.HUD_METAL, 0.5), 1.0)
	var points := PackedVector2Array()
	for i in _ames.size():
		points.append(point_de(i))
	draw_polyline(points, Color(Affichage.HUD_OR, 0.9), 1.6, true)
	var record := _ames.find(_ames.max())
	for i in points.size():
		draw_circle(points[i], 3.0 if i == record else 1.8, Affichage.HUD_OR.lightened(0.2) if i == record else Affichage.HUD_OR)
