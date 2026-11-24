extends GutTest
## Tests de l'audit du Roi Sans-Tête (REGLES.md, section 14) : la déclaration
## d'âmes, le contrôle, l'amende.

const C := AidesDeTest.CENTRE_ESSAI

var ville: Ville


## Une ville de 25 âmes (un caveau, avec son puits) : le sacrifice complet vaut 75 oboles.
func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()
	ReglesVille.construire(ville, "parcelle", C, C)
	ReglesCarte.lire_case(ville.carte, C, C).maison.niveau = "villa"
	# Un puits à côté : sans oubli, l'habitation ferait monter le mécontentement.
	ReglesVille.construire(ville, "puits", C + 1, C)
	ville.date = DateJeu.new(2, 12)
	ville.tresor = 1000


func test_les_valeurs_sont_celles_de_regles() -> void:
	assert_eq(DonneesEconomie.DECLARATIONS, ["honnete", "arrangee", "truquee"])
	assert_eq(DonneesEconomie.DECLARATION_DE_DEPART, "honnete")
	assert_eq_deep(DonneesEconomie.DECLARATION, {
		"honnete": {"nom": "Honnête", "part": 100, "controle": 0.0},
		"arrangee": {"nom": "Un peu fausse", "part": 75, "controle": 0.25},
		"truquee": {"nom": "Très fausse", "part": 50, "controle": 0.5},
	})
	assert_eq(DonneesEconomie.AMENDE_PAR_OBOLE_CACHEE, 2)
	assert_eq(DonneesEconomie.MECONTENTEMENT_DU_CONTROLE, 10)


func test_une_ville_neuve_declare_honnetement() -> void:
	assert_eq(AidesDeTest.ville_neuve().declaration, "honnete")


func test_on_ne_declare_que_pendant_l_avertissement_d_une_annee_de_sacrifice() -> void:
	ville.date = DateJeu.new(2, 8)
	assert_false(ReglesDepenses.changer_la_declaration(ville, "truquee"), "trop tôt dans l'année")
	ville.date = DateJeu.new(1, 12)
	assert_false(ReglesDepenses.changer_la_declaration(ville, "truquee"), "l'an 1 est exempté")
	assert_eq(ville.declaration, "honnete")

	ville.date = DateJeu.new(2, 9)
	assert_true(ReglesDepenses.changer_la_declaration(ville, "truquee"))
	assert_eq(ville.declaration, "truquee")


func test_une_declaration_inconnue_est_refusee() -> void:
	assert_false(ReglesDepenses.changer_la_declaration(ville, "n_importe_quoi"))
	assert_eq(ville.declaration, "honnete")


func test_le_sacrifice_declare_compte_les_ames_declarees() -> void:
	assert_eq(ReglesDepenses.tribut_declare(ville, "honnete"), 75)
	# 75 % de 25 âmes = 18 âmes (arrondi vers le bas) ; 50 % = 12 âmes.
	assert_eq(ReglesDepenses.tribut_declare(ville, "arrangee"), 54)
	assert_eq(ReglesDepenses.tribut_declare(ville, "truquee"), 36)


func test_l_amende_vaut_deux_fois_la_somme_cachee() -> void:
	assert_eq(ReglesDepenses.amende_du_controle(ville, "honnete"), 0)
	assert_eq(ReglesDepenses.amende_du_controle(ville, "arrangee"), (75 - 54) * 2)
	assert_eq(ReglesDepenses.amende_du_controle(ville, "truquee"), (75 - 36) * 2)


func test_sans_controle_on_ne_paie_que_la_part_declaree() -> void:
	ReglesDepenses.changer_la_declaration(ville, "truquee")

	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(rapport["tribut"], 36)
	assert_eq(rapport["amende"], 0)
	assert_false(rapport["controle"])
	assert_eq(rapport["declaration"], "truquee")
	# + 25 d'impôt, − 1 d'entretien du puits, − 36 de sacrifice
	assert_eq(ville.tresor, 1000 + 25 - 1 - 36)
	assert_eq(ville.mecontentement, 0)


func test_un_controle_fait_payer_tout_plus_l_amende_et_fache_la_ville() -> void:
	ReglesDepenses.changer_la_declaration(ville, "arrangee")

	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.toujours())

	assert_true(rapport["controle"])
	assert_eq(rapport["tribut"], 75)
	assert_eq(rapport["amende"], 42)
	assert_false(rapport["tribut_impaye"])
	assert_eq(ville.tresor, 1000 + 25 - 1 - 75 - 42)
	assert_eq(ville.mecontentement, 10)


func test_une_declaration_honnete_n_est_jamais_controlee() -> void:
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.toujours())

	assert_false(rapport["controle"])
	assert_eq(rapport["tribut"], 75)
	assert_eq(rapport["amende"], 0)


func test_une_amende_trop_lourde_compte_comme_un_sacrifice_impaye() -> void:
	ville.tresor = 61 # assez pour la part truquée (36), pas pour 75 + 78
	ReglesDepenses.changer_la_declaration(ville, "truquee")

	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.toujours())

	assert_true(rapport["tribut_impaye"])
	assert_lt(ville.tresor, 0)
	# + 20 (impayé) + 10 (contrôle) + 5 (trésor négatif)
	assert_eq(ville.mecontentement, 35)


func test_la_declaration_repart_a_honnete_apres_le_sacrifice() -> void:
	ReglesDepenses.changer_la_declaration(ville, "truquee")

	ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_eq(ville.declaration, "honnete")


func test_la_declaration_est_sauvegardee() -> void:
	ReglesDepenses.changer_la_declaration(ville, "arrangee")

	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))

	assert_eq(relue.declaration, "arrangee")


func test_une_partie_enregistree_avant_l_audit_se_relit_en_honnete() -> void:
	var donnees: Dictionary = JSON.parse_string(Sauvegarde.vers_texte(ville))
	donnees.erase("declaration")

	var relue := Sauvegarde.depuis_texte(JSON.stringify(donnees))

	assert_not_null(relue)
	assert_eq(relue.declaration, "honnete")
