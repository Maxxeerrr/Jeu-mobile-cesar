class_name BatimentsDeLaCarte
extends RefCounted
## Le calque des bâtiments et du décor debout de la carte (sorti de dessin_de_la_carte.gd le
## 2026-11-11, sans rien changer au dessin). Quand la ville change, `preparer` calcule une
## « fiche » par case à dessiner ; `dessiner` rejoue ensuite ces fiches sans relire la ville
## (il est rappelé à chaque image pendant un incendie ou un rebond).

## Les mêmes images, plus celles du décor, réunies dans une seule texture : tout le calque des
## bâtiments est alors dessiné en quelques appels (voir AtlasDesImages).
var atlas := AtlasDesImages.new()
## Dans l'atlas, le nom d'une image de décor porte ce préfixe (pas de mélange avec un bâtiment).
const PREFIXE_DU_DECOR: String = "decor/"
## Les fiches des cases à dessiner, du fond de la carte vers l'avant.
var fiches: Array[Fiche] = []


## Une image debout prête à être dessinée (un élément de décor ou un jardin) : sa place dans
## l'atlas, son rectangle dans le monde et l'ovale de son ombre au sol.
class Pose:
	var region: Rect2
	var rect: Rect2
	var ombre: Rect2
	## Étape 2 : refroidi dans un quartier oublié (voir CarteDeLumiere.teinte_du_decor).
	var teinte := Color.WHITE

	func dessiner(calque: CanvasItem, texture: Texture2D, disque: Rect2, page: int) -> void:
		calque.draw_texture_rect_region(texture, ombre, disque, COULEUR_DE_L_OMBRE_D_UN_DECOR)
		calque.draw_texture_rect_region(texture, rect, AtlasDesImages.region_dans_la_page(region, page), teinte)


## Tout ce qu'il faut pour dessiner une case du calque des bâtiments, calculé une fois quand la
## ville change (voir preparer).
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
	## Étape 2 : la teinte affichée avant le dernier changement de lumière (le fondu va de l'une à l'autre).
	var teinte_avant := Color.WHITE
	var en_feu := false
	var est_un_jardin := false
	var jardin: Pose
	## Sans image : un bloc de couleur avec une lettre.
	var couleur_du_bloc := Color.GRAY
	var lettre: String = "?"



## Étape 2 : la part de la nouvelle teinte pendant un fondu de lumière (1 = fini), réglée par le dessin.
var melange: float = 1.0
## Fin de l'étape 3 : la page de l'atlas à utiliser (0 de près, 1 ou 2 de loin : images lointaines),
## réglée par le dessin selon la taille des bâtiments à l'écran (voir AtlasDesImages.niveau_pour).
var page: int = 0


## Dessine le calque : `effets` pour les feux et les rebonds, `case_survolee` mise en valeur (ou (-1, -1)).
func dessiner(calque: Node2D, effets: EffetsDeLaCarte, case_survolee: Vector2i) -> void:
	var texture: Texture2D = atlas.pages[page] if page < atlas.pages.size() else atlas.texture
	var disque := AtlasDesImages.region_dans_la_page(atlas.region(AtlasDesImages.DISQUE), page)
	# Rien ne bouge la plupart du temps : on ne demande les animations que s'il y en a.
	var anime := effets.a_des_batiments_animes()
	var teinte_des_jardins := effets.teinte_d_un_jardin()
	# D'abord toutes les ombres portées : la silhouette de chaque bâtiment, couchée au sol vers
	# l'avant-droite (la lune est derrière, à gauche). Dessinées avant tous les bâtiments, elles
	# ne passent jamais sur un mur.
	for f in fiches:
		if f.a_un_batiment and f.a_une_image:
			var cote := f.rect.size.x
			calque.draw_set_transform_matrix(Transform2D(Vector2.RIGHT, COUCHER_DE_L_OMBRE,
					Vector2(f.rect.get_center().x, f.rect.end.y - cote * 0.06)))
			calque.draw_texture_rect_region(texture, Rect2(-cote / 2.0, -cote, cote, cote),
					AtlasDesImages.region_dans_la_page(f.region, page), COULEUR_DE_L_OMBRE_PORTEE)
	calque.draw_set_transform_matrix(Transform2D.IDENTITY)
	# Les fiches sont déjà rangées du fond de la carte vers l'avant : ceux de devant cachent
	# le pied de ceux de derrière.
	for f in fiches:
		if f.decor != null:
			f.decor.dessiner(calque, texture, disque, page)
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
		var teinte := Color(f.teinte if melange >= 1.0 else f.teinte_avant.lerp(f.teinte, melange), opacite)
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
			calque.draw_texture_rect_region(texture, rect, AtlasDesImages.region_dans_la_page(f.region, page), teinte)
			if f.jardin != null:
				f.jardin.dessiner(calque, texture, disque, page)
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
func preparer(ville: Ville, ordre: Array[Vector2i], decor: Dictionary, lumiere: CarteDeLumiere = null) -> void:
	# Les teintes affichées jusqu'ici (au point où en est un fondu) : un bâtiment qui change d'état
	# part de là.
	var teintes_d_avant := {}
	for ancienne in fiches:
		if ancienne.a_un_batiment:
			teintes_d_avant[ancienne.case_] = ancienne.teinte_avant.lerp(ancienne.teinte, melange)
	fiches.clear()
	var t := Affichage.TAILLE_CASE
	var cases := ville.carte.cases
	var largeur := ville.carte.largeur
	for p in ordre:
		var c := cases[p.y * largeur + p.x]
		var a_un_decor := decor.has(p)
		var nom_image := ""
		var debout := false
		if c.batiment != Case.AUCUN_BATIMENT:
			nom_image = Affichage.dessin(c.maison.niveau if c.maison != null else c.batiment, p.x, p.y)
			# Chemins et parcelles sont à plat ; la stèle d'une parcelle est cuite avec le sol.
			debout = not (nom_image in Affichage.POSES_A_PLAT)
		if not a_un_decor and not debout:
			continue
		var f := Fiche.new()
		f.case_ = p
		if a_un_decor:
			f.decor = _pose(p, decor[p])
			if f.decor != null and lumiere != null:
				f.decor.teinte = lumiere.teinte_du_decor(p)
		fiches.append(f)
		if not debout:
			continue
		f.a_un_batiment = true
		# La taille du dessin suit le niveau d'une maison (G1).
		var taille := Affichage.echelle_de_la_case(c, p)
		f.rect = Affichage.rect_debout(p.x, p.y, taille)
		# L'ombre au sol, sous le bâtiment. La tache de terre du pied est cuite avec le sol
		# (DessinDeLaCarte._ancrer_les_batiments).
		var demi := Vector2(t * 0.42 * taille, t * 0.21 * taille)
		f.ombre = Rect2(Affichage.centre_sol(p.x, p.y) - demi, demi * 2.0)
		# Nuit 3 : le bâtiment prend un reflet de sa lampe : on lit sa catégorie à la couleur.
		# Étape 2 : une habitation prend la teinte de son état (refroidie si personne ne la sert) ; les autres
		# bâtiments, le reflet de leur lampe (ou le gris d'un bâtiment à l'arrêt).
		var etat := "" if lumiere == null else lumiere.etat(p)
		if etat != "":
			f.teinte = CarteDeLumiere.TEINTE_DE_L_ETAT[etat]
		else:
			f.teinte = Color(0.5, 0.5, 0.52) if c.est_a_l_arret() else Color.WHITE.lerp(DessinDeLaCarte.couleur_de_la_lampe(c), REFLET_DE_LA_LAMPE)
			# Retour du test des 5 secondes v5 (15/11) : l'eau turquoise d'un puits isolé dans un quartier délaissé
			# brillait comme dans une ville vivante. Un service s'assombrit d'un tiers au plus quand son quartier est
			# froid (sans passer sous le seuil « sombre » du calque des fenêtres : ses fenêtres restent turquoise).
			if lumiere != null and not c.est_a_l_arret():
				f.teinte *= lerpf(ASSOMBRI_DANS_LE_FROID, 1.0, lumiere.force_d_une_lampe_du_decor(p))
		f.teinte_avant = teintes_d_avant.get(p, f.teinte)
		if c.mois_d_inondation > 0:
			# Maudit par le Passeur (11.2) : le bâtiment se ternit et vire au violet.
			f.teinte = Color(0.5, 0.44, 0.66)
		f.en_feu = c.en_feu
		f.est_un_jardin = c.batiment == DonneesBatiments.BATIMENT_FERME
		f.a_une_image = atlas.contient(nom_image)
		if f.a_une_image:
			f.region = atlas.region(nom_image)
			# Nuit 3 : devant une maison modeste, un petit jardin (fleurs, banc, lanterne) sur le sol qui
			# reste visible : les îlots ne sont plus des murs.
			var jardin := DecorDeLaVille.jardin_devant(c, p, etat)
			if not jardin.is_empty():
				f.jardin = _pose(p, jardin)
				if f.jardin != null and lumiere != null:
					f.jardin.teinte = lumiere.teinte_du_decor(p)
		else:
			f.couleur_du_bloc = Color(Affichage.COULEUR_BATIMENT.get(c.batiment, Color.GRAY))
			f.lettre = Affichage.LETTRE_BATIMENT.get(c.batiment, "?")


## Un service dans un quartier froid garde au moins cette part de sa clarté (voir preparer).
const ASSOMBRI_DANS_LE_FROID: float = 0.68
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
func _pose(p: Vector2i, element: Dictionary) -> Pose:
	var nom: String = PREFIXE_DU_DECOR + element["nom"]
	if not atlas.contient(nom):
		return null
	var pose := Pose.new()
	pose.region = atlas.region(nom)
	pose.rect = DecorDeLaVille.rect(p, element)
	var demi := Vector2(pose.rect.size.x * 0.26, pose.rect.size.x * 0.26 * 0.45)
	pose.ombre = Rect2(DecorDeLaVille.pied(p, element) - demi, demi * 2.0)
	if element["miroir"]:
		# Retourné : une largeur négative ; Godot garde le bord gauche en place et retourne l'image.
		pose.rect = Rect2(pose.rect.position.x, pose.rect.position.y, -pose.rect.size.x, pose.rect.size.y)
	return pose
