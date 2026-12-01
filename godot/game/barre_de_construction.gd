class_name BarreDeConstruction
extends Control
## Le menu de construction (nuit 3, HUD compact, DESIGN_REFONTE.md §6).
##
## En bas, au milieu : une rangée d'onglets (icône + nom), un par catégorie, plus « Démolir ».
## Cliquer un onglet ouvre, juste sous lui, le **plateau** de ses bâtiments (miniature, nom,
## coût en or) ; flèches de défilement s'ils ne tiennent pas tous. Recliquer l'onglet referme
## le plateau. À gauche, la place de la mini-carte.
##
## Il n'y a pas de bouton « Valider » : un clic sur la carte pose le bâtiment en main ; pour les
## routes et les parcelles, glisser en trace plusieurs. Le bouton « Retour », qui défait la
## dernière action, est en haut.

signal outil_change
## La souris passe sur un bouton du menu : le texte de son infobulle, et où il est.
signal survol_commence(texte: String, rect: Rect2)
signal survol_fini
## Le joueur clique un bâtiment encore sous cadenas (REGLES.md, 18) : la scène explique comment l'ouvrir.
signal batiment_ferme_touche(batiment: String)

## L'outil « démolir ». Sinon, l'outil est un bâtiment, ou "" (rien en main).
const DEMOLIR: String = "demolir"
const AUCUN_OUTIL: String = ""

const MARGE: float = 3.0
const ECART: float = 3.0
## La place laissée à gauche pour la mini-carte et ses boutons.
const LARGEUR_RESERVEE_A_GAUCHE: float = 146.0
const HAUTEUR_ONGLET: float = 17.0
## 2026-11-24 (termes simples) : 74 → 86, pour que « Nourriture » tienne dans son onglet.
const LARGEUR_ONGLET: float = 86.0
const HAUTEUR_PLATEAU: float = 47.0
const LARGEUR_CARTE: float = 112.0
## La miniature, à gauche du nom dans chaque carte du plateau.
const COTE_MINIATURE: float = 32.0
const LARGEUR_FLECHE: float = 15.0

var TEXTE_DEMOLIR: String = "Démolir (touche X)\nUn clic sur un bâtiment le rase.\nUn clic sur un rocher le déblaie (%d or) : on peut bâtir dessus.\n« Retour » (Ctrl+Z) le remet." % DonneesCarte.COUT_DU_DEBLAIEMENT

var _plateau: Panel
var _boutons_categorie: Dictionary = {}
var _boutons_batiment: Dictionary = {}
var _couts: Dictionary = {}
var _noms: Dictionary = {}
var _bouton_demolir: Bouton
## Les bâtiments sous cadenas (lu dans la simulation par rafraichir_les_cadenas), et le texte de leur bulle.
var _fermes: Dictionary = {}
var _infobulles: Dictionary = {}
## Le petit cadenas dessiné de chaque carte (CadenasDessine), visible tant que le bâtiment est fermé.
var _cadenas: Dictionary = {}
## Audit PC : les bâtiments qui viennent de s'ouvrir et n'ont pas encore été survolés (un point d'or).
var _nouveaux: Dictionary = {}
var _points: Dictionary = {}
var _fleche_gauche: Bouton
var _fleche_droite: Bouton
var _categorie_ouverte: String = ""
## Le premier bâtiment montré dans le plateau (défilement).
var _debut: int = 0
var outil: String = AUCUN_OUTIL
var _taille_ecran := Vector2(853, 480)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Le plateau arrête la souris : un clic entre deux cartes ne vise pas la carte cachée dessous.
	_plateau = Panel.new()
	var style := ThemeHud.panneau(true)
	_plateau.add_theme_stylebox_override("panel", style)
	add_child(_plateau)

	for categorie in DonneesBatiments.CATEGORIES:
		var cat: String = categorie
		var bouton := Bouton.new(DonneesBatiments.NOM_DE_LA_CATEGORIE[cat], func() -> void: _ouvrir_la_categorie(cat))
		bouton.onglet().icone_a_gauche(ThemeHud.icone(cat), 14)
		_boutons_categorie[cat] = bouton
		var point_de_l_onglet := PointNouveau.new()
		bouton.add_child(point_de_l_onglet)
		_points[cat] = point_de_l_onglet
		add_child(bouton)

		for id in DonneesBatiments.batiments_de_la_categorie(cat):
			var batiment: String = id
			var definition: Dictionary = DonneesBatiments.BATIMENTS[batiment]
			var carte := Bouton.new("", func() -> void:
				if _fermes.get(batiment, false):
					batiment_ferme_touche.emit(batiment)
				else:
					_choisir(batiment))
			# Une carte : la miniature à gauche, le nom (deux lignes) et le coût en or à droite.
			var miniature := ThemeHud.image_d_icone(Affichage.miniature_du_menu(batiment), COTE_MINIATURE)
			miniature.position = Vector2(2, (HAUTEUR_PLATEAU - 6.0 - COTE_MINIATURE) / 2.0)
			carte.add_child(miniature)
			var nom := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE)
			nom.text = String(definition["nom"])
			nom.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			nom.add_theme_constant_override("line_spacing", -2)
			# Deux lignes au plus (le nom complet est dans la bulle) : jamais par-dessus le prix.
			nom.max_lines_visible = 2
			nom.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			nom.position = Vector2(COTE_MINIATURE + 4.0, 1.0)
			nom.size = Vector2(LARGEUR_CARTE - COTE_MINIATURE - 7.0, 26.0)
			carte.add_child(nom)
			_noms[batiment] = nom
			var cout := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_OR)
			cout.text = "%d or" % definition["cout"]
			cout.position = Vector2(COTE_MINIATURE + 4.0, HAUTEUR_PLATEAU - 6.0 - 15.0)
			cout.size = Vector2(LARGEUR_CARTE - COTE_MINIATURE - 7.0, 13.0)
			carte.add_child(cout)
			_couts[batiment] = cout
			# Le cadenas, dans le coin bas droit de la miniature (montré par rafraichir_les_cadenas).
			var cadenas := CadenasDessine.new()
			cadenas.position = miniature.position + Vector2(COTE_MINIATURE - CadenasDessine.COTE, COTE_MINIATURE - CadenasDessine.COTE)
			carte.add_child(cadenas)
			_cadenas[batiment] = cadenas
			_boutons_batiment[batiment] = carte
			var point := PointNouveau.new()
			carte.add_child(point)
			_points[batiment] = point
			# Survolé une fois : il n'est plus « nouveau ».
			carte.mouse_entered.connect(func() -> void:
				if _nouveaux.erase(batiment):
					_montrer_les_points())
			_brancher_l_infobulle(carte, description(batiment))
			add_child(carte)

	_bouton_demolir = Bouton.new("Démolir", func() -> void: _choisir(DEMOLIR))
	_bouton_demolir.onglet().icone_a_gauche(ThemeHud.icone("demolir"), 14)
	_brancher_l_infobulle(_bouton_demolir, TEXTE_DEMOLIR)
	add_child(_bouton_demolir)

	_fleche_gauche = Bouton.new("", func() -> void: _defiler(-1)).en_rond("gauche")
	_fleche_droite = Bouton.new("", func() -> void: _defiler(1)).en_rond("droite")
	add_child(_fleche_gauche)
	add_child(_fleche_droite)

	_montrer_les_batiments()


## Ce qu'on sait d'un bâtiment avant de le poser, tiré de data/ : prix,
## entretien, service et rayon, travailleurs. `ville` (facultatif) : les frais suivent sa difficulté (REGLES.md 21.1).
static func description(id: String, ville: Ville = null) -> String:
	var definition: Dictionary = DonneesBatiments.BATIMENTS[id]
	var lignes: Array[String] = ["%s · %d or" % [definition["nom"], definition["cout"]]]
	if definition["entretien"] > 0:
		var frais: int = definition["entretien"] if ville == null else ReglesDifficulte.frais(ville, int(definition["entretien"]))
		lignes.append("Frais : %d or par mois" % frais)
	if definition["service"] != null and definition["rayon"] != null:
		lignes.append("Apporte : %s, à %d cases" % [DonneesServices.NOM_DU_SERVICE[definition["service"]], definition["rayon"]])
	if id == DonneesBatiments.BATIMENT_FERME:
		lignes.append("Produit %d de nourriture par mois (s'il y a un grenier)" % DonneesEconomie.PRODUCTION_DUNE_FERME)
	elif id == DonneesBatiments.BATIMENT_GRENIER:
		lignes.append("Stocke jusqu'à %d de nourriture" % DonneesEconomie.CAPACITE_DUN_GRENIER)
	if definition["travailleurs"] > 0:
		lignes.append("Travailleurs : %d" % definition["travailleurs"])
	if ReglesTrace.est_en_serie(id):
		lignes.append("Glissez sur la carte pour en poser plusieurs.")
	return "\n".join(lignes)


func _brancher_l_infobulle(bouton: Bouton, texte: String) -> void:
	bouton.mouse_entered.connect(func() -> void:
		# La bulle d'une carte du plateau se pose au-dessus des onglets (elle ne les cache pas).
		var rect := bouton.get_global_rect()
		if _plateau.visible and rect.position.y >= _plateau.get_global_rect().position.y:
			var haut: float = (_boutons_categorie[DonneesBatiments.CATEGORIES[0]] as Bouton).get_global_rect().position.y
			rect = Rect2(rect.position.x, haut, rect.size.x, rect.end.y - haut)
		survol_commence.emit(String(_infobulles.get(bouton, texte)), rect))
	bouton.mouse_exited.connect(func() -> void: survol_fini.emit())


## Hauteur occupée en bas de l'écran : les onglets, plus le plateau s'il est ouvert.
func hauteur_occupee() -> float:
	return MARGE + HAUTEUR_ONGLET + (HAUTEUR_PLATEAU if _categorie_ouverte != "" else 0.0)


## Le rectangle disponible pour les onglets et le plateau (à droite de la mini-carte).
func _zone(taille_ecran: Vector2) -> Rect2:
	var gauche := LARGEUR_RESERVEE_A_GAUCHE
	return Rect2(gauche, 0, taille_ecran.x - gauche - MARGE, taille_ecran.y)


## Range les onglets et le plateau pour la taille d'écran actuelle.
func placer(taille_ecran: Vector2) -> void:
	_taille_ecran = taille_ecran
	position = Vector2.ZERO
	size = taille_ecran
	var zone := _zone(taille_ecran)
	var bas := taille_ecran.y - MARGE

	# Le plateau (s'il est ouvert) est tout en bas ; les onglets posés dessus.
	var ouvert := _categorie_ouverte != ""
	var haut_plateau := bas - HAUTEUR_PLATEAU
	var y_onglets := (haut_plateau if ouvert else bas) - HAUTEUR_ONGLET

	var onglets: Array = []
	for cat in DonneesBatiments.CATEGORIES:
		onglets.append(_boutons_categorie[cat])
	onglets.append(_bouton_demolir)
	var largeur_onglets := onglets.size() * LARGEUR_ONGLET + (onglets.size() - 1) * ECART
	var x0 := zone.position.x + maxf(0.0, (zone.size.x - largeur_onglets) / 2.0)
	for i in onglets.size():
		(onglets[i] as Bouton).deplacer(x0 + i * (LARGEUR_ONGLET + ECART), y_onglets, LARGEUR_ONGLET, HAUTEUR_ONGLET)

	_plateau.visible = ouvert
	_fleche_gauche.visible = false
	_fleche_droite.visible = false
	if not ouvert:
		return

	var batiments := DonneesBatiments.batiments_de_la_categorie(_categorie_ouverte)
	var place := zone.size.x - 12.0
	var tient := int(floor((place + ECART) / (LARGEUR_CARTE + ECART)))
	var defile := batiments.size() > tient
	if defile:
		tient = int(floor((place - 2.0 * (LARGEUR_FLECHE + ECART) + ECART) / (LARGEUR_CARTE + ECART)))
	_debut = clampi(_debut, 0, maxi(0, batiments.size() - tient))
	var montres := mini(tient, batiments.size())
	var largeur_cartes := montres * LARGEUR_CARTE + (montres - 1) * ECART
	var largeur_plateau := largeur_cartes + 12.0 + (2.0 * (LARGEUR_FLECHE + ECART) if defile else 0.0)
	var xp := zone.position.x + (zone.size.x - largeur_plateau) / 2.0
	_plateau.position = Vector2(xp, haut_plateau)
	_plateau.size = Vector2(largeur_plateau, HAUTEUR_PLATEAU)

	var x := xp + 6.0
	if defile:
		_fleche_gauche.visible = true
		_fleche_gauche.deplacer(x, haut_plateau + (HAUTEUR_PLATEAU - LARGEUR_FLECHE * 1.6) / 2.0, LARGEUR_FLECHE, LARGEUR_FLECHE * 1.6)
		_fleche_gauche.rendre_disponible(_debut > 0)
		x += LARGEUR_FLECHE + ECART
	for i in batiments.size():
		var carte: Bouton = _boutons_batiment[batiments[i]]
		var montre := i >= _debut and i < _debut + montres
		carte.visible = montre
		if montre:
			carte.deplacer(x, haut_plateau + 3.0, LARGEUR_CARTE, HAUTEUR_PLATEAU - 6.0)
			x += LARGEUR_CARTE + ECART
	if defile:
		_fleche_droite.visible = true
		_fleche_droite.deplacer(x, haut_plateau + (HAUTEUR_PLATEAU - LARGEUR_FLECHE * 1.6) / 2.0, LARGEUR_FLECHE, LARGEUR_FLECHE * 1.6)
		_fleche_droite.rendre_disponible(_debut + montres < batiments.size())


func _defiler(sens: int) -> void:
	_debut += sens
	placer(_taille_ecran)


## Le coût passe en rouge quand le trésor ne suffit pas (simple comparaison de deux chiffres publics).
func marquer_les_prix(tresor: int) -> void:
	for id in _couts:
		if _fermes.get(id, false):
			continue
		var cout: Label = _couts[id]
		var trop_cher := tresor < int(DonneesBatiments.BATIMENTS[id]["cout"])
		cout.add_theme_color_override("font_color", Affichage.ETAT_DANGER if trop_cher else Affichage.HUD_OR)


## Y a-t-il une catégorie ouverte ?
func a_une_categorie_ouverte() -> bool:
	return _categorie_ouverte != ""


## Repose le bâtiment (ou la pioche) qu'on avait en main.
func reposer_l_outil() -> void:
	if outil != AUCUN_OUTIL:
		_choisir(outil)


## Referme la catégorie ouverte.
func fermer_la_categorie() -> void:
	if _categorie_ouverte != "":
		_ouvrir_la_categorie(_categorie_ouverte)


## Ouvre une catégorie, ou la referme si on reclique la même.
func _ouvrir_la_categorie(categorie: String) -> void:
	_categorie_ouverte = "" if _categorie_ouverte == categorie else categorie
	_debut = 0

	# Changer ou refermer une catégorie repose le bâtiment en main : sinon on
	# le garderait sans voir son bouton, et on poserait un temple en croyant
	# poser un puits.
	if outil != DEMOLIR:
		outil = AUCUN_OUTIL
		for cle in _boutons_batiment:
			(_boutons_batiment[cle] as Bouton).marquer_choisi(false)

	for cle in _boutons_categorie:
		(_boutons_categorie[cle] as Bouton).marquer_choisi(cle == _categorie_ouverte)
	_montrer_les_batiments()
	placer(_taille_ecran)
	if _categorie_ouverte != "":
		_faire_apparaitre_le_plateau()
	outil_change.emit()


## Le plateau apparaît en fondu (0,14 s) : on voit qu'il s'ouvre.
func _faire_apparaitre_le_plateau() -> void:
	if not is_inside_tree():
		return
	var elements: Array[Control] = [_plateau, _fleche_gauche, _fleche_droite]
	for cle in _boutons_batiment:
		elements.append(_boutons_batiment[cle])
	for e in elements:
		if not e.visible:
			continue
		# Un fondu seul (pas de déplacement : les zones de clic restent justes pendant l'animation).
		e.modulate.a = 0.0
		e.create_tween().tween_property(e, "modulate:a", 1.0, 0.14).set_ease(Tween.EASE_OUT)


## Choisir un bâtiment, ou le reposer si on retouche le même.
func _choisir(nouvel_outil: String) -> void:
	outil = AUCUN_OUTIL if outil == nouvel_outil else nouvel_outil

	if outil == DEMOLIR:
		_categorie_ouverte = ""
		for cle in _boutons_categorie:
			(_boutons_categorie[cle] as Bouton).marquer_choisi(false)
		_montrer_les_batiments()
		placer(_taille_ecran)

	_bouton_demolir.marquer_choisi(outil == DEMOLIR)
	for cle in _boutons_batiment:
		(_boutons_batiment[cle] as Bouton).marquer_choisi(cle == outil)
	outil_change.emit()


## N'affiche que les bâtiments de la catégorie ouverte.
func _montrer_les_batiments() -> void:
	var visibles: Array[String] = []
	if _categorie_ouverte != "":
		visibles = DonneesBatiments.batiments_de_la_categorie(_categorie_ouverte)
	for cle in _boutons_batiment:
		(_boutons_batiment[cle] as Bouton).visible = visibles.has(cle)


## Fait pulser ce qu'il faut cliquer : les boutons de ces bâtiments si leur catégorie est ouverte,
## sinon le bouton de la catégorie. `categorie` vide : plus rien ne pulse. Ne dit rien de plus que
## ce qu'on voit (aucune règle), c'est un guide pour le tutoriel.
func surligner(categorie: String, batiments: Array[String]) -> void:
	for cle in _boutons_categorie:
		(_boutons_categorie[cle] as Bouton).surligner(false)
	for cle in _boutons_batiment:
		(_boutons_batiment[cle] as Bouton).surligner(false)
	if categorie == "" or outil == DEMOLIR:
		return
	if _categorie_ouverte == categorie:
		for id in batiments:
			if _boutons_batiment.has(id) and id != outil:
				(_boutons_batiment[id] as Bouton).surligner(true)
	elif _boutons_categorie.has(categorie):
		(_boutons_categorie[categorie] as Bouton).surligner(true)


## Audit PC : ces bâtiments viennent de s'ouvrir ; un point d'or les signale (et leur onglet) jusqu'au survol.
func marquer_nouveaux(batiments: Array[String]) -> void:
	for id in batiments:
		if _boutons_batiment.has(id):
			_nouveaux[id] = true
	_montrer_les_points()


func est_nouveau(batiment: String) -> bool:
	return _nouveaux.has(batiment)


func _montrer_les_points() -> void:
	for id: String in _boutons_batiment:
		(_points[id] as PointNouveau).visible = _nouveaux.has(id)
	for categorie: String in _boutons_categorie:
		var un_nouveau := false
		for id in DonneesBatiments.batiments_de_la_categorie(categorie):
			if _nouveaux.has(id):
				un_nouveau = true
		(_points[categorie] as PointNouveau).visible = un_nouveau


## Les rectangles qui arrêtent la souris (pour ne pas viser la carte dessous).
func zones_occupees() -> Array[Rect2]:
	var zones: Array[Rect2] = []
	for cat in DonneesBatiments.CATEGORIES:
		zones.append((_boutons_categorie[cat] as Bouton).get_global_rect())
	zones.append(_bouton_demolir.get_global_rect())
	if _plateau.visible:
		zones.append(_plateau.get_global_rect())
	return zones


## Les cadenas (REGLES.md, section 18) : un bâtiment fermé est grisé, sa miniature porte un petit cadenas, sa carte
## dit ce qui l'ouvre et sa bulle comment y arriver ; une catégorie sans aucun bâtiment ouvert est grisée aussi
## (on peut l'ouvrir pour voir ce qui viendra).
func rafraichir_les_cadenas(ville: Ville) -> void:
	for id: String in _boutons_batiment:
		var ferme := not ReglesOuverture.est_ouvert(ville, id)
		_fermes[id] = ferme
		var carte: Bouton = _boutons_batiment[id]
		carte.modulate = Color(1, 1, 1, 0.45) if ferme else Color.WHITE
		(_cadenas[id] as CadenasDessine).visible = ferme
		var cout: Label = _couts[id]
		if ferme:
			cout.text = etiquette_du_cadenas(id)
			cout.add_theme_color_override("font_color", Affichage.HUD_TEXTE_DISCRET)
			_infobulles[carte] = "%s\n%s" % [comment_l_ouvrir(id), description(id, ville)]
		else:
			cout.text = "%d or" % DonneesBatiments.BATIMENTS[id]["cout"]
			_infobulles[carte] = description(id, ville)
	for categorie: String in _boutons_categorie:
		var tout_ferme := true
		for id in DonneesBatiments.batiments_de_la_categorie(categorie):
			if not _fermes.get(id, false):
				tout_ferme = false
		(_boutons_categorie[categorie] as Bouton).modulate = Color(1, 1, 1, 0.45) if tout_ferme else Color.WHITE


## Ce que dit la carte (grisée) d'un bâtiment fermé : ce qui l'ouvre, en deux ou trois mots, à la place du prix
## (2026-11-22, retour du testeur : « cadenas pas compris »). Avant : « Fermé », sans dire de quoi ça dépend.
## « Fermé : » n'y tient pas (la carte est étroite) : le cadenas dessiné le montre, la bulle l'écrit en toutes lettres.
static func etiquette_du_cadenas(batiment: String) -> String:
	var ouverture := ReglesOuverture.ouverture_de(batiment)
	if ouverture <= 1:
		return "1re habitation"
	return String(DonneesMaisons.NOM_DU_NIVEAU[DonneesOuverture.OUVERTURES[ouverture]["niveau"]])


## « S'ouvre dès votre première habitation » ou « S'ouvre quand une de vos habitations devient X ».
static func comment_l_ouvrir(batiment: String) -> String:
	var ouverture := ReglesOuverture.ouverture_de(batiment)
	if ouverture <= 1:
		return "Fermé : s'ouvre dès que vous avez posé une habitation."
	var niveau: String = DonneesOuverture.OUVERTURES[ouverture]["niveau"]
	return "Fermé : s'ouvre quand une de vos habitations devient « %s » (%d habitants).\n%s" % [
			DonneesMaisons.NOM_DU_NIVEAU[niveau], DonneesMaisons.HABITANTS_PAR_NIVEAU[niveau], ce_qu_il_faut_pour(niveau)]


## Ce qu'une habitation demande pour atteindre ce niveau (2026-11-21, retour du testeur : « cadenas
## gênants » ; il ne savait pas comment faire monter une habitation pour les ouvrir).
static func ce_qu_il_faut_pour(niveau: String) -> String:
	var morceaux: Array[String] = []
	if DonneesMaisons.ROUTE_EXIGEE[niveau]:
		morceaux.append("un chemin à %d cases ou moins" % DonneesMaisons.DISTANCE_MAX_AU_CHEMIN)
	for service: String in DonneesMaisons.SERVICES_EXIGES[niveau]:
		var nom: String = DonneesServices.NOM_DU_SERVICE[service]
		var batiments := Aide.batiments_du_service(service)
		morceaux.append("%s (%s)" % [nom, " ou ".join(batiments)] if not batiments.is_empty() else nom)
	if morceaux.is_empty():
		return ""
	return "Pour cela, il lui faut : %s." % ", ".join(morceaux)
