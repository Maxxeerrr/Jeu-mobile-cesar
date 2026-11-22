class_name ColosseSurLaCarte
extends Node2D
## Le Colosse du Roi Sans-Tête (REGLES.md, 17.3) dessiné sur son propre îlot flottant, juste au bord de la carte :
## il ne prend la place d'aucun bâtiment (aucune règle de terrain), et monte d'une image à chaque étage bâti.
## Affichage seul : il lit `ville.etages_du_colosse`. Images : `assets/monde/colosse_1.png` à `colosse_6.png`
## (mission Scenario du 2026-11-16, `experimentation_visuelle/scenario/mission_colosse/`).

const DOSSIER: String = "res://assets/monde/colosse_%d.png"
## Le centre de l'îlot, en fraction de la taille du monde (hors du grand losange de la carte, en haut à gauche).
## Nuit 4 : (0,10 ; 0,37) → (0,045 ; 0,30) : l'îlot peint se voit en entier, au lieu d'être caché sous le bord de la carte.
const POSITION: Vector2 = Vector2(0.045, 0.30)
## La hauteur de la statue dans le monde (une habitation fait environ 45) : elle domine la ville.
const HAUTEUR: float = 300.0
const LARGEUR_DE_L_ILOT: float = 190.0


## Mission 2 : quand un étage est bâti, la statue monte (le nouvel étage sort de la poussière, de bas en haut,
## avec des étincelles d'or sur le front du chantier). La montée se rejoue quand on vient la voir.
const DUREE_DE_LA_MONTEE: float = 2.4
const POUSSIERES: int = 9
const ETINCELLES: int = 16

var _images: Array[Texture2D] = []
var _centre: Vector2
var etages: int = 0
## La montée en cours : 0 au début, 1 finie (rien à dessiner de plus). `_ancien` : les étages d'avant.
var montee: float = 1.0
var _ancien: int = 0
var _tween_de_la_montee: Tween
## Le premier `changer` (la partie qui s'ouvre, ou une sauvegarde relue) ne fait pas monter la statue.
var _deja_pose := false
## Des tirages fixes pour la poussière et les étincelles (le même dessin d'une image à l'autre).
var _graines: PackedFloat32Array = PackedFloat32Array()


func _init(taille_du_monde: Vector2) -> void:
	_centre = POSITION * taille_du_monde
	for i in range(1, 7):
		_images.append(load(DOSSIER % i))
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 17
	for i in (POUSSIERES + ETINCELLES) * 3:
		_graines.append(hasard.randf())


## Le point du monde à mettre au milieu de l'écran pour voir la statue (mission 2 : « Voir le Colosse »).
func point_a_regarder() -> Vector2:
	return _centre + Vector2(0, LARGEUR_DE_L_ILOT * 0.5 * 0.32 - HAUTEUR * 0.5)


## À appeler quand la ville change : la statue suit le nombre d'étages bâtis (0 : l'îlot nu).
func changer(nouveaux_etages: int) -> void:
	var e := clampi(nouveaux_etages, 0, _images.size())
	if e != etages:
		var avant := etages
		etages = e
		if _deja_pose and e > avant:
			_monter_depuis(avant)
		else:
			montee = 1.0
		queue_redraw()
	_deja_pose = true


## Rejoue la montée du dernier étage (le joueur vient voir la statue qu'il vient de faire bâtir).
func celebrer() -> void:
	if etages > 0:
		_monter_depuis(etages - 1)


## Une montée est-elle en cours ?
func monte() -> bool:
	return montee < 1.0


func _monter_depuis(avant: int) -> void:
	_ancien = avant
	montee = 0.0
	if not is_inside_tree():
		montee = 1.0
		return
	if _tween_de_la_montee != null and _tween_de_la_montee.is_valid():
		_tween_de_la_montee.kill()
	_tween_de_la_montee = create_tween()
	_tween_de_la_montee.tween_property(self, "montee", 1.0, DUREE_DE_LA_MONTEE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	# L'îlot flotte doucement, comme les ruines du fond (rochers_flottants.gd).
	var c := _centre + Vector2(0, sin(Time.get_ticks_msec() / 1000.0 * 0.3) * 3.0)
	var t := LARGEUR_DE_L_ILOT * 0.5
	RochersFlottants.dessiner_l_ilot(self, c, t)
	if etages <= 0:
		return
	var image := _images[etages - 1]
	if image == null:
		return
	var largeur := HAUTEUR * float(image.get_width()) / float(image.get_height())
	# Le pied du socle posé un peu au-dessous du milieu de l'îlot.
	var pied := c.y + t * 0.32
	if montee >= 1.0:
		draw_texture_rect(image, Rect2(c.x - largeur / 2.0, pied - HAUTEUR, largeur, HAUTEUR), false)
		return
	_dessiner_la_montee(image, c.x, pied, largeur)


## La montée d'un étage : l'ancienne statue s'efface pendant que la nouvelle sort de bas en haut ; de la
## poussière au pied, des étincelles d'or et un trait de lumière sur le front du chantier.
func _dessiner_la_montee(image: Texture2D, x: float, pied: float, largeur: float) -> void:
	var front := clampf(montee * 1.15, 0.0, 1.0) # la part de la nouvelle statue déjà sortie
	if _ancien > 0 and _images[_ancien - 1] != null:
		var ancienne := _images[_ancien - 1]
		var l_ancienne := HAUTEUR * float(ancienne.get_width()) / float(ancienne.get_height())
		var effacement := 1.0 - smoothstep(0.35, 0.95, montee)
		draw_texture_rect(ancienne, Rect2(x - l_ancienne / 2.0, pied - HAUTEUR, l_ancienne, HAUTEUR), false, Color(1, 1, 1, effacement))
	var taille := Vector2(image.get_size())
	var source := Rect2(0, taille.y * (1.0 - front), taille.x, taille.y * front)
	draw_texture_rect_region(image, Rect2(x - largeur / 2.0, pied - HAUTEUR * front, largeur, HAUTEUR * front), source,
			Color(1, 1, 1, clampf(montee * 3.0, 0.0, 1.0)))
	var y_du_front := pied - HAUTEUR * front
	var eclat := 1.0 - smoothstep(0.75, 1.0, montee)
	# Le trait de lumière du chantier.
	draw_line(Vector2(x - largeur * 0.42, y_du_front), Vector2(x + largeur * 0.42, y_du_front), Color(Affichage.HUD_OR, 0.55 * eclat), 2.0, true)
	# La poussière au pied : des bouffées qui gonflent et pâlissent.
	for i in POUSSIERES:
		var g := i * 3
		var dx := (_graines[g] - 0.5) * largeur * 1.3
		var rayon := lerpf(6.0, 26.0 + 14.0 * _graines[g + 1], montee)
		var a := 0.42 * (1.0 - montee) * (0.6 + 0.4 * _graines[g + 2])
		draw_circle(Vector2(x + dx, pied - 6.0 - montee * 14.0 * _graines[g + 1]), rayon, Color(Affichage.HUD_OS.darkened(0.1), a))
	# Les étincelles : elles partent du front et montent en s'éteignant.
	for i in ETINCELLES:
		var g := (POUSSIERES + i) * 3
		var phase := fmod(montee * (1.5 + _graines[g]) + _graines[g + 1], 1.0)
		var depart := Vector2(x + (_graines[g + 2] - 0.5) * largeur * 0.8, y_du_front)
		var p := depart + Vector2(sin(phase * 6.0 + i) * 4.0, -phase * 46.0)
		draw_circle(p, 1.4 + 0.8 * _graines[g], Color(Affichage.HUD_OR.lightened(0.25), (1.0 - phase) * eclat))
