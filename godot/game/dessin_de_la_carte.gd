class_name DessinDeLaCarte
extends Node2D
## Dessine la carte avec les images, en vue isométrique (cases en losanges), et l'anime
## (traduction enrichie de src/game/DessinDeLaCarte.ts).
##
## Il ne décide rien : il regarde l'état de la ville et le recopie à l'écran.
##
## Le dessin est fait de calques, du bas vers le haut :
##   sol → eau (qui ondule) → contours du sol → bâtiments debout → eau des
##   débordements → effets (flammes, fumée, poussière…) → marques (sélection,
##   aperçu, imprévus).
##
## Le sol est dessiné par le code (STYLE.md §6) : depuis G1 « moins de cubes », un seul dessin
## pour toute la carte (game/shader_du_sol.gd), sans contour de case ; seul le bord de la carte
## garde un trait noir. Les bâtiments sont les gravures de 256 px, lissées.

var _ville: Ville
## Les cases dans l'ordre où les dessiner (du fond vers l'avant).
var _ordre: Array[Vector2i] = []
var _images: Dictionary = {}
## Les mêmes images, plus celles du décor, réunies dans une seule texture : tout le calque des
## bâtiments est alors dessiné en quelques appels (voir AtlasDesImages).
var _atlas := AtlasDesImages.new()
## Dans l'atlas, le nom d'une image de décor porte ce préfixe (pas de mélange avec un bâtiment).
const PREFIXE_DU_DECOR: String = "decor/"
## La sorte de sol de chaque case (voir _classe_du_sol), recalculée à chaque rafraîchissement.
var _classes: PackedStringArray = PackedStringArray()
## Le sol est « cuit » : dessiné une seule fois dans une texture (et refait seulement quand la
## carte change), puis simplement affiché. Dessiné à chaque image, il coûtait ~10 ms.
## Deux textures : celle du sol (sous l'eau animée) et celle des contours (au-dessus).
const FACTEUR_DE_LA_TEXTURE_DU_SOL: float = 4.0
var _vue_du_sol: SubViewport
## Le maillage du sol doit rester référencé : le dessin n'en garde que l'identifiant, et il serait libéré.
var _maillage_du_sol: ArrayMesh
var _maillage_des_steles: ArrayMesh
var _vue_des_contours: SubViewport
## Ce qui était dessiné la dernière fois : si rien n'a changé, on ne refait pas les textures.
var _classes_cuites: PackedStringArray = PackedStringArray()
var _cases_cuites: Array[Vector2i] = []
var _falaise: Node2D
## La terre, le sable des chemins et la terre retournée des parcelles (un seul polygone, G1).
var _terrain: Node2D
## Le masque du sol (un pixel par case : chemin, eau, terre retournée) tel qu'il a été cuit.
var _masque: Image
var _texture_du_masque: ImageTexture
var _bruit: ImageTexture
## Une texture blanche d'un pixel : sans texture, un polygone ne transmet pas ses UV au shader.
var _blanc: ImageTexture
var _sol: Node2D
var _eau: Node2D
var _contours: Node2D
var _lueurs: Node2D
var _brume: Sprite2D
## Nuit 3 : une seconde brume, haute, qui passe devant les bâtiments (violette, plus lente, en sens
## inverse) : la profondeur d'une nuit humide.
var _brume_haute: Sprite2D
## Les cases où se tient un bâtiment debout (elles ont une lueur au sol), recalculées avec les classes.
var _cases_a_lueur: Array[Vector2i] = []
## L'échelle du dessin de chacune de ces cases (la tache de terre du pied en dépend).
var _echelles_a_lueur: PackedFloat32Array = PackedFloat32Array()
var _echelles_cuites: PackedFloat32Array = PackedFloat32Array()
var _batiments: Node2D
## Nuit 3 : les lampes des bâtiments et du décor (lumière additive, qui vacille).
var _lampes: Node2D
var _attente_des_lampes: float = 0.0
## Nuit 3 : le décor posé autour des bâtiments (voir DecorDeLaVille).
var decor: Dictionary = {}
## Le décor et les jardins devant les maisons (pour leurs lumières).
var _decor_eclaire: Dictionary = {}
## G2 : traces des imprévus et halo des cases touchées, au sol sous les bâtiments.
var _traces: Node2D
var _ecume: Node2D
var effets: EffetsDeLaCarte
## Les âmes qui flânent sur les chemins (décor).
var ames: AmesErrantes
## Les âmes perdues qui remontent du fleuve (décor, G1).
var ames_du_fleuve: AmesDuFleuve
## G4 : la météo (décor), choisie par la scène au début de chaque mois.
var meteo: Meteo
## G4 : la barque du passeur sur le fleuve, et les âmes qui arrivent du ciel.
var passeur: Passeur
var arrivee_des_ames: ArriveeDesAmes
var _marques: Node2D
## Nuit 3 : les chiffres qui montent de la carte (coût d'une pose, « + rang »…).
var chiffres: ChiffresFlottants
## Nuit 3 : fumées et encens qui montent des bâtiments, et les vols de chauves-souris.
var fumees: Fumees
var chauves_souris: ChauvesSouris

## Une ferme est-elle inondée en ce moment ? (pour animer l'écume)
var _il_y_a_une_malediction := false
## Les jardins maudits par le Passeur (REGLES.md 11.2) et l'échelle de leur dessin.
var _cases_maudites: Array[Vector2i] = []
var _echelles_maudites := PackedFloat32Array()
## L'instant (secondes) où la malédiction en cours est tombée : pour l'animation de la frappe.
var _debut_de_la_malediction: float = -100.0
## La brume dépasse la carte de cette part de sa taille, de chaque côté.
const MARGE_DE_LA_BRUME: float = 0.6
## La « classe » d'une case hors de la carte.
const CLASSE_DEHORS: String = "dehors"
## Les cases touchées par un imprévu, à entourer pour attirer l'œil.
var _cases_a_montrer: Array[Vector2i] = []
## La case dont la fiche d'info est ouverte (ou (-1, -1)).
var case_choisie := Vector2i(-1, -1)
## L'aperçu de construction : la case visée (ou (-1, -1)) et sa couleur.
var case_visee := Vector2i(-1, -1)
var couleur_apercu := Affichage.COULEUR_APERCU_POSSIBLE
## La case survolée sans rien en main : si c'est un service, on montre sa zone (ou (-1, -1)).
var survol := Vector2i(-1, -1):
	set(valeur):
		if valeur != survol:
			survol = valeur
			# Le bâtiment survolé se soulève un peu et s'éclaire : il faut le redessiner.
			if _batiments != null:
				_batiments.queue_redraw()
## Le bâtiment en main (pour montrer son image et sa zone sous le curseur), ou "".
var outil_apercu: String = ""
## Aperçu d'une pose en série : les cases qu'on peut poser, et celles qu'on ne peut pas.
var serie_posable: Array[Vector2i] = []
var serie_refusee: Array[Vector2i] = []
## Nuit 3 : la vue des besoins (une pastille de couleur au-dessus de chaque maison).
var vue_des_besoins := false
## Nuit 3 : les services tout juste posés montrent leur zone une seconde ({ case: (id, naissance) }).
var _zones_recentes: Dictionary = {}
const DUREE_DE_LA_ZONE_RECENTE: float = 1.4
var _etats_des_maisons: Dictionary = {}


## Des formes de couleur rassemblées pour être dessinées d'un seul coup (un maillage).
## Dessiner mille cases une à une coûtait plus de 10 ms par image ; en lot, c'est un seul appel.
class Lot:
	var sommets := PackedVector2Array()
	var couleurs := PackedColorArray()

	## Un polygone convexe, découpé en éventail à partir de son premier point.
	func polygone(points: PackedVector2Array, couleur: Color) -> void:
		for i in range(1, points.size() - 1):
			sommets.append(points[0])
			sommets.append(points[i])
			sommets.append(points[i + 1])
			for k in 3:
				couleurs.append(couleur)

	func ajouter(autre: Lot) -> void:
		sommets.append_array(autre.sommets)
		couleurs.append_array(autre.couleurs)

	func maillage() -> ArrayMesh:
		var maillage := ArrayMesh.new()
		if sommets.is_empty():
			return maillage
		var tableaux := []
		tableaux.resize(Mesh.ARRAY_MAX)
		tableaux[Mesh.ARRAY_VERTEX] = sommets
		tableaux[Mesh.ARRAY_COLOR] = couleurs
		maillage.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, tableaux)
		return maillage


## Des petits traits de couleurs différentes, de même épaisseur, dessinés en un seul appel.
class Traits:
	var points := PackedVector2Array()
	var couleurs := PackedColorArray()

	func ajouter(depart: Vector2, arrivee: Vector2, couleur: Color) -> void:
		points.append(depart)
		points.append(arrivee)
		couleurs.append(couleur)

	func dessiner(calque: CanvasItem, epaisseur: float) -> void:
		if not points.is_empty():
			calque.draw_multiline_colors(points, couleurs, epaisseur)


## Une image debout prête à être dessinée (un élément de décor ou un jardin) : sa place dans
## l'atlas, son rectangle dans le monde et l'ovale de son ombre au sol.
class Pose:
	var region: Rect2
	var rect: Rect2
	var ombre: Rect2

	func dessiner(calque: CanvasItem, texture: Texture2D, disque: Rect2) -> void:
		calque.draw_texture_rect_region(texture, ombre, disque, COULEUR_DE_L_OMBRE_D_UN_DECOR)
		calque.draw_texture_rect_region(texture, rect, region)


## Tout ce qu'il faut pour dessiner une case du calque des bâtiments, calculé une fois quand la
## ville change (voir _preparer_les_fiches).
class Fiche:
	var case_: Vector2i
	var decor: Pose
	var a_un_batiment := false
	var a_une_image := false
	var region: Rect2
	var rect: Rect2
	var ombre: Rect2
	## La teinte au repos : le reflet de la lampe, ou le gris d'un bâtiment à l'arrêt.
	var teinte := Color.WHITE
	var en_feu := false
	var est_un_jardin := false
	var jardin: Pose
	## Sans image : un bloc de couleur avec une lettre.
	var couleur_du_bloc := Color.GRAY
	var lettre: String = "?"


## Les fiches des cases à dessiner, du fond de la carte vers l'avant.
var _fiches: Array[Fiche] = []


func _init(ville: Ville) -> void:
	_ville = ville
	_ordre = Affichage.ordre_de_dessin(ville.carte.largeur, ville.carte.hauteur)
	_calculer_les_classes()
	_masque = MasqueDuSol.fabriquer(ville.carte)
	_texture_du_masque = MasqueDuSol.texture(_masque)
	_bruit = MasqueDuSol.bruit(128, 7)
	var pixel := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	pixel.fill(Color.WHITE)
	_blanc = ImageTexture.create_from_image(pixel)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Seuls les bâtiments ont des images : le sol est dessiné par le code.
	for nom in Affichage.IMAGES_DE_BATIMENTS + Affichage.noms_des_variantes():
		var texture := Affichage.image(nom)
		if texture != null:
			_images[nom] = texture
			_atlas.ajouter(nom, texture)
	for nom: String in DecorDeLaVille.ELEMENTS:
		_atlas.ajouter(PREFIXE_DU_DECOR + nom, DecorDeLaVille.image(nom))
	_atlas.construire()

	# Des rochers flottent dans le vide, derrière tout le reste.
	add_child(RochersFlottants.new(Affichage.taille_du_monde(ville.carte.largeur, ville.carte.hauteur)))
	_vue_du_sol = _creer_une_vue_cuite()
	_falaise = _calque(_dessiner_la_falaise, _vue_du_sol)
	_terrain = _calque(_dessiner_le_terrain, _vue_du_sol)
	_terrain.material = ShaderDuSol.materiau(_texture_du_masque, _bruit, ville.carte.largeur, ville.carte.hauteur)
	_sol = _calque(_dessiner_le_sol, _vue_du_sol)
	# G4 : le fleuve tombe en cascade dans le vide là où il touche un bord du bas.
	add_child(Cascade.new(ville.carte))
	_eau = _calque(_dessiner_l_eau)
	_eau.material = ShaderDuSol.materiau_du_fleuve(_texture_du_masque, _bruit, ville.carte.largeur, ville.carte.hauteur)
	# De temps en temps, une âme perdue remonte du fleuve.
	ames_du_fleuve = AmesDuFleuve.new(ville)
	add_child(ames_du_fleuve)
	passeur = Passeur.new(ville.carte)
	add_child(passeur)
	_vue_des_contours = _creer_une_vue_cuite()
	_contours = _calque(_dessiner_les_contours, _vue_des_contours)
	# La brume dérive sur le sol, et chaque bâtiment éclaire la terre autour de lui.
	_brume = _creer_la_brume()
	add_child(_brume)
	_lueurs = _calque(_dessiner_les_lueurs)
	_lueurs.material = Affichage.materiau_additif()
	# Les traces des imprévus (brûlure, gravats, terre mouillée) et le halo des cases touchées :
	# au sol, sous les bâtiments.
	_traces = _calque(_dessiner_les_traces)
	# Les âmes errantes flottent au ras des chemins : dessinées avant les bâtiments, elles sont
	# cachées par ceux qui se tiennent devant elles.
	ames = AmesErrantes.new(ville)
	add_child(ames)
	decor = DecorDeLaVille.calculer(ville.carte)
	_preparer_les_fiches()
	_decor_eclaire = _decor_et_jardins()
	_batiments = _calque(_dessiner_les_batiments)
	# Les sprites sont lissés ; ni le sol, ni les particules, ni les textes ne changent.
	_batiments.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_lampes = _calque(_dessiner_les_lampes)
	_lampes.material = Affichage.materiau_additif()
	_lampes.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fumees = Fumees.new(ville)
	add_child(fumees)
	fumees.rafraichir()
	_ecume = _calque(_dessiner_la_malediction)

	effets = EffetsDeLaCarte.new(ville)
	add_child(effets)

	_brume_haute = _creer_la_brume(0.007, Color(0.55, 0.5, 0.85, 0.0), Color(0.62, 0.58, 0.9, 0.11), 41)
	add_child(_brume_haute)
	add_child(_creer_les_lucioles())

	meteo = Meteo.new(Affichage.taille_du_monde(ville.carte.largeur, ville.carte.hauteur))
	add_child(meteo)
	chauves_souris = ChauvesSouris.new(Affichage.taille_du_monde(ville.carte.largeur, ville.carte.hauteur))
	add_child(chauves_souris)
	arrivee_des_ames = ArriveeDesAmes.new(ville)
	add_child(arrivee_des_ames)

	_marques = _calque(_dessiner_les_marques)
	_marques.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	chiffres = ChiffresFlottants.new()
	add_child(chiffres)


## Les vues cuites s'agrandissent d'un facteur : on le règle une fois dans l'arbre (le moteur
## ne connaît le canevas d'une vue qu'à ce moment-là).
func _ready() -> void:
	for vue in [_vue_du_sol, _vue_des_contours]:
		(vue as SubViewport).canvas_transform = Transform2D.IDENTITY.scaled(Vector2.ONE * FACTEUR_DE_LA_TEXTURE_DU_SOL)


func _calque(dessiner: Callable, parent: Node = null) -> Node2D:
	var calque := Node2D.new()
	calque.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	calque.draw.connect(dessiner.bind(calque))
	(parent if parent != null else self).add_child(calque)
	return calque


## Une vue hors écran qui dessine une fois ses calques dans une texture, et l'image qui
## l'affiche à la taille du monde. On y range ensuite les calques à « cuire ».
func _creer_une_vue_cuite() -> SubViewport:
	var monde := Affichage.taille_du_monde(_ville.carte.largeur, _ville.carte.hauteur)
	var vue := SubViewport.new()
	vue.size = Vector2i(ceili(monde.x * FACTEUR_DE_LA_TEXTURE_DU_SOL), ceili(monde.y * FACTEUR_DE_LA_TEXTURE_DU_SOL))
	vue.transparent_bg = true
	vue.disable_3d = true
	vue.render_target_update_mode = SubViewport.UPDATE_ONCE
	add_child(vue)
	var image := Sprite2D.new()
	image.texture = vue.get_texture()
	image.centered = false
	image.scale = Vector2.ONE / FACTEUR_DE_LA_TEXTURE_DU_SOL
	image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	add_child(image)
	return vue


## Refait les textures du sol si la carte a changé depuis la dernière fois.
func _recuire_si_besoin() -> void:
	# Le masque change aussi quand un abri de brume devient une tombe-maison (la terre
	# retournée disparaît), sans que la sorte de sol de la case change.
	var masque := MasqueDuSol.fabriquer(_ville.carte)
	var masque_change := masque.get_data() != _masque.get_data()
	if _classes == _classes_cuites and _cases_a_lueur == _cases_cuites and _echelles_a_lueur == _echelles_cuites \
			and not masque_change:
		return
	_classes_cuites = _classes.duplicate()
	_cases_cuites = _cases_a_lueur.duplicate()
	_echelles_cuites = _echelles_a_lueur.duplicate()
	if masque_change:
		_masque = masque
		_texture_du_masque.update(masque)
	for calque in [_falaise, _terrain, _sol, _contours]:
		(calque as Node2D).queue_redraw()
	for vue in [_vue_du_sol, _vue_des_contours]:
		(vue as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE


## G4 : la force des lueurs turquoise sous les bâtiments (1 en brume claire, plus dans le sombre).
## Les lueurs sont dessinées à leur force maximale, puis atténuées par l'opacité du calque.
var force_des_lueurs: float = 1.0
const FORCE_MAXIMALE_DES_LUEURS: float = 1.6


## G4 : la lumière de l'année (voir LumiereDuRoyaume) ; `mois` est le mois de l'année en continu.
## Elle teinte toute la carte (l'interface, dans un autre calque, n'est pas touchée).
func appliquer_la_lumiere(mois: float) -> void:
	modulate = LumiereDuRoyaume.teinte(mois)
	force_des_lueurs = LumiereDuRoyaume.force_des_lueurs(mois)


## Largeur du dessin, dans le monde.
func largeur() -> float:
	return Affichage.taille_du_monde(_ville.carte.largeur, _ville.carte.hauteur).x


## Hauteur du dessin, dans le monde.
func hauteur() -> float:
	return Affichage.taille_du_monde(_ville.carte.largeur, _ville.carte.hauteur).y


## Une flaque de lumière turquoise sous chaque bâtiment. Elle est dessinée une fois ; c'est
## tout le calque qui « respire » (son opacité), sans redessiner à chaque image.
func _dessiner_les_lueurs(calque: Node2D) -> void:
	var texture := Affichage.disque_flou(64)
	for p in _cases_a_lueur:
		# Nuit 3 : la flaque de lumière prend la couleur de la catégorie (ambre des vivres, turquoise
		# de l'oubli, violet du souvenir, braise des gardiens, or pâle des maisons) et déborde sur le sol.
		var couleur := couleur_de_la_lampe(ReglesCarte.lire_case(_ville.carte, p.x, p.y))
		var centre := Affichage.centre_sol(p.x, p.y)
		var rayon := Vector2(Affichage.TAILLE_CASE, Affichage.HAUTEUR_CASE) * 1.25
		calque.draw_texture_rect(texture, Rect2(centre - rayon, rayon * 2.0), false, Color(couleur, 0.26 * FORCE_MAXIMALE_DES_LUEURS))
	for p in _decor_eclaire:
		var element: Dictionary = _decor_eclaire[p]
		var lumiere: Color = DecorDeLaVille.ELEMENTS[element["nom"]]["lumiere"]
		if lumiere.a <= 0.0:
			continue
		# La flaque au sol, sous la flamme (une lanterne pend sur le côté de son poteau).
		var flamme := DecorDeLaVille.flamme(p, element)
		var pied := Vector2(flamme.x, DecorDeLaVille.pied(p, element).y)
		var rayon := Vector2(Affichage.TAILLE_CASE, Affichage.HAUTEUR_CASE) * 0.75
		calque.draw_texture_rect(texture, Rect2(pied - rayon, rayon * 2.0), false, Color(lumiere, 0.32 * FORCE_MAXIMALE_DES_LUEURS))


## Le décor autour des bâtiments, plus les jardins devant les maisons modestes (cases différentes).
func _decor_et_jardins() -> Dictionary:
	var tout := decor.duplicate()
	var cases := _ville.carte.cases
	var largeur := _ville.carte.largeur
	for y in _ville.carte.hauteur:
		for x in largeur:
			var c := cases[y * largeur + x]
			# Seule une maison peut avoir un jardin : inutile de demander pour les autres cases.
			if c.maison == null:
				continue
			var jardin := DecorDeLaVille.jardin_devant(c, Vector2i(x, y))
			if not jardin.is_empty():
				tout[Vector2i(x, y)] = jardin
	return tout


## La couleur de la lampe d'un bâtiment : celle de sa catégorie (palette v2).
static func couleur_de_la_lampe(c: Case) -> Color:
	var categorie := DecorDeLaVille.categorie_de_la_case(c)
	return Affichage.COULEUR_DE_CATEGORIE.get(categorie, Affichage.COULEUR_DE_CATEGORIE["habitation"])


## Les lampes, par-dessus les bâtiments : une lueur aux fenêtres de chaque bâtiment et la flamme
## des lanternes, urnes et bougies du décor. Chacune vacille à son rythme (graine = sa case).
func _dessiner_les_lampes(calque: Node2D) -> void:
	var texture := Affichage.disque_flou(32)
	var temps := Time.get_ticks_msec() / 1000.0
	var force := force_des_lueurs / FORCE_MAXIMALE_DES_LUEURS
	for i in _cases_a_lueur.size():
		var p := _cases_a_lueur[i]
		var c := ReglesCarte.lire_case(_ville.carte, p.x, p.y)
		if c.est_a_l_arret() or c.en_feu:
			continue
		var graine := float(absi(hash(p)) % 1000)
		var vacille := 0.8 + 0.12 * sin(temps * (1.7 + graine * 0.001) + graine) + 0.08 * sin(temps * 5.3 + graine * 1.7)
		var rect := Affichage.rect_debout(p.x, p.y, _echelles_a_lueur[i])
		var ou := Vector2(rect.get_center().x, rect.end.y - rect.size.y * 0.3)
		var rayon := rect.size.x * 0.38
		calque.draw_texture_rect(texture, Rect2(ou - Vector2(rayon, rayon), Vector2(rayon, rayon) * 2.0), false,
				Color(couleur_de_la_lampe(c), 0.31 * vacille * (0.6 + 0.4 * force)))
	for p in _decor_eclaire:
		var element: Dictionary = _decor_eclaire[p]
		var definition: Dictionary = DecorDeLaVille.ELEMENTS[element["nom"]]
		var lumiere: Color = definition["lumiere"]
		if lumiere.a <= 0.0:
			continue
		var graine := float(absi(hash(p)) % 1000)
		var vacille := 0.75 + 0.15 * sin(temps * 2.3 + graine) + 0.1 * sin(temps * 7.1 + graine * 2.3)
		var r := DecorDeLaVille.rect(p, element)
		var ou := DecorDeLaVille.flamme(p, element)
		var rayon := r.size.y * 0.32
		calque.draw_texture_rect(texture, Rect2(ou - Vector2(rayon, rayon), Vector2(rayon, rayon) * 2.0), false,
				Color(lumiere, 0.75 * vacille))


## Un voile de brume tiré d'un bruit lisse, répété sur toute la carte ; il dérive lentement.
func _creer_la_brume(frequence: float = 0.012, debut: Color = Color(0.55, 0.85, 0.8, 0.0), fin: Color = Color(0.7, 0.95, 0.9, 0.16), graine: int = 0) -> Sprite2D:
	var bruit := FastNoiseLite.new()
	bruit.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH
	bruit.frequency = frequence
	bruit.seed = graine
	bruit.fractal_octaves = 3
	var rampe := Gradient.new()
	rampe.set_color(0, debut)
	rampe.set_color(1, fin)
	rampe.set_offset(0, 0.42)
	var texture := NoiseTexture2D.new()
	texture.noise = bruit
	texture.color_ramp = rampe
	texture.seamless = true
	texture.width = 512
	texture.height = 512
	var voile := Sprite2D.new()
	voile.texture = texture
	voile.centered = false
	voile.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	voile.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	voile.region_enabled = true
	# La brume déborde largement de la carte : en dézoomant à fond, on voit le vide autour, et un
	# rectangle de brume aux bords nets y serait bien visible.
	var monde := Affichage.taille_du_monde(_ville.carte.largeur, _ville.carte.hauteur)
	voile.position = -monde * MARGE_DE_LA_BRUME
	voile.region_rect = Rect2(Vector2.ZERO, monde * (1.0 + 2.0 * MARGE_DE_LA_BRUME))
	return voile


## Des lucioles : de petites lueurs turquoise (les âmes) qui montent lentement au-dessus de la carte.
func _creer_les_lucioles() -> CPUParticles2D:
	var monde := Affichage.taille_du_monde(_ville.carte.largeur, _ville.carte.hauteur)
	var e := CPUParticles2D.new()
	e.position = monde / 2.0
	e.local_coords = true
	e.amount = 48
	e.lifetime = 9.0
	e.preprocess = 9.0
	e.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	e.emission_rect_extents = monde * 0.45
	e.direction = Vector2(0, -1)
	e.spread = 60.0
	e.gravity = Vector2(0, -1.5)
	e.initial_velocity_min = 1.5
	e.initial_velocity_max = 5.0
	e.scale_amount_min = 0.12
	e.scale_amount_max = 0.3
	e.texture = Affichage.disque_flou(16)
	e.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	e.material = Affichage.materiau_additif()
	var rampe := Gradient.new()
	rampe.set_color(0, Color(0.4, 1.0, 0.9, 0.0))
	rampe.set_color(1, Color(0.4, 1.0, 0.9, 0.0))
	rampe.add_point(0.3, Color(0.45, 1.0, 0.92, 0.85))
	rampe.add_point(0.7, Color(0.45, 1.0, 0.92, 0.6))
	e.color_ramp = rampe
	return e


## Le losange du sol, à peine agrandi : sans cela, de fins traits du fond
## apparaissent entre deux cases voisines quand on zoome.
const RECOUVREMENT: float = 0.35
## Les coins d'une image carrée, posés sur les coins du losange (haut, droite,
## bas, gauche) : l'image du sol est ainsi « couchée » dans la case.
const UV_DU_LOSANGE := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]


## Plaque une image carrée sur le losange de la case (x, y).
func _image_au_sol(calque: Node2D, image: Texture2D, x: int, y: int, couleur: Color = Color.WHITE) -> void:
	calque.draw_colored_polygon(Affichage.losange_retreci(x, y, -RECOUVREMENT), couleur,
			PackedVector2Array(UV_DU_LOSANGE), image)


## Un losange plein et son contour (aperçu, sélection…).
func _losange(calque: Node2D, p: Vector2i, remplissage: Color, contour: Color, epaisseur: float, marge: float = 0.0) -> void:
	var points := Affichage.losange_retreci(p.x, p.y, marge)
	if remplissage.a > 0.0:
		calque.draw_colored_polygon(points, remplissage)
	points.append(points[0])
	calque.draw_polyline(points, contour, epaisseur)


## Redessine tout, d'après l'état actuel de la ville, et lance les animations
## de ce qui a changé (construction, montée de niveau, feu…).
func rafraichir() -> void:
	var etait_maudite := _il_y_a_une_malediction
	_calculer_les_classes()
	if _il_y_a_une_malediction and not etait_maudite:
		# La malédiction vient de tomber : le Passeur paraît sur le fleuve, la frappe commence.
		_debut_de_la_malediction = Time.get_ticks_msec() / 1000.0
		passeur.apparaitre()
	decor = DecorDeLaVille.calculer(_ville.carte)
	_decor_eclaire = _decor_et_jardins()
	_preparer_les_fiches()
	fumees.rafraichir()
	if vue_des_besoins:
		_etats_des_maisons = VueDesBesoins.etats(_ville)
	_recuire_si_besoin()
	effets.synchroniser()
	ames.rafraichir()
	ames_du_fleuve.rafraichir()
	arrivee_des_ames.rafraichir()
	# Le fleuve ne déborde plus, mais il se trouble tant que la malédiction dure.
	ames_du_fleuve.agite = _il_y_a_une_malediction
	(_eau.material as ShaderMaterial).set_shader_parameter("agitation", 1.0 if _il_y_a_une_malediction else 0.0)
	for calque in [_eau, _lueurs, _traces, _batiments, _ecume, _marques, _lampes]:
		(calque as Node2D).queue_redraw()


## Entoure ces cases jusqu'au prochain appel (les imprévus du mois).
func montrer_les_cases(cases: Array[Vector2i]) -> void:
	_cases_a_montrer = cases


## Seules les marques (sélection, aperçu) ont changé.
func rafraichir_les_marques() -> void:
	_marques.queue_redraw()


func _process(_delta: float) -> void:
	# Les lampes vacillent, chacune à son rythme : 20 fois par seconde suffit à l'œil (carte pleine :
	# près de mille lampes, les redessiner à chaque image coûtait ~2 ms).
	_attente_des_lampes -= _delta
	if _attente_des_lampes <= 0.0:
		_attente_des_lampes = 0.05
		_lampes.queue_redraw()
	# Les bâtiments en feu vacillent et ceux qui montent de niveau rebondissent :
	# il faut alors les redessiner à chaque image.
	if effets.a_des_batiments_animes():
		_batiments.queue_redraw()
	# La brume avance doucement ; les lueurs au sol respirent.
	# La brume épaissit quand la météo l'annonce (transition douce).
	var brume_voulue := 2.6 if meteo.sorte == "brume" else 1.0
	_brume.self_modulate.a = move_toward(_brume.self_modulate.a, brume_voulue, _delta * 0.5)
	var region := _brume.region_rect
	region.position += Vector2(4.0, 1.2) * _delta
	_brume.region_rect = region
	var haute := _brume_haute.region_rect
	haute.position += Vector2(-2.2, 0.6) * _delta
	_brume_haute.region_rect = haute
	_brume_haute.self_modulate.a = _brume.self_modulate.a
	_lueurs.modulate.a = (0.85 + 0.15 * sin(Time.get_ticks_msec() / 1000.0 * 1.4)) * force_des_lueurs / FORCE_MAXIMALE_DES_LUEURS
	# Les traces s'effacent avec le temps de jeu, les halos pulsent.
	if effets.a_des_traces() or not _cases_a_montrer.is_empty():
		_traces.queue_redraw()
	# La sélection pulse : on redessine les marques tant qu'il y en a une.
	if case_choisie.x >= 0 or not _zones_recentes.is_empty():
		_marques.queue_redraw()
	# Les runes, les volutes et la flamme de la malédiction bougent sans cesse.
	if _il_y_a_une_malediction:
		_ecume.queue_redraw()


## Toute la terre de la carte en un seul polygone ; le shader du sol y peint le sable des
## chemins et la terre retournée d'après le masque.
func _dessiner_le_terrain(calque: Node2D) -> void:
	var coins := ShaderDuSol.losange_de_la_carte(_ville.carte.largeur, _ville.carte.hauteur)
	calque.draw_colored_polygon(coins, Color.WHITE, PackedVector2Array(UV_DU_LOSANGE), _blanc)


## Le décor posé sur la terre : herbe, fleurs, os, cristaux, rochers, et de rares détails
## dans le sable des chemins. Le fond lui-même est dessiné par _dessiner_le_terrain.
func _dessiner_le_sol(calque: Node2D) -> void:
	# Tout est d'abord rassemblé, puis dessiné en quelques appels : un maillage pour les
	# formes et quelques lots de traits.
	var decor := Lot.new()
	var fins := Traits.new()
	var noirs := Traits.new()
	var os_noirs := Traits.new()
	var os_pales := Traits.new()
	var steles := Lot.new()
	var contours_des_steles := Traits.new()
	for y in _ville.carte.hauteur:
		for x in _ville.carte.largeur:
			var classe := _classe_du_sol(x, y)
			var h := absi(hash(Vector3i(x, y, 99)))
			if classe == DonneesCarte.TERRAIN_EAU:
				continue
			if classe == DonneesMaisons.NIVEAU_LE_PLUS_BAS:
				_dessiner_une_stele(steles, contours_des_steles, x, y)
				continue
			if classe == Affichage.TERRAIN_ROCHER:
				_dessiner_un_rocher(decor, noirs, x, y)
				continue
			if classe == DonneesBatiments.BATIMENT_ROUTE:
				_detail_du_sable(decor, os_noirs, os_pales, x, y)
				continue
			if classe == "herbe" and ReglesCarte.lire_case(_ville.carte, x, y).batiment == Case.AUCUN_BATIMENT:
				_motif_du_sol(fins, x, y, Affichage.COULEUR_TERRE_MOTIF)
				_dessiner_la_vegetation(decor, fins, os_noirs, os_pales, x, y, h)

	_ancrer_les_batiments(decor)
	_maillage_du_sol = decor.maillage()
	calque.draw_mesh(_maillage_du_sol, null)
	fins.dessiner(calque, 0.5)
	noirs.dessiner(calque, 0.7)
	os_noirs.dessiner(calque, 1.7)
	os_pales.dessiner(calque, 1.0)
	# Les stèles par-dessus le décor (elles sont debout), avec leur fin contour noir.
	_maillage_des_steles = steles.maillage()
	calque.draw_mesh(_maillage_des_steles, null)
	contours_des_steles.dessiner(calque, 0.4)


## Sous chaque bâtiment debout, une tache de terre aux bords irréguliers et deux ou trois
## cailloux : il sort du sol au lieu d'être une boîte posée dessus. Cuit avec le sol (rien ne
## bouge) ; sa taille suit celle du dessin (le sol est recuit quand une maison change de niveau).
func _ancrer_les_batiments(decor: Lot) -> void:
	var t := Affichage.TAILLE_CASE
	for i in _cases_a_lueur.size():
		var p := _cases_a_lueur[i]
		var taille := _echelles_a_lueur[i]
		var centre := Affichage.centre_sol(p.x, p.y)
		var graine := absi(hash(p))
		decor.polygone(Affichage.tache_d_ancrage(centre, t * 0.45 * taille, graine), Affichage.COULEUR_TERRE_RETOURNEE)
		# Nuit 3 : un socle, une dalle de la couleur de la catégorie (la logique des « zones »), sombre
		# et discrète, avec un liseré plus vif : on lit la ville par couleurs.
		var couleur := couleur_de_la_lampe(ReglesCarte.lire_case(_ville.carte, p.x, p.y))
		decor.polygone(Affichage.losange_retreci(p.x, p.y, 2.2), couleur.darkened(0.62))
		decor.polygone(Affichage.losange_retreci(p.x, p.y, 3.6), couleur.darkened(0.74))
		for k in 2 + graine % 2:
			var angle := TAU * float(absi(hash(Vector2i(graine, 20 + k))) % 100) / 100.0
			var caillou := centre + Vector2(cos(angle) * t * 0.42 * taille, sin(angle) * t * 0.21 * taille)
			decor.polygone(_petit_losange(caillou, 0.8), Affichage.COULEUR_ROCHER_OMBRE)
			decor.polygone(_petit_losange(caillou - Vector2(0.15, 0.2), 0.5), Affichage.COULEUR_ROCHER)


## Une case de chemin sur douze environ porte un détail dans le sable des âmes : un visage
## effacé (ses yeux luisent parfois d'un peu de turquoise), des traces de pas, ou un petit os.
## Toujours le même pour une case donnée.
func _detail_du_sable(decor: Lot, os_noirs: Traits, os_pales: Traits, x: int, y: int) -> void:
	var h := absi(hash(Vector3i(x, y, 96)))
	if h % 12 != 0:
		return
	var c := Affichage.centre_sol(x, y) + Vector2(((h >> 6) % 9 - 4) * 0.8, ((h >> 10) % 5 - 2) * 0.6)
	var creux := Affichage.COULEUR_SABLE.darkened(0.35)
	match (h >> 14) % 3:
		0:
			var yeux := creux.lerp(Affichage.COULEUR_ACCENT, 0.35) if (h >> 18) % 3 == 0 else creux
			decor.polygone(_petit_losange(c + Vector2(-1.5, -0.6), 0.7), yeux)
			decor.polygone(_petit_losange(c + Vector2(1.5, -0.6), 0.7), yeux)
			decor.polygone(PackedVector2Array([c + Vector2(-0.8, 1.0), c + Vector2(0, 0.6), c + Vector2(0.8, 1.0), c + Vector2(0, 1.6)]), creux)
		1:
			for k in 3:
				var pas := c + Vector2(-3.0 + k * 2.6, -0.8 + k * 1.1 + (0.5 if k % 2 == 0 else -0.5))
				decor.polygone(_petit_losange(pas, 0.6), creux)
		_:
			var bout_a := c + Vector2(-1.8, -0.5)
			var bout_b := c + Vector2(1.8, 0.5)
			os_noirs.ajouter(bout_a, bout_b, Color(0.05, 0.05, 0.05))
			os_pales.ajouter(bout_a, bout_b, Affichage.COULEUR_OS_DU_SOL)


## Un petit losange (pour une fleur, un nœud d'os…).
func _petit_losange(centre: Vector2, rayon: float) -> PackedVector2Array:
	return PackedVector2Array([centre + Vector2(0, -rayon), centre + Vector2(rayon, 0), centre + Vector2(0, rayon), centre + Vector2(-rayon, 0)])


## De l'herbe sèche, des fleurs d'asphodèle (pâles, un cœur turquoise), un os oublié ou un éclat de cristal.
func _dessiner_la_vegetation(decor: Lot, fins: Traits, os_noirs: Traits, os_pales: Traits, x: int, y: int, h: int) -> void:
	var c := Affichage.centre_sol(x, y)
	# Le hachage ne fait que 32 bits : l'os et le cristal ont chacun le leur.
	var h2 := absi(hash(Vector3i(x, y, 98)))
	var h3 := absi(hash(Vector3i(x, y, 97)))
	if h2 % 100 < 4:
		var o := c + Vector2(((h2 >> 8) % 15 - 7) * 0.9, ((h2 >> 14) % 7 - 3) * 0.7)
		var bout_a := o + Vector2(-2.2, -0.6)
		var bout_b := o + Vector2(2.2, 0.6)
		os_noirs.ajouter(bout_a, bout_b, Color(0.05, 0.05, 0.05))
		os_pales.ajouter(bout_a, bout_b, Affichage.COULEUR_OS_DU_SOL)
		decor.polygone(_petit_losange(bout_a - Vector2(0.1, 0.1), 0.95), Affichage.COULEUR_OS_DU_SOL)
		decor.polygone(_petit_losange(bout_b + Vector2(0.1, 0.1), 0.95), Affichage.COULEUR_OS_DU_SOL)
	elif h3 % 100 < 3:
		var k := c + Vector2(((h3 >> 8) % 13 - 6) * 0.9, ((h3 >> 14) % 5 - 2) * 0.7)
		decor.polygone(PackedVector2Array([k + Vector2(-1.6, 0.3), k + Vector2(0, -4.0), k + Vector2(1.6, 0.3)]), Color(0.03, 0.12, 0.12))
		decor.polygone(PackedVector2Array([k + Vector2(-1.2, 0), k + Vector2(0, -3.2), k + Vector2(1.2, 0)]), Affichage.COULEUR_ACCENT)
		fins.ajouter(k + Vector2(0.5, -0.4), k + Vector2(0.1, -2.4), Color(0.85, 1.0, 0.97))
	if (h >> 4) % 100 < 45:
		var p := c + Vector2(((h >> 9) % 13 - 6) * 0.9, ((h >> 13) % 7 - 3) * 0.7)
		fins.ajouter(p, p + Vector2(-1.3, -2.3), Affichage.COULEUR_BRIN)
		fins.ajouter(p, p + Vector2(0.1, -3.0), Affichage.COULEUR_BRIN)
		fins.ajouter(p, p + Vector2(1.4, -2.1), Affichage.COULEUR_BRIN)
	if (h >> 17) % 100 < 12:
		var f := c + Vector2(((h >> 21) % 11 - 5) * 1.0, ((h >> 25) % 5 - 2) * 0.8)
		fins.ajouter(f, f + Vector2(0, -3.2), Affichage.COULEUR_BRIN)
		decor.polygone(_petit_losange(f + Vector2(0, -3.6), 1.1), Affichage.COULEUR_ASPHODELE)
		decor.polygone(_petit_losange(f + Vector2(0, -3.6), 0.45), Affichage.COULEUR_ACCENT)


## La carte flotte dans le vide : on voit l'épaisseur de terre sous ses deux bords du bas,
## avec des strates verticales et un bas irrégulier.
func _dessiner_la_falaise(calque: Node2D) -> void:
	var largeur := _ville.carte.largeur
	var hauteur := _ville.carte.hauteur
	var gauche := Affichage.losange(0, hauteur - 1)[3]
	var bas := Affichage.losange(largeur - 1, hauteur - 1)[2]
	var droite := Affichage.losange(largeur - 1, 0)[1]
	_face_de_falaise(calque, gauche, bas, Affichage.COULEUR_FALAISE_GAUCHE, 1)
	_face_de_falaise(calque, bas, droite, Affichage.COULEUR_FALAISE_DROITE, 2)


func _face_de_falaise(calque: Node2D, depart: Vector2, arrivee: Vector2, couleur: Color, graine: int) -> void:
	var pas := 40
	var haut := PackedVector2Array()
	var dessous := PackedVector2Array()
	for i in pas + 1:
		var point := depart.lerp(arrivee, i / float(pas))
		haut.append(point)
		var irregularite := (absi(hash(Vector2i(i, graine))) % 100) / 100.0
		dessous.append(point + Vector2(0, Affichage.HAUTEUR_FALAISE * (0.55 + 0.45 * irregularite)))
	var contour := haut.duplicate()
	for i in range(pas, -1, -1):
		contour.append(dessous[i])
	calque.draw_colored_polygon(contour, couleur)
	# Des strates verticales, de longueurs différentes.
	for i in range(1, pas):
		var longueur := Affichage.HAUTEUR_FALAISE * (0.25 + 0.6 * ((absi(hash(Vector2i(i, graine + 7))) % 100) / 100.0))
		calque.draw_line(haut[i], haut[i] + Vector2(0, longueur), Affichage.COULEUR_FALAISE_STRIES, 0.4)
	var bord_du_bas := dessous.duplicate()
	calque.draw_polyline(bord_du_bas, Affichage.COULEUR_CONTOUR_SOL, 0.9)
	calque.draw_line(haut[0], dessous[0], Affichage.COULEUR_CONTOUR_SOL, 0.9)
	calque.draw_line(haut[pas], dessous[pas], Affichage.COULEUR_CONTOUR_SOL, 0.9)


## Quelques traits courts, toujours aux mêmes endroits, pour que l'aplat ne soit pas plat.
func _motif_du_sol(fins: Traits, x: int, y: int, couleur: Color) -> void:
	var c := Affichage.centre_sol(x, y)
	for i in 3:
		var h := absi(hash(Vector3i(x, y, i)))
		var u := 0.2 + (h % 100) / 100.0 * 0.6
		var v := 0.2 + ((h >> 8) % 100) / 100.0 * 0.6
		var p := c + Vector2((u - v) * 10.0, (u + v - 1.0) * 5.0)
		fins.ajouter(p - Vector2(1.6, 0.8), p + Vector2(1.6, 0.8), couleur)


## Deux cailloux gris à contour noir, la face de dessous plus sombre.
func _dessiner_un_rocher(decor: Lot, noirs: Traits, x: int, y: int) -> void:
	var c := Affichage.centre_sol(x, y)
	for i in 2:
		var h := absi(hash(Vector3i(x, y, 10 + i)))
		var centre := c + Vector2((h % 9 - 4) * 1.2, ((h >> 8) % 5 - 2) * 0.8)
		var taille := 3.6 + (h % 3) * 0.8
		var points := PackedVector2Array()
		for k in 9:
			var angle := TAU * k / 9.0
			points.append(centre + Vector2(cos(angle) * taille, sin(angle) * taille * 0.65 - taille * 0.35))
		decor.polygone(points, Affichage.COULEUR_ROCHER)
		var dessous := PackedVector2Array()
		for k in 5:
			var angle := PI * k / 4.0
			dessous.append(centre + Vector2(cos(angle) * taille, sin(angle) * taille * 0.65 - taille * 0.35))
		decor.polygone(dessous, Affichage.COULEUR_ROCHER_OMBRE)
		for k in points.size():
			noirs.ajouter(points[k], points[(k + 1) % points.size()], Affichage.COULEUR_CONTOUR_SOL)


## Calcule la sorte de sol de chaque case, une fois par rafraîchissement : le sol, l'eau
## et les contours la lisent ensuite sans relire la carte.
func _calculer_les_classes() -> void:
	var largeur := _ville.carte.largeur
	_classes.resize(largeur * _ville.carte.hauteur)
	_cases_a_lueur.clear()
	_echelles_a_lueur.clear()
	_il_y_a_une_malediction = false
	_cases_maudites.clear()
	_echelles_maudites.clear()
	# Lecture directe du tableau des cases : ce parcours de toute la carte est refait à chaque
	# changement de la ville.
	var cases := _ville.carte.cases
	for y in _ville.carte.hauteur:
		for x in largeur:
			var c := cases[y * largeur + x]
			if c.batiment != Case.AUCUN_BATIMENT and not _nom_de_l_image(c) in Affichage.POSES_A_PLAT:
				_cases_a_lueur.append(Vector2i(x, y))
				_echelles_a_lueur.append(Affichage.echelle_de_la_case(c))
			var classe := String(c.terrain)
			# (« mois_d_inondation » est le nom interne de la malédiction du Passeur : la case reste de la terre.)
			if c.mois_d_inondation > 0 and c.batiment != Case.AUCUN_BATIMENT:
				_il_y_a_une_malediction = true
				_cases_maudites.append(Vector2i(x, y))
				_echelles_maudites.append(Affichage.echelle_de_la_case(c))
			if c.terrain == DonneesCarte.TERRAIN_EAU:
				classe = DonneesCarte.TERRAIN_EAU
			else:
				var nom_image := _nom_de_l_image(c)
				if nom_image in Affichage.POSES_A_PLAT:
					classe = nom_image
			_classes[y * largeur + x] = classe


## La sorte de sol d'une case (terrain, ou « route » / « parcelle » posés à plat), ou
## « dehors » hors de la carte : sert à savoir où tracer un contour épais.
func _classe_du_sol(x: int, y: int) -> String:
	if x < 0 or y < 0 or x >= _ville.carte.largeur or y >= _ville.carte.hauteur:
		return CLASSE_DEHORS
	return _classes[y * _ville.carte.largeur + x]


## Le contour noir du bord de la carte (au-dessus de la falaise) : le seul qui reste depuis
## G1, pour que le sol ne montre plus la grille. Deux points par segment.
func _aretes_du_contour() -> PackedVector2Array:
	var aretes := PackedVector2Array()
	var largeur := _ville.carte.largeur
	var hauteur := _ville.carte.hauteur
	# Coins d'un losange : haut, droite, bas, gauche. La rangée y = 0 forme le bord en haut à
	# droite de la carte, la colonne x = 0 le bord en haut à gauche, etc.
	for x in largeur:
		var premiere := Affichage.losange(x, 0)
		var derniere := Affichage.losange(x, hauteur - 1)
		aretes.append_array([premiere[0], premiere[1], derniere[2], derniere[3]])
	for y in hauteur:
		var premiere := Affichage.losange(0, y)
		var derniere := Affichage.losange(largeur - 1, y)
		aretes.append_array([premiere[3], premiere[0], derniere[1], derniere[2]])
	return aretes


func _dessiner_les_contours(calque: Node2D) -> void:
	calque.draw_multiline(_aretes_du_contour(), Affichage.COULEUR_CONTOUR_SOL, Affichage.EPAISSEUR_CONTOUR_SOL, true)


## Le fleuve d'Oubli entier en un seul polygone : son shader lit le masque (les cases d'eau,
## et celles d'une ferme inondée, qui se raccordent au fleuve) et arrondit la berge.
func _dessiner_l_eau(calque: Node2D) -> void:
	var coins := ShaderDuSol.losange_de_la_carte(_ville.carte.largeur, _ville.carte.hauteur)
	calque.draw_colored_polygon(coins, Color.WHITE, PackedVector2Array(UV_DU_LOSANGE), _blanc)


func _dessiner_les_batiments(calque: Node2D) -> void:
	var texture := _atlas.texture
	var disque := _atlas.region(AtlasDesImages.DISQUE)
	# Rien ne bouge la plupart du temps : on ne demande les animations que s'il y en a.
	var anime := effets.a_des_batiments_animes()
	var teinte_des_jardins := effets.teinte_d_un_jardin()
	# D'abord toutes les ombres portées : la silhouette de chaque bâtiment, couchée au sol vers
	# l'avant-droite (la lune est derrière, à gauche). Dessinées avant tous les bâtiments, elles
	# ne passent jamais sur un mur.
	for f in _fiches:
		if f.a_un_batiment and f.a_une_image:
			var cote := f.rect.size.x
			calque.draw_set_transform_matrix(Transform2D(Vector2.RIGHT, COUCHER_DE_L_OMBRE,
					Vector2(f.rect.get_center().x, f.rect.end.y - cote * 0.06)))
			calque.draw_texture_rect_region(texture, Rect2(-cote / 2.0, -cote, cote, cote), f.region, COULEUR_DE_L_OMBRE_PORTEE)
	calque.draw_set_transform_matrix(Transform2D.IDENTITY)
	# Les fiches sont déjà rangées du fond de la carte vers l'avant : ceux de devant cachent
	# le pied de ceux de derrière.
	var case_survolee := survol if outil_apercu == "" else Vector2i(-1, -1)
	for f in _fiches:
		if f.decor != null:
			f.decor.dessiner(calque, texture, disque)
		if not f.a_un_batiment:
			continue
		var rect := f.rect
		var opacite := 1.0
		if anime:
			# Un rebond quand l'habitation vient de monter de niveau : le pied reste en place.
			var echelle := effets.deformation_de_pose(f.case_)
			if echelle != Vector2.ONE:
				var cote := rect.size.x
				var base := Vector2(rect.get_center().x, rect.end.y)
				rect = Rect2(base - Vector2(cote * echelle.x / 2.0, cote * echelle.y), Vector2(cote * echelle.x, cote * echelle.y))
			opacite = effets.opacite_de_pose(f.case_)
		calque.draw_texture_rect_region(texture, f.ombre, disque, COULEUR_DE_L_OMBRE_D_UN_BATIMENT)

		# Un bâtiment à l'arrêt, faute de travailleurs, est grisé ; un bâtiment en feu noircit
		# à mesure que la flamme errante grandit, et vacille (G2).
		var teinte := Color(f.teinte, opacite)
		if f.case_ == case_survolee:
			# Sous la souris : un peu plus grand (le pied reste en place) et plus clair.
			var cote := rect.size.x * SURVOL_AGRANDI
			rect = Rect2(rect.get_center().x - cote / 2.0, rect.end.y - cote, cote, cote)
			teinte = Color(teinte.r * SURVOL_ECLAIRE, teinte.g * SURVOL_ECLAIRE, teinte.b * SURVOL_ECLAIRE, opacite)
		if f.en_feu:
			teinte = Color(effets.teinte_du_feu(f.case_), opacite)
		elif f.est_un_jardin:
			# Une année d'offrandes gâtées : le jardin pâlit et brunit.
			teinte *= teinte_des_jardins

		if f.a_une_image:
			calque.draw_texture_rect_region(texture, rect, f.region, teinte)
			if f.jardin != null:
				f.jardin.dessiner(calque, texture, disque)
		else:
			# Pas encore d'image : un bloc de couleur avec une lettre.
			var t := Affichage.TAILLE_CASE
			var bloc := rect.grow(-3)
			calque.draw_rect(bloc, f.couleur_du_bloc * teinte)
			calque.draw_rect(Rect2(bloc.position, Vector2(bloc.size.x, 4)), Color(1, 1, 1, 0.18))
			calque.draw_string(ThemeDB.fallback_font, Vector2(rect.position.x, rect.position.y + t * 0.72), f.lettre,
					HORIZONTAL_ALIGNMENT_CENTER, t, int(t * 0.6), Affichage.COULEUR_TEXTE)


## Prépare une fois, quand la ville change, tout ce qu'il faut pour dessiner les bâtiments et le
## décor : le dessin lui-même (rejoué à chaque image pendant un incendie ou un rebond) ne fait
## alors plus aucun calcul sur la ville.
func _preparer_les_fiches() -> void:
	_fiches.clear()
	var t := Affichage.TAILLE_CASE
	var cases := _ville.carte.cases
	var largeur := _ville.carte.largeur
	for p in _ordre:
		var c := cases[p.y * largeur + p.x]
		var a_un_decor := decor.has(p)
		var nom_image := ""
		var debout := false
		if c.batiment != Case.AUCUN_BATIMENT:
			nom_image = Affichage.variante(_nom_de_l_image(c), p.x, p.y)
			# Chemins et parcelles sont à plat ; la stèle d'une parcelle est cuite avec le sol.
			debout = not (nom_image in Affichage.POSES_A_PLAT)
		if not a_un_decor and not debout:
			continue
		var f := Fiche.new()
		f.case_ = p
		if a_un_decor:
			f.decor = _pose_du_decor(p, decor[p])
		_fiches.append(f)
		if not debout:
			continue
		f.a_un_batiment = true
		# La taille du dessin suit le niveau d'une maison (G1).
		var taille := Affichage.echelle_de_la_case(c)
		f.rect = Affichage.rect_debout(p.x, p.y, taille)
		# L'ombre au sol, sous le bâtiment. La tache de terre du pied est cuite avec le sol
		# (_ancrer_les_batiments).
		var demi := Vector2(t * 0.42 * taille, t * 0.21 * taille)
		f.ombre = Rect2(Affichage.centre_sol(p.x, p.y) - demi, demi * 2.0)
		# Nuit 3 : le bâtiment prend un reflet de sa lampe : on lit sa catégorie à la couleur.
		f.teinte = Color(0.5, 0.5, 0.52) if c.est_a_l_arret() else Color.WHITE.lerp(couleur_de_la_lampe(c), REFLET_DE_LA_LAMPE)
		if c.mois_d_inondation > 0:
			# Maudit par le Passeur : le jardin se ternit et vire au violet.
			f.teinte = Color(0.5, 0.44, 0.66)
		f.en_feu = c.en_feu
		f.est_un_jardin = c.batiment == DonneesBatiments.BATIMENT_FERME
		f.a_une_image = _atlas.contient(nom_image)
		if f.a_une_image:
			f.region = _atlas.region(nom_image)
			# Nuit 3 : devant une maison modeste, un petit jardin (fleurs, banc, lanterne) sur le sol qui
			# reste visible : les îlots ne sont plus des murs.
			var jardin := DecorDeLaVille.jardin_devant(c, p)
			if not jardin.is_empty():
				f.jardin = _pose_du_decor(p, jardin)
		else:
			f.couleur_du_bloc = Color(Affichage.COULEUR_BATIMENT.get(c.batiment, Color.GRAY))
			f.lettre = Affichage.LETTRE_BATIMENT.get(c.batiment, "?")


## La part de la couleur de sa lampe que prend un bâtiment (nuit 3).
const REFLET_DE_LA_LAMPE: float = 0.14
const COULEUR_DE_L_OMBRE_D_UN_BATIMENT := Color(0, 0, 0, 0.28)
## L'ombre portée : la silhouette du bâtiment, noire et légère, couchée par cette déformation
## (ce que devient l'axe vertical de l'image : le haut du bâtiment part en avant, vers la droite).
const COULEUR_DE_L_OMBRE_PORTEE := Color(0.0, 0.02, 0.05, 0.3)
const COUCHER_DE_L_OMBRE := Vector2(-0.55, -0.26)
## Le bâtiment sous la souris : agrandi et éclairci de ces facteurs.
const SURVOL_AGRANDI: float = 1.06
const SURVOL_ECLAIRE: float = 1.22
const COULEUR_DE_L_OMBRE_D_UN_DECOR := Color(0, 0, 0, 0.3)


## Un élément de décor debout sur sa case, avec une petite ombre au pied (voir DecorDeLaVille),
## prêt à être dessiné. Rien si son image manque.
func _pose_du_decor(p: Vector2i, element: Dictionary) -> Pose:
	var nom: String = PREFIXE_DU_DECOR + element["nom"]
	if not _atlas.contient(nom):
		return null
	var pose := Pose.new()
	pose.region = _atlas.region(nom)
	pose.rect = DecorDeLaVille.rect(p, element)
	var demi := Vector2(pose.rect.size.x * 0.26, pose.rect.size.x * 0.26 * 0.45)
	pose.ombre = Rect2(DecorDeLaVille.pied(p, element) - demi, demi * 2.0)
	if element["miroir"]:
		# Retourné : une largeur négative ; Godot garde le bord gauche en place et retourne l'image.
		pose.rect = Rect2(pose.rect.position.x, pose.rect.position.y, -pose.rect.size.x, pose.rect.size.y)
	return pose


## Au sol, sous les bâtiments : les traces des imprévus, puis un halo qui pulse sur chaque case
## touchée ce mois-ci (un bâtiment détruit laisse une case vide, mais le joueur doit voir où
## c'était). Plus de losange : il ramenait la grille.
func _dessiner_les_traces(calque: Node2D) -> void:
	if effets != null:
		effets.dessiner_les_traces(calque)
	if _cases_a_montrer.is_empty():
		return
	var pouls := 0.6 + 0.4 * sin(Time.get_ticks_msec() / 1000.0 * 3.0)
	var halo := Affichage.disque_flou(64)
	var t := Affichage.TAILLE_CASE
	for p in _cases_a_montrer:
		var centre := Affichage.centre_sol(p.x, p.y)
		calque.draw_texture_rect(halo, Rect2(centre - Vector2(t * 0.7, t * 0.35), Vector2(t * 1.4, t * 0.7)), false,
				Color(Affichage.COULEUR_TEXTE_ALERTE, 0.45 * pouls))
		calque.draw_set_transform(centre, 0.0, Vector2(1.0, 0.5))
		calque.draw_arc(Vector2.ZERO, t * (0.42 + 0.06 * pouls), 0.0, TAU, 32, Color(Affichage.COULEUR_TEXTE_ALERTE, 0.7 * pouls), 1.0, true)
		calque.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## La petite stèle vierge d'une parcelle qui attend ses âmes, plantée au fond du lot. Elle est
## cuite avec le sol (rien ne bouge) : redessinée à chaque image, des centaines de parcelles
## coûtaient plusieurs millisecondes.
func _dessiner_une_stele(decor: Lot, contours: Traits, x: int, y: int) -> void:
	var pied := Affichage.centre_sol(x, y) + Vector2(1.5, -Affichage.HAUTEUR_CASE * 0.18)
	var l := 2.0
	var h := 5.5
	# L'ombre au sol, puis le flanc droit (plus sombre) et la face avant (pâle), haut arrondi.
	var ombre := PackedVector2Array()
	for k in 10:
		var angle := TAU * k / 10.0
		ombre.append(pied + Vector2(1.2, 0.2) + Vector2(cos(angle) * 2.6, sin(angle) * 2.6 * 0.45))
	decor.polygone(ombre, Color(0, 0, 0, 0.3))
	var face := PackedVector2Array([pied + Vector2(-l, 0), pied + Vector2(-l, -h + 1.2), pied + Vector2(-l * 0.6, -h + 0.2),
			pied + Vector2(0, -h - 0.2), pied + Vector2(l * 0.6, -h + 0.2), pied + Vector2(l, -h + 1.2), pied + Vector2(l, 0)])
	var flanc := PackedVector2Array([pied + Vector2(l, 0), pied + Vector2(l, -h + 1.2), pied + Vector2(l + 1.0, -h + 1.6), pied + Vector2(l + 1.0, -0.5)])
	decor.polygone(flanc, Affichage.COULEUR_STELE_OMBRE)
	decor.polygone(face, Affichage.COULEUR_STELE)
	for k in face.size():
		contours.ajouter(face[k], face[(k + 1) % face.size()], Affichage.COULEUR_CONTOUR_SOL)
	for k in range(1, 4):
		contours.ajouter(flanc[k], flanc[(k + 1) % 4], Affichage.COULEUR_CONTOUR_SOL)


## La malédiction du Passeur (elle remplace le débordement du fleuve, décision de Max du
## 2026-11-11). Par-dessus chaque jardin maudit : un cercle de runes qui tourne au sol, des volutes
## sombres qui montent, et une petite flamme froide qui flotte au-dessus. Au moment où la
## malédiction tombe, un trait de lumière descend du ciel sur chaque jardin (la lanterne du Passeur).
const COULEUR_DE_LA_MALEDICTION := Color(0.62, 0.42, 1.0)
const DUREE_DE_LA_FRAPPE: float = 1.6


func _dessiner_la_malediction(calque: Node2D) -> void:
	var temps := Time.get_ticks_msec() / 1000.0
	var frappe := (temps - _debut_de_la_malediction) / DUREE_DE_LA_FRAPPE
	var halo := Affichage.disque_flou(32)
	var t := Affichage.TAILLE_CASE
	for i in _cases_maudites.size():
		var p := _cases_maudites[i]
		var taille := _echelles_maudites[i]
		var sol := Affichage.centre_sol(p.x, p.y)
		var graine := float(absi(hash(p)) % 100) / 100.0
		var pouls := 0.5 + 0.5 * sin(temps * 2.0 + graine * TAU)
		# Au sol (aplati comme une case) : un anneau et huit runes qui tournent lentement.
		calque.draw_set_transform(sol, 0.0, Vector2(1.0, 0.5))
		calque.draw_arc(Vector2.ZERO, t * 0.46 * taille, 0.0, TAU, 32, Color(COULEUR_DE_LA_MALEDICTION, 0.35 + 0.3 * pouls), 0.7, true)
		for k in 8:
			var angle := TAU * k / 8.0 + temps * 0.35
			var ou := Vector2(cos(angle), sin(angle)) * t * 0.46 * taille
			calque.draw_line(ou * 0.88, ou * 1.12, Color(Affichage.HUD_ACTIF, 0.5 + 0.4 * pouls), 0.8, true)
		calque.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		# Des volutes sombres qui montent du jardin et s'effacent.
		for k in 3:
			var age := fposmod(temps * 0.3 + k / 3.0 + graine, 1.0)
			var volute := sol + Vector2(sin(temps * 0.9 + k * 2.1 + graine * 6.0) * 4.0, -t * (0.15 + 0.75 * age) * taille)
			var rayon := t * (0.14 + 0.16 * age)
			calque.draw_texture_rect(halo, Rect2(volute - Vector2(rayon, rayon), Vector2(rayon, rayon) * 2.0), false,
					Color(0.16, 0.1, 0.3, 0.55 * sin(PI * age)))
		# La flamme froide du Passeur flotte au-dessus : c'est elle qu'on voit de loin.
		var flamme := sol + Vector2(0, -t * (0.95 * taille + 0.06 * sin(temps * 1.7 + graine * TAU)))
		var lueur := t * (0.3 + 0.05 * pouls)
		calque.draw_texture_rect(halo, Rect2(flamme - Vector2(lueur, lueur), Vector2(lueur, lueur) * 2.0), false, Color(COULEUR_DE_LA_MALEDICTION, 0.7))
		calque.draw_colored_polygon(PackedVector2Array([flamme + Vector2(0, -3.2), flamme + Vector2(1.5, 0), flamme + Vector2(0, 1.6), flamme + Vector2(-1.5, 0)]),
				Color(0.9, 0.82, 1.0, 0.95))
		# La frappe : un trait de lumière tombe du ciel, puis un anneau s'élargit au sol.
		if frappe < 1.0:
			var chute := clampf(frappe / 0.35, 0.0, 1.0)
			var force := 1.0 - frappe
			var haut := sol + Vector2(0, -t * 6.0)
			calque.draw_line(haut, haut.lerp(sol, chute), Color(0.85, 0.75, 1.0, 0.8 * force), 1.6, true)
			calque.draw_line(haut, haut.lerp(sol, chute), Color(COULEUR_DE_LA_MALEDICTION, 0.35 * force), 4.5, true)
			if chute >= 1.0:
				var onde := (frappe - 0.35) / 0.65
				calque.draw_set_transform(sol, 0.0, Vector2(1.0, 0.5))
				calque.draw_arc(Vector2.ZERO, t * (0.3 + 0.9 * onde), 0.0, TAU, 36, Color(0.85, 0.75, 1.0, 0.8 * (1.0 - onde)), 1.2, true)
				calque.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Montre ou cache la vue des besoins.
func basculer_la_vue_des_besoins() -> void:
	vue_des_besoins = not vue_des_besoins
	_etats_des_maisons = VueDesBesoins.etats(_ville) if vue_des_besoins else {}
	_marques.queue_redraw()


## Une pastille de couleur au-dessus de chaque maison (vue des besoins).
func _dessiner_les_pastilles_des_besoins(calque: Node2D) -> void:
	for p in _etats_des_maisons:
		var c := ReglesCarte.lire_case(_ville.carte, p.x, p.y)
		if c.maison == null:
			continue
		var rect := Affichage.rect_debout(p.x, p.y, Affichage.echelle_de_la_case(c))
		var haut := Affichage.haut_visible_du_sprite(Affichage.variante(c.maison.niveau, p.x, p.y))
		var centre := Vector2(rect.get_center().x, rect.position.y + rect.size.y * haut - 3.5)
		var couleur := VueDesBesoins.couleur(_etats_des_maisons[p])
		calque.draw_circle(centre + Vector2(0, 0.6), 3.2, Color(0, 0, 0, 0.5))
		calque.draw_circle(centre, 3.0, Affichage.HUD_CREUX)
		calque.draw_circle(centre, 2.2, couleur)
		calque.draw_circle(centre + Vector2(-0.7, -0.8), 0.8, Color(1, 1, 1, 0.45))


## Un service vient d'être posé : sa zone s'allume puis s'efface (la ville « répond »).
func montrer_la_zone_posee(p: Vector2i, id: String) -> void:
	if DonneesBatiments.BATIMENTS.has(id) and DonneesBatiments.BATIMENTS[id]["rayon"] != null:
		_zones_recentes[p] = [id, Time.get_ticks_msec() / 1000.0]
		_marques.queue_redraw()


func _dessiner_les_zones_recentes(calque: Node2D) -> void:
	var maintenant := Time.get_ticks_msec() / 1000.0
	for p in _zones_recentes.keys():
		var age := maintenant - float(_zones_recentes[p][1])
		if age > DUREE_DE_LA_ZONE_RECENTE:
			_zones_recentes.erase(p)
			continue
		# Monte vite, puis s'efface doucement.
		var force := minf(age / 0.15, 1.0) * (1.0 - age / DUREE_DE_LA_ZONE_RECENTE)
		_dessiner_la_zone(calque, p, String(_zones_recentes[p][0]), force * 1.6)


func _dessiner_les_marques(calque: Node2D) -> void:
	if not _zones_recentes.is_empty():
		_dessiner_les_zones_recentes(calque)
	if vue_des_besoins:
		_dessiner_les_pastilles_des_besoins(calque)
	if case_choisie.x >= 0:
		# La sélection pulse doucement.
		var pouls := 0.65 + 0.35 * sin(Time.get_ticks_msec() / 1000.0 * 4.0)
		_losange(calque, case_choisie, Color(Affichage.COULEUR_ACCENT, 0.12 * pouls), Color(Affichage.COULEUR_ACCENT, 0.55 + 0.45 * pouls), 2.0, 1.0)

	for p in serie_posable:
		_losange(calque, p, Color(Affichage.COULEUR_APERCU_POSSIBLE, 0.55), Affichage.COULEUR_APERCU_POSSIBLE, 1.5)
	for p in serie_refusee:
		_losange(calque, p, Color(Affichage.COULEUR_APERCU_REFUSE, 0.55), Affichage.COULEUR_APERCU_REFUSE, 1.5)

	# Sans outil en main, survoler un service montre la zone qu'il couvre.
	if survol.x >= 0 and case_visee.x < 0:
		var sous_le_curseur := ReglesCarte.lire_case(_ville.carte, survol.x, survol.y)
		if sous_le_curseur.batiment != Case.AUCUN_BATIMENT:
			_dessiner_la_zone(calque, survol, sous_le_curseur.batiment, 0.7)
			# Nuit 3 : la case survolée est cernée d'un liseré turquoise (on sait ce que la bulle décrit).
			_losange(calque, survol, Color(Affichage.HUD_ACTIF, 0.10), Color(Affichage.HUD_ACTIF, 0.7), 1.2, 1.0)

	if _quadrillage_visible():
		for arete in aretes_du_quadrillage(_centre_du_quadrillage()):
			calque.draw_line(arete["de"], arete["a"], Color(Affichage.COULEUR_TEXTE, 0.35 * float(arete["force"])), 0.5, true)

	if case_visee.x >= 0:
		_dessiner_la_zone_du_service(calque)
		_losange(calque, case_visee, Color(couleur_apercu, 0.55), couleur_apercu, 2.0)
		_dessiner_le_fantome(calque)


## Le quadrillage ne se montre que pendant la pose (un bâtiment en main, une case visée) :
## le reste du temps, le sol ne montre pas la grille (G1).
func _quadrillage_visible() -> bool:
	return (case_visee.x >= 0 and outil_apercu != "") or not (serie_posable.is_empty() and serie_refusee.is_empty())


## La case autour de laquelle tracer la grille : la case visée, ou pendant le tracé d'une série
## (chemin glissé), la dernière case de la série.
func _centre_du_quadrillage() -> Vector2i:
	if case_visee.x >= 0:
		return case_visee
	if not serie_refusee.is_empty():
		return serie_refusee[serie_refusee.size() - 1]
	return serie_posable[serie_posable.size() - 1]


## Les arêtes des cases autour de `centre` (jusqu'à RAYON_DU_QUADRILLAGE cases, sur la carte),
## chacune avec une force qui vaut 1 sur la case visée et s'estompe avec la distance.
## Chaque case donne ses deux arêtes du haut ; celles du bas seulement au bord de la zone.
func aretes_du_quadrillage(centre: Vector2i) -> Array[Dictionary]:
	var aretes: Array[Dictionary] = []
	var r := Affichage.RAYON_DU_QUADRILLAGE
	for y in range(maxi(0, centre.y - r), mini(_ville.carte.hauteur, centre.y + r + 1)):
		for x in range(maxi(0, centre.x - r), mini(_ville.carte.largeur, centre.x + r + 1)):
			var distance := maxi(absi(x - centre.x), absi(y - centre.y))
			var force := 1.0 - float(distance) / float(r + 1)
			var coins := Affichage.losange(x, y) # haut, droite, bas, gauche
			aretes.append({"de": coins[0], "a": coins[1], "force": force})
			aretes.append({"de": coins[3], "a": coins[0], "force": force})
			if x == centre.x + r or x == _ville.carte.largeur - 1:
				aretes.append({"de": coins[1], "a": coins[2], "force": force})
			if y == centre.y + r or y == _ville.carte.hauteur - 1:
				aretes.append({"de": coins[2], "a": coins[3], "force": force})
	return aretes


## La zone que couvrira le service en main : toutes les cases à portée (un carré autour du
## bâtiment, comme dans REGLES.md), en turquoise léger. Rien pour un bâtiment sans portée.
func _dessiner_la_zone_du_service(calque: Node2D) -> void:
	_dessiner_la_zone(calque, case_visee, outil_apercu, 1.0)


## Les cases à portée d'un service posé (ou à poser) sur `centre`, plus ou moins appuyées (`force`).
func _dessiner_la_zone(calque: Node2D, centre: Vector2i, id: String, force: float) -> void:
	if id == "" or not DonneesBatiments.BATIMENTS.has(id):
		return
	var rayon: Variant = DonneesBatiments.BATIMENTS[id]["rayon"]
	if rayon == null:
		return
	var distance: int = rayon
	for y in range(centre.y - distance, centre.y + distance + 1):
		for x in range(centre.x - distance, centre.x + distance + 1):
			if x < 0 or y < 0 or x >= _ville.carte.largeur or y >= _ville.carte.hauteur:
				continue
			var coins := Affichage.losange_retreci(x, y, 0.6)
			calque.draw_colored_polygon(coins, Color(Affichage.COULEUR_ACCENT, 0.13 * force))
			coins.append(coins[0])
			calque.draw_polyline(coins, Color(Affichage.COULEUR_ACCENT, 0.22 * force), 0.5)


## Le bâtiment en main, en transparence sous le curseur (vert si on peut, rouge sinon).
func _dessiner_le_fantome(calque: Node2D) -> void:
	if outil_apercu == "" or outil_apercu in Affichage.POSES_A_PLAT or not _images.has(outil_apercu):
		return
	var teinte := Color(0.8, 1.0, 0.86, 0.72) if couleur_apercu == Affichage.COULEUR_APERCU_POSSIBLE else Color(1.0, 0.5, 0.5, 0.62)
	calque.draw_texture_rect(_images[outil_apercu], Affichage.rect_debout(case_visee.x, case_visee.y), false, teinte)


## L'image d'une case : le niveau pour une habitation, sinon le bâtiment.
func _nom_de_l_image(c: Case) -> String:
	return c.maison.niveau if c.maison != null else c.batiment
