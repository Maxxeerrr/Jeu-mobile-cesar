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

const PlanDuJoueur := preload("res://outils/plan_du_joueur.gd")
var FERMES: Array = PlanDuJoueur.fermes()


func _initialize() -> void:
	var ville := ReglesVille.creer_ville()
	var plan: Array = PlanDuJoueur.plan()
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
		while prochaine_ferme < FERMES.size() and ville.tresor > cout_ferme + reserve and assez_de_bras \
				and ReglesTemps.production_du_mois(ville) < ReglesTemps.consommation_du_mois(ville) * 1.25 + 10:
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
