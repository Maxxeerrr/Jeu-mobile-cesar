class_name CarteDeLumiere
extends RefCounted
## Étape 2 de la refonte visuelle : la lumière de la ville se lit quartier par quartier.
##
## Chaque habitation a l'un des quatre états de experimentation_visuelle/10_PALETTE_ET_ECLAIRAGE.md §4,
## mesuré par le nombre des six services qui la couvrent (ReglesRayons.couverture_de_la_ville, déjà
## calculé par la simulation : on le **lit**, aucune règle nouvelle) :
##   éteinte  : terrain nu, sans âme (niveau sans habitant) ;
##   froide   : habitée, 0 ou 1 service sur 6 ;
##   tiède    : 2 ou 3 services ;
##   allumée  : 4 services ou plus.
##
## De ces états, une petite image d'un pixel par case : la **lumière** (canal rouge, 0 à 1), la
## présence de **bâti** (canal vert), floutées sur quelques cases
## pour que les transitions soient douces. La nappe au sol, les deux brumes, le fleuve, les lampes, les
## âmes, les lucioles et la mini-carte la lisent. C'est un décor : rien ici ne décide du jeu.

const ETEINTE: String = "eteinte"
const FROIDE: String = "froide"
const TIEDE: String = "tiede"
const ALLUMEE: String = "allumee"
const ETATS: Array[String] = [ETEINTE, FROIDE, TIEDE, ALLUMEE]

## Le nombre de services à partir duquel une habitation est tiède, puis allumée : lus dans data/
## (DonneesMaisons.SERVICES_POUR_UNE_MAISON_SERVIE et SERVICES_POUR_UNE_MAISON_ALLUMEE, audit A1).

## La lumière qu'apporte chaque état, et les autres cases (0 = nuit, 1 = pleine lumière).
const LUMIERE_DE_L_ETAT: Dictionary = {ETEINTE: 0.0, FROIDE: 0.1, TIEDE: 0.55, ALLUMEE: 1.0}
const LUMIERE_D_UN_SERVICE: float = 0.7
const LUMIERE_D_UN_SERVICE_A_L_ARRET: float = 0.1
## Un chemin prend la lumière de ses riverains (×0,85, voir calculer) ; sans riverain, il reste noir.
const LUMIERE_D_UN_CHEMIN_VIDE: float = 0.0
## Le flou : nombre de passes d'une moyenne 3 × 3 (2 passes ≈ une transition sur 2 à 3 cases).
const PASSES_DE_FLOU: int = 2

var largeur: int
var hauteur: int
## { case: état } pour chaque habitation.
var etats: Dictionary = {}
## Le même état, rangé par case (0 = pas d'habitation, sinon 1 + rang dans ETATS) : lu très souvent
## pendant le dessin, plus rapide qu'un dictionnaire.
var _etat_par_case: PackedByteArray = PackedByteArray()
## Lumière et bâti de chaque case, floutés (dans l'ordre de carte.cases).
var lumiere: PackedFloat32Array = PackedFloat32Array()
var bati: PackedFloat32Array = PackedFloat32Array()


## L'état d'une habitation d'après le nombre de services qui la couvrent ; "" si la case n'est pas une habitation.
static func etat_de(c: Case, services: int) -> String:
	if c.maison == null:
		return ""
	if not ReglesQuartiers.est_habitee(c):
		return ETEINTE
	# Session « jouable » : « allumée » est une règle (les quartiers illuminés, REGLES.md 21.5) : la simulation décide.
	if ReglesQuartiers.est_allumee(c, services):
		return ALLUMEE
	if services >= DonneesMaisons.SERVICES_POUR_UNE_MAISON_SERVIE:
		return TIEDE
	return FROIDE


## Une habitation où vivent des âmes (une parcelle nue, niveau sans habitant, n'en est pas une).
static func est_habitee(c: Case) -> bool:
	return ReglesQuartiers.est_habitee(c)


## `couverture` : celle de la ville si on l'a déjà (ReglesRayons.couverture_ou_calcul), sinon {}.
static func calculer(ville: Ville, couverture: Dictionary = {}) -> CarteDeLumiere:
	var carte := CarteDeLumiere.new()
	carte.largeur = ville.carte.largeur
	carte.hauteur = ville.carte.hauteur
	var n := carte.largeur * carte.hauteur
	var brute := PackedFloat32Array()
	brute.resize(n)
	var bati_brut := PackedFloat32Array()
	bati_brut.resize(n)
	# Le nombre de services de chaque case : compté par la simulation, comme pour le décret « Ville vivante » (A1).
	var services_par_case := ReglesRayons.services_par_case(ReglesRayons.couverture_ou_calcul(ville, couverture))
	carte._etat_par_case.resize(n)
	var cases := ville.carte.cases
	# Où sont les chemins et les maisons (lus une fois : la boucle des chemins les consulte souvent).
	var chemins := PackedByteArray()
	chemins.resize(n)
	var maisons := PackedByteArray()
	maisons.resize(n)
	for index in n:
		var c := cases[index]
		if c.batiment == Case.AUCUN_BATIMENT:
			continue
		chemins[index] = 1 if c.batiment == DonneesBatiments.BATIMENT_ROUTE else 0
		maisons[index] = 1 if c.maison != null else 0
		var p := Vector2i(index % carte.largeur, index / carte.largeur)
		bati_brut[index] = 1.0
		if c.maison != null:
			var etat := etat_de(c, services_par_case[index])
			carte.etats[p] = etat
			carte._etat_par_case[index] = 1 + ETATS.find(etat)
			brute[index] = LUMIERE_DE_L_ETAT[etat]
		elif c.batiment != DonneesBatiments.BATIMENT_ROUTE:
			brute[index] = LUMIERE_D_UN_SERVICE_A_L_ARRET if c.est_a_l_arret() else LUMIERE_D_UN_SERVICE
	# Les chemins : la lumière de leurs riverains (un chemin entre des maisons allumées est éclairé ;
	# un chemin qui ne dessert personne reste dans le noir).
	var l := carte.largeur
	var h := carte.hauteur
	for index in n:
		if chemins[index] == 0:
			continue
		var x := index % l
		var y := index / l
		var plus_forte := LUMIERE_D_UN_CHEMIN_VIDE
		for dy in range(-1, 2):
			var py: int = y + dy
			if py < 0 or py >= h:
				continue
			for dx in range(-1, 2):
				var px: int = x + dx
				if px < 0 or px >= l:
					continue
				var j := py * l + px
				if maisons[j] == 1:
					plus_forte = maxf(plus_forte, brute[j] * 0.85)
		brute[index] = plus_forte
	carte.lumiere = _flouter(brute, carte.largeur, carte.hauteur, PASSES_DE_FLOU)
	carte.bati = _flouter(bati_brut, carte.largeur, carte.hauteur, PASSES_DE_FLOU)
	return carte


## Une moyenne 3 × 3 répétée `passes` fois, faite en deux temps (lignes, puis colonnes) : même
## résultat qu'une moyenne 3 × 3, bords recopiés, mais trois fois moins de lectures.
static func _flouter(valeurs: PackedFloat32Array, l: int, h: int, passes: int) -> PackedFloat32Array:
	var courant := valeurs
	var tampon := PackedFloat32Array()
	tampon.resize(l * h)
	var tiers := 1.0 / 3.0
	for passe in passes:
		# Les lignes : les deux bords à part, le milieu sans aucun test.
		for y in h:
			var i := y * l
			var fin := i + l - 1
			tampon[i] = (courant[i] * 2.0 + courant[i + 1]) * tiers
			for k in range(i + 1, fin):
				tampon[k] = (courant[k - 1] + courant[k] + courant[k + 1]) * tiers
			tampon[fin] = (courant[fin - 1] + courant[fin] * 2.0) * tiers
		# Les colonnes, de même.
		var suite := PackedFloat32Array()
		suite.resize(l * h)
		for x in l:
			suite[x] = (tampon[x] * 2.0 + tampon[x + l]) * tiers
			var bas := (h - 1) * l + x
			suite[bas] = (tampon[bas - l] + tampon[bas] * 2.0) * tiers
		for k in range(l, (h - 1) * l):
			suite[k] = (tampon[k - l] + tampon[k] + tampon[k + l]) * tiers
		courant = suite
	return courant


func etat(p: Vector2i) -> String:
	if p.x < 0 or p.y < 0 or p.x >= largeur or p.y >= hauteur:
		return ""
	var k := _etat_par_case[p.y * largeur + p.x]
	return "" if k == 0 else ETATS[k - 1]


func lumiere_de(p: Vector2i) -> float:
	if p.x < 0 or p.y < 0 or p.x >= largeur or p.y >= hauteur:
		return 0.0
	return lumiere[p.y * largeur + p.x]


## L'image lue par les shaders : un pixel par case, rouge = lumière, vert = bâti.
func image() -> Image:
	var resultat := Image.create(largeur, hauteur, false, Image.FORMAT_RGBA8)
	for y in hauteur:
		for x in largeur:
			resultat.set_pixel(x, y, Color(clampf(lumiere[y * largeur + x], 0.0, 1.0), clampf(bati[y * largeur + x], 0.0, 1.0), 0.0, 1.0))
	return resultat


## ─── Ce qui lit la carte de lumière ───

## La nappe de lumière au sol (sous les bâtiments) : un seul polygone, toute la carte. Un quartier
## vivant baigne dans une nappe chaude ; un quartier bâti mais froid s'assombrit et bleuit. Ailleurs
## (lande vide), rien ne change. Mélange « prémultiplié » : la part chaude s'ajoute (lumière), la part
## froide recouvre (ombre), en une seule passe.
const CODE_DE_LA_NAPPE := """
shader_type canvas_item;
// Le temps du décor (HorlogeDuDecor) : il s'arrête quand le jeu est en pause.
global uniform float temps_du_decor;
render_mode blend_premul_alpha;
uniform sampler2D lumiere : filter_linear, repeat_disable;
// La carte d'avant le dernier changement, et la part de la nouvelle (0 → 1) : la lumière s'allume en fondu.
uniform sampler2D lumiere_avant : filter_linear, repeat_disable;
uniform float melange = 1.0;
uniform sampler2D bruit : filter_linear, repeat_enable;
uniform vec2 taille_carte = vec2(48.0, 48.0);
uniform vec4 couleur_chaude : source_color;
uniform vec4 couleur_froide : source_color;
uniform float force_chaude = 0.2;
uniform float force_froide = 0.5;

void fragment() {
	vec4 m = mix(texture(lumiere_avant, UV), texture(lumiere, UV), melange);
	vec2 cases = UV * taille_carte;
	// Un bruit lent : la nappe n'est pas un aplat (elle « respire » d'une rue à l'autre).
	float n = texture(bruit, cases / 7.0).r;
	float l = m.r;
	float b = m.g;
	// La nappe « respire » : un bruit qui glisse lentement fait varier sa force de quelques pour cent,
	// comme des foyers qui vacillent ensemble (un quartier vivant n'est pas une lumière figée).
	float souffle = texture(bruit, cases / 4.0 + vec2(temps_du_decor * 0.05, -temps_du_decor * 0.035)).r;
	float chaud = smoothstep(0.22, 0.85, l) * (0.8 + 0.4 * n) * (0.88 + 0.24 * souffle);
	// Le froid se mesure à la lumière **par bâti** : une maison allumée seule n'est pas « froide »
	// parce que le flou a dilué sa lumière ; un quartier bâti mais sans lumière l'est.
	float part = l / max(b, 0.02);
	float froid = b * (1.0 - smoothstep(0.15, 0.6, part)) * (0.85 + 0.3 * n);
	float a = clamp(froid * force_froide, 0.0, 0.9);
	COLOR = vec4(couleur_chaude.rgb * chaud * force_chaude + couleur_froide.rgb * a, a);
}
"""

## La brume (basse ou haute) qui lit la carte de lumière : elle recule devant les quartiers éclairés
## (opacité × (1 − lumière × recul)), entre dans les quartiers bâtis et froids, et s'épaissit au loin
## (le haut de la carte et le vide autour) pour donner de la profondeur.
const CODE_DE_LA_BRUME := """
shader_type canvas_item;
uniform sampler2D lumiere : filter_linear, repeat_disable;
uniform sampler2D lumiere_avant : filter_linear, repeat_disable;
uniform float melange = 1.0;
uniform vec2 decalage = vec2(0.0);
uniform vec2 origine = vec2(0.0);
uniform vec2 case_monde = vec2(32.0, 16.0);
uniform vec2 taille_carte = vec2(48.0, 48.0);
uniform float recul = 0.85;
uniform float entree_dans_le_froid = 0.8;
uniform float profondeur = 0.0;
uniform float hors_carte = 0.0;
// Un voile qui ne dépend pas des volutes : dans les quartiers froids, au loin, hors de la carte.
uniform float voile_froid = 0.0;
uniform float voile_loin = 0.0;
uniform float voile_hors = 0.0;
varying vec2 monde;

void vertex() {
	monde = VERTEX + decalage;
}

void fragment() {
	// Dans fragment(), COLOR contient déjà la texture multipliée par la couleur du sommet.
	vec4 t = COLOR;
	vec2 p = monde - origine;
	vec2 cases = vec2(p.y / case_monde.y + p.x / case_monde.x, p.y / case_monde.y - p.x / case_monde.x);
	vec2 uvl = cases / taille_carte;
	float dedans = step(0.0, uvl.x) * step(0.0, uvl.y) * step(uvl.x, 1.0) * step(uvl.y, 1.0);
	vec2 uvc = clamp(uvl, vec2(0.0), vec2(1.0));
	vec4 m = mix(texture(lumiere_avant, uvc), texture(lumiere, uvc), melange) * dedans;
	float facteur = (1.0 - m.r * recul) * (1.0 + entree_dans_le_froid * m.g * (1.0 - smoothstep(0.15, 0.6, m.r / max(m.g, 0.02))));
	// Le loin : 1 en haut de la carte, 0 en bas ; et le vide autour de la carte.
	float loin = 1.0 - clamp((cases.x + cases.y) / (taille_carte.x + taille_carte.y), 0.0, 1.0);
	facteur *= 1.0 + profondeur * (loin - 0.4);
	facteur *= 1.0 + hors_carte * (1.0 - dedans);
	// Hors de la carte, le voile s'estompe avec la distance (sinon le bord du calque se verrait).
	vec2 dehors = max(max(-cases, cases - taille_carte), vec2(0.0));
	float pres = 1.0 - smoothstep(4.0, 18.0, max(dehors.x, dehors.y));
	facteur *= mix(1.0, pres, 1.0 - dedans);
	float froid = m.g * (1.0 - smoothstep(0.15, 0.6, m.r / max(m.g, 0.02)));
	float voile = voile_froid * froid * (0.55 + 3.0 * t.a) + voile_loin * loin * loin * (1.0 - m.r * recul)
			+ voile_hors * (1.0 - dedans) * pres;
	COLOR = vec4(t.rgb, clamp(t.a * max(facteur, 0.0) + voile, 0.0, 0.85));
}
"""


static func materiau_de_la_nappe(texture: Texture2D, bruit: Texture2D, largeur_: int, hauteur_: int) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = CODE_DE_LA_NAPPE
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("lumiere", texture)
	m.set_shader_parameter("lumiere_avant", texture)
	m.set_shader_parameter("bruit", bruit)
	m.set_shader_parameter("taille_carte", Vector2(largeur_, hauteur_))
	m.set_shader_parameter("couleur_chaude", COULEUR_DE_LA_NAPPE_CHAUDE)
	m.set_shader_parameter("couleur_froide", COULEUR_DE_LA_NAPPE_FROIDE)
	m.set_shader_parameter("force_chaude", FORCE_DE_LA_NAPPE_CHAUDE)
	m.set_shader_parameter("force_froide", FORCE_DE_LA_NAPPE_FROIDE)
	return m


static func materiau_de_la_brume(texture: Texture2D, decalage: Vector2, largeur_: int, hauteur_: int, recul: float,
		entree: float, profondeur: float, hors_carte: float, voiles: Vector3 = Vector3.ZERO) -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = CODE_DE_LA_BRUME
	var m := ShaderMaterial.new()
	m.shader = shader
	m.set_shader_parameter("lumiere", texture)
	m.set_shader_parameter("lumiere_avant", texture)
	m.set_shader_parameter("decalage", decalage)
	m.set_shader_parameter("origine", Vector2(Affichage.ORIGINE_X, Affichage.MARGE_DU_HAUT))
	m.set_shader_parameter("case_monde", Vector2(Affichage.TAILLE_CASE, Affichage.HAUTEUR_CASE))
	m.set_shader_parameter("taille_carte", Vector2(largeur_, hauteur_))
	m.set_shader_parameter("recul", recul)
	m.set_shader_parameter("entree_dans_le_froid", entree)
	m.set_shader_parameter("profondeur", profondeur)
	m.set_shader_parameter("hors_carte", hors_carte)
	m.set_shader_parameter("voile_froid", voiles.x)
	m.set_shader_parameter("voile_loin", voiles.y)
	m.set_shader_parameter("voile_hors", voiles.z)
	return m


## La durée du fondu quand la lumière d'un quartier change (secondes, en temps réel).
const DUREE_DU_FONDU: float = 1.6

## Les couleurs de la nappe : ambre de la vie servie (D5), bleu de nuit pour l'oubli.
const COULEUR_DE_LA_NAPPE_CHAUDE := Color("e89a3c")
const COULEUR_DE_LA_NAPPE_FROIDE := Color("08121a")
const FORCE_DE_LA_NAPPE_CHAUDE: float = 0.26
const FORCE_DE_LA_NAPPE_FROIDE: float = 1.0

## Les fenêtres (10 §4) : dans les images, les ouvertures brillent en turquoise vif, alors que le
## turquoise est la couleur des services (D5). Le calque des bâtiments les recolore selon la teinte
## que reçoit chaque dessin : chaude (maison tiède ou allumée) → fenêtres ambre ; froide, éteinte ou
## à l'arrêt (teinte bleue ou grise) → fenêtres éteintes ; sinon (services) → turquoise inchangé.
## La teinte suffit à reconnaître l'état : aucune donnée en plus n'est envoyée.
const CODE_DES_FENETRES := """
shader_type canvas_item;
const float DESATURATION_DU_FROID = 0.5;
varying vec4 teinte;

void vertex() {
	teinte = COLOR;
}

void fragment() {
	vec4 t = texture(TEXTURE, UV);
	float vif = max(t.r, max(t.g, t.b));
	// Un pixel de fenêtre : un turquoise très saturé (part du turquoise dans la couleur), même sombre ;
	// mesuré sur les images des maisons : il ne prend que les fenêtres, portes et lanternes, pas les toits.
	float turquoise = min(t.g, t.b) - t.r;
	float fenetre = smoothstep(0.36, 0.5, turquoise / max(vif, 0.001)) * smoothstep(0.03, 0.08, turquoise)
			* smoothstep(0.08, 0.16, vif);
	float clair = max(teinte.r, max(teinte.g, teinte.b));
	float chaud = smoothstep(0.115, 0.135, teinte.r - teinte.b);
	float sombre = 1.0 - smoothstep(0.53, 0.58, clair);
	float froid = smoothstep(0.1, 0.16, teinte.b - teinte.r) * (1.0 - sombre);
	// L'ambre garde la clarté du pixel (une fenêtre sombre reste sombre, son cœur brille).
	vec3 ambre = vec3(1.0, 0.68, 0.3) * clamp(vif * 1.25, 0.0, 1.0);
	vec3 eteinte = t.rgb * vec3(0.22, 0.27, 0.32);
	// 10 §4 : une maison froide garde une lueur faible et blafarde (on y vit encore, mal) ; une maison
	// éteinte ou un service à l'arrêt (teinte sombre) n'a plus aucune lumière.
	// (le dessin est ensuite multiplié par la teinte froide : on part donc plus clair)
	vec3 blafarde = vec3(0.95, 1.1, 1.15) * clamp(vif * 1.15, 0.0, 1.2);
	vec3 c = mix(t.rgb, ambre, fenetre * chaud);
	c = mix(c, blafarde, fenetre * froid);
	c = mix(c, eteinte, fenetre * sombre);
	// Étape 3 : les images des familles de quartier ont leurs fenêtres peintes en ambre (bougie). Dans une
	// maison froide, elles deviennent blafardes ; éteinte, noires. Un pixel « bougie » : chaud, saturé, clair
	// (la pierre gris-vert et les liserés d'os pâle n'en sont pas).
	float bougie = smoothstep(0.4, 0.55, (t.r - t.b) / max(vif, 0.001)) * smoothstep(0.35, 0.55, t.r)
			* step(t.b, t.g);
	c = mix(c, blafarde * 0.85, bougie * froid);
	c = mix(c, t.rgb * vec3(0.18, 0.2, 0.24), bougie * sombre);
	// Retour du test des 5 secondes v5 (15/11) : un testeur a pris les quartiers froids, d'un bleu vif et saturé, pour
	// la zone vivante. Une maison froide est désaturée APRÈS la teinte (les seuils ci-dessus ne bougent pas) : plus
	// grise, moins bleue. Éteinte (sombre) : inchangée.
	vec3 fin = c * teinte.rgb;
	fin = mix(fin, vec3(dot(fin, vec3(0.299, 0.587, 0.114))), DESATURATION_DU_FROID * froid);
	COLOR = vec4(fin, t.a * teinte.a);
}
"""


static func materiau_des_fenetres() -> ShaderMaterial:
	var shader := Shader.new()
	shader.code = CODE_DES_FENETRES
	var m := ShaderMaterial.new()
	m.shader = shader
	return m


## Les habitations selon leur état : la teinte du dessin (une maison froide est refroidie, une éteinte
## presque noire ; le calque des fenêtres la lit aussi, voir CODE_DES_FENETRES) et la lueur aux fenêtres.
const TEINTE_DE_L_ETAT: Dictionary = {
	ETEINTE: Color(0.36, 0.4, 0.46),
	FROIDE: Color(0.4, 0.47, 0.6),
	TIEDE: Color(0.9, 0.87, 0.76),
	ALLUMEE: Color(1.0, 0.94, 0.8),
}
const LAMPE_DE_L_ETAT: Dictionary = {
	ETEINTE: Color(0, 0, 0, 0),
	FROIDE: Color(0.56, 0.7, 0.75, 0.22),
	TIEDE: Color(0.94, 0.83, 0.6, 0.75),
	ALLUMEE: Color(0.95, 0.66, 0.3, 1.15),
}
## La flaque de lumière au pied (rayon en cases, opacité) : seulement pour les maisons tièdes et allumées.
const FLAQUE_DE_L_ETAT: Dictionary = {
	ETEINTE: Vector2(0.0, 0.0),
	FROIDE: Vector2(0.0, 0.0),
	TIEDE: Vector2(0.9, 0.06),
	ALLUMEE: Vector2(1.1, 0.13),
}


const FORCE_D_UNE_LAMPE_DANS_LE_FROID: float = 0.12
const FORCE_D_UNE_LAMPE_SAUVAGE: float = 0.6


## Une lampe du décor (lanterne, bougie…) brûle selon la lumière de son quartier : pleine dans un
## quartier vivant, une braise dans un quartier bâti mais froid ; loin de la ville (lande), discrète.
func force_d_une_lampe_du_decor(p: Vector2i) -> float:
	if p.x < 0 or p.y < 0 or p.x >= largeur or p.y >= hauteur:
		return FORCE_D_UNE_LAMPE_SAUVAGE
	var b := bati[p.y * largeur + p.x]
	if b < 0.15:
		# Loin de la ville (clairières, cercles de stèles) : des lueurs plus discrètes, pour que la ville
		# reste ce qui brille le plus en vue large.
		return FORCE_D_UNE_LAMPE_SAUVAGE
	# D6 (15_DECISIONS) : « le quartier froid se lit tout seul : ses chemins sont sombres ». La lampe
	# reste posée (une maison existe), mais sa flamme n'est plus qu'une braise.
	return lerpf(FORCE_D_UNE_LAMPE_DANS_LE_FROID, 1.0, smoothstep(0.15, 0.6, lumiere[p.y * largeur + p.x] / b))


## Le décor d'un quartier bâti mais oublié prend le froid du quartier (bancs, lanternes, fleurs) : la
## même famille que la teinte d'une maison froide, en plus clair (le décor est déjà sombre). Dans un
## quartier vivant ou loin de la ville, il garde ses couleurs.
const TEINTE_DU_DECOR_DANS_LE_FROID := Color(0.62, 0.7, 0.82)


func teinte_du_decor(p: Vector2i) -> Color:
	if p.x < 0 or p.y < 0 or p.x >= largeur or p.y >= hauteur:
		return Color.WHITE
	var b := bati[p.y * largeur + p.x]
	if b < 0.15:
		return Color.WHITE
	var chaleur := smoothstep(0.15, 0.6, lumiere[p.y * largeur + p.x] / b)
	return TEINTE_DU_DECOR_DANS_LE_FROID.lerp(Color.WHITE, chaleur)
