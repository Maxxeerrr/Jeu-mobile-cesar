class_name Infobulle
extends Label
## Une petite bulle de texte qui apparaît au survol (bâtiment du menu, case
## de la carte). Elle ne fait qu'informer : aucune action ne passe par elle,
## et elle laisse passer la souris.

const MARGE_ECRAN: float = 4.0
## L'écart entre le curseur et la bulle, pour ne pas cacher ce qu'on vise.
const DECALAGE_CURSEUR := Vector2(14, 16)


func _init() -> void:
	add_theme_font_size_override("font_size", Affichage.TAILLE_TEXTE_PETIT)
	add_theme_color_override("font_color", Affichage.COULEUR_TEXTE)
	add_theme_stylebox_override("normal", Affichage.boite(Color(Affichage.COULEUR_FOND_BARRE, 0.95), Affichage.COULEUR_BORD_FICHE, 1))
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


func cacher() -> void:
	visible = false


func _ecrire(texte: String) -> void:
	text = texte
	# La bulle prend la taille de son texte.
	size = Vector2.ZERO
	size = get_combined_minimum_size()
	visible = true


## Garde la bulle entière à l'écran.
func _poser(voulu: Vector2) -> void:
	var ecran := get_viewport_rect().size
	position = Vector2(
		clampf(voulu.x, MARGE_ECRAN, ecran.x - size.x - MARGE_ECRAN),
		clampf(voulu.y, MARGE_ECRAN, ecran.y - size.y - MARGE_ECRAN))
