extends GutTest
## Les sons du jeu (game/sons.gd, game/musique.gd, game/ambiance_sonore.gd). Mission audio : bus
## par famille, musique générative, ambiance en couches, nouveaux bruitages.

const CHEMIN_D_ESSAI: String = "user://test_reglages_audio.cfg"


func after_each() -> void:
	if FileAccess.file_exists(CHEMIN_D_ESSAI):
		DirAccess.remove_absolute(CHEMIN_D_ESSAI)


func test_sans_ecran_ni_musique_ni_ambiance() -> void:
	# Sans écran (tests, outils), le moteur garderait les flux longs à la fermeture.
	var sons := Sons.new()
	add_child_autofree(sons)
	assert_null(sons._musique)
	assert_null(sons._ambiance)
	sons.basculer()
	sons.basculer()
	assert_null(sons._musique, "remettre le son ne crée pas de lecteur")


func test_les_bruitages_restent() -> void:
	var sons := Sons.new()
	add_child_autofree(sons)
	assert_true(sons._flux.has("pose"))


func test_les_aleas_ont_leurs_bruitages() -> void:
	var sons := Sons.new()
	add_child_autofree(sons)
	for nom in ["eboulement", "contagion", "debordement", "feu_eteint"]:
		assert_true(sons._flux.has(nom), "bruitage manquant : %s" % nom)


func _rapport() -> Dictionary:
	return {"famine": false, "emeute": [], "imprevus": {"nouveaux_feux": [], "batiments_brules": [], "effondrements": [],
			"feux_eteints": [], "crue": false, "epidemie": []}}


func test_chaque_alea_a_son_bruitage_dans_le_mois() -> void:
	var r := _rapport()
	assert_eq(Sons.bruitages_du_mois(r, false, 0, DonneesScenario.FIN_AUCUNE), [])
	r["imprevus"]["effondrements"] = [{"x": 1, "y": 1}]
	r["imprevus"]["epidemie"] = [Vector2i(2, 2)]
	r["imprevus"]["crue"] = true
	r["imprevus"]["feux_eteints"] = [Vector2i(3, 3)]
	var sons := Sons.bruitages_du_mois(r, false, 0, DonneesScenario.FIN_AUCUNE)
	for nom in ["eboulement", "contagion", "debordement", "feu_eteint"]:
		assert_has(sons, nom)


func test_la_fin_de_partie_couvre_tout() -> void:
	var r := _rapport()
	r["imprevus"]["crue"] = true
	assert_eq(Sons.bruitages_du_mois(r, false, 0, DonneesScenario.FIN_VICTOIRE), ["victoire"])


# ─── Mission audio ───

func test_chaque_bruitage_a_son_fichier() -> void:
	var sons := Sons.new()
	add_child_autofree(sons)
	for nom in Sons.BRUITAGES:
		assert_true(sons._flux.has(nom), "bruitage manquant : %s" % nom)


func test_chaque_musique_et_ambiance_a_son_fichier() -> void:
	var chemins: Array[String] = []
	for nom: String in Musique.PISTES.values():
		chemins.append(Musique.DOSSIER + nom + ".mp3")
		assert_true(Musique.GAINS_DB.has(nom), "gain manquant : %s" % nom)
	for motif in ["roi", "colosse"]:
		chemins.append(Musique.DOSSIER + "motif_%s.wav" % motif)
	for nom: String in AmbianceSonore.NAPPES:
		chemins.append(AmbianceSonore.DOSSIER + nom + ".wav")
	for nom in AmbianceSonore.EVENEMENTS:
		chemins.append(AmbianceSonore.DOSSIER + "evt_%s.wav" % nom)
	for chemin in chemins:
		assert_true(ResourceLoader.exists(chemin), "fichier manquant : %s" % chemin)


func test_les_bus_sont_crees_une_seule_fois() -> void:
	Sons.preparer_les_bus()
	var nombre := AudioServer.bus_count
	Sons.preparer_les_bus()
	assert_eq(AudioServer.bus_count, nombre, "pas de bus en double")
	for nom in [Sons.BUS_MUSIQUE, Sons.BUS_AMBIANCE, Sons.BUS_EFFETS]:
		var i := AudioServer.get_bus_index(nom)
		assert_ne(i, -1, "bus %s" % nom)
		assert_eq(AudioServer.get_bus_send(i), &"Master")
	var maitre := AudioServer.get_bus_index(&"Master")
	var limiteurs := 0
	for e in AudioServer.get_bus_effect_count(maitre):
		if AudioServer.get_bus_effect(maitre, e) is AudioEffectHardLimiter:
			limiteurs += 1
	assert_eq(limiteurs, 1, "un seul limiteur sur Master")


func test_les_curseurs_reglent_les_bus() -> void:
	var sons := Sons.new()
	add_child_autofree(sons)
	sons.regler_les_volumes(1.0, 0.5, 0.0)
	assert_almost_eq(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(Sons.BUS_EFFETS)), 0.0, 0.01)
	assert_almost_eq(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(Sons.BUS_AMBIANCE)), linear_to_db(0.5), 0.01)
	assert_true(AudioServer.is_bus_mute(AudioServer.get_bus_index(Sons.BUS_MUSIQUE)), "musique à zéro : bus muet")
	sons.regler_les_volumes(1.0, 0.7, 0.7)
	assert_false(AudioServer.is_bus_mute(AudioServer.get_bus_index(Sons.BUS_MUSIQUE)))


func test_un_bruitage_ne_part_pas_deux_fois_d_affilee() -> void:
	var sons := Sons.new()
	add_child_autofree(sons)
	var coupe_avant := sons.coupe
	sons.coupe = false
	var voix := sons._prochaine_voix
	sons.jouer("clic")
	sons.jouer("clic")
	assert_eq(sons._prochaine_voix, (voix + 1) % Sons.VOIX, "le second clic, trop proche, est ignoré")
	sons.jouer("selection")
	assert_eq(sons._prochaine_voix, (voix + 2) % Sons.VOIX, "un autre bruitage passe")
	sons.coupe = coupe_avant


func test_les_nouvelles_du_roi_sonnent_dans_l_ordre() -> void:
	var r := _rapport()
	r["decret"] = {"decret": "x", "respecte": true}
	r["palier_atteint"] = 2
	r["controle"] = true
	r["tribut"] = 300
	var noms := Sons.bruitages_du_mois(r, false, 1, DonneesScenario.FIN_AUCUNE, true)
	assert_eq(noms, ["nouvel_an", "decret_tenu", "palier", "controle", "sacrifice", "evolution"])
	r["decret"] = {"decret": "x", "respecte": false}
	assert_has(Sons.bruitages_du_mois(r, false, 0, DonneesScenario.FIN_AUCUNE), "decret_rate")


func test_un_rapport_sans_les_nouvelles_cles_reste_lu() -> void:
	# Le rapport de test d'avant la mission audio n'a ni décret, ni tribut, ni contrôle.
	assert_eq(Sons.bruitages_du_mois(_rapport(), false, 0, DonneesScenario.FIN_AUCUNE), [])
	assert_eq(Sons.motif_du_mois(_rapport()), "")


func test_le_roi_chante_quand_il_annonce_un_decret() -> void:
	var r := _rapport()
	r["decret_annonce"] = DonneesDecrets.DEFINITIONS.keys()[0]
	assert_eq(Sons.motif_du_mois(r), "roi")
	r["decret_annonce"] = DonneesDecrets.AUCUN
	assert_eq(Sons.motif_du_mois(r), "")


func test_la_musique_suit_l_humeur_de_la_ville() -> void:
	assert_eq(Musique.humeur_de_la_ville(0, false), Musique.HUMEUR_CALME, "avant le premier palier : calme")
	assert_eq(Musique.humeur_de_la_ville(1, false), Musique.HUMEUR_VIE, "premier palier atteint : la ville vit")
	assert_eq(Musique.humeur_de_la_ville(3, false), Musique.HUMEUR_VIE)
	assert_eq(Musique.humeur_de_la_ville(0, true), Musique.HUMEUR_CRISE, "la crise passe avant tout")
	assert_eq(Musique.humeur_de_la_ville(4, true), Musique.HUMEUR_CRISE)


func test_chaque_moment_a_son_morceau() -> void:
	assert_eq(Musique.piste_pour(Musique.THEME_TITRE, Musique.HUMEUR_CRISE), "piste_titre", "l'écran titre ignore l'humeur")
	assert_eq(Musique.piste_pour(Musique.THEME_VILLE, Musique.HUMEUR_CALME), "piste_calme")
	assert_eq(Musique.piste_pour(Musique.THEME_VILLE, Musique.HUMEUR_VIE), "piste_ville")
	assert_eq(Musique.piste_pour(Musique.THEME_VILLE, Musique.HUMEUR_CRISE), "piste_crise")


func test_le_volume_de_la_musique_est_retenu() -> void:
	var r := Reglages.lire("user://fichier_absent_audio.cfg")
	assert_eq(r.volume_musique, Reglages.VOLUME_MUSIQUE_PAR_DEFAUT, "ancien fichier de réglages : valeur par défaut")
	r.volume_musique = 0.35
	r.ecrire(CHEMIN_D_ESSAI)
	assert_almost_eq(Reglages.lire(CHEMIN_D_ESSAI).volume_musique, 0.35, 0.001)
	r.retablir()
	assert_eq(r.volume_musique, Reglages.VOLUME_MUSIQUE_PAR_DEFAUT)
