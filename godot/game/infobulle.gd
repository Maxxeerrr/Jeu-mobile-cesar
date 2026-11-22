class_name Infobulle
extends Label
## Une petite bulle de texte qui apparaît au survol (bâtiment du menu, case
## de la carte). Elle ne fait qu'informer : aucune action ne passe par elle,
## et elle laisse passer la souris.

const MARGE_ECRAN: float = 4.0
## L'écart entre le curseur et la bulle, pour ne pas cacher ce qu'on vise.
const DECALAGE_CURSEUR := Vector2(14, 16)
## La largeur au-delà de laquelle le texte passe à la ligne (points d'interface : environ 630 pixels
## à l'échelle 2,25 ; une bulle de bâtiment fermé tient alors sur 6 à 8 lignes).
const LARGEUR_MAX: float = 280.0


func _init() -> void:
	add_theme_font_size_override("font_size", Affichage.TEXTE_HUD_MIN)
	add_theme_color_override("font_color", Affichage.HUD_TEXTE)
	add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.05, 0.8))
	add_theme_constant_override("outline_size", 2)
	add_theme_stylebox_override("normal", ThemeHud.bulle())
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false


## Montre la bulle près du curseur (en dessous à droite, ou ailleurs si elle
## sortirait de l'écran).
func montrer_pres_du_curseur(texte: String, curseur: Vector2) -> void:
	_ecrire(texte)
	_poser(curseur + DECALAGE_CURSEUR)


## Montre la bulle juste au-dessus d'un rectangle (un bouton du menu).
func montrer_au_dessus(texte: String, cible: Rect2) -> void:
	_ecrire(texte)
	_poser(Vector2(cible.get_center().x - size.x / 2.0, cible.position.y - size.y - MARGE_ECRAN))


## Montre la bulle juste sous un rectangle (une pastille de la barre du haut).
func montrer_en_dessous(texte: String, cible: Rect2) -> void:
	if texte == "":
		cacher()
		return
	_ecrire(texte)
	_poser(Vector2(cible.get_center().x - size.x / 2.0, cible.end.y + MARGE_ECRAN))


func cacher() -> void:
	visible = false


## La bulle prend la taille de son texte, sans dépasser une largeur qui se lit d'un coup d'œil
## (LARGEUR_MAX points) ni l'écran : une ligne trop longue passe à la ligne entre deux mots.
## (2026-11-22, mission 2 : la bulle d'un bâtiment fermé sortait de l'écran.)
func _ecrire(texte: String) -> void:
	text = texte
	var largeur_permise := minf(LARGEUR_MAX, _taille_de_l_ecran().x - 2.0 * MARGE_ECRAN)
	autowrap_mode = TextServer.AUTOWRAP_OFF
	custom_minimum_size = Vector2.ZERO
	size = Vector2.ZERO
	var naturelle := get_combined_minimum_size()
	if naturelle.x > largeur_permise:
		autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		custom_minimum_size = Vector2(largeur_permise, 0.0)
		size = Vector2(largeur_permise, 0.0)
		# Le texte se replie sur cette largeur : la hauteur minimale change (Godot ne la recalcule pas seul).
		update_minimum_size()
		size = get_combined_minimum_size()
	else:
		size = naturelle
	visible = true


## Garde la bulle entière à l'écran.
func _poser(voulu: Vector2) -> void:
	var ecran := _taille_de_l_ecran()
	position = Vector2(
		clampf(voulu.x, MARGE_ECRAN, maxf(MARGE_ECRAN, ecran.x - size.x - MARGE_ECRAN)),
		clampf(voulu.y, MARGE_ECRAN, maxf(MARGE_ECRAN, ecran.y - size.y - MARGE_ECRAN)))


## La taille de l'écran, en points d'interface (hors de l'arbre, pour les tests : 1920 × 1080 à
## l'échelle de l'interface).
func _taille_de_l_ecran() -> Vector2:
	if is_inside_tree():
		return get_viewport_rect().size
	return Vector2(1920, 1080) / Affichage.ECHELLE_INTERFACE
