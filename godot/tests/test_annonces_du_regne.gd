extends GutTest
## Mission 2 : les temps forts du règne (game/annonces_du_regne.gd pour les mots, game/proclamation.gd pour
## la carte). Les textes sont lus dans data/ et la ville ; la carte ne bloque rien et s'efface seule.

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()


## Aucun trou de format oublié, aucun texte vide.
func _carte_bien_remplie(carte: Dictionary) -> void:
	var texte := AnnoncesDuRegne.texte_entier(carte)
	assert_false(texte.contains("%d") or texte.contains("%s"), "un trou de format est resté : " + texte)
	assert_ne(String(carte["titre"]), "")
	assert_gt((carte["lignes"] as Array).size(), 0)


func _maison(x: int, y: int, niveau: String = "maison") -> void:
	assert_true(ReglesVille.construire(ville, "parcelle", x, y).ok)
	ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = niveau


# ─── Les mots ───

func test_le_debut_du_regne_dit_le_but_le_decret_le_sacrifice_et_le_temps_arrete() -> void:
	var carte := AnnoncesDuRegne.debut_de_regne()
	_carte_bien_remplie(carte)
	var texte := AnnoncesDuRegne.texte_entier(carte)
	assert_string_contains(texte, "AN 1 SUR %d" % DonneesScenario.AN_LIMITE)
	assert_string_contains(texte, "Dès l'an %d, chaque année : un ordre" % DonneesDecrets.PREMIER_AN)
	assert_string_contains(texte, "taxe")
	assert_string_contains(texte, "chemin", "session « jouable » : la carte dit par quoi commencer")
	assert_string_contains(texte, "Espace")
	assert_eq(carte["sceau"], "", "pas de médaille au début")


func test_un_mois_ordinaire_n_a_pas_de_carte() -> void:
	ville.date = DateJeu.new(1, 3)
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	assert_eq(AnnoncesDuRegne.cartes_du_mois(rapport, ville, 0).size(), 0)
	assert_eq(AnnoncesDuRegne.cartes_du_mois({}, ville, 0).size(), 0, "pas de rapport : rien")


func test_le_premier_decret_a_sa_carte_avec_le_bilan_de_l_an_1() -> void:
	ville.date = DateJeu.new(1, 12)
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	var cartes := AnnoncesDuRegne.cartes_du_mois(rapport, ville, 0)
	assert_eq(cartes.size(), 1, "pas de jugement en fin d'an 1 : seulement l'ordre")
	var carte := cartes[0]
	_carte_bien_remplie(carte)
	assert_eq(carte["genre"], AnnoncesDuRegne.GENRE_DECRET)
	var texte := AnnoncesDuRegne.texte_entier(carte)
	assert_string_contains(texte, "PREMIER ORDRE")
	assert_string_contains(texte, "AN %d SUR %d" % [DonneesDecrets.PREMIER_AN, DonneesScenario.AN_LIMITE])
	assert_string_contains(texte, DonneesDecrets.DEFINITIONS[ville.decret]["nom"])
	assert_string_contains(texte, "d'ici le mois %d" % DonneesDecrets.MOIS_DU_JUGEMENT)
	assert_string_contains(texte, "L'an 1 :", "le bilan de l'année finie est sur la carte de l'ordre")
	assert_string_contains(texte, "%d %% du trésor" % roundi(DonneesDecrets.PENALITE_PART_DU_TRESOR * 100.0))


func test_un_decret_tenu_donne_une_carte_de_jugement_avec_le_sceau_puis_le_nouveau_decret() -> void:
	ville.date = DateJeu.new(2, 12)
	ville.decret = "silence"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	var cartes := AnnoncesDuRegne.cartes_du_mois(rapport, ville, 0)
	assert_eq(cartes.size(), 2)
	assert_eq(cartes[0]["genre"], AnnoncesDuRegne.GENRE_JUGEMENT, "le jugement d'abord")
	assert_eq(cartes[1]["genre"], AnnoncesDuRegne.GENRE_DECRET, "puis l'ordre de la nouvelle année")
	assert_eq(cartes[0]["sceau"], AnnoncesDuRegne.SCEAU_TENU)
	# Un étage attend : la carte propose de le bâtir (s'il se paie sans risque) ou d'aller voir la statue.
	assert_true(cartes[0]["action"] in [AnnoncesDuRegne.ACTION_BATIR_L_ETAGE, AnnoncesDuRegne.ACTION_VOIR_LE_COLOSSE])
	var texte := AnnoncesDuRegne.texte_entier(cartes[0])
	assert_string_contains(texte, "FIN DE L'AN 2")
	assert_string_contains(texte, "« Pas de fontaine » tenu")
	assert_string_contains(texte, DonneesColosse.NOMS_DES_ETAGES[0])
	assert_string_contains(texte, "L'an 2 :", "le bilan va sur la carte du jugement")
	assert_false(AnnoncesDuRegne.texte_entier(cartes[1]).contains("L'an 2 :"), "et pas deux fois")
	for carte in cartes:
		_carte_bien_remplie(carte)


func test_un_decret_rate_brise_le_sceau_et_dit_ce_qu_il_coute() -> void:
	ville.date = DateJeu.new(2, 12)
	ville.decret = "gardiens"
	_maison(8, 8)
	ville.tresor = 20000
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	var carte := AnnoncesDuRegne.cartes_du_mois(rapport, ville, 0)[0]
	assert_eq(carte["sceau"], AnnoncesDuRegne.SCEAU_RATE)
	assert_eq(carte["action"], "", "rien à bâtir")
	var texte := AnnoncesDuRegne.texte_entier(carte)
	assert_string_contains(texte, "« Assez de pompiers » raté")
	assert_string_contains(texte, "%s or" % Aide._milliers(int(rapport["decret"]["penalite"])))
	assert_string_contains(texte, "+%d de colère" % DonneesDecrets.MECONTENTEMENT_D_UN_ECHEC)
	assert_string_contains(texte, "Taxe du Roi payée : %s" % Aide._milliers(int(rapport["tribut"])))


func test_un_palier_atteint_a_sa_carte() -> void:
	ville.palier = 1
	var carte := AnnoncesDuRegne.palier_atteint(1, ville)
	_carte_bien_remplie(carte)
	var texte := AnnoncesDuRegne.texte_entier(carte)
	assert_string_contains(texte, DonneesScenario.NOMS_DES_PALIERS[0])
	assert_string_contains(texte, "Prochain rang : « %s »" % DonneesScenario.NOMS_DES_PALIERS[1])
	ville.palier = DonneesScenario.PALIERS_D_AMES.size()
	assert_string_contains(AnnoncesDuRegne.texte_entier(AnnoncesDuRegne.palier_atteint(ville.palier, ville)), "dernier rang")


func test_le_rapport_d_un_palier_donne_sa_carte() -> void:
	var cartes := AnnoncesDuRegne.cartes_du_mois({"palier_atteint": 1, "decret": {}, "decret_annonce": "", "tribut": 0}, ville, 0)
	assert_eq(cartes.size(), 1)
	assert_eq(cartes[0]["genre"], AnnoncesDuRegne.GENRE_PALIER)


func test_chaque_etage_du_colosse_a_sa_carte() -> void:
	for etage in DonneesColosse.NOMS_DES_ETAGES.size():
		var carte := AnnoncesDuRegne.etage_bati(etage)
		_carte_bien_remplie(carte)
		var texte := AnnoncesDuRegne.texte_entier(carte)
		assert_string_contains(texte, "ÉTAGE %d SUR %d" % [etage + 1, DonneesColosse.NOMS_DES_ETAGES.size()])
		assert_string_contains(texte, DonneesColosse.BONUS_EXPLIQUES[etage])
		assert_eq(carte["action"], AnnoncesDuRegne.ACTION_VOIR_L_ETAGE)


func test_une_partie_finie_n_a_plus_de_carte() -> void:
	ville.fin = DonneesScenario.FIN_VICTOIRE
	assert_eq(AnnoncesDuRegne.cartes_du_mois({"palier_atteint": 1, "decret": {}, "decret_annonce": ""}, ville, 0).size(), 0,
			"l'écran de fin dit tout")


# ─── La carte ───

func _proclamation() -> Proclamation:
	var p := Proclamation.new()
	add_child_autofree(p)
	p.placer(Vector2(1920, 1080) / Affichage.ECHELLE_INTERFACE, 40.0, 1920.0 / Affichage.ECHELLE_INTERFACE - 160.0)
	return p


func test_une_seule_carte_a_la_fois_les_autres_attendent() -> void:
	var p := _proclamation()
	p.annoncer(AnnoncesDuRegne.debut_de_regne())
	p.annoncer(AnnoncesDuRegne.etage_bati(0))
	p.annoncer(AnnoncesDuRegne.palier_atteint(1, ville))
	assert_true(p.est_ouverte())
	assert_eq(p.genre_affiche(), AnnoncesDuRegne.GENRE_DEBUT)
	assert_eq(p.nombre_en_attente(), 2)
	for i in Proclamation.ATTENTE_MAX + 3:
		p.annoncer(AnnoncesDuRegne.palier_atteint(1, ville))
	assert_eq(p.nombre_en_attente(), Proclamation.ATTENTE_MAX, "la file ne grossit pas sans fin")


func test_la_carte_attend_tant_que_le_temps_est_arrete_puis_s_efface_seule() -> void:
	var p := _proclamation()
	p.temps_en_marche = false
	p.annoncer(AnnoncesDuRegne.palier_atteint(1, ville))
	p._process(Proclamation.LECTURE_MAX + 5.0)
	assert_true(p.est_ouverte(), "le temps est arrêté : la carte reste")
	p.temps_en_marche = true
	p._process(Proclamation.LECTURE_MAX + 0.1)
	await wait_seconds(Proclamation.DUREE_DE_DISPARITION + 0.15)
	assert_false(p.est_ouverte(), "le temps passe : elle s'efface seule")


func test_un_clic_ferme_la_carte_et_montre_la_suivante() -> void:
	var p := _proclamation()
	p.annoncer(AnnoncesDuRegne.debut_de_regne())
	p.annoncer(AnnoncesDuRegne.etage_bati(0))
	var clic := InputEventMouseButton.new()
	clic.button_index = MOUSE_BUTTON_LEFT
	clic.pressed = true
	p._panneau.gui_input.emit(clic)
	await wait_seconds(Proclamation.DUREE_DE_DISPARITION + 0.15)
	assert_eq(p.genre_affiche(), AnnoncesDuRegne.GENRE_COLOSSE)
	assert_eq(p.nombre_en_attente(), 0)


func test_le_bouton_voir_le_colosse_demande_l_action() -> void:
	var p := _proclamation()
	watch_signals(p)
	p.annoncer(AnnoncesDuRegne.etage_bati(2))
	var bouton := p.find_child("Action", true, false) as Bouton
	assert_not_null(bouton)
	bouton.pressed.emit()
	assert_signal_emitted_with_parameters(p, "action_demandee", [AnnoncesDuRegne.ACTION_VOIR_L_ETAGE])


func test_la_carte_tient_dans_l_ecran_a_gauche_du_panneau_aux_deux_tailles() -> void:
	# 853 × 480 points : l'écran du jeu (en 1920 × 1080 comme en 1280 × 720, l'image est seulement réduite) ;
	# 569 × 320 points : une marge de sécurité, pour une fenêtre bien plus petite.
	for ecran in [Vector2(1920, 1080) / Affichage.ECHELLE_INTERFACE, Vector2(1280, 720) / Affichage.ECHELLE_INTERFACE]:
		var p := Proclamation.new()
		add_child_autofree(p)
		var droite: float = ecran.x - PanneauObjectifs.LARGEUR - 10.0
		p.placer(ecran, 40.0, droite)
		# Les deux cartes les plus longues : le début du règne et le premier décret (avec le bilan de l'an 1).
		ville.date = DateJeu.new(1, 12)
		var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
		var sacrifice := AnnoncesDuRegne.sacrifice_en_approche(ville)
		for carte in [AnnoncesDuRegne.debut_de_regne(), AnnoncesDuRegne.cartes_du_mois(rapport, ville, 0)[0], sacrifice]:
			p.tout_effacer()
			p.annoncer(carte)
			await wait_process_frames(3)
			var rect := p.zones_occupees()[0]
			var nom := "écran %s, carte « %s »" % [ecran, carte["genre"]]
			assert_true(Rect2(Vector2.ZERO, ecran).encloses(rect), "%s : %s" % [nom, rect])
			assert_lte(rect.end.x, droite + 0.5, nom + " : la carte ne passe pas sous le panneau des objectifs")
			assert_lt(rect.end.y, ecran.y * 0.75, nom + " : la carte laisse voir la ville et le menu du bas (%s)" % rect)
		ville = AidesDeTest.ville_d_essai()


func test_le_temps_de_lecture_suit_la_longueur_du_texte() -> void:
	var court := Proclamation.temps_de_lecture(AnnoncesDuRegne.etage_bati(0))
	var long := Proclamation.temps_de_lecture(AnnoncesDuRegne.debut_de_regne())
	assert_between(court, Proclamation.LECTURE_MIN, Proclamation.LECTURE_MAX)
	assert_between(long, Proclamation.LECTURE_MIN, Proclamation.LECTURE_MAX)
	assert_gt(long, court)


## Le sceau tombe quand sonne le jugement (Sons.retard_du_bruitage), sinon après un court retard.
func test_le_sceau_tombe_avec_le_son_du_jugement() -> void:
	var noms: Array[String] = ["nouvel_an", "decret_tenu", "sacrifice", "evolution"]
	assert_almost_eq(Sons.retard_du_bruitage(noms, "decret_tenu"), Sons.DECALAGE_DU_MOIS, 0.001)
	assert_eq(Sons.retard_du_bruitage(noms, "evolution"), -1.0, "au-delà des bruitages joués")
	assert_eq(Sons.retard_du_bruitage(noms, "decret_rate"), -1.0)
	var maintenant := 10000
	assert_eq(Proclamation.retard_du_sceau({}, maintenant), Proclamation.RETARD_DU_SCEAU, "sans son noté")
	var dans_deux_secondes := {"moment_du_sceau": maintenant + 2000}
	assert_almost_eq(Proclamation.retard_du_sceau(dans_deux_secondes, maintenant), 2.0 - Proclamation.DUREE_DE_LA_CHUTE, 0.001,
			"le choc tombe pile sur le son")
	assert_almost_eq(Proclamation.retard_du_sceau({"moment_du_sceau": maintenant + 100}, maintenant), Proclamation.RETARD_MIN_DU_SCEAU, 0.001)
	assert_eq(Proclamation.retard_du_sceau({"moment_du_sceau": maintenant - 5000}, maintenant), Proclamation.RETARD_DU_SCEAU,
			"la carte attendait son tour : le son est loin")


## La statue monte quand un étage est bâti, pas quand une partie s'ouvre ; « Voir le Colosse » rejoue la montée.
func test_la_statue_monte_quand_un_etage_est_bati() -> void:
	var colosse := ColosseSurLaCarte.new(Vector2(1500, 900))
	add_child_autofree(colosse)
	colosse.changer(3)
	assert_false(colosse.monte(), "une sauvegarde relue avec 3 étages : pas de montée")
	colosse.changer(3)
	assert_false(colosse.monte(), "rien de neuf : rien ne bouge")
	colosse.changer(4)
	assert_true(colosse.monte(), "un étage de plus : la statue monte")
	await wait_seconds(ColosseSurLaCarte.DUREE_DE_LA_MONTEE + 0.2)
	assert_false(colosse.monte(), "la montée se termine")
	colosse.celebrer()
	assert_true(colosse.monte(), "on vient la voir : la montée se rejoue")


# ─── La frise des sceaux ───

func test_la_frise_lit_les_verdicts_l_annee_et_le_decret_en_cours() -> void:
	var frise: FriseDesSceaux = autofree(FriseDesSceaux.new())
	var jugements: Array[Dictionary] = [{"an": 2, "decret": "silence", "respecte": true}, {"an": 3, "decret": "gardiens", "respecte": false}]
	frise.lire(jugements, 4, true)
	assert_eq(frise.etat_de_l_an(2), FriseDesSceaux.ETAT_TENU)
	assert_eq(frise.etat_de_l_an(3), FriseDesSceaux.ETAT_RATE)
	assert_eq(frise.etat_de_l_an(4), FriseDesSceaux.ETAT_EN_COURS)
	assert_eq(frise.etat_de_l_an(5), FriseDesSceaux.ETAT_A_VENIR)
	assert_eq(frise.compte(), Vector2i(1, 2))
	assert_eq(FriseDesSceaux.nombre_d_annees(), DonneesDecrets.DERNIER_AN - DonneesDecrets.PREMIER_AN + 1)
	# Une ancienne sauvegarde : l'an 2 et 3 passés sans verdict gardé.
	frise.lire([], 4, true)
	assert_eq(frise.etat_de_l_an(2), FriseDesSceaux.ETAT_INCONNU)


func test_la_carte_du_jugement_porte_la_frise() -> void:
	ville.date = DateJeu.new(2, 12)
	ville.decret = "silence"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	var rapport := ReglesTemps.passer_un_mois(ville, Hasard.jamais())
	var carte := AnnoncesDuRegne.cartes_du_mois(rapport, ville, 0)[0]
	assert_true(carte.has("frise"))
	assert_eq(carte["frise"]["mis_en_valeur"], 2)
	var p := _proclamation()
	p.annoncer(carte)
	var rangee := p.find_child("Frise", true, false)
	assert_not_null(rangee, "la carte montre la frise")
	assert_string_contains((rangee.get_child(0) as Label).text, "1 sur 1")


func test_le_panneau_des_objectifs_montre_la_frise_des_l_an_2() -> void:
	var panneau: PanneauObjectifs = autofree(PanneauObjectifs.new())
	add_child(panneau)
	panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
	assert_null(panneau.find_child("FriseDesSceaux", true, false), "an 1 : pas encore de ordre")
	ville.date = DateJeu.new(2, 3)
	panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
	assert_not_null(panneau.find_child("FriseDesSceaux", true, false))


func test_avec_la_couronne_le_panneau_annonce_une_penalite_de_5_pour_cent() -> void:
	ville.date = DateJeu.new(9, 3)
	ville.decret = "silence"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	ville.etages_du_colosse = DonneesColosse.ETAGE_COURONNE
	assert_eq(TableauDeBord.decret_affiche(ville)["penalite"], roundi(DonneesColosse.PENALITE_AVEC_LA_COURONNE * 100.0))


## L'écran de fin du règne montre la frise des décrets jugés (et la cache s'il n'y en a aucun).
func test_l_ecran_de_fin_montre_la_frise_des_decrets() -> void:
	var fin := FinDePartie.new()
	add_child_autofree(fin)
	ville.fin = DonneesScenario.FIN_VICTOIRE
	ville.date = DateJeu.new(11, 1)
	ville.jugements.assign([{"an": 2, "decret": "silence", "respecte": true}, {"an": 3, "decret": "gardiens", "respecte": false},
			{"an": 4, "decret": "veillees", "respecte": true}])
	fin.montrer(ville, Vector2(1920, 1080) / Affichage.ECHELLE_INTERFACE)
	var texte := fin.find_child("TexteDeLaFrise", true, false) as Label
	assert_true(texte.visible)
	assert_eq(texte.text, "Ordres du Roi : 2 tenus sur 3")
	assert_eq(FinDePartie.texte_de_la_frise(1, 1), "Ordres du Roi : 1 tenu sur 1")
	ville.jugements.clear()
	fin.montrer(ville, Vector2(1920, 1080) / Affichage.ECHELLE_INTERFACE)
	assert_false(texte.visible, "aucun ordre jugé (défaite en l'an 1, ancienne sauvegarde) : pas de frise")


## « Silence » défend un bâtiment : sa miniature est barrée sur la carte ; les autres décrets ne le sont pas.
func test_le_batiment_d_un_decret_qui_interdit_est_barre() -> void:
	ville.date = DateJeu.new(2, 1)
	for decret: String in DonneesDecrets.CAPRICES:
		ville.decret = decret
		ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
		var carte := AnnoncesDuRegne.nouveau_decret(decret, ville)
		var interdit := String(DonneesDecrets.DEFINITIONS[decret]["genre"]) == "pas_plus_de_batiments"
		assert_eq(bool(carte.get("interdit", false)), interdit, decret)
		var p := _proclamation()
		p.annoncer(carte)
		assert_eq(p.find_child("Interdit", true, false) != null, interdit, decret + " : barre sur la miniature")


# ─── Le décret suivi en cours d'année ───

func test_le_suivi_du_decret_annonce_un_changement_une_fois_par_sorte() -> void:
	var suivi := {}
	assert_eq(AnnoncesDuRegne.suivre_le_decret(suivi, "silence", 3, true), "", "un nouveau ordre ne s'annonce pas : on note son état")
	assert_eq(AnnoncesDuRegne.suivre_le_decret(suivi, "silence", 3, true), "", "rien n'a changé")
	assert_eq(AnnoncesDuRegne.suivre_le_decret(suivi, "silence", 3, false), AnnoncesDuRegne.DECRET_PERDU)
	assert_eq(AnnoncesDuRegne.suivre_le_decret(suivi, "silence", 3, true), AnnoncesDuRegne.DECRET_REMPLI)
	assert_eq(AnnoncesDuRegne.suivre_le_decret(suivi, "silence", 3, false), "", "une condition qui hésite ne répète pas")
	assert_eq(AnnoncesDuRegne.suivre_le_decret(suivi, "silence", 3, true), "")
	# L'année suivante (même caprice possible plus tard) : on repart de zéro.
	assert_eq(AnnoncesDuRegne.suivre_le_decret(suivi, "gardiens", 4, false), "")
	assert_eq(AnnoncesDuRegne.suivre_le_decret(suivi, "gardiens", 4, true), AnnoncesDuRegne.DECRET_REMPLI)
	assert_eq(AnnoncesDuRegne.suivre_le_decret(suivi, DonneesDecrets.AUCUN, 4, false), "", "plus de ordre (jugé)")
	assert_true(suivi.is_empty())


func test_la_carte_d_avancee_dit_rempli_ou_ce_qui_manque() -> void:
	ville.date = DateJeu.new(3, 5)
	ville.decret = "gardiens"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	_maison(8, 8)
	var perdu := AnnoncesDuRegne.avancee_du_decret(ville, false)
	_carte_bien_remplie(perdu)
	var texte := AnnoncesDuRegne.texte_entier(perdu)
	assert_string_contains(texte, "« Assez de pompiers » : plus rempli")
	var affiche := TableauDeBord.decret_affiche(ville)
	assert_string_contains(texte, "%d / %d" % [affiche["valeur"], affiche["cible"]])
	assert_eq(perdu["couleur"], Affichage.ETAT_ATTENTION)
	var rempli := AnnoncesDuRegne.avancee_du_decret(ville, true)
	assert_string_contains(AnnoncesDuRegne.texte_entier(rempli), "« Assez de pompiers » rempli")
	assert_string_contains(AnnoncesDuRegne.texte_entier(rempli), "fin du mois %d" % DonneesDecrets.MOIS_DU_JUGEMENT)
	assert_string_contains(String(AnnoncesDuRegne.avancee_pour_le_journal(ville, false)["texte"]), "plus rempli")


## « Silence » (cible 0) : jamais « 1 / 0 » ; la carte et le panneau disent ce qui cloche en mots.
func test_un_decret_qui_interdit_se_lit_sans_1_sur_0() -> void:
	assert_eq(AnnoncesDuRegne.avancee_lisible({"valeur": 2, "cible": 3}), "2 / 3")
	assert_eq(AnnoncesDuRegne.avancee_lisible({"valeur": 1, "cible": 0}), "1 posé depuis le mois 1, il n'en faut aucun")
	assert_eq(AnnoncesDuRegne.avancee_lisible({"valeur": 2, "cible": 0}), "2 posés depuis le mois 1, il n'en faut aucun")
	ville.date = DateJeu.new(3, 4)
	ville.decret = "silence"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	ville.cadenas_ignores = true
	assert_true(ReglesVille.construire(ville, "bassin", 10, 10).ok or ReglesVille.construire(ville, "bassin", 12, 12).ok)
	assert_false(AnnoncesDuRegne.texte_entier(AnnoncesDuRegne.avancee_du_decret(ville, false)).contains("/ 0"))
	var panneau: PanneauObjectifs = autofree(PanneauObjectifs.new())
	add_child(panneau)
	panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
	var textes: Array[String] = []
	for etiquette in panneau.find_children("*", "Label", true, false):
		textes.append((etiquette as Label).text)
	assert_true(textes.has("rompu"), "le panneau dit « rompu »")


## L'onde du palier : elle part, allume les habitations habitées (pas les parcelles vides), puis s'arrête.
func test_l_onde_du_palier_allume_les_habitations_puis_s_arrete() -> void:
	_maison(8, 8)
	_maison(10, 10)
	assert_true(ReglesVille.construire(ville, "parcelle", 14, 14).ok, "une parcelle vide, sans habitant")
	var onde := OndeDuPalier.new()
	add_child_autofree(onde)
	onde.lancer(ville, Affichage.centre_sol(9, 9))
	assert_true(onde.en_cours())
	assert_eq(onde.nombre_d_habitations(), 2, "seules les habitations où vivent des habitants s'allument")
	await wait_seconds(OndeDuPalier.DUREE + 0.2)
	assert_false(onde.en_cours())


## Au survol, chaque pastille de la frise dit son année, son décret et son verdict (panneau des objectifs).
func test_la_frise_du_panneau_dit_chaque_annee_au_survol() -> void:
	var frise := FriseDesSceaux.new()
	add_child_autofree(frise)
	frise.size = Vector2(FriseDesSceaux.nombre_d_annees() * 10.0, 10.0)
	var jugements: Array[Dictionary] = [{"an": 2, "decret": "silence", "respecte": true}, {"an": 3, "decret": "gardiens", "respecte": false}]
	frise.lire(jugements, 4, true)
	frise.activer_les_bulles("Plus d'autels")
	assert_eq(frise.texte_de_l_an(2), "An 2 : ordre « Pas de fontaine » tenu, le Roi a donné une médaille.")
	assert_eq(frise.texte_de_l_an(3), "An 3 : ordre « Assez de pompiers » raté.")
	assert_string_contains(frise.texte_de_l_an(4), "« Plus d'autels » en cours")
	assert_eq(frise.texte_de_l_an(7), "An 7 : ordre à venir.")
	watch_signals(frise)
	var mouvement := InputEventMouseMotion.new()
	mouvement.position = Vector2(15.0, 5.0) # la deuxième pastille : l'an 3
	frise._gui_input(mouvement)
	assert_signal_emitted(frise, "survol_commence")
	assert_eq(get_signal_parameters(frise, "survol_commence")[0], "An 3 : ordre « Assez de pompiers » raté.")
	frise._sortie_de_la_souris()
	assert_signal_emitted(frise, "survol_fini")


func test_le_panneau_relaie_les_bulles_de_la_frise() -> void:
	ville.date = DateJeu.new(3, 2)
	ville.jugements.assign([{"an": 2, "decret": "silence", "respecte": true}])
	var panneau: PanneauObjectifs = autofree(PanneauObjectifs.new())
	add_child(panneau)
	panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
	watch_signals(panneau)
	var frise := panneau.find_child("FriseDesSceaux", true, false) as FriseDesSceaux
	frise.survol_commence.emit("essai", Rect2())
	assert_signal_emitted_with_parameters(panneau, "survol_commence", ["essai", Rect2()])


## Sur l'écran de fin, survoler une pastille de la frise montre sa bulle.
func test_l_ecran_de_fin_explique_chaque_pastille_au_survol() -> void:
	var fin := FinDePartie.new()
	add_child_autofree(fin)
	ville.fin = DonneesScenario.FIN_VICTOIRE
	ville.date = DateJeu.new(11, 1)
	ville.jugements.assign([{"an": 2, "decret": "silence", "respecte": true}])
	fin.montrer(ville, Vector2(1920, 1080) / Affichage.ECHELLE_INTERFACE)
	var frise := fin.find_child("FriseDesSceaux", true, false) as FriseDesSceaux
	var mouvement := InputEventMouseMotion.new()
	mouvement.position = Vector2(2.0, 5.0)
	frise._gui_input(mouvement)
	var bulle: Infobulle = fin._bulle
	assert_true(bulle.visible)
	assert_eq(bulle.text, "An 2 : ordre « Pas de fontaine » tenu, le Roi a donné une médaille.")
	frise._sortie_de_la_souris()
	assert_false(bulle.visible)


## La carte dit combien d'annonces attendent derrière elle.
func test_la_carte_dit_combien_d_annonces_attendent() -> void:
	var p := _proclamation()
	p.annoncer(AnnoncesDuRegne.etage_bati(0))
	var indication := p.find_child("Indication", true, false) as Label
	assert_eq(indication.text, "Clic ou Échap : fermer")
	p.annoncer(AnnoncesDuRegne.palier_atteint(1, ville))
	assert_string_contains(indication.text, "1 autre annonce ensuite")
	p.annoncer(AnnoncesDuRegne.palier_atteint(1, ville))
	assert_string_contains(indication.text, "2 autres annonces ensuite")


# ─── Le sacrifice et l'audit (mission 2, complément) ───

func test_le_premier_sacrifice_explique_la_declaration() -> void:
	ville.date = DateJeu.new(2, 9)
	_maison(8, 8)
	var carte := AnnoncesDuRegne.sacrifice_en_approche(ville)
	_carte_bien_remplie(carte)
	var texte := AnnoncesDuRegne.texte_entier(carte)
	assert_string_contains(texte, "Dans %d mois" % ReglesDepenses.mois_avant_le_tribut(ville.date))
	assert_string_contains(texte, "%s or" % Aide._milliers(ReglesDepenses.tribut_declare(ville, ville.declaration)))
	for cle in ["arrangee", "truquee"]:
		assert_string_contains(texte, "« %s »" % DonneesEconomie.DECLARATION[cle]["nom"])
	assert_string_contains(texte, "amende de %d fois" % DonneesEconomie.AMENDE_PAR_OBOLE_CACHEE)


func test_le_bilan_de_l_an_dit_le_verdict_du_controle() -> void:
	ville.date = DateJeu.new(3, 1)
	var controle := AnnoncesDuRegne.bilan_de_l_an({"tribut": 100, "amende": 60, "controle": true, "declaration": "truquee"}, ville, 0)
	assert_eq(controle.size(), 2)
	assert_string_contains(String(controle[1]["texte"]), "amende de 60 or")
	var passee := AnnoncesDuRegne.bilan_de_l_an({"tribut": 100, "controle": false, "declaration": "arrangee"}, ville, 0)
	assert_string_contains(String(passee[1]["texte"]), "« %s » est passée" % DonneesEconomie.DECLARATION["arrangee"]["nom"])
	var honnete := AnnoncesDuRegne.bilan_de_l_an({"tribut": 100, "controle": false, "declaration": "honnete"}, ville, 0)
	assert_eq(honnete.size(), 1, "déclaration honnête : rien à dire du contrôle")


## L'exemple du tutoriel : la carte du premier décret, sans lancer de décret.
func test_l_exemple_du_tutoriel_montre_un_decret_sans_en_lancer() -> void:
	var carte := AnnoncesDuRegne.exemple_de_decret()
	_carte_bien_remplie(carte)
	var texte := AnnoncesDuRegne.texte_entier(carte)
	assert_string_contains(texte, "EXEMPLE")
	assert_string_contains(texte, "« %s »" % DonneesDecrets.DEFINITIONS["veillees"]["nom"])
	assert_string_contains(texte, "Bâtir %d" % DonneesDecrets.DEFINITIONS["veillees"]["cibles"][0])
	assert_eq(ville.decret, DonneesDecrets.AUCUN)


## Le bouton « Bâtir » du Colosse tient dans le panneau, même pour la Couronne (50 000 oboles).
func test_le_bouton_du_colosse_n_est_jamais_coupe() -> void:
	var panneau: PanneauObjectifs = autofree(PanneauObjectifs.new())
	add_child(panneau)
	ville.date = DateJeu.new(9, 2)
	ville.tresor = 1000000
	for etage in DonneesColosse.COUTS_DES_ETAGES.size():
		ville.etages_du_colosse = etage
		ville.sceaux = etage + 1
		panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
		var bouton := panneau.find_child("EtageDuColosse", true, false) as Bouton
		assert_not_null(bouton, "étage %d" % etage)
		var police := bouton.get_theme_font("font")
		var largeur_du_texte := police.get_string_size(bouton.text, HORIZONTAL_ALIGNMENT_LEFT, -1, bouton.get_theme_font_size("font_size")).x
		assert_lte(largeur_du_texte, bouton.custom_minimum_size.x - 6.0, "« %s » tient dans le bouton" % bouton.text)


## La barre du haut montre l'année sur la durée du règne, et sa bulle le temps qui reste.
func test_la_date_montre_les_dix_ans_du_regne() -> void:
	ville.date = DateJeu.new(3, 1)
	assert_eq(TableauDeBord.texte_de_la_date(ville), "An 3/%d, mois 1" % DonneesScenario.AN_LIMITE)
	assert_string_contains(TableauDeBord.fin_du_regne_en_mots(ville), "encore 8 ans")
	ville.date = DateJeu.new(DonneesScenario.AN_LIMITE, 12)
	assert_string_contains(TableauDeBord.fin_du_regne_en_mots(ville), "encore 1 mois")
	ville.date = DateJeu.new(DonneesScenario.AN_LIMITE - 1, 6)
	assert_string_contains(TableauDeBord.fin_du_regne_en_mots(ville), "encore 1 an et 7 mois")
	ville.partie_libre = true
	ville.date = DateJeu.new(12, 4)
	assert_eq(TableauDeBord.texte_de_la_date(ville), "An 12, mois 4", "partie libre : plus de « /10 »")
	assert_eq(TableauDeBord.fin_du_regne_en_mots(ville), "")


## Le bilan de l'année dit le score et ce que l'année lui a rapporté.
func test_le_bilan_de_l_an_dit_le_gain_de_score() -> void:
	ville.date = DateJeu.new(3, 1)
	_maison(8, 8)
	ville.palier = 2
	var score := ReglesScenario.score(ville)
	var lignes := AnnoncesDuRegne.bilan_de_l_an({"tribut": 0}, ville, 0, score - 1200)
	assert_eq(lignes.size(), 2)
	assert_eq(String(lignes[1]["texte"]), "Score : %s (+1 200 cette année)." % Aide._milliers(score))
	assert_eq(AnnoncesDuRegne.bilan_de_l_an({"tribut": 0}, ville, 0).size(), 1, "sans score de départ : pas de ligne")


## La carte du jugement la plus chargée (bilan, score, contrôle, frise) tient elle aussi dans l'écran du jeu.
func test_la_carte_du_jugement_la_plus_chargee_tient_a_l_ecran() -> void:
	ville.date = DateJeu.new(3, 1)
	ville.sceaux = 1
	ville.jugements.assign([{"an": 2, "decret": "silence", "respecte": true}])
	var bilan := AnnoncesDuRegne.bilan_de_l_an({"tribut": 900, "amende": 300, "controle": true, "declaration": "truquee"}, ville, 0, 0)
	var carte := AnnoncesDuRegne.jugement_du_decret({"decret": "silence", "respecte": true, "penalite": 0}, ville, bilan)
	var ecran := Vector2(1920, 1080) / Affichage.ECHELLE_INTERFACE
	var p := Proclamation.new()
	add_child_autofree(p)
	var droite: float = ecran.x - PanneauObjectifs.LARGEUR - 10.0
	p.placer(ecran, 70.0, droite) # sous deux alertes
	p.annoncer(carte)
	await wait_process_frames(3)
	var rect := p.zones_occupees()[0]
	assert_true(Rect2(Vector2.ZERO, ecran).encloses(rect), str(rect))
	assert_lt(rect.end.y, ecran.y * 0.75, "la carte laisse voir le bas de la ville et le menu (%s)" % rect)


## Un sceau attend son étage et le trésor suffit : le bouton « Bâtir » pulse ; sans assez d'oboles, il ne pulse pas.
func test_le_bouton_du_colosse_pulse_quand_l_etage_est_batissable() -> void:
	var panneau: PanneauObjectifs = autofree(PanneauObjectifs.new())
	add_child(panneau)
	ville.date = DateJeu.new(3, 2)
	ville.sceaux = 1
	ville.tresor = 100000
	panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
	assert_true((panneau.find_child("EtageDuColosse", true, false) as Bouton).est_surligne())
	ville.tresor = 10
	panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
	assert_false((panneau.find_child("EtageDuColosse", true, false) as Bouton).est_surligne(), "pas assez d'or : pas d'appel")


## Sur l'écran de fin, la pastille du dernier décret jugé luit (il n'a pas eu de carte : le règne finissait).
func test_l_ecran_de_fin_met_en_valeur_le_dernier_verdict() -> void:
	var fin := FinDePartie.new()
	add_child_autofree(fin)
	ville.fin = DonneesScenario.FIN_VICTOIRE
	ville.date = DateJeu.new(11, 1)
	ville.jugements.assign([{"an": 9, "decret": "silence", "respecte": true}, {"an": 10, "decret": "gardiens", "respecte": false}])
	fin.montrer(ville, Vector2(1920, 1080) / Affichage.ECHELLE_INTERFACE)
	assert_eq((fin.find_child("FriseDesSceaux", true, false) as FriseDesSceaux).an_mis_en_valeur, 10)


## Avant le premier étage, le bouton dit qu'on va voir l'îlot (pas une statue qui n'existe pas encore), et il n'est pas coupé.
func test_avant_le_premier_etage_on_va_voir_l_ilot() -> void:
	ville.date = DateJeu.new(3, 1)
	ville.tresor = 0 # pas de quoi bâtir : la carte propose seulement de voir
	ville.sceaux = 1
	var carte := AnnoncesDuRegne.jugement_du_decret({"decret": "silence", "respecte": true, "penalite": 0}, ville)
	assert_eq(carte["texte_de_l_action"], "Voir l'îlot du Colosse")
	var p := _proclamation()
	p.annoncer(carte)
	var bouton := p.find_child("Action", true, false) as Bouton
	assert_eq(bouton.text, "Voir l'îlot du Colosse")
	var largeur := bouton.get_theme_font("font").get_string_size(bouton.text, HORIZONTAL_ALIGNMENT_LEFT, -1, bouton.get_theme_font_size("font_size")).x
	assert_lte(largeur, bouton.custom_minimum_size.x - 6.0, "le texte tient dans le bouton")
	ville.etages_du_colosse = 1
	ville.sceaux = 2
	assert_false(AnnoncesDuRegne.jugement_du_decret({"decret": "silence", "respecte": true, "penalite": 0}, ville).has("texte_de_l_action"))


## « Gardiens » : la cible suit la ville ; la condition dit la règle (un poste pour N habitations occupées).
func test_la_condition_de_gardiens_dit_pourquoi_la_cible_monte() -> void:
	ville.date = DateJeu.new(3, 2)
	ville.decret = "gardiens"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	var n: int = DonneesDecrets.DEFINITIONS["gardiens"]["habitations_par_batiment"][ReglesDecrets.niveau_du_roi(3)]
	assert_string_contains(String(TableauDeBord.decret_affiche(ville)["condition"]), "(1 pour %d habitations occupées)" % n)


## La frise de la carte du jugement a ses bulles, et la bulle s'efface si la carte part sous la souris.
func test_la_frise_de_la_carte_a_ses_bulles() -> void:
	ville.date = DateJeu.new(3, 1)
	ville.jugements.assign([{"an": 2, "decret": "silence", "respecte": true}])
	var p := _proclamation()
	watch_signals(p)
	p.annoncer(AnnoncesDuRegne.jugement_du_decret({"decret": "silence", "respecte": true, "penalite": 0}, ville))
	var frise := p.find_child("FriseDesSceaux", true, false) as FriseDesSceaux
	frise.size = Vector2(FriseDesSceaux.nombre_d_annees() * 13.0, 13.0)
	var mouvement := InputEventMouseMotion.new()
	mouvement.position = Vector2(3.0, 5.0)
	frise._gui_input(mouvement)
	assert_signal_emitted_with_parameters(p, "survol_commence", ["An 2 : ordre « Pas de fontaine » tenu, le Roi a donné une médaille.", frise.get_global_rect().grow_individual(0, 0, -frise.size.x + 13.0, 0)])
	p.tout_effacer()
	assert_signal_emitted(p, "survol_fini", "la carte s'en va : la bulle aussi")


## La carte de la dette : le temps qui reste, l'entretien, et les façons de remonter (lues dans data/).
func test_la_carte_de_la_dette_dit_le_temps_qui_reste_et_comment_remonter() -> void:
	ville.tresor = -120
	ville.mois_de_dette = 1
	var carte := AnnoncesDuRegne.entree_en_dette(ville)
	_carte_bien_remplie(carte)
	var texte := AnnoncesDuRegne.texte_entier(carte)
	assert_string_contains(texte, "Le Roi vous laisse %d mois" % (DonneesEconomie.MOIS_DE_DETTE_AVANT_DEFAITE - 1))
	assert_string_contains(texte, "Trésor : -120 or")
	assert_string_contains(texte, "%d %% de ses frais" % roundi(DonneesBatiments.PART_DE_L_ENTRETIEN_AU_REPOS * 100.0))
	assert_eq(carte["couleur"], Affichage.ETAT_DANGER)
	var p := _proclamation()
	p.annoncer(carte)
	await wait_process_frames(3)
	assert_lt(p.zones_occupees()[0].end.y, (Vector2(1920, 1080) / Affichage.ECHELLE_INTERFACE).y * 0.75)


## L'autre défaite, la ville vidée : une alerte tant que le danger dure, et une carte au premier mois.
func test_la_ville_qui_se_vide_est_annoncee() -> void:
	ville.mois_de_ville_videe = 1
	var alertes := TableauDeBord.alertes(ville)
	var cles: Array[String] = []
	for a in alertes:
		cles.append(String(a["cle"]))
	assert_true(cles.has("ville_videe"), "le bandeau des alertes le dit")
	var carte := AnnoncesDuRegne.ville_qui_se_vide(ville)
	_carte_bien_remplie(carte)
	var texte := AnnoncesDuRegne.texte_entier(carte)
	assert_string_contains(texte, "Le Roi vous laisse %d mois" % (DonneesScenario.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE - 1))
	assert_string_contains(texte, "Moins de %d habitants" % DonneesScenario.SEUIL_DE_VILLE_VIDE)
	ville.mois_de_ville_videe = 0
	for a in TableauDeBord.alertes(ville):
		assert_ne(String(a["cle"]), "ville_videe", "plus de danger : plus d'alerte")


## Les grands nombres des cartes s'écrivent à la française (« 617 388 oboles »), pour se lire d'un coup d'œil.
func test_les_grands_nombres_des_cartes_sont_lisibles() -> void:
	ville.date = DateJeu.new(9, 1)
	ville.tresor = 617388
	var lignes := AnnoncesDuRegne.bilan_de_l_an({"tribut": 12345}, ville, 0)
	assert_string_contains(String(lignes[0]["texte"]), "Taxe du Roi payée : 12 345")
	assert_string_contains(String(lignes[0]["texte"]), "Trésor : 617 388 or")


## À l'annonce, un décret qui compte l'existant dit où en est la ville ; les autres non.
func test_l_annonce_dit_ou_en_est_la_ville() -> void:
	ville.date = DateJeu.new(3, 1)
	for decret: String in DonneesDecrets.CAPRICES:
		ville.decret = decret
		ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
		var texte := AnnoncesDuRegne.texte_entier(AnnoncesDuRegne.nouveau_decret(decret, ville))
		var genre := String(DonneesDecrets.DEFINITIONS[decret]["genre"])
		if genre == "batiments_par_habitations":
			assert_string_contains(texte, "Vous en avez 0.", decret)
		elif genre == "maisons_servies":
			assert_string_contains(texte, "Aujourd'hui :", decret)
		else:
			assert_false(texte.contains("Vous en avez") or texte.contains("Aujourd'hui :"), decret)


## Une carte qui s'efface, puis tout est effacé et de nouvelles cartes arrivent : la fin de l'ancienne animation ne doit
## pas faire apparaître une seconde carte par-dessus la nouvelle.
func test_jamais_deux_cartes_l_une_sur_l_autre() -> void:
	var p := _proclamation()
	p.annoncer(AnnoncesDuRegne.etage_bati(0))
	p.fermer() # l'animation de sortie commence
	p.tout_effacer()
	p.annoncer(AnnoncesDuRegne.etage_bati(1))
	p.annoncer(AnnoncesDuRegne.etage_bati(2))
	await wait_seconds(Proclamation.DUREE_DE_DISPARITION + 0.2)
	var cartes := 0
	for enfant in p.get_children():
		if enfant is PanelContainer and not (enfant as Node).is_queued_for_deletion():
			cartes += 1
	assert_eq(cartes, 1, "une seule carte à l'écran")
	assert_eq(p.nombre_en_attente(), 1, "la troisième attend toujours son tour")
	assert_string_contains(AnnoncesDuRegne.texte_entier(p._carte), DonneesColosse.NOMS_DES_ETAGES[1])


## Sans palier, l'onde dort : elle ne redessine rien image après image.
func test_l_onde_dort_tant_qu_aucun_palier_n_est_atteint() -> void:
	var onde := OndeDuPalier.new()
	add_child_autofree(onde)
	await wait_process_frames(3)
	assert_false(onde.is_processing(), "pas de rang : pas de travail à chaque image")
	assert_false(onde.en_cours())


## L'exemple de jugement du tutoriel : le sceau, l'étage qu'il permet, et c'est un exemple (il s'en va avec l'étape).
func test_l_exemple_de_jugement_du_tutoriel() -> void:
	var carte := AnnoncesDuRegne.exemple_de_jugement()
	_carte_bien_remplie(carte)
	assert_eq(carte["sceau"], AnnoncesDuRegne.SCEAU_TENU)
	assert_true(carte["exemple"])
	assert_string_contains(AnnoncesDuRegne.texte_entier(carte), "« %s », %s or" % [DonneesColosse.NOMS_DES_ETAGES[0], Aide._milliers(DonneesColosse.COUTS_DES_ETAGES[0])])


## Un décret tenu et un étage qui se paie sans risque : la carte du jugement le bâtit d'un clic ; sinon, « Voir ».
func test_la_carte_du_jugement_batit_l_etage_quand_c_est_sans_risque() -> void:
	ville.date = DateJeu.new(3, 1)
	ville.sceaux = 1
	ville.tresor = 100000
	var jugement := {"decret": "silence", "respecte": true, "penalite": 0}
	var carte := AnnoncesDuRegne.jugement_du_decret(jugement, ville)
	assert_eq(carte["action"], AnnoncesDuRegne.ACTION_BATIR_L_ETAGE)
	assert_eq(carte["texte_de_l_action"], "Bâtir : %s or" % Aide._milliers(DonneesColosse.COUTS_DES_ETAGES[0]))
	assert_string_contains(AnnoncesDuRegne.texte_entier(carte), "bouton ci-dessous")
	ville.tresor = DonneesColosse.COUTS_DES_ETAGES[0] - 1
	carte = AnnoncesDuRegne.jugement_du_decret(jugement, ville)
	assert_eq(carte["action"], AnnoncesDuRegne.ACTION_VOIR_LE_COLOSSE, "pas assez d'or : seulement voir")
	assert_eq(carte["texte_de_l_action"], "Voir l'îlot du Colosse")


## Un décret raté dit de combien il a été manqué (en pourcentage pour « Ville vivante » et « Grande ville »).
func test_un_decret_rate_dit_de_combien() -> void:
	ville.date = DateJeu.new(3, 12)
	ville.decret = "gardiens"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	_maison(8, 8)
	var jugement := ReglesDecrets.juger(ville, 1000)
	assert_true(jugement.has("valeur") and jugement.has("cible"), "le jugement dit l'avancée finale")
	ville.date = DateJeu.new(4, 1)
	var texte := AnnoncesDuRegne.texte_entier(AnnoncesDuRegne.jugement_du_decret(jugement, ville))
	assert_string_contains(texte, "Au jugement : %d / %d." % [jugement["valeur"], jugement["cible"]])
	assert_eq(AnnoncesDuRegne.avancee_lisible({"valeur": 45, "cible": 70}, true), "45 % sur 70 %")
	assert_true(AnnoncesDuRegne.est_en_pourcentage("ville_vivante"))
	assert_false(AnnoncesDuRegne.est_en_pourcentage("gardiens"))


## L'écran de fin trace la courbe du règne (les âmes à la fin de chaque année), avec sa légende.
func test_l_ecran_de_fin_trace_la_courbe_du_regne() -> void:
	var fin := FinDePartie.new()
	add_child_autofree(fin)
	ville.fin = DonneesScenario.FIN_VICTOIRE
	ville.date = DateJeu.new(11, 1)
	ville.ames_par_an.assign([12, 340, 820, 1600, 1450, 2300, 3100, 4200, 5100, 5994])
	fin.montrer(ville, Vector2(1920, 1080) / Affichage.ECHELLE_INTERFACE)
	var courbe := fin.find_child("CourbeDuRegne", true, false) as CourbeDuRegne
	assert_true(courbe.visible)
	assert_eq((fin.find_child("TexteDeLaCourbe", true, false) as Label).text, "Habitants, an 1 → an 10 : 12 → 5 994")
	# Le point le plus haut est en haut du dessin, le plus bas en bas.
	assert_lt(courbe.point_de(9).y, courbe.point_de(0).y)
	ville.ames_par_an.assign([40])
	fin.montrer(ville, Vector2(1920, 1080) / Affichage.ECHELLE_INTERFACE)
	assert_false(courbe.visible, "une seule année : pas de courbe")


## La ligne du décret, dans le panneau, garde le nom du décret lisible (mission 2 : un « % » ajouté à la valeur
## coupait « Grande ville » en « Grande ... » ; la condition, dessous, dit déjà « +80 % »).
func test_le_nom_du_decret_n_est_pas_coupe_dans_le_panneau() -> void:
	var panneau: PanneauObjectifs = autofree(PanneauObjectifs.new())
	add_child(panneau)
	ville.date = DateJeu.new(3, 2)
	for decret: String in DonneesDecrets.CAPRICES:
		ville.decret = decret
		ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
		panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
		await wait_process_frames(1)
		# Refonte du HUD : le nom est sur sa propre ligne, sous « Décret » (il était encore coupé à 2560 de large).
		var nom := "« %s »" % DonneesDecrets.DEFINITIONS[decret]["nom"]
		var etiquette: Label = null
		for l in panneau.find_children("*", "Label", true, false):
			if (l as Label).text == nom:
				etiquette = l
		assert_not_null(etiquette, decret)
		var largeur := etiquette.get_theme_font("font").get_string_size(nom, HORIZONTAL_ALIGNMENT_LEFT, -1, etiquette.get_theme_font_size("font_size")).x
		assert_lte(largeur, etiquette.size.x + 0.5, "« %s » tient dans sa ligne" % nom)


## Une partie reprise d'une ancienne sauvegarde (an 5) : la courbe ne commence pas à l'an 1, la légende le dit.
func test_la_legende_de_la_courbe_suit_les_vraies_annees() -> void:
	var ames: Array[int] = [800, 1200, 2000]
	assert_eq(FinDePartie.texte_de_la_courbe(ames, 10), "Habitants, an 8 → an 10 : 800 → 2 000")
	assert_eq(FinDePartie.texte_de_la_courbe([5] as Array[int], 10), "", "une seule année : rien")


## « Silence » se lit en français courant : « Ne poser ni « Bassin d'oubli » ni « Fontaine d'oubli » ».
func test_la_condition_de_silence_se_lit_bien() -> void:
	ville.decret = "silence"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	var b := DonneesBatiments.BATIMENTS
	assert_eq(String(TableauDeBord.decret_affiche(ville)["condition"]),
			"Ne poser ni « %s » ni « %s »" % [b["bassin"]["nom"], b["fontaine"]["nom"]])
