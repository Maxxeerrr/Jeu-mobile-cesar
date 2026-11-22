class_name CadenasDessine
extends Control
## Un petit cadenas tracé (anse et corps), posé sur la miniature d'un bâtiment encore fermé (REGLES.md, 18).
## Mission 2 (2026-11-22) : le mot « Fermé » ne tenait plus sur la carte ; le cadenas se reconnaît d'un coup
## d'œil, sans texte ni nouvelle image. Il ne fait que montrer : la souris passe au travers.

## Le côté du cadenas, en points d'interface.
const COTE: float = 13.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(COTE, COTE)
	visible = false


func _draw() -> void:
	var c := COTE
	# Une pastille sombre derrière, pour qu'il se lise sur n'importe quelle miniature.
	draw_circle(Vector2(c / 2.0, c / 2.0), c / 2.0 + 1.5, Color(Affichage.HUD_ENCRE_PROFONDE, 0.9))
	# L'anse : un arc ouvert vers le bas.
	var centre_anse := Vector2(c / 2.0, c * 0.42)
	draw_arc(centre_anse, c * 0.22, PI, TAU, 12, Affichage.HUD_OS, 1.6, true)
	draw_line(centre_anse + Vector2(-c * 0.22, 0), centre_anse + Vector2(-c * 0.22, c * 0.08), Affichage.HUD_OS, 1.6, true)
	draw_line(centre_anse + Vector2(c * 0.22, 0), centre_anse + Vector2(c * 0.22, c * 0.08), Affichage.HUD_OS, 1.6, true)
	# Le corps et le trou de la serrure.
	var corps := Rect2(c * 0.2, c * 0.48, c * 0.6, c * 0.38)
	draw_rect(corps, Affichage.HUD_OS)
	draw_circle(corps.get_center() + Vector2(0, -0.5), 1.1, Affichage.HUD_ENCRE_PROFONDE)
