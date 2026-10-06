extends Node2D
## Scène de départ (M0) : fond uni et un texte, tout créé dans le code.

const TEXTE: String = "Cité romaine — Godot OK"
const COULEUR_FOND: Color = Color(0.16, 0.14, 0.12)


func _ready() -> void:
	RenderingServer.set_default_clear_color(COULEUR_FOND)
	var etiquette := Label.new()
	etiquette.text = TEXTE
	etiquette.add_theme_font_size_override("font_size", 48)
	etiquette.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	etiquette.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	etiquette.size = Vector2(1280, 720)
	add_child(etiquette)
