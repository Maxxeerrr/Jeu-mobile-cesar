class_name Proclamation
extends Control
## Les cartes d'annonce des temps forts du règne (mission 2, 2026-11-22) : début du règne, jugement d'un
## décret, nouveau décret de l'année, palier atteint, étage du Colosse bâti. Le texte vient
## d'AnnoncesDuRegne ; ici, seulement la mise en scène.
##
## Une carte à la fois, en haut au centre (sous la barre du haut et les alertes, à gauche du panneau des
## objectifs) ; les suivantes attendent leur tour. Elle n'arrête jamais le jeu et n'oblige à rien : elle
## s'efface seule après un temps de lecture, qui ne s'écoule que pendant que le temps du jeu passe et que la
## souris n'est pas dessus ; un clic (ou Échap) la ferme tout de suite. Quand le Roi juge un décret, son sceau
## tombe sur la carte (apposé en or, ou brisé en rouge), au moment où sonne le jugement ; la frise des sceaux
## du règne (FriseDesSceaux) montre alors toutes les années.

## Le joueur clique le bouton d'une carte (AnnoncesDuRegne.ACTION_*).
signal action_demandee(action: String)
## La souris passe sur une pastille de la frise de la carte (texte de sa bulle, et où) ; la scène montre la bulle.
signal survol_commence(texte: String, rect: Rect2)
signal survol_fini
## Une carte vient d'apparaître, ou plus aucune n'est affichée (la carte prend une place du plafond des
## pastilles du journal, docs/HUD.md).
signal affichage_change

## La largeur d'une carte, en points d'interface (environ 810 pixels en 1920 × 1080).
const LARGEUR: float = 360.0
const MARGE: float = 8.0
## Le médaillon (sceau et emblème), à gauche du texte.
const COTE_DU_MEDAILLON: float = 40.0
## Le temps de lecture : une base, plus un peu par lettre, borné (secondes de jeu qui passe).
const LECTURE_DE_BASE: float = 5.0
const LECTURE_PAR_LETTRE: float = 0.035
const LECTURE_MIN: float = 7.0
const LECTURE_MAX: float = 16.0
## Au-delà, les cartes en attente les plus anciennes sont oubliées (le journal les garde).
const ATTENTE_MAX: int = 4

const DUREE_D_APPARITION: float = 0.35
const DUREE_DE_DISPARITION: float = 0.22
## Le sceau tombe un peu après l'apparition de la carte.
const RETARD_DU_SCEAU: float = 0.3
## La chute du sceau, jusqu'au choc (secondes).
const DUREE_DE_LA_CHUTE: float = 0.32
const RETARD_MIN_DU_SCEAU: float = 0.05

## Les cartes à montrer après celle-ci.
var _attente: Array[Dictionary] = []
## La carte affichée (ce qu'en dit AnnoncesDuRegne), et ses nœuds.
var _carte: Dictionary = {}
var _panneau: PanelContainer
var _medaillon: Medaillon
var _indication: Label
## L'animation de sortie de la carte affichée (arrêtée si tout est effacé entre-temps).
var _sortie: Tween
## Le temps de lecture qu'il reste, et celui du départ (pour la jauge en bas de la carte).
var _reste: float = 0.0
var _lecture: float = 1.0
## Le temps du jeu passe-t-il ? (La scène le dit à chaque changement de vitesse.)
var temps_en_marche: bool = true
var _survolee := false
var _en_sortie := false
## La zone où poser la carte : l'écran, le haut libre (sous la barre et les alertes), le bord droit libre.
var _ecran := Vector2(853.33, 480)
var _haut: float = 40.0
var _droite: float = 853.33
## L'apparition (0 → 1), qui fait glisser la carte de quelques points vers le bas.
var _apparition: float = 1.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Ajoute une carte (AnnoncesDuRegne) : montrée tout de suite si rien n'est affiché, sinon après les autres.
func annoncer(carte: Dictionary) -> void:
	if _carte.is_empty():
		_montrer(carte)
		return
	_attente.append(carte)
	while _attente.size() > ATTENTE_MAX:
		_attente.pop_front()
	_mettre_a_jour_l_indication()


func est_ouverte() -> bool:
	return not _carte.is_empty()


## La carte affichée est-elle l'exemple du tutoriel (AnnoncesDuRegne.exemple_de_decret) ?
func montre_un_exemple() -> bool:
	return bool(_carte.get("exemple", false))


## Le genre de la carte affichée ("" si aucune).
func genre_affiche() -> String:
	return String(_carte.get("genre", ""))


func nombre_en_attente() -> int:
	return _attente.size()


## Ferme la carte affichée (clic, ou fin du temps de lecture) ; la suivante viendra ensuite.
func fermer() -> void:
	if _panneau == null or _en_sortie:
		return
	_en_sortie = true
	var panneau := _panneau
	if not is_inside_tree():
		_suivante(panneau)
		return
	_sortie = create_tween().set_parallel(true)
	_sortie.tween_property(panneau, "modulate:a", 0.0, DUREE_DE_DISPARITION).set_ease(Tween.EASE_IN)
	_sortie.tween_property(self, "_apparition", 0.6, DUREE_DE_DISPARITION).set_ease(Tween.EASE_IN)
	_sortie.chain().tween_callback(func() -> void: _suivante(panneau))


## Oublie tout (nouvelle partie, écran de fin).
func tout_effacer() -> void:
	_effacer_la_bulle_de_la_frise(_panneau)
	# Une carte en train de s'effacer : son animation s'arrête avec elle.
	if _sortie != null and _sortie.is_valid():
		_sortie.kill()
	_attente.clear()
	if _panneau != null:
		_panneau.queue_free()
	_panneau = null
	_medaillon = null
	_carte = {}
	_en_sortie = false
	affichage_change.emit()


## La place disponible : sous `haut`, à gauche de `droite`.
func placer(ecran: Vector2, haut: float, droite: float) -> void:
	_ecran = ecran
	_haut = haut
	_droite = droite
	position = Vector2.ZERO
	size = ecran
	_ranger()


## Les rectangles qui arrêtent la souris (la carte affichée).
func zones_occupees() -> Array[Rect2]:
	var zones: Array[Rect2] = []
	if _panneau != null and not _en_sortie:
		zones.append(_panneau.get_global_rect())
	return zones


## Quand le sceau tombe (secondes après l'apparition de la carte) : au moment où sonne le jugement, si la
## scène l'a noté dans la carte (« moment_du_sceau », en millisecondes de Time.get_ticks_msec) et qu'il est
## encore à venir ; sinon RETARD_DU_SCEAU. Le choc arrive à la fin de la chute (DUREE_DE_LA_CHUTE).
static func retard_du_sceau(carte: Dictionary, maintenant_ms: int) -> float:
	var moment: int = int(carte.get("moment_du_sceau", -1))
	if moment < 0:
		return RETARD_DU_SCEAU
	# Le son est déjà passé depuis longtemps (la carte attendait son tour) : chute ordinaire.
	if moment - maintenant_ms < -200:
		return RETARD_DU_SCEAU
	# Sinon, au plus près du son (la chute ne peut pas commencer avant la carte).
	return maxf((moment - maintenant_ms) / 1000.0 - DUREE_DE_LA_CHUTE, RETARD_MIN_DU_SCEAU)


## Le temps de lecture d'une carte, d'après la longueur de son texte.
static func temps_de_lecture(carte: Dictionary) -> float:
	return clampf(LECTURE_DE_BASE + AnnoncesDuRegne.texte_entier(carte).length() * LECTURE_PAR_LETTRE, LECTURE_MIN, LECTURE_MAX)


func _suivante(ancien: PanelContainer) -> void:
	_effacer_la_bulle_de_la_frise(ancien)
	if is_instance_valid(ancien):
		ancien.queue_free()
	# Une carte effacée entre-temps (tout_effacer) dont l'animation de sortie finit : une autre carte est peut-être
	# déjà affichée ; on ne touche à rien (sinon deux cartes se montreraient l'une sur l'autre).
	if ancien != _panneau:
		return
	_panneau = null
	_medaillon = null
	_carte = {}
	_en_sortie = false
	if not _attente.is_empty():
		_montrer(_attente.pop_front())
	else:
		affichage_change.emit()


func _process(delta: float) -> void:
	if _panneau == null:
		return
	if temps_en_marche and not _survolee and not _en_sortie:
		_reste -= delta
		if _reste <= 0.0:
			fermer()
	_ranger()
	_panneau.queue_redraw()


func _ranger() -> void:
	if _panneau == null:
		return
	var largeur := minf(LARGEUR, maxf(160.0, _droite - 2.0 * MARGE))
	_panneau.custom_minimum_size = Vector2(largeur, 0)
	_panneau.size = Vector2(largeur, 0)
	_panneau.size = _panneau.get_combined_minimum_size()
	# Centrée sur l'écran si elle tient à gauche du panneau des objectifs ; sinon, collée à sa gauche.
	var x := clampf((_ecran.x - largeur) / 2.0, MARGE, maxf(MARGE, _droite - largeur - MARGE))
	_panneau.position = Vector2(roundf(x), roundf(_haut + MARGE - 10.0 * (1.0 - _apparition)))


# ─── La carte ───

func _montrer(carte: Dictionary) -> void:
	_carte = carte
	_en_sortie = false
	_survolee = false
	_lecture = temps_de_lecture(carte)
	_reste = _lecture
	_panneau = _fabriquer(carte)
	add_child(_panneau)
	affichage_change.emit()
	_mettre_a_jour_l_indication()
	_apparition = 0.0
	_ranger()
	if not is_inside_tree():
		_apparition = 1.0
		return
	_panneau.modulate.a = 0.0
	var t := create_tween().set_parallel(true)
	t.tween_property(_panneau, "modulate:a", 1.0, DUREE_D_APPARITION).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "_apparition", 1.0, DUREE_D_APPARITION).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_medaillon.jouer(String(carte.get("sceau", "")), retard_du_sceau(carte, Time.get_ticks_msec()))


func _fabriquer(carte: Dictionary) -> PanelContainer:
	var panneau := PanelContainer.new()
	panneau.name = "Carte_" + String(carte["genre"])
	var style := ThemeHud.panneau(true)
	style.lueur = Color(_couleur_du_genre(carte), 0.55)
	style.set_content_margin_all(10)
	style.content_margin_bottom = 12
	panneau.add_theme_stylebox_override("panel", style)
	panneau.mouse_filter = Control.MOUSE_FILTER_STOP
	panneau.mouse_entered.connect(func() -> void: _survolee = true)
	panneau.mouse_exited.connect(func() -> void: _survolee = false)
	panneau.gui_input.connect(func(evenement: InputEvent) -> void:
		var clic := evenement as InputEventMouseButton
		if clic != null and clic.pressed and clic.button_index == MOUSE_BUTTON_LEFT:
			fermer())
	panneau.draw.connect(func() -> void: _dessiner_la_jauge(panneau))

	var rangee := HBoxContainer.new()
	rangee.add_theme_constant_override("separation", 10)
	rangee.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panneau.add_child(rangee)

	_medaillon = Medaillon.new(_texture_de_l_embleme(carte), _couleur_du_genre(carte), bool(carte.get("interdit", false)))
	_medaillon.custom_minimum_size = Vector2(COTE_DU_MEDAILLON, COTE_DU_MEDAILLON)
	_medaillon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	rangee.add_child(_medaillon)

	var colonne := VBoxContainer.new()
	colonne.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	colonne.add_theme_constant_override("separation", 1)
	colonne.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rangee.add_child(colonne)

	var sur_titre := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_OR)
	sur_titre.text = String(carte["sur_titre"])
	sur_titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	colonne.add_child(sur_titre)
	var titre := ThemeHud.texte(Affichage.TEXTE_HUD_TITRE, Affichage.HUD_TITRE_LUMINEUX)
	titre.name = "Titre"
	titre.text = String(carte["titre"])
	titre.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	colonne.add_child(titre)
	var espace := Control.new()
	espace.custom_minimum_size = Vector2(0, 3)
	colonne.add_child(espace)
	for ligne: Dictionary in carte["lignes"]:
		var etiquette := ThemeHud.texte(Affichage.TEXTE_HUD, Journal.couleur_de(String(ligne["gravite"])).lightened(0.45))
		etiquette.text = String(ligne["texte"])
		etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		# Interligne serré (comme les noms du menu) : une ligne repliée reste un seul bloc, et la carte reste basse.
		etiquette.add_theme_constant_override("line_spacing", -2)
		colonne.add_child(etiquette)

	if carte.has("frise"):
		colonne.add_child(_rangee_de_la_frise(carte["frise"]))

	var pied := HBoxContainer.new()
	pied.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pied.add_theme_constant_override("separation", 6)
	var indication := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
	indication.name = "Indication"
	indication.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var pied_du_genre := {
		AnnoncesDuRegne.GENRE_DECRET: "Suivi dans le panneau des objectifs · clic ou Échap : fermer",
		AnnoncesDuRegne.GENRE_SACRIFICE: "Déclaration : panneau des objectifs · clic ou Échap : fermer",
	}
	indication.set_meta("base", String(pied_du_genre.get(String(carte["genre"]), "Clic ou Échap : fermer")))
	_indication = indication
	indication.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	indication.size_flags_vertical = Control.SIZE_SHRINK_END
	pied.add_child(indication)
	var action := String(carte.get("action", ""))
	if action in [AnnoncesDuRegne.ACTION_VOIR_LE_COLOSSE, AnnoncesDuRegne.ACTION_VOIR_L_ETAGE, AnnoncesDuRegne.ACTION_OUVRIR_LES_OBJECTIFS,
			AnnoncesDuRegne.ACTION_BATIR_L_ETAGE]:
		var bouton := Bouton.new(String(carte.get("texte_de_l_action", "Voir le Colosse")), func() -> void:
			action_demandee.emit(action)
			fermer())
		bouton.name = "Action"
		bouton.principal()
		# Assez large pour son texte (le bouton coupe ce qui dépasse) : « Voir l'îlot du Colosse » est plus long.
		var largeur_du_texte := bouton.get_theme_font("font").get_string_size(bouton.text, HORIZONTAL_ALIGNMENT_LEFT, -1,
				bouton.get_theme_font_size("font_size")).x
		bouton.custom_minimum_size = Vector2(maxf(96.0, largeur_du_texte + 20.0), 17)
		pied.add_child(bouton)
	colonne.add_child(pied)
	return panneau


## « Sceaux du règne : 3 sur 5 » et la frise (une pastille par année de décret), l'année jugée qui luit.
func _rangee_de_la_frise(donnees: Dictionary) -> HBoxContainer:
	var rangee := HBoxContainer.new()
	rangee.name = "Frise"
	rangee.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rangee.add_theme_constant_override("separation", 6)
	var frise := FriseDesSceaux.new()
	frise.lire(donnees["jugements"], int(donnees["an"]), false)
	frise.an_mis_en_valeur = int(donnees.get("mis_en_valeur", 0))
	frise.name = "FriseDesSceaux"
	# Au survol, chaque pastille dit son année, son décret et son verdict (comme dans le panneau des objectifs).
	frise.activer_les_bulles("")
	frise.survol_commence.connect(func(texte: String, rect: Rect2) -> void: survol_commence.emit(texte, rect))
	frise.survol_fini.connect(func() -> void: survol_fini.emit())
	frise.custom_minimum_size = Vector2(FriseDesSceaux.nombre_d_annees() * 13.0, 13.0)
	frise.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var compte := frise.compte()
	var etiquette := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_OR)
	etiquette.text = "Sceaux du règne : %d sur %d" % [compte.x, compte.y]
	etiquette.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rangee.add_child(etiquette)
	rangee.add_child(frise)
	return rangee


## La carte s'en va alors que la souris est sur sa frise : la bulle s'efface avec elle.
func _effacer_la_bulle_de_la_frise(panneau: PanelContainer) -> void:
	if panneau == null or not is_instance_valid(panneau):
		return
	var frise := panneau.find_child("FriseDesSceaux", true, false) as FriseDesSceaux
	if frise != null and frise.est_survolee():
		survol_fini.emit()


## Le pied de la carte : comment la fermer, et combien d'annonces attendent derrière elle.
func _mettre_a_jour_l_indication() -> void:
	if _indication == null or not is_instance_valid(_indication):
		return
	var texte := String(_indication.get_meta("base", ""))
	var n := _attente.size()
	if n > 0:
		texte += " · %d autre%s annonce%s ensuite" % [n, "s" if n > 1 else "", "s" if n > 1 else ""]
	_indication.text = texte


## La fine jauge du temps de lecture, en bas de la carte.
func _dessiner_la_jauge(panneau: PanelContainer) -> void:
	if panneau != _panneau:
		return
	var part := clampf(_reste / maxf(_lecture, 0.01), 0.0, 1.0)
	var largeur := panneau.size.x - 24.0
	var y := panneau.size.y - 6.0
	panneau.draw_line(Vector2(12, y), Vector2(12 + largeur, y), Color(Affichage.HUD_METAL, 0.35), 1.0)
	panneau.draw_line(Vector2(12, y), Vector2(12 + largeur * part, y), Color(_couleur_du_genre(_carte), 0.8), 1.0)


static func _couleur_du_genre(carte: Dictionary) -> Color:
	if carte.get("couleur") is Color:
		return carte["couleur"]
	match String(carte.get("sceau", "")):
		AnnoncesDuRegne.SCEAU_RATE:
			return Affichage.ETAT_DANGER
		AnnoncesDuRegne.SCEAU_TENU:
			return Affichage.HUD_OR
	match String(carte.get("genre", "")):
		AnnoncesDuRegne.GENRE_PALIER:
			return Affichage.HUD_OR
		AnnoncesDuRegne.GENRE_DECRET:
			return Affichage.ETAT_ATTENTION
	return Affichage.HUD_TITRE


static func _texture_de_l_embleme(carte: Dictionary) -> Texture2D:
	var batiment := String(carte.get("batiment", ""))
	if batiment != "":
		var miniature := Affichage.miniature_du_menu(batiment)
		if miniature != null:
			return miniature
	return ThemeHud.icone(String(carte.get("embleme", AnnoncesDuRegne.EMBLEME_DU_ROI)))


## Le médaillon de la carte : un disque gravé et son emblème. Quand le Roi juge, son sceau de cire tombe
## dessus (il grossit, s'écrase, une onde part) : or s'il est apposé, rouge et fendu s'il est brisé.
class Medaillon:
	extends Control

	var _embleme: TextureRect
	var _couleur: Color
	var _sceau: String = ""
	## La chute du sceau (0 : pas encore tombé, 1 : posé), l'onde du choc (0 → 1) et le tremblement.
	var chute: float = 0.0
	var onde: float = 1.0
	var tremblement: float = 0.0

	## `interdit` : l'emblème est un bâtiment que le décret défend de poser (« Silence ») : il est barré de rouge.
	func _init(texture: Texture2D, couleur: Color, interdit: bool = false) -> void:
		_couleur = couleur
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		_embleme = TextureRect.new()
		_embleme.texture = texture
		_embleme.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_embleme.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_embleme.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		_embleme.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_embleme)
		if interdit:
			# Par-dessus l'emblème : un cercle barré, comme un panneau d'interdiction.
			var barre := Control.new()
			barre.name = "Interdit"
			barre.mouse_filter = Control.MOUSE_FILTER_IGNORE
			barre.set_anchors_preset(Control.PRESET_FULL_RECT)
			barre.draw.connect(func() -> void:
				var c := barre.size / 2.0
				var r := barre.size.x / 2.0 - 4.0
				barre.draw_arc(c, r, 0, TAU, 32, Color(Affichage.ETAT_DANGER, 0.9), 2.0, true)
				barre.draw_line(c + Vector2(-r, -r) * 0.7, c + Vector2(r, r) * 0.7, Color(Affichage.ETAT_DANGER, 0.9), 2.0, true))
			add_child(barre)
		resized.connect(_ranger)

	## Lance la mise en scène : `sceau` vide, l'emblème apparaît simplement ; sinon le sceau tombe après `retard`.
	func jouer(sceau: String, retard: float) -> void:
		_sceau = sceau
		if not is_inside_tree():
			chute = 1.0
			return
		var t := create_tween()
		if sceau == "":
			chute = 1.0
			_embleme.modulate.a = 0.0
			t.tween_property(_embleme, "modulate:a", 1.0, 0.4).set_delay(0.1)
			return
		chute = 0.0
		t.tween_interval(retard)
		t.tween_property(self, "chute", 1.0, Proclamation.DUREE_DE_LA_CHUTE).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_callback(func() -> void: onde = 0.0)
		t.tween_property(self, "onde", 1.0, 0.55).set_ease(Tween.EASE_OUT)
		if sceau == AnnoncesDuRegne.SCEAU_RATE:
			var secousse := create_tween()
			secousse.tween_interval(retard + Proclamation.DUREE_DE_LA_CHUTE)
			secousse.tween_property(self, "tremblement", 1.0, 0.04)
			secousse.tween_property(self, "tremblement", -1.0, 0.07)
			secousse.tween_property(self, "tremblement", 0.6, 0.06)
			secousse.tween_property(self, "tremblement", 0.0, 0.08)

	func est_pose() -> bool:
		return chute >= 1.0

	func _ranger() -> void:
		var c := size.x * 0.62
		_embleme.size = Vector2(c, c)
		_embleme.position = (size - _embleme.size) / 2.0

	func _process(_delta: float) -> void:
		queue_redraw()
		# Le sceau qui tombe porte l'emblème : même échelle, même tremblement.
		var echelle := _echelle()
		_embleme.pivot_offset = _embleme.size / 2.0
		_embleme.scale = Vector2(echelle, echelle)
		_embleme.position = (size - _embleme.size) / 2.0 + Vector2(tremblement * 2.5, 0)
		if _sceau != "":
			_embleme.modulate.a = clampf(chute * 1.5, 0.0, 1.0)

	func _echelle() -> float:
		return 1.0 if _sceau == "" else lerpf(2.3, 1.0, chute)

	func _draw() -> void:
		var centre := size / 2.0 + Vector2(tremblement * 2.5, 0)
		var r := size.x / 2.0 - 1.0
		# Le creux gravé, toujours là.
		draw_circle(centre, r, Color(Affichage.HUD_CREUX, 0.9))
		draw_arc(centre, r, 0, TAU, 40, Color(Affichage.HUD_METAL, 0.9), 1.0, true)
		if _sceau == "":
			draw_arc(centre, r - 2.5, 0, TAU, 40, Color(_couleur, 0.5), 1.0, true)
			return
		# Le sceau de cire : il tombe de haut (grand et pâle), s'écrase à sa taille.
		var a := clampf(chute * 1.6, 0.0, 1.0)
		var rs := (r - 1.5) * _echelle()
		var cire := Affichage.HUD_OR_SOMBRE if _sceau == AnnoncesDuRegne.SCEAU_TENU else Affichage.ETAT_DANGER.darkened(0.45)
		var bord := Affichage.HUD_OR if _sceau == AnnoncesDuRegne.SCEAU_TENU else Affichage.ETAT_DANGER
		# Le bord festonné de la cire : douze petites bosses.
		for k in 12:
			var angle := TAU * k / 12.0
			draw_circle(centre + Vector2.from_angle(angle) * rs * 0.9, rs * 0.16, Color(cire, a))
		draw_circle(centre, rs * 0.9, Color(cire, a))
		draw_arc(centre, rs * 0.72, 0, TAU, 40, Color(bord, 0.8 * a), 1.2, true)
		if _sceau == AnnoncesDuRegne.SCEAU_RATE and est_pose():
			# Brisé : une fente en zigzag à travers la cire.
			var fente := PackedVector2Array([centre + Vector2(-rs * 0.2, -rs * 0.95), centre + Vector2(rs * 0.08, -rs * 0.35),
					centre + Vector2(-rs * 0.12, rs * 0.1), centre + Vector2(rs * 0.15, rs * 0.55), centre + Vector2(-rs * 0.05, rs * 0.95)])
			draw_polyline(fente, Affichage.HUD_ENCRE_PROFONDE, 2.0, true)
		# L'onde du choc.
		if onde < 1.0:
			draw_arc(centre, r * lerpf(0.9, 1.7, onde), 0, TAU, 48, Color(bord, 0.7 * (1.0 - onde)), 2.0, true)
