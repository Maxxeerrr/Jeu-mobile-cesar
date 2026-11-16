extends SceneTree
## Outil d'équilibrage (pas une partie du jeu) : mesure les cartes des numéros 1 à N (REGLES.md, section 19).
## Pour chaque numéro : les essais qu'il a fallu, la terre, l'eau, les berges, le plus grand morceau de terre.
##
## Utilisation (depuis godot/) :
##   Godot_v4.7.1-stable_win64_console.exe --headless -s outils/mesurer_cartes.gd -- 500


func _initialize() -> void:
	var arguments := OS.get_cmdline_user_args()
	var nombre := int(arguments[0]) if arguments.size() > 0 else 500
	var debut := Time.get_ticks_msec()
	var premiers_essais := 0
	var essais_max := 0
	var echecs := 0
	var series := {"terre": [], "eau": [], "berges": [], "plus_grand_morceau": []}
	for numero in range(1, nombre + 1):
		var retenu := -1
		var dessin: Array[String] = []
		for essai in DonneesGeneration.ESSAIS_MAXIMUM:
			dessin = ReglesGeneration.dessin_du_numero(numero, essai)
			if ReglesGeneration.tient_les_garanties(dessin):
				retenu = essai
				break
		if retenu < 0:
			echecs += 1
			continue
		if retenu == 0:
			premiers_essais += 1
		essais_max = maxi(essais_max, retenu)
		var m := ReglesGeneration.mesures(dessin)
		for cle: String in series:
			(series[cle] as Array).append(m[cle])
	print("%d cartes en %d ms ; tenues au premier essai : %d ; essai le plus tardif : %d ; jamais tenues : %d" % [
		nombre, Time.get_ticks_msec() - debut, premiers_essais, essais_max, echecs])
	for cle: String in series:
		var valeurs: Array = series[cle]
		valeurs.sort()
		if valeurs.is_empty():
			continue
		print("  %-20s min %.3f  médiane %.3f  max %.3f" % [cle, float(valeurs[0]), float(valeurs[valeurs.size() / 2]), float(valeurs[-1])])
	var classique := ReglesGeneration.mesures(DonneesCarte.DESSIN_CARTE_DE_DEPART)
	print("Carte classique : ", classique)
	quit()
