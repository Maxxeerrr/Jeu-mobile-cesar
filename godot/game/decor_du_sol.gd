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
	if (h >> 4) % 100 < 38:
		# Nuit 4 : une touffe irrégulière (4 à 6 brins de longueurs et d'inclinaisons différentes, penchés du même
		# côté, comme sous un vent froid) au lieu de trois traits en « v » tous pareils.
		var p := c + Vector2(((h >> 9) % 13 - 6) * 0.9, ((h >> 13) % 7 - 3) * 0.7)
		var vent := (((h >> 20) % 7) - 3) * 0.25
		var brins := 4 + (h >> 23) % 3
		for b in brins:
			var hb := absi(hash(Vector3i(x, y, 200 + b)))
			var ecart := (b - (brins - 1) / 2.0) * 0.7 + ((hb % 10) - 5) * 0.06
			var longueur := 1.8 + (hb >> 4) % 15 * 0.12
			var teinte := Affichage.COULEUR_BRIN.darkened(0.25) if b % 2 == 0 else Affichage.COULEUR_BRIN
			fins.ajouter(p + Vector2(ecart * 0.5, 0), p + Vector2(ecart + vent * longueur, -longueur), teinte)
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
	# Nuit 4 : une vraie tranche de terre et de roche sous l'île (avant : 9 de haut, un aplat strié). Une lèvre de
	# terre sombre, puis des strates de roche feuilletée qui s'assombrissent vers le bas, un bas déchiqueté en
	# pointes, des fissures et des racines mortes qui pendent dans le vide.
	var pas := 64
	var h_max := Affichage.HAUTEUR_FALAISE
	var haut := PackedVector2Array()
	var profondeurs := PackedFloat32Array()
	for i in pas + 1:
		haut.append(depart.lerp(arrivee, i / float(pas)))
		var a := (absi(hash(Vector2i(i, graine))) % 100) / 100.0
		var pointe := 0.25 if (absi(hash(Vector2i(i, graine + 3))) % 100) < 22 else 0.0
		var bord := minf(minf(i, pas - i) / 6.0, 1.0)
		profondeurs.append(h_max * (0.45 + 0.3 * a + pointe) * (0.35 + 0.65 * bord))
	var contour := haut.duplicate()
	for i in range(pas, -1, -1):
		contour.append(haut[i] + Vector2(0, profondeurs[i]))
	calque.draw_colored_polygon(contour, couleur.darkened(0.35))
	# Les strates : des bandes entre des lignes parallèles au bord, chacune d'un ton, plus sombres en descendant.
	var bandes := [0.0, 0.07, 0.2, 0.34, 0.5, 0.68, 0.9]
	for k in bandes.size() - 1:
		var claire := 0.10 if k % 2 == 0 else -0.04
		var ton := couleur.lightened(claire) if claire > 0.0 else couleur.darkened(-claire)
		if k == 0:
			ton = Affichage.COULEUR_TERRE_DES_MORTS.darkened(0.35)
		ton = ton.darkened(0.08 * k)
		for i in pas:
			var y0a := minf(h_max * bandes[k] + _ondule(i, graine, k), profondeurs[i])
			var y0b := minf(h_max * bandes[k] + _ondule(i + 1, graine, k), profondeurs[i + 1])
			var y1a := minf(h_max * bandes[k + 1] + _ondule(i, graine, k + 1), profondeurs[i])
			var y1b := minf(h_max * bandes[k + 1] + _ondule(i + 1, graine, k + 1), profondeurs[i + 1])
			if y1a - y0a < 0.2 and y1b - y0b < 0.2:
				continue
			calque.draw_colored_polygon(PackedVector2Array([haut[i] + Vector2(0, y0a), haut[i + 1] + Vector2(0, y0b),
					haut[i + 1] + Vector2(0, y1b), haut[i] + Vector2(0, y1a)]), ton)
		if k > 0:
			var ligne := PackedVector2Array()
			for i in pas + 1:
				ligne.append(haut[i] + Vector2(0, minf(h_max * bandes[k] + _ondule(i, graine, k), profondeurs[i])))
			calque.draw_polyline(ligne, Affichage.COULEUR_FALAISE_STRIES, 0.6)
	# Des fissures verticales, de longueurs différentes.
	for i in range(1, pas):
		var hf := absi(hash(Vector2i(i, graine + 7)))
		if hf % 100 < 45:
			continue
		var longueur := minf(h_max * (0.15 + 0.5 * ((hf >> 8) % 100) / 100.0), profondeurs[i])
		var debut := haut[i] + Vector2(0, h_max * 0.08)
		calque.draw_polyline(PackedVector2Array([debut, debut + Vector2(1.2, longueur * 0.5), debut + Vector2(-0.4, longueur)]),
				Affichage.COULEUR_FALAISE_STRIES, 0.5)
	# Des racines mortes qui pendent sous les pointes.
	for i in range(2, pas - 1):
		var hr := absi(hash(Vector2i(i, graine + 11)))
		if hr % 100 < 78:
			continue
		var pied := haut[i] + Vector2(0, profondeurs[i] - 1.0)
		var longueur := h_max * (0.15 + 0.3 * ((hr >> 8) % 100) / 100.0)
		calque.draw_polyline(PackedVector2Array([pied, pied + Vector2(1.5, longueur * 0.4), pied + Vector2(-1.0, longueur * 0.75),
				pied + Vector2(0.6, longueur)]), Color("1a1d1b"), 0.7)
	var bord_du_bas := PackedVector2Array()
	for i in pas + 1:
		bord_du_bas.append(haut[i] + Vector2(0, profondeurs[i]))
	calque.draw_polyline(bord_du_bas, Affichage.COULEUR_CONTOUR_SOL, 1.0)
	calque.draw_line(haut[0], bord_du_bas[0], Affichage.COULEUR_CONTOUR_SOL, 0.9)
	calque.draw_line(haut[pas], bord_du_bas[pas], Affichage.COULEUR_CONTOUR_SOL, 0.9)


## Une petite ondulation des lignes de strates (toujours la même pour une colonne donnée).
static func _ondule(i: int, graine: int, k: int) -> float:
	return (float(absi(hash(Vector3i(i / 3, graine, k))) % 100) / 100.0 - 0.5) * 2.2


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
