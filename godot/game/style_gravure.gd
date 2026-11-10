class_name StyleBoxGravure
extends StyleBox
## La « matière » de toute l'interface (nuit 3, DESIGN_REFONTE.md §5) : une plaque d'ardoise
## en dégradé, avec un grain fin, un bord de métal patiné, un liseré turquoise à l'intérieur et,
## pour les panneaux, quatre petits losanges d'os aux coins. Dessinée par le code : nette à
## toutes les tailles d'écran.
##
## C'est une boîte de style Godot : on la donne aux panneaux, boutons, bulles et fenêtres comme
## n'importe quelle autre. Elle ne décide rien.

enum Forme { BISEAU, ROND, ONGLET }

var forme: Forme = Forme.BISEAU
var fond_haut := Affichage.HUD_ENCRE
var fond_bas := Affichage.HUD_ENCRE_PROFONDE
var bord := Affichage.HUD_METAL
var epaisseur_bord: float = 1.0
var lisere := Affichage.HUD_LISERE
## Taille des coins coupés (biseau), en points.
var biseau: float = 3.0
var coins_ornes := false
## Ombre portée sous la plaque (0 = aucune).
var ombre: float = 0.0
## Une lueur autour du bord (bouton actif, focus clavier). Transparente = aucune.
var lueur := Color(0, 0, 0, 0)
## Un filet coloré en bas (onglet actif) ou en haut (barre). Transparent = aucun.
var filet_bas := Color(0, 0, 0, 0)
var grain: bool = true

## Le grain de l'ardoise, fabriqué une fois pour toutes les plaques.
static var _texture_grain: Texture2D


static func texture_grain() -> Texture2D:
	if _texture_grain != null:
		return _texture_grain
	var bruit := FastNoiseLite.new()
	bruit.seed = 7
	bruit.frequency = 0.09
	bruit.fractal_octaves = 3
	var image := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	for y in 128:
		for x in 128:
			var v := bruit.get_noise_2d(x, y) * 0.5 + 0.5
			# Des stries fines, comme une pierre clivée : le grain suit un peu la diagonale.
			var strie := 0.5 + 0.5 * sin((x * 0.7 + y * 1.3) * 0.35 + v * 6.0)
			var a := clampf(v * 0.7 + strie * 0.3, 0.0, 1.0)
			image.set_pixel(x, y, Color(1, 1, 1, a))
	_texture_grain = ImageTexture.create_from_image(image)
	return _texture_grain


func _init() -> void:
	content_margin_left = 6
	content_margin_right = 6
	content_margin_top = 3
	content_margin_bottom = 3


## Le contour de la plaque (polygone fermé) dans ce rectangle, rétréci de `retrait`.
func contour(rect: Rect2, retrait: float = 0.0) -> PackedVector2Array:
	var r := rect.grow(-retrait)
	var points := PackedVector2Array()
	if forme == Forme.ROND:
		var centre := r.get_center()
		var rayon := minf(r.size.x, r.size.y) / 2.0
		for i in 40:
			var angle := TAU * i / 40.0
			points.append(centre + Vector2(cos(angle), sin(angle)) * rayon)
		return points
	var b := maxf(0.0, minf(biseau - retrait * 0.4, minf(r.size.x, r.size.y) / 2.0))
	var bas := 0.0 if forme == Forme.ONGLET else b
	points.append_array([
		r.position + Vector2(b, 0), Vector2(r.end.x - b, r.position.y),
		Vector2(r.end.x, r.position.y + b), Vector2(r.end.x, r.end.y - bas),
		Vector2(r.end.x - bas, r.end.y), Vector2(r.position.x + bas, r.end.y),
		Vector2(r.position.x, r.end.y - bas), Vector2(r.position.x, r.position.y + b)])
	return points


func _couleurs_du_degrade(points: PackedVector2Array, rect: Rect2) -> PackedColorArray:
	var couleurs := PackedColorArray()
	for p in points:
		var t := clampf((p.y - rect.position.y) / maxf(rect.size.y, 1.0), 0.0, 1.0)
		couleurs.append(fond_haut.lerp(fond_bas, t))
	return couleurs


func _ferme(points: PackedVector2Array) -> PackedVector2Array:
	var boucle := points.duplicate()
	boucle.append(points[0])
	return boucle


func _draw(canvas: RID, rect: Rect2) -> void:
	var rs := RenderingServer
	if ombre > 0.0:
		var ombre_pts := contour(rect.grow(0.5))
		for i in ombre_pts.size():
			ombre_pts[i] += Vector2(0, ombre)
		rs.canvas_item_add_polygon(canvas, ombre_pts, PackedColorArray([Color(0, 0, 0, 0.35)]))
	if lueur.a > 0.0:
		for k in 3:
			var halo := _ferme(contour(rect.grow(1.0 + k * 1.2)))
			rs.canvas_item_add_polyline(canvas, halo, PackedColorArray([Color(lueur, lueur.a * (0.55 - k * 0.15))]), 1.4, true)

	var points := contour(rect)
	rs.canvas_item_add_polygon(canvas, points, _couleurs_du_degrade(points, rect))
	if grain:
		var dedans := rect.grow(-maxf(epaisseur_bord, 1.0) - (biseau * 0.3 if forme != Forme.ROND else minf(rect.size.x, rect.size.y) * 0.15))
		if dedans.size.x > 2 and dedans.size.y > 2:
			rs.canvas_item_add_texture_rect(canvas, dedans, texture_grain().get_rid(), true, Color(1, 1, 1, 0.045))
	if filet_bas.a > 0.0:
		var y := rect.end.y - 1.0
		rs.canvas_item_add_line(canvas, Vector2(rect.position.x + biseau, y), Vector2(rect.end.x - biseau, y), filet_bas, 2.0, true)

	if lisere.a > 0.0:
		rs.canvas_item_add_polyline(canvas, _ferme(contour(rect, epaisseur_bord + 1.2)), PackedColorArray([lisere]), 0.6, true)
	if epaisseur_bord > 0.0 and bord.a > 0.0:
		# Le bord de métal, plus clair en haut (la lumière vient d'en haut à gauche, STYLE.md §3).
		var contour_bord := _ferme(contour(rect, epaisseur_bord / 2.0))
		var couleurs := PackedColorArray()
		for p in contour_bord:
			var t := clampf((p.y - rect.position.y) / maxf(rect.size.y, 1.0), 0.0, 1.0)
			couleurs.append(bord.lightened(0.18).lerp(bord.darkened(0.25), t))
		rs.canvas_item_add_polyline(canvas, contour_bord, couleurs, epaisseur_bord, true)

	if coins_ornes and forme != Forme.ROND:
		var s := 2.6
		for coin in [rect.position + Vector2(biseau * 0.5, biseau * 0.5), Vector2(rect.end.x - biseau * 0.5, rect.position.y + biseau * 0.5),
				Vector2(rect.end.x - biseau * 0.5, rect.end.y - biseau * 0.5), Vector2(rect.position.x + biseau * 0.5, rect.end.y - biseau * 0.5)]:
			var c: Vector2 = coin
			var losange := PackedVector2Array([c + Vector2(0, -s), c + Vector2(s, 0), c + Vector2(0, s), c + Vector2(-s, 0)])
			rs.canvas_item_add_polygon(canvas, losange, PackedColorArray([Affichage.HUD_CREUX]))
			var petit := PackedVector2Array([c + Vector2(0, -s + 0.9), c + Vector2(s - 0.9, 0), c + Vector2(0, s - 0.9), c + Vector2(-s + 0.9, 0)])
			rs.canvas_item_add_polygon(canvas, petit, PackedColorArray([Affichage.HUD_OS, Affichage.HUD_OS, Affichage.HUD_OS.darkened(0.35), Affichage.HUD_OS]))


## Une copie modifiable (pour faire un état « survol » à partir d'un état « normal »).
func copie() -> StyleBoxGravure:
	var s := StyleBoxGravure.new()
	for nom in ["forme", "fond_haut", "fond_bas", "bord", "epaisseur_bord", "lisere", "biseau", "coins_ornes",
			"ombre", "lueur", "filet_bas", "grain", "content_margin_left", "content_margin_right",
			"content_margin_top", "content_margin_bottom"]:
		s.set(nom, get(nom))
	return s
