class_name Horizon
extends CanvasLayer
## G4 : le néant autour de l'île des morts, derrière la carte (et fixe à l'écran) : un dégradé
## profond, une aurore turquoise et violette qui ondule lentement au loin, des âmes lointaines
## qui scintillent comme des étoiles, et, les mois d'orage, des éclairs silencieux.
## C'est un décor : il ne décide rien et ne capte pas la souris.

const SHADER := """
shader_type canvas_item;
uniform vec4 teinte : source_color = vec4(1.0);
uniform float eclair = 0.0;

float au_hasard(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void fragment() {
	vec2 uv = UV;
	// Le fond : plus clair et plus vert vers le haut, presque noir en bas.
	vec3 c = mix(vec3(0.07, 0.11, 0.12), vec3(0.025, 0.03, 0.04), uv.y);
	// L'aurore : deux voiles qui ondulent lentement dans le haut de l'écran.
	float t = TIME * 0.05;
	float bande1 = sin(uv.x * 5.0 + t * 3.0 + sin(uv.x * 11.0 - t * 2.0) * 0.6) * 0.06 + 0.22;
	float bande2 = sin(uv.x * 3.5 - t * 2.2 + 1.7) * 0.07 + 0.32;
	float a1 = exp(-pow((uv.y - bande1) / 0.07, 2.0)) * (0.6 + 0.4 * sin(uv.x * 23.0 + t * 9.0));
	float a2 = exp(-pow((uv.y - bande2) / 0.09, 2.0)) * (0.5 + 0.5 * sin(uv.x * 17.0 - t * 7.0));
	c += vec3(0.12, 0.45, 0.42) * a1 * 0.55 + vec3(0.32, 0.2, 0.5) * a2 * 0.4;
	// Les âmes lointaines : de petits points qui scintillent, surtout vers le haut.
	vec2 cellule = floor(uv * vec2(160.0, 90.0));
	float h = au_hasard(cellule);
	if (h > 0.985) {
		vec2 dans = fract(uv * vec2(160.0, 90.0)) - 0.5;
		float point = smoothstep(0.25, 0.0, length(dans));
		float scintille = 0.5 + 0.5 * sin(TIME * (1.0 + h * 3.0) + h * 40.0);
		c += vec3(0.6, 1.0, 0.95) * point * scintille * (1.0 - uv.y) * 0.8;
	}
	// Un éclair : tout l'horizon blanchit un instant.
	c += vec3(0.35, 0.7, 0.68) * eclair * (1.0 - uv.y * 0.6);
	COLOR = vec4(c * teinte.rgb, 1.0);
}
"""

var _fond: ColorRect
## La lumière de l'année (voir LumiereDuRoyaume).
var teinte: Color = Color.WHITE


func _init() -> void:
	layer = -10
	_fond = ColorRect.new()
	_fond.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = SHADER
	var materiau := ShaderMaterial.new()
	materiau.shader = shader
	_fond.material = materiau
	add_child(_fond)


func placer(ecran: Vector2) -> void:
	_fond.position = Vector2.ZERO
	_fond.size = ecran


func appliquer_la_lumiere(mois: float) -> void:
	teinte = LumiereDuRoyaume.teinte(mois)
	(_fond.material as ShaderMaterial).set_shader_parameter("teinte", teinte)


## La force d'un éclair en cours (0 = aucun), donnée par la météo.
func eclairer(force: float) -> void:
	(_fond.material as ShaderMaterial).set_shader_parameter("eclair", force)
