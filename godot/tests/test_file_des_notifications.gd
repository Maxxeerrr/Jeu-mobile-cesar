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
	assert_eq(f.proposer("destruction", "Éboulement", "danger", F.IMPORTANTE), F.RESULTAT_AFFICHEE)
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
	f.proposer("disette", "Disette (1 mois)", "danger", F.IMPORTANTE)
	assert_eq(f.proposer("disette", "Disette (2 mois)", "danger", F.IMPORTANTE), F.RESULTAT_FUSIONNEE)
	assert_eq(f.visibles.size(), 1, "une seule pastille")
	assert_eq(int(f.visibles[0]["nombre"]), 2)
	assert_eq(F.texte_affiche(f.visibles[0]), "Disette (2 mois) (×2)", "le texte le plus récent, et le compte")


func test_les_doublons_en_attente_fusionnent_aussi() -> void:
	var f := _file()
	f.proposer("a", "A", "danger", F.IMPORTANTE)
	f.proposer("b", "B1", "danger", F.IMPORTANTE)
	f.proposer("b", "B2", "danger", F.IMPORTANTE)
	assert_eq(f.en_attente.size(), 1)
	assert_eq(F.texte_affiche(f.en_attente[0]), "B2 (×2)")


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
	assert_eq(f.proposer("troubles", "Troubles des ombres", "danger", F.CRITIQUE), F.RESULTAT_AFFICHEE, "une critique passe tout de suite")
	assert_eq(f.visibles.size(), F.PLAFOND_A_L_ECRAN, "en prenant la place d'une autre")
	assert_eq(String(f.visibles[-1]["texte"]), "Troubles des ombres")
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


func test_fermer_une_pastille() -> void:
	var f := _file()
	f.proposer("a", "A", "danger", F.IMPORTANTE)
	f.fermer(int(f.visibles[0]["id"]))
	assert_eq(f.visibles.size(), 0)
