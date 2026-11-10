class_name Etalonnage
extends CanvasLayer
## Nuit 3 : l'étalonnage de tout l'écran de jeu (la ville et le néant, **pas** l'interface, qui est
## dans un calque au-dessus). C'est la « direction d'ambiance » de DESIGN_REFONTE.md §2 : il fait
## nuit au royaume, mais la ville brille.
##
## - **Nuit** : les tons moyens s'assombrissent (courbe), les lumières restent claires ; le sol
##   devient sombre et calme, les bâtiments et les lampes ressortent.
## - **Ombres colorées** : les parties sombres prennent la teinte de la saison (turquoise, violet,
##   braise, bleu d'aube) ; les lumières prennent une teinte chaude.
## - **Halo** : ce qui est très lumineux (flammes, lampes, lueurs) bave doucement autour de lui.
## - La saison glisse au fil des mois du jeu (LumiereDuRoyaume.etalonnage) ; figée en pause.
##
## C'est un décor : rien ici ne décide du jeu, et il ne capte pas la souris.

const SHADER := """
shader_type canvas_item;
uniform sampler2D ecran : hint_screen_texture, filter_linear, repeat_disable;
uniform vec3 ombres = vec3(0.1, 0.45, 0.48);
uniform vec3 lumieres = vec3(1.0, 0.92, 0.8);
uniform float nuit = 0.5;
uniform float saturation = 1.2;
uniform float halo = 0.6;
uniform float force = 1.0;

void fragment() {
	vec3 c = texture(ecran, SCREEN_UV).rgb;
	// Le halo : on regarde autour (un anneau de 8 points, alterné près / loin) ce qui est très clair.
	// Un seul anneau : l'étalonnage coûtait jusqu'à 2,5 ms par image avec deux.
	vec2 pas = SCREEN_PIXEL_SIZE * 9.0;
	vec3 autour = vec3(0.0);
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.7853982;
		vec2 d = vec2(cos(a), sin(a)) * (i % 2 == 0 ? 1.0 : 2.2);
		autour += texture(ecran, SCREEN_UV + d * pas).rgb;
	}
	autour /= 8.0;
	vec3 clair = max(autour - vec3(0.55), vec3(0.0)) * 1.8;

	float l = dot(c, vec3(0.2126, 0.7152, 0.0722));
	// La nuit : une courbe qui creuse les tons moyens et garde les lumières.
	vec3 g = pow(c, vec3(1.0 + nuit));
	g = mix(g, c, smoothstep(0.62, 0.95, l));
	// Ombres teintées, lumières réchauffées.
	float poids_ombre = 1.0 - smoothstep(0.0, 0.5, l);
	float poids_lumiere = smoothstep(0.45, 0.95, l);
	g += ombres * 0.13 * poids_ombre;
	g *= mix(vec3(1.0), lumieres, poids_lumiere * 0.6);
	// Des couleurs plus franches.
	float lg = dot(g, vec3(0.2126, 0.7152, 0.0722));
	g = mix(vec3(lg), g, saturation);
	g += clair * halo * mix(vec3(1.0), lumieres, 0.5);
	COLOR = vec4(mix(c, g, force), 1.0);
}
"""

var _voile: ColorRect
var _materiau: ShaderMaterial


func _init() -> void:
	layer = 1
	_voile = ColorRect.new()
	_voile.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_voile.set_anchors_preset(Control.PRESET_FULL_RECT)
	var shader := Shader.new()
	shader.code = SHADER
	_materiau = ShaderMaterial.new()
	_materiau.shader = shader
	_voile.material = _materiau
	add_child(_voile)


## La saison de ce moment de l'année (mois continu, voir LumiereDuRoyaume).
func appliquer(mois: float) -> void:
	var e := LumiereDuRoyaume.etalonnage(mois)
	_materiau.set_shader_parameter("ombres", e["ombres"])
	_materiau.set_shader_parameter("lumieres", e["lumieres"])
	_materiau.set_shader_parameter("nuit", e["nuit"])


## 0 : rien (écran d'origine) ; 1 : étalonnage complet (pour comparer avant / après).
func regler_la_force(force: float) -> void:
	_materiau.set_shader_parameter("force", force)


func materiau() -> ShaderMaterial:
	return _materiau
