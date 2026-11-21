class_name Passeur
extends Node2D
## Le Passeur et sa barque sur le fleuve d'Oubli. Un décor : aucune règle (la malédiction elle-même est
## décidée par la simulation, REGLES.md 11.2 ; lui ne fait que la mettre en scène).
##
## 2026-11-18 (retour du test de Max : « plus fluide, et une place plus importante ») :
## - il **rôde** en permanence : il glisse vers un point du fleuve, freine, dérive un moment, repart,
##   revient parfois sur ses pas. Plus de traversée d'un bout à l'autre puis de longue absence ;
## - son trajet est **lissé** au milieu du fleuve et parcouru à vitesse régulière, avec élan et freinage
##   (avant : de centre de case en centre de case, en escalier, avec un arrêt à chaque case) ;
## - il fait demi-tour en douceur, laisse un sillage en V et des ronds dans l'eau, et sa lanterne se
##   reflète sur le fleuve ;
## - quand la malédiction tombe, il se dissout et reparaît sur l'eau face aux jardins maudits, sa lanterne
##   vire au violet, et c'est d'elle que partent les traits de la malédiction (dessin_de_la_carte.gd). Il
##   reste à rôder là, lanterne violette, tant que dure la malédiction.

## Vitesse de croisière et élan (points du monde par seconde ; une case fait 32 de large).
const VITESSE: float = 11.0
const ACCELERATION: float = 4.0
## Distance de freinage : en deçà, la barque ralentit jusqu'à s'arrêter sur son point.
const FREINAGE: float = 24.0
## Pause entre deux glissades (secondes).
const PAUSE_MINIMALE: float = 3.0
const PAUSE_MAXIMALE: float = 9.0
## Longueur d'une glissade (points du monde), et autour des jardins maudits.
const GLISSADE_MINIMALE: float = 60.0
const GLISSADE_MAXIMALE: float = 260.0
const RODE_AUTOUR_DE_LA_MALEDICTION: float = 30.0
## Face aux jardins maudits, il se tient à environ deux cases (points du monde, le long du fleuve).
const RECUL_FACE_A_LA_MALEDICTION: float = 55.0
## La barque se dissout, puis reparaît ailleurs (secondes chacun).
const DUREE_DU_FONDU: float = 0.6
## Délai entre la chute de la malédiction et la frappe : le temps qu'il reparaisse face aux jardins.
const DELAI_AVANT_LA_FRAPPE: float = DUREE_DU_FONDU * 2.0 + 0.3
## Les ronds laissés derrière lui : un toutes les… (secondes), et leur durée de vie.
const INTERVALLE_DES_RONDS: float = 0.35
const VIE_D_UN_ROND: float = 2.6
## Le demi-tour : la route doit aller au moins à ce point vers la gauche ou la droite (0 à 1) pour que la
## barque se retourne, et elle se retourne à cette vitesse (sens par seconde, de -1 à 1).
const SEUIL_DE_DEMI_TOUR: float = 0.35
const VITESSE_DU_DEMI_TOUR: float = 4.0

const COULEUR_DE_LA_LANTERNE := Color(0.4, 1.0, 0.9)
const COULEUR_MAUDITE := Color(0.62, 0.42, 1.0)

## Le trajet lissé (points du monde) et la distance parcourue à chaque point.
var _trace := PackedVector2Array()
var _distances := PackedFloat32Array()
var _longueur: float = 0.0
## Où il est sur le trajet (distance), sa vitesse (signée), où il va.
var _s: float = 0.0
var _v: float = 0.0
var _cible: float = 0.0
var _pause: float = 0.0
## Le sens où regarde la barque, de -1 (gauche) à 1 (droite) : il passe par 0 au demi-tour.
var _sens_affiche: float = 1.0
var _dernier_sens: float = 1.0
## Visibilité (fondu) ; où reparaître après le fondu (-1 : nulle part).
var _opacite: float = 1.0
var _fondu: float = 0.0
var _reparaitre_a: float = -1.0
## La malédiction en cours : le point du trajet face aux jardins, -1 sans malédiction.
var _lieu_maudit: float = -1.0
var _teinte_maudite: float = 0.0
## Les ronds du sillage : { position, age }.
var _ronds: Array[Dictionary] = []
var _prochain_rond: float = 0.0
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


## Le trajet lissé, en points du monde : chaque case du chemin est ramenée vers le milieu de l'eau qui
## l'entoure (le fleuve fait 3 cases de large), puis l'escalier des cases est arrondi (coupe des coins
## de Chaikin), pour une courbe douce qui suit le fleuve.
static func trace_lisse(carte: Carte, chemin: Array[Vector2i]) -> PackedVector2Array:
	var points := PackedVector2Array()
	for p in chemin:
		var somme := Vector2.ZERO
		var n := 0
		for dy in range(-2, 3):
			for dx in range(-2, 3):
				var q := p + Vector2i(dx, dy)
				if ReglesCarte.est_dans_la_carte(carte, q.x, q.y) and ReglesCarte.lire_case(carte, q.x, q.y).terrain == DonneesCarte.TERRAIN_EAU:
					somme += Affichage.centre_sol(q.x, q.y)
					n += 1
		points.append(somme / float(n) if n > 0 else Affichage.centre_sol(p.x, p.y))
	for passe in 3:
		if points.size() < 3:
			break
		var lisse := PackedVector2Array([points[0]])
		for i in points.size() - 1:
			lisse.append(points[i].lerp(points[i + 1], 0.25))
			lisse.append(points[i].lerp(points[i + 1], 0.75))
		lisse.append(points[points.size() - 1])
		points = lisse
	return points


func _init(carte: Carte) -> void:
	_hasard.seed = 1107
	_trace = trace_lisse(carte, chemin_sur_le_fleuve(carte))
	_distances.resize(_trace.size())
	for i in _trace.size():
		_distances[i] = 0.0 if i == 0 else _distances[i - 1] + _trace[i].distance_to(_trace[i - 1])
	_longueur = _distances[_distances.size() - 1] if _trace.size() > 0 else 0.0
	# Il commence quelque part sur le fleuve, pas toujours au même bout.
	_s = _longueur * _hasard.randf_range(0.2, 0.8)
	_cible = _s
	_pause = _hasard.randf_range(1.0, 3.0)
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


## Le Passeur est-il sur le fleuve (et pas dissous) ?
func en_route() -> bool:
	return _longueur > 0.0 and _opacite > 0.0


## La malédiction tombe sur ces cases : il se dissout et reparaît face à elles (sans cases : il reste où
## il est, mais sa lanterne vire quand même au violet).
func apparaitre(cases: Array[Vector2i] = []) -> void:
	if _longueur <= 0.0:
		return
	var lieu := _s
	if not cases.is_empty():
		var centre := Vector2.ZERO
		for p in cases:
			centre += Affichage.centre_sol(p.x, p.y)
		lieu = _distance_la_plus_proche(centre / float(cases.size()))
		# Il se tient un peu à l'écart (on voit le trait partir de sa lanterne), du côté du fleuve où il y a
		# de la place (pas contre un bout du trajet).
		var recul := RECUL_FACE_A_LA_MALEDICTION if lieu < _longueur / 2.0 else -RECUL_FACE_A_LA_MALEDICTION
		lieu = clampf(lieu + recul, 0.0, _longueur)
	_lieu_maudit = lieu
	if absf(lieu - _s) > RODE_AUTOUR_DE_LA_MALEDICTION:
		_reparaitre_a = lieu
		_fondu = -1.0
	_cible = lieu
	_pause = 0.0


## A-t-il fini de reparaître (la frappe peut partir de sa lanterne) ? Sans fleuve, rien à attendre.
func pret_a_frapper() -> bool:
	return _longueur <= 0.0 or (_fondu == 0.0 and _opacite >= 1.0)


## La malédiction est finie : il reprend sa ronde sur tout le fleuve, lanterne turquoise.
func lever_la_malediction() -> void:
	_lieu_maudit = -1.0


## Où est sa lanterne (dans le monde) : la malédiction en part.
func lanterne() -> Vector2:
	if _longueur <= 0.0:
		return Vector2.ZERO
	return _position() + Vector2((LANTERNE.x - MILIEU_DE_LA_COQUE.x) * COTE * _sens_affiche, (LANTERNE.y - MILIEU_DE_LA_COQUE.y) * COTE)


## Le point du trajet le plus proche d'un point du monde (en distance parcourue).
func _distance_la_plus_proche(point: Vector2) -> float:
	var meilleure := 0.0
	var ecart := INF
	for i in _trace.size():
		var e := _trace[i].distance_squared_to(point)
		if e < ecart:
			ecart = e
			meilleure = _distances[i]
	return meilleure


## Le point du trajet à la distance `s`, et la direction du trajet à cet endroit.
func _point_a(s: float) -> Array:
	var i := _distances.bsearch(clampf(s, 0.0, _longueur))
	i = clampi(i, 1, _trace.size() - 1)
	var a := _trace[i - 1]
	var b := _trace[i]
	var longueur := maxf(_distances[i] - _distances[i - 1], 0.001)
	var t := clampf((s - _distances[i - 1]) / longueur, 0.0, 1.0)
	return [a.lerp(b, t), (b - a).normalized()]


## Le sens (-1 gauche, 1 droite) où la barque devrait regarder pour avancer là où elle va maintenant.
func _sens_de_la_route() -> float:
	if absf(_v) < 0.01:
		return _sens_affiche
	var direction: Vector2 = _point_a(_s)[1] * signf(_v)
	if absf(direction.x) <= SEUIL_DE_DEMI_TOUR:
		return signf(_sens_affiche) if _sens_affiche != 0.0 else 1.0
	return -1.0 if direction.x < 0.0 else 1.0


func _position() -> Vector2:
	return _point_a(_s)[0]


## La prochaine glissade : un point plus loin (ou en arrière) sur le fleuve ; près des jardins maudits
## pendant la malédiction.
func _choisir_une_cible() -> void:
	if _lieu_maudit >= 0.0:
		_cible = clampf(_lieu_maudit + _hasard.randf_range(-RODE_AUTOUR_DE_LA_MALEDICTION, RODE_AUTOUR_DE_LA_MALEDICTION), 0.0, _longueur)
		return
	var pas := _hasard.randf_range(GLISSADE_MINIMALE, GLISSADE_MAXIMALE)
	# Il continue plutôt dans le même sens (deux fois sur trois), sauf au bout du fleuve.
	var sens := _dernier_sens if _hasard.randf() < 0.66 else -_dernier_sens
	if _s + sens * pas > _longueur - 20.0 or _s + sens * pas < 20.0:
		sens = -sens
	_cible = clampf(_s + sens * pas, 10.0, _longueur - 10.0)


func _process(delta: float) -> void:
	if _longueur <= 0.0:
		return
	# Le fondu : il se dissout (-1), puis reparaît ailleurs (+1).
	if _fondu < 0.0:
		_opacite = maxf(0.0, _opacite - delta / DUREE_DU_FONDU)
		if _opacite <= 0.0:
			_s = _reparaitre_a
			_v = 0.0
			_ronds.clear()
			_fondu = 1.0
	elif _fondu > 0.0:
		_opacite = minf(1.0, _opacite + delta / DUREE_DU_FONDU)
		if _opacite >= 1.0:
			_fondu = 0.0

	# Glisser vers la cible : élan, croisière, freinage ; puis une pause à dériver.
	var reste := _cible - _s
	if absf(reste) < 1.0 and absf(_v) < 1.0:
		_v = 0.0
		_pause -= delta
		if _pause <= 0.0 and _fondu == 0.0:
			_choisir_une_cible()
			_pause = _hasard.randf_range(PAUSE_MINIMALE, PAUSE_MAXIMALE) * (0.6 if _lieu_maudit >= 0.0 else 1.0)
	else:
		var voulue := signf(reste) * VITESSE * clampf(absf(reste) / FREINAGE, 0.15, 1.0)
		_v = move_toward(_v, voulue, ACCELERATION * delta * (2.0 if signf(voulue) != signf(_v) else 1.0))
		# Pendant un demi-tour, la barque attend d'être retournée avant d'avancer (2026-11-21, retour du
		# testeur : « il fait du moonwalk » — elle glissait un instant à reculons).
		var tournee := clampf(_sens_affiche * _sens_de_la_route(), 0.0, 1.0)
		_s = clampf(_s + _v * delta * tournee, 0.0, _longueur)

	# Le sens de la barque suit sa route (le demi-tour prend un instant). Seulement quand la route va
	# franchement à gauche ou à droite : sur un bout de fleuve presque vertical, elle garde son sens au
	# lieu de se retourner sans arrêt.
	if absf(_v) > 0.5:
		var direction: Vector2 = _point_a(_s)[1] * signf(_v)
		if absf(direction.x) > SEUIL_DE_DEMI_TOUR:
			_dernier_sens = -1.0 if direction.x < 0.0 else 1.0
	_sens_affiche = move_toward(_sens_affiche, _dernier_sens, delta * VITESSE_DU_DEMI_TOUR)
	_teinte_maudite = move_toward(_teinte_maudite, 1.0 if _lieu_maudit >= 0.0 else 0.0, delta * 0.8)

	# Les ronds du sillage : plus serrés quand il file, un seul de temps en temps quand il dérive.
	_prochain_rond -= delta * (1.0 if absf(_v) > 1.0 else 0.25)
	if _prochain_rond <= 0.0 and _opacite > 0.5:
		_prochain_rond = INTERVALLE_DES_RONDS
		_ronds.append({"position": _position() + Vector2(0, 1.5), "age": 0.0})
	var vivants: Array[Dictionary] = []
	for r in _ronds:
		r["age"] += delta
		if r["age"] < VIE_D_UN_ROND:
			vivants.append(r)
	_ronds = vivants
	queue_redraw()


## La barque : une gravure (assets/vie/passeur.png, générée le 2026-11-11) qui regarde vers le bas à
## droite ; elle est retournée quand la barque part vers la gauche.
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
	if _longueur <= 0.0 or _opacite <= 0.0:
		return
	var image := _init_image()
	if image == null:
		return
	var temps := Time.get_ticks_msec() / 1000.0
	var halo := Affichage.disque_flou(32)
	var pd := _point_a(_s)
	var vitesse := absf(_v) / VITESSE
	# Il tangue : plus vite à l'arrêt (il dérive), il se penche un peu quand il file.
	var centre: Vector2 = pd[0] + Vector2(0, sin(temps * 1.4) * 0.6)
	var arriere: Vector2 = -(pd[1] as Vector2) * signf(_v) if absf(_v) > 0.1 else Vector2.ZERO
	var couleur_lanterne := COULEUR_DE_LA_LANTERNE.lerp(COULEUR_MAUDITE, _teinte_maudite)
	var a := _opacite

	# Sur l'eau, à plat : les ronds du sillage qui s'élargissent et s'effacent.
	for r in _ronds:
		var age: float = r["age"] / VIE_D_UN_ROND
		draw_set_transform(r["position"], 0.0, Vector2(1.0, 0.45))
		draw_arc(Vector2.ZERO, COTE * (0.18 + 0.4 * age), 0.0, TAU, 26, Color(Affichage.COULEUR_FLEUVE_REFLET, 0.32 * (1.0 - age) * a), 0.6, true)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Le sillage en V derrière la poupe, d'autant plus long qu'il file.
	if vitesse > 0.15:
		var poupe := centre + arriere * COTE * 0.3 + Vector2(0, 2.0)
		var cote := Vector2(-arriere.y, arriere.x)
		for s in [-1.0, 1.0]:
			var bout: Vector2 = poupe + (arriere * 0.9 + cote * s * 0.42) * COTE * (0.4 + 0.8 * vitesse)
			draw_line(poupe, bout, Color(Affichage.COULEUR_FLEUVE_REFLET, 0.35 * vitesse * a), 0.8, true)
			draw_line(poupe.lerp(bout, 0.15), poupe.lerp(bout, 0.7), Color(Affichage.COULEUR_FLEUVE_REFLET, 0.18 * vitesse * a), 2.2, true)
	# L'ombre de la coque.
	draw_set_transform(centre + Vector2(0, 2.0), 0.0, Vector2(1.0, 0.45))
	draw_texture_rect(halo, Rect2(Vector2(-COTE * 0.42, -COTE * 0.3), Vector2(COTE * 0.84, COTE * 0.6)), false, Color(0, 0.03, 0.05, 0.55 * a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	# Le reflet de la lanterne, étiré sur l'eau sous la barque.
	var x_lanterne := (LANTERNE.x - MILIEU_DE_LA_COQUE.x) * COTE * _sens_affiche
	var scintille := 0.75 + 0.25 * sin(temps * 7.3) * sin(temps * 3.1)
	draw_set_transform(centre + Vector2(x_lanterne, 5.0), 0.0, Vector2(0.35, 1.0))
	draw_texture_rect(halo, Rect2(Vector2(-8, -3), Vector2(16, 14)), false, Color(couleur_lanterne, 0.28 * scintille * a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# La barque. Au demi-tour, elle s'amincit puis se retourne (le sens passe par 0).
	var largeur := _sens_affiche if absf(_sens_affiche) > 0.08 else 0.08 * signf(_sens_affiche + 0.0001)
	var roulis := sin(temps * 1.1) * 0.025 + sin(temps * 2.3) * 0.01 + (_v / VITESSE) * 0.03
	draw_set_transform(centre, roulis, Vector2(largeur, 1.0))
	draw_texture_rect(image, Rect2(-MILIEU_DE_LA_COQUE * COTE, Vector2(COTE, COTE)), false, Color(1, 1, 1, a))
	# La lanterne : une flamme qui vacille (turquoise, violette pendant la malédiction).
	var lueur := (LANTERNE - MILIEU_DE_LA_COQUE) * COTE
	var rayon := COTE * (0.2 + 0.04 * scintille + 0.08 * _teinte_maudite)
	draw_texture_rect(halo, Rect2(lueur - Vector2(rayon, rayon), Vector2(rayon, rayon) * 2.0), false, Color(couleur_lanterne, (0.5 + 0.15 * scintille) * a))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
