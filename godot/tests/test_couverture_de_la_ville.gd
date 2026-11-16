extends GutTest
## Les calculs « toute la ville en un seul passage » (rapides) doivent donner exactement le même
## résultat que les calculs case par case (ReglesRayons.services_qui_couvrent,
## ReglesMaisons.nuisance_la_plus_forte, ReglesMaisons.niveau_atteignable).

var ville: Ville


## Une ville variée : chemins, tous les bâtiments du jeu, des maisons de tous niveaux, et
## quelques bâtiments à l'arrêt.
func before_each() -> void:
	ville = AidesDeTest.ville_neuve()
	ville.tresor = 100000000
	var batiments: Array = DonneesBatiments.BATIMENTS.keys()
	var niveaux := DonneesMaisons.NIVEAUX_MAISON
	var compte := 0
	for y in ville.carte.hauteur:
		for x in ville.carte.largeur:
			if x % 4 == 0:
				ReglesVille.construire(ville, "route", x, y)
			elif (x * 5 + y * 3) % 11 == 0:
				if ReglesVille.construire(ville, batiments[compte % batiments.size()], x, y).ok and compte % 5 == 0:
					ReglesCarte.lire_case(ville.carte, x, y).travailleurs_manquants = 1
				compte += 1
			elif (x + y) % 3 != 0 and ReglesVille.construire(ville, "parcelle", x, y).ok:
				ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = niveaux[(x * 7 + y) % niveaux.size()]


func test_la_couverture_de_la_ville_vaut_celle_de_chaque_case() -> void:
	for approvisionnement: Variant in [null, true, false]:
		var toute := ReglesRayons.couverture_de_la_ville(ville, approvisionnement)
		var differences := 0
		for y in ville.carte.hauteur:
			for x in ville.carte.largeur:
				var attendue := ReglesRayons.services_qui_couvrent(ville, x, y, approvisionnement)
				if ReglesRayons.couverture_de_la_case(toute, y * ville.carte.largeur + x) != attendue:
					differences += 1
		assert_eq(differences, 0, "approvisionnement = %s" % str(approvisionnement))


func test_la_ville_d_essai_a_bien_des_services_et_des_trous() -> void:
	# Sans cela, le test précédent ne prouverait rien.
	var eau: PackedByteArray = ReglesRayons.couverture_de_la_ville(ville)["eau"]
	assert_gt(eau.count(1), 0)
	assert_gt(eau.count(0), 0)


func test_les_rangs_permis_valent_la_nuisance_la_plus_forte_de_chaque_case() -> void:
	var rangs := ReglesMaisons.rangs_permis_par_les_nuisances(ville)
	var dernier := DonneesMaisons.NIVEAUX_MAISON.size() - 1
	var differences := 0
	var genees := 0
	for y in ville.carte.hauteur:
		for x in ville.carte.largeur:
			var nuisance := ReglesMaisons.nuisance_la_plus_forte(ville, x, y)
			var attendu := dernier if nuisance.is_empty() else ReglesMaisons.rang_de(nuisance["niveau_max"])
			if not nuisance.is_empty():
				genees += 1
			if rangs[y * ville.carte.largeur + x] != attendu:
				differences += 1
	assert_eq(differences, 0)
	assert_gt(genees, 0, "la ville d'essai a des nuisances")


func test_l_evolution_des_maisons_suit_le_niveau_atteignable_de_chaque_case() -> void:
	for approvisionnement: Variant in [true, false]:
		# Ce que chaque maison devrait devenir, calculé case par case avant l'évolution.
		var attendus := {}
		for m in ReglesMaisons.maisons_de_la_ville(ville):
			var etat: EtatMaison = m["etat"]
			var rang := ReglesMaisons.rang_de(etat.niveau)
			var possible := ReglesMaisons.rang_de(ReglesMaisons.niveau_atteignable(ville, m["x"], m["y"], approvisionnement))
			var monte := possible > rang and etat.mois_de_patience + 1 >= DonneesMaisons.MOIS_POUR_MONTER_DUN_NIVEAU
			attendus[Vector2i(m["x"], m["y"])] = maxi(possible, rang - DonneesMaisons.NIVEAUX_PERDUS_PAR_MOIS) if possible < rang else (rang + 1 if monte else rang)
		ReglesMaisons.faire_evoluer_les_maisons(ville, approvisionnement)
		var differences := 0
		for m in ReglesMaisons.maisons_de_la_ville(ville):
			if ReglesMaisons.rang_de((m["etat"] as EtatMaison).niveau) != attendus[Vector2i(m["x"], m["y"])]:
				differences += 1
		assert_eq(differences, 0, "approvisionnement = %s" % str(approvisionnement))
