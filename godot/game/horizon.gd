class_name Horizon
extends CanvasLayer
## G4 : le néant autour de l'île des morts, derrière la carte (et fixe à l'écran). Étape 2 : une brume
## du monde dense qui roule lentement (10 §7), une aurore turquoise lointaine, de rares âmes, et, les
## mois d'orage, des éclairs silencieux qui l'illuminent.
## C'est un décor : il ne décide rien et ne capte pas la souris.

const SHADER := """
shader_type canvas_item;
// Le temps du décor (HorlogeDuDecor) : il s'arrête quand le jeu est en pause.
global uniform float temps_du_decor;
uniform vec4 teinte : source_color = vec4(1.0);
uniform float eclair = 0.0;

// Un hasard sans sinus (le sinus de grands nombres perd sa précision sur certaines cartes graphiques :
// des blocs nets apparaissaient dans la brume).
float au_hasard(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

// Un bruit lisse (valeur interpolée) et sa somme sur quatre octaves : des volutes de brume.
float bruit(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(au_hasard(i), au_hasard(i + vec2(1.0, 0.0)), f.x),
			mix(au_hasard(i + vec2(0.0, 1.0)), au_hasard(i + vec2(1.0, 1.0)), f.x), f.y);
}
float volutes(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int k = 0; k < 4; k++) {
		v += a * bruit(p);
		p = p * 2.03 + vec2(1.7, 9.2);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 uv = UV;
	float t = temps_du_decor * 0.05;
	// Étape 2 (10 §7) : la brume du monde. Le néant n'est plus un ciel étoilé : une brume dense,
	// de `0f1819` (en bas) à `2c4642` (en haut), qui roule lentement en larges volutes.
	vec3 bas = vec3(0.059, 0.094, 0.098);
	vec3 haut = vec3(0.173, 0.275, 0.259);
	vec3 c = mix(haut, bas, smoothstep(0.0, 1.0, uv.y));
	vec2 p = vec2(uv.x * 3.2, uv.y * 2.0);
	float v1 = volutes(p + vec2(t * 0.6, t * 0.15));
	float v2 = volutes(p * 1.7 - vec2(t * 0.35, -t * 0.1) + vec2(4.0));
	float nappes = smoothstep(0.35, 0.8, v1 * 0.65 + v2 * 0.45);
	c = mix(c * 0.72, c * 1.45 + vec3(0.02, 0.035, 0.035), nappes);
	// Étape 2 (10 §7, « volutes gravées ») : des lignes de niveau fines qui suivent les volutes, comme
	// le contour des nuages d'une gravure ; plus marquées là où la brume est dense, absentes dans le creux.
	float niveau = (v1 * 0.65 + v2 * 0.45) * 7.0;
	float trait = abs(fract(niveau) - 0.5) * 2.0;
	float epaisseur = fwidth(niveau) * 2.2;
	float ligne = 1.0 - smoothstep(1.0 - epaisseur * 2.0, 1.0 - epaisseur * 0.5, trait);
	ligne = 1.0 - ligne;
	c += vec3(0.08, 0.13, 0.12) * ligne * smoothstep(0.2, 0.7, nappes);
	// Une aurore turquoise très lointaine, à peine visible à travers la brume (plus de violet : D5).
	float bande = sin(uv.x * 4.0 + t * 3.0 + sin(uv.x * 9.0 - t * 2.0) * 0.6) * 0.05 + 0.2;
	float aurore = exp(-pow((uv.y - bande) / 0.08, 2.0)) * (0.55 + 0.45 * sin(uv.x * 19.0 + t * 8.0));
	c += vec3(0.1, 0.38, 0.36) * aurore * 0.22 * (1.0 - nappes * 0.6);
	// De rares âmes lointaines qui percent la brume, là où elle s'ouvre.
	vec2 cellule = floor(uv * vec2(120.0, 68.0));
	float h = au_hasard(cellule);
	if (h > 0.992) {
		vec2 dans = fract(uv * vec2(120.0, 68.0)) - 0.5;
		float point = smoothstep(0.25, 0.0, length(dans));
		float scintille = 0.5 + 0.5 * sin(temps_du_decor * (1.0 + h * 3.0) + h * 40.0);
		c += vec3(0.6, 1.0, 0.95) * point * scintille * (1.0 - uv.y) * 0.55 * (1.0 - nappes);
	}
	// Un éclair : il illumine la brume par en dessous.
	c += vec3(0.35, 0.7, 0.68) * eclair * (0.4 + 0.6 * nappes) * (1.0 - uv.y * 0.6);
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
	# Étape 2 : ancré sur tout l'écran (la brume du monde est claire : une bande non couverte se verrait).
	_fond.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fond)


func placer(_ecran: Vector2) -> void:
	_fond.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func appliquer_la_lumiere(mois: float) -> void:
	teinte = LumiereDuRoyaume.teinte(mois)
	(_fond.material as ShaderMaterial).set_shader_parameter("teinte", teinte)


## La force d'un éclair en cours (0 = aucun), donnée par la météo.
func eclairer(force: float) -> void:
	(_fond.material as ShaderMaterial).set_shader_parameter("eclair", force)
