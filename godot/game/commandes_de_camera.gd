class_name CommandesDeCamera
extends RefCounted
## Déplacement et zoom de la carte, à la souris et au clavier.
##
## Elle ne touche qu'à la position et à l'échelle du calque « monde » : elle
## ne lit ni ne modifie l'état du jeu.
##
## - glisser avec le clic droit ou le clic molette → on déplace la carte ;
## - la molette → on zoome, autour du curseur ;
## - les flèches / ZQSD → on déplace la carte ; + et - → on zoome au milieu.
##
## La carte ne peut jamais sortir de l'écran : après chaque geste, la vue est
## ramenée dans les limites de la carte, et la carte est recentrée dans le sens
## où elle est plus petite que l'écran.

var _monde: Node2D
var _largeur_monde: float
var _hauteur_monde: float

## La partie de l'écran où l'on voit la carte (entre les deux barres).
var _zone := Rect2(0, 0, 640, 360)
var _zoom: float = 1.0
var _zoom_minimal: float = 0.1
## Le point du monde affiché dans le coin haut-gauche de la zone.
var _defilement := Vector2.ZERO

## Un point du monde que la vue doit pouvoir mettre au milieu, même hors de la carte (mission 2 : le Colosse, sur
## son îlot au bord gauche). Les limites de la vue s'élargissent juste assez pour lui ; sans lui (Vector2.INF), elles
## restent celles de la carte.
var point_a_atteindre := Vector2.INF

## Le glissé en cours (clic droit ou molette enfoncé).
var _glisse_en_cours := false
var _depart := Vector2.ZERO
var _derniere_position := Vector2.ZERO
var _a_glisse := false


func _init(monde: Node2D, largeur_monde: float, hauteur_monde: float) -> void:
	_monde = monde
	_largeur_monde = largeur_monde
	_hauteur_monde = hauteur_monde


## Change la partie de l'écran réservée à la carte (la barre du bas grandit
## quand une catégorie est ouverte), sans bousculer le joueur.
func definir_la_zone(zone: Rect2) -> void:
	_zone = zone
	recalculer_les_limites()


## Le point du monde qui se trouve sous ce point de l'écran.
func ecran_vers_monde(point: Vector2) -> Vector2:
	return (point - _zone.position) / _zoom + _defilement


## Le point de l'écran est-il dans la zone de la carte ?
func est_dans_la_zone(point: Vector2) -> bool:
	return _zone.has_point(point)


## Le zoom actuel (1,0 = une case fait TAILLE_CASE points).
func zoom() -> float:
	return _zoom


## Vue de départ : assez zoomée pour qu'une case se vise sans peine.
##
## On ne part pas sur la carte entière : elle tiendrait avec des cases trop
## petites pour être visées, et le glissé n'aurait aucun effet puisque tout
## serait déjà visible.
func cadrer_au_depart() -> void:
	_recalculer_le_zoom_minimal()
	_zoom = clampf(Affichage.TAILLE_CASE_CONFORTABLE / Affichage.TAILLE_CASE, _zoom_minimal, Affichage.ZOOM_MAXIMUM)
	_centrer_sur_la_carte()


## Place la vue au milieu de la carte.
func _centrer_sur_la_carte() -> void:
	_defilement = Vector2(_largeur_monde, _hauteur_monde) / 2.0 - _zone.size / _zoom / 2.0
	_ramener_la_vue_dans_la_carte()


## L'écran a changé de taille : on refait le calcul du zoom minimal et on
## remet la vue dans les clous.
func recalculer_les_limites() -> void:
	_recalculer_le_zoom_minimal()
	_zoom = maxf(_zoom, _zoom_minimal)
	_ramener_la_vue_dans_la_carte()


## Le zoom minimal est celui qui fait tenir la carte entière à l'écran :
## on ne peut donc jamais dézoomer au point de perdre la carte.
func _recalculer_le_zoom_minimal() -> void:
	_zoom_minimal = minf(
		(_zone.size.x - Affichage.MARGE * 2.0) / _largeur_monde,
		(_zone.size.y - Affichage.MARGE * 2.0) / _hauteur_monde,
	)
	_zoom_minimal = maxf(_zoom_minimal, 0.05)


## La partie du monde visible à l'écran.
func vue_du_monde() -> Rect2:
	return Rect2(_defilement, _zone.size / _zoom)


## Empêche la carte de sortir de l'écran.
##
## Dans le sens où la carte est plus petite que la vue, on la centre ;
## dans l'autre, on retient la vue aux bords de la carte.
func _ramener_la_vue_dans_la_carte() -> void:
	var vue := _zone.size / _zoom
	var milieu := _defilement + vue / 2.0

	milieu.x = _largeur_monde / 2.0 if vue.x >= _largeur_monde \
			else clampf(milieu.x, vue.x / 2.0, _largeur_monde - vue.x / 2.0)
	milieu.y = _hauteur_monde / 2.0 if vue.y >= _hauteur_monde \
			else clampf(milieu.y, vue.y / 2.0, _hauteur_monde - vue.y / 2.0)
	# Le point à atteindre (le Colosse) : la vue peut aller jusqu'à le centrer, pas plus loin. Le milieu retenu
	# ci-dessus est le bord de la carte le plus proche de ce qu'on voulait : on élargit jusqu'au point.
	if point_a_atteindre != Vector2.INF:
		var voulu := _defilement + vue / 2.0
		milieu.x = clampf(voulu.x, minf(milieu.x, point_a_atteindre.x), maxf(milieu.x, point_a_atteindre.x))
		milieu.y = clampf(voulu.y, minf(milieu.y, point_a_atteindre.y), maxf(milieu.y, point_a_atteindre.y))

	_defilement = milieu - vue / 2.0
	_appliquer()


func _appliquer() -> void:
	_monde.scale = Vector2(_zoom, _zoom)
	_monde.position = _zone.position - _defilement * _zoom


# ─── Le glissé (clic droit ou clic molette) ───

## Un glissé est-il en cours ?
func glisse_en_cours() -> bool:
	return _glisse_en_cours


## Le bouton qui déplace la carte vient d'être enfoncé.
func commencer_le_glisse(position: Vector2) -> void:
	_glisse_en_cours = true
	_a_glisse = false
	_depart = position
	_derniere_position = position


## La souris bouge pendant le glissé.
func suivre_le_glisse(position: Vector2) -> void:
	if not _glisse_en_cours:
		return
	var avant := _derniere_position
	_derniere_position = position

	if not _a_glisse and position.distance_to(_depart) < Affichage.GLISSEMENT_MINIMAL:
		return
	if not _a_glisse:
		# On rattrape le petit bout parcouru avant de dépasser le seuil.
		avant = _depart
	_a_glisse = true
	deplacer_de(position - avant)


## Le bouton est relâché. Renvoie true si c'était un simple clic (la souris
## n'a presque pas bougé) : c'est alors une demande d'annulation, pas un glissé.
func finir_le_glisse() -> bool:
	if not _glisse_en_cours:
		return false
	_glisse_en_cours = false
	return not _a_glisse


## Place ce point du monde au milieu de la zone de la carte (clic sur la mini-carte).
func centrer_sur(point_monde: Vector2) -> void:
	_defilement = point_monde - _zone.size / _zoom / 2.0
	_ramener_la_vue_dans_la_carte()


## Le point du monde au milieu de la zone de la carte (mission 2 : pour glisser d'une vue à l'autre).
func centre_de_la_vue() -> Vector2:
	return _defilement + _zone.size / _zoom / 2.0


## Met ce point au milieu de la zone, à ce zoom (borné), puis ramène la vue dans la carte.
func regarder(centre: Vector2, zoom_voulu: float) -> void:
	_zoom = clampf(zoom_voulu, _zoom_minimal, Affichage.ZOOM_MAXIMUM)
	_defilement = centre - _zone.size / _zoom / 2.0
	_ramener_la_vue_dans_la_carte()


## Le zoom qui fait tenir cette hauteur du monde dans cette part de la hauteur de la zone.
func zoom_pour_voir(hauteur_monde: float, part_de_l_ecran: float) -> float:
	return clampf(_zone.size.y * part_de_l_ecran / maxf(hauteur_monde, 1.0), _zoom_minimal, Affichage.ZOOM_MAXIMUM)


## La taille du monde (toute la carte, en unités du monde).
func taille_du_monde() -> Vector2:
	return Vector2(_largeur_monde, _hauteur_monde)


## Fait glisser la carte comme si on la tirait de ce déplacement (en points
## d'écran) : on divise par le zoom, pour qu'un geste de 10 points à l'écran
## fasse parcourir 10 points d'écran à la carte, pas 10 unités du monde.
func deplacer_de(deplacement_ecran: Vector2) -> void:
	_defilement -= deplacement_ecran / _zoom
	_ramener_la_vue_dans_la_carte()


# ─── Le zoom ───

## La molette : vers le haut, on se rapproche.
func a_la_molette(vers_le_haut: bool, position: Vector2) -> void:
	zoomer_autour_de(_zoom * (Affichage.ZOOM_PAR_CRAN if vers_le_haut else 1.0 / Affichage.ZOOM_PAR_CRAN), position)


## Les touches + et - : on zoome autour du milieu de la carte à l'écran.
func zoomer_au_milieu(vers_l_avant: bool) -> void:
	a_la_molette(vers_l_avant, _zone.get_center())


## Change le zoom en gardant sous le curseur le point de la carte qui s'y
## trouvait déjà : sans cela, la carte fuit dès qu'on zoome.
func zoomer_autour_de(zoom_voulu: float, point_ecran: Vector2) -> void:
	var nouveau_zoom := clampf(zoom_voulu, _zoom_minimal, Affichage.ZOOM_MAXIMUM)

	if is_equal_approx(nouveau_zoom, _zoom):
		return

	var avant := ecran_vers_monde(point_ecran)
	_zoom = nouveau_zoom
	var apres := ecran_vers_monde(point_ecran)

	_defilement += avant - apres
	_ramener_la_vue_dans_la_carte()
