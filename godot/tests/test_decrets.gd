extends GutTest
## Les décrets du Roi Sans-Tête (REGLES.md, section 15) : calendrier, tirage, les cinq caprices, jugement,
## pénalité plafonnée, sauvegarde.

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()


func _poser(batiment: String, x: int, y: int, fois: int = 1) -> void:
	for i in fois:
		var verdict := ReglesVille.construire(ville, batiment, x + i, y)
		assert_true(verdict.ok, "%s posé en (%d, %d)" % [batiment, x + i, y])


## Une habitation déjà montée au niveau voulu.
func _maison(x: int, y: int, niveau: String = "maison") -> void:
	assert_true(ReglesVille.construire(ville, "parcelle", x, y).ok)
	ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = niveau


func _decret(caprice: String, depart: Dictionary = {}) -> void:
	ville.decret = caprice
	ville.decret_depart = depart


# ─── les valeurs de REGLES.md ───

func test_les_valeurs_sont_celles_de_regles_md() -> void:
	assert_eq(DonneesDecrets.PREMIER_AN, 2)
	assert_eq(DonneesDecrets.DERNIER_AN, 10)
	assert_eq(DonneesDecrets.MOIS_D_ANNONCE, 1)
	assert_eq(DonneesDecrets.MOIS_DU_JUGEMENT, 12)
	assert_eq(DonneesDecrets.PENALITE_PART_DU_TRESOR, 0.10)
	assert_eq(DonneesDecrets.MECONTENTEMENT_D_UN_ECHEC, 5)
	assert_eq(DonneesDecrets.CAPRICES.size(), 5)
	assert_eq(DonneesDecrets.DEFINITIONS["veillees"]["cible"], 2)
	assert_eq(DonneesDecrets.DEFINITIONS["silence"]["cible"], 0)
	assert_eq(DonneesDecrets.DEFINITIONS["gardiens"]["cible"], 3)
	assert_eq(DonneesDecrets.DEFINITIONS["ville_vivante"]["cible"], 40)
	assert_eq(DonneesDecrets.DEFINITIONS["grande_ville"]["cible"], 20)
	for caprice in DonneesDecrets.CAPRICES:
		assert_true(DonneesDecrets.DEFINITIONS.has(caprice), caprice)
		var definition: Dictionary = DonneesDecrets.DEFINITIONS[caprice]
		if definition.has("batiment"):
			assert_true(DonneesBatiments.BATIMENTS.has(definition["batiment"]), "%s : bâtiment connu" % caprice)


# ─── le calendrier (15.1) ───

func test_un_decret_de_l_an_2_a_l_an_10_seulement() -> void:
	assert_false(ReglesDecrets.est_le_mois_d_annonce(DateJeu.new(1, 1)), "l'an 1 est exempté")
	assert_true(ReglesDecrets.est_le_mois_d_annonce(DateJeu.new(2, 1)))
	assert_true(ReglesDecrets.est_le_mois_d_annonce(DateJeu.new(10, 1)))
	assert_false(ReglesDecrets.est_le_mois_d_annonce(DateJeu.new(11, 1)), "après l'an 10 : plus de ordre")
	assert_false(ReglesDecrets.est_le_mois_d_annonce(DateJeu.new(3, 2)), "annoncé au mois 1 seulement")
	assert_true(ReglesDecrets.est_le_mois_du_jugement(DateJeu.new(2, 12)))
	assert_false(ReglesDecrets.est_le_mois_du_jugement(DateJeu.new(1, 12)))
	assert_false(ReglesDecrets.est_le_mois_du_jugement(DateJeu.new(11, 12)))


func test_le_decret_est_annonce_en_entrant_au_mois_1_de_l_an_2() -> void:
	ville.date = DateJeu.new(1, 12)
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_eq(ville.date.an, 2)
	assert_eq(ville.date.mois, 1)
	assert_ne(ville.decret, DonneesDecrets.AUCUN)
	assert_eq(rapport["decret_annonce"], ville.decret)
	assert_eq(rapport["decret"], {}, "rien à juger au mois 12 de l'an 1")


func test_aucun_decret_pendant_l_an_1() -> void:
	ville.date = DateJeu.new(1, 1)
	for i in 11:
		ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_eq(ville.decret, DonneesDecrets.AUCUN)
	assert_eq(ville.sceaux, 0)


# ─── le tirage ───

func test_le_tirage_suit_le_hasard_et_ne_repete_jamais_le_caprice_de_l_an_dernier() -> void:
	assert_eq(ReglesDecrets.annoncer(ville, Hasard.toujours()), "veillees", "tirage 0 : le premier")
	assert_eq(ville.dernier_decret, "veillees")
	assert_eq(ReglesDecrets.annoncer(ville, Hasard.toujours()), DonneesDecrets.CAPRICES[1], "le premier est exclu : le suivant")
	assert_eq(ReglesDecrets.annoncer(ville, Hasard.jamais()), "grande_ville", "tirage proche de 1 : le dernier")
	for i in 40:
		var avant := ville.dernier_decret
		assert_ne(ReglesDecrets.annoncer(ville, Hasard.du_jeu()), avant)


# ─── les cinq caprices (15.2) ───

func test_veillees_deux_autels_de_plus_qu_au_mois_1() -> void:
	_poser("petitAutel", 2, 2)
	ville.decret = "veillees"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	assert_eq(ville.decret_depart["petitAutel"], 1)
	assert_false(ReglesDecrets.progression(ville)["rempli"])
	_poser("petitAutel", 4, 2)
	assert_eq(ReglesDecrets.progression(ville)["valeur"], 1)
	assert_false(ReglesDecrets.progression(ville)["rempli"])
	_poser("petitAutel", 6, 2)
	assert_false(ReglesDecrets.progression(ville)["rempli"], "le Roi en demande 3 les premières années (J5)")
	_poser("petitAutel", 8, 2)
	var progression := ReglesDecrets.progression(ville)
	assert_eq(progression["valeur"], 3)
	assert_eq(progression["cible"], 3)
	assert_true(progression["rempli"])


func test_silence_aucun_bassin_de_plus() -> void:
	_poser("bassin", 2, 2)
	ville.decret = "silence"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	assert_true(ReglesDecrets.progression(ville)["rempli"], "rien posé depuis l'annonce")
	_poser("bassin", 5, 5)
	assert_false(ReglesDecrets.progression(ville)["rempli"], "un bassin de plus : raté")
	assert_eq(ReglesDecrets.progression(ville)["valeur"], 1)


func test_gardiens_trois_postes_en_marche() -> void:
	_decret("gardiens")
	_poser("vigiles", 2, 2, 2)
	assert_false(ReglesDecrets.progression(ville)["rempli"])
	_poser("vigiles", 5, 2)
	assert_true(ReglesDecrets.progression(ville)["rempli"])
	ReglesCarte.lire_case(ville.carte, 2, 2).travailleurs_manquants = 3
	assert_false(ReglesDecrets.progression(ville)["rempli"], "un poste à l'arrêt ne compte pas")


func test_ville_vivante_part_des_maisons_servies_par_deux_services() -> void:
	_decret("ville_vivante")
	assert_false(ReglesDecrets.progression(ville)["rempli"], "aucune maison : pas de ville vivante")
	for x in range(8, 12):
		_maison(x, 8)
	_poser("puits", 9, 10)
	assert_eq(ReglesDecrets.progression(ville)["valeur"], 0, "un seul service : aucune maison tiède")
	_poser("petitAutel", 10, 10)
	var progression := ReglesDecrets.progression(ville)
	assert_eq(progression["valeur"], 100, "les quatre maisons ont maintenant 2 services")
	assert_true(progression["rempli"])


func test_ville_vivante_se_mesure_sur_toutes_les_maisons_occupees() -> void:
	_decret("ville_vivante")
	for x in range(2, 12):
		_maison(x, 2)
	_maison(15, 15)
	_poser("puits", 3, 4)
	_poser("petitAutel", 4, 4)
	var m := ReglesDecrets.maisons_servies(ville, 2)
	assert_eq(m.y, 11, "onze habitations occupées")
	assert_gt(m.x, 0)
	assert_lt(m.x, 11, "la maison isolée n'est pas servie")
	assert_eq(ReglesDecrets.progression(ville)["rempli"], m.x * 100 >= 70 * m.y, "70 % les premières années (J5)")


func test_grande_ville_vingt_pour_cent_d_ames_de_plus() -> void:
	_decret("grande_ville", {"ames": 100})
	for x in range(2, 12):
		_maison(x, 2, "villa")
	assert_eq(ReglesMaisons.population(ville), 250)
	assert_true(ReglesDecrets.progression(ville)["rempli"], "250 contre 100 au mois 1")
	ville.decret_depart = {"ames": 250}
	assert_false(ReglesDecrets.progression(ville)["rempli"], "aucun gain")
	# Session « jouable » (21.6) : +60 % les ans 2 à 4 (avant : +80 %).
	ville.decret_depart = {"ames": 156}
	assert_true(ReglesDecrets.progression(ville)["rempli"], "250 contre 156 : plus de 60 %")
	ville.decret_depart = {"ames": 157}
	assert_false(ReglesDecrets.progression(ville)["rempli"], "250 contre 157 : moins de 60 %")


func test_sans_decret_pas_de_progression() -> void:
	assert_eq(ReglesDecrets.progression(ville), {})
	assert_eq(ReglesDecrets.juger(ville, 5000), {})


# ─── le jugement et la pénalité (15.3, 15.7) ───

func test_un_decret_respecte_donne_un_sceau_et_rien_d_autre() -> void:
	_decret("gardiens")
	_poser("vigiles", 2, 2, 3)
	var tresor := ville.tresor
	var mecontentement := ville.mecontentement
	var verdict := ReglesDecrets.juger(ville, tresor)
	assert_true(verdict["respecte"])
	assert_eq(verdict["penalite"], 0)
	assert_eq(ville.sceaux, 1)
	assert_eq(ville.tresor, tresor, "aucun gain d'argent")
	assert_eq(ville.mecontentement, mecontentement)
	assert_eq(ville.decret, DonneesDecrets.AUCUN, "l'ordre est clos")
	assert_eq(ville.decret_depart, {})


func test_un_decret_rate_coute_dix_pour_cent_du_tresor_et_cinq_de_mecontentement() -> void:
	_decret("gardiens")
	ville.tresor = 8000
	var verdict := ReglesDecrets.juger(ville, 10000)
	assert_false(verdict["respecte"])
	assert_eq(verdict["penalite"], 1000, "10 % du trésor d'avant le prélèvement, pas de celui d'après")
	assert_eq(ville.tresor, 7000)
	assert_eq(ville.mecontentement, 5)
	assert_eq(ville.sceaux, 0)
	assert_eq(ville.decret, DonneesDecrets.AUCUN)


func test_la_penalite_ne_fait_pas_passer_sous_zero_a_elle_seule() -> void:
	_decret("gardiens")
	ville.tresor = 300
	var verdict := ReglesDecrets.juger(ville, 50000)
	assert_eq(verdict["penalite"], 300, "plafonnée à ce qui reste")
	assert_eq(ville.tresor, 0)
	assert_eq(ville.mecontentement, 5, "la colère reste dû")
	_decret("gardiens")
	ville.tresor = -200
	verdict = ReglesDecrets.juger(ville, 1000)
	assert_eq(verdict["penalite"], 0, "déjà sous zéro : rien de plus")
	assert_eq(ville.tresor, -200)


## Audit (T1) : un trésor négatif AVANT le prélèvement (la ville est déjà en dette) ne doit jamais faire de la pénalité
## un gain. Sans le « maxi(…, 0) » de penalite_pour, 10 % de −1 000 donnerait −100 : le trésor monterait au lieu de baisser.
func test_la_penalite_n_est_jamais_negative_meme_si_le_tresor_d_avant_est_negatif() -> void:
	assert_eq(ReglesDecrets.penalite_pour(-1000), 0, "pas de pénalité négative")
	assert_eq(ReglesDecrets.penalite_pour(0), 0)
	_decret("gardiens")
	ville.tresor = -200
	var verdict := ReglesDecrets.juger(ville, -1000)
	assert_eq(verdict["penalite"], 0, "en dette avant le prélèvement : rien de plus à payer")
	assert_eq(ville.tresor, -200, "le trésor ne monte pas")
	assert_eq(ville.mecontentement, 5, "la colère reste dû")


func test_le_mecontentement_reste_borne_a_cent() -> void:
	_decret("gardiens")
	ville.mecontentement = 98
	ReglesDecrets.juger(ville, 100)
	assert_eq(ville.mecontentement, 100)


func test_la_penalite_mesure_le_tresor_avant_le_sacrifice_dans_un_vrai_mois() -> void:
	ville.date = DateJeu.new(2, 12)
	_decret("gardiens")
	_maison(8, 8)
	ville.tresor = 20000
	var avant := ville.tresor
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	var voulu := int(float(avant + int(rapport["impots"]) - int(rapport["entretien"])) * 0.1)
	assert_gt(int(rapport["tribut"]), 0, "la taxe du Roi est bien prélevé ce mois-là")
	assert_false(rapport["decret"]["respecte"])
	assert_eq(rapport["decret"]["penalite"], voulu)
	assert_eq(ville.tresor, avant + int(rapport["impots"]) - int(rapport["entretien"]) - int(rapport["tribut"]) - voulu)


func test_un_decret_respecte_dans_un_vrai_mois_donne_un_sceau() -> void:
	ville.date = DateJeu.new(2, 12)
	_decret("silence", ReglesDecrets.photo_de_depart(ville))
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_true(rapport["decret"]["respecte"])
	assert_eq(ville.sceaux, 1)
	assert_eq(ville.date.an, 3, "l'année suivante commence")
	assert_ne(ville.decret, DonneesDecrets.AUCUN, "l'ordre de l'an 3 est annoncé")
	assert_ne(ville.decret, "silence", "jamais le même deux ans de suite")


func test_neuf_decrets_de_l_an_2_a_l_an_10() -> void:
	ville.date = DateJeu.new(1, 12)
	ville.tresor = 1000000
	var jugements := 0
	var annonces := 0
	for i in 12 * 10:
		var rapport := ReglesTemps.passer_un_mois(ville, Hasard.du_jeu())
		if not (rapport["decret"] as Dictionary).is_empty():
			jugements += 1
		if rapport["decret_annonce"] != DonneesDecrets.AUCUN:
			annonces += 1
		if ville.date.an > 10:
			break
	assert_eq(annonces, 9, "annoncés aux mois 1 des ans 2 à 10")
	assert_eq(jugements, 9, "jugés aux mois 12 des ans 2 à 10")


# ─── la sauvegarde ───

func test_la_sauvegarde_garde_le_decret_ses_compteurs_et_les_sceaux() -> void:
	ville.decret = "veillees"
	ville.decret_depart = {"petitAutel": 3, "bassin": 1, "ames": 640}
	ville.dernier_decret = "veillees"
	ville.sceaux = 4
	var relue := Sauvegarde.depuis_texte(Sauvegarde.vers_texte(ville))
	assert_eq(relue.decret, "veillees")
	assert_eq(relue.decret_depart, {"petitAutel": 3, "bassin": 1, "ames": 640})
	assert_eq(relue.dernier_decret, "veillees")
	assert_eq(relue.sceaux, 4)
	assert_eq_deep(Sauvegarde.vers_dictionnaire(relue), Sauvegarde.vers_dictionnaire(ville))


func test_une_ancienne_sauvegarde_sans_decret_reste_lisible() -> void:
	var donnees := Sauvegarde.vers_dictionnaire(ville)
	for cle in ["decret", "decret_depart", "dernier_decret", "sceaux"]:
		donnees.erase(cle)
	var relue := Sauvegarde.depuis_dictionnaire(donnees)
	assert_not_null(relue)
	assert_eq(relue.decret, DonneesDecrets.AUCUN)
	assert_eq(relue.sceaux, 0)
	assert_eq(relue.decret_depart, {})


func test_un_decret_inconnu_dans_une_sauvegarde_est_ignore() -> void:
	var donnees := Sauvegarde.vers_dictionnaire(ville)
	donnees["decret"] = "caprice_invente"
	donnees["sceaux"] = -3
	var relue := Sauvegarde.depuis_dictionnaire(donnees)
	assert_eq(relue.decret, DonneesDecrets.AUCUN)
	assert_eq(relue.sceaux, 0)


# ─── des décrets plus durs (REGLES.md, 17.6, session J5) ───

func test_l_humeur_du_roi_monte_avec_les_annees() -> void:
	assert_eq([ReglesDecrets.niveau_du_roi(2), ReglesDecrets.niveau_du_roi(4), ReglesDecrets.niveau_du_roi(5),
			ReglesDecrets.niveau_du_roi(7), ReglesDecrets.niveau_du_roi(8), ReglesDecrets.niveau_du_roi(10)], [0, 0, 1, 1, 2, 2])
	var veillees: Dictionary = DonneesDecrets.DEFINITIONS["veillees"]
	assert_eq([ReglesDecrets.cible_de_l_annee(veillees, 3), ReglesDecrets.cible_de_l_annee(veillees, 6),
			ReglesDecrets.cible_de_l_annee(veillees, 9)], [3, 5, 8])


func test_grande_ville_n_est_plus_tiree_apres_l_an_6() -> void:
	for an in range(7, 11):
		for tirage in [0.0, 0.3, 0.6, 0.99]:
			ville.date = DateJeu.new(an, 1)
			ville.dernier_decret = DonneesDecrets.AUCUN
			assert_ne(ReglesDecrets.annoncer(ville, func() -> float: return tirage), "grande_ville")


func test_silence_interdit_aussi_les_fontaines_mais_pas_les_puits() -> void:
	ville.decret = "silence"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	_poser("puits", 3, 3)
	assert_true(ReglesDecrets.progression(ville)["rempli"], "un puits reste permis (mesure 17.10)")
	_poser("fontaine", 6, 6)
	assert_false(ReglesDecrets.progression(ville)["rempli"], "une fontaine posée : raté")


func test_gardiens_un_poste_pour_quelques_habitations() -> void:
	_decret("gardiens")
	for x in range(1, 21):
		_maison(x, 2)
	_poser("vigiles", 4, 5, 4)
	var progression := ReglesDecrets.progression(ville)
	assert_eq(progression["cible"], 4, "20 habitations / 6 = 4 postes")
	assert_true(progression["rempli"])
	for x in range(1, 21):
		_maison(x, 8)
	progression = ReglesDecrets.progression(ville)
	assert_eq(progression["cible"], 7, "40 habitations / 6 = 7 postes")
	assert_false(progression["rempli"])


## Mission 2 : chaque jugement est noté (an, décret, verdict) pour la frise des sceaux.
func test_chaque_jugement_est_note_dans_l_ordre() -> void:
	ville.date = DateJeu.new(2, 12)
	_decret("silence", ReglesDecrets.photo_de_depart(ville))
	ReglesDecrets.juger(ville, ville.tresor)
	ville.date = DateJeu.new(3, 12)
	_decret("gardiens")
	_maison(8, 8)
	ReglesDecrets.juger(ville, ville.tresor)
	assert_eq(ville.jugements.size(), 2)
	assert_eq_deep(ville.jugements[0], {"an": 2, "decret": "silence", "respecte": true})
	assert_eq_deep(ville.jugements[1], {"an": 3, "decret": "gardiens", "respecte": false})
	ReglesDecrets.juger(ville, ville.tresor)
	assert_eq(ville.jugements.size(), 2, "sans ordre, rien à noter")


## Mission 2 : à chaque fin d'année, la simulation note les âmes (la courbe du règne).
func test_chaque_fin_d_annee_note_les_ames() -> void:
	_maison(8, 8)
	ville.date = DateJeu.new(1, 11)
	ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_eq(ville.ames_par_an.size(), 0, "mois 11 : l'année n'est pas finie")
	ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_eq(ville.ames_par_an.size(), 1, "fin de l'an 1 : une valeur")
	assert_eq(ville.ames_par_an[0], ReglesMaisons.population(ville))



# ─── Session « jouable » (REGLES.md 21.6) : les ordres qui coûtent ───

func test_ville_vivante_et_silence_ne_sont_plus_tires() -> void:
	assert_false(DonneesDecrets.CAPRICES.has("ville_vivante"))
	assert_false(DonneesDecrets.CAPRICES.has("silence"))
	assert_true(DonneesDecrets.DEFINITIONS.has("ville_vivante"), "une ancienne sauvegarde peut l'avoir en cours")
	for i in 60:
		assert_false(ReglesDecrets.annoncer(ville, Hasard.du_jeu()) in ["ville_vivante", "silence"])


func test_garder_de_l_or_selon_les_habitants_du_mois_1() -> void:
	ville.date = DateJeu.new(3, 6)
	_decret("garder_l_or", {"ames": 1000})
	var par: int = DonneesDecrets.DEFINITIONS["garder_l_or"]["or_par_habitant"][0]
	ville.tresor = 1000 * par - 1
	var p := ReglesDecrets.progression(ville)
	assert_eq(p["cible"], 1000 * par)
	assert_false(p["rempli"])
	ville.tresor = 1000 * par
	assert_true(ReglesDecrets.progression(ville)["rempli"])
	# Au jugement, c'est le trésor d'avant la taxe qui compte.
	assert_true(ReglesDecrets.progression(ville, {}, 1000 * par)["rempli"])
	assert_false(ReglesDecrets.progression(ville, {}, 10)["rempli"])


func test_garder_de_l_or_demande_plus_avec_les_annees() -> void:
	_decret("garder_l_or", {"ames": 1000})
	ville.date = DateJeu.new(3, 6)
	var an_3: int = ReglesDecrets.progression(ville)["cible"]
	ville.date = DateJeu.new(9, 6)
	assert_gt(ReglesDecrets.progression(ville)["cible"], an_3)


func test_le_deuil_demande_un_lieu_de_culte_ou_de_loisirs_de_moins() -> void:
	_poser("temple", 2, 2)
	_poser("theatre", 6, 2)
	ville.decret = "deuil"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	assert_eq(ville.decret_depart[ReglesDecrets.CLE_DU_DEUIL], 2)
	assert_false(ReglesDecrets.progression(ville)["rempli"])
	ReglesVille.demolir(ville, 2, 2)
	assert_true(ReglesDecrets.progression(ville)["rempli"], "un temple de moins")
	_poser("petitAutel", 2, 4)
	assert_false(ReglesDecrets.progression(ville)["rempli"], "remplacé par un autel : ça ne compte plus")


func test_le_deuil_est_sauvegarde() -> void:
	_poser("temple", 2, 2)
	ville.decret = "deuil"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	var relue := Sauvegarde.depuis_dictionnaire(Sauvegarde.vers_dictionnaire(ville))
	assert_eq(relue.decret, "deuil")
	assert_eq(relue.decret_depart[ReglesDecrets.CLE_DU_DEUIL], 1)



func test_garder_de_l_or_ajoute_l_or_de_janvier() -> void:
	ville.date = DateJeu.new(3, 6)
	_decret("garder_l_or", {"ames": 100, ReglesDecrets.CLE_DU_TRESOR: 100000})
	var part: float = DonneesDecrets.DEFINITIONS["garder_l_or"]["part_de_janvier"]
	var par: int = DonneesDecrets.DEFINITIONS["garder_l_or"]["or_par_habitant"][0]
	assert_eq(ReglesDecrets.progression(ville)["cible"], int(100000 * part) + 100 * par, "un joueur riche garde son or de janvier, et plus")



func test_le_deuil_n_est_pas_tire_sans_lieu_a_demolir() -> void:
	ville.date = DateJeu.new(2, 1)
	for i in 60:
		assert_ne(ReglesDecrets.annoncer(ville, Hasard.du_jeu()), "deuil", "aucun temple, autel ou théâtre")


func test_le_conseil_du_deuil_choisit_le_lieu_en_double() -> void:
	_maison(10, 10, "villa")
	_poser("temple", 12, 10)
	_poser("temple", 8, 10)
	_poser("theatre", 10, 12)
	# Les deux temples couvrent la maison : l'un des deux peut partir sans priver personne ; le théâtre est seul.
	assert_eq(ReglesDecrets.lieu_conseille_pour_le_deuil(ville), Vector2i(8, 10), "le premier temple dans l'ordre de lecture")


func test_pas_de_conseil_du_deuil_sans_lieu() -> void:
	assert_eq(ReglesDecrets.lieu_conseille_pour_le_deuil(ville), Vector2i(-1, -1))
