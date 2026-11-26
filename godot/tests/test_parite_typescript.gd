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
## Remis à jour le 2026-11-18 (malédiction du Passeur refaite, REGLES.md 11.2) : plus de malédiction au mois 4
## de l'an 1 (le jardin au bord de l'eau produit donc ses 17), et le tirage mensuel, placé en dernier, décale
## le hasard des mois suivants. Puis ajustée le même jour (20 % par mois, 4 mois) : à l'an 2, le Passeur maudit
## un jardin aux mois 2 et 9 (35 → 15 pendant 4 mois), d'où une disette et des troubles des ombres au mois 4.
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
	[1, 4, 1255, 13, 40, 0, 35, 0, 40, 20, 17, 0, 10],
	[1, 5, 1275, 26, 146, 0, 35, 0, 40, 20, 17, 0, 0],
	[1, 6, 1401, 28, 146, 0, 35, 0, 146, 20, 17, 0, 0],
	[1, 7, 1673, 30, 242, 5, 35, 0, 292, 20, 17, 0, 0],
	[1, 8, 2137, 22, 242, 10, 35, 0, 484, 20, 17, 0, 0],
	[1, 9, 2601, 14, 359, 15, 35, 0, 484, 20, 17, 0, 0],
	[1, 10, 3299, 0, 359, 30, 35, 0, 718, 20, 17, 0, 0],
	[1, 11, 3895, 0, 359, 45, 36, 0, 718, 22, 17, 0, 0],
	[1, 12, 4591, 0, 359, 60, 36, 0, 718, 22, 17, 0, 0],
	[2, 1, 5287, 0, 335, 75, 36, 0, 718, 22, 17, 0, 0],
	[2, 2, 5935, 0, 308, 90, 36, 0, 670, 22, 15, 0, 0],
	[2, 3, 5913, 0, 308, 95, 36, 0, 0, 22, 15, 0, 0],
	[2, 4, 5891, 0, 178, 60, 34, 1, 0, 22, 15, 0, 0],
	[2, 5, 5967, 0, 178, 65, 34, 0, 89, 13, 15, 0, 0],
	[2, 6, 6043, 17, 188, 57, 34, 1, 89, 13, 35, 0, 0],
	[2, 7, 6124, 33, 202, 49, 34, 0, 94, 13, 35, 0, 0],
	[2, 8, 6212, 47, 216, 41, 34, 0, 101, 13, 35, 0, 0],
	[2, 9, 6307, 40, 216, 33, 34, 0, 108, 13, 15, 0, 0],
	[2, 10, 6402, 33, 216, 25, 34, 0, 108, 13, 15, 0, 0],
	[2, 11, 6497, 26, 216, 17, 34, 0, 108, 13, 15, 0, 0],
	[2, 12, 6592, 19, 216, 9, 34, 0, 108, 13, 15, 0, 0],
	[3, 1, 6039, 32, 216, 1, 34, 1, 108, 13, 35, 0, 0],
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
	var ville := AidesDeTest.ville_neuve()
	ville.tresor = 3000
	# Parité avec la V1 (TypeScript) : sans les décrets de la section 15, qui n'existaient pas.
	ville.decrets_ignores = true
	# … ni les premiers pas du règne (REGLES.md 21.7, session « jouable ») : déjà faits, ils ne versent pas d'or.
	for jalon in DonneesJalons.JALONS:
		ville.jalons.append(jalon["id"])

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
