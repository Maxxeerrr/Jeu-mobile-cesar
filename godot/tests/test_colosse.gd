extends GutTest
## Le Colosse du Roi Sans-Tête (REGLES.md, 17.3 et 17.4) : un étage = un sceau + ses oboles ; six petits bonus.

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()


func test_les_valeurs_sont_celles_de_regles_md() -> void:
	assert_eq(DonneesColosse.COUTS_DES_ETAGES, [2000, 10000, 40000, 150000, 300000, 300000] as Array[int])
	assert_eq(ReglesColosse.nombre_d_etages(), 6)
	assert_eq(DonneesColosse.NOMS_DES_ETAGES.size(), 6)
	assert_eq(DonneesColosse.BONUS_EXPLIQUES.size(), 6)


func test_sans_sceau_on_ne_batit_rien_meme_riche() -> void:
	ville.tresor = 100000
	assert_false(ReglesColosse.peut_batir_l_etage(ville))
	assert_false(ReglesColosse.batir_l_etage(ville))
	assert_eq(ville.tresor, 100000)


func test_un_sceau_et_ses_oboles_batissent_le_socle() -> void:
	ville.sceaux = 1
	var socle: int = DonneesColosse.COUTS_DES_ETAGES[0]
	ville.tresor = socle + 100
	assert_true(ReglesColosse.batir_l_etage(ville))
	assert_eq(ville.etages_du_colosse, 1)
	assert_eq(ville.tresor, 100)
	assert_false(ReglesColosse.a_un_sceau_en_attente(ville), "le médaille a servi")


func test_un_sceau_sans_assez_d_oboles_attend() -> void:
	ville.sceaux = 1
	ville.tresor = DonneesColosse.COUTS_DES_ETAGES[0] - 1
	assert_true(ReglesColosse.a_un_sceau_en_attente(ville))
	assert_false(ReglesColosse.batir_l_etage(ville))
	assert_eq(ville.tresor, DonneesColosse.COUTS_DES_ETAGES[0] - 1)


func test_le_colosse_s_arrete_a_la_couronne() -> void:
	ville.sceaux = 9
	ville.tresor = 2000000
	var total := 0
	for cout in DonneesColosse.COUTS_DES_ETAGES:
		total += cout
	for i in 6:
		assert_true(ReglesColosse.batir_l_etage(ville))
	assert_eq(ville.tresor, 2000000 - total)
	assert_false(ReglesColosse.batir_l_etage(ville))
	assert_eq(ReglesColosse.cout_du_prochain_etage(ville), -1)
	assert_false(ReglesColosse.a_un_sceau_en_attente(ville))


func test_les_bonus_s_ajoutent_etage_par_etage() -> void:
	assert_eq(ReglesColosse.facteur_des_flammes(ville), 1.0)
	assert_eq(ReglesColosse.part_de_la_penalite(ville), DonneesDecrets.PENALITE_PART_DU_TRESOR)
	ville.etages_du_colosse = 1
	assert_almost_eq(ReglesColosse.facteur_des_flammes(ville), 0.8, 0.0001)
	assert_eq(ReglesColosse.offrandes_en_plus_par_jardin(ville), 0)
	ville.etages_du_colosse = 6
	assert_eq(ReglesColosse.offrandes_en_plus_par_jardin(ville), 2)
	assert_almost_eq(ReglesColosse.facteur_du_sacrifice(ville), 0.9, 0.0001)
	assert_eq(ReglesColosse.calme_en_plus(ville), 1)
	assert_almost_eq(ReglesColosse.facteur_de_l_impot(ville), 1.05, 0.0001)
	assert_eq(ReglesColosse.part_de_la_penalite(ville), 0.05)


func test_le_bonus_du_jardin_et_du_sacrifice_touchent_les_regles() -> void:
	assert_true(ReglesVille.construire(ville, "ferme", 2, 2).ok)
	var sans := ReglesImprevus.production_de_la_ferme(ville, 2, 2)
	ville.etages_du_colosse = 2
	assert_eq(ReglesImprevus.production_de_la_ferme(ville, 2, 2), sans + 2)
	assert_true(ReglesVille.construire(ville, "parcelle", 5, 5).ok)
	ReglesCarte.lire_case(ville.carte, 5, 5).maison.niveau = "palais"
	var tribut := ReglesDepenses.tribut_prevu(ville)
	ville.etages_du_colosse = 3
	assert_eq(ReglesDepenses.tribut_prevu(ville), floori(tribut * 0.9))


## Mission 2 : le sacrifice qu'on paie vraiment (déclaration honnête ou non) profite aussi du bonus.
func test_le_bonus_du_sacrifice_joue_sur_le_sacrifice_paye() -> void:
	assert_true(ReglesVille.construire(ville, "parcelle", 5, 5).ok)
	ReglesCarte.lire_case(ville.carte, 5, 5).maison.niveau = "palais"
	var honnete := ReglesDepenses.tribut_declare(ville, "honnete")
	var arrangee := ReglesDepenses.tribut_declare(ville, "arrangee")
	assert_gt(honnete, 0)
	ville.etages_du_colosse = 3
	assert_eq(ReglesDepenses.tribut_declare(ville, "honnete"), floori(honnete * 0.9))
	assert_eq(ReglesDepenses.tribut_declare(ville, "arrangee"), floori(arrangee * 0.9))
	assert_eq(ReglesDepenses.tribut_declare(ville, "honnete"), ReglesDepenses.tribut_prevu(ville), "honnête = taxe du Roi complet")


func test_la_couronne_divise_la_penalite_par_deux() -> void:
	ville.decret = "silence"
	ville.decret_depart = {"petitAutel": 0, "bassin": -1, "ames": 0}
	ville.tresor = 10000
	ville.etages_du_colosse = 6
	var jugement := ReglesDecrets.juger(ville, 10000)
	assert_false(jugement["respecte"])
	assert_eq(jugement["penalite"], 500)


func test_etages_et_palier_sont_sauvegardes() -> void:
	ville.etages_du_colosse = 3
	ville.palier = 2
	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))
	assert_eq(relue.etages_du_colosse, 3)
	assert_eq(relue.palier, 2)


func test_une_ancienne_sauvegarde_n_a_ni_etage_ni_palier() -> void:
	var donnees := Sauvegarde.vers_dictionnaire(ville)
	donnees.erase("etages_du_colosse")
	donnees.erase("palier")
	var relue := Sauvegarde.depuis_dictionnaire(donnees)
	assert_eq(relue.etages_du_colosse, 0)
	assert_eq(relue.palier, 0)
