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

const LARGEUR: float = 340.0
const ENCRE := Color("3a2414")
const ENCRE_DOUCE := Color("6b4a2c")
const ENCRE_ROUGE := Color("8a1f14")
const ENCRE_VERTE := Color("2f5a22")
const CIRE := Color("9c1c1c")
const CIRE_TENUE := Color("b8862a")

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
	_signature.custom_minimum_size = Vector2(LARGEUR - MARGE * 2.0, 46)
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


## La signature du Roi (un paraphe à la plume) et son sceau de cire, à droite.
func _dessiner_la_signature() -> void:
	var s := _signature
	var droite := s.size.x - 20.0
	# Le paraphe : des boucles serrées à la plume, puis un long ombre qui revient souligner le nom.
	var points := PackedVector2Array()
	var depart := Vector2(droite - 150.0, 22.0)
	for i in 121:
		var t := float(i) / 120.0
		var x := depart.x + t * 105.0 + 11.0 * sin(t * TAU * 3.0)
		var y := depart.y - 11.0 * sin(t * TAU * 3.0 + 1.3) * (1.0 - 0.45 * t) - 4.0 * t
		points.append(Vector2(x, y))
	var fin := points[points.size() - 1]
	for i in 41:
		var t := float(i) / 40.0
		points.append(fin.lerp(Vector2(depart.x - 8.0, 31.0), t) + Vector2(0, sin(t * PI) * 7.0))
	s.draw_polyline(points, Color(ENCRE, 0.92), 1.6, true)
	var ombre := PackedVector2Array()
	for p in points:
		ombre.append(p + Vector2(0.6, 0.6))
	s.draw_polyline(ombre, Color(ENCRE, 0.4), 0.9, true)
	var police := s.get_theme_default_font()
	var italique := FontVariation.new()
	italique.base_font = police
	italique.variation_transform = Transform2D(Vector2(1, 0), Vector2(0.28, 1), Vector2.ZERO)
	s.draw_string(italique, Vector2(droite - 160.0, 44.0), "Le Roi Sans-Tête", HORIZONTAL_ALIGNMENT_RIGHT, 140.0, Affichage.TEXTE_HUD - 1, ENCRE_DOUCE)
	# Le sceau de cire : or si l'ordre a été tenu, rouge sinon.
	var centre := Vector2(28.0, 23.0)
	var cire := CIRE_TENUE if String(_carte.get("sceau", "")) == AnnoncesDuRegne.SCEAU_TENU else CIRE
	var bord := PackedVector2Array()
	for i in 24:
		var a := TAU * float(i) / 24.0
		bord.append(centre + Vector2.from_angle(a) * (19.0 + (1.6 if i % 2 == 0 else 0.0)))
	s.draw_colored_polygon(bord, cire.darkened(0.25))
	s.draw_circle(centre, 15.0, cire)
	s.draw_arc(centre, 11.5, 0, TAU, 32, cire.darkened(0.35), 1.2, true)
	var couronne := PackedVector2Array([centre + Vector2(-7, 4), centre + Vector2(-7, -3), centre + Vector2(-3.5, 1),
			centre + Vector2(0, -6), centre + Vector2(3.5, 1), centre + Vector2(7, -3), centre + Vector2(7, 4)])
	s.draw_colored_polygon(couronne, cire.darkened(0.4))
	if String(_carte.get("sceau", "")) == AnnoncesDuRegne.SCEAU_RATE:
		s.draw_line(centre + Vector2(-12, -10), centre + Vector2(10, 12), Color(0.15, 0.05, 0.03), 1.6, true)


func placer(ecran: Vector2) -> void:
	super.placer(ecran)
	contenu.position.y = MARGE + 8.0
	panneau.size.y = contenu.position.y + contenu.get_combined_minimum_size().y + MARGE + 8.0
	panneau.position = ((ecran - panneau.size) / 2.0).round()
	panneau.pivot_offset = panneau.size / 2.0
	_papier.position = Vector2.ZERO
	_papier.size = panneau.size
	(_papier.material as ShaderMaterial).set_shader_parameter("taille", panneau.size)
