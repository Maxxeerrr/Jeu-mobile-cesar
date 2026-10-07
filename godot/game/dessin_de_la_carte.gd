class_name DessinDeLaCarte
extends Node2D
## Dessine la carte avec les images, en vue plongée, et l'anime
## (traduction enrichie de src/game/DessinDeLaCarte.ts).
##
## Il ne décide rien : il regarde l'état de la ville et le recopie à l'écran.
##
## Le dessin est fait de calques, du bas vers le haut :
##   sol → eau (qui ondule) → bâtiments debout → eau des crues → effets
##   (flammes, fumée, poussière…) → marques (sélection, aperçu, imprévus).

const SHADER_EAU := """
shader_type canvas_item;
// L'eau ondule : on décale doucement l'image avec des vagues, et on ajoute
// des reflets qui passent. Rien ne bouge dans la simulation.
uniform float opacite = 1.0;
void fragment() {
	vec2 uv = UV;
	uv.x += sin(TIME * 1.3 + UV.y * 6.2832 + FRAGCOORD.y * 0.015) * 0.035;
	uv.y += cos(TIME * 0.9 + UV.x * 6.2832) * 0.025;
	vec4 c = texture(TEXTURE, fract(uv));
	float reflet = 0.07 * sin(TIME * 2.0 + FRAGCOORD.x * 0.04 + FRAGCOORD.y * 0.025);
	COLOR = vec4(c.rgb + reflet, c.a * opacite);
}
"""

var _ville: Ville
var _images: Dictionary = {}
var _sol: Node2D
var _eau: Node2D
var _batiments: Node2D
var _inondation: Node2D
var _ecume: Node2D
var effets: EffetsDeLaCarte
var _marques: Node2D

## Une ferme est-elle inondée en ce moment ? (pour animer l'écume)
var _il_y_a_une_crue := false
## Les cases touchées par un imprévu, à entourer pour attirer l'œil.
var _cases_a_montrer: Array[Vector2i] = []
## La case dont la fiche d'info est ouverte (ou (-1, -1)).
var case_choisie := Vector2i(-1, -1)
## L'aperçu de construction : la case visée (ou (-1, -1)) et sa couleur.
var case_visee := Vector2i(-1, -1)
var couleur_apercu := Affichage.COULEUR_APERCU_POSSIBLE
## Aperçu d'une pose en série : les cases qu'on peut poser, et celles qu'on ne peut pas.
var serie_posable: Array[Vector2i] = []
var serie_refusee: Array[Vector2i] = []


func _init(ville: Ville) -> void:
	_ville = ville
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for nom in Affichage.IMAGES:
		var texture := Affichage.image(nom)
		if texture != null:
			_images[nom] = texture

	var shader := Shader.new()
	shader.code = SHADER_EAU

	_sol = _calque(_dessiner_le_sol)
	_eau = _calque(_dessiner_l_eau)
	_eau.material = _materiau_eau(shader, 1.0)
	_batiments = _calque(_dessiner_les_batiments)
	_inondation = _calque(_dessiner_les_inondations)
	_inondation.material = _materiau_eau(shader, 0.85)
	_ecume = _calque(_dessiner_l_ecume)

	effets = EffetsDeLaCarte.new(ville)
	add_child(effets)

	_marques = _calque(_dessiner_les_marques)


func _calque(dessiner: Callable) -> Node2D:
	var calque := Node2D.new()
	calque.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	calque.draw.connect(dessiner.bind(calque))
	add_child(calque)
	return calque


func _materiau_eau(shader: Shader, opacite: float) -> ShaderMaterial:
	var materiau := ShaderMaterial.new()
	materiau.shader = shader
	materiau.set_shader_parameter("opacite", opacite)
	return materiau


## Largeur du dessin, dans le monde.
func largeur() -> float:
	return _ville.carte.largeur * Affichage.TAILLE_CASE


## Hauteur du dessin, dans le monde.
func hauteur() -> float:
	return _ville.carte.hauteur * Affichage.HAUTEUR_CASE


## Redessine tout, d'après l'état actuel de la ville, et lance les animations
## de ce qui a changé (construction, montée de niveau, feu…).
func rafraichir() -> void:
	effets.synchroniser()
	for calque in [_sol, _eau, _batiments, _inondation, _ecume, _marques]:
		(calque as Node2D).queue_redraw()


## Entoure ces cases jusqu'au prochain appel (les imprévus du mois).
func montrer_les_cases(cases: Array[Vector2i]) -> void:
	_cases_a_montrer = cases


## Seules les marques (sélection, aperçu) ont changé.
func rafraichir_les_marques() -> void:
	_marques.queue_redraw()


func _process(_delta: float) -> void:
	# Les bâtiments en feu vacillent et ceux qui montent de niveau rebondissent :
	# il faut alors les redessiner à chaque image.
	if effets.a_des_batiments_animes():
		_batiments.queue_redraw()
	# L'écume et les ronds dans l'eau des crues bougent sans cesse.
	if _il_y_a_une_crue:
		_ecume.queue_redraw()


func _dessiner_le_sol(calque: Node2D) -> void:
	for y in _ville.carte.hauteur:
		for x in _ville.carte.largeur:
			var c := ReglesCarte.lire_case(_ville.carte, x, y)
			var rect := Affichage.rect_sol(x, y)

			# L'eau a son propre calque, qui ondule ; dessous, de l'herbe.
			var terrain := "herbe" if c.terrain == DonneesCarte.TERRAIN_EAU else c.terrain
			calque.draw_texture_rect(_images[terrain], rect, false)

			# Les routes et les parcelles vides sont posées à plat sur le sol.
			var nom_image := _nom_de_l_image(c)
			if nom_image in Affichage.POSES_A_PLAT and _images.has(nom_image):
				calque.draw_texture_rect(_images[nom_image], rect, false)


func _dessiner_l_eau(calque: Node2D) -> void:
	_il_y_a_une_crue = false
	for y in _ville.carte.hauteur:
		for x in _ville.carte.largeur:
			var c := ReglesCarte.lire_case(_ville.carte, x, y)
			# Une ferme inondée a les pieds dans l'eau : sa case devient de l'eau,
			# qui se raccorde à la rivière.
			if c.mois_d_inondation > 0:
				_il_y_a_une_crue = true
			if c.terrain == DonneesCarte.TERRAIN_EAU or c.mois_d_inondation > 0:
				calque.draw_texture_rect(_images["eau"], Affichage.rect_sol(x, y), false)


func _dessiner_les_batiments(calque: Node2D) -> void:
	var police := ThemeDB.fallback_font
	var t := Affichage.TAILLE_CASE
	var maintenant := Time.get_ticks_msec() / 1000.0

	# Rangée par rangée, de l'arrière vers l'avant : ceux de devant cachent
	# le haut de ceux de derrière.
	for y in _ville.carte.hauteur:
		for x in _ville.carte.largeur:
			var c := ReglesCarte.lire_case(_ville.carte, x, y)
			if c.batiment == Case.AUCUN_BATIMENT:
				continue
			var nom_image := _nom_de_l_image(c)
			if nom_image in Affichage.POSES_A_PLAT:
				continue

			var rect := Affichage.rect_debout(x, y)

			# Un rebond quand l'habitation vient de monter de niveau.
			var echelle := effets.echelle_de_rebond(Vector2i(x, y))
			if echelle != 1.0:
				var base := Vector2(rect.get_center().x, rect.end.y)
				rect = Rect2(base - Vector2(t * echelle / 2.0, t * echelle), Vector2(t, t) * echelle)

			# L'ombre au sol, sous le bâtiment (pas dans l'eau d'une crue).
			var sol := Affichage.rect_sol(x, y)
			if c.mois_d_inondation == 0:
				calque.draw_set_transform(Vector2(sol.get_center().x, sol.end.y - Affichage.HAUTEUR_CASE * 0.22), 0.0, Vector2(1.0, 0.32))
				calque.draw_circle(Vector2.ZERO, t * 0.46, Color(0, 0, 0, 0.28))
				calque.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

			# Un bâtiment à l'arrêt, faute de travailleurs, est grisé ; un
			# bâtiment en feu vacille, teinté d'orange.
			var teinte := Color.WHITE
			if c.est_a_l_arret():
				teinte = Color(0.5, 0.5, 0.52)
			if c.en_feu:
				var vacillement := 0.5 + 0.5 * sin(maintenant * 13.0 + x * 1.7 + y * 2.3)
				teinte = Color(1.0, 0.62 + 0.18 * vacillement, 0.45 + 0.1 * vacillement)

			if _images.has(nom_image):
				calque.draw_texture_rect(_images[nom_image], rect, false, teinte)
			else:
				# Pas encore d'image : un bloc de couleur avec une lettre.
				var bloc := rect.grow(-3)
				calque.draw_rect(bloc, Color(Affichage.COULEUR_BATIMENT.get(c.batiment, Color.GRAY)) * teinte)
				calque.draw_rect(Rect2(bloc.position, Vector2(bloc.size.x, 4)), Color(1, 1, 1, 0.18))
				var lettre: String = Affichage.LETTRE_BATIMENT.get(c.batiment, "?")
				calque.draw_string(police, Vector2(rect.position.x, rect.position.y + t * 0.72), lettre,
						HORIZONTAL_ALIGNMENT_CENTER, t, int(t * 0.6), Affichage.COULEUR_TEXTE)


## La hauteur d'eau sur une ferme inondée, en part de la hauteur de l'image.
const HAUTEUR_D_EAU: float = 0.38


func _dessiner_les_inondations(calque: Node2D) -> void:
	# Le bas de la ferme est sous l'eau (qui ondule elle aussi).
	for y in _ville.carte.hauteur:
		for x in _ville.carte.largeur:
			if ReglesCarte.lire_case(_ville.carte, x, y).mois_d_inondation > 0:
				calque.draw_texture_rect(_images["eau"], _rect_immerge(x, y), false)


## La partie immergée d'un bâtiment debout : le bas de son image.
func _rect_immerge(x: int, y: int) -> Rect2:
	var debout := Affichage.rect_debout(x, y)
	var hauteur_d_eau := debout.size.y * HAUTEUR_D_EAU
	return Rect2(debout.position.x, debout.end.y - hauteur_d_eau, debout.size.x, hauteur_d_eau)


func _dessiner_l_ecume(calque: Node2D) -> void:
	var temps := Time.get_ticks_msec() / 1000.0
	for y in _ville.carte.hauteur:
		for x in _ville.carte.largeur:
			if ReglesCarte.lire_case(_ville.carte, x, y).mois_d_inondation == 0:
				continue
			var eau := _rect_immerge(x, y)

			# La ligne d'écume, qui ondule à la surface contre la ferme.
			var points := PackedVector2Array()
			for i in 9:
				var px := eau.position.x + eau.size.x * i / 8.0
				points.append(Vector2(px, eau.position.y + sin(temps * 3.0 + px * 0.45 + y) * 1.0))
			calque.draw_polyline(points, Color(0.9, 0.97, 1.0, 0.75), 1.2)

			# Des ronds dans l'eau qui s'élargissent autour de la ferme.
			for vague in 2:
				var avancement := fposmod(temps / 2.4 + vague * 0.5 + x * 0.13, 1.0)
				var centre := Vector2(eau.get_center().x, eau.end.y - eau.size.y * 0.3)
				calque.draw_set_transform(centre, 0.0, Vector2(1.0, 0.35))
				calque.draw_arc(Vector2.ZERO, Affichage.TAILLE_CASE * (0.32 + 0.16 * avancement), 0.0, TAU, 24,
						Color(0.9, 0.97, 1.0, 0.45 * (1.0 - avancement)), 1.0)
				calque.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


func _dessiner_les_marques(calque: Node2D) -> void:
	# Les cases des imprévus : un bâtiment détruit laisse une case vide, mais
	# le joueur doit voir où c'était.
	for p in _cases_a_montrer:
		calque.draw_rect(Affichage.rect_sol(p.x, p.y), Affichage.COULEUR_IMPREVU, false, 1.5)

	if case_choisie.x >= 0:
		calque.draw_rect(Affichage.rect_sol(case_choisie.x, case_choisie.y), Affichage.COULEUR_SELECTION, false, 2.0)

	for p in serie_posable:
		_dessiner_une_case_d_apercu(calque, p, Affichage.COULEUR_APERCU_POSSIBLE)
	for p in serie_refusee:
		_dessiner_une_case_d_apercu(calque, p, Affichage.COULEUR_APERCU_REFUSE)

	if case_visee.x >= 0:
		var rect_apercu := Affichage.rect_sol(case_visee.x, case_visee.y)
		calque.draw_rect(rect_apercu, Color(couleur_apercu, 0.55))
		calque.draw_rect(rect_apercu, couleur_apercu, false, 2.0)


func _dessiner_une_case_d_apercu(calque: Node2D, p: Vector2i, couleur: Color) -> void:
	var rect := Affichage.rect_sol(p.x, p.y)
	calque.draw_rect(rect, Color(couleur, 0.55))
	calque.draw_rect(rect, couleur, false, 1.5)


## L'image d'une case : le niveau pour une habitation, sinon le bâtiment.
func _nom_de_l_image(c: Case) -> String:
	return c.maison.niveau if c.maison != null else c.batiment
