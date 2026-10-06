extends GutTest
## Tests des dépenses (traduction de src/sim/depenses.test.ts).

const C := AidesDeTest.CENTRE_ESSAI

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()


## Pose une habitation déjà montée au niveau voulu, sans attendre.
func _poser_une_villa(x: int, y: int) -> void:
	ReglesVille.construire(ville, "parcelle", x, y)
	ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = "villa"


func _mois() -> Dictionary:
	return ReglesTemps.passer_un_mois(ville, Hasard.jamais())


# ─── entretien mensuel (REGLES.md, 10.1) ───

func test_reprend_la_table_de_regles() -> void:
	var entretiens := {}
	for id in DonneesBatiments.IDENTIFIANTS_BATIMENTS:
		entretiens[id] = DonneesBatiments.BATIMENTS[id]["entretien"]

	assert_eq_deep(entretiens, {
		"route": 0,
		"parcelle": 0,
		"ferme": 2,
		"grenier": 3,
		"marche": 2,
		"puits": 1,
		"fontaine": 2,
		"thermes": 4,
		"temple": 4,
		"grandTemple": 9,
		"ecole": 3,
		"theatre": 5,
		"arene": 10,
		"petitAutel": 2,
		"bassin": 1,
		"bains": 9,
		"forum": 13,
		"odeon": 3,
		"vigiles": 2,
	})


func test_additionne_l_entretien_de_tous_les_batiments() -> void:
	ReglesVille.construire(ville, "route", C, C)
	ReglesVille.construire(ville, "parcelle", C + 1, C)
	ReglesVille.construire(ville, "temple", C + 2, C)
	ReglesVille.construire(ville, "forum", C + 3, C)

	assert_eq(ReglesDepenses.entretien_du_mois(ville), 4 + 13)


func test_est_preleve_chaque_mois_meme_sous_zero() -> void:
	ReglesVille.construire(ville, "arene", C, C)
	ville.tresor = 3

	var rapport := _mois()

	assert_eq(rapport["entretien"], 10)
	assert_eq(ville.tresor, -7)


# ─── taux d'impôt (REGLES.md, 10.4) ───

func test_part_du_taux_normal() -> void:
	assert_eq(ville.taux_d_impot, "normal")


func test_bas_un_demi_denier_arrondi_vers_le_bas() -> void:
	assert_eq(ReglesDepenses.impot_pour(25, "bas"), 12)
	assert_eq(ReglesDepenses.impot_pour(30, "bas"), 15)


func test_normal_1_denier_haut_2_deniers() -> void:
	assert_eq(ReglesDepenses.impot_pour(25, "normal"), 25)
	assert_eq(ReglesDepenses.impot_pour(25, "haut"), 50)


func test_le_changement_de_taux_compte_des_le_mois_suivant() -> void:
	_poser_une_villa(C, C)
	ville.tresor = 0
	ReglesDepenses.changer_le_taux_d_impot(ville, "haut")

	var rapport := _mois()

	assert_eq(rapport["impots"], 50)
	assert_eq(ville.tresor, 50)


# ─── tribut à Rome (REGLES.md, 10.3) ───

func test_tombe_au_mois_12_a_partir_de_l_an_2_seulement() -> void:
	assert_false(ReglesDepenses.est_le_mois_du_tribut(DateJeu.new(1, 12)))
	assert_false(ReglesDepenses.est_le_mois_du_tribut(DateJeu.new(2, 11)))
	assert_true(ReglesDepenses.est_le_mois_du_tribut(DateJeu.new(2, 12)))
	assert_true(ReglesDepenses.est_le_mois_du_tribut(DateJeu.new(5, 12)))


func test_vaut_3_deniers_par_habitant() -> void:
	_poser_une_villa(C, C)

	assert_eq(ReglesDepenses.tribut_prevu(ville), 75)


func test_compte_les_mois_restants_avant_l_echeance() -> void:
	assert_eq(ReglesDepenses.mois_avant_le_tribut(DateJeu.new(1, 1)), 23)
	assert_eq(ReglesDepenses.mois_avant_le_tribut(DateJeu.new(1, 12)), 12)
	assert_eq(ReglesDepenses.mois_avant_le_tribut(DateJeu.new(2, 9)), 3)
	assert_eq(ReglesDepenses.mois_avant_le_tribut(DateJeu.new(2, 12)), 0)
	assert_eq(ReglesDepenses.mois_avant_le_tribut(DateJeu.new(3, 1)), 11)


func test_previent_3_mois_avant_pas_plus_tot() -> void:
	assert_false(ReglesDepenses.tribut_en_approche(DateJeu.new(2, 8)))
	assert_true(ReglesDepenses.tribut_en_approche(DateJeu.new(2, 9)))
	assert_true(ReglesDepenses.tribut_en_approche(DateJeu.new(2, 12)))
	assert_false(ReglesDepenses.tribut_en_approche(DateJeu.new(1, 12)))


func test_est_preleve_a_l_echeance_sans_penalite_si_le_tresor_suffit() -> void:
	_poser_une_villa(C, C)
	ville.date = DateJeu.new(2, 12)
	ville.tresor = 1000

	var rapport := _mois()

	assert_eq(rapport["tribut"], 75)
	assert_false(rapport["tribut_impaye"])
	# + 25 d'impôt, − 75 de tribut
	assert_eq(ville.tresor, 950)


func test_n_est_pas_preleve_en_an_1() -> void:
	_poser_une_villa(C, C)
	ville.date = DateJeu.new(1, 12)

	assert_eq(_mois()["tribut"], 0)


func test_tresor_insuffisant_preleve_quand_meme_et_plus_20_de_mecontentement() -> void:
	_poser_une_villa(C, C)
	ReglesVille.construire(ville, "puits", C + 1, C)
	ville.date = DateJeu.new(2, 12)
	ville.tresor = 0

	var rapport := _mois()

	assert_true(rapport["tribut_impaye"])
	# + 25 d'impôt, − 1 d'entretien, − 75 de tribut
	assert_eq(ville.tresor, -51)
	# +20 pour le tribut, +5 pour le trésor négatif
	assert_eq(ville.mecontentement, 25)
