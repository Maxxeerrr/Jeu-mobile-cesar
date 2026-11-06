class_name RochersFlottants
extends Node2D
## De petits rochers qui flottent dans le vide autour de la carte et montent et descendent
## doucement : l'île des morts est suspendue dans le néant. Un décor : aucune règle.

const NOMBRE: int = 16
const COULEUR_DESSUS := Color("4b524f")
const COULEUR_GAUCHE := Color("343a37")
const COULEUR_DROITE := Color("252a28")

## Chaque rocher : {centre, taille, phase, amplitude}.
var _rochers: Array[Dictionary] = []


func _init(taille_du_monde: Vector2) -> void:
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 7_11_2026
	var milieu := taille_du_monde / 2.0
	var essais := 0
	while _rochers.size() < NOMBRE and essais < 600:
		essais += 1
		# Un point autour de la carte, mais hors du grand losange (avec une marge).
		var p := Vector2(hasard.randf_range(-0.12, 1.12) * taille_du_monde.x, hasard.randf_range(-0.1, 1.2) * taille_du_monde.y)
		var dans_le_losange := absf(p.x - milieu.x) / (taille_du_monde.x * 0.5) + absf(p.y - milieu.y) / (taille_du_monde.y * 0.5)
		if dans_le_losange < 1.18:
			continue
		_rochers.append({
			"centre": p,
			"taille": hasard.randf_range(3.0, 9.0),
			"phase": hasard.randf() * TAU,
			"amplitude": hasard.randf_range(1.0, 2.5),
		})
	z_index = -1


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var temps := Time.get_ticks_msec() / 1000.0
	for r in _rochers:
		var t: float = r["taille"]
		var c: Vector2 = r["centre"] + Vector2(0, sin(temps * 0.7 + float(r["phase"])) * float(r["amplitude"]))
		var haut := c + Vector2(0, -t * 0.5)
		var droite := c + Vector2(t, 0)
		var bas := c + Vector2(0, t * 0.5)
		var gauche := c + Vector2(-t, 0)
		var pointe := c + Vector2(0, t * 1.1)
		# Les flancs, qui finissent en pointe vers le bas, puis le dessus.
		draw_colored_polygon(PackedVector2Array([gauche, bas, pointe]), COULEUR_GAUCHE)
		draw_colored_polygon(PackedVector2Array([bas, droite, pointe]), COULEUR_DROITE)
		draw_colored_polygon(PackedVector2Array([haut, droite, bas, gauche]), COULEUR_DESSUS)
		var contour := PackedVector2Array([haut, droite, pointe, gauche, haut])
		draw_polyline(contour, Affichage.COULEUR_CONTOUR_SOL, 0.8)
		draw_line(gauche, bas, Affichage.COULEUR_CONTOUR_SOL, 0.5)
		draw_line(bas, droite, Affichage.COULEUR_CONTOUR_SOL, 0.5)
