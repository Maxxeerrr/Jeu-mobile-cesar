class_name EcranTitre
extends Control
## Le menu principal (nuit 3, refait de zéro), au lancement du jeu et depuis la pause.
##
## Plein écran : la ville vit derrière, assombrie à gauche ; l'emblème du Roi Sans-Tête, le titre
## « Asphodèle » en lettres d'os lumineuses, puis une colonne de boutons d'ardoise :
## Continuer (s'il y a une partie, avec son résumé), Nouvelle partie (ou Jouer), Comment jouer,
## Options, Crédits, Quitter. La version du jeu en petit dans un coin.
##
## Il couvre tout l'écran et arrête la souris. Il ne décide rien : il prévient la scène.

signal continuer_demande
signal nouvelle_partie_demandee
signal comment_jouer_demande
signal options_demandees
signal credits_demandes
signal quitter_demande

const SOUS_TITRE: String = "Cité du royaume des morts"
const VERSION: String = "version de travail · nuit 3"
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
var _bouton_comment_jouer: Bouton
var _bouton_options: Bouton
var _bouton_credits: Bouton
var _bouton_quitter: Bouton
var _version: Label
var _a_une_partie := false
var _temps: float = 0.0
var _icone_embleme: Texture2D = ThemeHud.icone("sacrifice")
var _fondu: Tween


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
	add_child(_titre)

	_sous_titre = ThemeHud.texte(Affichage.TEXTE_HUD + 2, Affichage.HUD_OR)
	_sous_titre.text = SOUS_TITRE
	add_child(_sous_titre)

	_bouton_continuer = _bouton("Continuer", func() -> void: continuer_demande.emit())
	_bouton_continuer.principal()
	_resume = ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
	add_child(_resume)
	_bouton_nouvelle_partie = _bouton("Nouvelle partie", func() -> void: nouvelle_partie_demandee.emit())
	_bouton_comment_jouer = _bouton("Comment jouer", func() -> void: comment_jouer_demande.emit())
	_bouton_options = _bouton("Options", func() -> void: options_demandees.emit())
	_bouton_credits = _bouton("Crédits", func() -> void: credits_demandes.emit())
	_bouton_quitter = _bouton("Quitter", func() -> void: quitter_demande.emit())

	_version = ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Color(Affichage.HUD_TEXTE_DISCRET, 0.8))
	_version.text = VERSION
	add_child(_version)


func _bouton(texte: String, au_clic: Callable) -> Bouton:
	var b := Bouton.new(texte, au_clic).accepter_le_clavier()
	b.add_theme_font_size_override("font_size", Affichage.TEXTE_HUD + 2)
	add_child(b)
	return b


## Montre le menu. Sans partie sauvegardée, « Continuer » disparaît et « Nouvelle partie »
## devient « Jouer ». `resume` : une ligne sur la partie en cours (« An 3, mois 7 · 412 âmes »).
func montrer(a_une_partie: bool, ecran: Vector2, resume: String = "") -> void:
	_a_une_partie = a_une_partie
	_bouton_continuer.visible = a_une_partie
	_resume.visible = a_une_partie and resume != ""
	_resume.text = resume
	_bouton_nouvelle_partie.text = "Nouvelle partie" if a_une_partie else "Jouer"
	_bouton_nouvelle_partie.principal(not a_une_partie)
	visible = true
	placer(ecran)
	if _fondu != null:
		_fondu.kill()
	modulate.a = 0.0
	_fondu = create_tween()
	_fondu.tween_property(self, "modulate:a", 1.0, 0.35)
	(_bouton_continuer if a_une_partie else _bouton_nouvelle_partie).grab_focus()


func cacher() -> void:
	visible = false


func a_une_partie() -> bool:
	return _a_une_partie


func placer(ecran: Vector2) -> void:
	position = Vector2.ZERO
	size = ecran
	_fond.position = Vector2.ZERO
	_fond.size = ecran
	if _accroche != null:
		_accroche.size = ecran * 1.06
		_accroche.pivot_offset = ecran * 0.53
		_accroche.position = -ecran * 0.03
		_brume.position = Vector2(-ecran.x * 0.5, ecran.y * 0.35)
		_brume.size = Vector2(ecran.x * 2.0, ecran.y * 0.7)
		_lueurs.position = Vector2(ecran.x * 0.6, ecran.y * 0.8)
		_lueurs.emission_rect_extents = Vector2(ecran.x * 0.45, ecran.y * 0.25)

	var x := maxf(28.0, ecran.x * 0.085)
	var y := maxf(20.0, ecran.y * 0.12)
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
			_resume.size = Vector2(LARGEUR_COLONNE, 14.0)
			_resume.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			y += 14.0
		y += ECART + 2.0
	for b in [_bouton_nouvelle_partie, _bouton_comment_jouer, _bouton_options, _bouton_credits, _bouton_quitter]:
		(b as Bouton).deplacer(x, y, LARGEUR_COLONNE, HAUTEUR_BOUTON)
		y += HAUTEUR_BOUTON + ECART
		if b == _bouton_nouvelle_partie or b == _bouton_credits:
			y += 4.0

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
		var s := 1.0 + 0.025 * (0.5 - 0.5 * cos(_temps * TAU / 40.0))
		_accroche.scale = Vector2(s, s)
		_brume.position.x = -size.x * 0.5 + fposmod(_temps * 9.0, size.x * 0.5)
	# Le titre respire doucement (sa lueur monte et descend).
	var souffle := 0.45 + 0.15 * sin(_temps * 1.3)
	_titre.add_theme_color_override("font_shadow_color", Color(Affichage.HUD_ACTIF, souffle))


func _dessiner_le_fond() -> void:
	var ecran := _fond.size
	# Voile : très sombre à gauche, transparent vers la droite (la ville se voit). Un dégradé lisse.
	_fond.draw_texture_rect(_degrade_du_voile(), Rect2(Vector2.ZERO, ecran), false)
	# Une bande d'or fine le long de la colonne, comme une reliure.
	var x := maxf(28.0, ecran.x * 0.085) + LARGEUR_COLONNE + 30.0
	_fond.draw_line(Vector2(x, ecran.y * 0.1), Vector2(x, ecran.y * 0.9), Color(Affichage.HUD_OR, 0.12), 1.0, true)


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
	for b in [_bouton_continuer, _bouton_nouvelle_partie, _bouton_comment_jouer, _bouton_options, _bouton_credits, _bouton_quitter]:
		if (b as Bouton).visible:
			noms.append((b as Bouton).text)
	return noms
