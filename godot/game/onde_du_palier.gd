class_name OndeDuPalier
extends Node2D
## Mission 2 (2026-11-22) : quand la ville atteint un palier (REGLES.md, 17.2), une onde de lumière d'or part
## du cœur de la ville et la traverse ; chaque habitation où vivent des âmes s'allume un instant quand l'onde
## passe sur elle. Le nom du palier monte au-dessus de la ville (ChiffresFlottants). Un décor : il lit la ville
## au moment du palier et ne décide rien.

const DUREE: float = 2.8
## Au plus tant d'habitations allumées (une ville de 1 000 maisons resterait lisible et légère).
const HABITATIONS_MAX: int = 160
## L'onde s'aplatit comme le sol en vue isométrique (hauteur = largeur × ce rapport).
const APLATISSEMENT: float = 0.5

var _age: float = -1.0
var _centre := Vector2.ZERO
var _rayon_final: float = 1.0
## Les habitations à allumer : { position (monde), distance (dans l'onde aplatie) }.
var _habitations: Array[Dictionary] = []


func _init() -> void:
	material = Affichage.materiau_additif()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	set_process(false)


## Lance l'onde depuis `centre` (monde), sur les habitations habitées de la ville.
func lancer(ville: Ville, centre: Vector2) -> void:
	_centre = centre
	_habitations.clear()
	var loin := 60.0
	var largeur := ville.carte.largeur
	var toutes: Array[Vector2] = []
	for y in ville.carte.hauteur:
		for x in largeur:
			var c := ville.carte.cases[y * largeur + x]
			if CarteDeLumiere.est_habitee(c):
				toutes.append(Affichage.centre_sol(x, y))
	# Trop d'habitations : on en prend une sur N, régulièrement (le dessin reste le même d'une fois à l'autre).
	var pas := maxi(1, ceili(float(toutes.size()) / HABITATIONS_MAX))
	for i in range(0, toutes.size(), pas):
		var p: Vector2 = toutes[i]
		var d := _distance_aplatie(p - centre)
		loin = maxf(loin, d)
		_habitations.append({"position": p, "distance": d})
	_rayon_final = loin + 40.0
	_age = 0.0
	set_process(true)
	queue_redraw()


func en_cours() -> bool:
	return _age >= 0.0 and _age < DUREE


func nombre_d_habitations() -> int:
	return _habitations.size()


static func _distance_aplatie(v: Vector2) -> float:
	return Vector2(v.x, v.y / APLATISSEMENT).length()


func _process(delta: float) -> void:
	# Godot remet le traitement en marche à l'entrée dans l'arbre (le script a un _process) : sans onde, on se rendort.
	if _age < 0.0:
		set_process(false)
		return
	_age += delta
	if _age >= DUREE:
		_age = -1.0
		set_process(false)
	queue_redraw()


func _draw() -> void:
	if _age < 0.0:
		return
	var t := _age / DUREE
	var rayon := _rayon_final * ease(t, 0.6)
	var force := 1.0 - smoothstep(0.65, 1.0, t)
	# L'anneau : trois traits, du plus large et pâle au plus fin et vif.
	for couche in [[10.0, 0.10], [5.0, 0.22], [1.6, 0.6]]:
		_ellipse(rayon, Color(Affichage.HUD_OR, float(couche[1]) * force), float(couche[0]))
	# Les habitations s'allument quand l'anneau passe, puis s'éteignent doucement.
	var halo := Affichage.disque_flou(16)
	for h in _habitations:
		var depuis := (rayon - float(h["distance"])) / 60.0
		if depuis < 0.0 or depuis > 1.0:
			continue
		var a := (1.0 - depuis) * force
		var p: Vector2 = h["position"] - Vector2(0, 10.0 + depuis * 18.0)
		draw_texture_rect(halo, Rect2(p - Vector2(14, 14), Vector2(28, 28)), false, Color(Affichage.HUD_OR, 0.55 * a))
		draw_circle(p, 1.6, Color(Affichage.HUD_OR.lightened(0.4), a))


func _ellipse(rayon: float, couleur: Color, epaisseur: float) -> void:
	var points := PackedVector2Array()
	for k in 49:
		var angle := TAU * k / 48.0
		points.append(_centre + Vector2(cos(angle) * rayon, sin(angle) * rayon * APLATISSEMENT))
	draw_polyline(points, couleur, epaisseur, true)
