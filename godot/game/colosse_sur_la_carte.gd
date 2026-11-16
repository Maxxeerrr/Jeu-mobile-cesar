class_name ColosseSurLaCarte
extends Node2D
## Le Colosse du Roi Sans-Tête (REGLES.md, 17.3) dessiné sur son propre îlot flottant, juste au bord de la carte :
## il ne prend la place d'aucun bâtiment (aucune règle de terrain), et monte d'une image à chaque étage bâti.
## Affichage seul : il lit `ville.etages_du_colosse`. Images : `assets/monde/colosse_1.png` à `colosse_6.png`
## (mission Scenario du 2026-11-16, `experimentation_visuelle/scenario/mission_colosse/`).

const DOSSIER: String = "res://assets/monde/colosse_%d.png"
## Le centre de l'îlot, en fraction de la taille du monde (hors du grand losange de la carte, en haut à gauche).
const POSITION: Vector2 = Vector2(0.10, 0.37)
## La hauteur de la statue dans le monde (une habitation fait environ 45) : elle domine la ville.
const HAUTEUR: float = 300.0
const LARGEUR_DE_L_ILOT: float = 150.0

const COULEUR_DESSUS := Color("4b524f")
const COULEUR_GAUCHE := Color("343a37")
const COULEUR_DROITE := Color("252a28")

var _images: Array[Texture2D] = []
var _centre: Vector2
var etages: int = 0


func _init(taille_du_monde: Vector2) -> void:
	_centre = POSITION * taille_du_monde
	for i in range(1, 7):
		_images.append(load(DOSSIER % i))
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


## À appeler quand la ville change : la statue suit le nombre d'étages bâtis (0 : l'îlot nu).
func changer(nouveaux_etages: int) -> void:
	var e := clampi(nouveaux_etages, 0, _images.size())
	if e != etages:
		etages = e
		queue_redraw()


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	# L'îlot flotte doucement, comme les ruines du fond (rochers_flottants.gd).
	var c := _centre + Vector2(0, sin(Time.get_ticks_msec() / 1000.0 * 0.3) * 3.0)
	var t := LARGEUR_DE_L_ILOT * 0.5
	var haut := c + Vector2(0, -t * 0.5)
	var droite := c + Vector2(t, 0)
	var bas := c + Vector2(0, t * 0.5)
	var gauche := c + Vector2(-t, 0)
	var pointe := c + Vector2(t * 0.1, t * 1.1)
	draw_colored_polygon(PackedVector2Array([gauche, bas, pointe]), COULEUR_GAUCHE)
	draw_colored_polygon(PackedVector2Array([bas, droite, pointe]), COULEUR_DROITE)
	draw_colored_polygon(PackedVector2Array([haut, droite, bas, gauche]), COULEUR_DESSUS)
	draw_polyline(PackedVector2Array([haut, droite, pointe, gauche, haut]), Affichage.COULEUR_CONTOUR_SOL, 1.0)
	if etages <= 0:
		return
	var image := _images[etages - 1]
	if image == null:
		return
	var largeur := HAUTEUR * float(image.get_width()) / float(image.get_height())
	# Le pied du socle posé un peu au-dessous du milieu de l'îlot.
	draw_texture_rect(image, Rect2(c.x - largeur / 2.0, c.y + t * 0.32 - HAUTEUR, largeur, HAUTEUR), false)
