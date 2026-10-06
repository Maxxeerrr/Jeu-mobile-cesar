extends GutTest
## Garde-fou de rapidité (traduction de src/sim/rapidite.test.ts).
##
## La couverture des services est recalculée à la demande, sans rien garder en
## mémoire : c'est ce qui garantit qu'elle n'est jamais périmée. Ce test vérifie
## que ce choix reste tenable sur une ville deux fois plus grande que
## l'objectif du scénario (500 habitants).
##
## S'il se met à échouer un jour, c'est le signe qu'il faut revoir le calcul
## des rayons, pas monter le seuil.


func test_un_mois_coute_largement_moins_qu_un_battement_d_horloge() -> void:
	var ville := ReglesVille.creer_ville()
	ville.tresor = 1000000

	var poses := 0

	for y in range(12, 30):
		for x in range(12, 30):
			if poses >= 200:
				break
			if ReglesVille.construire(ville, "route" if x % 3 == 0 else "parcelle", x, y).ok:
				poses += 1

	ReglesVille.construire(ville, "puits", 20, 11)
	ReglesVille.construire(ville, "marche", 21, 11)
	ReglesVille.construire(ville, "temple", 22, 11)
	ReglesVille.construire(ville, "theatre", 23, 11)
	ville.ble = 100000

	for i in 24:
		ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	var debut := Time.get_ticks_usec()

	for i in 20:
		ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	var par_mois := (Time.get_ticks_usec() - debut) / 1000.0 / 20.0

	gut.p("  → %d bâtiments, %d habitants : %.1f ms par mois" % [poses, ReglesMaisons.population(ville), par_mois])

	assert_lt(par_mois, 500.0)
