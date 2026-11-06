class_name Vignette
extends ColorRect
## Un voile qui assombrit doucement les bords de l'écran (et les teinte de bleu-vert) :
## l'œil reste au centre, sur la ville, et l'ambiance est celle d'un au-delà brumeux.
## Il ne décide rien et ne capte pas la souris.

const SHADER := """
shader_type canvas_item;
void fragment() {
	vec2 d = (UV - 0.5) * vec2(1.0, 1.1);
	float v = smoothstep(0.32, 0.9, length(d));
	COLOR = vec4(0.02, 0.07, 0.08, v * 0.6);
}
"""


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = SHADER
	var materiau := ShaderMaterial.new()
	materiau.shader = shader
	material = materiau


## Couvre tout l'écran.
func placer(ecran: Vector2) -> void:
	position = Vector2.ZERO
	size = ecran
