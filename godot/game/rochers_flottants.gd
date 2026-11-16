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

## Étape 2 (10_PALETTE_ET_ECLAIRAGE.md §6 et §7) : le fond du monde. Quatre ruines d'un royaume plus
## ancien (images de l'étape 0, aucune génération nouvelle) flottent sur de grands îlots hors de la
## carte, refroidies et noyées dans la brume : la profondeur, et une histoire au-delà de la ville.
## [image, position (fraction de la taille du monde), largeur dans le monde, phase].
const RUINES: Array = [
	# Déplacée vers le haut le 2026-11-16 : sa place est prise par l'îlot du Colosse (colosse_sur_la_carte.gd).
	["ruine_main", Vector2(0.30, 0.08), 210.0, 0.0],
	["ruine_couronne", Vector2(0.87, 0.13), 160.0, 1.7],
	["ruine_arche", Vector2(0.11, 0.86), 100.0, 3.1],
	["ruine_escalier", Vector2(0.88, 0.9), 170.0, 4.4],
]
const DOSSIER_DES_RUINES: String = "res://assets/monde/"
## Refroidies et un peu effacées par la distance (la brume haute passe aussi devant).
const TEINTE_DES_RUINES := Color(0.62, 0.72, 0.78, 0.92)
var _ruines: Array[Dictionary] = []

## Nuit 4 (16-17/11/2026) : l'îlot peint (image Scenario, `outils/preparer_decor_nuit4.py`) remplace le losange plat sous
## les ruines et sous le Colosse : un plateau de terre cendrée sur un cône de roche feuilletée, racines pendantes.
## Mesuré sur l'image : la rangée la plus large (les coins gauche et droit du plateau) est à 22,8 % de sa hauteur.
const IMAGE_DE_L_ILOT: Texture2D = preload("res://assets/monde/ilot_1.png")
const MILIEU_DU_PLATEAU: float = 0.228


## Dessine l'îlot peint dont le milieu du plateau est en `centre`, de demi-largeur `demi_largeur` (dans le monde).
static func dessiner_l_ilot(calque: CanvasItem, centre: Vector2, demi_largeur: float, teinte: Color = Color.WHITE) -> void:
	var image := IMAGE_DE_L_ILOT
	var largeur := demi_largeur * 2.0
	var hauteur := largeur * float(image.get_height()) / float(image.get_width())
	calque.draw_texture_rect(image, Rect2(centre.x - demi_largeur, centre.y - hauteur * MILIEU_DU_PLATEAU, largeur, hauteur), false, teinte)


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
	for r: Array in RUINES:
		var image: Texture2D = load(DOSSIER_DES_RUINES + String(r[0]) + ".png")
		if image == null:
			continue
		_ruines.append({"image": image, "centre": (r[1] as Vector2) * taille_du_monde, "largeur": float(r[2]),
				"phase": float(r[3])})
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	z_index = -1


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var temps := Time.get_ticks_msec() / 1000.0
	for r in _ruines:
		_dessiner_une_ruine(r, temps)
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


## Un grand îlot (le même dessin qu'un rocher, en plus large) et sa ruine posée dessus.
func _dessiner_une_ruine(r: Dictionary, temps: float) -> void:
	var image: Texture2D = r["image"]
	var largeur: float = r["largeur"]
	var c: Vector2 = r["centre"] + Vector2(0, sin(temps * 0.35 + float(r["phase"])) * 3.0)
	var t := largeur * 0.42
	dessiner_l_ilot(self, c, t, TEINTE_DES_RUINES.darkened(0.15))
	var hauteur := largeur * float(image.get_height()) / float(image.get_width())
	# Le pied de la ruine un peu au-dessous du milieu de l'îlot : elle s'y enfonce.
	var rect := Rect2(c.x - largeur / 2.0, c.y + t * 0.18 - hauteur, largeur, hauteur)
	draw_texture_rect(image, rect, false, TEINTE_DES_RUINES)
