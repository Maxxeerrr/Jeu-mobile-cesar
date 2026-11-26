extends GutTest
## Session « jouable » (G10) : la couverture gardée en mémoire donne toujours le même résultat que le calcul complet.

const C := AidesDeTest.CENTRE_ESSAI


func _comparer(ville: Ville, etape: String) -> void:
	var gardee := ReglesRayons.couverture_de_la_ville(ville)
	var calculee := ReglesRayons._calculer_la_couverture(ville)
	for service in DonneesServices.SERVICES:
		assert_eq(gardee[service], calculee[service], "%s : %s" % [etape, service])


func test_la_memoire_suit_chaque_changement() -> void:
	var ville := AidesDeTest.ville_d_essai(AidesDeTest.COTE_ESSAI, true)
	ReglesVille.construire(ville, "route", C, C)
	ReglesVille.construire(ville, "parcelle", C, C + 1)
	ReglesCarte.lire_case(ville.carte, C, C + 1).maison.niveau = "tente"
	_comparer(ville, "départ")
	ReglesVille.construire(ville, "puits", C + 1, C + 1)
	_comparer(ville, "un puits posé")
	ReglesVille.construire(ville, "marche", C + 2, C + 1)
	ReglesMainDOeuvre.repartir(ville)
	_comparer(ville, "un marché (travailleurs répartis)")
	ville.ble = 0
	_comparer(ville, "grenier vide : le marché ne sert plus")
	ville.ble = 100
	ReglesCarte.lire_case(ville.carte, C + 2, C + 1).au_repos = true
	_comparer(ville, "marché en pause")
	ReglesVille.demolir(ville, C + 1, C + 1)
	_comparer(ville, "puits démoli")


func test_on_ne_peut_pas_abimer_la_memoire_en_changeant_le_resultat() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ReglesVille.construire(ville, "puits", C, C)
	var premiere := ReglesRayons.couverture_de_la_ville(ville)
	premiere.erase("eau")
	assert_true(ReglesRayons.couverture_de_la_ville(ville).has("eau"))
