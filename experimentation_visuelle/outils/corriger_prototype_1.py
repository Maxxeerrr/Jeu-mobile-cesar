"""Première passe de corrections du prototype (gardée pour mémoire : déjà appliquée).

Brume lisse (texture de bruit), lumière moins forte, fleuve aux bords courbes, ruines dans la brume.
"""
import os

p = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "prototype", "prototype.gd")
s = open(p, encoding="utf-8").read()


def rep(a, b):
    global s
    assert a in s, a
    s = s.replace(a, b, 1)


debut = s.index('const BRUME := """')
fin = s.index('"""', debut + 20) + 3
s = s[:debut] + '''const BRUME := """
shader_type canvas_item;
uniform sampler2D masque : filter_linear, repeat_disable;
uniform sampler2D nuages : filter_linear, repeat_enable;
uniform vec2 origine;
uniform float cases = 40.0;
uniform float force = 1.0;
uniform float zoom = 1.0;
varying vec2 monde;

void vertex() { monde = VERTEX + origine; }
void fragment() {
	float a = monde.x / 64.0;
	float b = monde.y / 32.0;
	vec2 c = vec2((a + b) * 0.5, (b - a) * 0.5);
	float clair = texture(masque, (c + 0.5) / cases).r;
	float n = texture(nuages, monde * vec2(0.00020, 0.00034) + vec2(TIME * 0.004, 0.0)).r * 0.6
		+ texture(nuages, monde * vec2(0.00062, 0.00105) - vec2(0.0, TIME * 0.006)).r * 0.4;
	n = clamp((n - 0.5) * 2.1 + 0.5, 0.0, 1.0);
	float brume = smoothstep(0.72, 0.12, clair + (n - 0.5) * 0.40);
	// Hachures de gravure : des traits fins qui ondulent avec la brume (effacés quand on dézoome).
	float traits = smoothstep(0.62, 0.98, 0.5 + 0.5 * sin(monde.y * 0.42 + n * 16.0 + monde.x * 0.05));
	traits *= smoothstep(0.30, 0.85, zoom);
	vec3 couleur = mix(vec3(0.050, 0.095, 0.105), vec3(0.19, 0.35, 0.35), n) + traits * 0.075;
	COLOR = vec4(couleur, brume * force * (0.58 + 0.30 * n));
}
"""''' + s[fin:]

rep('	matiere.set_shader_parameter("masque", ImageTexture.create_from_image(image))\n',
    '	matiere.set_shader_parameter("masque", ImageTexture.create_from_image(image))\n'
    '	var bruit := FastNoiseLite.new()\n	bruit.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH\n	bruit.frequency = 0.010\n	bruit.fractal_octaves = 3\n'
    '	var nuages := NoiseTexture2D.new()\n	nuages.width = 512\n	nuages.height = 512\n	nuages.seamless = true\n	nuages.noise = bruit\n'
    '	matiere.set_shader_parameter("nuages", nuages)\n')
rep('	_brume.material = matiere\n	add_child(_brume)\n',
    '	_brume.material = matiere\n	add_child(_brume)\n'
    '	# Les grandes ruines percent la brume : on en redessine une silhouette pâle par-dessus.\n'
    '	_silhouettes = Node2D.new()\n	add_child(_silhouettes)\n'
    '	for ruine in _ruines:\n		var double := ruine.duplicate() as Sprite2D\n		double.modulate = Color(0.50, 0.66, 0.66, 0.42)\n		_silhouettes.add_child(double)\n')
rep('var _glisse: bool = false\n', 'var _glisse: bool = false\nvar _silhouettes: Node2D\nvar _ruines: Array[Sprite2D] = []\n')
rep('		_objet(ruine[0], _centre_de(ruine[1], ruine[2]) + Vector2(0, H), ruine[3], Color(0.58, 0.69, 0.70))',
    '		_ruines.append(_objet(ruine[0], _centre_de(ruine[1], ruine[2]) + Vector2(0, H), ruine[3], Color(0.58, 0.69, 0.70)))')
rep('	_avancer_les_ames(delta)\n	var pas',
    '	_avancer_les_ames(delta)\n	(_brume.material as ShaderMaterial).set_shader_parameter("zoom", _camera.zoom.x)\n	var pas')
rep('			KEY_B: _brume.visible = not _brume.visible', '			KEY_B: _regler_la_brume(not _brume.visible)')
rep('func _regler_la_lumiere(allumee: bool) -> void:',
    'func _regler_la_brume(epaisse: bool) -> void:\n	_brume.visible = epaisse\n	_silhouettes.visible = epaisse\n\n\nfunc _regler_la_lumiere(allumee: bool) -> void:')
rep('	_brume.visible = false\n	await _capturer(dossier, "06_sans_brume")', '	_regler_la_brume(false)\n	await _capturer(dossier, "06_sans_brume")')
rep('	_regler_la_lumiere(true)\n	_brume.visible = true\n', '	_regler_la_lumiere(true)\n	_regler_la_brume(true)\n')

rep('Color(0.91, 0.58, 0.22, 0.13 + 0.025 * c["rang"]), 2.7)', 'Color(0.91, 0.58, 0.22, 0.030 + 0.007 * c["rang"]), 3.0)')
rep('Color(0.25, 0.81, 0.75, 0.30), 3.6)', 'Color(0.25, 0.81, 0.75, 0.20), 3.2)')
rep('Color(0.95, 0.62, 0.25, 0.34), 1.35)', 'Color(0.95, 0.62, 0.25, 0.42), 1.15)')
rep('Color(0.92, 0.72, 0.34, 0.50), 8.5)', 'Color(0.92, 0.72, 0.34, 0.30), 8.5)')
rep('Color("3a403e") if _routes_pavees', 'Color("3e4644") if _routes_pavees')

rep('''				EAU:
					couleur = Color("6f8f8b").lerp(Color("587773"), (h % 100) / 100.0)
					reflets.append''', '''				EAU:
					reflets.append''')
rep('''	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, couleurs)
''', '''	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(), indices, points, couleurs)
	var rive_haute := PackedVector2Array()
	var rive_basse := PackedVector2Array()
	for i in range(-60, 201):
		var tx := i / 2.0
		var lit := 33.0 + 2.2 * sin(tx / 4.5)
		rive_haute.append(_centre_de(tx, lit - 1.45 - 0.15 * sin(tx * 1.7)))
		rive_basse.append(_centre_de(tx, lit + 1.45 + 0.15 * sin(tx * 1.3)))
	var fleuve := rive_haute.duplicate()
	for i in range(rive_basse.size() - 1, -1, -1):
		fleuve.append(rive_basse[i])
	draw_colored_polygon(fleuve, Color("668783"))
	draw_polyline(rive_haute, Color("9fc2bc", 0.7), 3.0, true)
	draw_polyline(rive_basse, Color("9fc2bc", 0.7), 3.0, true)
''')
open(p, "w", encoding="utf-8", newline="\n").write(s)
print("ok")
