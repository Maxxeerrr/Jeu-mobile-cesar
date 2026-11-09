class_name Bouton
extends Button
## Le seul bouton de l'interface (nuit 3 : refait dans la matière de `ThemeHud`).
##
## Cinq états : normal, survol, appuyé, désactivé, focus du clavier ; plus « actif » (le choix
## en cours, en turquoise). Il peut porter une miniature au-dessus du texte (menu de
## construction), une icône à gauche, ou n'être qu'un médaillon rond avec une icône ou un
## pictogramme dessiné par le code (pause, lecture, retour…).
##
## Il agit au relâchement et non à l'appui : on peut glisser hors du bouton pour changer d'avis.

## Les pictogrammes dessinés par le code (formes géométriques nettes à toutes les tailles).
const GLYPHES: Array[String] = ["pause", "lecture", "rapide", "retour", "fermer", "gauche", "droite", "menu", "plus", "moins"]

var _choisi := false
var _disponible := true
var _rond := false
var _principal := false
var _onglet := false
var _serre := false
## Une marge à gauche du texte (pour une icône posée à la main, comme dans les pastilles) ; < 0 : aucune.
var marge_gauche: float = -1.0
## La miniature (un sprite) au-dessus du texte, s'il y en a une.
var _icone: TextureRect
## L'animation de surbrillance (tutoriel), ou null.
var _pouls: Tween
var _hauteur_icone: float = 0.0
## Le pictogramme dessiné par le code ("" : aucun).
var glyphe: String = ""


func _init(libelle: String = "", au_clic: Callable = Callable()) -> void:
	text = libelle
	focus_mode = Control.FOCUS_NONE
	# Les icônes gravées sont réduites : lissées, pas pixelisées.
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	clip_text = true
	add_theme_font_size_override("font_size", Affichage.TEXTE_HUD)
	add_theme_color_override("font_outline_color", Color(0.02, 0.04, 0.05, 0.8))
	add_theme_constant_override("outline_size", 2)
	_appliquer_le_style()
	if au_clic.is_valid():
		pressed.connect(func() -> void:
			if _disponible:
				Sons.jouer_si_possible("clic")
				au_clic.call()
		)


## Un médaillon rond : une icône (gravure) ou un pictogramme du code, sans texte.
func en_rond(icone_ou_glyphe: Variant) -> Bouton:
	_rond = true
	text = ""
	if icone_ou_glyphe is Texture2D:
		icon = ThemeHud.icone_a_taille(icone_ou_glyphe, 16)
		expand_icon = true
		icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		glyphe = String(icone_ou_glyphe)
	_appliquer_le_style()
	return self


## Une icône à gauche du texte (onglets de catégorie, boutons des menus).
func icone_a_gauche(texture: Texture2D, cote: float) -> Bouton:
	icon = ThemeHud.icone_a_taille(texture, int(cote))
	expand_icon = false
	add_theme_constant_override("icon_max_width", int(cote))
	add_theme_constant_override("h_separation", 4)
	alignment = HORIZONTAL_ALIGNMENT_CENTER
	return self


## Le bouton mis en valeur (liseré d'or) : « Continuer », « Jouer », « Reprendre ».
func principal(oui: bool = true) -> Bouton:
	_principal = oui
	_appliquer_le_style()
	return self


## Un onglet : coins du bas droits, filet turquoise quand il est ouvert.
func onglet() -> Bouton:
	_onglet = true
	add_theme_font_size_override("font_size", Affichage.TEXTE_HUD_MIN)
	_appliquer_le_style()
	return self


## Un bouton serré (pastille de la barre du haut) : pas de marge en haut ni en bas.
func serre() -> Bouton:
	_serre = true
	_appliquer_le_style()
	return self


## Le clavier peut le choisir (menus) : Tab / flèches, Entrée pour valider, anneau visible.
func accepter_le_clavier() -> Bouton:
	focus_mode = Control.FOCUS_ALL
	return self


## Met une miniature au-dessus du texte (le menu de construction montre chaque bâtiment).
## L'image est lissée ; le texte, lui, n'est pas touché.
func ajouter_une_icone(texture: Texture2D, hauteur: float) -> void:
	_hauteur_icone = hauteur
	_icone = TextureRect.new()
	_icone.texture = texture
	_icone.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_icone.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_icone.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_icone.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_icone.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_icone.offset_top = 3.0
	_icone.offset_bottom = 3.0 + hauteur
	add_child(_icone)
	_appliquer_le_style()


## Replace et redimensionne le bouton.
func deplacer(x: float, y: float, largeur: float, hauteur: float) -> void:
	position = Vector2(x, y)
	size = Vector2(largeur, hauteur)


## Fait pulser le bouton en turquoise (le tutoriel montre ainsi où cliquer), ou arrête.
func surligner(oui: bool) -> void:
	if _pouls != null:
		_pouls.kill()
		_pouls = null
	self_modulate = Color.WHITE
	if not oui:
		return
	_pouls = create_tween().set_loops()
	_pouls.tween_property(self, "self_modulate", Color(0.6, 1.5, 1.4), 0.55).set_trans(Tween.TRANS_SINE)
	_pouls.tween_property(self, "self_modulate", Color.WHITE, 0.55).set_trans(Tween.TRANS_SINE)


func est_surligne() -> bool:
	return _pouls != null


## Met le bouton en évidence quand c'est lui qui est choisi.
func marquer_choisi(choisi: bool) -> void:
	if choisi == _choisi:
		return
	_choisi = choisi
	_appliquer_le_style()


func est_choisi() -> bool:
	return _choisi


## Grise le bouton quand l'action est impossible.
##
## Il reste à l'écoute de la souris : sinon le clic traverserait le bouton et irait viser une
## case de la carte cachée derrière lui.
func rendre_disponible(disponible: bool) -> void:
	if disponible == _disponible:
		return
	_disponible = disponible
	_appliquer_le_style()


func est_disponible() -> bool:
	return _disponible


func _appliquer_le_style() -> void:
	var etats := ThemeHud.etats_du_bouton(_choisi, _rond, _principal, _onglet)
	if not _disponible:
		# Désactivé : la plaque éteinte dans tous les états (il ne réagit plus au survol).
		for nom in ["normal", "hover", "pressed"]:
			etats[nom] = etats["disabled"]
	for nom in etats:
		var style: StyleBoxGravure = etats[nom]
		# Avec une miniature, le texte se place dessous.
		if _hauteur_icone > 0.0:
			style.content_margin_top = 4.0 + _hauteur_icone
			style.content_margin_bottom = 2.0
		if _rond:
			style.set_content_margin_all(3)
		elif _onglet or _serre:
			# Un onglet est bas : le texte ne doit pas le faire grandir.
			style.content_margin_top = 0
			style.content_margin_bottom = 0
		if marge_gauche >= 0.0:
			style.content_margin_left = marge_gauche
		add_theme_stylebox_override(nom, style)
	var couleur := Affichage.HUD_TEXTE if _disponible else Affichage.HUD_TEXTE_DISCRET
	if _choisi:
		couleur = Affichage.HUD_TITRE
	for nom in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		add_theme_color_override(nom, couleur)
	add_theme_color_override("font_disabled_color", Affichage.HUD_TEXTE_DISCRET)
	add_theme_color_override("icon_normal_color", Color(1, 1, 1, 1.0 if _disponible else 0.45))
	add_theme_color_override("icon_hover_color", Color(1.15, 1.15, 1.15) if _disponible else Color(1, 1, 1, 0.45))
	add_theme_color_override("icon_pressed_color", Color(0.85, 0.95, 0.95))
	add_theme_color_override("icon_focus_color", Color.WHITE)
	if _icone != null:
		_icone.modulate.a = 1.0 if _disponible else 0.45
	queue_redraw()


func _draw() -> void:
	if glyphe == "":
		return
	var couleur := Affichage.HUD_TITRE if _choisi else (Affichage.HUD_TEXTE if _disponible else Affichage.HUD_TEXTE_DISCRET)
	if is_hovered() and _disponible and not _choisi:
		couleur = Color.WHITE
	dessiner_glyphe(self, glyphe, Rect2(Vector2.ZERO, size), couleur)


## Dessine un pictogramme dans ce rectangle (utilisé par le bouton, et ailleurs au besoin).
static func dessiner_glyphe(sur: CanvasItem, nom: String, rect: Rect2, couleur: Color) -> void:
	var c := rect.get_center()
	var r := minf(rect.size.x, rect.size.y) * 0.24
	var ombre := Color(0, 0, 0, 0.6)
	var traits: Array = []   # [points, fermé ?, plein ?]
	match nom:
		"pause":
			for dx in [-0.45, 0.45]:
				var x: float = c.x + dx * r
				traits.append([PackedVector2Array([Vector2(x - r * 0.2, c.y - r * 0.8), Vector2(x + r * 0.2, c.y - r * 0.8),
						Vector2(x + r * 0.2, c.y + r * 0.8), Vector2(x - r * 0.2, c.y + r * 0.8)]), true, true])
		"lecture":
			traits.append([PackedVector2Array([c + Vector2(-r * 0.55, -r * 0.85), c + Vector2(r * 0.85, 0), c + Vector2(-r * 0.55, r * 0.85)]), true, true])
		"rapide":
			for dx in [-0.5, 0.45]:
				var o: Vector2 = c + Vector2(dx * r, 0)
				traits.append([PackedVector2Array([o + Vector2(-r * 0.45, -r * 0.75), o + Vector2(r * 0.5, 0), o + Vector2(-r * 0.45, r * 0.75)]), true, true])
		"retour":
			var arc := PackedVector2Array()
			for i in 13:
				var a := lerpf(-PI * 0.95, PI * 0.55, i / 12.0)
				arc.append(c + Vector2(cos(a), sin(a)) * r * 0.8)
			traits.append([arc, false, false])
			var bout := arc[0]
			traits.append([PackedVector2Array([bout + Vector2(-r * 0.45, -r * 0.05), bout + Vector2(r * 0.35, -r * 0.05), bout + Vector2(-0.05 * r, r * 0.6)]), true, true])
		"fermer":
			traits.append([PackedVector2Array([c + Vector2(-r, -r) * 0.7, c + Vector2(r, r) * 0.7]), false, false])
			traits.append([PackedVector2Array([c + Vector2(r, -r) * 0.7, c + Vector2(-r, r) * 0.7]), false, false])
		"gauche", "droite":
			var s := -1.0 if nom == "gauche" else 1.0
			traits.append([PackedVector2Array([c + Vector2(-s * r * 0.35, -r * 0.8), c + Vector2(s * r * 0.45, 0), c + Vector2(-s * r * 0.35, r * 0.8)]), false, false])
		"menu":
			for dy in [-0.6, 0.0, 0.6]:
				traits.append([PackedVector2Array([c + Vector2(-r * 0.8, dy * r), c + Vector2(r * 0.8, dy * r)]), false, false])
		"plus", "moins":
			traits.append([PackedVector2Array([c + Vector2(-r * 0.75, 0), c + Vector2(r * 0.75, 0)]), false, false])
			if nom == "plus":
				traits.append([PackedVector2Array([c + Vector2(0, -r * 0.75), c + Vector2(0, r * 0.75)]), false, false])
	var epaisseur := maxf(1.2, r * 0.28)
	for passe in 2:
		var teinte: Color = ombre if passe == 0 else couleur
		var decalage := Vector2(0.5, 0.7) if passe == 0 else Vector2.ZERO
		for t in traits:
			var pts: PackedVector2Array = t[0]
			var moved := PackedVector2Array()
			for p in pts:
				moved.append(p + decalage)
			if t[2]:
				sur.draw_colored_polygon(moved, teinte)
			else:
				if t[1]:
					moved.append(moved[0])
				sur.draw_polyline(moved, teinte, epaisseur, true)
