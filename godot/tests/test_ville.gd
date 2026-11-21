extends GutTest
## Tests de la ville (traduction de src/sim/ville.test.ts).

var ville: Ville
var herbe: Vector2i


func before_each() -> void:
	ville = AidesDeTest.ville_neuve()
	herbe = AidesDeTest.premiere_case(ville.carte, "herbe")


func _case(position: Vector2i) -> Case:
	return ReglesCarte.lire_case(ville.carte, position.x, position.y)


## Les premières cases d'herbe libres, dans l'ordre de la carte.
func _cases_d_herbe(nombre: int) -> Array[Vector2i]:
	return AidesDeTest.positions_du_terrain(ville.carte, "herbe", true).slice(0, nombre)


# ─── nouvelle ville ───

func test_commence_avec_2500_oboles_comme_dans_regles() -> void:
	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART)
	assert_eq(ville.tresor, 2500)


func test_commence_sans_aucun_batiment() -> void:
	assert_true(ville.carte.cases.all(func(c: Case) -> bool: return c.batiment == Case.AUCUN_BATIMENT))


# ─── coût des bâtiments ───

# Recopié de REGLES.md, sections 3 et 11. Si ce tableau et REGLES.md divergent,
# c'est le test qui doit sonner.
const COUTS: Array = [
	["route", 5],
	["parcelle", 10],
	["ferme", 150],
	["grenier", 220],
	["marche", 180],
	["puits", 60],
	["fontaine", 130],
	["thermes", 280],
	["temple", 300],
	["grandTemple", 700],
	["ecole", 250],
	["theatre", 380],
	["arene", 800],
	["petitAutel", 90],
	["bassin", 70],
	["bains", 450],
	["forum", 650],
	["odeon", 140],
	["vigiles", 100],
]


func test_chaque_batiment_coute_le_prix_de_regles(params = use_parameters(COUTS)) -> void:
	assert_eq(ReglesVille.cout_de(params[0]), params[1], "%s coûte %d deniers" % [params[0], params[1]])


func test_couvre_les_dix_neuf_batiments_de_regles() -> void:
	assert_eq(DonneesBatiments.BATIMENTS.size(), 19)


# ─── construire ───

func test_pose_le_batiment_sur_la_case() -> void:
	var resultat := ReglesVille.construire(ville, "puits", herbe.x, herbe.y)

	assert_true(resultat.ok)
	assert_eq(_case(herbe).batiment, "puits")


func test_debite_le_tresor_du_cout_exact() -> void:
	ReglesVille.construire(ville, "puits", herbe.x, herbe.y)

	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART - 60)


func test_debite_a_chaque_construction() -> void:
	var cases := _cases_d_herbe(3)

	ReglesVille.construire(ville, "route", cases[0].x, cases[0].y)
	ReglesVille.construire(ville, "temple", cases[1].x, cases[1].y)
	ReglesVille.construire(ville, "ferme", cases[2].x, cases[2].y)

	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART - 5 - 300 - 150)


func test_accepte_quand_le_tresor_vaut_exactement_le_cout() -> void:
	ville.tresor = 5

	assert_true(ReglesVille.construire(ville, "route", herbe.x, herbe.y).ok)
	assert_eq(ville.tresor, 0)


# ─── refus de construire ───

func test_refuse_en_dehors_de_la_carte_sur_les_quatre_bords() -> void:
	for position in [Vector2i(-1, 0), Vector2i(0, -1), Vector2i(48, 0), Vector2i(0, 48)]:
		var resultat := ReglesVille.construire(ville, "route", position.x, position.y)

		assert_false(resultat.ok)
		assert_eq(resultat.raison, Resultat.HORS_CARTE)

	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART)


func test_refuse_sur_l_eau() -> void:
	var eau := AidesDeTest.premiere_case(ville.carte, "eau")
	var resultat := ReglesVille.construire(ville, "route", eau.x, eau.y)

	assert_eq(resultat.raison, Resultat.TERRAIN_INTERDIT)
	assert_eq(_case(eau).batiment, Case.AUCUN_BATIMENT)
	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART)


func test_refuse_sur_un_rocher() -> void:
	var rocher := AidesDeTest.premiere_case(ville.carte, "rocher")
	var resultat := ReglesVille.construire(ville, "route", rocher.x, rocher.y)

	assert_eq(resultat.raison, Resultat.TERRAIN_INTERDIT)
	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART)


# ─── déblayer un rocher (REGLES.md, 1.1) ───

func test_le_deblaiement_coute_30_oboles_comme_dans_regles() -> void:
	assert_eq(DonneesCarte.COUT_DU_DEBLAIEMENT, 30)


func test_demolir_un_rocher_le_change_en_terre_contre_son_prix() -> void:
	var rocher := AidesDeTest.premiere_case(ville.carte, "rocher")

	assert_true(ReglesVille.peut_demolir(ville, rocher.x, rocher.y).ok)
	assert_true(ReglesVille.demolir(ville, rocher.x, rocher.y).ok)

	assert_eq(_case(rocher).terrain, "herbe")
	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART - DonneesCarte.COUT_DU_DEBLAIEMENT)
	assert_true(ReglesVille.construire(ville, "route", rocher.x, rocher.y).ok, "on construit dessus ensuite")


func test_sans_assez_d_oboles_le_rocher_reste() -> void:
	var rocher := AidesDeTest.premiere_case(ville.carte, "rocher")
	ville.tresor = DonneesCarte.COUT_DU_DEBLAIEMENT - 1

	var resultat := ReglesVille.demolir(ville, rocher.x, rocher.y)

	assert_eq(resultat.raison, Resultat.FONDS_INSUFFISANTS)
	assert_eq(_case(rocher).terrain, "rocher")
	assert_eq(ville.tresor, DonneesCarte.COUT_DU_DEBLAIEMENT - 1)


func test_retour_remet_le_rocher_et_rend_l_argent() -> void:
	var rocher := AidesDeTest.premiere_case(ville.carte, "rocher")
	ReglesVille.demolir(ville, rocher.x, rocher.y)
	ReglesVille.construire(ville, "puits", rocher.x, rocher.y)

	ReglesVille.annuler_la_derniere_action(ville)
	assert_eq(_case(rocher).terrain, "herbe", "le puits est défait, la terre reste")
	ReglesVille.annuler_la_derniere_action(ville)

	assert_eq(_case(rocher).terrain, "rocher")
	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART)


func test_l_eau_ne_se_deblaie_pas() -> void:
	var eau := AidesDeTest.premiere_case(ville.carte, "eau")

	assert_eq(ReglesVille.demolir(ville, eau.x, eau.y).raison, Resultat.CASE_VIDE)
	assert_eq(_case(eau).terrain, "eau")


func test_un_rocher_deblaye_est_garde_par_la_sauvegarde() -> void:
	var rocher := AidesDeTest.premiere_case(ville.carte, "rocher")
	ReglesVille.demolir(ville, rocher.x, rocher.y)

	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))

	assert_eq(ReglesCarte.lire_case(relue.carte, rocher.x, rocher.y).terrain, "herbe")


func test_refuse_sur_une_case_deja_occupee_sans_remplacer() -> void:
	ReglesVille.construire(ville, "puits", herbe.x, herbe.y)
	var tresor_apres_le_puits := ville.tresor

	var resultat := ReglesVille.construire(ville, "temple", herbe.x, herbe.y)

	assert_eq(resultat.raison, Resultat.CASE_OCCUPEE)
	assert_eq(_case(herbe).batiment, "puits")
	assert_eq(ville.tresor, tresor_apres_le_puits)


func test_refuse_s_il_manque_un_seul_denier() -> void:
	ville.tresor = 4

	var resultat := ReglesVille.construire(ville, "route", herbe.x, herbe.y)

	assert_eq(resultat.raison, Resultat.FONDS_INSUFFISANTS)
	assert_eq(_case(herbe).batiment, Case.AUCUN_BATIMENT)
	assert_eq(ville.tresor, 4)


func test_donne_un_message_lisible_avec_chaque_refus() -> void:
	var resultat := ReglesVille.construire(ville, "route", -1, -1)

	assert_false(resultat.ok)
	assert_gt(resultat.message.length(), 0)


# ─── démolir ───

func test_enleve_le_batiment_de_la_case() -> void:
	ReglesVille.construire(ville, "temple", herbe.x, herbe.y)

	var resultat := ReglesVille.demolir(ville, herbe.x, herbe.y)

	assert_true(resultat.ok)
	assert_eq(_case(herbe).batiment, Case.AUCUN_BATIMENT)


func test_ne_rembourse_rien_0_pourcent() -> void:
	ReglesVille.construire(ville, "theatre", herbe.x, herbe.y)
	var tresor_apres_construction := ville.tresor

	ReglesVille.demolir(ville, herbe.x, herbe.y)

	assert_eq(ville.tresor, tresor_apres_construction)
	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART - 380)


func test_libere_la_case_on_peut_reconstruire_dessus() -> void:
	ReglesVille.construire(ville, "temple", herbe.x, herbe.y)
	ReglesVille.demolir(ville, herbe.x, herbe.y)

	assert_true(ReglesVille.construire(ville, "puits", herbe.x, herbe.y).ok)


func test_demolir_refuse_sur_une_case_vide() -> void:
	var resultat := ReglesVille.demolir(ville, herbe.x, herbe.y)

	assert_eq(resultat.raison, Resultat.CASE_VIDE)
	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART)


func test_demolir_refuse_en_dehors_de_la_carte() -> void:
	var resultat := ReglesVille.demolir(ville, 99, 99)

	assert_eq(resultat.raison, Resultat.HORS_CARTE)


# ─── peut_construire et peut_demolir ne changent rien ───

func test_peut_construire_laisse_la_ville_intacte() -> void:
	var verdict := ReglesVille.peut_construire(ville, "puits", herbe.x, herbe.y)

	assert_true(verdict.ok)
	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART)
	assert_eq(_case(herbe).batiment, Case.AUCUN_BATIMENT)


func test_peut_demolir_laisse_la_ville_intacte() -> void:
	ReglesVille.construire(ville, "puits", herbe.x, herbe.y)

	var verdict := ReglesVille.peut_demolir(ville, herbe.x, herbe.y)

	assert_true(verdict.ok)
	assert_eq(_case(herbe).batiment, "puits")


# ─── défaire la dernière action ───

func test_ne_defait_rien_sur_une_ville_neuve() -> void:
	assert_false(ReglesVille.peut_annuler(ville))
	assert_false(ReglesVille.annuler_la_derniere_action(ville))


func test_defaire_enleve_le_batiment_et_rend_l_argent() -> void:
	ReglesVille.construire(ville, "temple", herbe.x, herbe.y)
	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART - 300)

	assert_true(ReglesVille.annuler_la_derniere_action(ville))

	assert_eq(_case(herbe).batiment, Case.AUCUN_BATIMENT)
	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART)


func test_defaire_remet_le_batiment_demoli_et_reprend_l_argent() -> void:
	ReglesVille.construire(ville, "temple", herbe.x, herbe.y)
	ReglesVille.demolir(ville, herbe.x, herbe.y)
	var tresor_apres_demolition := ville.tresor

	ReglesVille.annuler_la_derniere_action(ville)

	assert_eq(_case(herbe).batiment, "temple")
	assert_eq(ville.tresor, tresor_apres_demolition)


func test_remet_une_habitation_demolie_a_son_niveau_pas_a_zero() -> void:
	ReglesVille.construire(ville, "parcelle", herbe.x, herbe.y)
	_case(herbe).maison.niveau = "villa"
	_case(herbe).maison.mois_de_patience = 1

	ReglesVille.demolir(ville, herbe.x, herbe.y)
	ReglesVille.annuler_la_derniere_action(ville)

	assert_eq(_case(herbe).maison.niveau, "villa")
	assert_eq(_case(herbe).maison.mois_de_patience, 1)


func test_defait_plusieurs_actions_de_la_plus_recente_a_la_plus_ancienne() -> void:
	var cases := _cases_d_herbe(3)
	var a := cases[0]
	var autres := cases.slice(1, 3)

	ReglesVille.construire(ville, "route", a.x, a.y)
	ReglesVille.construire(ville, "puits", autres[0].x, autres[0].y)
	ReglesVille.construire(ville, "temple", autres[1].x, autres[1].y)

	ReglesVille.annuler_la_derniere_action(ville)
	assert_eq(_case(autres[1]).batiment, Case.AUCUN_BATIMENT)
	assert_eq(_case(autres[0]).batiment, "puits")

	ReglesVille.annuler_la_derniere_action(ville)
	ReglesVille.annuler_la_derniere_action(ville)

	assert_eq(ville.tresor, DonneesBatiments.TRESOR_DE_DEPART)
	assert_false(ReglesVille.peut_annuler(ville))


func test_ne_retient_pas_une_action_refusee() -> void:
	var eau := AidesDeTest.premiere_case(ville.carte, "eau")

	ReglesVille.construire(ville, "route", eau.x, eau.y)

	assert_false(ReglesVille.peut_annuler(ville))


func test_ne_garde_que_les_50_dernieres_actions() -> void:
	for position in _cases_d_herbe(ReglesVille.ACTIONS_ANNULABLES_GARDEES + 10):
		ReglesVille.construire(ville, "route", position.x, position.y)

	assert_eq(ville.historique.size(), ReglesVille.ACTIONS_ANNULABLES_GARDEES)


func test_la_copie_gardee_est_independante() -> void:
	ReglesVille.construire(ville, "parcelle", herbe.x, herbe.y)
	ReglesVille.construire(ville, "route", herbe.x + 1, herbe.y)

	_case(herbe).maison.niveau = "villa"
	ReglesVille.annuler_la_derniere_action(ville) # défait la route

	assert_eq(_case(herbe).maison.niveau, "villa")


# ─── le blé meurt avec son grenier (REGLES.md, section 5) ───

func test_demolir_le_seul_grenier_detruit_tout_le_ble() -> void:
	var g := _cases_d_herbe(1)[0]

	ReglesVille.construire(ville, "grenier", g.x, g.y)
	ville.ble = 300

	ReglesVille.demolir(ville, g.x, g.y)

	assert_eq(ville.ble, 0)


func test_avec_deux_greniers_on_ne_garde_que_ce_que_le_dernier_peut_contenir() -> void:
	var cases := _cases_d_herbe(2)

	ReglesVille.construire(ville, "grenier", cases[0].x, cases[0].y)
	ReglesVille.construire(ville, "grenier", cases[1].x, cases[1].y)
	ville.ble = 700

	ReglesVille.demolir(ville, cases[0].x, cases[0].y)

	assert_eq(ville.ble, 400)


func test_si_le_ble_tient_dans_les_greniers_restants_rien_n_est_perdu() -> void:
	var cases := _cases_d_herbe(2)

	ReglesVille.construire(ville, "grenier", cases[0].x, cases[0].y)
	ReglesVille.construire(ville, "grenier", cases[1].x, cases[1].y)
	ville.ble = 250

	ReglesVille.demolir(ville, cases[0].x, cases[0].y)

	assert_eq(ville.ble, 250)


func test_demolir_autre_chose_qu_un_grenier_ne_touche_pas_au_ble() -> void:
	var cases := _cases_d_herbe(2)
	var g := cases[0]
	var t := cases[1]

	ReglesVille.construire(ville, "grenier", g.x, g.y)
	ReglesVille.construire(ville, "temple", t.x, t.y)
	ville.ble = 300

	ReglesVille.demolir(ville, t.x, t.y)

	assert_eq(ville.ble, 300)


func test_retour_rend_le_grenier_et_le_ble_qu_il_gardait() -> void:
	var g := _cases_d_herbe(1)[0]

	ReglesVille.construire(ville, "grenier", g.x, g.y)
	ville.ble = 300
	ReglesVille.demolir(ville, g.x, g.y)
	assert_eq(ville.ble, 0)

	ReglesVille.annuler_la_derniere_action(ville)

	assert_eq(_case(g).batiment, "grenier")
	assert_eq(ville.ble, 300)


# ─── ↩ Retour après que des mois ont passé ───

func test_retour_rend_le_prix_sans_effacer_les_impots_gagnes_depuis() -> void:
	# Défaut trouvé en fusionnant main : le trésor était remis à sa valeur
	# d'avant l'action, ce qui effaçait tous les revenus des mois écoulés.
	ReglesVille.construire(ville, "route", herbe.x, herbe.y)
	var apres_route := ville.tresor

	# Des mois passent et rapportent 120 deniers.
	ville.tresor += 120

	ReglesVille.annuler_la_derniere_action(ville)

	assert_eq(ville.tresor, apres_route + 120 + 5)


func test_defaire_une_demolition_ne_reprend_rien() -> void:
	ReglesVille.construire(ville, "temple", herbe.x, herbe.y)
	ReglesVille.demolir(ville, herbe.x, herbe.y)
	ville.tresor += 50
	var avant_retour := ville.tresor

	ReglesVille.annuler_la_derniere_action(ville)

	assert_eq(ville.tresor, avant_retour)


# ─── ↩ Retour limité au mois en cours (REGLES.md, section 3, session J1) ───

func test_retour_ne_defait_plus_rien_une_fois_le_mois_passe() -> void:
	ReglesVille.construire(ville, "route", herbe.x, herbe.y)
	assert_true(ReglesVille.peut_annuler(ville))

	ReglesTemps.passer_un_mois(ville, Hasard.jamais())

	assert_false(ReglesVille.peut_annuler(ville))
	assert_false(ReglesVille.annuler_la_derniere_action(ville))
	assert_eq(_case(herbe).batiment, "route")


func test_retour_defait_ce_qui_est_pose_apres_le_passage_du_mois() -> void:
	ReglesVille.construire(ville, "route", herbe.x, herbe.y)
	ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	ReglesVille.demolir(ville, herbe.x, herbe.y)

	assert_true(ReglesVille.annuler_la_derniere_action(ville))
	assert_eq(_case(herbe).batiment, "route")
	assert_false(ReglesVille.peut_annuler(ville))
