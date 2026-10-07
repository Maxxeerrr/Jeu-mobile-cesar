class_name BarreDeConstruction
extends Control
## Le menu de construction, rangé par catégories
## (traduction de src/game/BarreDeConstruction.ts).
##
## En bas : une rangée de catégories et le bouton Démolir. Toucher une
## catégorie ouvre ses bâtiments juste au-dessus.
##
## Ce rangement n'est pas décoratif : avec dix-neuf bâtiments, une seule
## rangée donnerait des boutons trop serrés pour un doigt.
##
## Au-dessus, quand une case est visée : Valider et Annuler.
## Le bouton « Retour », qui défait la dernière action, est dans la barre du
## haut. Son nom est volontairement sans rapport avec « Démolir ».

signal outil_change
signal validation_demandee
signal annulation_demandee
signal aide_demandee
## Le mode « Tracer » (pose en série) vient d'être allumé ou éteint.
signal trace_change

## L'outil « démolir ». Sinon, l'outil est un bâtiment, ou "" (rien en main).
const DEMOLIR: String = "demolir"
const AUCUN_OUTIL: String = ""

const HAUTEUR_BOUTON_ACTION: float = 30.0
const LARGEUR_ACTION: float = 84.0
const ECART: float = 3.0

var _fond_categories: Panel
var _fond_batiments: Panel
var _boutons_categorie: Dictionary = {}
var _boutons_batiment: Dictionary = {}
var _bouton_demolir: Bouton
var _bouton_aide: Bouton
var bouton_valider: Bouton
var bouton_annuler: Bouton
var bouton_tracer: Bouton
## Vrai quand un glissé de doigt trace plusieurs cases (routes, parcelles).
var trace_actif: bool = false
var _categorie_ouverte: String = ""
var outil: String = AUCUN_OUTIL
var _taille_ecran := Vector2(640, 360)


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Les fonds arrêtent le doigt : un toucher entre deux boutons ne vise pas
	# la carte cachée dessous.
	_fond_categories = Panel.new()
	_fond_categories.add_theme_stylebox_override("panel", Affichage.boite(Affichage.COULEUR_FOND_BARRE))
	add_child(_fond_categories)
	_fond_batiments = Panel.new()
	_fond_batiments.add_theme_stylebox_override("panel", Affichage.boite(Affichage.COULEUR_FOND_BARRE))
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
			_boutons_batiment[batiment] = bouton_batiment
			add_child(bouton_batiment)

	_bouton_demolir = Bouton.new("Démolir", func() -> void: _choisir(DEMOLIR))
	add_child(_bouton_demolir)

	_bouton_aide = Bouton.new("Aide", func() -> void: aide_demandee.emit())
	add_child(_bouton_aide)

	bouton_valider = Bouton.new("Valider", func() -> void: validation_demandee.emit())
	add_child(bouton_valider)
	bouton_annuler = Bouton.new("Annuler", func() -> void: annulation_demandee.emit())
	add_child(bouton_annuler)

	bouton_tracer = Bouton.new("Tracer", _basculer_le_trace)
	add_child(bouton_tracer)

	montrer_les_actions(false)
	_montrer_les_batiments()
	_mettre_a_jour_le_trace()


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
	rangee.append(_bouton_aide)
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

	var haut_actions := hauteur - hauteur_occupee() - HAUTEUR_BOUTON_ACTION - ECART * 2.0
	bouton_annuler.deplacer(largeur - LARGEUR_ACTION - ECART, haut_actions, LARGEUR_ACTION, HAUTEUR_BOUTON_ACTION)
	bouton_valider.deplacer(largeur - LARGEUR_ACTION * 2.0 - ECART * 2.0, haut_actions, LARGEUR_ACTION, HAUTEUR_BOUTON_ACTION)
	bouton_tracer.deplacer(largeur - LARGEUR_ACTION * 3.0 - ECART * 3.0, haut_actions, LARGEUR_ACTION, HAUTEUR_BOUTON_ACTION)


## Montre ou cache les boutons Valider et Annuler.
func montrer_les_actions(visible_: bool) -> void:
	bouton_valider.visible = visible_
	bouton_annuler.visible = visible_


## Grise Valider quand l'action visée est impossible.
func rendre_la_validation_disponible(disponible: bool) -> void:
	bouton_valider.rendre_disponible(disponible)


## Allume ou éteint le tracé : un glissé de doigt pose alors plusieurs cases.
func _basculer_le_trace() -> void:
	trace_actif = not trace_actif
	_mettre_a_jour_le_trace()
	trace_change.emit()


## Le bouton « Tracer » n'existe que pour les bâtiments qui se posent en série ;
## changer d'outil éteint le tracé.
func _mettre_a_jour_le_trace() -> void:
	bouton_tracer.visible = ReglesTrace.est_en_serie(outil)
	if not bouton_tracer.visible:
		trace_actif = false
	bouton_tracer.marquer_choisi(trace_actif)


func _placer_une_rangee(boutons: Array, largeur_ecran: float, haut: float, hauteur_rangee: float) -> void:
	var largeur := (largeur_ecran - ECART * (boutons.size() + 1)) / boutons.size()

	for i in boutons.size():
		(boutons[i] as Bouton).deplacer(ECART + i * (largeur + ECART), haut + ECART, largeur,
				hauteur_rangee - ECART * 2.0)


## Ouvre une catégorie, ou la referme si on retouche la même.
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
	_mettre_a_jour_le_trace()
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
	_mettre_a_jour_le_trace()
	outil_change.emit()


## N'affiche que les bâtiments de la catégorie ouverte.
func _montrer_les_batiments() -> void:
	var visibles: Array[String] = []
	if _categorie_ouverte != "":
		visibles = DonneesBatiments.batiments_de_la_categorie(_categorie_ouverte)
	for cle in _boutons_batiment:
		(_boutons_batiment[cle] as Bouton).visible = visibles.has(cle)


## Les rectangles de la barre qui arrêtent le doigt (pour ne pas viser la carte dessous).
func zones_occupees() -> Array[Rect2]:
	var zones: Array[Rect2] = [_fond_categories.get_global_rect()]
	if _fond_batiments.visible:
		zones.append(_fond_batiments.get_global_rect())
	if bouton_valider.visible:
		zones.append(bouton_valider.get_global_rect())
		zones.append(bouton_annuler.get_global_rect())
	if bouton_tracer.visible:
		zones.append(bouton_tracer.get_global_rect())
	return zones
