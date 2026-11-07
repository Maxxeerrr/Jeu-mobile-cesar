class_name BarreDeConstruction
extends Control
## Le menu de construction, rangé par catégories
## (traduction de src/game/BarreDeConstruction.ts).
##
## En bas : une rangée de catégories et le bouton Démolir. Cliquer une
## catégorie ouvre ses bâtiments juste au-dessus.
##
## Ce rangement n'est pas décoratif : avec dix-neuf bâtiments, une seule
## rangée donnerait des boutons trop serrés.
##
## Il n'y a pas de bouton « Valider » : un clic sur la carte pose le bâtiment
## en main ; pour les routes et les parcelles, glisser en trace plusieurs.
## Le bouton « Retour », qui défait la dernière action, est dans la barre du
## haut. Son nom est volontairement sans rapport avec « Démolir ».

signal outil_change
## La souris passe sur un bouton du menu : le texte de son infobulle, et où il est.
signal survol_commence(texte: String, rect: Rect2)
signal survol_fini

## L'outil « démolir ». Sinon, l'outil est un bâtiment, ou "" (rien en main).
const DEMOLIR: String = "demolir"
const AUCUN_OUTIL: String = ""

const ECART: float = 2.0

const TEXTE_DEMOLIR: String = "Démolir\nUn clic sur un bâtiment le rase.\n« Retour » (Ctrl+Z) le remet."

var _fond_categories: Panel
var _fond_batiments: Panel
var _boutons_categorie: Dictionary = {}
var _boutons_batiment: Dictionary = {}
var _bouton_demolir: Bouton
var _categorie_ouverte: String = ""
var outil: String = AUCUN_OUTIL
var _taille_ecran := Vector2(640, 360)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Les fonds arrêtent la souris : un clic entre deux boutons ne vise pas
	# la carte cachée dessous.
	_fond_categories = Panel.new()
	_fond_categories.add_theme_stylebox_override("panel", Affichage.boite_de_barre(Affichage.COULEUR_FOND_BARRE, false))
	add_child(_fond_categories)
	_fond_batiments = Panel.new()
	_fond_batiments.add_theme_stylebox_override("panel", Affichage.boite_de_barre(Affichage.COULEUR_FOND_BARRE, false))
	add_child(_fond_batiments)

	for categorie in DonneesBatiments.CATEGORIES:
		var cat: String = categorie
		var bouton := Bouton.new(DonneesBatiments.NOM_DE_LA_CATEGORIE[cat], func() -> void: _ouvrir_la_categorie(cat))
		_boutons_categorie[cat] = bouton
		add_child(bouton)

		for id in DonneesBatiments.batiments_de_la_categorie(cat):
			var batiment: String = id
			var definition: Dictionary = DonneesBatiments.BATIMENTS[batiment]
			var bouton_batiment := Bouton.new("%s\n%d" % [definition["nom"], definition["cout"]],
					func() -> void: _choisir(batiment))
			var miniature := Affichage.miniature_du_menu(batiment)
			if miniature != null:
				bouton_batiment.ajouter_une_icone(miniature, Affichage.HAUTEUR_MINIATURE)
			_boutons_batiment[batiment] = bouton_batiment
			_brancher_l_infobulle(bouton_batiment, description(batiment))
			add_child(bouton_batiment)

	_bouton_demolir = Bouton.new("Démolir", func() -> void: _choisir(DEMOLIR))
	_brancher_l_infobulle(_bouton_demolir, TEXTE_DEMOLIR)
	add_child(_bouton_demolir)

	_montrer_les_batiments()


## Ce qu'on sait d'un bâtiment avant de le poser, tiré de data/ : prix,
## entretien, service et rayon, travailleurs.
static func description(id: String) -> String:
	var definition: Dictionary = DonneesBatiments.BATIMENTS[id]
	var lignes: Array[String] = ["%s · %d oboles" % [definition["nom"], definition["cout"]]]
	if definition["entretien"] > 0:
		lignes.append("Entretien : %d oboles par mois" % definition["entretien"])
	if definition["service"] != null and definition["rayon"] != null:
		lignes.append("Apporte : %s, à %d cases" % [DonneesServices.NOM_DU_SERVICE[definition["service"]], definition["rayon"]])
	if id == DonneesBatiments.BATIMENT_FERME:
		lignes.append("Produit %d offrandes par mois (s'il y a un entrepôt)" % DonneesEconomie.PRODUCTION_DUNE_FERME)
	elif id == DonneesBatiments.BATIMENT_GRENIER:
		lignes.append("Stocke jusqu'à %d offrandes" % DonneesEconomie.CAPACITE_DUN_GRENIER)
	if definition["travailleurs"] > 0:
		lignes.append("Travailleurs : %d" % definition["travailleurs"])
	if ReglesTrace.est_en_serie(id):
		lignes.append("Glissez sur la carte pour en poser plusieurs.")
	return "\n".join(lignes)


func _brancher_l_infobulle(bouton: Bouton, texte: String) -> void:
	bouton.mouse_entered.connect(func() -> void: survol_commence.emit(texte, bouton.get_global_rect()))
	bouton.mouse_exited.connect(func() -> void: survol_fini.emit())


## Hauteur occupée en bas de l'écran : une rangée, ou deux si une catégorie est ouverte.
func hauteur_occupee() -> float:
	return Affichage.HAUTEUR_BARRE_BAS + (0.0 if _categorie_ouverte == "" else Affichage.HAUTEUR_RANGEE_BATIMENTS)


## Range les boutons pour la taille d'écran actuelle.
func placer(taille_ecran: Vector2) -> void:
	_taille_ecran = taille_ecran
	position = Vector2.ZERO
	size = taille_ecran
	var largeur := taille_ecran.x
	var hauteur := taille_ecran.y
	var h := Affichage.HAUTEUR_BARRE_BAS

	var rangee: Array = []
	for cat in DonneesBatiments.CATEGORIES:
		rangee.append(_boutons_categorie[cat])
	rangee.append(_bouton_demolir)
	_fond_categories.position = Vector2(0, hauteur - h)
	_fond_categories.size = Vector2(largeur, h)
	_placer_une_rangee(rangee, largeur, hauteur - h, h)

	_fond_batiments.visible = _categorie_ouverte != ""
	if _categorie_ouverte != "":
		var batiments: Array = []
		for id in DonneesBatiments.batiments_de_la_categorie(_categorie_ouverte):
			batiments.append(_boutons_batiment[id])
		var hb := Affichage.HAUTEUR_RANGEE_BATIMENTS
		_fond_batiments.position = Vector2(0, hauteur - h - hb)
		_fond_batiments.size = Vector2(largeur, hb)
		_placer_une_rangee(batiments, largeur, hauteur - h - hb, hb)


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


func _placer_une_rangee(boutons: Array, largeur_ecran: float, haut: float, hauteur_rangee: float) -> void:
	var largeur := (largeur_ecran - ECART * (boutons.size() + 1)) / boutons.size()

	for i in boutons.size():
		(boutons[i] as Bouton).deplacer(ECART + i * (largeur + ECART), haut + ECART, largeur,
				hauteur_rangee - ECART * 2.0)


## Ouvre une catégorie, ou la referme si on reclique la même.
func _ouvrir_la_categorie(categorie: String) -> void:
	_categorie_ouverte = "" if _categorie_ouverte == categorie else categorie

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
	outil_change.emit()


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


## Les rectangles de la barre qui arrêtent la souris (pour ne pas viser la carte dessous).
func zones_occupees() -> Array[Rect2]:
	var zones: Array[Rect2] = [_fond_categories.get_global_rect()]
	if _fond_batiments.visible:
		zones.append(_fond_batiments.get_global_rect())
	return zones
