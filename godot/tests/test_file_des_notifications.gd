extends GutTest
## La file des notifications du HUD (game/file_des_notifications.gd, docs/HUD.md) : priorités, fusion des
## doublons, plafond à l'écran, délai entre deux apparitions, péremption.

const F := preload("res://game/file_des_notifications.gd")


func _file() -> FileDesNotifications:
	return FileDesNotifications.new()


func test_une_info_ne_fait_jamais_de_pastille() -> void:
	var f := _file()
	assert_eq(f.proposer("passeur", "Le Passeur a maudit…", "attention", F.INFO), F.RESULTAT_JOURNAL)
	assert_eq(f.visibles.size(), 0)
	assert_eq(f.en_attente.size(), 0)


func test_la_premiere_importante_apparait_tout_de_suite() -> void:
	var f := _file()
	assert_eq(f.proposer("destruction", "Effondrement", "danger", F.IMPORTANTE), F.RESULTAT_AFFICHEE)
	assert_eq(f.visibles.size(), 1)


func test_le_delai_entre_deux_apparitions() -> void:
	var f := _file()
	f.proposer("a", "A", "danger", F.IMPORTANTE)
	assert_eq(f.proposer("b", "B", "danger", F.IMPORTANTE), F.RESULTAT_EN_ATTENTE, "trop tôt après A")
	f.avancer(F.DELAI_ENTRE_DEUX * 0.5)
	assert_eq(f.visibles.size(), 1, "toujours trop tôt")
	f.avancer(F.DELAI_ENTRE_DEUX * 0.6)
	assert_eq(f.visibles.size(), 2, "B passe une fois le délai écoulé")


func test_le_plafond_n_est_jamais_depasse() -> void:
	var f := _file()
	for i in 20:
		f.proposer("sorte_%d" % i, "message %d" % i, "danger", F.IMPORTANTE)
		f.avancer(F.DELAI_ENTRE_DEUX)
		assert_true(f.nombre_a_l_ecran() <= F.PLAFOND_A_L_ECRAN, "au plus %d à l'écran" % F.PLAFOND_A_L_ECRAN)
	assert_eq(f.visibles.size(), F.PLAFOND_A_L_ECRAN)


func test_la_carte_d_annonce_prend_une_place_du_plafond() -> void:
	var f := _file()
	f.places_prises = 1
	for i in 5:
		f.proposer("sorte_%d" % i, "message %d" % i, "danger", F.IMPORTANTE)
		f.avancer(F.DELAI_ENTRE_DEUX)
	assert_eq(f.visibles.size(), F.PLAFOND_A_L_ECRAN - 1)
	assert_eq(f.nombre_a_l_ecran(), F.PLAFOND_A_L_ECRAN)


func test_une_carte_qui_arrive_fait_ceder_une_pastille() -> void:
	var f := _file()
	for i in F.PLAFOND_A_L_ECRAN:
		f.proposer("sorte_%d" % i, "message %d" % i, "danger", F.IMPORTANTE)
		f.avancer(F.DELAI_ENTRE_DEUX)
	f.places_prises = 1
	f.avancer(0.01)
	assert_eq(f.nombre_a_l_ecran(), F.PLAFOND_A_L_ECRAN, "le plafond tient, carte comprise")
	assert_eq(String(f.visibles[0]["texte"]), "message %d" % (F.PLAFOND_A_L_ECRAN - 1), "la plus ancienne a cédé")


func test_les_doublons_fusionnent() -> void:
	var f := _file()
	f.proposer("disette", "Famine (1 mois)", "danger", F.IMPORTANTE)
	assert_eq(f.proposer("disette", "Famine (2 mois)", "danger", F.IMPORTANTE), F.RESULTAT_FUSIONNEE)
	assert_eq(f.visibles.size(), 1, "une seule pastille")
	assert_eq(int(f.visibles[0]["nombre"]), 2)
	assert_eq(F.texte_affiche(f.visibles[0]), "Famine (2 mois) (2\u00a0fois)", "le texte le plus récent, et le compte")


func test_les_doublons_en_attente_fusionnent_aussi() -> void:
	var f := _file()
	f.proposer("a", "A", "danger", F.IMPORTANTE)
	f.proposer("b", "B1", "danger", F.IMPORTANTE)
	f.proposer("b", "B2", "danger", F.IMPORTANTE)
	assert_eq(f.en_attente.size(), 1)
	assert_eq(F.texte_affiche(f.en_attente[0]), "B2 (2\u00a0fois)")


func test_une_sorte_vide_ne_fusionne_jamais() -> void:
	var f := _file()
	f.proposer("", "A", "danger", F.IMPORTANTE)
	f.proposer("", "B", "danger", F.IMPORTANTE)
	assert_eq(f.visibles.size() + f.en_attente.size(), 2)


func test_seule_une_critique_interrompt() -> void:
	var f := _file()
	for i in F.PLAFOND_A_L_ECRAN:
		f.proposer("sorte_%d" % i, "message %d" % i, "attention", F.IMPORTANTE)
		f.avancer(F.DELAI_ENTRE_DEUX)
	assert_eq(f.proposer("autre", "importante", "danger", F.IMPORTANTE), F.RESULTAT_EN_ATTENTE, "une importante attend")
	assert_eq(f.proposer("troubles", "Révolte", "danger", F.CRITIQUE), F.RESULTAT_AFFICHEE, "une critique passe tout de suite")
	assert_eq(f.visibles.size(), F.PLAFOND_A_L_ECRAN, "en prenant la place d'une autre")
	assert_eq(String(f.visibles[-1]["texte"]), "Révolte")
	assert_eq(String(f.visibles[0]["texte"]), "message %d" % (F.PLAFOND_A_L_ECRAN - 1), "la plus ancienne a cédé")


func test_une_critique_ignore_le_delai() -> void:
	var f := _file()
	f.proposer("a", "A", "danger", F.IMPORTANTE)
	assert_eq(f.proposer("dette", "Dette", "danger", F.CRITIQUE), F.RESULTAT_AFFICHEE)


func test_l_attente_passe_la_plus_grave_d_abord() -> void:
	var f := _file()
	for i in F.PLAFOND_A_L_ECRAN:
		f.proposer("plein_%d" % i, "plein", "attention", F.IMPORTANTE)
		f.avancer(F.DELAI_ENTRE_DEUX)
	f.places_prises = F.PLAFOND_A_L_ECRAN # plus aucune place : tout attend
	f.avancer(0.01)
	f.proposer("i", "importante", "attention", F.IMPORTANTE)
	f.proposer("c", "critique", "danger", F.CRITIQUE)
	assert_eq(String(f.en_attente[0]["texte"]), "critique")


func test_une_pastille_part_apres_sa_duree() -> void:
	var f := _file()
	f.proposer("a", "A", "danger", F.IMPORTANTE)
	f.avancer(F.DUREE_IMPORTANTE + 0.01)
	assert_eq(f.visibles.size(), 0)
	var c := f.relever_les_changements()
	assert_eq((c["apparues"] as Array).size(), 1)
	assert_eq((c["retirees"] as Array).size(), 1)


func test_ce_qui_attend_trop_longtemps_est_oublie() -> void:
	var f := _file()
	f.places_prises = F.PLAFOND_A_L_ECRAN # la place est prise tout le temps
	f.proposer("a", "A", "danger", F.IMPORTANTE)
	assert_eq(f.en_attente.size(), 1)
	f.avancer(F.PEREMPTION + 0.01)
	assert_eq(f.en_attente.size(), 0, "périmée : elle reste au journal seulement")


func test_l_attente_est_bornee() -> void:
	var f := _file()
	f.places_prises = F.PLAFOND_A_L_ECRAN
	for i in F.ATTENTE_MAX + 5:
		f.proposer("s%d" % i, "m%d" % i, "attention", F.IMPORTANTE)
	assert_eq(f.en_attente.size(), F.ATTENTE_MAX)


# ─── Dans le journal (game/journal.gd) ───

func _journal() -> Journal:
	var j: Journal = autofree(Journal.new())
	add_child(j)
	j.placer(Vector2(853.33, 480), 29, 400)
	return j


func test_ce_que_dit_une_alerte_ne_fait_pas_de_pastille() -> void:
	var j := _journal()
	j.alertes_en_cours = ["disette"] as Array[String]
	j.ajouter("Famine (3 mois).", Journal.GRAVITE_DANGER, "An 3, mois 4", true, "disette")
	assert_eq(j._pastilles.size(), 0, "le bandeau des alertes le dit déjà")
	assert_eq(j.messages.size(), 1, "le journal le garde")
	j.alertes_en_cours = [] as Array[String]
	j.ajouter("Famine (4 mois).", Journal.GRAVITE_DANGER, "An 3, mois 5", true, "disette")
	assert_eq(j._pastilles.size(), 1, "sans alerte, la pastille revient")


## 2026-12-01 : les destructions ne font plus de pastille (l'alerte « à reconstruire » le dit déjà) ; elles restent
## au journal. La fusion des messages semblables est vérifiée avec les mauvaises récoltes.
func test_le_journal_fusionne_les_messages_semblables_et_garde_les_destructions_sans_pastille() -> void:
	var j := _journal()
	j.ajouter("Un incendie a tout pris.", Journal.GRAVITE_DANGER, "An 3, mois 4", true, "destruction")
	assert_eq(j._pastilles.size(), 0, "déjà dit par l'alerte « à reconstruire »")
	j.ajouter("Mauvaise récolte.", Journal.GRAVITE_ATTENTION, "An 3, mois 4", true, "recolte")
	j.ajouter("Mauvaise récolte.", Journal.GRAVITE_ATTENTION, "An 3, mois 5", true, "recolte")
	assert_eq(j._pastilles.size(), 1)
	assert_eq(j.textes_proposes(), ["Mauvaise récolte. (2 fois)"] as Array[String])
	assert_eq(j.messages.size(), 3, "tout reste au journal")


func test_les_infos_vont_au_journal_seul() -> void:
	var j := _journal()
	j.ajouter("Le Passeur a maudit…", Journal.GRAVITE_ATTENTION, "An 3, mois 4", true, "passeur")
	j.ajouter("Bilan de l'an 3…", Journal.GRAVITE_INFO, "An 3, mois 12", true, "bilan")
	assert_eq(j._pastilles.size(), 0)
	assert_eq(j.messages.size(), 2)


func test_les_non_lus_se_comptent_et_s_effacent_a_l_ouverture() -> void:
	var j := _journal()
	watch_signals(j)
	j.ajouter("Effondrement : Autel.", Journal.GRAVITE_DANGER, "An 3, mois 4", true, "eboulement")
	j.ajouter("Bilan de l'an 3…", Journal.GRAVITE_INFO, "An 3, mois 12", true, "bilan")
	j.ajouter("3 habitations montent en rang.", Journal.GRAVITE_BON, "An 3, mois 12", false)
	assert_eq(j.non_lus, 2, "les montées de rang (sans pastille) ne comptent pas")
	assert_eq(j.gravite_non_lue, Journal.GRAVITE_DANGER, "la plus grave")
	j.montrer_la_fenetre(true)
	assert_eq(j.non_lus, 0)
	assert_signal_emitted_with_parameters(j, "non_lus_change", [0, ""])


func test_le_bouton_du_journal_montre_un_point_d_exclamation_sans_nombre() -> void:
	var barre: BarreDuHaut = autofree(BarreDuHaut.new())
	add_child(barre)
	barre.placer(853.33)
	assert_false(barre.a_des_non_lus())
	barre.marquer_les_non_lus(12, Journal.GRAVITE_ATTENTION)
	assert_true(barre.a_des_non_lus())
	var marque := barre.find_child("NonLus", true, false) as Label
	assert_eq(marque.text, "!", "pas de nombre : juste « ! »")
	barre.marquer_les_non_lus(0, "")
	assert_false(barre.a_des_non_lus(), "partie à l'ouverture du journal")


func test_le_plafond_tient_avec_la_carte_d_annonce_et_une_critique() -> void:
	var j := _journal()
	j.reserver_des_places(1)
	for i in 10:
		j.ajouter("Effondrement %d" % i, Journal.GRAVITE_DANGER, "An 3, mois 4", true, "s%d" % i)
	j.ajouter("Révolte", Journal.GRAVITE_DANGER, "An 3, mois 4", true, "troubles")
	assert_true(j._pastilles.size() + 1 <= F.PLAFOND_A_L_ECRAN, "pastilles + carte ≤ plafond")
	assert_true(j.textes_proposes().has("Révolte"))
	assert_eq(j.file.visibles[-1]["texte"], "Révolte", "la critique est à l'écran tout de suite")


func test_les_priorites_des_sortes() -> void:
	assert_eq(Journal.priorite_de("troubles", Journal.GRAVITE_DANGER), F.CRITIQUE)
	assert_eq(Journal.priorite_de("passeur", Journal.GRAVITE_ATTENTION), F.INFO)
	assert_eq(Journal.priorite_de("", Journal.GRAVITE_ATTENTION), F.IMPORTANTE, "sans sorte : selon la gravité")
	assert_eq(Journal.priorite_de("", Journal.GRAVITE_BON), F.INFO)
	assert_eq(Journal.priorite_de("feu", Journal.GRAVITE_DANGER, ["feu"] as Array[String]), F.INFO, "l'alerte des feux le dit")


func test_chaque_message_du_mois_a_une_sorte() -> void:
	var imprevus := {"nouveaux_feux": [Vector2i(1, 1)], "batiments_brules": [], "effondrements": [], "crue": false,
			"fermes_inondees": [], "epidemie": [], "mauvaise_recolte_annoncee": true, "feux_eteints": [Vector2i(2, 2)]}
	var rapport := {"imprevus": imprevus, "emeute": [], "famine": true, "habitations_abandonnees": 0, "tribut": 0}
	var messages := Journal.messages_du_mois(rapport, AidesDeTest.ville_neuve())
	assert_gt(messages.size(), 2)
	for m in messages:
		assert_ne(String(m.get("sorte", "")), "", String(m["texte"]))


# ─── Le bandeau des alertes (game/bandeau_des_alertes.gd) ───

func _alerte(cle: String, texte: String) -> Dictionary:
	return {"cle": cle, "texte": texte, "gravite": TableauDeBord.ALERTE_DANGER, "details": "…", "cases": []}


func test_le_bandeau_n_est_pas_refait_si_rien_ne_change() -> void:
	var b: BandeauDesAlertes = autofree(BandeauDesAlertes.new())
	add_child(b)
	b.mettre_a_jour([_alerte("feu", "2 bâtiments en feu")] as Array[Dictionary])
	var avant: Node = b._affichees[0]["noeud"]
	b.mettre_a_jour([_alerte("feu", "2 bâtiments en feu")] as Array[Dictionary])
	assert_same(b._affichees[0]["noeud"], avant, "même alerte : le même nœud")


func test_une_alerte_nouvelle_s_eclaire_une_fois() -> void:
	var b: BandeauDesAlertes = autofree(BandeauDesAlertes.new())
	add_child(b)
	b.mettre_a_jour([_alerte("feu", "2 bâtiments en feu")] as Array[Dictionary])
	assert_true(b.s_eclaire("feu"))
	b._process(BandeauDesAlertes.DUREE_DE_L_ECLAT + 0.1)
	assert_false(b.s_eclaire("feu"), "puis elle s'apaise")
	b.mettre_a_jour([_alerte("feu", "3 bâtiments en feu"), _alerte("dette", "Trésor négatif")] as Array[Dictionary])
	assert_false(b.s_eclaire("feu"), "déjà là : pas d'éclat")
	assert_true(b.s_eclaire("dette"), "la nouvelle s'éclaire")


# ─── Le panneau des objectifs compact (game/panneau_objectifs.gd) ───

func test_le_panneau_compact_garde_les_explications_dans_la_bulle() -> void:
	var avant := PanneauObjectifs.details_ouverts
	PanneauObjectifs.details_ouverts = false
	var ville := AidesDeTest.ville_d_essai()
	ville.decret = "gardiens"
	var panneau: PanneauObjectifs = autofree(PanneauObjectifs.new())
	add_child(panneau)
	panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
	panneau.placer(Vector2(853.33, 480), 29, 400)
	var compact := panneau.size.y
	var visibles: Array[String] = []
	for e in panneau.find_children("*", "Label", true, false):
		if (e as Label).is_visible_in_tree():
			visibles.append((e as Label).text)
	assert_false(" | ".join(visibles).contains("d'ici le mois"), "replié : la condition de l'ordre est dans la bulle")
	watch_signals(panneau)
	var ligne_du_decret: Control = null
	for e in panneau.find_children("*", "Label", true, false):
		if (e as Label).text.begins_with("Ordre"):
			ligne_du_decret = (e as Label).get_parent()
	ligne_du_decret.mouse_entered.emit()
	assert_signal_emitted(panneau, "survol_commence")
	assert_string_contains(String(get_signal_parameters(panneau, "survol_commence")[0]), "d'ici le mois")
	panneau.basculer_les_details()
	panneau.placer(Vector2(853.33, 480), 29, 400)
	assert_gt(panneau.size.y, compact, "déplié : le panneau grandit")
	PanneauObjectifs.details_ouverts = avant


func test_fermer_une_pastille() -> void:
	var f := _file()
	f.proposer("a", "A", "danger", F.IMPORTANTE)
	f.fermer(int(f.visibles[0]["id"]))
	assert_eq(f.visibles.size(), 0)
