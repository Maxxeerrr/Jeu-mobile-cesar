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
## Remis à jour la nuit 5 (2026-11-30, REGLES.md 22.1) : un jardin produit deux fois plus (30, 40 au bord de l'eau) ;
## seules les colonnes de la nourriture (et ce qui en découle) ont changé.
##
## Le scénario touche presque tout : impôts aux trois taux, entretien,
## récolte, crue, épidémies, feux (dont un éteint par des vigiles),
## évolution et descente des maisons, démolition.
##
## Nouvelles terres (2026-12-01, REGLES.md 23) : la carte fait 64 × 64, le cœur est décalé de 8 cases ; les positions
## du scénario le sont aussi. Les quartiers illuminés (carrés de 5 × 5 comptés depuis le coin de la carte) ne tombent
## plus au même endroit : à partir du mois 7 de l'an 1, l'impôt et ce qui en découle changent un peu.
##
## Colonnes : an, mois, trésor, blé, population, mécontentement, bâtiments,
## bâtiments en feu, impôts, entretien, blé produit, bâtiments brûlés,
## habitations touchées par l'épidémie.

const ATTENDU: Array = [
	[1, 2, 1255, 0, 0, 0, 35, 0, 0, 20, 0, 0, 0],
	[1, 3, 1235, 0, 90, 0, 35, 0, 0, 20, 0, 0, 0],
	[1, 4, 1255, 31, 40, 0, 35, 0, 40, 20, 35, 0, 10],
	[1, 5, 1275, 62, 146, 0, 35, 0, 40, 20, 35, 0, 0],
	[1, 6, 1401, 82, 146, 0, 35, 0, 146, 20, 35, 0, 0],
	[1, 7, 1678, 102, 242, 5, 35, 0, 297, 20, 35, 0, 0],
	[1, 8, 2154, 112, 242, 10, 35, 0, 496, 20, 35, 0, 0],
	[1, 9, 2630, 122, 359, 15, 35, 0, 496, 20, 35, 0, 0],
	[1, 10, 3351, 121, 359, 20, 35, 0, 741, 20, 35, 0, 0],
	[1, 11, 3970, 120, 359, 25, 36, 0, 741, 22, 35, 0, 0],
	[1, 12, 4689, 119, 359, 30, 36, 0, 741, 22, 35, 0, 0],
	[2, 1, 5408, 118, 359, 35, 36, 0, 741, 22, 35, 0, 0],
	[2, 2, 6127, 152, 359, 40, 36, 0, 741, 22, 70, 0, 0],
	[2, 3, 6184, 167, 148, 32, 36, 0, 79, 22, 30, 0, 10],
	[2, 4, 6236, 182, 198, 24, 36, 0, 74, 22, 30, 0, 0],
	[2, 5, 6315, 192, 198, 16, 36, 0, 101, 22, 30, 0, 0],
	[2, 6, 6394, 202, 268, 8, 36, 1, 101, 22, 30, 0, 0],
	[2, 7, 6513, 205, 216, 0, 35, 0, 137, 18, 30, 0, 0],
	[2, 8, 6603, 213, 216, 0, 35, 0, 108, 18, 30, 0, 0],
	[2, 9, 6693, 221, 216, 0, 35, 0, 108, 18, 30, 0, 0],
	[2, 10, 6783, 229, 216, 0, 35, 0, 108, 18, 30, 0, 0],
	[2, 11, 6873, 277, 216, 0, 35, 0, 108, 18, 70, 0, 0],
	[2, 12, 6903, 297, 96, 0, 35, 0, 48, 18, 30, 0, 10],
	[3, 1, 6645, 317, 146, 0, 35, 0, 48, 18, 30, 0, 0],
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
		ReglesVille.construire(ville, "route", x + 8, 23)
		ReglesVille.construire(ville, "parcelle", x + 8, 22)
		ReglesVille.construire(ville, "parcelle", x + 8, 24)
	ReglesVille.construire(ville, "puits", 24, 21)
	ReglesVille.construire(ville, "puits", 28, 25)
	ReglesVille.construire(ville, "marche", 26, 25)
	ReglesVille.construire(ville, "ferme", 15, 21)
	ReglesVille.construire(ville, "ferme", 23, 26)
	ReglesVille.construire(ville, "grenier", 22, 25)
	ReglesVille.construire(ville, "temple", 30, 25)
	ReglesVille.construire(ville, "theatre", 26, 21)

	for m in range(1, 25):
		if m == 6:
			ReglesDepenses.changer_le_taux_d_impot(ville, "haut")
		if m == 10:
			ReglesVille.construire(ville, "vigiles", 27, 26)
		if m == 14:
			ReglesDepenses.changer_le_taux_d_impot(ville, "bas")
		if m == 18:
			ReglesVille.demolir(ville, 30, 25)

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
