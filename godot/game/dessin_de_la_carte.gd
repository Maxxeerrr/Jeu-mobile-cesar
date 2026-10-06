class_name DessinDeLaCarte
extends Node2D
## Dessine la carte avec les images (traduction de src/game/DessinDeLaCarte.ts).
##
## Il ne décide rien : il regarde l'état de la ville et le recopie à l'écran.

var _ville: Ville
var _images: Dictionary = {}
## Les cases touchées par un imprévu, à entourer pour attirer l'œil.
var _cases_a_montrer: Array[Vector2i] = []
## La case dont la fiche d'info est ouverte (ou (-1, -1)).
var case_choisie := Vector2i(-1, -1)
## L'aperçu de construction : la case visée (ou (-1, -1)) et sa couleur.
var case_visee := Vector2i(-1, -1)
var couleur_apercu := Affichage.COULEUR_APERCU_POSSIBLE


func _init(ville: Ville) -> void:
	_ville = ville
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for nom in Affichage.IMAGES:
		var texture := Affichage.image(nom)
		if texture != null:
			_images[nom] = texture


## Largeur du dessin, dans le monde.
func largeur() -> float:
	return _ville.carte.largeur * Affichage.TAILLE_CASE


## Hauteur du dessin, dans le monde.
func hauteur() -> float:
	return _ville.carte.hauteur * Affichage.TAILLE_CASE


## Redessine tout, d'après l'état actuel de la ville.
## C'est plus simple à suivre qu'un dessin partiel, et assez rapide pour 1 024 cases.
func rafraichir() -> void:
	queue_redraw()


## Entoure ces cases jusqu'au prochain appel (les imprévus du mois).
func montrer_les_cases(cases: Array[Vector2i]) -> void:
	_cases_a_montrer = cases


func _draw() -> void:
	var t := Affichage.TAILLE_CASE
	var police := ThemeDB.fallback_font

	for y in _ville.carte.hauteur:
		for x in _ville.carte.largeur:
			var c := ReglesCarte.lire_case(_ville.carte, x, y)
			var rect := Rect2(x * t, y * t, t, t)

			draw_texture_rect(_images[c.terrain], rect, false)

			if c.batiment == Case.AUCUN_BATIMENT:
				continue

			var nom_image := c.maison.niveau if c.maison != null else c.batiment

			if _images.has(nom_image):
				draw_texture_rect(_images[nom_image], rect, false)
			else:
				# Pas encore d'image : un carré de couleur et une lettre.
				var interieur := rect.grow(-2)
				draw_rect(interieur, Affichage.COULEUR_BATIMENT.get(c.batiment, Color.GRAY))
				var lettre: String = Affichage.LETTRE_BATIMENT.get(c.batiment, "?")
				draw_string(police, Vector2(x * t, y * t + t * 0.72), lettre,
						HORIZONTAL_ALIGNMENT_CENTER, t, int(t * 0.6), Affichage.COULEUR_TEXTE)

			if c.en_feu:
				draw_rect(rect.grow(-2), Affichage.COULEUR_FEU, false, 3.0)
			elif c.mois_d_inondation > 0:
				draw_rect(rect.grow(-2), Affichage.COULEUR_INONDATION, false, 3.0)

	# Les cases des imprévus, par-dessus tout le reste : un bâtiment détruit
	# laisse une case vide, mais le joueur doit voir où c'était.
	for p in _cases_a_montrer:
		draw_rect(Rect2(p.x * t, p.y * t, t, t), Affichage.COULEUR_IMPREVU, false, 2.0)

	if case_choisie.x >= 0:
		draw_rect(Rect2(case_choisie.x * t, case_choisie.y * t, t, t), Affichage.COULEUR_SELECTION, false, 2.0)

	if case_visee.x >= 0:
		var rect_apercu := Rect2(case_visee.x * t, case_visee.y * t, t, t)
		draw_rect(rect_apercu, Color(couleur_apercu, 0.55))
		draw_rect(rect_apercu, couleur_apercu, false, 2.0)
