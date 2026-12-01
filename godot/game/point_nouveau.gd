class_name PointNouveau
extends Control
## Audit PC (2026-12-01) : un petit point d'or qui respire, dans le coin haut droit de son parent (un onglet ou une
## carte du menu de construction), tant qu'un bâtiment qui vient de s'ouvrir n'a pas été regardé. Il remplace la
## pastille « Nouveaux bâtiments : … » (héritage du téléphone, où rien d'autre ne pouvait le dire).

const COTE: float = 7.0


func _init() -> void:
	name = "PointNouveau"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	offset_left = -COTE - 2.0
	offset_right = -2.0
	offset_top = 2.0
	offset_bottom = 2.0 + COTE
	visible = false


func _process(_delta: float) -> void:
	if visible:
		modulate.a = 0.65 + 0.35 * sin(Time.get_ticks_msec() / 1000.0 * 4.0)
		queue_redraw()


func _draw() -> void:
	var centre := Vector2(COTE, COTE) / 2.0
	draw_circle(centre, COTE / 2.0, Color(0, 0, 0, 0.6))
	draw_circle(centre, COTE / 2.0 - 1.0, Affichage.HUD_OR)
	draw_circle(centre + Vector2(-0.8, -0.8), 1.0, Color(1, 1, 1, 0.6))
