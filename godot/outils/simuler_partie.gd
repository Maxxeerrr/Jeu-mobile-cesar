extends SceneTree
## Outil d'équilibrage (pas une partie du jeu) : un « joueur » automatique
## construit une ville selon un plan fixe, dépense son argent dès qu'il en a, et
## joue 10 ans. On lit la population, le trésor et le mécontentement chaque
## année : de quoi savoir quel objectif est réaliste (session S12).
##
## Utilisation : Godot_v4.7.1-stable_win64_console.exe --headless -s outils/simuler_partie.gd
##
## Plan : 5 quartiers de 2 rangées de maisons séparées par une rue, avec une
## rangée de services (eau, nourriture, religion, divertissement, hygiène,
## éducation) à 2 cases des maisons, et des fermes au bord de la rivière.
## C'est un joueur appliqué mais pas parfait (pas de vigiles, pas de réserve
## pour le tribut) : un bon joueur peut faire mieux, un débutant moins bien.

const SERVICES_PAR_RANGEE: Array = [
	["thermes", 13], ["puits", 14], ["ecole", 15], ["marche", 16], ["temple", 17], ["theatre", 18],
	["thermes", 19], ["puits", 20], ["ecole", 21], ["marche", 22], ["temple", 23], ["theatre", 24],
	["thermes", 25], ["puits", 26], ["ecole", 27], ["marche", 28], ["temple", 29],
]
## Les quartiers : une rangée de services tous les 6 rangs (y = 0, 6, 12…),
## puis deux rangées de maisons (y + 2 et y + 4) séparées par une rue
## (y + 3). Chaque maison est ainsi à 2 cases d'une rangée de services.
const RANGEES_DE_SERVICES: Array[int] = [0, 6, 12, 18, 24, 30]
const FERMES: Array = [[2, 14], [2, 15], [2, 16], [2, 17], [3, 18], [3, 19], [4, 20], [5, 21],
	[0, 3], [0, 5], [0, 7], [0, 9], [0, 11], [0, 13], [1, 3], [1, 5], [1, 7], [1, 9], [1, 11], [1, 13],
	[0, 20], [0, 22], [0, 24], [0, 26], [0, 28], [1, 20], [1, 22], [1, 24], [1, 26], [1, 28]]


## La liste des choses à construire, dans l'ordre où le joueur les paie.
func _plan() -> Array:
	var plan: Array = []
	var ordre := ["puits", "marche", "thermes", "temple", "theatre", "ecole"]
	var morceaux := [[13, 20], [21, 29]]

	# Début de partie : une rue, 8 maisons (elles deviennent des tentes avec
	# la route, et donnent des travailleurs), puis l'eau, le blé et le marché.
	for x in range(13, 21):
		plan.append(["route", x, 3])
	for x in range(13, 21):
		plan.append(["parcelle", x, 2])
	plan.append(["puits", 14, 0])
	plan.append(["ferme", FERMES[0][0], FERMES[0][1]])
	plan.append(["grenier", 0, 14])
	plan.append(["marche", 16, 0])
	for x in range(13, 21):
		plan.append(["parcelle", x, 4])
	plan.append(["ferme", FERMES[1][0], FERMES[1][1]])

	var ferme_suivante := 2
	for n in 5:
		var y0: int = RANGEES_DE_SERVICES[n]
		var y1: int = RANGEES_DE_SERVICES[n + 1]
		for m in morceaux:
			for x in range(m[0], m[1] + 1):
				plan.append(["route", x, y0 + 3])
			for rangee in [y0, y1]:
				var services := SERVICES_PAR_RANGEE.filter(func(sv: Array) -> bool: return sv[1] >= m[0] and sv[1] <= m[1])
				services.sort_custom(func(a: Array, b: Array) -> bool: return ordre.find(a[0]) < ordre.find(b[0]))
				# L'eau et la nourriture avant les maisons, le reste après.
				for sv in services.slice(0, 3):
					plan.append([sv[0], sv[1], rangee])
			for x in range(m[0], m[1] + 1):
				plan.append(["parcelle", x, y0 + 2])
			for x in range(m[0], m[1] + 1):
				plan.append(["parcelle", x, y0 + 4])
			for rangee in [y0, y1]:
				var services := SERVICES_PAR_RANGEE.filter(func(sv: Array) -> bool: return sv[1] >= m[0] and sv[1] <= m[1])
				services.sort_custom(func(a: Array, b: Array) -> bool: return ordre.find(a[0]) < ordre.find(b[0]))
				for sv in services.slice(3):
					plan.append([sv[0], sv[1], rangee])
		# Du blé en plus à mesure que la ville grandit.
		for k in 2:
			if ferme_suivante < FERMES.size():
				plan.append(["ferme", FERMES[ferme_suivante][0], FERMES[ferme_suivante][1]])
				ferme_suivante += 1
		if n == 1:
			plan.append(["grenier", 0, 15])
	return plan


func _initialize() -> void:
	var ville := ReglesVille.creer_ville()
	var plan := _plan()
	var etape := 0
	var prochaine_ferme := 0
	var hasard := Hasard.du_jeu()
	seed(7)
	print("an | habitants | tresor | mecontentement | batiments | arret | defaite")

	for mois in range(1, 121):
		# Le joueur dépense tout ce qu'il peut, en gardant une petite réserve
		# pour l'entretien du mois.
		var reserve := ReglesDepenses.entretien_du_mois(ville) + 30
		# Le joueur surveille son blé : une ferme de plus dès que la récolte ne
		# couvre plus ce que la ville mange (avec une marge).
		var cout_ferme := ReglesVille.cout_de("ferme")
		var assez_de_bras: bool = ReglesMainDOeuvre.travailleurs_disponibles(ville) >= 6 + ReglesMainDOeuvre.bilan(ville)["utilises"]
		while prochaine_ferme < FERMES.size() and ville.tresor > cout_ferme + reserve and assez_de_bras 				and ReglesTemps.production_du_mois(ville) < ReglesTemps.consommation_du_mois(ville) * 1.25 + 10:
			var f: Array = FERMES[prochaine_ferme]
			prochaine_ferme += 1
			if ReglesVille.construire(ville, "ferme", f[0], f[1]).ok:
				ReglesMainDOeuvre.repartir(ville)
				assez_de_bras = false
		# Et de quoi payer le tribut quand l'échéance approche.
		if ReglesDepenses.tribut_en_approche(ville.date) and ville.date.an >= 1:
			reserve += ReglesDepenses.tribut_prevu(ville)
		while etape < plan.size():
			var p: Array = plan[etape]
			var res := ReglesVille.peut_construire(ville, p[0], p[1], p[2])
			if res.raison == Resultat.FONDS_INSUFFISANTS or ville.tresor - ReglesVille.cout_de(p[0]) < reserve:
				break
			if res.ok:
				ReglesVille.construire(ville, p[0], p[1], p[2])
			etape += 1

		var rapport := ReglesTemps.passer_un_mois(ville, hasard)
		if OS.get_cmdline_user_args().has("--detail") and mois <= 60 and mois % 2 == 0:
			print("  m%2d pop %3d tresor %5d ble %4d mec %3d famine %s sans_eau %d arret %d imp %d entr %d plan %d/%d%s" % [
				mois, ReglesMaisons.population(ville), ville.tresor, ville.ble, ville.mecontentement,
				"OUI" if rapport["famine"] else "non", ReglesMecontentement.habitations_sans_eau(ville),
				rapport["travail"]["batiments_a_l_arret"], rapport["impots"], rapport["entretien"], etape, plan.size(),
				" EMEUTE" if not rapport["emeute"].is_empty() else ""])
		if mois % 12 == 0 or rapport["defaite"]:
			var batiments := 0
			for c in ville.carte.cases:
				if c.batiment != Case.AUCUN_BATIMENT:
					batiments += 1
			print("%2d | %9d | %6d | %14d | %9d | %5d | %s" % [
				mois / 12, ReglesMaisons.population(ville), ville.tresor, ville.mecontentement,
				batiments, rapport["travail"]["batiments_a_l_arret"], "OUI" if rapport["defaite"] else "non"])
		if rapport["defaite"]:
			break
	print("plan construit à %d %%" % int(100.0 * etape / plan.size()))
	quit()
