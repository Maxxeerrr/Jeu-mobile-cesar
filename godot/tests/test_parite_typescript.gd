extends GutTest
## Contrôle de parité (sessions M4 et M5 de la migration), puis garde-fou.
##
## La même petite ville joue 24 mois dans les deux versions du jeu, avec le
## même hasard reproductible et les mêmes actions du joueur. Les chiffres
## attendus ont d'abord été produits par la version TypeScript (le « corrigé »),
## le 2026-10-06, avant sa suppression en M10.
##
## Mis à jour exprès en S10.3 (nuisances et main-d'œuvre) : au début, la ville
## n'a pas assez d'habitants pour faire tourner ses greniers (la récolte est
## perdue), et les maisons proches d'un grenier ou d'une ferme restent au
## niveau « maison ». Depuis, si une règle change exprès, on remet ces chiffres
## à jour ; sinon, une divergence veut dire qu'un calcul a dérivé.
##
## Le scénario touche presque tout : impôts aux trois taux, entretien,
## récolte, crue, épidémies, feux (dont un éteint par des vigiles),
## évolution et descente des maisons, démolition.
##
## Colonnes : an, mois, trésor, blé, population, mécontentement, bâtiments,
## bâtiments en feu, impôts, entretien, blé produit, bâtiments brûlés,
## habitations touchées par l'épidémie.

const ATTENDU: Array = [
	[1, 2, 1255, 0, 0, 0, 35, 0, 0, 20, 0, 0, 0],
	[1, 3, 1235, 0, 90, 0, 35, 0, 0, 20, 0, 0, 0],
	[1, 4, 1305, 26, 90, 0, 35, 0, 90, 20, 35, 0, 0],
	[1, 5, 1375, 32, 216, 0, 35, 0, 90, 20, 15, 0, 0],
	[1, 6, 1571, 25, 216, 0, 35, 0, 216, 20, 15, 0, 0],
	[1, 7, 1743, 30, 174, 5, 35, 0, 192, 20, 15, 0, 10],
	[1, 8, 2071, 47, 224, 10, 35, 0, 348, 20, 35, 0, 0],
	[1, 9, 2499, 59, 224, 15, 35, 0, 448, 20, 35, 0, 0],
	[1, 10, 2927, 71, 294, 20, 35, 1, 448, 20, 35, 0, 0],
	[1, 11, 3393, 76, 294, 25, 36, 0, 588, 22, 35, 0, 0],
	[1, 12, 3959, 81, 359, 30, 36, 0, 588, 22, 35, 0, 0],
	[2, 1, 4655, 80, 359, 35, 36, 0, 718, 22, 35, 0, 0],
	[2, 2, 5351, 79, 359, 40, 36, 0, 718, 22, 35, 0, 0],
	[2, 3, 5508, 78, 359, 32, 36, 0, 179, 22, 35, 0, 0],
	[2, 4, 5540, 102, 109, 24, 36, 0, 54, 22, 35, 0, 10],
	[2, 5, 5572, 126, 159, 16, 36, 0, 54, 22, 35, 0, 0],
	[2, 6, 5629, 145, 159, 8, 36, 0, 79, 22, 35, 0, 0],
	[2, 7, 5690, 164, 216, 0, 35, 1, 79, 18, 35, 0, 0],
	[2, 8, 5780, 177, 216, 0, 35, 0, 108, 18, 35, 0, 0],
	[2, 9, 5810, 202, 96, 0, 35, 0, 48, 18, 35, 0, 10],
	[2, 10, 5840, 227, 146, 0, 35, 1, 48, 18, 35, 0, 0],
	[2, 11, 5895, 247, 146, 0, 35, 0, 73, 18, 35, 0, 0],
	[2, 12, 5904, 276, 96, 0, 35, 0, 27, 18, 35, 0, 10],
	[3, 1, 5646, 301, 146, 0, 35, 0, 48, 18, 35, 0, 0],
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
