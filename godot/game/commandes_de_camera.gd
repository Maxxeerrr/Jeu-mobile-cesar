class_name CommandesDeCamera
extends RefCounted
## Déplacement et zoom de la carte, au doigt et à la souris
## (traduction de src/game/CommandesDeCamera.ts).
##
## Elle ne touche qu'à la position et à l'échelle du calque « monde » : elle
## ne lit ni ne modifie l'état du jeu.
##
## - un doigt (ou le bouton de la souris) qui glisse → on déplace la carte ;
## - deux doigts qui s'écartent → on zoome, autour du point entre les doigts ;
## - la molette → on zoome, autour du curseur.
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

## Les doigts posés : numéro du doigt → position à l'écran.
var _doigts: Dictionary = {}
var _depart := Vector2.ZERO
var _ecart_entre_les_doigts: float = 0.0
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


## Vue de départ : assez zoomée pour qu'une case se touche au doigt.
##
## On ne part pas sur la carte entière : sur un écran de téléphone en
## paysage, elle tiendrait avec des cases trop petites pour être visées, et
## le glissé n'aurait aucun effet puisque tout serait déjà visible.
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

	_defilement = milieu - vue / 2.0
	_appliquer()


func _appliquer() -> void:
	_monde.scale = Vector2(_zoom, _zoom)
	_monde.position = _zone.position - _defilement * _zoom


# ─── Les gestes ───

## Y a-t-il un doigt posé sur la carte ?
func a_des_doigts() -> bool:
	return not _doigts.is_empty()


## Un doigt se pose.
func au_toucher(doigt: int, position: Vector2) -> void:
	if _doigts.is_empty():
		_a_glisse = false
		_depart = position
	_doigts[doigt] = position
	_ecart_entre_les_doigts = 0.0


## Un doigt bouge.
func au_deplacement(doigt: int, position: Vector2) -> void:
	if not _doigts.has(doigt):
		return

	var avant: Vector2 = _doigts[doigt]
	_doigts[doigt] = position

	if _doigts.size() >= 2:
		_pincer()
		return

	if not _a_glisse and position.distance_to(_depart) < Affichage.GLISSEMENT_MINIMAL:
		return

	_a_glisse = true

	# On divise par le zoom : un doigt qui parcourt 10 points d'écran doit
	# parcourir 10 points d'écran sur la carte, pas 10 unités du monde.
	_defilement -= (position - avant) / _zoom
	_ramener_la_vue_dans_la_carte()


## Un doigt se lève. Renvoie true si c'était un toucher bref (le dernier
## doigt, sans avoir glissé ni pincé) : c'est alors une case qu'on vise.
func au_relachement(doigt: int) -> bool:
	if not _doigts.has(doigt):
		return false

	_doigts.erase(doigt)
	_ecart_entre_les_doigts = 0.0

	return _doigts.is_empty() and not _a_glisse


## La molette : vers le haut, on se rapproche.
func a_la_molette(vers_le_haut: bool, position: Vector2) -> void:
	_zoomer_autour_de(_zoom * (1.18 if vers_le_haut else 0.85), position)


func _pincer() -> void:
	_a_glisse = true

	var positions: Array = _doigts.values()
	var premier: Vector2 = positions[0]
	var second: Vector2 = positions[1]
	var ecart := premier.distance_to(second)

	if _ecart_entre_les_doigts == 0.0:
		_ecart_entre_les_doigts = ecart
		return

	_zoomer_autour_de(_zoom * (ecart / _ecart_entre_les_doigts), (premier + second) / 2.0)
	_ecart_entre_les_doigts = ecart


## Change le zoom en gardant sous le doigt le point de la carte qui s'y
## trouvait déjà : sans cela, la carte fuit dès qu'on zoome.
func _zoomer_autour_de(zoom_voulu: float, point_ecran: Vector2) -> void:
	var zoom := clampf(zoom_voulu, _zoom_minimal, Affichage.ZOOM_MAXIMUM)

	if is_equal_approx(zoom, _zoom):
		return

	var avant := ecran_vers_monde(point_ecran)
	_zoom = zoom
	var apres := ecran_vers_monde(point_ecran)

	_defilement += avant - apres
	_ramener_la_vue_dans_la_carte()
