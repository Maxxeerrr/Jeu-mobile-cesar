class_name ShaderDuSol
extends RefCounted
## G1 « moins de cubes » : le sol de toute la carte en un seul dessin (terre des morts, sable
## des âmes des chemins, terre retournée des parcelles), sans aucun contour de case.
##
## Il lit le masque du sol (game/masque_du_sol.gd, un pixel par case) agrandi avec un lissage :
## entre les centres de deux cases, la valeur passe doucement de l'une à l'autre, donc les
## angles s'arrondissent seuls. Un bruit fait onduler les bords. Le résultat est « cuit » une
## fois dans la texture du sol (rien ne bouge), il ne coûte donc rien à chaque image.

const CODE := """
shader_type canvas_item;
uniform sampler2D masque : filter_linear, repeat_disable;
uniform sampler2D bruit : filter_linear, repeat_enable;
uniform vec2 taille_carte = vec2(32.0, 32.0);
uniform vec4 couleur_terre : source_color;
uniform vec4 couleur_sable : source_color;
uniform vec4 couleur_sable_grain : source_color;
uniform vec4 couleur_terre_retournee : source_color;
uniform vec4 couleur_sillon : source_color;

// Un nombre au hasard, toujours le même pour une cellule donnée (le grain du sable).
float au_hasard(vec2 cellule) {
	return fract(sin(dot(cellule, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 cases = UV * taille_carte;
	vec4 m = texture(masque, UV);
	float n = texture(bruit, cases / 5.0).r - 0.5;
	float n_large = texture(bruit, cases / 13.0 + vec2(0.37, 0.11)).r;

	// La terre des morts : un ton qui varie lentement, sans suivre les cases.
	vec3 c = couleur_terre.rgb * (0.93 + 0.14 * n_large);

	// La terre retournée : un lot encore lisible (peu d'ondulation), strié de sillons.
	float terre = smoothstep(0.45, 0.55, m.b + n * 0.12);
	float sillon = step(0.72, fract((cases.x + cases.y) * 3.0 + n * 0.8));
	vec3 retournee = mix(couleur_terre_retournee.rgb, couleur_sillon.rgb, sillon * 0.8);
	c = mix(c, retournee, terre);

	// Le sable des âmes : des bords qui ondulent et débordent un peu, un grain fin.
	float sable = smoothstep(0.40, 0.60, m.r + n * 0.35);
	float grain = au_hasard(floor(cases * 40.0));
	vec3 sable_c = mix(couleur_sable_grain.rgb, couleur_sable.rgb, step(0.3, grain));
	sable_c *= 0.92 + 0.16 * n_large;
	c = mix(c, sable_c, sable);

	COLOR = vec4(c, 1.0);
}
"""

static var _shader: Shader


static func materiau(masque: Texture2D, bruit: Texture2D, largeur: int, hauteur: int) -> ShaderMaterial:
	if _shader == null:
		_shader = Shader.new()
		_shader.code = CODE
	var m := ShaderMaterial.new()
	m.shader = _shader
	m.set_shader_parameter("masque", masque)
	m.set_shader_parameter("bruit", bruit)
	m.set_shader_parameter("taille_carte", Vector2(largeur, hauteur))
	m.set_shader_parameter("couleur_terre", Affichage.COULEUR_TERRE_DES_MORTS)
	m.set_shader_parameter("couleur_sable", Affichage.COULEUR_SABLE)
	m.set_shader_parameter("couleur_sable_grain", Affichage.COULEUR_SABLE_GRAIN)
	m.set_shader_parameter("couleur_terre_retournee", Affichage.COULEUR_TERRE_RETOURNEE)
	m.set_shader_parameter("couleur_sillon", Affichage.COULEUR_SILLON)
	return m


## Les coins du grand losange de toute la carte (haut, droite, bas, gauche) : le sol entier est
## un seul polygone, ses UV (0..1) correspondent aux cases (UV × taille de la carte).
static func losange_de_la_carte(largeur: int, hauteur: int) -> PackedVector2Array:
	return PackedVector2Array([Affichage.losange(0, 0)[0], Affichage.losange(largeur - 1, 0)[1],
			Affichage.losange(largeur - 1, hauteur - 1)[2], Affichage.losange(0, hauteur - 1)[3]])
