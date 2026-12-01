class_name EditDuRoi
extends Fenetre
## Nuit 5 (2026-11-30) : l'ordre du Roi et son jugement ne passent plus par une petite carte qu'on rate. Ils
## arrivent sur un grand parchemin, au milieu de l'écran : le jeu s'arrête (la scène met en pause) tant que le
## joueur ne l'a pas fermé. Vieux papier, encre brune, signature du Roi et sceau de cire.
##
## Le texte vient d'AnnoncesDuRegne (mêmes cartes que Proclamation) ; ici, seulement la mise en scène.
## Plusieurs parchemins à la suite (jugement de l'an, puis nouvel ordre) : l'un après l'autre.

## Le joueur clique le bouton d'action du parchemin (AnnoncesDuRegne.ACTION_*).
signal action_demandee(action: String)
## Le dernier parchemin vient d'être fermé (la scène rend la vitesse d'avant).
signal tous_lus

## 2026-12-01 : 340 → 400, pour faire de la place au grand sceau et à la signature de Polydegmon.
const LARGEUR: float = 400.0
const ENCRE := Color("3a2414")
const ENCRE_DOUCE := Color("6b4a2c")
const ENCRE_ROUGE := Color("8a1f14")
const ENCRE_VERTE := Color("2f5a22")

## 2026-12-01 (THEME_MORTS.md, § souverain) : le sceau de cire de Polydegmon, le Roi Sans-Tête, et sa signature.
## Le sceau change selon le jugement : rouge (ordre en cours), or (tenu), fêlé (raté).
const SCEAU := preload("res://assets/roi/sceau_polydegmon.png")
const SCEAU_TENU := preload("res://assets/roi/sceau_polydegmon_tenu.png")
const SCEAU_RATE := preload("res://assets/roi/sceau_polydegmon_rate.png")
const SIGNATURE := preload("res://assets/roi/signature_polydegmon.png")
## La bande du bas : sa hauteur, celle du sceau et celle de la signature (en points d'interface).
const HAUTEUR_DE_LA_BANDE: float = 132.0
const HAUTEUR_DU_SCEAU: float = 124.0
const HAUTEUR_DE_LA_SIGNATURE: float = 118.0
## La chute du sceau : il attend la fin du fondu d'ouverture, puis tombe et s'écrase avec un choc sourd.
const ATTENTE_DE_LA_CHUTE: float = 0.22
const DUREE_DE_LA_CHUTE: float = 0.26
const ECHELLE_AU_DEPART: float = 1.7

## Le papier : fibres, taches et bords brûlés (le fond du panneau).
const SHADER_DU_PAPIER := """
shader_type canvas_item;
uniform vec2 taille = vec2(340.0, 300.0);
float bruit(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }
float doux(vec2 p) {
	vec2 i = floor(p); vec2 f = fract(p); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(bruit(i), bruit(i + vec2(1, 0)), f.x), mix(bruit(i + vec2(0, 1)), bruit(i + vec2(1, 1)), f.x), f.y);
}
float nuage(vec2 p) { return doux(p) * 0.5 + doux(p * 2.1) * 0.27 + doux(p * 4.3) * 0.15 + doux(p * 9.0) * 0.08; }
void fragment() {
	vec2 px = UV * taille;
	float bord = min(min(px.x, taille.x - px.x), min(px.y, taille.y - px.y));
	float dechirure = nuage(px * 0.09) * 9.0;
	if (bord < dechirure - 3.0) { discard; }
	vec3 papier = mix(vec3(0.80, 0.69, 0.50), vec3(0.91, 0.84, 0.68), nuage(px * 0.02));
	papier *= 0.93 + 0.07 * doux(vec2(px.x * 0.9, px.y * 0.05));
	float tache = smoothstep(0.62, 0.78, nuage(px * 0.012 + 3.7));
	papier = mix(papier, vec3(0.62, 0.47, 0.29), tache * 0.35);
	float brule = 1.0 - smoothstep(dechirure - 3.0, dechirure + 16.0, bord);
	papier = mix(papier, vec3(0.30, 0.17, 0.08), brule * 0.85);
	COLOR = vec4(papier, 1.0);
}
"""

var _file: Array[Dictionary] = []
var _carte: Dictionary = {}
var _papier: ColorRect
var _signature: Control
## Avancée de la chute du sceau : 0 (pas encore tombé, invisible) → 1 (posé sur le papier).
var _chute: float = 1.0
var _tween_de_la_chute: Tween
var _bouton_action: Bouton
var _bouton_lu: Bouton


func _init() -> void:
	super._init("", LARGEUR)
	voile.color = Color(0.0, 0.0, 0.0, 0.72)
	panneau.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	panneau.self_modulate = Color(1, 1, 1, 0) # le panneau d'ardoise de Fenetre ne se voit pas : seul le papier compte
	_papier = ColorRect.new()
	_papier.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var matiere := ShaderMaterial.new()
	var shader := Shader.new()
	shader.code = SHADER_DU_PAPIER
	matiere.shader = shader
	_papier.material = matiere
	panneau.add_child(_papier)
	panneau.move_child(_papier, 0)
	contenu.add_theme_constant_override("separation", 6)
	retour_demande.connect(_lu)


## Ajoute un parchemin (une carte d'AnnoncesDuRegne) ; montré tout de suite si rien n'est ouvert.
func annoncer(carte: Dictionary, ecran: Vector2) -> void:
	_file.append(carte)
	if not est_ouverte():
		_suivant(ecran)


func nombre_en_attente() -> int:
	return _file.size()


func genre_affiche() -> String:
	return String(_carte.get("genre", "")) if est_ouverte() else ""


## Oublie tout (nouvelle partie, écran de fin).
func tout_effacer() -> void:
	_file.clear()
	_carte = {}
	visible = false


func _suivant(ecran: Vector2) -> void:
	_carte = _file.pop_front()
	_remplir(_carte)
	ouvrir(ecran)
	_faire_tomber_le_sceau()


func _lu() -> void:
	if _file.is_empty():
		fermer()
		tous_lus.emit()
	else:
		_suivant(size)


func _remplir(carte: Dictionary) -> void:
	for enfant in contenu.get_children():
		contenu.remove_child(enfant)
		enfant.queue_free()
	_texte(String(carte.get("sur_titre", "")), Affichage.TEXTE_HUD - 1, ENCRE_DOUCE)
	var titre_du_roi := _texte(String(carte.get("titre", "")), Affichage.TEXTE_HUD_TITRE + 3, ENCRE)
	titre_du_roi.add_theme_constant_override("line_spacing", -2)
	contenu.add_child(_filet())
	if String(carte.get("batiment", "")) != "":
		var ligne := HBoxContainer.new()
		ligne.alignment = BoxContainer.ALIGNMENT_CENTER
		var image := ThemeHud.image_d_icone(String(carte["batiment"]), 30.0)
		if bool(carte.get("interdit", false)):
			image.modulate = Color(1, 0.55, 0.5)
		ligne.add_child(image)
		contenu.add_child(ligne)
	for ligne_de_texte in carte.get("lignes", []):
		var couleur := ENCRE
		match String(ligne_de_texte.get("gravite", "")):
			Journal.GRAVITE_DANGER: couleur = ENCRE_ROUGE
			Journal.GRAVITE_BON: couleur = ENCRE_VERTE
		_texte("· " + String(ligne_de_texte["texte"]), Affichage.TEXTE_HUD + 1, couleur, HORIZONTAL_ALIGNMENT_LEFT)
	if carte.has("frise"):
		var jugements: Array = carte["frise"].get("jugements", [])
		var tenus := 0
		for j in jugements:
			if bool((j as Dictionary).get("respecte", false)):
				tenus += 1
		_texte("Médailles du règne : %d sur %d" % [tenus, jugements.size()], Affichage.TEXTE_HUD, ENCRE_DOUCE)
	_signature = Control.new()
	_signature.name = "SceauEtSignature"
	_signature.custom_minimum_size = Vector2(LARGEUR - MARGE * 2.0, HAUTEUR_DE_LA_BANDE)
	_signature.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_signature.draw.connect(_dessiner_la_signature)
	contenu.add_child(_signature)
	var boutons := HBoxContainer.new()
	boutons.alignment = BoxContainer.ALIGNMENT_CENTER
	boutons.add_theme_constant_override("separation", 8)
	contenu.add_child(boutons)
	var action := String(carte.get("action", ""))
	_bouton_action = null
	if action != "" and action != AnnoncesDuRegne.ACTION_OUVRIR_LES_OBJECTIFS:
		var texte_action := String(carte.get("texte_de_l_action", "Voir le Colosse"))
		_bouton_action = Bouton.new(texte_action, func() -> void:
			action_demandee.emit(action)
			_lu()).accepter_le_clavier()
		_bouton_action.name = "Action"
		_bouton_action.custom_minimum_size = Vector2(130, HAUTEUR_BOUTON)
		boutons.add_child(_bouton_action)
	var annonce: bool = carte.get("genre", "") in [AnnoncesDuRegne.GENRE_DECRET, AnnoncesDuRegne.GENRE_DEMANDE] and String(carte.get("sceau", "")) == ""
	var texte_lu := "J'obéis" if annonce else "Fermer"
	if not _file.is_empty():
		texte_lu += " (encore %d)" % _file.size()
	_bouton_lu = Bouton.new(texte_lu, _lu).accepter_le_clavier()
	_bouton_lu.principal()
	_bouton_lu.custom_minimum_size = Vector2(120, HAUTEUR_BOUTON)
	boutons.add_child(_bouton_lu)
	bouton_du_focus = _bouton_lu


func _texte(texte: String, taille: int, couleur: Color, alignement: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> Label:
	var etiquette := Label.new()
	etiquette.text = texte
	etiquette.add_theme_font_size_override("font_size", taille)
	etiquette.add_theme_color_override("font_color", couleur)
	etiquette.add_theme_constant_override("outline_size", 0)
	etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiquette.horizontal_alignment = alignement
	etiquette.custom_minimum_size = Vector2(LARGEUR - MARGE * 2.0 - 16.0, 0)
	etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	contenu.add_child(etiquette)
	return etiquette


## Un filet d'encre avec un losange au milieu.
func _filet() -> Control:
	var filet := Control.new()
	filet.custom_minimum_size = Vector2(LARGEUR - MARGE * 2.0, 6)
	filet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	filet.draw.connect(func() -> void:
		var l := filet.size.x
		filet.draw_line(Vector2(l * 0.18, 3), Vector2(l * 0.82, 3), Color(ENCRE_DOUCE, 0.7), 0.8, true)
		var c := Vector2(l / 2.0, 3)
		filet.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -3), c + Vector2(3, 0), c + Vector2(0, 3), c + Vector2(-3, 0)]), ENCRE_DOUCE))
	return filet


## Le sceau qui va avec le jugement de la carte : or si l'ordre a été tenu, fêlé s'il a été raté, rouge sinon.
func texture_du_sceau() -> Texture2D:
	match String(_carte.get("sceau", "")):
		AnnoncesDuRegne.SCEAU_TENU: return SCEAU_TENU
		AnnoncesDuRegne.SCEAU_RATE: return SCEAU_RATE
	return SCEAU


## Le grand sceau de cire à gauche, la signature de Polydegmon à droite (2026-12-01, images de assets/roi/).
func _dessiner_la_signature() -> void:
	var s := _signature
	var h := s.size.y
	# La signature : calée à droite, centrée en hauteur.
	var taille_sig := Vector2(SIGNATURE.get_width() * HAUTEUR_DE_LA_SIGNATURE / SIGNATURE.get_height(), HAUTEUR_DE_LA_SIGNATURE)
	s.draw_texture_rect(SIGNATURE, Rect2(Vector2(s.size.x - taille_sig.x - 6.0, (h - taille_sig.y) / 2.0), taille_sig), false)
	# Le sceau : il tombe de haut (plus grand, transparent), puis s'écrase sur le papier.
	if _chute <= 0.0:
		return
	var texture := texture_du_sceau()
	var base := Vector2(texture.get_width() * HAUTEUR_DU_SCEAU / texture.get_height(), HAUTEUR_DU_SCEAU)
	var echelle := lerpf(ECHELLE_AU_DEPART, 1.0, _chute)
	var taille := base * echelle
	var centre := Vector2(6.0 + base.x / 2.0, h / 2.0)
	# Son ombre sur le papier, qui se resserre à mesure qu'il approche.
	var ombre := Rect2(centre - taille / 2.0 + Vector2(4.0, 6.0) * echelle, taille)
	s.draw_texture_rect(texture, ombre, false, Color(0.12, 0.05, 0.02, 0.35 * _chute))
	s.draw_texture_rect(texture, Rect2(centre - taille / 2.0, taille), false, Color(1, 1, 1, clampf(_chute * 1.6, 0.0, 1.0)))


func _regler_la_chute(valeur: float) -> void:
	_chute = valeur
	if is_instance_valid(_signature):
		_signature.queue_redraw()


## À chaque parchemin, le sceau tombe et s'écrase avec un choc sourd (le son de pose, joué grave).
func _faire_tomber_le_sceau() -> void:
	if _tween_de_la_chute != null:
		_tween_de_la_chute.kill()
	_regler_la_chute(0.0)
	_tween_de_la_chute = create_tween()
	_tween_de_la_chute.tween_interval(ATTENTE_DE_LA_CHUTE)
	_tween_de_la_chute.tween_method(_regler_la_chute, 0.0, 1.0, DUREE_DE_LA_CHUTE).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween_de_la_chute.tween_callback(func() -> void: Sons.jouer_si_possible("pose", 0.55))


func placer(ecran: Vector2) -> void:
	super.placer(ecran)
	contenu.position.y = MARGE + 8.0
	panneau.size.y = contenu.position.y + contenu.get_combined_minimum_size().y + MARGE + 8.0
	panneau.position = ((ecran - panneau.size) / 2.0).round()
	panneau.pivot_offset = panneau.size / 2.0
	_papier.position = Vector2.ZERO
	_papier.size = panneau.size
	(_papier.material as ShaderMaterial).set_shader_parameter("taille", panneau.size)
