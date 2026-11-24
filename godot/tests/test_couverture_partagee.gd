extends GutTest
## Plan des à-coups (2026-11-24, option B) : la couverture des services est calculée une fois et passée en paramètre
## facultatif aux fonctions qui en ont besoin (ReglesRayons.couverture_ou_calcul). Ces tests vérifient :
## - l'ÉQUIVALENCE : avec ou sans couverture donnée, chaque fonction rend exactement le même résultat ;
## - la NON-PÉREMPTION : au fil d'une partie (poses, démolitions, retour, repos, grenier vide, mois avec imprévus),
##   la photo de l'interface (TableauDeBord.photo) dit toujours la même chose qu'un calcul neuf ;
## - le comptage unique des services par case (audit A1).

const C := AidesDeTest.CENTRE_ESSAI

var ville: Ville
var _hasard_du_test := RandomNumberGenerator.new()


func before_each() -> void:
	# Avec la main-d'œuvre : des bâtiments peuvent être à l'arrêt, ce qui change la couverture.
	ville = AidesDeTest.ville_d_essai(AidesDeTest.COTE_ESSAI, true)
	_hasard_du_test.seed = 2026


func _hasard() -> Callable:
	return func() -> float: return _hasard_du_test.randf()


## Un quartier : des habitations le long d'un chemin, et quelques services autour.
func _batir_un_quartier() -> void:
	for x in range(3, 18):
		ReglesVille.construire(ville, "route", x, C)
	for x in range(3, 18):
		ReglesVille.construire(ville, "parcelle", x, C - 1)
		ReglesVille.construire(ville, "parcelle", x, C + 1)
	for x in range(3, 18, 2):
		ReglesVille.construire(ville, "parcelle", x, C - 2)
	ReglesVille.construire(ville, "puits", 4, C + 2)
	ReglesVille.construire(ville, "bains", 9, C + 2)
	ReglesVille.construire(ville, "temple", 14, C + 2)
	ReglesVille.construire(ville, "marche", 6, C - 3)
	ReglesVille.construire(ville, "grenier", 16, C + 3)
	ReglesVille.construire(ville, "ferme", 2, C + 3)


## Tout ce qui lit la couverture, demandé avec la couverture donnée, puis sans : les deux doivent être égaux.
func _verifier_l_equivalence(etape: String) -> void:
	var couverture := ReglesRayons.couverture_de_la_ville(ville)
	assert_eq(ReglesRayons.couverture_ou_calcul(ville, couverture), couverture, etape + " : couverture donnée rendue telle quelle")
	assert_eq(ReglesRayons.couverture_ou_calcul(ville, {}), couverture, etape + " : sans couverture, calcul neuf")
	assert_eq(ReglesMecontentement.habitations_sans_eau(ville, couverture), ReglesMecontentement.habitations_sans_eau(ville),
			etape + " : sans eau")
	var causes := {"famine": ville.mois_de_famine > 0, "tribut_impaye": false}
	assert_eq(ReglesMecontentement.variation_du_mecontentement(ville, causes, couverture),
			ReglesMecontentement.variation_du_mecontentement(ville, causes), etape + " : variation du mécontentement")
	assert_eq(ReglesImprevus.habitations_exposees_a_la_contagion(ville, couverture),
			ReglesImprevus.habitations_exposees_a_la_contagion(ville), etape + " : exposées à la contagion")
	for services in [1, DonneesMaisons.SERVICES_POUR_UNE_MAISON_SERVIE, 3, DonneesMaisons.SERVICES_POUR_UNE_MAISON_ALLUMEE]:
		assert_eq(ReglesDecrets.maisons_servies(ville, services, couverture), ReglesDecrets.maisons_servies(ville, services),
				etape + " : maisons servies par %d services" % services)
	assert_eq(ReglesDecrets.progression(ville, couverture), ReglesDecrets.progression(ville), etape + " : progression du décret")
	assert_eq(CarteDeLumiere.calculer(ville, couverture).etats, CarteDeLumiere.calculer(ville).etats, etape + " : lumière")


## La photo de l'interface, prise maintenant, comparée à un calcul neuf de chaque chiffre.
func _verifier_la_photo(etape: String) -> void:
	var photo := TableauDeBord.photo(ville)
	assert_eq(photo["couverture"], ReglesRayons.couverture_de_la_ville(ville), etape + " : couverture de la photo")
	assert_eq(photo["population"], ReglesMaisons.population(ville), etape + " : âmes")
	assert_eq(photo["score"], ReglesScenario.score(ville), etape + " : score")
	assert_eq(photo["sans_eau"], ReglesMecontentement.habitations_sans_eau(ville), etape + " : sans eau")
	assert_eq(photo["variation_mecontentement"], ReglesMecontentement.variation_du_mecontentement(ville,
			{"famine": ville.mois_de_famine > 0, "tribut_impaye": false}), etape + " : variation")
	assert_eq(photo["exposees"], ReglesImprevus.habitations_exposees_a_la_contagion(ville), etape + " : contagion")
	assert_eq(photo["decret"], TableauDeBord.decret_affiche(ville), etape + " : décret affiché")
	# Les écrans construits avec la photo disent la même chose qu'avec une photo neuve prise par eux-mêmes.
	assert_eq(TableauDeBord.alertes(ville, photo), TableauDeBord.alertes(ville), etape + " : alertes")
	assert_eq(TableauDeBord.objectifs(ville, photo), TableauDeBord.objectifs(ville), etape + " : objectifs")


func _verifier(etape: String) -> void:
	_verifier_l_equivalence(etape)
	_verifier_la_photo(etape)


# ─── Comptage unique (A1) ───

func test_les_services_par_case_sont_la_somme_des_services() -> void:
	_batir_un_quartier()
	ReglesMainDOeuvre.repartir(ville)
	var couverture := ReglesRayons.couverture_de_la_ville(ville)
	var nombres := ReglesRayons.services_par_case(couverture)
	assert_eq(nombres.size(), ville.carte.cases.size())
	for index in nombres.size():
		var attendu := 0
		for service in DonneesServices.SERVICES:
			attendu += (couverture[service] as PackedByteArray)[index]
		assert_eq(nombres[index], attendu, "case %d" % index)


func test_le_decret_ville_vivante_et_la_lumiere_lisent_le_meme_seuil() -> void:
	assert_eq(int(DonneesDecrets.DEFINITIONS["ville_vivante"]["services"]), DonneesMaisons.SERVICES_POUR_UNE_MAISON_SERVIE)
	var c := Case.new("herbe")
	c.batiment = DonneesMaisons.BATIMENT_HABITATION
	c.maison = EtatMaison.new("maison")
	assert_eq(CarteDeLumiere.etat_de(c, DonneesMaisons.SERVICES_POUR_UNE_MAISON_SERVIE), CarteDeLumiere.TIEDE)
	assert_eq(CarteDeLumiere.etat_de(c, DonneesMaisons.SERVICES_POUR_UNE_MAISON_SERVIE - 1), CarteDeLumiere.FROIDE)
	assert_eq(CarteDeLumiere.etat_de(c, DonneesMaisons.SERVICES_POUR_UNE_MAISON_ALLUMEE), CarteDeLumiere.ALLUMEE)


# ─── Équivalence ───

func test_avec_ou_sans_couverture_donnee_le_resultat_est_le_meme() -> void:
	_verifier_l_equivalence("ville vide")
	_batir_un_quartier()
	ReglesMainDOeuvre.repartir(ville)
	_verifier_l_equivalence("quartier bâti")
	ville.decret = "ville_vivante"
	ville.decret_depart = {}
	_verifier_l_equivalence("décret Ville vivante en cours")


# ─── Non-péremption ───

func test_la_photo_suit_la_ville_a_chaque_changement() -> void:
	_verifier("ville vide")
	_batir_un_quartier()
	_verifier("pose d'un quartier")
	ville.decret = "ville_vivante"
	ville.decret_depart = {}
	ReglesMainDOeuvre.repartir(ville)
	_verifier("travailleurs répartis (bâtiments à l'arrêt)")
	ReglesVille.construire(ville, "fontaine", 12, C + 3)
	_verifier("pose d'une fontaine")
	ReglesVille.demolir(ville, 4, C + 2)
	_verifier("démolition du puits")
	ReglesVille.annuler_la_derniere_action(ville)
	_verifier("retour (le puits revient)")
	ReglesVille.basculer_le_repos(ville, 9, C + 2)
	_verifier("bains mis au repos")
	ReglesVille.basculer_le_repos(ville, 9, C + 2)
	_verifier("bains réveillés")
	ville.ble = 0
	_verifier("entrepôts vides (marché sans offrandes)")
	ville.ble = 500
	for mois in 18:
		ReglesTemps.passer_un_mois(ville, _hasard())
		_verifier("mois %d (imprévus tirés au hasard)" % (mois + 1))
	for mois in 3:
		ReglesTemps.passer_un_mois(ville, Hasard.toujours())
		_verifier("mois où tout arrive %d (feux, effondrements, contagion)" % (mois + 1))


func test_une_photo_prise_avant_un_changement_n_est_plus_juste() -> void:
	# Le contrat de l'option B : une photo ne vaut que pour l'état où elle a été prise. Ce test montre pourquoi
	# l'interface en reprend une à chaque rafraîchissement : après une démolition, l'ancienne couverture ment.
	_batir_un_quartier()
	var avant := TableauDeBord.photo(ville)
	ReglesVille.demolir(ville, 4, C + 2)
	assert_ne(avant["couverture"], ReglesRayons.couverture_de_la_ville(ville), "le puits démoli ne couvre plus personne")
	assert_eq(TableauDeBord.photo(ville)["couverture"], ReglesRayons.couverture_de_la_ville(ville))
