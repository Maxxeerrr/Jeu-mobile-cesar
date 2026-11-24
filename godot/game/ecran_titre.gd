class_name EcranTitre
extends Control
## Le menu principal (nuit 3, refait de zéro), au lancement du jeu et depuis la pause.
##
## Plein écran : la ville vit derrière, assombrie à gauche ; l'emblème du Roi Sans-Tête, le titre
## « Asphodèle » en lettres d'os lumineuses, puis une colonne de boutons d'ardoise :
## Continuer (s'il y a une partie, avec son résumé), Nouvelle partie (ou Jouer), Tutoriel, Comment jouer,
## Options, Crédits, Quitter. La version du jeu en petit dans un coin.
##
## Il couvre tout l'écran et arrête la souris. Il ne décide rien : il prévient la scène.

signal continuer_demande
signal nouvelle_partie_demandee
signal comment_jouer_demande
## « Tutoriel » : une partie d'apprentissage à part, qui ne touche pas la vraie partie.
signal tutoriel_demande
signal options_demandees
signal credits_demandes
signal quitter_demande

const SOUS_TITRE: String = "Cité du royaume des morts"
const VERSION: String = "version de travail · nuit 4"
const LARGEUR_COLONNE: float = 206.0
const HAUTEUR_BOUTON: float = 25.0
const ECART: float = 6.0
const TAILLE_DU_TITRE: int = 44
const COTE_EMBLEME: float = 54.0

var _fond: Control
## R4 : l'image d'accroche (Scenario), plein écran, qui s'approche très lentement ; une brume
## et des lueurs passent devant. Sans image, la ville vit derrière comme avant.
var _accroche: TextureRect
var _brume: TextureRect
var _lueurs: CPUParticles2D
const IMAGE_D_ACCROCHE: String = "res://assets/interface/accroche.jpg"
var _embleme: Control
var _titre: Label
var _sous_titre: Label
var _bouton_continuer: Bouton
var _resume: Label
var _bouton_nouvelle_partie: Bouton
var _bouton_tutoriel: Bouton
var _bouton_comment_jouer: Bouton
var _bouton_options: Bouton
var _bouton_credits: Bouton
var _bouton_quitter: Bouton
var _version: Label
var _a_une_partie := false
var _temps: float = 0.0
var _icone_embleme: Texture2D = ThemeHud.icone("sacrifice")
var _fondu: Tween
## La stèle gravée derrière la colonne (calculée par placer()).
var _stele := Rect2()
## Vrai pendant le fondu de départ (« Continuer », « Jouer ») : les boutons n'agissent plus.
var _en_depart := false
## L'image s'approche pendant le départ (1 = au repos).
var _plongee: float = 1.0
const DUREE_DU_DEPART: float = 0.5
## L'image glisse un peu à l'opposé de la souris (effet de profondeur), au plus de tant de points.
const PARALLAXE: float = 7.0
var _decalage := Vector2.ZERO
## L'animation de taille en cours de chaque bouton (une seule à la fois).
var _animations_de_taille: Dictionary = {}
## L'étoile filante en cours : { depart, direction, age } (vide = aucune), et l'attente avant la suivante.
var _etoile: Dictionary = {}
var _attente_de_l_etoile: float = 2.5
const DUREE_DE_L_ETOILE: float = 0.9

## Un reflet de lumière traverse le titre de temps en temps.
const SHADER_DU_TITRE := """
shader_type canvas_item;
void fragment() {
	float passage = fract(TIME / 7.0) * 3.0 - 0.6;
	float reflet = smoothstep(0.05, 0.0, abs(passage - SCREEN_UV.x - SCREEN_UV.y * 0.25));
	COLOR.rgb += reflet * 0.55 * COLOR.a;
}
"""

## L'illustration vit : l'aurore ondule dans le ciel, les lanternes vacillent, l'eau du fleuve et
## de la cascade scintille. Tout est déduit des couleurs de l'image (chaud = lanterne, pâle = eau),
## rien n'est redessiné : si l'image change, l'effet suit.
const SHADER_DE_L_ACCROCHE := """
shader_type canvas_item;
uniform sampler2D bruit : repeat_enable, filter_linear;

void fragment() {
	vec2 uv = UV;
	// L'aurore : le haut de l'image ondule lentement.
	float ciel = 1.0 - smoothstep(0.16, 0.42, uv.y);
	uv.x += ciel * 0.004 * sin(uv.y * 26.0 + TIME * 0.35);
	uv.y += ciel * 0.003 * sin(uv.x * 14.0 - TIME * 0.27);
	vec4 c = texture(TEXTURE, uv);
	float clair = max(c.r, max(c.g, c.b));
	float sombre = min(c.r, min(c.g, c.b));
	// Ses voiles colorés respirent.
	float voile = ciel * smoothstep(0.1, 0.35, clair - sombre);
	c.rgb *= 1.0 + voile * 0.25 * sin(TIME * 0.5 + uv.x * 6.0);
	// Les lanternes et les fenêtres (tons chauds et clairs) vacillent, chacune à son rythme.
	float chaud = smoothstep(0.12, 0.4, c.r - c.b) * smoothstep(0.45, 0.8, c.r);
	float flamme = texture(bruit, floor(uv * 28.0) / 28.0 + vec2(TIME * 0.09, TIME * 0.05)).r;
	c.rgb += c.rgb * chaud * 0.7 * (flamme - 0.45);
	// L'eau (tons pâles, au milieu de l'image) scintille en descendant le courant.
	float eau = smoothstep(0.40, 0.62, sombre) * (1.0 - smoothstep(0.05, 0.2, c.r - c.b))
			* smoothstep(0.36, 0.46, uv.y) * smoothstep(0.28, 0.42, uv.x) * (1.0 - smoothstep(0.72, 0.78, uv.x));
	float reflet = texture(bruit, vec2(uv.x * 5.0, uv.y * 2.0 - TIME * 0.16)).r;
	c.rgb += eau * 0.5 * (reflet - 0.5);
	COLOR = vec4(c.rgb, 1.0);
}
"""


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false

	# Le fond : un voile qui assombrit surtout la gauche (là où sont les boutons), et une lueur
	# turquoise derrière le titre. La ville reste visible à droite.
	if ResourceLoader.exists(IMAGE_D_ACCROCHE):
		_accroche = TextureRect.new()
		_accroche.texture = load(IMAGE_D_ACCROCHE)
		_accroche.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_accroche.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		_accroche.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_accroche.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_accroche.material = _materiau_de_l_accroche()
		add_child(_accroche)
		_brume = TextureRect.new()
		_brume.texture = _texture_de_brume()
		_brume.stretch_mode = TextureRect.STRETCH_TILE
		_brume.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_brume.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_brume.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		add_child(_brume)
		_lueurs = _creer_les_lueurs()
		add_child(_lueurs)
	_fond = Control.new()
	_fond.mouse_filter = Control.MOUSE_FILTER_STOP
	_fond.draw.connect(_dessiner_le_fond)
	add_child(_fond)

	_embleme = Control.new()
	_embleme.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_embleme.draw.connect(_dessiner_l_embleme)
	add_child(_embleme)

	_titre = ThemeHud.texte(TAILLE_DU_TITRE, Affichage.HUD_TITRE_LUMINEUX)
	_titre.text = Affichage.NOM_DU_JEU
	_titre.add_theme_color_override("font_outline_color", Color(0.05, 0.25, 0.25, 0.9))
	_titre.add_theme_constant_override("outline_size", 6)
	_titre.add_theme_color_override("font_shadow_color", Color(Affichage.HUD_ACTIF, 0.55))
	_titre.add_theme_constant_override("shadow_outline_size", 14)
	_titre.add_theme_constant_override("shadow_offset_x", 0)
	_titre.add_theme_constant_override("shadow_offset_y", 0)
	var reflet := Shader.new()
	reflet.code = SHADER_DU_TITRE
	_titre.material = ShaderMaterial.new()
	(_titre.material as ShaderMaterial).shader = reflet
	add_child(_titre)

	_sous_titre = ThemeHud.texte(Affichage.TEXTE_HUD + 2, Affichage.HUD_OR)
	_sous_titre.text = SOUS_TITRE
	add_child(_sous_titre)

	_bouton_continuer = _bouton("Continuer", func() -> void: _partir(continuer_demande), "ames")
	_bouton_continuer.principal()
	_resume = ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
	_resume.add_theme_constant_override("line_spacing", -5)
	add_child(_resume)
	# Avec une partie en cours, « Nouvelle partie » demande d'abord confirmation : le menu reste.
	_bouton_nouvelle_partie = _bouton("Nouvelle partie", func() -> void:
		if _a_une_partie:
			nouvelle_partie_demandee.emit()
		else:
			_partir(nouvelle_partie_demandee), "base")
	_bouton_tutoriel = _bouton("Tutoriel", func() -> void: _partir(tutoriel_demande), "aide")
	_bouton_comment_jouer = _bouton("Comment jouer", func() -> void: comment_jouer_demande.emit(), "aide")
	_bouton_options = _bouton("Options", func() -> void: options_demandees.emit(), "reglages")
	_bouton_credits = _bouton("Crédits", func() -> void: credits_demandes.emit(), "journal")
	_bouton_quitter = _bouton("Quitter", func() -> void: quitter_demande.emit())

	_version = ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Color(Affichage.HUD_TEXTE_DISCRET, 0.8))
	_version.text = VERSION
	add_child(_version)


func _bouton(texte: String, au_clic: Callable, icone: String = "") -> Bouton:
	var b := Bouton.new(texte, au_clic).accepter_le_clavier()
	if icone != "" and ThemeHud.icone(icone) != null:
		b.icone_a_gauche(ThemeHud.icone(icone), 14.0)
	# Sous la souris (ou au clavier), le bouton grossit un peu. Une seule animation par bouton :
	# la précédente est arrêtée avant d'en lancer une autre (avant, chaque entrée / sortie de la
	# souris en lançait une de plus, et elles se disputaient l'échelle : le bouton vibrait).
	b.mouse_entered.connect(_ajuster_la_taille.bind(b))
	b.mouse_exited.connect(_ajuster_la_taille.bind(b))
	b.focus_entered.connect(_ajuster_la_taille.bind(b))
	b.focus_exited.connect(_ajuster_la_taille.bind(b))
	b.add_theme_font_size_override("font_size", Affichage.TEXTE_HUD + 2)
	add_child(b)
	return b


## Le bouton grossit s'il est sous la souris ou choisi au clavier, sinon il reprend sa taille.
func _ajuster_la_taille(b: Bouton) -> void:
	b.pivot_offset = b.size / 2.0
	var cible := 1.05 if (b.is_hovered() or b.has_focus()) else 1.0
	var en_cours: Tween = _animations_de_taille.get(b)
	if en_cours != null and en_cours.is_valid():
		en_cours.kill()
	if not b.is_inside_tree():
		b.scale = Vector2(cible, cible)
		return
	var t := b.create_tween()
	t.tween_property(b, "scale", Vector2(cible, cible), 0.12).set_trans(Tween.TRANS_SINE)
	_animations_de_taille[b] = t


## Montre le menu. Sans partie sauvegardée, « Continuer » disparaît et « Nouvelle partie »
## devient « Jouer ». `resume` : une ligne sur la partie en cours (« An 3, mois 7 · 412 âmes »).
## `tuto_conseille` : le joueur n'a jamais fini le tutoriel ; il devient le bouton principal (sans partie en cours).
func montrer(a_une_partie: bool, ecran: Vector2, resume: String = "", tuto_conseille: bool = false) -> void:
	_a_une_partie = a_une_partie
	_bouton_continuer.visible = a_une_partie
	_resume.visible = a_une_partie and resume != ""
	_resume.text = resume
	_bouton_nouvelle_partie.text = "Nouvelle partie" if a_une_partie else "Jouer"
	var tuto_d_abord := tuto_conseille and not a_une_partie
	_bouton_nouvelle_partie.principal(not a_une_partie and not tuto_d_abord)
	_bouton_tutoriel.principal(tuto_d_abord)
	_bouton_tutoriel.text = "Tutoriel (conseillé)" if tuto_d_abord else "Tutoriel"
	visible = true
	placer(ecran)
	if _fondu != null:
		_fondu.kill()
	modulate.a = 0.0
	_en_depart = false
	_plongee = 1.0
	_fondu = create_tween()
	_fondu.tween_property(self, "modulate:a", 1.0, 0.35)
	_entrer_en_scene()
	(_bouton_continuer if a_une_partie else (_bouton_tutoriel if tuto_d_abord else _bouton_nouvelle_partie)).grab_focus()


func cacher() -> void:
	visible = false


## L'entrée en scène : l'emblème et le titre s'allument, puis les boutons arrivent l'un après
## l'autre en glissant depuis la gauche.
func _entrer_en_scene() -> void:
	var elements: Array[Control] = [_embleme, _titre, _sous_titre]
	for b: Bouton in [_bouton_continuer, _bouton_nouvelle_partie, _bouton_tutoriel, _bouton_comment_jouer, _bouton_options, _bouton_credits, _bouton_quitter]:
		if b.visible:
			elements.append(b)
		if b == _bouton_continuer and _resume.visible:
			elements.append(_resume)
	_fondu.set_parallel(true)
	for i in elements.size():
		var element := elements[i]
		var arrivee := element.position.x
		var delai := 0.12 + 0.07 * i
		element.modulate.a = 0.0
		_fondu.tween_property(element, "modulate:a", 1.0, 0.3).set_delay(delai)
		if element is Bouton:
			element.position.x = arrivee - 16.0
			_fondu.tween_property(element, "position:x", arrivee, 0.35).set_delay(delai) \
					.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


## Le départ vers la ville : le menu s'efface pendant que l'image s'approche, puis on prévient la
## scène. Hors de l'arbre (tests), on prévient tout de suite.
func _partir(demande: Signal) -> void:
	if _en_depart:
		return
	if not is_inside_tree():
		demande.emit()
		return
	_en_depart = true
	if _fondu != null:
		_fondu.kill()
	_fondu = create_tween()
	_fondu.set_parallel(true)
	_fondu.tween_property(self, "modulate:a", 0.0, DUREE_DU_DEPART).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_fondu.tween_property(self, "_plongee", 1.12, DUREE_DU_DEPART).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	_fondu.chain().tween_callback(func() -> void:
		_en_depart = false
		demande.emit())


func _materiau_de_l_accroche() -> ShaderMaterial:
	var bruit := FastNoiseLite.new()
	bruit.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	bruit.frequency = 0.03
	var texture := NoiseTexture2D.new()
	texture.noise = bruit
	texture.seamless = true
	texture.width = 128
	texture.height = 128
	var shader := Shader.new()
	shader.code = SHADER_DE_L_ACCROCHE
	var materiau := ShaderMaterial.new()
	materiau.shader = shader
	materiau.set_shader_parameter("bruit", texture)
	return materiau


func a_une_partie() -> bool:
	return _a_une_partie


func placer(ecran: Vector2) -> void:
	position = Vector2.ZERO
	size = ecran
	_fond.position = Vector2.ZERO
	_fond.size = ecran
	if _accroche != null:
		_accroche.size = ecran * 1.06
		# Nuit 4 : le pivot du lent zoom est en haut de l'image (et non au milieu) : la nouvelle accroche a la tête du
		# Colosse tout en haut, elle ne doit pas sortir de l'écran.
		_accroche.pivot_offset = Vector2(ecran.x * 0.53, 0.0)
		_accroche.position = Vector2(-ecran.x * 0.03, -PARALLAXE)
		_brume.position = Vector2(-ecran.x * 0.5, ecran.y * 0.35)
		_brume.size = Vector2(ecran.x * 2.0, ecran.y * 0.7)
		_lueurs.position = Vector2(ecran.x * 0.6, ecran.y * 0.8)
		_lueurs.emission_rect_extents = Vector2(ecran.x * 0.45, ecran.y * 0.25)

	var x := maxf(28.0, ecran.x * 0.085)
	var y := maxf(20.0, ecran.y * 0.12)
	var haut_de_la_stele := y - 12.0
	_embleme.position = Vector2(x + (LARGEUR_COLONNE - COTE_EMBLEME) / 2.0, y)
	_embleme.size = Vector2(COTE_EMBLEME, COTE_EMBLEME)
	y += COTE_EMBLEME + 2.0
	_titre.position = Vector2(x - 40.0, y)
	_titre.size = Vector2(LARGEUR_COLONNE + 80.0, 56.0)
	_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	y += 54.0
	_sous_titre.position = Vector2(x - 20.0, y)
	_sous_titre.size = Vector2(LARGEUR_COLONNE + 40.0, 18.0)
	_sous_titre.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	y += 34.0

	if _bouton_continuer.visible:
		_bouton_continuer.deplacer(x, y, LARGEUR_COLONNE, HAUTEUR_BOUTON + 4.0)
		y += HAUTEUR_BOUTON + 4.0 + 1.0
		if _resume.visible:
			_resume.position = Vector2(x, y)
			_resume.size = Vector2(LARGEUR_COLONNE, 26.0)
			_resume.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			y += 28.0
		y += ECART + 2.0
	for b in [_bouton_nouvelle_partie, _bouton_tutoriel, _bouton_comment_jouer, _bouton_options, _bouton_credits, _bouton_quitter]:
		(b as Bouton).deplacer(x, y, LARGEUR_COLONNE, HAUTEUR_BOUTON)
		y += HAUTEUR_BOUTON + ECART
		if b == _bouton_nouvelle_partie or b == _bouton_credits:
			y += 4.0

	_stele = Rect2(x - 26.0, haut_de_la_stele, LARGEUR_COLONNE + 52.0, y - ECART + 14.0 - haut_de_la_stele)
	_version.size = Vector2.ZERO
	var t := _version.get_combined_minimum_size()
	_version.position = ecran - t - Vector2(8, 5)
	_version.size = t
	_fond.queue_redraw()


func _process(delta: float) -> void:
	if not visible:
		return
	_temps += delta
	_embleme.queue_redraw()
	if _accroche != null:
		# L'image s'approche et s'éloigne très lentement (40 s pour un aller-retour).
		var s := (1.0 + 0.025 * (0.5 - 0.5 * cos(_temps * TAU / 40.0))) * _plongee
		_accroche.scale = Vector2(s, s)
		var souris := get_local_mouse_position() / size - Vector2(0.5, 0.5)
		_decalage = _decalage.lerp(-souris.clampf(-0.5, 0.5) * 2.0 * PARALLAXE, minf(1.0, delta * 3.0))
		_accroche.position = Vector2(-size.x * 0.03, -PARALLAXE) + _decalage
	# Une étoile filante de temps en temps, dans le ciel de l'image.
	if _etoile.is_empty():
		_attente_de_l_etoile -= delta
		if _attente_de_l_etoile <= 0.0:
			_attente_de_l_etoile = randf_range(4.0, 9.0)
			_etoile = {"depart": Vector2(randf_range(0.42, 0.72) * size.x, randf_range(0.02, 0.14) * size.y),
					"direction": Vector2(1.0, randf_range(0.25, 0.5)).normalized(), "age": 0.0}
	else:
		_etoile["age"] = float(_etoile["age"]) + delta
		if float(_etoile["age"]) > DUREE_DE_L_ETOILE:
			_etoile = {}
		_fond.queue_redraw()
	# La brume glisse en continu. (Avant, cette ligne n'avançait que pendant une étoile filante :
	# la brume restait figée, puis sautait de 20 à 70 points d'un coup à chaque étoile.) Elle
	# boucle sur la largeur de sa texture, qui se répète : le retour au début ne se voit pas.
	if _brume != null:
		_brume.position.x = -size.x * 0.5 + fposmod(_temps * 9.0, float(_brume.texture.get_width()))
	# Le titre respire doucement (sa lueur monte et descend).
	var souffle := 0.45 + 0.15 * sin(_temps * 1.3)
	_titre.add_theme_color_override("font_shadow_color", Color(Affichage.HUD_ACTIF, souffle))


func _dessiner_le_fond() -> void:
	var ecran := _fond.size
	# Voile : très sombre à gauche, transparent vers la droite (la ville se voit). Un dégradé lisse.
	_fond.draw_texture_rect(_degrade_du_voile(), Rect2(Vector2.ZERO, ecran), false)
	if not _etoile.is_empty():
		var t := float(_etoile["age"]) / DUREE_DE_L_ETOILE
		var tete: Vector2 = _etoile["depart"] + _etoile["direction"] * ecran.x * 0.16 * t
		var queue: Vector2 = tete - _etoile["direction"] * ecran.x * 0.035
		var eclat := sin(PI * t)
		_fond.draw_line(queue, tete, Color(0.8, 1.0, 0.95, 0.5 * eclat), 0.7, true)
		_fond.draw_circle(tete, 0.8, Color(1, 1, 1, 0.9 * eclat))
	# La stèle gravée derrière la colonne : une dalle sombre, un double filet d'or, un losange
	# d'os à chaque coin.
	var s := _stele
	_fond.draw_rect(s.grow(2.0), Color(0, 0, 0, 0.35))
	_fond.draw_rect(s, Color(Affichage.HUD_ENCRE_PROFONDE, 0.62))
	_fond.draw_rect(s, Color(Affichage.HUD_OR, 0.55), false, 1.0)
	_fond.draw_rect(s.grow(-3.0), Color(Affichage.HUD_OR, 0.18), false, 1.0)
	for coin in [s.position, Vector2(s.end.x, s.position.y), s.end, Vector2(s.position.x, s.end.y)]:
		var c: Vector2 = coin
		_fond.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -3.5), c + Vector2(3.5, 0), c + Vector2(0, 3.5), c + Vector2(-3.5, 0)]), Affichage.HUD_ENCRE_PROFONDE)
		_fond.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -2.4), c + Vector2(2.4, 0), c + Vector2(0, 2.4), c + Vector2(-2.4, 0)]), Affichage.HUD_OS)


## Une bande de brume douce, qui se répète en largeur (elle glisse devant l'image d'accroche).
static func _texture_de_brume() -> NoiseTexture2D:
	var bruit := FastNoiseLite.new()
	bruit.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	bruit.frequency = 0.006
	bruit.fractal_octaves = 3
	var rampe := Gradient.new()
	rampe.set_color(0, Color(0.6, 0.75, 0.8, 0.0))
	rampe.set_color(1, Color(0.7, 0.85, 0.9, 0.22))
	rampe.set_offset(0, 0.45)
	var texture := NoiseTexture2D.new()
	texture.noise = bruit
	texture.color_ramp = rampe
	texture.seamless = true
	texture.width = 512
	texture.height = 256
	return texture


## Des lueurs (des âmes) qui montent doucement devant l'image.
func _creer_les_lueurs() -> CPUParticles2D:
	var e := CPUParticles2D.new()
	e.amount = 40
	e.lifetime = 8.0
	e.preprocess = 8.0
	e.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	e.direction = Vector2(0, -1)
	e.spread = 40.0
	e.gravity = Vector2(0, -3.0)
	e.initial_velocity_min = 3.0
	e.initial_velocity_max = 9.0
	e.scale_amount_min = 0.15
	e.scale_amount_max = 0.4
	e.texture = Affichage.disque_flou(16)
	e.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	e.material = Affichage.materiau_additif()
	var rampe := Gradient.new()
	rampe.set_color(0, Color(0.4, 1.0, 0.9, 0.0))
	rampe.set_color(1, Color(0.4, 1.0, 0.9, 0.0))
	rampe.add_point(0.3, Color(0.5, 1.0, 0.92, 0.8))
	rampe.add_point(0.7, Color(0.9, 0.8, 0.5, 0.5))
	e.color_ramp = rampe
	return e


static var _voile: GradientTexture2D


static func _degrade_du_voile() -> GradientTexture2D:
	if _voile != null:
		return _voile
	var degrade := Gradient.new()
	degrade.set_color(0, Color(0.02, 0.05, 0.06, 0.9))
	degrade.set_color(1, Color(0.02, 0.05, 0.06, 0.1))
	degrade.add_point(0.32, Color(0.02, 0.05, 0.06, 0.8))
	degrade.add_point(0.62, Color(0.02, 0.05, 0.06, 0.25))
	_voile = GradientTexture2D.new()
	_voile.gradient = degrade
	_voile.width = 512
	_voile.height = 4
	return _voile


func _dessiner_l_embleme() -> void:
	var c := _embleme.size / 2.0
	var r := COTE_EMBLEME / 2.0
	var halo := Affichage.disque_flou(64)
	var pulse := 1.0 + 0.06 * sin(_temps * 1.3)
	_embleme.draw_texture_rect(halo, Rect2(c - Vector2(r, r) * 2.6 * pulse, Vector2(r, r) * 5.2 * pulse), false, Color(Affichage.HUD_ACTIF, 0.25))
	_embleme.draw_circle(c + Vector2(0, 2), r, Color(0, 0, 0, 0.45))
	_embleme.draw_circle(c, r, Affichage.HUD_METAL)
	_embleme.draw_circle(c, r - 1.6, Affichage.HUD_ENCRE_PROFONDE)
	_embleme.draw_circle(c, r - 3.0, Affichage.HUD_ENCRE)
	_embleme.draw_arc(c, r - 3.6, 0, TAU, 64, Color(Affichage.HUD_OR, 0.6), 0.8, true)
	_embleme.draw_arc(c, r - 0.8, PI * 1.05, PI * 1.95, 24, Color(Affichage.HUD_OS, 0.7), 1.0, true)
	for k in 8:
		var angle := TAU * k / 8.0 + PI / 8.0
		var p := c + Vector2(cos(angle), sin(angle)) * (r - 0.8)
		_embleme.draw_circle(p, 1.1, Affichage.HUD_OS)
	if _icone_embleme != null:
		var cote := r * 1.3
		_embleme.draw_texture_rect(_icone_embleme, Rect2(c - Vector2(cote, cote) / 2.0, Vector2(cote, cote)), false)


## Les boutons du menu, dans l'ordre (pour les tests).
func boutons_visibles() -> Array[String]:
	var noms: Array[String] = []
	for b in [_bouton_continuer, _bouton_nouvelle_partie, _bouton_tutoriel, _bouton_comment_jouer, _bouton_options, _bouton_credits, _bouton_quitter]:
		if (b as Bouton).visible:
			noms.append((b as Bouton).text)
	return noms
