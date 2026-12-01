class_name MiniCarte
extends Control
## La mini-carte (nuit 3), en bas à gauche : toute la carte en petit, dessinée par le code à partir
## de la grille (sol, fleuve, rochers, et chaque bâtiment dans la couleur de sa catégorie), avec
## le cadre de ce que montre la caméra. Un clic (ou un glissé) dessus déplace la caméra.
## À côté, deux boutons ronds : recentrer, et l'œil des besoins (audit PC : plus de « + » « − », la molette zoome).
##
## Elle ne décide rien : elle lit la ville et pousse la caméra.

signal camera_deplacee
## Le bouton œil : montrer ou cacher la vue des besoins des maisons.
signal vue_demandee
signal survol_commence(texte: String, rect: Rect2)
signal survol_fini

const LARGEUR: float = 122.0
const HAUTEUR: float = 64.0
## Quatre boutons empilés sur la hauteur exacte du cadre (ils ne le dépassent plus).
const COTE_BOUTON: float = 15.0
const ECART: float = 3.0
## Définition de l'image de la carte (pixels), refaite seulement quand la ville change.
const RESOLUTION := Vector2i(176, 92)

const COULEUR_SOL := Color("3c4743")
const COULEUR_EAU := Color("5f8e8a")
const COULEUR_ROCHER := Color("6d7270")
const COULEUR_VIDE := Color(0, 0, 0, 0)

var _ville: Ville
var _commandes: CommandesDeCamera
var _cadre: Panel
var _texture: ImageTexture
var _image: Image
var _boutons: Array[Bouton] = []
var _glisse := false
## La légende de la vue des besoins (visible tant que la vue est montrée).
var _legende: Panel
## Session « jouable » (J2.3) : le joueur choisit un service à montrer ("" : aucun).
signal service_choisi(service: String)
var _boutons_des_services: Dictionary = {}
## Pour chaque pixel de l'image, l'indice de sa case (-1 : hors de la carte). Calculé une fois :
## refaire l'image ne coûte plus qu'une couleur par case et une copie par pixel.
var _case_du_pixel := PackedInt32Array()


func _init(ville: Ville) -> void:
	_ville = ville
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_cadre = Panel.new()
	_cadre.add_theme_stylebox_override("panel", ThemeHud.panneau(true))
	_cadre.mouse_filter = Control.MOUSE_FILTER_STOP
	# Lissée : sans cela, les bords du losange de la carte font des escaliers.
	_cadre.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_cadre.gui_input.connect(_au_clic)
	_cadre.draw.connect(_dessiner_la_carte)
	add_child(_cadre)
	_image = Image.create(RESOLUTION.x, RESOLUTION.y, false, Image.FORMAT_RGBA8)
	_texture = ImageTexture.create_from_image(_image)

	# Audit PC (2026-12-01) : plus de boutons « + » et « − » (utiles au doigt ; la molette et les touches + − zooment).
	var reglages := [["centrer", "Recentrer sur la ville", _recentrer],
			["vues", VueDesBesoins.LEGENDE, func() -> void: vue_demandee.emit()]]
	for r in reglages:
		var icone: Variant = ThemeHud.icone(r[0]) if r[0] in ["centrer", "vues"] else r[0]
		var bouton := Bouton.new("", r[2]).en_rond(icone)
		var texte: String = r[1]
		bouton.mouse_entered.connect(func() -> void: survol_commence.emit(texte, bouton.get_global_rect()))
		bouton.mouse_exited.connect(func() -> void: survol_fini.emit())
		bouton.pressed.connect(func() -> void: survol_fini.emit())
		_boutons.append(bouton)
		add_child(bouton)


## Allume le bouton œil quand la vue des besoins est montrée, et affiche sa légende.
func marquer_la_vue(montree: bool) -> void:
	_boutons[_boutons.size() - 1].marquer_choisi(montree)
	if _legende == null:
		_legende = _fabriquer_la_legende()
		add_child(_legende)
	_legende.visible = montree
	_placer_la_legende()


func legende_visible() -> bool:
	return _legende != null and _legende.visible


## Trois lignes : une pastille de la couleur de la vue, et ce qu'elle veut dire.
func _fabriquer_la_legende() -> Panel:
	var panneau := Panel.new()
	panneau.name = "LegendeDesBesoins"
	panneau.add_theme_stylebox_override("panel", ThemeHud.panneau(false))
	panneau.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var boite := VBoxContainer.new()
	boite.add_theme_constant_override("separation", 1)
	boite.position = Vector2(5, 3)
	boite.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panneau.add_child(boite)
	for ligne: Array in VueDesBesoins.LIGNES_DE_LA_LEGENDE:
		var rangee := HBoxContainer.new()
		rangee.add_theme_constant_override("separation", 4)
		rangee.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var pastille := Control.new()
		pastille.custom_minimum_size = Vector2(7, 11)
		pastille.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var couleur := VueDesBesoins.couleur(ligne[0])
		pastille.draw.connect(func() -> void:
			pastille.draw_circle(Vector2(3.5, 6.0), 3.4, Affichage.HUD_CREUX)
			pastille.draw_circle(Vector2(3.5, 6.0), 2.6, couleur))
		rangee.add_child(pastille)
		var mots := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE)
		mots.text = ligne[1]
		rangee.add_child(mots)
		boite.add_child(rangee)
	# Session « jouable » (J2.3) : un service à montrer sur la carte (touche V : le suivant).
	var titre := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
	titre.text = "Voir un service (V) :"
	boite.add_child(titre)
	var grille := GridContainer.new()
	grille.columns = 2
	grille.add_theme_constant_override("h_separation", 2)
	grille.add_theme_constant_override("v_separation", 2)
	# Les services dans l'ordre de leurs noms (le comptage des services, lui, reste dans sim/ : audit A1).
	for service: String in DonneesServices.NOM_DU_SERVICE:
		var nom := String(DonneesServices.NOM_DU_SERVICE[service])
		var s: String = service
		var bouton := Bouton.new(nom.capitalize(), func() -> void:
			service_choisi.emit("" if _service_marque == s else s)).serre()
		bouton.add_theme_font_size_override("font_size", Affichage.TEXTE_HUD_MIN)
		# Un bouton coupe son texte (clip_text) : sans largeur minimale, il resterait vide.
		bouton.custom_minimum_size = Vector2(74, 14)
		bouton.name = "Service_" + service
		_boutons_des_services[service] = bouton
		grille.add_child(bouton)
	boite.add_child(grille)
	return panneau


var _service_marque: String = ""


## Allume le bouton du service montré.
func marquer_le_service(service: String) -> void:
	_service_marque = service
	for s in _boutons_des_services:
		(_boutons_des_services[s] as Bouton).marquer_choisi(s == service)


## Au-dessus de la mini-carte.
func _placer_la_legende() -> void:
	if _legende == null:
		return
	# La taille se mesure une fois les lignes dans l'arbre (sinon elle vaut zéro).
	var boite := _legende.get_child(0) as VBoxContainer
	_legende.size = boite.get_combined_minimum_size() + Vector2(10, 6)
	# Session « jouable » : au-dessus de la mini-carte (à côté, elle passait sous la barre du bas en 1280 × 720 une fois
	# les boutons des services ajoutés).
	_legende.position = Vector2(ECART, size.y - HAUTEUR - ECART - _legende.size.y - ECART)


func brancher(commandes: CommandesDeCamera) -> void:
	_commandes = commandes


## En bas à gauche de l'écran.
func placer(ecran: Vector2) -> void:
	position = Vector2.ZERO
	size = ecran
	_cadre.position = Vector2(ECART, ecran.y - HAUTEUR - ECART)
	_cadre.size = Vector2(LARGEUR, HAUTEUR)
	var x := ECART + LARGEUR + ECART
	var y := ecran.y - HAUTEUR - ECART
	var pas := (HAUTEUR - COTE_BOUTON) / maxf(1.0, _boutons.size() - 1.0)
	for b in _boutons:
		b.deplacer(x, y, COTE_BOUTON, COTE_BOUTON)
		y += pas
	_cadre.queue_redraw()
	_placer_la_legende()


func zones_occupees() -> Array[Rect2]:
	var zones: Array[Rect2] = [_cadre.get_global_rect()]
	for b in _boutons:
		zones.append(b.get_global_rect())
	return zones


## La partie du cadre où l'on dessine la carte (le monde entier y tient, sans déformation).
func _rect_de_la_carte() -> Rect2:
	var dedans := Rect2(Vector2(4, 4), _cadre.size - Vector2(8, 8))
	if _commandes == null:
		return dedans
	var monde := _commandes.taille_du_monde()
	var echelle := minf(dedans.size.x / monde.x, dedans.size.y / monde.y)
	var taille := monde * echelle
	return Rect2(dedans.position + (dedans.size - taille) / 2.0, taille)


## Passe d'un point du monde à un point de la mini-carte (dans le cadre), et l'inverse.
static func monde_vers_mini(point: Vector2, monde: Vector2, rect: Rect2) -> Vector2:
	return rect.position + point / monde * rect.size


static func mini_vers_monde(point: Vector2, monde: Vector2, rect: Rect2) -> Vector2:
	return (point - rect.position) / rect.size * monde


## Étape 2 : la carte de lumière du dessin (donnée par la scène) : sur la mini-carte aussi, une maison
## froide est bleue et un terrain nu sombre ; les quartiers servis gardent leur or. Null : sans effet.
var lumiere: CarteDeLumiere = null
## Session « jouable » : les quartiers (ReglesQuartiers.bilan, donnés par la scène) ; les illuminés sont cernés d'or.
var quartiers: Array[Dictionary] = []
## Une maison froide vire à ce bleu ; une éteinte (terrain nu, sans âme) s'assombrit.
const BLEU_D_UNE_MAISON_FROIDE := Color(0.42, 0.53, 0.66)


## La couleur d'une case sur la mini-carte : sa catégorie si elle est bâtie, sinon son terrain.
## `etat` : l'état de lumière de l'habitation (CarteDeLumiere), "" si on ne le connaît pas.
static func couleur_de_la_case(c: Case, etat: String = "") -> Color:
	if c.batiment != Case.AUCUN_BATIMENT:
		if c.en_feu:
			return Affichage.COULEUR_FLAMME_D_AME
		if c.maison != null:
			# Plus la maison est haute en rang, plus son or est vif : on voit les quartiers riches.
			var rang := ReglesMaisons.rang_de(c.maison.niveau)
			var part := clampf(float(rang) / float(maxi(1, DonneesMaisons.NIVEAUX_MAISON.size() - 1)), 0.0, 1.0)
			var or_du_rang := Affichage.COULEUR_DE_CATEGORIE["habitation"].darkened(0.45).lerp(Affichage.HUD_OR.lightened(0.2), part)
			match etat:
				CarteDeLumiere.FROIDE:
					return or_du_rang.lerp(BLEU_D_UNE_MAISON_FROIDE, 0.75)
				CarteDeLumiere.ETEINTE:
					return or_du_rang.darkened(0.55)
			return or_du_rang
		var categorie: String = DonneesBatiments.BATIMENTS[c.batiment]["categorie"]
		var couleur: Color = Affichage.COULEUR_DE_CATEGORIE.get(categorie, Affichage.HUD_OS)
		return couleur.darkened(0.25) if c.batiment == DonneesBatiments.BATIMENT_ROUTE else couleur
	match c.terrain:
		DonneesCarte.TERRAIN_EAU:
			return COULEUR_EAU
		Affichage.TERRAIN_ROCHER:
			return COULEUR_ROCHER
	return COULEUR_SOL


## Refait l'image de la carte (après une construction, un mois qui passe…).
func rafraichir() -> void:
	if _commandes == null:
		return
	var monde := _commandes.taille_du_monde()
	var largeur := _ville.carte.largeur
	if _case_du_pixel.is_empty():
		_case_du_pixel.resize(RESOLUTION.x * RESOLUTION.y)
		for py in RESOLUTION.y:
			for px in RESOLUTION.x:
				var point := Vector2((px + 0.5) / RESOLUTION.x * monde.x, (py + 0.5) / RESOLUTION.y * monde.y)
				var case_ := Affichage.case_sous(point)
				_case_du_pixel[py * RESOLUTION.x + px] = case_.y * largeur + case_.x \
						if ReglesCarte.est_dans_la_carte(_ville.carte, case_.x, case_.y) else -1
	var couleurs: Array[Color] = []
	for i in _ville.carte.cases.size():
		var etat := "" if lumiere == null else lumiere.etat(Vector2i(i % largeur, i / largeur))
		var couleur := couleur_de_la_case(_ville.carte.cases[i], etat)
		# Nouvelles terres (REGLES.md, 23) : une terre pas encore achetée est sous la brume, ici aussi.
		if ReglesTerres.est_scellee(_ville, i % largeur, i / largeur):
			couleur = couleur.darkened(0.6)
		couleurs.append(couleur)
	for i in _case_du_pixel.size():
		var k := _case_du_pixel[i]
		_image.set_pixel(i % RESOLUTION.x, i / RESOLUTION.x, COULEUR_VIDE if k < 0 else couleurs[k])
	_texture.update(_image)
	_cadre.queue_redraw()


## Le cadre de la caméra a bougé : on redessine (sans refaire l'image).
func suivre_la_camera() -> void:
	_cadre.queue_redraw()


func _dessiner_la_carte() -> void:
	if _commandes == null:
		return
	var rect := _rect_de_la_carte()
	_cadre.draw_texture_rect(_texture, rect, false)
	var monde := _commandes.taille_du_monde()
	for q: Dictionary in quartiers:
		if not q["illumine"]:
			continue
		var p: Vector2i = q["quartier"]
		var cote := DonneesQuartiers.COTE
		var coins := PackedVector2Array()
		for coin: Vector2 in [Affichage.losange(p.x * cote, p.y * cote)[0], Affichage.losange(p.x * cote + cote - 1, p.y * cote)[1],
				Affichage.losange(p.x * cote + cote - 1, p.y * cote + cote - 1)[2], Affichage.losange(p.x * cote, p.y * cote + cote - 1)[3]]:
			coins.append(monde_vers_mini(coin, monde, rect))
		coins.append(coins[0])
		_cadre.draw_polyline(coins, Affichage.HUD_OR, 1.0, true)
	var vue := _commandes.vue_du_monde()
	var a := monde_vers_mini(vue.position, monde, rect)
	var b := monde_vers_mini(vue.end, monde, rect)
	var cadre := Rect2(a, b - a).intersection(rect.grow(1.0))
	_cadre.draw_rect(cadre, Color(0, 0, 0, 0.5), false, 2.0)
	_cadre.draw_rect(cadre, Affichage.HUD_OS, false, 0.8)


func _au_clic(evenement: InputEvent) -> void:
	if evenement is InputEventMouseButton:
		var clic := evenement as InputEventMouseButton
		if clic.button_index != MOUSE_BUTTON_LEFT:
			return
		_glisse = clic.pressed
		if clic.pressed:
			_viser(clic.position)
	elif evenement is InputEventMouseMotion and _glisse:
		_viser((evenement as InputEventMouseMotion).position)


func _viser(point_dans_le_cadre: Vector2) -> void:
	if _commandes == null:
		return
	var rect := _rect_de_la_carte()
	var p := Vector2(clampf(point_dans_le_cadre.x, rect.position.x, rect.end.x), clampf(point_dans_le_cadre.y, rect.position.y, rect.end.y))
	_commandes.centrer_sur(mini_vers_monde(p, _commandes.taille_du_monde(), rect))
	_cadre.queue_redraw()
	camera_deplacee.emit()


func _recentrer() -> void:
	if _commandes == null:
		return
	_commandes.centrer_sur(centre_de_la_ville(_ville, _commandes.taille_du_monde()))
	_cadre.queue_redraw()
	camera_deplacee.emit()


## Le milieu des cases bâties (hors chemins), ou le milieu de la carte si rien n'est bâti.
static func centre_de_la_ville(ville: Ville, monde: Vector2) -> Vector2:
	var somme := Vector2.ZERO
	var n := 0
	for y in ville.carte.hauteur:
		for x in ville.carte.largeur:
			var c := ReglesCarte.lire_case(ville.carte, x, y)
			if c.batiment != Case.AUCUN_BATIMENT and c.batiment != DonneesBatiments.BATIMENT_ROUTE:
				somme += Affichage.centre_sol(x, y)
				n += 1
	return monde / 2.0 if n == 0 else somme / n


func _zoomer(vers_l_avant: bool) -> void:
	if _commandes == null:
		return
	_commandes.zoomer_au_milieu(vers_l_avant)
	_cadre.queue_redraw()
	camera_deplacee.emit()
