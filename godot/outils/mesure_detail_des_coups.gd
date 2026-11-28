extends "res://outils/mesure_perf.gd"
## Outil de contrôle (2026-11-21) : sur la carte pleine de mesure_perf.gd, chronomètre un à un les
## morceaux d'un mois qui passe (simulation, sauvegarde, interface) et de dessin.rafraichir().
##
## Utilisation (depuis godot/, avec une fenêtre) :
##   Godot_v4.7.1-stable_win64_console.exe --resolution 1920x1080 -s outils/mesure_detail_des_coups.gd

const ESSAIS: int = 5
var _mesures: Dictionary = {}
var _ordre: Array[String] = []


func _initialize() -> void:
	SceneJeu.sauvegarde_active = false
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)
	_attente = 30
	_etapes = [
		func() -> void: _remplir_la_carte(),
		func() -> void: _mesurer(),
	]


func _chrono(nom: String, quoi: Callable) -> void:
	var debut := Time.get_ticks_usec()
	quoi.call()
	if not _mesures.has(nom):
		_mesures[nom] = []
		_ordre.append(nom)
	_mesures[nom].append((Time.get_ticks_usec() - debut) / 1000.0)


func _mesurer() -> void:
	var s := _scene
	var d := s.dessin
	var ville := s.ville
	for i in ESSAIS:
		_chrono("mois : simulation", func() -> void: ReglesTemps.passer_un_mois(ville, s.hasard))
		_chrono("mois : sauvegarde", func() -> void: Stockage.ecrire(ville, "user://mesure_detail.json"))
		_chrono("mois : rafraichir_l_interface", func() -> void: s.rafraichir_l_interface())
		_chrono("ui : tuto", func() -> void: ReglesTuto.mettre_a_jour(ville); s._rafraichir_le_tuto())
		_chrono("ui : finances", func() -> void: s._ecrire_les_finances())
		_chrono("sim : population", func() -> void: ReglesMaisons.population(ville))
		_chrono("sim : main d'oeuvre bilan", func() -> void: ReglesMainDOeuvre.bilan(ville))
		_chrono("sim : entretien", func() -> void: ReglesDepenses.entretien_du_mois(ville))
		_chrono("sim : sans eau", func() -> void: ReglesMecontentement.habitations_sans_eau(ville))
		_chrono("sim : quartiers bilan", func() -> void: ReglesQuartiers.bilan(ville))
		_chrono("sim : couverture (en mémoire)", func() -> void: ReglesRayons.couverture_de_la_ville(ville))
		_chrono("sim : couverture (calcul)", func() -> void: ReglesRayons._calculer_la_couverture(ville))
		_chrono("sim : variation mecontentement", func() -> void: ReglesMecontentement.variation_du_mecontentement(ville, {"famine": false, "tribut_impaye": false}))
		_chrono("sim : exposees contagion", func() -> void: ReglesImprevus.habitations_exposees_a_la_contagion(ville))
		_chrono("sim : score", func() -> void: ReglesScenario.score(ville))
		_chrono("sim : decret progression", func() -> void: TableauDeBord.decret_affiche(ville))
		_chrono("sim : capacite stockage", func() -> void: ReglesVille.capacite_de_stockage(ville))
		_chrono("sim : sauvegarde vers_texte", func() -> void: Sauvegarde.vers_texte(ville))
		var ph := {}
		var donnees := {}
		_chrono("fin : photo", func() -> void: ph.merge(TableauDeBord.photo(ville), true))
		_chrono("fin : barre_du_haut calcul", func() -> void: donnees["h"] = TableauDeBord.barre_du_haut(ville, s._dernier_rapport, s._variations, ph))
		_chrono("fin : objectifs calcul", func() -> void: donnees["o"] = TableauDeBord.objectifs(ville, ph))
		_chrono("fin : alertes calcul", func() -> void: donnees["a"] = TableauDeBord.alertes(ville, ph))
		_chrono("fin : barre_haut affichage", func() -> void: s.barre_haut.mettre_a_jour(donnees["h"]))
		_chrono("fin : objectifs affichage", func() -> void: s.objectifs.mettre_a_jour(donnees["o"]))
		_chrono("fin : alertes affichage", func() -> void: s.alertes.mettre_a_jour(donnees["a"]))
		_chrono("ui : fiche", func() -> void: s.fiche.rafraichir())
		_chrono("ui : selection", func() -> void: s._rafraichir_la_selection())
		_chrono("ui : mini_carte", func() -> void: s.mini_carte.rafraichir())
		_chrono("ui : cadenas", func() -> void: s.barre.rafraichir_les_cadenas(ville))
		_chrono("ui : prix", func() -> void: s.barre.marquer_les_prix(ville.tresor))
		_chrono("ui : ouvertures", func() -> void: s._annoncer_les_ouvertures())
		_chrono("ui : cote droit", func() -> void: s._ranger_le_cote_droit())
		_chrono("mois : journal du mois", func() -> void: s._ecrire_le_journal_du_mois())
		_chrono("dessin : _calculer_les_classes", func() -> void: d._calculer_les_classes())
		_chrono("dessin : _calculer_la_lumiere", func() -> void: d._calculer_la_lumiere())
		_chrono("dessin : DecorDeLaVille.calculer", func() -> void: d.decor = DecorDeLaVille.calculer(ville.carte, d.lumiere.etats))
		_chrono("dessin : DecorDeLaVille.rochers", func() -> void: d.decor.merge(DecorDeLaVille.rochers(ville.carte)))
		_chrono("dessin : _decor_et_jardins", func() -> void: d._decor_eclaire = d._decor_et_jardins())
		_chrono("dessin : palais signatures", func() -> void: Affichage.designer_les_palais_signatures(ville.carte))
		_chrono("dessin : batiments.preparer", func() -> void: d._dessin_des_batiments.preparer(ville, d._ordre, d.decor, d.lumiere))
		_chrono("dessin : fumees", func() -> void: d.fumees.rafraichir())
		_chrono("dessin : MasqueDuSol.fabriquer", func() -> void: MasqueDuSol.fabriquer(ville.carte))
		_chrono("dessin : effets.synchroniser", func() -> void: d.effets.synchroniser())
		_chrono("dessin : ames", func() -> void: d.ames.rafraichir())
		_chrono("dessin : ames_du_fleuve", func() -> void: d.ames_du_fleuve.rafraichir())
		_chrono("dessin : arrivee_des_ames", func() -> void: d.arrivee_des_ames.rafraichir())
		_chrono("dessin : rafraichir() complet", func() -> void: d.rafraichir())
	print("\n%-42s %10s" % ["morceau", "ms (médiane)"])
	for nom in _ordre:
		var v: Array = _mesures[nom]
		v.sort()
		print("%-42s %10.1f" % [nom, float(v[v.size() / 2])])
	quit()
