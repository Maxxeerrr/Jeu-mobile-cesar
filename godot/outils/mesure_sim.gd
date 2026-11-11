extends SceneTree
## Outil de contrôle (pas une partie du jeu) : remplit la carte comme mesure_perf.gd et
## chronomètre la simulation seule (un mois de jeu, ses étapes, une construction, la sauvegarde).
##
## Utilisation (depuis godot/) :
##   Godot_v4.7.1-stable_win64_console.exe --headless -s outils/mesure_sim.gd

const PASSAGES: int = 20


func _initialize() -> void:
	var ville := _ville_pleine()
	# Après la première année : les incendies sont alors possibles (REGLES.md 11.1).
	ville.date.an = 3
	var jamais := Hasard.jamais()
	_chronometrer("Un mois de jeu (tout)", func() -> void: ReglesTemps.passer_un_mois(ville, jamais))
	_chronometrer("  imprévus", func() -> void: ReglesImprevus.subir_les_imprevus(ville, jamais))
	var aucun_feu: Array[Vector2i] = []
	_chronometrer("    feux en cours", func() -> void: ReglesImprevus._regler_les_feux(ville, jamais, aucun_feu))
	_chronometrer("    nouveaux feux", func() -> void: ReglesImprevus._allumer_de_nouveaux_feux(ville, jamais, aucun_feu))
	_chronometrer("    crue", func() -> void: ReglesImprevus._peut_etre_la_crue(ville, jamais))
	_chronometrer("    épidémies", func() -> void: ReglesImprevus._propager_les_epidemies(ville, jamais))
	_chronometrer("    effondrements", func() -> void: ReglesImprevus._effondrer_les_batiments(ville, jamais))
	_chronometrer("  main-d'œuvre", func() -> void: ReglesMainDOeuvre.repartir(ville))
	_chronometrer("  population", func() -> void: ReglesMaisons.population(ville))
	_chronometrer("  production", func() -> void: ReglesTemps.production_du_mois(ville))
	_chronometrer("  capacité de réception", func() -> void: ReglesVille.capacite_de_reception(ville))
	_chronometrer("  famine", func() -> void: ReglesMecontentement.compter_la_famine(ville, false))
	_chronometrer("  entretien", func() -> void: ReglesDepenses.entretien_du_mois(ville))
	_chronometrer("  évolution des maisons", func() -> void: ReglesMaisons.faire_evoluer_les_maisons(ville, true))
	_chronometrer("  vieillissement", func() -> void: ReglesImprevus.vieillir_la_ville(ville))
	_chronometrer("Construire puis démolir", func() -> void:
		ReglesVille.demolir(ville, 1, 1)
		ReglesVille.construire(ville, "parcelle", 1, 1))
	_chronometrer("Sauvegarde en texte", func() -> void: Sauvegarde.vers_texte(ville))
	var texte := Sauvegarde.vers_texte(ville)
	_chronometrer("Lecture d'une sauvegarde", func() -> void: Sauvegarde.depuis_texte(texte))
	quit()


func _ville_pleine() -> Ville:
	var ville := ReglesVille.creer_ville()
	ville.tresor = 100000000
	var niveaux := ["tente", "maison", "villa", "domus", "palais"]
	var services := ["puits", "fontaine", "temple", "marche", "ferme", "grenier", "vigiles", "theatre"]
	var compte := 0
	for y in ville.carte.hauteur:
		for x in ville.carte.largeur:
			if (x % 3 == 0) or (y % 3 == 0):
				ReglesVille.construire(ville, "route", x, y)
			elif (x + y) % 7 == 0:
				ReglesVille.construire(ville, services[compte % services.size()], x, y)
				compte += 1
			elif ReglesVille.construire(ville, "parcelle", x, y).ok:
				ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = niveaux[(x * 7 + y * 3) % niveaux.size()]
	return ville


## Affiche le meilleur passage (le moins gêné par les autres programmes de la machine).
func _chronometrer(nom: String, action: Callable) -> void:
	var meilleur := INF
	for i in PASSAGES:
		var depart := Time.get_ticks_usec()
		action.call()
		meilleur = minf(meilleur, (Time.get_ticks_usec() - depart) / 1000.0)
	print("%-28s %7.2f ms" % [nom, meilleur])
