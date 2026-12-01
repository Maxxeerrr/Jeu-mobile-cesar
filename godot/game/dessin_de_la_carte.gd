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
## Le calque des bâtiments : l'atlas, les fiches et leur dessin (voir BatimentsDeLaCarte).
var _dessin_des_batiments := BatimentsDeLaCarte.new()
## La sorte de sol de chaque case (voir _classe_du_sol), recalculée à chaque rafraîchissement.
var _classes: PackedStringArray = PackedStringArray()
## Le sol est « cuit » : dessiné une seule fois dans une texture (et refait seulement quand la
## carte change), puis simplement affiché. Dessiné à chaque image, il coûtait ~10 ms.
## Deux sortes de textures : celles du sol (sous l'eau animée) et celle des contours (au-dessus).
const FACTEUR_DE_LA_TEXTURE_DU_SOL: float = 4.0
## 2026-11-21 (baisses d'images au premier test) : le sol est découpé en carreaux, chacun cuit dans sa
## propre texture. Quand une case change, seuls les carreaux autour d'elle sont recuits (avant : tout
## le sol, ~45 ms à chaque pose, démolition ou montée de niveau sur une grande ville).
const CARREAUX_DU_SOL: Vector2i = Vector2i(8, 8)
## Chaque carreau dessine un peu au-delà de son bord (points du monde) : pas de couture au lissage.
const MARGE_DES_CARREAUX: float = 2.0
## Un changement de case touche le dessin jusqu'à tant de cases autour (décor, tache d'ancrage, berges lissées).
const CASES_TOUCHEES_AUTOUR: float = 2.0
## Les carreaux : { vue (SubViewport), zone (Rect2 du monde, sans la marge), sol (le calque du décor), image }.
## Chacun cuit la terre (un polygone lu par le shader du sol) et le décor de ses cases.
var _carreaux_du_sol: Array[Dictionary] = []
## Au plus tant de carreaux recuits par image : quand tout un mois change la ville, les autres attendent
## l'image suivante (quelques images de retard sur le sol, invisibles, au lieu d'un à-coup).
const CARREAUX_RECUITS_PAR_IMAGE: int = 2
var _carreaux_en_attente: Array[Dictionary] = []
var _vue_des_contours: SubViewport
var _vue_de_la_falaise: SubViewport
## Ce qui était dessiné la dernière fois, case par case : si rien n'a changé, on ne refait pas les textures.
var _classes_cuites: PackedStringArray = PackedStringArray()
var _echelles_cuites_par_case: PackedFloat32Array = PackedFloat32Array()
var _masque_cuit: PackedByteArray = PackedByteArray()
## Le masque du sol (un pixel par case : chemin, eau, terre retournée) tel qu'il a été cuit.
var _masque: Image
var _texture_du_masque: ImageTexture
var _bruit: ImageTexture
## Une texture blanche d'un pixel : sans texture, un polygone ne transmet pas ses UV au shader.
var _blanc: ImageTexture
var _eau: Node2D
var _contours: Node2D
var _lueurs: Node2D
var _brume: Sprite2D
## Étape 2 : la carte de lumière (états des habitations, lumière et bâti de chaque case) et ce qui la lit.
var lumiere: CarteDeLumiere
var _texture_de_lumiere: ImageTexture
## La carte d'avant le dernier changement, et la part de la nouvelle (le fondu, 0 → 1).
var _texture_de_lumiere_avant: ImageTexture
var _melange_de_lumiere: float = 1.0
var _melange_avant_de_preparer: float = 1.0
## Les deux images elles-mêmes (relire une texture n'est pas fiable sans écran).
var _image_de_lumiere: Image
var _image_de_lumiere_avant: Image
var _nappe: Node2D
## Les lucioles (âmes) : étape 2, elles se rassemblent là où la ville est éclairée (10 §7).
var _lucioles: CPUParticles2D
## Combien de lucioles la lande garde (loin de la ville) : le monde reste un peu vivant.
const LUCIOLES_DANS_LA_LANDE: int = 18
const LUCIOLES_PAR_CASE_ECLAIREE: float = 0.35
const LUCIOLES_AU_PLUS: int = 120
## La brume basse (10 §7) : gris-turquoise, entre `5f8f8a` (charte) et l'ancien turquoise pâle, qui
## éclairait mieux la lande ; opacité jusqu'à 0,14 (avant 0,16), plus le voile des quartiers froids.
const COULEUR_DE_LA_BRUME_BASSE_DEBUT := Color(0.5, 0.75, 0.72, 0.0)
const COULEUR_DE_LA_BRUME_BASSE_FIN := Color(0.6, 0.84, 0.8, 0.14)
## Nuit 3 : une seconde brume, haute, qui passe devant les bâtiments (violette, plus lente, en sens
## inverse) : la profondeur d'une nuit humide.
var _brume_haute: Sprite2D
## Les cases où se tient un bâtiment debout (elles ont une lueur au sol), recalculées avec les classes.
var _cases_a_lueur: Array[Vector2i] = []
## L'échelle du dessin de chacune de ces cases (la tache de terre du pied en dépend).
var _echelles_a_lueur: PackedFloat32Array = PackedFloat32Array()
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
var _malediction: Node2D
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
## Nouvelles terres (REGLES.md, 23) : la brume sur les terres pas encore achetées, et ce qu'elle couvrait au dernier
## dessin (pour ne la refaire que quand une terre est achetée).
var _brume_des_terres: Node2D
var _terres_dessinees: String = "?"
## Session « jouable » : les quartiers illuminés de l'état affiché (ReglesQuartiers.bilan), leur calque au sol et
## leurs phares.
var quartiers: Array[Dictionary] = []
var _quartiers: Node2D
var _phares: Node2D
## Nuit 3 : les chiffres qui montent de la carte (coût d'une pose, « + rang »…).
var chiffres: ChiffresFlottants
## Mission 2 : l'onde de lumière qui traverse la ville quand elle atteint un palier.
var onde_du_palier: OndeDuPalier
## Nuit 3 : fumées et encens qui montent des bâtiments, et les vols de chauves-souris.
var fumees: Fumees
var chauves_souris: ChauvesSouris

## Un bâtiment est-il maudit par le Passeur en ce moment (REGLES.md 11.2) ?
var _il_y_a_une_malediction := false
## Les bâtiments maudits par le Passeur (REGLES.md 11.2) et l'échelle de leur dessin.
var _cases_maudites: Array[Vector2i] = []
var _echelles_maudites := PackedFloat32Array()
## L'instant (secondes) où la malédiction en cours est tombée : pour l'animation de la frappe.
var _debut_de_la_malediction: float = -100.0
## Les cases de la dernière frappe (les autres bâtiments maudits le sont déjà depuis un moment).
var _cases_frappees: Array[Vector2i] = []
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


## Le Colosse sur son îlot (affichage seul).
var colosse: ColosseSurLaCarte
## Les rochers qui flottent derrière la carte, et la cascade du fleuve (figés en pause).
var _rochers: RochersFlottants
var _cascade: Cascade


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
	_calculer_la_lumiere()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	# Seuls les bâtiments ont des images : le sol est dessiné par le code.
	for nom in Affichage.IMAGES_DE_BATIMENTS + Affichage.noms_des_variantes() + Affichage.DESSINS_DE_LA_NUIT_4 + Affichage.noms_des_familles() + Affichage.noms_des_palais_signatures():
		var texture := Affichage.image(nom)
		if texture != null:
			_images[nom] = texture
			_dessin_des_batiments.atlas.ajouter(nom, texture)
	for nom: String in DecorDeLaVille.ELEMENTS:
		_dessin_des_batiments.atlas.ajouter(BatimentsDeLaCarte.PREFIXE_DU_DECOR + nom, DecorDeLaVille.image(nom))
	_dessin_des_batiments.atlas.construire()

	# Des rochers flottent dans le vide, derrière tout le reste.
	_rochers = RochersFlottants.new(Affichage.taille_du_monde(ville.carte.largeur, ville.carte.hauteur))
	add_child(_rochers)
	# Le Colosse du Roi (REGLES.md, 17.3) sur son îlot, au bord de la carte.
	colosse = ColosseSurLaCarte.new(Affichage.taille_du_monde(ville.carte.largeur, ville.carte.hauteur))
	add_child(colosse)
	colosse.changer(ville.etages_du_colosse)
	# La falaise sous la carte ne change jamais : cuite une seule fois, à part des carreaux du sol.
	_vue_de_la_falaise = _creer_une_vue_cuite()
	_calque(func(calque: Node2D) -> void: DecorDuSol.falaise(calque, _ville.carte.largeur, _ville.carte.hauteur), _vue_de_la_falaise)
	_creer_les_carreaux_du_sol()
	# G4 : le fleuve tombe en cascade dans le vide là où il touche un bord du bas.
	_cascade = Cascade.new(ville.carte)
	add_child(_cascade)
	_eau = _calque(_dessiner_l_eau)
	_eau.material = ShaderDuSol.materiau_du_fleuve(_texture_du_masque, _bruit, ville.carte.largeur, ville.carte.hauteur)
	(_eau.material as ShaderMaterial).set_shader_parameter("lumiere", _texture_de_lumiere)
	(_eau.material as ShaderMaterial).set_shader_parameter("lumiere_avant", _texture_de_lumiere)
	# De temps en temps, une âme perdue remonte du fleuve.
	ames_du_fleuve = AmesDuFleuve.new(ville)
	add_child(ames_du_fleuve)
	passeur = Passeur.new(ville.carte)
	add_child(passeur)
	_vue_des_contours = _creer_une_vue_cuite()
	_contours = _calque(_dessiner_les_contours, _vue_des_contours)
	# Étape 2 : la nappe de lumière au sol (chaude dans un quartier vivant, sombre dans un quartier froid).
	_nappe = _calque(_dessiner_la_nappe)
	_nappe.material = CarteDeLumiere.materiau_de_la_nappe(_texture_de_lumiere, _bruit, ville.carte.largeur, ville.carte.hauteur)
	_nappe.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	# La brume dérive sur le sol, et chaque bâtiment éclaire la terre autour de lui. Étape 2 : elle
	# recule devant les quartiers éclairés et entre dans les quartiers froids.
	_brume = _creer_la_brume(0.012, COULEUR_DE_LA_BRUME_BASSE_DEBUT, COULEUR_DE_LA_BRUME_BASSE_FIN)
	_brume.material = CarteDeLumiere.materiau_de_la_brume(_texture_de_lumiere, _brume.position,
			ville.carte.largeur, ville.carte.hauteur, 0.85, 0.8, 0.2, 0.6, Vector3(0.14, 0.0, 0.0))
	add_child(_brume)
	_lueurs = _calque(_dessiner_les_lueurs)
	_lueurs.material = Affichage.materiau_additif()
	# Les traces des imprévus (brûlure, gravats, terre mouillée) et le halo des cases touchées :
	# au sol, sous les bâtiments.
	_traces = _calque(_dessiner_les_traces)
	# Session « jouable » : les quartiers illuminés (REGLES.md, 21.5) brillent au sol, sous les bâtiments.
	_quartiers = _calque(_dessiner_les_quartiers)
	# Les âmes errantes flottent au ras des chemins : dessinées avant les bâtiments, elles sont
	# cachées par ceux qui se tiennent devant elles.
	ames = AmesErrantes.new(ville)
	ames.lumiere = lumiere
	add_child(ames)
	decor = DecorDeLaVille.calculer(ville.carte, lumiere.etats)
	decor.merge(DecorDeLaVille.rochers(ville.carte))
	# Fin de l'étape 3 : un palais par quartier est dessiné en monument (pur affichage).
	Affichage.designer_les_palais_signatures(_ville.carte)
	_dessin_des_batiments.preparer(_ville, _ordre, decor, lumiere)
	_decor_eclaire = _decor_et_jardins()
	_batiments = _calque(func(calque: Node2D) -> void:
		_dessin_des_batiments.dessiner(calque, effets, survol if outil_apercu == "" else Vector2i(-1, -1)))
	# Les sprites sont lissés ; ni le sol, ni les particules, ni les textes ne changent.
	_batiments.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# Étape 2 : les fenêtres des maisons prennent la couleur de leur état (CarteDeLumiere.CODE_DES_FENETRES).
	_batiments.material = CarteDeLumiere.materiau_des_fenetres()
	_lampes = _calque(_dessiner_les_lampes)
	# Et le « phare » de chaque quartier illuminé, une colonne de lumière dorée au-dessus de son centre.
	_phares = _calque(_dessiner_les_phares)
	_phares.material = Affichage.materiau_additif()
	_lampes.material = Affichage.materiau_additif()
	_lampes.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	fumees = Fumees.new(ville)
	fumees.lumiere = lumiere
	add_child(fumees)
	fumees.rafraichir()
	_malediction = _calque(_dessiner_la_malediction)

	effets = EffetsDeLaCarte.new(ville)
	add_child(effets)

	_brume_haute = _creer_la_brume(0.007, Color(0.42, 0.52, 0.56, 0.0), Color(0.42, 0.52, 0.56, 0.11), 41)
	# Étape 2 : la brume haute porte la profondeur (épaisse au loin et hors de la carte, légère sur la
	# ville éclairée).
	_brume_haute.material = CarteDeLumiere.materiau_de_la_brume(_texture_de_lumiere, _brume_haute.position,
			ville.carte.largeur, ville.carte.hauteur, 0.9, 0.3, 0.7, 1.2, Vector3(0.14, 0.18, 0.3))
	add_child(_brume_haute)
	_brume_des_terres = _calque(_dessiner_la_brume_des_terres)
	_lucioles = _creer_les_lucioles()
	add_child(_lucioles)
	_placer_les_lucioles()

	meteo = Meteo.new(Affichage.taille_du_monde(ville.carte.largeur, ville.carte.hauteur))
	add_child(meteo)
	chauves_souris = ChauvesSouris.new(Affichage.taille_du_monde(ville.carte.largeur, ville.carte.hauteur))
	add_child(chauves_souris)
	arrivee_des_ames = ArriveeDesAmes.new(ville)
	add_child(arrivee_des_ames)
	# Session « jouable » (G8) : les âmes qui attendent une maison, au début de la partie.
	add_child(AmesEnAttente.new(ville))
	# Mission 2 : l'onde de lumière d'un palier atteint.
	onde_du_palier = OndeDuPalier.new()
	add_child(onde_du_palier)

	_marques = _calque(_dessiner_les_marques)
	_marques.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	chiffres = ChiffresFlottants.new()
	add_child(chiffres)


## Les vues cuites s'agrandissent d'un facteur : on le règle une fois dans l'arbre (le moteur
## ne connaît le canevas d'une vue qu'à ce moment-là).
func _ready() -> void:
	for vue in [_vue_des_contours, _vue_de_la_falaise]:
		(vue as SubViewport).canvas_transform = Transform2D.IDENTITY.scaled(Vector2.ONE * FACTEUR_DE_LA_TEXTURE_DU_SOL)
	for carreau in _carreaux_du_sol:
		(carreau["vue"] as SubViewport).canvas_transform = _cadrage_du_carreau(carreau["zone"])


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


## Découpe le sol en carreaux, chacun avec sa texture cuite : la terre (un polygone lu par le shader du sol)
## et le décor de ses cases.
func _creer_les_carreaux_du_sol() -> void:
	var monde := Affichage.taille_du_monde(_ville.carte.largeur, _ville.carte.hauteur)
	var taille := Vector2(ceilf(monde.x / CARREAUX_DU_SOL.x), ceilf(monde.y / CARREAUX_DU_SOL.y))
	var materiau := ShaderDuSol.materiau(_texture_du_masque, _bruit, _ville.carte.largeur, _ville.carte.hauteur)
	for j in CARREAUX_DU_SOL.y:
		for i in CARREAUX_DU_SOL.x:
			var zone := Rect2(Vector2(i, j) * taille, taille)
			var dehors := zone.grow(MARGE_DES_CARREAUX)
			var vue := SubViewport.new()
			vue.size = Vector2i(ceili(dehors.size.x * FACTEUR_DE_LA_TEXTURE_DU_SOL), ceili(dehors.size.y * FACTEUR_DE_LA_TEXTURE_DU_SOL))
			vue.transparent_bg = true
			vue.disable_3d = true
			vue.render_target_update_mode = SubViewport.UPDATE_ONCE
			add_child(vue) # son cadrage est posé dans _ready (avant, la vue n'a pas encore de canevas)
			# L'image n'affiche que la zone du carreau (sans sa marge), à la taille du monde.
			var image := Sprite2D.new()
			image.texture = vue.get_texture()
			image.centered = false
			image.region_enabled = true
			image.region_rect = Rect2(Vector2.ONE * MARGE_DES_CARREAUX * FACTEUR_DE_LA_TEXTURE_DU_SOL, zone.size * FACTEUR_DE_LA_TEXTURE_DU_SOL)
			image.position = zone.position
			image.scale = Vector2.ONE / FACTEUR_DE_LA_TEXTURE_DU_SOL
			image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			add_child(image)
			var terrain := _calque(_dessiner_le_terrain, vue)
			terrain.material = materiau
			# Les cases dont le décor peut toucher ce carreau (calculées une fois : la carte ne change pas de taille).
			var proche := zone.grow(MARGE_DES_CARREAUX + Affichage.TAILLE_CASE * CASES_TOUCHEES_AUTOUR)
			var cellules: Array[Vector2i] = []
			for y in _ville.carte.hauteur:
				for x in _ville.carte.largeur:
					if proche.has_point(Affichage.centre_sol(x, y)):
						cellules.append(Vector2i(x, y))
			var sol := _calque(func(calque: Node2D) -> void: _dessiner_le_sol(calque, cellules), vue)
			_carreaux_du_sol.append({"vue": vue, "zone": zone, "sol": sol, "image": image})


## Ce que voit la texture d'un carreau : sa zone du monde, marge comprise, agrandie du facteur.
func _cadrage_du_carreau(zone: Rect2) -> Transform2D:
	var f := FACTEUR_DE_LA_TEXTURE_DU_SOL
	return Transform2D(0.0, Vector2(f, f), 0.0, -zone.grow(MARGE_DES_CARREAUX).position * f)


## Les textures cuites du sol, une par carreau (pour les tests et les outils).
func vues_du_sol() -> Array[SubViewport]:
	var vues: Array[SubViewport] = []
	for carreau in _carreaux_du_sol:
		vues.append(carreau["vue"])
	return vues


## L'échelle du bâtiment debout de chaque case (0 sans bâtiment debout) : la tache d'ancrage du sol la suit.
func _echelles_par_case() -> PackedFloat32Array:
	var echelles := PackedFloat32Array()
	echelles.resize(_classes.size())
	for i in _cases_a_lueur.size():
		var p := _cases_a_lueur[i]
		echelles[p.y * _ville.carte.largeur + p.x] = _echelles_a_lueur[i]
	return echelles


## Refait les carreaux du sol touchés par ce qui a changé depuis la dernière fois.
## (Les contours du bord de la carte ne changent jamais : ils ne sont cuits qu'une fois.)
func _recuire_si_besoin() -> void:
	# Le masque change aussi quand un abri de brume devient une tombe-maison (la terre
	# retournée disparaît), sans que la sorte de sol de la case change.
	var masque := MasqueDuSol.fabriquer(_ville.carte)
	var donnees_du_masque := masque.get_data()
	var echelles := _echelles_par_case()
	if _classes == _classes_cuites and echelles == _echelles_cuites_par_case and donnees_du_masque == _masque_cuit:
		return
	var tout := _classes_cuites.size() != _classes.size() or _masque_cuit.size() != donnees_du_masque.size()
	var zones: Array[Rect2] = []
	if not tout:
		var largeur := _ville.carte.largeur
		var octets := donnees_du_masque.size() / maxi(1, _classes.size())
		for index in _classes.size():
			var change := _classes[index] != _classes_cuites[index] or echelles[index] != _echelles_cuites_par_case[index]
			if not change:
				for k in octets:
					if donnees_du_masque[index * octets + k] != _masque_cuit[index * octets + k]:
						change = true
						break
			if change:
				var coins := Affichage.losange(index % largeur, index / largeur)
				var rect := Rect2(coins[0], Vector2.ZERO).expand(coins[1]).expand(coins[2]).expand(coins[3])
				zones.append(rect.grow(Affichage.TAILLE_CASE * CASES_TOUCHEES_AUTOUR))
	_classes_cuites = _classes.duplicate()
	_echelles_cuites_par_case = echelles
	if donnees_du_masque != _masque_cuit:
		_masque = masque
		_texture_du_masque.update(masque)
	_masque_cuit = donnees_du_masque
	for carreau in _carreaux_du_sol:
		var a_refaire := tout
		if not a_refaire:
			var zone_du_carreau: Rect2 = (carreau["zone"] as Rect2).grow(MARGE_DES_CARREAUX)
			for z in zones:
				if z.intersects(zone_du_carreau):
					a_refaire = true
					break
		if a_refaire and not _carreaux_en_attente.has(carreau):
			_carreaux_en_attente.append(carreau)
	# La toute première cuisson se fait d'un coup (sinon on verrait le vide quelques images).
	_recuire_des_carreaux_en_attente(_carreaux_en_attente.size() if tout else CARREAUX_RECUITS_PAR_IMAGE)


func _recuire_des_carreaux_en_attente(combien: int) -> void:
	for i in mini(combien, _carreaux_en_attente.size()):
		var carreau: Dictionary = _carreaux_en_attente.pop_front()
		(carreau["sol"] as Node2D).queue_redraw()
		(carreau["vue"] as SubViewport).render_target_update_mode = SubViewport.UPDATE_ONCE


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
		# de l'oubli, blanc glacé du souvenir, braise des gardiens) et déborde sur le sol.
		var c := ReglesCarte.lire_case(_ville.carte, p.x, p.y)
		var centre := Affichage.centre_sol(p.x, p.y)
		var etat := lumiere.etat(p)
		if etat != "":
			# Étape 2 : une habitation n'a de flaque que tiède (petite) ou allumée (pleine, ambre).
			var flaque: Vector2 = CarteDeLumiere.FLAQUE_DE_L_ETAT[etat]
			if flaque.y <= 0.0:
				continue
			var r := Vector2(Affichage.TAILLE_CASE, Affichage.HAUTEUR_CASE) * flaque.x
			var teinte: Color = CarteDeLumiere.LAMPE_DE_L_ETAT[etat]
			calque.draw_texture_rect(texture, Rect2(centre - r, r * 2.0), false, Color(teinte, flaque.y * FORCE_MAXIMALE_DES_LUEURS))
			continue
		if c.est_a_l_arret():
			continue
		var rayon := Vector2(Affichage.TAILLE_CASE, Affichage.HAUTEUR_CASE) * 1.25
		calque.draw_texture_rect(texture, Rect2(centre - rayon, rayon * 2.0), false, Color(couleur_de_la_lampe(c), 0.26 * FORCE_MAXIMALE_DES_LUEURS))
	for p in _decor_eclaire:
		var element: Dictionary = _decor_eclaire[p]
		var teinte_du_decor: Color = DecorDeLaVille.ELEMENTS[element["nom"]]["lumiere"]
		if teinte_du_decor.a <= 0.0:
			continue
		# La flaque au sol, sous la flamme (une lanterne pend sur le côté de son poteau). Étape 2 : elle
		# suit la lumière du quartier (basse dans un quartier froid).
		var flamme := DecorDeLaVille.flamme(p, element)
		var pied := Vector2(flamme.x, DecorDeLaVille.pied(p, element).y)
		var rayon := Vector2(Affichage.TAILLE_CASE, Affichage.HAUTEUR_CASE) * 0.75
		var force := lumiere.force_d_une_lampe_du_decor(p)
		calque.draw_texture_rect(texture, Rect2(pied - rayon, rayon * 2.0), false,
				Color(teinte_du_decor, 0.32 * FORCE_MAXIMALE_DES_LUEURS * force * force))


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
			var jardin := DecorDeLaVille.jardin_devant(c, Vector2i(x, y), lumiere.etat(Vector2i(x, y)))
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
	var temps := HorlogeDuDecor.secondes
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
		var teinte := Color(couleur_de_la_lampe(c), 1.0)
		var etat := lumiere.etat(p)
		if etat != "":
			# Étape 2 : la lampe aux fenêtres dit l'état de la maison (rien, faible et froide, ambre, ambre plein).
			teinte = CarteDeLumiere.LAMPE_DE_L_ETAT[etat]
			if teinte.a <= 0.0:
				continue
		# Retour du test des 5 secondes v5 (15/11) : le puits turquoise d'un quartier délaissé brillait autant qu'au
		# milieu d'une ville vivante et se lisait comme un signe de vie. Comme les lanternes du décor (D6), la lueur
		# d'un service s'éteint en braise quand son quartier est froid (rien ne change dans un quartier servi).
		var vie_du_quartier := 1.0 if etat != "" else lumiere.force_d_une_lampe_du_decor(p)
		calque.draw_texture_rect(texture, Rect2(ou - Vector2(rayon, rayon), Vector2(rayon, rayon) * 2.0), false,
				Color(teinte, 0.31 * teinte.a * vacille * (0.6 + 0.4 * force) * vie_du_quartier))
		if etat == CarteDeLumiere.ALLUMEE:
			# 10 §4 : une maison allumée a une lampe à la porte (un point ambre vif, au pied de la façade).
			var porte := Vector2(rect.get_center().x + rect.size.x * 0.12, rect.end.y - rect.size.y * 0.1)
			var petit := rect.size.x * 0.11
			calque.draw_texture_rect(texture, Rect2(porte - Vector2(petit, petit), Vector2(petit, petit) * 2.0), false,
					Color(1.0, 0.72, 0.36, 0.85 * vacille))
	for p in _decor_eclaire:
		var element: Dictionary = _decor_eclaire[p]
		var definition: Dictionary = DecorDeLaVille.ELEMENTS[element["nom"]]
		var teinte_du_decor: Color = definition["lumiere"]
		if teinte_du_decor.a <= 0.0:
			continue
		var graine := float(absi(hash(p)) % 1000)
		var vacille := 0.75 + 0.15 * sin(temps * 2.3 + graine) + 0.1 * sin(temps * 7.1 + graine * 2.3)
		var r := DecorDeLaVille.rect(p, element)
		var ou := DecorDeLaVille.flamme(p, element)
		var rayon := r.size.y * 0.32
		calque.draw_texture_rect(texture, Rect2(ou - Vector2(rayon, rayon), Vector2(rayon, rayon) * 2.0), false,
				Color(teinte_du_decor, 0.75 * vacille * lumiere.force_d_une_lampe_du_decor(p)))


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
	# Étape 2 : des points d'émission (les cases éclairées), placés par _placer_les_lucioles.
	e.emission_shape = CPUParticles2D.EMISSION_SHAPE_POINTS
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


## Étape 2 : les lucioles naissent sur les cases éclairées (lumière > 0,3, 10 §7), et quelques-unes
## dans la lande, de loin en loin. Plus la ville a de quartiers vivants, plus elles sont nombreuses.
func _placer_les_lucioles() -> void:
	if _lucioles == null:
		return
	var monde := Affichage.taille_du_monde(_ville.carte.largeur, _ville.carte.hauteur)
	var points := PackedVector2Array()
	for y in _ville.carte.hauteur:
		for x in _ville.carte.largeur:
			var p := Vector2i(x, y)
			var l := lumiere.lumiere_de(p)
			var h := absi(hash(Vector3i(x, y, 91)))
			# Une case éclairée prend une luciole selon sa lumière ; la lande, une case sur cent environ.
			if (l > 0.3 and h % 100 < int(l * 100.0)) or (l <= 0.05 and h % 100 < 1):
				points.append(Affichage.centre_sol(x, y) - monde / 2.0)
	if points.is_empty():
		points.append(Vector2.ZERO)
	_lucioles.emission_points = points
	var eclairees := 0
	for v in lumiere.lumiere:
		if v > 0.3:
			eclairees += 1
	_lucioles.amount = clampi(LUCIOLES_DANS_LA_LANDE + int(eclairees * LUCIOLES_PAR_CASE_ECLAIREE), LUCIOLES_DANS_LA_LANDE, LUCIOLES_AU_PLUS)


## Les coins d'une image carrée, posés sur les coins du losange (haut, droite,
## bas, gauche) : l'image du sol est ainsi « couchée » dans la case.
const UV_DU_LOSANGE := [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]


## Un losange plein et son contour (aperçu, sélection…).
## Nouvelles terres (REGLES.md, 23) : une brume sombre et froide sur chaque case d'une terre pas encore achetée, plus
## épaisse loin de la ville (au bord de la carte) qu'au ras du cœur ; un léger grain la rend moins plate.
func _dessiner_la_brume_des_terres(calque: Node2D) -> void:
	if not ReglesTerres.a_des_terres(_ville):
		return
	var cote := _ville.carte.largeur
	var anneau := DonneesTerres.LARGEUR_DE_L_ANNEAU
	for y in cote:
		for x in cote:
			if not ReglesTerres.est_scellee(_ville, x, y):
				continue
			# 1 au ras du cœur, `anneau` au bord de la carte.
			var profondeur := maxi(maxi(anneau - x, x - (cote - anneau - 1)), maxi(anneau - y, y - (cote - anneau - 1)))
			var epaisseur := lerpf(0.40, 0.68, clampf(float(profondeur - 1) / float(anneau - 1), 0.0, 1.0))
			var grain := float((x * 73 + y * 151) % 7) / 7.0 * 0.06
			calque.draw_colored_polygon(Affichage.losange_retreci(x, y, -0.6), Color(0.13, 0.16, 0.18, epaisseur + grain))


func _losange(calque: Node2D, p: Vector2i, remplissage: Color, contour: Color, epaisseur: float, marge: float = 0.0) -> void:
	var points := Affichage.losange_retreci(p.x, p.y, marge)
	if remplissage.a > 0.0:
		calque.draw_colored_polygon(points, remplissage)
	points.append(points[0])
	calque.draw_polyline(points, contour, epaisseur)


## Redessine tout, d'après l'état actuel de la ville, et lance les animations
## de ce qui a changé (construction, montée de niveau, feu…).
## La lumière a-t-elle changé dans la première moitié du rafraîchissement ? (La seconde replace les lucioles.)
var _la_lumiere_a_change := false


## Relit toute la ville et met la carte à jour. En deux moitiés (2026-11-21) : le mois étalé de la scène
## les fait sur deux images, pour qu'aucune ne fige l'écran ; partout ailleurs, les deux d'un coup.
func rafraichir() -> void:
	rafraichir_debut()
	rafraichir_fin()


## Première moitié : les sortes de sol, la lumière, le décor et les bâtiments.
func rafraichir_debut() -> void:
	rafraichir_debut_lumiere()
	rafraichir_debut_batiments()


## Session « jouable » (G10) : la première moitié elle-même en deux temps, pour une pose étalée sur plus d'images :
## d'abord les sortes de sol, la lumière et le décor…
## Vrai entre rafraichir_debut_lumiere et rafraichir_debut_batiments (pose ou mois étalés).
var _batiments_a_preparer := false


func rafraichir_debut_lumiere() -> void:
	_batiments_a_preparer = true
	var terres := ",".join(_ville.terres_achetees)
	if terres != _terres_dessinees and _brume_des_terres != null:
		_terres_dessinees = terres
		_brume_des_terres.queue_redraw()
	_couverture_du_service_montre = PackedByteArray()
	colosse.changer(_ville.etages_du_colosse)
	var maudites_avant := _cases_maudites.duplicate()
	_calculer_les_classes()
	# 11.2 (2026-11-18) : un bâtiment à la fois, parfois pendant qu'un autre est encore maudit. Chaque nouveau
	# bâtiment maudit a sa frappe : le Passeur reparaît face à lui, puis frappe de sa lanterne.
	var nouvelles: Array[Vector2i] = []
	for p in _cases_maudites:
		if not maudites_avant.has(p):
			nouvelles.append(p)
	if not nouvelles.is_empty():
		_cases_frappees = nouvelles
		_debut_de_la_malediction = HorlogeDuDecor.secondes + Passeur.DELAI_AVANT_LA_FRAPPE
		passeur.apparaitre(nouvelles)
	elif not _il_y_a_une_malediction and not maudites_avant.is_empty():
		passeur.lever_la_malediction()
	_melange_avant_de_preparer = _melange_de_lumiere
	# (Une lumière changée par une pose dont l'étalement a été interrompu n'est pas oubliée : voir les lucioles.)
	_la_lumiere_a_change = _calculer_la_lumiere() or _la_lumiere_a_change
	decor = DecorDeLaVille.calculer(_ville.carte, lumiere.etats)
	decor.merge(DecorDeLaVille.rochers(_ville.carte))
	_decor_eclaire = _decor_et_jardins()


## … puis la préparation du dessin des bâtiments (à appeler après rafraichir_debut_lumiere).
func rafraichir_debut_batiments() -> void:
	_batiments_a_preparer = false
	# Les teintes d'avant sont lues au point où en est le fondu (preparer), puis le nouveau fondu part
	# de zéro (_calculer_la_lumiere l'a remis à 0 si la lumière a changé).
	_dessin_des_batiments.melange = _melange_avant_de_preparer
	# Fin de l'étape 3 : un palais par quartier est dessiné en monument (pur affichage).
	Affichage.designer_les_palais_signatures(_ville.carte)
	_dessin_des_batiments.preparer(_ville, _ordre, decor, lumiere)
	_dessin_des_batiments.melange = _melange_de_lumiere
	_batiments.queue_redraw()
	_lampes.queue_redraw()


## Seconde moitié : les fumées, le sol recuit, les effets et les âmes.
## `redessiner_les_batiments` : false quand le calque des bâtiments vient d'être redessiné par
## rafraichir_debut_batiments (pose étalée, G10) ; une animation en cours le redessine de toute façon à chaque image.
func rafraichir_fin(redessiner_les_batiments: bool = true) -> void:
	rafraichir_fin_sol_et_effets()
	rafraichir_fin_ames_et_calques(redessiner_les_batiments)


## Session « jouable » (G10) : la seconde moitié en deux temps (pose étalée) : les fumées, le sol et les effets…
func rafraichir_fin_sol_et_effets() -> void:
	fumees.lumiere = lumiere
	fumees.rafraichir()
	if vue_des_besoins:
		_etats_des_maisons = VueDesBesoins.etats(_ville)
	_recuire_si_besoin()
	effets.synchroniser()


## … puis les âmes et le redessin des calques.
func rafraichir_fin_ames_et_calques(redessiner_les_batiments: bool = true) -> void:
	ames.lumiere = lumiere
	ames.rafraichir()
	if _la_lumiere_a_change:
		_placer_les_lucioles()
		_la_lumiere_a_change = false
	ames_du_fleuve.rafraichir()
	arrivee_des_ames.rafraichir()
	# Le fleuve ne déborde plus, mais il se trouble tant que la malédiction dure.
	ames_du_fleuve.agite = _il_y_a_une_malediction
	(_eau.material as ShaderMaterial).set_shader_parameter("agitation", 1.0 if _il_y_a_une_malediction else 0.0)
	for calque in [_eau, _lueurs, _traces, _quartiers, _batiments, _malediction, _marques, _lampes, _phares]:
		if calque == _batiments and not redessiner_les_batiments:
			continue
		(calque as Node2D).queue_redraw()


## Partie d'apprentissage (retour de testeur du 2026-11-24) : les cases où poser ce que l'étape demande. Elles
## brillent en turquoise et pulsent ; le reste de la carte refuse la pose (ReglesTuto.pose_permise).
var cases_du_tuto: Array[Vector2i] = []


func _dessiner_les_cases_du_tuto(calque: Node2D) -> void:
	# Un retour au joueur : il pulse même en pause (horloge réelle).
	var pouls := 0.5 + 0.5 * sin(Time.get_ticks_msec() / 1000.0 * 4.0)
	var halo := Affichage.disque_flou(64)
	var t := Affichage.TAILLE_CASE
	for p in cases_du_tuto:
		var centre := Affichage.centre_sol(p.x, p.y)
		calque.draw_texture_rect(halo, Rect2(centre - Vector2(t * 0.8, t * 0.4), Vector2(t * 1.6, t * 0.8)), false,
				Color(Affichage.HUD_ACTIF, 0.25 + 0.25 * pouls))
		_losange(calque, p, Color(Affichage.HUD_ACTIF, 0.18 + 0.17 * pouls), Color(Affichage.HUD_ACTIF, 0.6 + 0.4 * pouls), 2.0, 1.0)


## Entoure ces cases jusqu'au prochain appel (les imprévus du mois).
func montrer_les_cases(cases: Array[Vector2i]) -> void:
	_cases_a_montrer = cases


## Seules les marques (sélection, aperçu) ont changé.
func rafraichir_les_marques() -> void:
	_marques.queue_redraw()


## Le côté des images des bâtiments (sprites carrés de 256 px).
const COTE_DES_IMAGES_DE_BATIMENTS: float = 256.0


## Fige ou relance la vie du décor (retour de testeur du 2026-11-24 : en pause, tout s'arrête). Les nœuds qui
## bougent image par image (âmes, fumées, météo, chauves-souris, Passeur, rochers, Colosse, cascade, lucioles,
## flammes des feux) sont mis en sommeil ; le reste lit HorlogeDuDecor. Les retours au joueur (sélection,
## chiffres, anneau d'une pose, onde d'un palier) continuent.
func figer_le_decor(fige: bool) -> void:
	HorlogeDuDecor.fige = fige
	var mode := Node.PROCESS_MODE_DISABLED if fige else Node.PROCESS_MODE_INHERIT
	for noeud: Node in [ames, ames_du_fleuve, passeur, fumees, meteo, chauves_souris, arrivee_des_ames,
			colosse, _rochers, _cascade, _lucioles]:
		if noeud != null:
			noeud.process_mode = mode
	if effets != null:
		effets.figer_les_flammes(fige)


## Combien de pixels de l'écran fait une unité du monde (zoom de la caméra et taille de la fenêtre).
func echelle_a_l_ecran() -> float:
	if _batiments == null or not _batiments.is_inside_tree():
		return 1.0
	return _batiments.get_global_transform_with_canvas().get_scale().x * get_viewport().get_final_transform().get_scale().x


## Pour les captures de contrôle seulement (outils/capture_palais.gd) : impose une page de l'atlas (-1 : au choix
## du zoom, comme dans le jeu), pour comparer la vue large avec et sans images lointaines.
var page_imposee: int = -1


## La page de l'atlas utilisée en ce moment (0 : originale ; 1, 2 : images lointaines). Pour les captures.
func page_des_batiments() -> int:
	return _dessin_des_batiments.page


func _process(_delta: float) -> void:
	if not _carreaux_en_attente.is_empty():
		_recuire_des_carreaux_en_attente(CARREAUX_RECUITS_PAR_IMAGE)
	# Les lampes vacillent, chacune à son rythme : 20 fois par seconde suffit à l'œil (carte pleine :
	# près de mille lampes, les redessiner à chaque image coûtait ~2 ms).
	_attente_des_lampes -= _delta
	if _attente_des_lampes <= 0.0:
		_attente_des_lampes = 0.05
		_lampes.queue_redraw()
		# Les phares des quartiers illuminés respirent au même rythme.
		_phares.queue_redraw()
	# Fin de l'étape 3 : de loin, les bâtiments sont dessinés avec les images lointaines (les pages
	# réduites de l'atlas) ; on ne redessine que lorsque la page change.
	var page := AtlasDesImages.niveau_pour(COTE_DES_IMAGES_DE_BATIMENTS, Affichage.COTE_DU_SPRITE * echelle_a_l_ecran())
	if page_imposee >= 0:
		page = page_imposee
	if page != _dessin_des_batiments.page:
		_dessin_des_batiments.page = page
		_batiments.queue_redraw()
	# Les bâtiments en feu vacillent et ceux qui montent de niveau rebondissent :
	# il faut alors les redessiner à chaque image.
	if effets.a_des_batiments_animes():
		_batiments.queue_redraw()
	# Étape 2 : la lumière d'un quartier qui change s'allume ou s'éteint en fondu.
	if _melange_de_lumiere < 1.0:
		_melange_de_lumiere = minf(1.0, _melange_de_lumiere + _delta / CarteDeLumiere.DUREE_DU_FONDU)
		_appliquer_le_melange()
		# Les bâtiments aussi passent en fondu : le calque est redessiné pendant le fondu seulement
		# (mesuré sur une carte pleine : ≈ +2 ms par image, pendant 1,6 s). Pas entre la lumière et la préparation des
		# bâtiments (pose étalée) : leurs fiches d'avant donneraient une teinte fausse pendant une image.
		if not _batiments_a_preparer:
			_dessin_des_batiments.melange = _melange_de_lumiere
			_batiments.queue_redraw()
	# La brume avance doucement ; les lueurs au sol respirent.
	# La brume épaissit quand la météo l'annonce (transition douce).
	var brume_voulue := 2.6 if meteo.sorte == "brume" else 1.0
	_brume.self_modulate.a = move_toward(_brume.self_modulate.a, brume_voulue, _delta * 0.5)
	# Le décor s'arrête en pause (HorlogeDuDecor) : la brume aussi.
	var pas_du_decor := HorlogeDuDecor.pas(_delta)
	var region := _brume.region_rect
	region.position += Vector2(4.0, 1.2) * pas_du_decor
	_brume.region_rect = region
	var haute := _brume_haute.region_rect
	haute.position += Vector2(-2.2, 0.6) * pas_du_decor
	_brume_haute.region_rect = haute
	_brume_haute.self_modulate.a = _brume.self_modulate.a
	_lueurs.modulate.a = (0.85 + 0.15 * sin(HorlogeDuDecor.secondes * 1.4)) * force_des_lueurs / FORCE_MAXIMALE_DES_LUEURS
	# Les traces s'effacent avec le temps de jeu, les halos pulsent.
	if effets.a_des_traces() or not _cases_a_montrer.is_empty():
		_traces.queue_redraw()
	# La sélection pulse : on redessine les marques tant qu'il y en a une.
	if case_choisie.x >= 0 or not _zones_recentes.is_empty() or not cases_du_tuto.is_empty():
		_marques.queue_redraw()
	# Les runes, les volutes et la flamme de la malédiction bougent sans cesse.
	if _il_y_a_une_malediction:
		_malediction.queue_redraw()
		# La frappe attend que le Passeur ait reparu face aux jardins (le fondu suit les images, pas l'horloge).
		var maintenant := HorlogeDuDecor.secondes
		if _debut_de_la_malediction > maintenant and not passeur.pret_a_frapper():
			_debut_de_la_malediction = maxf(_debut_de_la_malediction, maintenant + 0.3)


## Étape 2 : relit les états des habitations et refait la petite image de lumière (un pixel par case).
func _calculer_la_lumiere() -> bool:
	# La couverture des services, calculée une fois pour la lumière et pour les quartiers illuminés.
	var couverture := ReglesRayons.couverture_de_la_ville(_ville)
	lumiere = CarteDeLumiere.calculer(_ville, couverture)
	var illumines_avant := _quartiers_illumines(quartiers)
	var premier_calcul := quartiers.is_empty()
	quartiers = ReglesQuartiers.bilan(_ville, couverture)
	# Un quartier qui vient de s'illuminer le dit au-dessus de lui (pas au premier calcul : chargement d'une partie).
	if not premier_calcul and chiffres != null:
		var annonces := 0
		for q in _quartiers_illumines(quartiers):
			# Trois au plus d'un coup (au-delà, un nuage de textes illisible).
			if not illumines_avant.has(q) and annonces < 3:
				annonces += 1
				var milieu := q * DonneesQuartiers.COTE + Vector2i.ONE * (DonneesQuartiers.COTE / 2)
				chiffres.ajouter("Quartier illuminé !", COULEUR_DU_PHARE, Affichage.centre_sol(milieu.x, milieu.y) + Vector2(0, -Affichage.TAILLE_CASE * 2.0))
	var image := lumiere.image()
	if _texture_de_lumiere == null:
		_texture_de_lumiere = ImageTexture.create_from_image(image)
		_texture_de_lumiere_avant = ImageTexture.create_from_image(image)
		_image_de_lumiere = image
		_image_de_lumiere_avant = image
		return true
	if _image_de_lumiere.get_data() == image.get_data():
		return false
	var ancienne := _image_de_lumiere
	# Le fondu part de ce qui est affiché en ce moment (un fondu interrompu reprend où il en est).
	if _melange_de_lumiere < 1.0:
		var affichee := _image_de_lumiere_avant.duplicate() as Image
		affichee.blend_rect(_image_avec_opacite(ancienne, _melange_de_lumiere), Rect2i(Vector2i.ZERO, ancienne.get_size()), Vector2i.ZERO)
		ancienne = affichee
	_image_de_lumiere_avant = ancienne
	_image_de_lumiere = image
	_texture_de_lumiere_avant.update(ancienne)
	_texture_de_lumiere.update(image)
	_melange_de_lumiere = 0.0
	_appliquer_le_melange(true)
	return true


static func _image_avec_opacite(image: Image, opacite: float) -> Image:
	var copie := image.duplicate() as Image
	for y in copie.get_height():
		for x in copie.get_width():
			var c := copie.get_pixel(x, y)
			copie.set_pixel(x, y, Color(c, opacite))
	return copie


## Pendant le fondu, seule la part (un nombre) change à chaque image ; les deux textures, elles, ne
## sont données qu'une fois au début (les renvoyer à chaque image coûtait ≈ 60 ms par image, mesuré).
func _appliquer_le_melange(avec_les_textures: bool = false) -> void:
	for noeud in [_nappe, _brume, _brume_haute, _eau]:
		if noeud != null and noeud.material != null:
			var m := noeud.material as ShaderMaterial
			if avec_les_textures:
				m.set_shader_parameter("lumiere_avant", _texture_de_lumiere_avant)
			m.set_shader_parameter("melange", _melange_de_lumiere)


## La nappe de lumière : le losange de toute la carte ; son shader lit la carte de lumière.
func _dessiner_la_nappe(calque: Node2D) -> void:
	var coins := ShaderDuSol.losange_de_la_carte(_ville.carte.largeur, _ville.carte.hauteur)
	calque.draw_colored_polygon(coins, Color.WHITE, PackedVector2Array(UV_DU_LOSANGE), _blanc)


## Toute la terre de la carte en un seul polygone ; le shader du sol y peint le sable des
## chemins et la terre retournée d'après le masque.
func _dessiner_le_terrain(calque: Node2D) -> void:
	var coins := ShaderDuSol.losange_de_la_carte(_ville.carte.largeur, _ville.carte.hauteur)
	calque.draw_colored_polygon(coins, Color.WHITE, PackedVector2Array(UV_DU_LOSANGE), _blanc)


## Le décor posé sur la terre : herbe, fleurs, os, cristaux, rochers, et de rares détails
## dans le sable des chemins. Le fond lui-même est dessiné par _dessiner_le_terrain.
## `cellules` : les cases proches du carreau dessiné (leur décor peut déborder un peu sur lui), de haut en bas.
func _dessiner_le_sol(calque: Node2D, cellules: Array[Vector2i]) -> void:
	# Tout est d'abord rassemblé, puis dessiné en quelques appels : un maillage pour les
	# formes et quelques lots de traits.
	var decor := DecorDuSol.Lot.new()
	var fins := DecorDuSol.Traits.new()
	var noirs := DecorDuSol.Traits.new()
	var os_noirs := DecorDuSol.Traits.new()
	var os_pales := DecorDuSol.Traits.new()
	var steles := DecorDuSol.Lot.new()
	var contours_des_steles := DecorDuSol.Traits.new()
	for cellule in cellules:
		var x := cellule.x
		var y := cellule.y
		var classe := _classe_du_sol(x, y)
		var h := absi(hash(Vector3i(x, y, 99)))
		if classe == DonneesCarte.TERRAIN_EAU:
			continue
		if classe == DonneesMaisons.NIVEAU_LE_PLUS_BAS:
			DecorDuSol.stele(steles, contours_des_steles, x, y)
			continue
		if classe == Affichage.TERRAIN_ROCHER:
			# Nuit 4 : le rocher est un dessin peint (DecorDeLaVille.rochers) ; au sol, une tache de terre sombre l'ancre.
			decor.polygone(Affichage.tache_d_ancrage(Affichage.centre_sol(x, y), Affichage.TAILLE_CASE * 0.4, h), Affichage.COULEUR_ROCHER_OMBRE.darkened(0.45))
			continue
		if classe == DonneesBatiments.BATIMENT_ROUTE:
			DecorDuSol.detail_du_sable(decor, os_noirs, os_pales, x, y)
			continue
		if classe == "herbe" and ReglesCarte.lire_case(_ville.carte, x, y).batiment == Case.AUCUN_BATIMENT:
			DecorDuSol.motif(fins, x, y, Affichage.COULEUR_TERRE_MOTIF)
			DecorDuSol.vegetation(decor, fins, os_noirs, os_pales, x, y, h)

	_ancrer_les_batiments(decor, cellules)
	# Les maillages doivent rester référencés : le dessin n'en garde que l'identifiant.
	var maillage_du_sol := decor.maillage()
	calque.draw_mesh(maillage_du_sol, null)
	fins.dessiner(calque, 0.5)
	noirs.dessiner(calque, 0.7)
	os_noirs.dessiner(calque, 1.7)
	os_pales.dessiner(calque, 1.0)
	# Les stèles par-dessus le décor (elles sont debout), avec leur fin contour noir.
	var maillage_des_steles := steles.maillage()
	calque.draw_mesh(maillage_des_steles, null)
	calque.set_meta("maillages", [maillage_du_sol, maillage_des_steles])
	contours_des_steles.dessiner(calque, 0.4)


## Sous chaque bâtiment debout, une tache de terre aux bords irréguliers et deux ou trois
## cailloux : il sort du sol au lieu d'être une boîte posée dessus. Cuit avec le sol (rien ne
## bouge) ; sa taille suit celle du dessin (le sol est recuit quand une maison change de niveau).
func _ancrer_les_batiments(decor: DecorDuSol.Lot, cellules: Array[Vector2i]) -> void:
	var t := Affichage.TAILLE_CASE
	var echelles := _echelles_cuites_par_case if _echelles_cuites_par_case.size() == _classes.size() else _echelles_par_case()
	for p in cellules:
		var taille := echelles[p.y * _ville.carte.largeur + p.x]
		if taille <= 0.0:
			continue
		var centre := Affichage.centre_sol(p.x, p.y)
		var graine := absi(hash(p))
		decor.polygone(Affichage.tache_d_ancrage(centre, t * 0.45 * taille, graine), Affichage.COULEUR_TERRE_RETOURNEE)
		# Étape 1 : un socle neutre (la couleur est réservée au sens : la lampe et la lueur). Seuls
		# les services (santé, culture, sécurité) gardent un liseré de leur couleur autour de la dalle.
		var case_du_socle := ReglesCarte.lire_case(_ville.carte, p.x, p.y)
		var categorie_du_socle := DecorDeLaVille.categorie_de_la_case(case_du_socle)
		if Affichage.CATEGORIES_A_LISERE.has(categorie_du_socle):
			decor.polygone(Affichage.losange_retreci(p.x, p.y, 2.2), couleur_de_la_lampe(case_du_socle).darkened(0.55))
		else:
			decor.polygone(Affichage.losange_retreci(p.x, p.y, 2.2), Affichage.COULEUR_SOCLE.lightened(0.12))
		decor.polygone(Affichage.losange_retreci(p.x, p.y, 3.6), Affichage.COULEUR_SOCLE)
		for k in 2 + graine % 2:
			var angle := TAU * float(absi(hash(Vector2i(graine, 20 + k))) % 100) / 100.0
			var caillou := centre + Vector2(cos(angle) * t * 0.42 * taille, sin(angle) * t * 0.21 * taille)
			decor.polygone(DecorDuSol.petit_losange(caillou, 0.8), Affichage.COULEUR_ROCHER_OMBRE)
			decor.polygone(DecorDuSol.petit_losange(caillou - Vector2(0.15, 0.2), 0.5), Affichage.COULEUR_ROCHER)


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
				_echelles_a_lueur.append(Affichage.echelle_de_la_case(c, Vector2i(x, y)))
			var classe := String(c.terrain)
			# (« mois_d_inondation » est le nom interne de la malédiction du Passeur : la case reste de la terre.)
			if c.mois_d_inondation > 0 and c.batiment != Case.AUCUN_BATIMENT:
				_il_y_a_une_malediction = true
				_cases_maudites.append(Vector2i(x, y))
				_echelles_maudites.append(Affichage.echelle_de_la_case(c, Vector2i(x, y)))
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


## La malédiction du Passeur (elle remplace le débordement du fleuve, décision de Max du
## 2026-11-11). Par-dessus chaque jardin maudit : un cercle de runes qui tourne au sol, des volutes
## sombres qui montent, et une petite flamme froide qui flotte au-dessus. Au moment où la
## malédiction tombe, un trait de lumière descend du ciel sur chaque jardin (la lanterne du Passeur).
const COULEUR_DE_LA_MALEDICTION := Color(0.62, 0.42, 1.0)
const DUREE_DE_LA_FRAPPE: float = 1.6


func _dessiner_la_malediction(calque: Node2D) -> void:
	var temps := HorlogeDuDecor.secondes
	var frappe := (temps - _debut_de_la_malediction) / DUREE_DE_LA_FRAPPE
	var halo := Affichage.disque_flou(32)
	var t := Affichage.TAILLE_CASE
	for i in _cases_maudites.size():
		var p := _cases_maudites[i]
		var vient_d_etre_frappee := _cases_frappees.has(p)
		# Le Passeur n'a pas encore frappé ce bâtiment (il reparaît face à lui) : rien ne se voit encore.
		if vient_d_etre_frappee and frappe < 0.0:
			continue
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
		# La frappe (2026-11-18) : un trait de lumière violette part de la lanterne du Passeur et retombe en
		# arc sur le jardin, puis un anneau s'élargit au sol. (Sans fleuve, il tombe du ciel.)
		if vient_d_etre_frappee and frappe >= 0.0 and frappe < 1.0:
			var chute := clampf(frappe / 0.35, 0.0, 1.0)
			var force := 1.0 - frappe
			var depart := passeur.lanterne() if passeur.en_route() else sol + Vector2(0, -t * 6.0)
			var sommet := depart.lerp(sol, 0.5) + Vector2(0, -t * (1.5 + 0.02 * depart.distance_to(sol)))
			var arc := PackedVector2Array()
			for k in 25:
				var u := chute * k / 24.0
				arc.append(depart.lerp(sommet, u).lerp(sommet.lerp(sol, u), u))
			calque.draw_polyline(arc, Color(COULEUR_DE_LA_MALEDICTION, 0.35 * force), 4.5, true)
			calque.draw_polyline(arc, Color(0.85, 0.75, 1.0, 0.85 * force), 1.4, true)
			if chute >= 1.0:
				var onde := (frappe - 0.35) / 0.65
				calque.draw_set_transform(sol, 0.0, Vector2(1.0, 0.5))
				calque.draw_arc(Vector2.ZERO, t * (0.3 + 0.9 * onde), 0.0, TAU, 36, Color(0.85, 0.75, 1.0, 0.8 * (1.0 - onde)), 1.2, true)
				calque.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


## Montre ou cache la vue des besoins.
func basculer_la_vue_des_besoins() -> void:
	vue_des_besoins = not vue_des_besoins
	_etats_des_maisons = VueDesBesoins.etats(_ville) if vue_des_besoins else {}
	if not vue_des_besoins:
		service_montre = ""
	_marques.queue_redraw()


## Session « jouable » (J2.3) : la vue d'un service. Les cases qu'il couvre sont teintées, les maisons habitées qui
## ne l'ont pas sont cerclées de rouge. "" : aucun. Lecture seule de ReglesRayons.couverture_de_la_ville.
var service_montre: String = ""


func montrer_le_service(service: String) -> void:
	service_montre = service
	_couverture_du_service_montre = PackedByteArray()
	if service != "" and not vue_des_besoins:
		basculer_la_vue_des_besoins()
		service_montre = service
	_marques.queue_redraw()


## La couverture du service montré, gardée jusqu'au prochain rafraîchissement de la carte (les marques se redessinent
## souvent : survol, sélection).
var _couverture_du_service_montre := PackedByteArray()


func _dessiner_la_couverture_du_service(calque: Node2D) -> void:
	if _couverture_du_service_montre.is_empty():
		_couverture_du_service_montre = ReglesRayons.couverture_de_la_ville(_ville)[service_montre]
	var couverture := _couverture_du_service_montre
	var largeur := _ville.carte.largeur
	for index in couverture.size():
		@warning_ignore("integer_division")
		var p := Vector2i(index % largeur, index / largeur)
		var c := _ville.carte.cases[index]
		if couverture[index] != 0:
			calque.draw_colored_polygon(Affichage.losange_retreci(p.x, p.y, 1.0), Color(Affichage.HUD_ACTIF, 0.16))
		elif ReglesQuartiers.est_habitee(c):
			_losange(calque, p, Color(Affichage.ETAT_DANGER, 0.22), Color(Affichage.ETAT_DANGER, 0.9), 1.5, 1.0)


## Nuit 5 : les marques des dangers, toujours visibles (sans ouvrir de vue) : { case: sorte }.
## Sortes : MARQUE_EAU (habitation sans eau), MARQUE_MALADIE (exposée à la maladie), MARQUE_RUINE (bâtiment détruit
## à reconstruire). La scène les donne (lues dans la simulation) ; ici, seulement le dessin.
const MARQUE_EAU: String = "eau"
const MARQUE_MALADIE: String = "maladie"
const MARQUE_RUINE: String = "ruine"
var marques_des_dangers: Dictionary = {}


func montrer_les_dangers(marques: Dictionary) -> void:
	if marques == marques_des_dangers:
		return
	marques_des_dangers = marques
	_marques.queue_redraw()


func _dessiner_les_marques_des_dangers(calque: Node2D) -> void:
	for p: Vector2i in marques_des_dangers:
		var sorte := String(marques_des_dangers[p])
		var c := ReglesCarte.lire_case(_ville.carte, p.x, p.y)
		var centre: Vector2
		if sorte == MARQUE_RUINE:
			# Le sol de la ruine, cerné de rouge, et la marque juste au-dessus.
			_losange(calque, p, Color(Affichage.ETAT_DANGER, 0.12), Color(Affichage.ETAT_DANGER, 0.5), 1.0, 1.0)
			centre = Affichage.centre_sol(p.x, p.y) + Vector2(0, -9)
		elif c.maison != null:
			var rect := Affichage.rect_debout(p.x, p.y, Affichage.echelle_de_la_case(c, p))
			var haut := Affichage.haut_visible_du_sprite(Affichage.dessin(c.maison.niveau, p.x, p.y))
			centre = Vector2(rect.get_center().x, rect.position.y + rect.size.y * haut - 5.0)
		else:
			continue
		var fond := Color("3d8fe0")
		if sorte == MARQUE_MALADIE:
			fond = Color("9a62e0")
		elif sorte == MARQUE_RUINE:
			fond = Affichage.ETAT_DANGER
		calque.draw_circle(centre + Vector2(0, 0.7), 4.4, Color(0, 0, 0, 0.55))
		calque.draw_circle(centre, 4.2, Color(1, 1, 1, 0.9))
		calque.draw_circle(centre, 3.5, fond)
		var blanc := Color(1, 1, 1, 0.95)
		match sorte:
			MARQUE_EAU:
				calque.draw_colored_polygon(PackedVector2Array([centre + Vector2(0, -2.6), centre + Vector2(1.5, 0.2),
						centre + Vector2(1.2, 1.4), centre + Vector2(0, 2.0), centre + Vector2(-1.2, 1.4), centre + Vector2(-1.5, 0.2)]), blanc)
			MARQUE_MALADIE:
				calque.draw_rect(Rect2(centre + Vector2(-0.6, -2.2), Vector2(1.2, 4.4)), blanc)
				calque.draw_rect(Rect2(centre + Vector2(-2.2, -0.6), Vector2(4.4, 1.2)), blanc)
			MARQUE_RUINE:
				calque.draw_rect(Rect2(centre + Vector2(-0.6, -2.4), Vector2(1.2, 3.0)), blanc)
				calque.draw_rect(Rect2(centre + Vector2(-0.6, 1.2), Vector2(1.2, 1.2)), blanc)


## Une pastille de couleur au-dessus de chaque maison (vue des besoins).
func _dessiner_les_pastilles_des_besoins(calque: Node2D) -> void:
	for p in _etats_des_maisons:
		var c := ReglesCarte.lire_case(_ville.carte, p.x, p.y)
		if c.maison == null:
			continue
		var rect := Affichage.rect_debout(p.x, p.y, Affichage.echelle_de_la_case(c, p))
		var haut := Affichage.haut_visible_du_sprite(Affichage.dessin(c.maison.niveau, p.x, p.y))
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
	if not cases_du_tuto.is_empty():
		_dessiner_les_cases_du_tuto(calque)
	_dessiner_les_quartiers_presque_illumines(calque)
	if not _zones_recentes.is_empty():
		_dessiner_les_zones_recentes(calque)
	if service_montre != "":
		_dessiner_la_couverture_du_service(calque)
	if vue_des_besoins:
		_dessiner_les_pastilles_des_besoins(calque)
	elif not marques_des_dangers.is_empty():
		_dessiner_les_marques_des_dangers(calque)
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
	# Nuit 5 : la même image que le bâtiment aura une fois posé ici (sa variante dépend de la case), à la même
	# taille ; avant, l'aperçu montrait toujours l'image de base (Max : « la fontaine n'est pas celle construite »).
	var nom := Affichage.dessin(outil_apercu, case_visee.x, case_visee.y)
	var image: Texture2D = _images[nom] if _images.has(nom) else _images[outil_apercu]
	var taille := Affichage.echelle_du_dessin(outil_apercu)
	calque.draw_texture_rect(image, Affichage.rect_debout(case_visee.x, case_visee.y, taille), false, teinte)


## L'image d'une case : le niveau pour une habitation, sinon le bâtiment.
func _nom_de_l_image(c: Case) -> String:
	return c.maison.niveau if c.maison != null else c.batiment


# ─── Session « jouable » : les quartiers illuminés (REGLES.md, 21.5), lus dans la simulation ───

## Les quatre coins (haut, droite, bas, gauche) du grand losange d'un quartier.
func _coins_du_quartier(q: Vector2i) -> PackedVector2Array:
	var cote := DonneesQuartiers.COTE
	var x0 := q.x * cote
	var y0 := q.y * cote
	return PackedVector2Array([
		Affichage.losange(x0, y0)[0], Affichage.losange(x0 + cote - 1, y0)[1],
		Affichage.losange(x0 + cote - 1, y0 + cote - 1)[2], Affichage.losange(x0, y0 + cote - 1)[3],
	])


## Au sol : un voile doré et un liseré pour chaque quartier illuminé ; un liseré pointillé, discret, pour un quartier
## presque illuminé (il lui manque peu de maisons allumées).
func _dessiner_les_quartiers(calque: Node2D) -> void:
	for q: Dictionary in quartiers:
		var coins := _coins_du_quartier(q["quartier"])
		var ferme := coins.duplicate()
		ferme.append(coins[0])
		if q["illumine"]:
			# Nuit 5 : plus discret (Max : « le liseré est trop voyant, ça fait tache ») : un voile léger et un trait fin.
			calque.draw_colored_polygon(coins, Color(Affichage.HUD_OR, 0.05))
			calque.draw_polyline(ferme, Color(COULEUR_DU_PHARE, 0.35), 1.2, true)
		elif ReglesQuartiers.est_presque_illumine(q):
			# Presque : un liseré pointillé turquoise (la couleur de ce qu'on peut faire), au-dessus des toits.
			pass


## La lumière des phares : un or très pâle, presque blanc (plus clair que l'ambre des maisons allumées).
const COULEUR_DU_PHARE := Color("fff1c8")


## Le phare d'un quartier illuminé : une colonne de lumière douce au-dessus de son centre, qui respire lentement
## (repère dans la ville pleine, sans règle : pur décor).
func _dessiner_les_phares(calque: Node2D) -> void:
	var halo := Affichage.disque_flou(64)
	var t := Affichage.TAILLE_CASE
	var souffle := 0.8 + 0.2 * sin(HorlogeDuDecor.secondes * 1.3)
	for q: Dictionary in quartiers:
		if not q["illumine"]:
			continue
		var p: Vector2i = q["quartier"]
		var milieu := DonneesQuartiers.COTE / 2
		var pied := Affichage.centre_sol(p.x * DonneesQuartiers.COTE + milieu, p.y * DonneesQuartiers.COTE + milieu)
		# Un rayon de lumière pâle, plus haut que les toits (une ville pleine est déjà dorée : le phare doit être plus
		# clair qu'elle), puis une petite flamme au sommet, qui monte et descend doucement.
		var hauteur := t * 4.2
		calque.draw_texture_rect(halo, Rect2(pied - Vector2(t * 0.16, hauteur), Vector2(t * 0.32, hauteur + t * 0.2)), false,
				Color(COULEUR_DU_PHARE, 0.42 * souffle))
		calque.draw_texture_rect(halo, Rect2(pied - Vector2(t * 0.45, hauteur * 0.9), Vector2(t * 0.9, hauteur)), false,
				Color(COULEUR_DU_PHARE, 0.18 * souffle))
		var sommet := pied - Vector2(0, hauteur + t * 0.1 + 3.0 * sin(HorlogeDuDecor.secondes * 1.1 + p.x + p.y))
		calque.draw_texture_rect(halo, Rect2(sommet - Vector2(t * 0.5, t * 0.5), Vector2(t, t)), false, Color(COULEUR_DU_PHARE, 0.75 * souffle))
		calque.draw_texture_rect(halo, Rect2(sommet - Vector2(t * 0.18, t * 0.18), Vector2(t * 0.36, t * 0.36)), false, Color(1, 1, 1, 0.9))


## Au-dessus des toits : un liseré pointillé turquoise autour des quartiers presque illuminés (il leur manque une ou
## deux maisons allumées : le joueur peut agir).
func _dessiner_les_quartiers_presque_illumines(calque: Node2D) -> void:
	for q: Dictionary in quartiers:
		if not ReglesQuartiers.est_presque_illumine(q):
			continue
		var coins := _coins_du_quartier(q["quartier"])
		coins.append(coins[0])
		for i in 4:
			calque.draw_dashed_line(coins[i], coins[i + 1], Color(Affichage.HUD_ACTIF, 0.55), 1.5, 7.0, true)



## Les quartiers illuminés d'un bilan (leurs coordonnées de quartier).
static func _quartiers_illumines(bilan: Array[Dictionary]) -> Array[Vector2i]:
	var liste: Array[Vector2i] = []
	for q in bilan:
		if q["illumine"]:
			liste.append(q["quartier"])
	return liste
