extends GutTest
## G2 « aléas » : la mise en scène des imprévus (game/effets_de_la_carte.gd). Un décor : rien
## ici ne change la simulation.

var ville: Ville
var effets: EffetsDeLaCarte


func before_each() -> void:
	ville = AidesDeTest.ville_neuve()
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


# ─── Flamme errante ───

func _un_puits_en_feu() -> Vector2i:
	var p := _herbe()
	assert_true(ReglesVille.construire(ville, "puits", p.x, p.y).ok)
	effets.synchroniser()
	ReglesCarte.lire_case(ville.carte, p.x, p.y).en_feu = true
	effets.synchroniser()
	return p


func test_le_feu_grandit_avec_le_mois() -> void:
	var p := _un_puits_en_feu()
	var au_debut := effets.intensite_du_feu(p)
	effets.avancement_du_mois = 0.9
	assert_gt(effets.intensite_du_feu(p), au_debut)
	assert_lte(effets.intensite_du_feu(p), 1.0)


func test_a_vitesse_double_un_feu_ne_au_second_mois_grandit_pendant_le_top_suivant() -> void:
	# À ×2, deux mois passent dans la même image : le temps de jeu n'avance que d'un top.
	effets.nouveau_mois()
	effets.nouveau_mois()
	var p := _un_puits_en_feu()
	assert_almost_eq(effets.intensite_du_feu(p), 0.25, 0.0001)
	effets.avancement_du_mois = 0.9
	assert_gt(effets.intensite_du_feu(p), 0.9)


func test_a_vitesse_double_une_trace_du_premier_mois_reste_visible() -> void:
	var p := _herbe()
	effets.nouveau_mois()
	effets.ajouter_une_trace(p, EffetsDeLaCarte.TRACE_GRAVATS)
	effets.nouveau_mois()
	assert_almost_eq(effets.force_de_la_trace(p), 1.0, 0.0001)


func test_un_feu_charge_d_une_sauvegarde_s_affiche() -> void:
	var p := _herbe()
	assert_true(ReglesVille.construire(ville, "puits", p.x, p.y).ok)
	ReglesCarte.lire_case(ville.carte, p.x, p.y).en_feu = true
	var neufs := EffetsDeLaCarte.new(ville)
	add_child_autofree(neufs)
	neufs.synchroniser()
	assert_gt(neufs.intensite_du_feu(p), 0.0)


func test_le_batiment_noircit() -> void:
	var p := _un_puits_en_feu()
	var au_debut := effets.teinte_du_feu(p).get_luminance()
	effets.nouveau_mois()
	assert_lt(effets.teinte_du_feu(p).get_luminance(), au_debut - 0.2)


func test_un_feu_detruit_s_effondre_et_laisse_une_brulure() -> void:
	var p := _un_puits_en_feu()
	ReglesVille.raser(ville, p.x, p.y)
	effets.signaler_des_destructions([p], EffetsDeLaCarte.CAUSE_FEU)
	effets.synchroniser()
	assert_true(effets.est_en_train_de_s_effondrer(p))
	assert_eq(effets.sorte_de_trace(p), EffetsDeLaCarte.TRACE_BRULURE)
	assert_eq(effets.intensite_du_feu(p), 0.0)


# ─── Éboulement ───

func _un_puits_eboule() -> Vector2i:
	var p := _herbe()
	assert_true(ReglesVille.construire(ville, "puits", p.x, p.y).ok)
	effets.synchroniser()
	ReglesVille.raser(ville, p.x, p.y)
	effets.signaler_des_destructions([p], EffetsDeLaCarte.CAUSE_EBOULEMENT)
	return p


func test_un_eboulement_tremble_avant_de_tomber() -> void:
	var p := _un_puits_eboule()
	assert_true(effets.est_en_train_de_s_effondrer(p))
	assert_gt(effets._duree_de_l_effondrement(p), EffetsDeLaCarte.DUREE_DE_L_EFFONDREMENT)
	assert_eq(effets.sorte_de_trace(p), EffetsDeLaCarte.TRACE_GRAVATS)


func test_l_effondrement_se_termine() -> void:
	var p := _un_puits_eboule()
	effets._effondrements[p]["debut"] = float(effets._effondrements[p]["debut"]) - 10.0
	effets._process(0.016)
	assert_false(effets.est_en_train_de_s_effondrer(p))


func test_la_poussiere_part_quand_le_batiment_tombe() -> void:
	var p := _un_puits_eboule()
	await wait_seconds(EffetsDeLaCarte.TREMBLEMENT + 0.15)
	var nuages := effets.get_children().filter(func(n: Node) -> bool: return String(n.name).begins_with("Poussiere"))
	assert_gt(nuages.size(), 0, "un nuage de poussière s'est levé")


# ─── Débordement du fleuve ───

func test_un_jardin_qui_seche_laisse_une_terre_mouillee() -> void:
	var p := _herbe()
	assert_true(ReglesVille.construire(ville, "ferme", p.x, p.y).ok)
	var c := ReglesCarte.lire_case(ville.carte, p.x, p.y)
	c.mois_d_inondation = 2
	effets.synchroniser()
	assert_eq(effets.sorte_de_trace(p), "")
	c.mois_d_inondation = 0
	effets.synchroniser()
	assert_eq(effets.sorte_de_trace(p), EffetsDeLaCarte.TRACE_MOUILLE)


func test_les_ames_perdues_remontent_plus_souvent_pendant_un_debordement() -> void:
	var fleuve := AmesDuFleuve.new(ville)
	add_child_autofree(fleuve)
	fleuve.agite = true
	for i in 20:
		assert_lte(fleuve._prochaine_attente(), AmesDuFleuve.ATTENTE_MAXIMALE / 2.0)
	fleuve.agite = false
	var plus_longue := 0.0
	for i in 40:
		plus_longue = maxf(plus_longue, fleuve._prochaine_attente())
	assert_gt(plus_longue, AmesDuFleuve.ATTENTE_MAXIMALE / 2.0)


# ─── Offrandes gâtées ───

func test_les_jardins_fletrissent_pendant_une_annee_gatee() -> void:
	ville.mauvaise_recolte = false
	assert_eq(effets.teinte_d_un_jardin(), Color.WHITE)
	ville.mauvaise_recolte = true
	assert_lt(effets.teinte_d_un_jardin().get_luminance(), 0.85)


func test_les_spores_s_arretent_avec_l_annee() -> void:
	var p := _herbe()
	assert_true(ReglesVille.construire(ville, "ferme", p.x, p.y).ok)
	ville.mauvaise_recolte = true
	effets.synchroniser()
	assert_eq(effets.nombre_de_jardins_qui_sporulent(), 1)
	ville.mauvaise_recolte = false
	effets.synchroniser()
	assert_eq(effets.nombre_de_jardins_qui_sporulent(), 0)


# ─── Contagion d'oubli ───

func _une_maison_abandonnee(p: Vector2i) -> void:
	assert_true(ReglesVille.construire(ville, "parcelle", p.x, p.y).ok)
	ReglesCarte.lire_case(ville.carte, p.x, p.y).maison.niveau = "maison"
	effets.synchroniser()
	ReglesCarte.lire_case(ville.carte, p.x, p.y).maison.niveau = "parcelle"


func test_une_maison_contaminee_s_efface() -> void:
	var p := _herbe()
	_une_maison_abandonnee(p)
	effets.signaler_une_contagion([p])
	assert_true(effets.est_en_train_de_s_effacer(p))
	effets._effacements[p]["debut"] = float(effets._effacements[p]["debut"]) - 10.0
	effets._process(0.016)
	assert_false(effets.est_en_train_de_s_effacer(p))


func test_la_brume_part_du_centre_du_groupe() -> void:
	var cases := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true)
	var a: Vector2i = cases[0]
	var b: Vector2i = cases[1]
	_une_maison_abandonnee(a)
	_une_maison_abandonnee(b)
	effets.signaler_une_contagion([a, b])
	var attendu := (Affichage.centre_sol(a.x, a.y) + Affichage.centre_sol(b.x, b.y)) / 2.0
	assert_eq(effets.centres_des_brumes(), [attendu])


# ─── Relecture : dessins mémorisés ───

func test_un_dessin_n_est_plus_memorise_quand_la_case_est_videe() -> void:
	var p := _herbe()
	assert_true(ReglesVille.construire(ville, "puits", p.x, p.y).ok)
	effets.synchroniser()
	ReglesVille.demolir(ville, p.x, p.y)
	effets.synchroniser()
	assert_true(effets.dessin_d_avant(p).is_empty())


func test_les_volutes_d_un_abri_partent_de_son_toit() -> void:
	var p := _herbe()
	assert_true(ReglesVille.construire(ville, "parcelle", p.x, p.y).ok)
	var c := ReglesCarte.lire_case(ville.carte, p.x, p.y)
	c.maison.niveau = "tente"
	effets.synchroniser()
	var haut_de_l_abri := effets._haut_du_batiment(p)
	c.maison.niveau = "parcelle"
	assert_almost_eq(effets._haut_d_avant(p).y, haut_de_l_abri.y, 0.01)
