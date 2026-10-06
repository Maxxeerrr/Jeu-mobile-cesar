extends GutTest
## Contrôle de parité (sessions M4 et M5 de la migration).
##
## La même petite ville joue 24 mois dans les deux versions du jeu, avec le
## même hasard reproductible et les mêmes actions du joueur. Les chiffres
## attendus ci-dessous ont été produits par la version TypeScript (le
## « corrigé ») le 2026-10-06, avant sa suppression en M10. Ils restent la
## référence : si un changement des règles les modifie exprès, on les met à
## jour ; sinon, une divergence veut dire qu'un calcul a dérivé.
##
## Le scénario touche presque tout : impôts aux trois taux, entretien,
## récolte, crue, épidémies, feux (dont un éteint par des vigiles),
## évolution et descente des maisons, démolition.
##
## Colonnes : an, mois, trésor, blé, population, mécontentement, bâtiments,
## bâtiments en feu, impôts, entretien, blé produit, bâtiments brûlés,
## habitations touchées par l'épidémie.

const ATTENDU: Array = [
	[1, 2, 1255, 35, 0, 0, 35, 0, 0, 20, 35, 0, 0],
	[1, 3, 1235, 70, 90, 0, 35, 0, 0, 20, 35, 0, 0],
	[1, 4, 1305, 96, 90, 0, 35, 0, 90, 20, 35, 0, 0],
	[1, 5, 1375, 102, 216, 0, 35, 0, 90, 20, 15, 0, 0],
	[1, 6, 1571, 95, 216, 0, 35, 0, 216, 20, 15, 0, 0],
	[1, 7, 1743, 100, 174, 5, 35, 0, 192, 20, 15, 0, 10],
	[1, 8, 2071, 117, 224, 10, 35, 0, 348, 20, 35, 0, 0],
	[1, 9, 2499, 129, 224, 15, 35, 0, 448, 20, 35, 0, 0],
	[1, 10, 2927, 141, 294, 20, 35, 1, 448, 20, 35, 0, 0],
	[1, 11, 3393, 146, 294, 25, 36, 0, 588, 22, 35, 0, 0],
	[1, 12, 3959, 151, 372, 30, 36, 0, 588, 22, 35, 0, 0],
	[2, 1, 4681, 148, 372, 35, 36, 0, 744, 22, 35, 0, 0],
	[2, 2, 5403, 145, 372, 40, 36, 0, 744, 22, 35, 0, 0],
	[2, 3, 5567, 142, 372, 32, 36, 0, 186, 22, 35, 0, 0],
	[2, 4, 5606, 164, 122, 24, 36, 0, 61, 22, 35, 0, 10],
	[2, 5, 5645, 186, 172, 16, 36, 0, 61, 22, 35, 0, 0],
	[2, 6, 5709, 203, 172, 8, 36, 0, 86, 22, 35, 0, 0],
	[2, 7, 5777, 220, 216, 0, 35, 1, 86, 18, 35, 0, 0],
	[2, 8, 5867, 233, 216, 0, 35, 0, 108, 18, 35, 0, 0],
	[2, 9, 5897, 258, 96, 0, 35, 0, 48, 18, 35, 0, 10],
	[2, 10, 5927, 283, 146, 0, 35, 1, 48, 18, 35, 0, 0],
	[2, 11, 5982, 303, 146, 0, 35, 0, 73, 18, 35, 0, 0],
	[2, 12, 5991, 332, 96, 0, 35, 0, 27, 18, 35, 0, 10],
	[3, 1, 5733, 357, 146, 0, 35, 0, 48, 18, 35, 0, 0],
]


## Le hasard reproductible du contrôle (générateur de Park et Miller),
## écrit à l'identique dans les deux versions.
func _hasard_de_controle() -> Callable:
	var graine := [12345]
	return func() -> float:
		graine[0] = (graine[0] * 16807) % 2147483647
		return graine[0] / 2147483647.0


func test_24_mois_identiques_a_la_version_typescript() -> void:
	var hasard := _hasard_de_controle()
	var ville := ReglesVille.creer_ville()
	ville.tresor = 3000

	for x in range(14, 23):
		ReglesVille.construire(ville, "route", x, 15)
		ReglesVille.construire(ville, "parcelle", x, 14)
		ReglesVille.construire(ville, "parcelle", x, 16)
	ReglesVille.construire(ville, "puits", 16, 13)
	ReglesVille.construire(ville, "puits", 20, 17)
	ReglesVille.construire(ville, "marche", 18, 17)
	ReglesVille.construire(ville, "ferme", 7, 13)
	ReglesVille.construire(ville, "ferme", 15, 18)
	ReglesVille.construire(ville, "grenier", 14, 17)
	ReglesVille.construire(ville, "temple", 22, 17)
	ReglesVille.construire(ville, "theatre", 18, 13)

	for m in range(1, 25):
		if m == 6:
			ReglesDepenses.changer_le_taux_d_impot(ville, "haut")
		if m == 10:
			ReglesVille.construire(ville, "vigiles", 19, 18)
		if m == 14:
			ReglesDepenses.changer_le_taux_d_impot(ville, "bas")
		if m == 18:
			ReglesVille.demolir(ville, 22, 17)

		var r := ReglesTemps.passer_un_mois(ville, hasard)
		var batiments := 0
		for id in DonneesBatiments.IDENTIFIANTS_BATIMENTS:
			batiments += ReglesVille.compter_batiments(ville, id)
		var feux := 0
		for c in ville.carte.cases:
			if c.en_feu:
				feux += 1

		var ligne := [
			ville.date.an,
			ville.date.mois,
			ville.tresor,
			ville.ble,
			ReglesMaisons.population(ville),
			ville.mecontentement,
			batiments,
			feux,
			r["impots"],
			r["entretien"],
			r["ble_produit"],
			r["imprevus"]["batiments_brules"].size(),
			r["imprevus"]["epidemie"].size(),
		]

		assert_eq(ligne, ATTENDU[m - 1], "mois n° %d" % m)
