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
uniform vec4 couleur_joint : source_color;
uniform vec4 couleur_bordure : source_color;
uniform vec4 couleur_terre_retournee : source_color;
uniform vec4 couleur_sillon : source_color;
uniform vec4 couleur_mousse : source_color = vec4(0.17, 0.25, 0.21, 1.0);
uniform vec4 couleur_cendre : source_color = vec4(0.36, 0.41, 0.42, 1.0);

float lire_chemin(ivec2 c) {
	ivec2 taille = textureSize(masque, 0);
	return texelFetch(masque, clamp(c, ivec2(0), taille - 1), 0).r;
}

// Même calcul que ShaderDuSol.valeur_du_chemin (testé en GDScript) : un lissage entre les
// centres des cases, sauf quand deux chemins ne se touchent que par un coin (le jeu ne les
// relie pas) : chacun garde alors sa tache, sans pont de sable entre eux.
float valeur_du_chemin(vec2 cases) {
	vec2 p = cases - 0.5;
	vec2 i = floor(p);
	vec2 f = p - i;
	ivec2 k = ivec2(i);
	float a = lire_chemin(k);
	float b = lire_chemin(k + ivec2(1, 0));
	float c = lire_chemin(k + ivec2(0, 1));
	float d = lire_chemin(k + ivec2(1, 1));
	float wa = (1.0 - f.x) * (1.0 - f.y);
	float wb = f.x * (1.0 - f.y);
	float wc = (1.0 - f.x) * f.y;
	float wd = f.x * f.y;
	if (a > 0.5 && d > 0.5 && b < 0.5 && c < 0.5) {
		return max(wa, wd) * 0.85;
	}
	if (b > 0.5 && c > 0.5 && a < 0.5 && d < 0.5) {
		return max(wb, wc) * 0.85;
	}
	return a * wa + b * wb + c * wc + d * wd;
}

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
	// Nuit 4 : la lande n'est plus un aplat. De grandes taches de mousse sombre et de cendre pâle (deux lectures
	// lentes du bruit), un grain fin, et une terre plus sombre et humide le long du fleuve.
	float mousse = smoothstep(0.56, 0.78, texture(bruit, cases / 9.0 + vec2(0.71, 0.29)).r);
	float cendre = smoothstep(0.60, 0.82, texture(bruit, cases / 7.0 + vec2(0.13, 0.83)).r) * (1.0 - mousse);
	c = mix(c, couleur_mousse.rgb, mousse * 0.55);
	c = mix(c, couleur_cendre.rgb, cendre * 0.35);
	c *= 0.95 + 0.10 * texture(bruit, cases * 1.7).r;
	vec2 un = vec2(1.6) / taille_carte;
	float humide = (texture(masque, UV + vec2(un.x, 0.0)).g + texture(masque, UV - vec2(un.x, 0.0)).g
			+ texture(masque, UV + vec2(0.0, un.y)).g + texture(masque, UV - vec2(0.0, un.y)).g) * 0.25;
	c = mix(c, c * vec3(0.62, 0.72, 0.70), smoothstep(0.02, 0.45, humide) * 0.8);

	// La terre retournée : un lot encore lisible (peu d'ondulation), strié de sillons.
	float terre = smoothstep(0.45, 0.55, m.b + n * 0.12);
	float sillon = step(0.72, fract((cases.x + cases.y) * 3.0 + n * 0.8));
	vec3 retournee = mix(couleur_terre_retournee.rgb, couleur_sillon.rgb, sillon * 0.8);
	c = mix(c, retournee, terre);

	// Le sable des âmes : des bords qui ondulent et débordent un peu, un grain fin.
	float chemin = valeur_du_chemin(cases) + n * 0.35;
	float sable = smoothstep(0.40, 0.60, chemin);
	// Une bordure sombre, comme un talus, juste à l'extérieur du sable : les rues se lisent
	// d'un coup d'œil entre les bâtiments.
	float bordure = smoothstep(0.24, 0.40, chemin) * (1.0 - smoothstep(0.40, 0.52, chemin));
	c *= 1.0 - 0.38 * bordure;
	// Étape 1 : des pavés. Les cases sont en perspective isométrique : une grille alignée sur les
	// axes de la carte donne des pavés en losange. Deux pavés par case, chacun d'un ton légèrement
	// différent, séparés par un joint sombre.
	vec2 pave = cases * 2.0;
	float ton = au_hasard(floor(pave));
	vec3 sable_c = mix(couleur_sable_grain.rgb, couleur_sable.rgb, ton);
	sable_c *= 0.94 + 0.12 * n_large;
	vec2 dans_le_pave = fract(pave);
	float bord_du_pave = min(min(dans_le_pave.x, 1.0 - dans_le_pave.x), min(dans_le_pave.y, 1.0 - dans_le_pave.y));
	float flou = max(fwidth(pave.x), fwidth(pave.y)) * 1.2;
	float joint = 1.0 - smoothstep(0.035, 0.035 + flou, bord_du_pave);
	// S2 : des joints plus discrets (à grande échelle, une grille nette fait « carrelage »).
	sable_c = mix(sable_c, couleur_joint.rgb, joint * 0.6);
	// Un liseret clair le long du bord de la route (la bordure de pierre).
	float liseret = smoothstep(0.40, 0.46, chemin) * (1.0 - smoothstep(0.46, 0.54, chemin));
	sable_c = mix(sable_c, couleur_bordure.rgb, liseret * 0.85);
	c = mix(c, sable_c, sable);

	COLOR = vec4(c, 1.0);
}
"""

## La part de chemin au point `point` (en cases : (x + 0,5, y + 0,5) est le centre de la case
## (x, y)), lue dans le canal rouge du masque. Copie exacte du calcul du shader, pour le tester.
static func valeur_du_chemin(masque: Image, point: Vector2) -> float:
	var p := point - Vector2(0.5, 0.5)
	var i := p.floor()
	var f := p - i
	var k := Vector2i(i)
	var lire := func(c: Vector2i) -> float:
		return masque.get_pixel(clampi(c.x, 0, masque.get_width() - 1), clampi(c.y, 0, masque.get_height() - 1)).r
	var a: float = lire.call(k)
	var b: float = lire.call(k + Vector2i(1, 0))
	var c: float = lire.call(k + Vector2i(0, 1))
	var d: float = lire.call(k + Vector2i(1, 1))
	var wa := (1.0 - f.x) * (1.0 - f.y)
	var wb := f.x * (1.0 - f.y)
	var wc := (1.0 - f.x) * f.y
	var wd := f.x * f.y
	if a > 0.5 and d > 0.5 and b < 0.5 and c < 0.5:
		return maxf(wa, wd) * 0.85
	if b > 0.5 and c > 0.5 and a < 0.5 and d < 0.5:
		return maxf(wb, wc) * 0.85
	return a * wa + b * wb + c * wc + d * wd


## Le fleuve d'Oubli (animé, pas cuit) : une eau laiteuse lue dans le canal vert du masque,
## une berge arrondie qui ondule doucement, des volutes lentes et une frange de brume côté terre.
const CODE_DU_FLEUVE := """
shader_type canvas_item;
// Le temps du décor (HorlogeDuDecor) : il s'arrête quand le jeu est en pause.
global uniform float temps_du_decor;
uniform sampler2D masque : filter_linear, repeat_disable;
uniform sampler2D bruit : filter_linear, repeat_enable;
uniform vec2 taille_carte = vec2(32.0, 32.0);
uniform vec4 couleur_eau : source_color;
uniform vec4 couleur_profonde : source_color;
uniform vec4 couleur_volute : source_color;
uniform vec4 couleur_abysse : source_color = vec4(0.16, 0.28, 0.29, 1.0);
// G2 : 1 pendant un débordement du fleuve (volutes plus rapides et plus marquées, eau plus sombre).
uniform float agitation = 0.0;
// Étape 2 (10 §8) : la carte de lumière (rouge = lumière d'un quartier) : là où un quartier vivant borde
// le fleuve, l'eau porte des reflets ambrés courts qui tremblent. Noire par défaut : aucun reflet.
uniform sampler2D lumiere : filter_linear, repeat_disable, hint_default_black;
uniform sampler2D lumiere_avant : filter_linear, repeat_disable, hint_default_black;
uniform float melange = 1.0;
uniform vec4 couleur_reflet : source_color = vec4(0.95, 0.62, 0.28, 1.0);

void fragment() {
	vec2 cases = UV * taille_carte;
	// Nuit 4 : le masque est lu flou (cinq lectures à 0,6 case) pour des berges rondes au lieu de marches, et
	// très flou (à 1,8 case) pour la profondeur : le milieu d'un large bras est sombre, le bord clair.
	vec2 d1 = vec2(0.6) / taille_carte;
	float m = (texture(masque, UV).g * 2.0 + texture(masque, UV + vec2(d1.x, 0.0)).g + texture(masque, UV - vec2(d1.x, 0.0)).g
			+ texture(masque, UV + vec2(0.0, d1.y)).g + texture(masque, UV - vec2(0.0, d1.y)).g) / 6.0;
	vec2 d2 = vec2(1.8) / taille_carte;
	float loin = (texture(masque, UV + vec2(d2.x, 0.0)).g + texture(masque, UV - vec2(d2.x, 0.0)).g
			+ texture(masque, UV + vec2(0.0, d2.y)).g + texture(masque, UV - vec2(0.0, d2.y)).g) * 0.25;
	float n = texture(bruit, cases / 5.0 + vec2(temps_du_decor * 0.006, 0.0)).r - 0.5;
	float v = m + n * 0.3;
	float eau = smoothstep(0.42, 0.58, v);

	// Deux lectures du bruit qui glissent en sens contraires : des volutes lentes.
	float vitesse = 1.0 + 2.5 * agitation;
	float a = texture(bruit, cases / 3.0 + vec2(temps_du_decor * 0.025, temps_du_decor * 0.012) * vitesse).r;
	float b = texture(bruit, cases / 4.0 - vec2(temps_du_decor * 0.018, -temps_du_decor * 0.02) * vitesse + vec2(0.5)).r;
	float volute = smoothstep(0.52, 0.85, (a + b) * 0.5 + 0.06 * sin(temps_du_decor * 0.5 * vitesse));
	float profondeur = smoothstep(0.65, 1.0, v) * 0.4 + smoothstep(0.55, 1.0, loin) * 0.6;
	vec3 c = mix(couleur_eau.rgb, couleur_abysse.rgb, clamp(profondeur * 0.85 + 0.25 * agitation, 0.0, 1.0));
	c = mix(c, couleur_volute.rgb, volute * (0.22 + 0.25 * agitation) * (1.0 - profondeur * 0.5));
	// L'écume de la berge : un liseré clair qui respire, juste à l'intérieur de l'eau.
	float bord = smoothstep(0.44, 0.52, v) * (1.0 - smoothstep(0.52, 0.66, v));
	float respire = 0.6 + 0.4 * sin(temps_du_decor * 0.8 + (cases.x + cases.y) * 1.3 + n * 6.0);
	c = mix(c, couleur_volute.rgb, bord * 0.55 * respire);
	// Les reflets des lampes : des traits horizontaux courts qui tremblent, seulement près d'un quartier éclairé.
	// Le halo d'un quartier : la lumière lue autour (5 lectures, à 2,5 cases), seulement sur l'eau.
	float clarte = 0.0;
	if (eau > 0.01) {
		vec2 pas = vec2(2.5) / taille_carte;
		vec2 coins[5] = vec2[](vec2(0.0), vec2(pas.x, 0.0), vec2(-pas.x, 0.0), vec2(0.0, pas.y), vec2(0.0, -pas.y));
		for (int k = 0; k < 5; k++) {
			clarte += mix(texture(lumiere_avant, UV + coins[k]).r, texture(lumiere, UV + coins[k]).r, melange);
		}
		clarte *= 0.4;
	}
	float trait = smoothstep(0.62, 0.9, texture(bruit, vec2(cases.x * 0.7, cases.y * 3.5) + vec2(temps_du_decor * 0.03, 0.0)).r);
	float reflet = smoothstep(0.08, 0.5, clarte) * (0.25 + 0.75 * trait) * (0.85 + 0.15 * sin(temps_du_decor * 3.0 + cases.x * 2.0));
	c = mix(c, couleur_reflet.rgb, reflet * 0.45);

	// La frange de brume, sur la terre le long de la berge.
	float brume = smoothstep(0.20, 0.42, v) * (1.0 - eau) * 0.4;
	float alpha = eau + (1.0 - eau) * brume;
	vec3 rgb = (c * eau + couleur_volute.rgb * (1.0 - eau) * brume) / max(alpha, 0.001);
	COLOR = vec4(rgb, alpha);
}
"""


static func materiau_du_fleuve(masque: Texture2D, bruit: Texture2D, largeur: int, hauteur: int) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = CODE_DU_FLEUVE
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("masque", masque)
	m.set_shader_parameter("bruit", bruit)
	m.set_shader_parameter("taille_carte", Vector2(largeur, hauteur))
	m.set_shader_parameter("couleur_eau", Affichage.COULEUR_FLEUVE)
	m.set_shader_parameter("couleur_profonde", Affichage.COULEUR_FLEUVE_PROFOND)
	m.set_shader_parameter("couleur_volute", Affichage.COULEUR_FLEUVE_REFLET)
	m.set_shader_parameter("couleur_abysse", Affichage.COULEUR_FLEUVE_ABYSSE)
	m.set_shader_parameter("agitation", 0.0)
	return m


static func materiau(masque: Texture2D, bruit: Texture2D, largeur: int, hauteur: int) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = CODE
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("masque", masque)
	m.set_shader_parameter("bruit", bruit)
	m.set_shader_parameter("taille_carte", Vector2(largeur, hauteur))
	m.set_shader_parameter("couleur_terre", Affichage.COULEUR_TERRE_DES_MORTS)
	m.set_shader_parameter("couleur_sable", Affichage.COULEUR_SABLE)
	m.set_shader_parameter("couleur_sable_grain", Affichage.COULEUR_SABLE_GRAIN)
	m.set_shader_parameter("couleur_joint", Affichage.COULEUR_JOINT)
	m.set_shader_parameter("couleur_bordure", Affichage.COULEUR_BORDURE_DE_ROUTE)
	m.set_shader_parameter("couleur_terre_retournee", Affichage.COULEUR_TERRE_RETOURNEE)
	m.set_shader_parameter("couleur_sillon", Affichage.COULEUR_SILLON)
	m.set_shader_parameter("couleur_mousse", Affichage.COULEUR_MOUSSE)
	m.set_shader_parameter("couleur_cendre", Affichage.COULEUR_CENDRE_DU_SOL)
	return m


## Les coins du grand losange de toute la carte (haut, droite, bas, gauche) : le sol entier est
## un seul polygone, ses UV (0..1) correspondent aux cases (UV × taille de la carte).
static func losange_de_la_carte(largeur: int, hauteur: int) -> PackedVector2Array:
	return PackedVector2Array([Affichage.losange(0, 0)[0], Affichage.losange(largeur - 1, 0)[1],
			Affichage.losange(largeur - 1, hauteur - 1)[2], Affichage.losange(0, hauteur - 1)[3]])
