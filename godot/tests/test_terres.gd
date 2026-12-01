extends GutTest
## Les nouvelles terres (REGLES.md, section 23 ; décision de Max le 2026-12-01).


## Une ville sur une carte de 64 × 64 toute en terre, riche, à l'an donné.
func _ville_de_64(an: int = 4) -> Ville:
	var dessin: Array[String] = []
	for y in DonneesTerres.COTE_DE_LA_CARTE:
		dessin.append(".".repeat(DonneesTerres.COTE_DE_LA_CARTE))
	var ville := Ville.new(ReglesCarte.creer_carte_depuis_dessin(dessin), 1000000)
	ville.date = DateJeu.new(an, 1)
	return ville


func test_les_valeurs_sont_celles_de_regles_md() -> void:
	assert_eq(DonneesTerres.COTE_DE_LA_CARTE, 64)
	assert_eq(DonneesTerres.LARGEUR_DE_L_ANNEAU, 8)
	assert_eq(DonneesTerres.PRIX_DES_TERRES, [15000, 30000, 60000, 100000] as Array[int])
	assert_eq(DonneesTerres.PREMIER_AN, 4)


func test_les_4_terres_ont_la_meme_taille_et_entourent_le_coeur() -> void:
	var total := 0
	for terre in DonneesTerres.TERRES:
		assert_eq(ReglesTerres.cases_de(terre).size(), 448, terre)
		total += ReglesTerres.cases_de(terre).size()
	assert_eq(total, 64 * 64 - 48 * 48, "tout l'anneau, sans trou ni chevauchement")
	assert_eq(ReglesTerres.terre_de(8, 8), "", "le coin du cœur est ouvert")
	assert_eq(ReglesTerres.terre_de(55, 55), "")
	assert_eq(ReglesTerres.terre_de(0, 0), "nord")
	assert_eq(ReglesTerres.terre_de(63, 0), "est")
	assert_eq(ReglesTerres.terre_de(63, 63), "sud")
	assert_eq(ReglesTerres.terre_de(0, 63), "ouest")


func test_on_ne_construit_ni_ne_deblaie_sur_une_terre_scellee() -> void:
	var ville := _ville_de_64()
	assert_true(ReglesTerres.est_scellee(ville, 3, 3))
	var refus := ReglesVille.construire(ville, "route", 3, 3)
	assert_false(refus.ok)
	assert_eq(refus.raison, Resultat.TERRE_SCELLEE)
	assert_true(ReglesVille.construire(ville, "route", 20, 20).ok, "le cœur est ouvert")
	ReglesCarte.lire_case(ville.carte, 2, 2).terrain = DonneesCarte.TERRAIN_ROCHER
	assert_eq(ReglesVille.peut_demolir(ville, 2, 2).raison, Resultat.TERRE_SCELLEE)


func test_une_ancienne_carte_de_48_n_a_pas_de_terres() -> void:
	var ville := AidesDeTest.ville_d_essai()
	assert_false(ReglesTerres.a_des_terres(ville))
	assert_false(ReglesTerres.est_scellee(ville, 0, 0))
	assert_eq(ReglesTerres.raison_du_refus(ville, "nord"), ReglesTerres.PAS_DE_TERRES)


func test_une_terre_de_plus_chaque_annee_des_l_an_4() -> void:
	var ville := _ville_de_64(3)
	assert_eq(ReglesTerres.nombre_permis(ville), 0)
	assert_eq(ReglesTerres.raison_du_refus(ville, "nord"), ReglesTerres.PAS_ENCORE)
	ville.date = DateJeu.new(4, 1)
	assert_eq(ReglesTerres.nombre_permis(ville), 1)
	assert_eq(ReglesTerres.acheter(ville, "est"), ReglesTerres.ACHAT_POSSIBLE)
	assert_eq(ReglesTerres.raison_du_refus(ville, "nord"), ReglesTerres.PAS_ENCORE, "une seule la 1re année")
	assert_eq(ReglesTerres.an_de_la_prochaine_permission(ville), 5)
	ville.date = DateJeu.new(9, 1)
	assert_eq(ReglesTerres.nombre_permis(ville), 4, "jamais plus que les 4 terres")


func test_acheter_paie_le_prix_de_la_prochaine_et_ouvre_ses_cases() -> void:
	var ville := _ville_de_64(10)
	var tresor := ville.tresor
	assert_eq(ReglesTerres.acheter(ville, "ouest"), ReglesTerres.ACHAT_POSSIBLE)
	assert_eq(ville.tresor, tresor - 15000, "la 1re achetée est la moins chère")
	assert_false(ReglesTerres.est_scellee(ville, 2, 30))
	assert_true(ReglesVille.construire(ville, "route", 2, 30).ok)
	assert_eq(ReglesTerres.acheter(ville, "ouest"), ReglesTerres.DEJA_ACHETEE)
	assert_eq(ReglesTerres.prix_de_la_prochaine(ville), 30000)
	ReglesTerres.acheter(ville, "nord")
	ReglesTerres.acheter(ville, "sud")
	ReglesTerres.acheter(ville, "est")
	assert_eq(ville.tresor, tresor - 205000 - ReglesVille.cout_de("route"), "les 4 terres, et la route posée en chemin")
	assert_eq(ReglesTerres.prix_de_la_prochaine(ville), -1)


func test_sans_assez_d_or_rien_ne_change() -> void:
	var ville := _ville_de_64()
	ville.tresor = 14999
	assert_eq(ReglesTerres.acheter(ville, "nord"), ReglesTerres.PAS_ASSEZ_D_OR)
	assert_eq(ville.tresor, 14999)
	assert_true(ville.terres_achetees.is_empty())


func test_les_terres_achetees_sont_sauvegardees() -> void:
	var ville := _ville_de_64(6)
	ReglesTerres.acheter(ville, "sud")
	ReglesTerres.acheter(ville, "nord")
	var relue := Sauvegarde.depuis_dictionnaire(JSON.parse_string(JSON.stringify(Sauvegarde.vers_dictionnaire(ville))))
	assert_eq(relue.terres_achetees, ["sud", "nord"] as Array[String])
	assert_false(ReglesTerres.est_scellee(relue, 30, 60))
	assert_true(ReglesTerres.est_scellee(relue, 60, 30))
