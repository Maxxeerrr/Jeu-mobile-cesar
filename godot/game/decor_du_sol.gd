class_name DecorDuSol
extends RefCounted
## Le petit décor dessiné du sol, cuit une fois avec lui (rien ne bouge) : herbe sèche, fleurs
## d'asphodèle, os, éclats de cristal, rochers, détails du sable des chemins, stèles des
## parcelles, et la falaise sous la carte. Tout est tiré de la case (toujours le même dessin pour
## une case donnée) et rassemblé dans un Lot ou des Traits pour être dessiné en quelques appels.
## (Sorti de dessin_de_la_carte.gd le 2026-11-11, sans rien changer au dessin.)


## Des formes de couleur rassemblées pour être dessinées d'un seul coup (un maillage).
## Dessiner mille cases une à une coûtait plus de 10 ms par image ; en lot, c'est un seul appel.
class Lot:
	var sommets := PackedVector2Array()
	var couleurs := PackedColorArray()

	## Un polygone convexe, découpé en éventail à partir de son premier point.
	func polygone(points: PackedVector2Array, couleur: Color) -> void:
		for i in range(1, points.size() - 1):
			sommets.append(points[0])
			sommets.append(points[i])
			sommets.append(points[i + 1])
			for k in 3:
				couleurs.append(couleur)

	func ajouter(autre: Lot) -> void:
		sommets.append_array(autre.sommets)
		couleurs.append_array(autre.couleurs)

	func maillage() -> ArrayMesh:
		var maillage := ArrayMesh.new()
		if sommets.is_empty():
			return maillage
		var tableaux := []
		tableaux.resize(Mesh.ARRAY_MAX)
		tableaux[Mesh.ARRAY_VERTEX] = sommets
		tableaux[Mesh.ARRAY_COLOR] = couleurs
		maillage.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tableaux)
		return maillage


## Des petits traits de couleurs différentes, de même épaisseur, dessinés en un seul appel.
class Traits:
	var points := PackedVector2Array()
	var couleurs := PackedColorArray()

	func ajouter(depart: Vector2, arrivee: Vector2, couleur: Color) -> void:
		points.append(depart)
		points.append(arrivee)
		couleurs.append(couleur)

	func dessiner(calque: CanvasItem, epaisseur: float) -> void:
		if not points.is_empty():
			calque.draw_multiline_colors(points, couleurs, epaisseur)


## Une case de chemin sur douze environ porte un détail dans le sable des âmes : un visage
## effacé (ses yeux luisent parfois d'un peu de turquoise), des traces de pas, ou un petit os.
## Toujours le même pour une case donnée.
static func detail_du_sable(decor: Lot, os_noirs: Traits, os_pales: Traits, x: int, y: int) -> void:
	var h := absi(hash(Vector3i(x, y, 96)))
	if h % 12 != 0:
		return
	var c := Affichage.centre_sol(x, y) + Vector2(((h >> 6) % 9 - 4) * 0.8, ((h >> 10) % 5 - 2) * 0.6)
	var creux := Affichage.COULEUR_SABLE.darkened(0.35)
	match (h >> 14) % 3:
		0:
			var yeux := creux.lerp(Affichage.COULEUR_ACCENT, 0.35) if (h >> 18) % 3 == 0 else creux
			decor.polygone(petit_losange(c + Vector2(-1.5, -0.6), 0.7), yeux)
			decor.polygone(petit_losange(c + Vector2(1.5, -0.6), 0.7), yeux)
			decor.polygone(PackedVector2Array([c + Vector2(-0.8, 1.0), c + Vector2(0, 0.6), c + Vector2(0.8, 1.0), c + Vector2(0, 1.6)]), creux)
		1:
			for k in 3:
				var pas := c + Vector2(-3.0 + k * 2.6, -0.8 + k * 1.1 + (0.5 if k % 2 == 0 else -0.5))
				decor.polygone(petit_losange(pas, 0.6), creux)
		_:
			var bout_a := c + Vector2(-1.8, -0.5)
			var bout_b := c + Vector2(1.8, 0.5)
			os_noirs.ajouter(bout_a, bout_b, Color(0.05, 0.05, 0.05))
			os_pales.ajouter(bout_a, bout_b, Affichage.COULEUR_OS_DU_SOL)


## Un petit losange (pour une fleur, un nœud d'os…).
static func petit_losange(centre: Vector2, rayon: float) -> PackedVector2Array:
	return PackedVector2Array([centre + Vector2(0, -rayon), centre + Vector2(rayon, 0), centre + Vector2(0, rayon), centre + Vector2(-rayon, 0)])


## De l'herbe sèche, des fleurs d'asphodèle (pâles, un cœur turquoise), un os oublié ou un éclat de cristal.
static func vegetation(decor: Lot, fins: Traits, os_noirs: Traits, os_pales: Traits, x: int, y: int, h: int) -> void:
	var c := Affichage.centre_sol(x, y)
	# Le hachage ne fait que 32 bits : l'os et le cristal ont chacun le leur.
	var h2 := absi(hash(Vector3i(x, y, 98)))
	var h3 := absi(hash(Vector3i(x, y, 97)))
	if h2 % 100 < 4:
		var o := c + Vector2(((h2 >> 8) % 15 - 7) * 0.9, ((h2 >> 14) % 7 - 3) * 0.7)
		var bout_a := o + Vector2(-2.2, -0.6)
		var bout_b := o + Vector2(2.2, 0.6)
		os_noirs.ajouter(bout_a, bout_b, Color(0.05, 0.05, 0.05))
		os_pales.ajouter(bout_a, bout_b, Affichage.COULEUR_OS_DU_SOL)
		decor.polygone(petit_losange(bout_a - Vector2(0.1, 0.1), 0.95), Affichage.COULEUR_OS_DU_SOL)
		decor.polygone(petit_losange(bout_b + Vector2(0.1, 0.1), 0.95), Affichage.COULEUR_OS_DU_SOL)
	elif h3 % 100 < 3:
		var k := c + Vector2(((h3 >> 8) % 13 - 6) * 0.9, ((h3 >> 14) % 5 - 2) * 0.7)
		decor.polygone(PackedVector2Array([k + Vector2(-1.6, 0.3), k + Vector2(0, -4.0), k + Vector2(1.6, 0.3)]), Color(0.03, 0.12, 0.12))
		decor.polygone(PackedVector2Array([k + Vector2(-1.2, 0), k + Vector2(0, -3.2), k + Vector2(1.2, 0)]), Affichage.COULEUR_ACCENT)
		fins.ajouter(k + Vector2(0.5, -0.4), k + Vector2(0.1, -2.4), Color(0.85, 1.0, 0.97))
	if (h >> 4) % 100 < 45:
		var p := c + Vector2(((h >> 9) % 13 - 6) * 0.9, ((h >> 13) % 7 - 3) * 0.7)
		fins.ajouter(p, p + Vector2(-1.3, -2.3), Affichage.COULEUR_BRIN)
		fins.ajouter(p, p + Vector2(0.1, -3.0), Affichage.COULEUR_BRIN)
		fins.ajouter(p, p + Vector2(1.4, -2.1), Affichage.COULEUR_BRIN)
	if (h >> 17) % 100 < 12:
		var f := c + Vector2(((h >> 21) % 11 - 5) * 1.0, ((h >> 25) % 5 - 2) * 0.8)
		fins.ajouter(f, f + Vector2(0, -3.2), Affichage.COULEUR_BRIN)
		decor.polygone(petit_losange(f + Vector2(0, -3.6), 1.1), Affichage.COULEUR_ASPHODELE)
		decor.polygone(petit_losange(f + Vector2(0, -3.6), 0.45), Affichage.COULEUR_ACCENT)


## La carte flotte dans le vide : on voit l'épaisseur de terre sous ses deux bords du bas,
## avec des strates verticales et un bas irrégulier.
static func falaise(calque: Node2D, largeur: int, hauteur: int) -> void:
	var gauche := Affichage.losange(0, hauteur - 1)[3]
	var bas := Affichage.losange(largeur - 1, hauteur - 1)[2]
	var droite := Affichage.losange(largeur - 1, 0)[1]
	_face_de_falaise(calque, gauche, bas, Affichage.COULEUR_FALAISE_GAUCHE, 1)
	_face_de_falaise(calque, bas, droite, Affichage.COULEUR_FALAISE_DROITE, 2)


static func _face_de_falaise(calque: Node2D, depart: Vector2, arrivee: Vector2, couleur: Color, graine: int) -> void:
	var pas := 40
	var haut := PackedVector2Array()
	var dessous := PackedVector2Array()
	for i in pas + 1:
		var point := depart.lerp(arrivee, i / float(pas))
		haut.append(point)
		var irregularite := (absi(hash(Vector2i(i, graine))) % 100) / 100.0
		dessous.append(point + Vector2(0, Affichage.HAUTEUR_FALAISE * (0.55 + 0.45 * irregularite)))
	var contour := haut.duplicate()
	for i in range(pas, -1, -1):
		contour.append(dessous[i])
	calque.draw_colored_polygon(contour, couleur)
	# Des strates verticales, de longueurs différentes.
	for i in range(1, pas):
		var longueur := Affichage.HAUTEUR_FALAISE * (0.25 + 0.6 * ((absi(hash(Vector2i(i, graine + 7))) % 100) / 100.0))
		calque.draw_line(haut[i], haut[i] + Vector2(0, longueur), Affichage.COULEUR_FALAISE_STRIES, 0.4)
	var bord_du_bas := dessous.duplicate()
	calque.draw_polyline(bord_du_bas, Affichage.COULEUR_CONTOUR_SOL, 0.9)
	calque.draw_line(haut[0], dessous[0], Affichage.COULEUR_CONTOUR_SOL, 0.9)
	calque.draw_line(haut[pas], dessous[pas], Affichage.COULEUR_CONTOUR_SOL, 0.9)


## Quelques traits courts, toujours aux mêmes endroits, pour que l'aplat ne soit pas plat.
static func motif(fins: Traits, x: int, y: int, couleur: Color) -> void:
	var c := Affichage.centre_sol(x, y)
	for i in 3:
		var h := absi(hash(Vector3i(x, y, i)))
		var u := 0.2 + (h % 100) / 100.0 * 0.6
		var v := 0.2 + ((h >> 8) % 100) / 100.0 * 0.6
		var p := c + Vector2((u - v) * 10.0, (u + v - 1.0) * 5.0)
		fins.ajouter(p - Vector2(1.6, 0.8), p + Vector2(1.6, 0.8), couleur)


## Deux cailloux gris à contour noir, la face de dessous plus sombre.
static func rocher(decor: Lot, noirs: Traits, x: int, y: int) -> void:
	var c := Affichage.centre_sol(x, y)
	for i in 2:
		var h := absi(hash(Vector3i(x, y, 10 + i)))
		var centre := c + Vector2((h % 9 - 4) * 1.2, ((h >> 8) % 5 - 2) * 0.8)
		var taille := 3.6 + (h % 3) * 0.8
		var points := PackedVector2Array()
		for k in 9:
			var angle := TAU * k / 9.0
			points.append(centre + Vector2(cos(angle) * taille, sin(angle) * taille * 0.65 - taille * 0.35))
		decor.polygone(points, Affichage.COULEUR_ROCHER)
		var dessous := PackedVector2Array()
		for k in 5:
			var angle := PI * k / 4.0
			dessous.append(centre + Vector2(cos(angle) * taille, sin(angle) * taille * 0.65 - taille * 0.35))
		decor.polygone(dessous, Affichage.COULEUR_ROCHER_OMBRE)
		for k in points.size():
			noirs.ajouter(points[k], points[(k + 1) % points.size()], Affichage.COULEUR_CONTOUR_SOL)


## La petite stèle vierge d'une parcelle qui attend ses âmes, plantée au fond du lot. Elle est
## cuite avec le sol (rien ne bouge) : redessinée à chaque image, des centaines de parcelles
## coûtaient plusieurs millisecondes.
static func stele(decor: Lot, contours: Traits, x: int, y: int) -> void:
	var pied := Affichage.centre_sol(x, y) + Vector2(1.5, -Affichage.HAUTEUR_CASE * 0.18)
	var l := 2.0
	var h := 5.5
	# L'ombre au sol, puis le flanc droit (plus sombre) et la face avant (pâle), haut arrondi.
	var ombre := PackedVector2Array()
	for k in 10:
		var angle := TAU * k / 10.0
		ombre.append(pied + Vector2(1.2, 0.2) + Vector2(cos(angle) * 2.6, sin(angle) * 2.6 * 0.45))
	decor.polygone(ombre, Color(0, 0, 0, 0.3))
	var face := PackedVector2Array([pied + Vector2(-l, 0), pied + Vector2(-l, -h + 1.2), pied + Vector2(-l * 0.6, -h + 0.2),
			pied + Vector2(0, -h - 0.2), pied + Vector2(l * 0.6, -h + 0.2), pied + Vector2(l, -h + 1.2), pied + Vector2(l, 0)])
	var flanc := PackedVector2Array([pied + Vector2(l, 0), pied + Vector2(l, -h + 1.2), pied + Vector2(l + 1.0, -h + 1.6), pied + Vector2(l + 1.0, -0.5)])
	decor.polygone(flanc, Affichage.COULEUR_STELE_OMBRE)
	decor.polygone(face, Affichage.COULEUR_STELE)
	for k in face.size():
		contours.ajouter(face[k], face[(k + 1) % face.size()], Affichage.COULEUR_CONTOUR_SOL)
	for k in range(1, 4):
		contours.ajouter(flanc[k], flanc[(k + 1) % 4], Affichage.COULEUR_CONTOUR_SOL)
