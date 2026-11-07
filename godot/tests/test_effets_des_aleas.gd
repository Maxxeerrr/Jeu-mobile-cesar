extends GutTest
## G2 « aléas » : la mise en scène des imprévus (game/effets_de_la_carte.gd). Un décor : rien
## ici ne change la simulation.

var ville: Ville
var effets: EffetsDeLaCarte


func before_each() -> void:
	ville = ReglesVille.creer_ville()
	ville.tresor = 100000
	effets = EffetsDeLaCarte.new(ville)
	add_child_autofree(effets)
	effets.synchroniser()


func _herbe() -> Vector2i:
	return AidesDeTest.positions_du_terrain(ville.carte, "herbe", true)[0]


# ─── Socle ───

func test_le_temps_de_jeu_suit_les_mois_et_l_horloge_pas_la_montre() -> void:
	effets.avancement_du_mois = 0.3
	assert_almost_eq(effets.temps_de_jeu(), 0.3, 0.0001)
	# Sans nouvelle valeur de l'horloge (jeu en pause), le temps de jeu ne bouge pas.
	await wait_frames(3)
	assert_almost_eq(effets.temps_de_jeu(), 0.3, 0.0001)
	effets.nouveau_mois()
	assert_almost_eq(effets.temps_de_jeu(), 1.0, 0.0001, "un mois passé, l'horloge repart de zéro")


func test_une_trace_s_efface_en_un_mois_de_jeu() -> void:
	var p := _herbe()
	effets.ajouter_une_trace(p, EffetsDeLaCarte.TRACE_GRAVATS)
	assert_almost_eq(effets.force_de_la_trace(p), 1.0, 0.0001)
	effets.avancement_du_mois = 0.5
	assert_almost_eq(effets.force_de_la_trace(p), 0.5, 0.0001)
	effets.nouveau_mois()
	assert_eq(effets.force_de_la_trace(p), 0.0)


func test_reconstruire_efface_la_trace() -> void:
	var p := _herbe()
	effets.ajouter_une_trace(p, EffetsDeLaCarte.TRACE_BRULURE)
	assert_true(ReglesVille.construire(ville, "puits", p.x, p.y).ok)
	effets.synchroniser()
	assert_eq(effets.force_de_la_trace(p), 0.0)


func test_on_se_souvient_du_dessin_d_une_case_detruite() -> void:
	var p := _herbe()
	assert_true(ReglesVille.construire(ville, "puits", p.x, p.y).ok)
	effets.synchroniser()
	assert_true(ReglesVille.demolir(ville, p.x, p.y).ok)
	var avant := effets.dessin_d_avant(p)
	assert_eq(avant["image"], Affichage.variante("puits", p.x, p.y))
	assert_eq(avant["echelle"], 1.0)


func test_une_destruction_laisse_une_trace_selon_sa_cause() -> void:
	var p := _herbe()
	assert_true(ReglesVille.construire(ville, "puits", p.x, p.y).ok)
	effets.synchroniser()
	ReglesVille.demolir(ville, p.x, p.y)
	effets.signaler_des_destructions([p], EffetsDeLaCarte.CAUSE_EBOULEMENT)
	assert_eq(effets.sorte_de_trace(p), EffetsDeLaCarte.TRACE_GRAVATS)
