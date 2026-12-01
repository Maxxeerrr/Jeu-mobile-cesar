extends GutTest
## Nuit 3 : le HUD compact et les menus (affichage seulement, aucune règle).

const CHEMIN_D_ESSAI: String = "user://test_reglages_nuit3.cfg"


func after_each() -> void:
	if FileAccess.file_exists(CHEMIN_D_ESSAI):
		DirAccess.remove_absolute(CHEMIN_D_ESSAI)


# ─── Réglages (user://reglages.cfg) ───

func test_reglages_absents_donnent_les_valeurs_par_defaut() -> void:
	var r := Reglages.lire("user://fichier_qui_n_existe_pas.cfg")
	assert_eq(r.volume_general, Reglages.VOLUME_GENERAL_PAR_DEFAUT)
	assert_eq(r.plein_ecran, Reglages.PLEIN_ECRAN_PAR_DEFAUT)


func test_reglages_ecrits_puis_relus() -> void:
	var r := Reglages.new()
	r.volume_general = 0.3
	r.volume_effets = 0.55
	r.volume_ambiance = 0.0
	r.plein_ecran = true
	assert_eq(r.ecrire(CHEMIN_D_ESSAI), OK)
	var lu := Reglages.lire(CHEMIN_D_ESSAI)
	assert_almost_eq(lu.volume_general, 0.3, 0.001)
	assert_almost_eq(lu.volume_effets, 0.55, 0.001)
	assert_almost_eq(lu.volume_ambiance, 0.0, 0.001)
	assert_true(lu.plein_ecran)


func test_reglages_abimes_ou_hors_limites() -> void:
	var f := FileAccess.open(CHEMIN_D_ESSAI, FileAccess.WRITE)
	f.store_string("[reglages]\nvolume_general=7.5\nvolume_effets=-2\n")
	f.close()
	var lu := Reglages.lire(CHEMIN_D_ESSAI)
	assert_eq(lu.volume_general, 1.0, "ramené à 1")
	assert_eq(lu.volume_effets, 0.0, "ramené à 0")
	f = FileAccess.open(CHEMIN_D_ESSAI, FileAccess.WRITE)
	f.store_string("ceci n'est pas un fichier de réglages [[[")
	f.close()
	assert_eq(Reglages.lire(CHEMIN_D_ESSAI).volume_general, Reglages.VOLUME_GENERAL_PAR_DEFAUT, "fichier abîmé")


func test_retablir_et_decibels() -> void:
	var r := Reglages.new()
	r.volume_general = 0.1
	r.plein_ecran = true
	r.retablir()
	assert_eq(r.volume_general, Reglages.VOLUME_GENERAL_PAR_DEFAUT)
	assert_false(r.plein_ecran)
	assert_eq(Reglages.en_decibels(0.0), -80.0, "0 = silence")
	assert_almost_eq(Reglages.en_decibels(1.0), 0.0, 0.001)


func test_les_reglages_ne_sont_pas_dans_la_sauvegarde() -> void:
	assert_ne(Reglages.CHEMIN, Stockage.CHEMIN, "fichiers séparés")
	assert_true(Reglages.CHEMIN.ends_with("reglages.cfg"))


# ─── Mini-carte ───

func test_mini_carte_aller_retour() -> void:
	var monde := Vector2(1100, 600)
	var rect := Rect2(4, 4, 114, 56)
	for p in [Vector2.ZERO, monde, Vector2(300, 77), monde / 2.0]:
		var mini := MiniCarte.monde_vers_mini(p, monde, rect)
		assert_true(rect.grow(0.01).has_point(mini), "dans le cadre")
		assert_almost_eq(MiniCarte.mini_vers_monde(mini, monde, rect).distance_to(p), 0.0, 0.01)


func test_mini_carte_couleurs_par_categorie() -> void:
	var ville := AidesDeTest.ville_neuve()
	var sol := Case.new("herbe")
	var eau := Case.new(DonneesCarte.TERRAIN_EAU)
	assert_ne(MiniCarte.couleur_de_la_case(sol), MiniCarte.couleur_de_la_case(eau), "sol et fleuve se distinguent")
	var puits := Case.new("herbe")
	puits.batiment = "puits"
	var gardiens := Case.new("herbe")
	gardiens.batiment = "vigiles"
	assert_eq(MiniCarte.couleur_de_la_case(puits), Affichage.COULEUR_DE_CATEGORIE["sante"])
	assert_eq(MiniCarte.couleur_de_la_case(gardiens), Affichage.COULEUR_DE_CATEGORIE["securite"])
	assert_eq(MiniCarte.centre_de_la_ville(ville, Vector2(100, 50)), Vector2(50, 25), "ville vide : milieu de la carte")


func test_chaque_categorie_a_sa_couleur() -> void:
	for cat in DonneesBatiments.CATEGORIES:
		assert_true(Affichage.COULEUR_DE_CATEGORIE.has(cat), cat)
	var vues: Array = []
	for c in Affichage.COULEUR_DE_CATEGORIE.values():
		assert_false(vues.has(c), "deux catégories de même couleur")
		vues.append(c)


# ─── Journal ───

func _rapport_vide() -> Dictionary:
	var imprevus := {"feux_eteints": [], "batiments_brules": [], "nouveaux_feux": [], "crue": false,
			"fermes_inondees": [], "mauvaise_recolte_annoncee": false, "epidemie": [], "effondrements": []}
	return {"imprevus": imprevus, "emeute": [], "famine": false, "habitations_abandonnees": 0, "tribut": 0, "tribut_impaye": false}


func test_journal_mois_calme() -> void:
	assert_eq(Journal.messages_du_mois(_rapport_vide(), AidesDeTest.ville_neuve()).size(), 0)
	assert_eq(Journal.messages_du_mois({}, AidesDeTest.ville_neuve()).size(), 0, "pas encore de mois")


func test_journal_les_dangers_en_rouge_et_d_abord() -> void:
	var r := _rapport_vide()
	r["tribut"] = 120
	r["imprevus"]["feux_eteints"] = [Vector2i(1, 1)]
	r["emeute"] = [{"batiment": "temple", "x": 2, "y": 3}]
	var m := Journal.messages_du_mois(r, AidesDeTest.ville_neuve())
	assert_eq(m.size(), 3)
	assert_eq(m[0]["gravite"], Journal.GRAVITE_DANGER)
	assert_string_contains(m[0]["texte"], "Temple")
	assert_string_contains(m[1]["texte"], "120")
	assert_eq(m[2]["gravite"], Journal.GRAVITE_BON)


func test_journal_garde_un_nombre_limite_de_messages() -> void:
	var j := Journal.new()
	add_child_autofree(j)
	for i in Journal.MESSAGES_GARDES + 5:
		j.ajouter("message %d" % i, Journal.GRAVITE_INFO, "An 1, mois 1")
	assert_eq(j.messages.size(), Journal.MESSAGES_GARDES)
	assert_eq(j.messages[-1]["texte"], "message %d" % (Journal.MESSAGES_GARDES + 4))
	assert_true(j._pastilles.size() <= Journal.PASTILLES_MAX, "les pastilles se tassent")


# ─── Menu principal ───

func test_menu_principal_avec_et_sans_partie() -> void:
	var menu := EcranTitre.new()
	add_child_autofree(menu)
	menu.montrer(false, Vector2(853, 480))
	assert_eq(menu.boutons_visibles(), ["Jouer", "Tutoriel", "Comment jouer", "Options", "Crédits", "Quitter"] as Array[String])
	menu.montrer(true, Vector2(853, 480), "An 2, mois 3 · 40 habitants")
	assert_eq(menu.boutons_visibles(), ["Continuer", "Nouvelle partie", "Tutoriel", "Comment jouer", "Options", "Crédits", "Quitter"] as Array[String])
	assert_true(menu.a_une_partie())


func test_au_tout_premier_lancement_le_tutoriel_est_conseille() -> void:
	var menu := EcranTitre.new()
	add_child_autofree(menu)
	menu.montrer(false, Vector2(853, 480), "", true)
	assert_eq(menu.boutons_visibles(), ["Jouer", "Tutoriel (conseillé)", "Comment jouer", "Options", "Crédits", "Quitter"] as Array[String])
	menu.montrer(true, Vector2(853, 480), "An 2, mois 3 · 40 habitants", true)
	assert_true(menu.boutons_visibles().has("Tutoriel"), "avec une partie en cours, « Continuer » reste le bouton principal")


func test_le_bouton_tutoriel_previent_la_scene() -> void:
	var menu := EcranTitre.new()
	watch_signals(menu)
	menu._bouton_tutoriel.pressed.emit()
	assert_signal_emitted(menu, "tutoriel_demande")


func test_menu_principal_tient_a_l_ecran() -> void:
	var menu := EcranTitre.new()
	add_child_autofree(menu)
	menu.montrer(true, Vector2(853, 480), "An 1, mois 1 · 0 habitant")
	var ecran := Rect2(0, 0, 853, 480)
	for b in [menu._bouton_continuer, menu._bouton_nouvelle_partie, menu._bouton_quitter]:
		assert_true(ecran.encloses(Rect2((b as Control).position, (b as Control).size)), (b as Bouton).text)


# ─── Mise en page du HUD ───

func _rects_du_hud(ecran: Vector2) -> Array[Rect2]:
	var haut := BarreDuHaut.new()
	add_child_autofree(haut)
	haut.mettre_a_jour({"oboles": 18567, "ames": 1240, "offrandes": 228, "date": "An 10, mois 12",
			"sacrifice": "Taxe ce mois-ci : 128 450 or", "impot": "Normal", "avec_variations": true, "oboles_var": -1234, "ames_var": 25, "offrandes_var": -8})
	haut.placer(ecran.x)
	var bas := BarreDeConstruction.new()
	add_child_autofree(bas)
	bas.placer(ecran)
	bas._ouvrir_la_categorie("culture")
	var carte := MiniCarte.new(AidesDeTest.ville_neuve())
	add_child_autofree(carte)
	carte.placer(ecran)
	var rects: Array[Rect2] = []
	rects.append_array(haut.zones_occupees())
	rects.append_array(bas.zones_occupees())
	rects.append_array(carte.zones_occupees())
	return rects


func test_le_hud_tient_dans_l_ecran_sans_chevauchement() -> void:
	# 16:9 (853 × 480 points) et un écran un peu plus large (16:10 étiré par « expand » : plus haut).
	for ecran in [Vector2(853.33, 480), Vector2(853.33, 533)]:
		var rects := _rects_du_hud(ecran)
		var ecran_rect := Rect2(Vector2.ZERO, ecran)
		for i in rects.size():
			assert_true(ecran_rect.encloses(rects[i]), "dans l'écran : %s" % rects[i])
			for j in range(i + 1, rects.size()):
				# Le plateau entoure ses cartes : seuls les morceaux d'éléments différents comptent.
				var inter := rects[i].intersection(rects[j])
				assert_true(inter.get_area() < 1.0 or rects[i].encloses(rects[j]) or rects[j].encloses(rects[i]),
						"chevauchement %s / %s" % [rects[i], rects[j]])


func test_le_hud_occupe_au_plus_20_pourcent_de_la_hauteur() -> void:
	var ecran := Vector2(853.33, 480)
	var haut := BarreDuHaut.new()
	add_child_autofree(haut)
	haut.placer(ecran.x)
	var bas := BarreDeConstruction.new()
	add_child_autofree(bas)
	bas.placer(ecran)
	bas._ouvrir_la_categorie("sante")
	var hauteur := haut.hauteur() + bas.hauteur_occupee()
	assert_true(hauteur <= ecran.y * 0.2, "HUD : %.1f points sur %.1f" % [hauteur, ecran.y * 0.2])


func test_le_plateau_defile_quand_tout_ne_tient_pas() -> void:
	var bas := BarreDeConstruction.new()
	add_child_autofree(bas)
	bas.placer(Vector2(853.33, 480))
	bas._ouvrir_la_categorie("culture")
	var visibles := 0
	for id in DonneesBatiments.batiments_de_la_categorie("culture"):
		if (bas._boutons_batiment[id] as Bouton).visible:
			visibles += 1
	assert_true(visibles >= 4, "au moins 4 cartes visibles")
	if visibles < DonneesBatiments.batiments_de_la_categorie("culture").size():
		assert_true(bas._fleche_droite.visible, "une flèche pour voir la suite")
		bas._defiler(1)
		assert_true(bas._fleche_gauche.est_disponible(), "on peut revenir")


func test_les_prix_trop_chers_passent_en_rouge() -> void:
	var bas := BarreDeConstruction.new()
	add_child_autofree(bas)
	bas.marquer_les_prix(100)
	assert_eq((bas._couts["puits"] as Label).get_theme_color("font_color"), Affichage.HUD_OR, "60 ≤ 100")
	assert_eq((bas._couts["temple"] as Label).get_theme_color("font_color"), Affichage.ETAT_DANGER, "300 > 100")


func test_le_bouton_a_cinq_etats() -> void:
	var b := Bouton.new("Essai")
	add_child_autofree(b)
	for etat in ["normal", "hover", "pressed", "disabled", "focus"]:
		assert_true(b.get_theme_stylebox(etat) is StyleBoxGravure, etat)
	var normal := b.get_theme_stylebox("normal") as StyleBoxGravure
	b.marquer_choisi(true)
	var actif := b.get_theme_stylebox("normal") as StyleBoxGravure
	assert_eq(actif.bord, Affichage.HUD_ACTIF, "actif : bord turquoise")
	assert_ne(normal.bord, actif.bord)
	b.rendre_disponible(false)
	assert_false(b.est_disponible())
	assert_eq(b.get_theme_stylebox("hover"), b.get_theme_stylebox("disabled"), "éteint : ne réagit plus au survol")


## 2026-11-18 : le panneau est passé de 12 % à 18 % de la largeur (à 12 %, chaque ligne se coupait en
## deux ou trois et le panneau sortait de l'écran : retour du test de Max). Il ne descend jamais sous
## la barre du bas : son contenu défile.
func test_le_panneau_lateral_ne_depasse_pas_18_pourcent_ni_le_bas() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.date = DateJeu.new(2, 10)
	var panneau := PanneauObjectifs.new()
	add_child_autofree(panneau)
	panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
	panneau.placer(Vector2(853.33, 480), 29, 380)
	assert_true(panneau.size.x <= 853.33 * 0.18 + 0.01, "largeur %.1f" % panneau.size.x)
	assert_true(Rect2(0, 0, 853.33, 480).encloses(panneau.get_rect()), "dans l'écran")
	assert_true(panneau.get_rect().end.y <= 380.0 + 0.01, "au-dessus de la barre du bas : %.1f" % panneau.get_rect().end.y)
	panneau.placer(Vector2(853.33, 480), 29, 120)
	assert_true(panneau.get_rect().end.y <= 120.0 + 0.01, "petit écran : le contenu défile")


# ─── Décor et lumière (R2) ───

func test_le_decor_est_deterministe_et_jamais_sur_un_batiment() -> void:
	var ville := AidesDeTest.ville_neuve()
	ville.tresor = 100000
	for x in range(10, 20):
		ReglesVille.construire(ville, "route", x, 15)
		ReglesVille.construire(ville, "parcelle", x, 14)
	ReglesVille.construire(ville, "puits", 12, 16)
	ReglesVille.construire(ville, "temple", 16, 17)
	var a := DecorDeLaVille.calculer(ville.carte)
	var b := DecorDeLaVille.calculer(ville.carte)
	assert_eq(a.size(), b.size(), "même ville, même décor")
	assert_gt(a.size(), 0, "il y a du décor")
	for p in a:
		var c := ReglesCarte.lire_case(ville.carte, p.x, p.y)
		if c.batiment == DonneesBatiments.BATIMENT_ROUTE:
			# Étape 1 (D6) : seule exception, la lampe d'un chemin habité (voir test_lampes_des_chemins.gd).
			assert_eq(a[p]["nom"], DecorDeLaVille.LAMPE_DE_CHEMIN)
			continue
		assert_eq(c.batiment, Case.AUCUN_BATIMENT, "jamais sur un bâtiment")
		assert_eq(c.terrain, "herbe")
		assert_true(DecorDeLaVille.ELEMENTS.has(a[p]["nom"]))
		assert_eq(a[p]["nom"], b[p]["nom"])


func test_loin_de_la_ville_le_decor_est_clairseme() -> void:
	var ville := AidesDeTest.ville_neuve()
	var decor := DecorDeLaVille.calculer(ville.carte)
	assert_gt(decor.size(), 0, "l'île vit avant la première construction")
	assert_lt(decor.size(), ville.carte.cases.size() / 8, "mais reste clairsemée (moins d'une case sur huit)")
	for p in decor:
		var nom: String = decor[p]["nom"]
		var d_un_lieu := not DecorDeLaVille.lieu_du_bloc(p.x, p.y).is_empty()
		assert_true(DecorDeLaVille.SAUVAGE_DES_BERGES.has(nom) or DecorDeLaVille.SAUVAGE_DE_LA_LANDE.has(nom) or d_un_lieu, nom)


func test_la_lande_a_des_lieux_reconnaissables() -> void:
	var ville := AidesDeTest.ville_neuve()
	var decor := DecorDeLaVille.calculer(ville.carte)
	var coeurs := 0
	var genres := {}
	for p: Vector2i in decor:
		var trouve := DecorDeLaVille.lieu_du_bloc(p.x, p.y)
		if trouve.is_empty() or trouve["coeur"] != p:
			continue
		coeurs += 1
		genres[trouve["lieu"]["nom"]] = true
		assert_eq(decor[p]["nom"], trouve["lieu"]["coeur"], "le cœur du lieu porte son décor")
		assert_true(DecorDeLaVille.ELEMENTS.has(decor[p]["nom"]))
	assert_gt(coeurs, 8, "plusieurs lieux sur la grande carte")
	assert_eq(genres.size(), DecorDeLaVille.LIEUX.size(), "les trois genres de lieu existent")
	for lieu in DecorDeLaVille.LIEUX:
		for nom: String in lieu["autour"]:
			assert_true(DecorDeLaVille.ELEMENTS.has(nom), nom)


func test_au_moins_un_decor_pour_trois_batiments() -> void:
	var ville := AidesDeTest.ville_neuve()
	ville.tresor = 100000
	for x in range(8, 24, 4):
		for y in range(8, 24, 4):
			ReglesVille.construire(ville, "puits", x, y)
	var batiments := 0
	for c in ville.carte.cases:
		if c.batiment != Case.AUCUN_BATIMENT:
			batiments += 1
	var decor := DecorDeLaVille.calculer(ville.carte)
	assert_true(decor.size() * 3 >= batiments, "%d décors pour %d bâtiments" % [decor.size(), batiments])


func test_chaque_element_de_decor_a_son_image() -> void:
	for nom in DecorDeLaVille.ELEMENTS:
		assert_not_null(DecorDeLaVille.image(nom), nom)
	for cat in DecorDeLaVille.CHOIX_PAR_CATEGORIE:
		for nom in DecorDeLaVille.CHOIX_PAR_CATEGORIE[cat]:
			assert_true(DecorDeLaVille.ELEMENTS.has(nom), "%s : %s" % [cat, nom])


func test_l_etalonnage_glisse_et_change_de_teinte_selon_la_saison() -> void:
	var turquoise: Color = LumiereDuRoyaume.etalonnage(2.0)["ombres"]
	var braises: Color = LumiereDuRoyaume.etalonnage(8.0)["ombres"]
	assert_gt(turquoise.g, turquoise.r, "nuit turquoise : plus de vert-bleu")
	assert_gt(braises.r, braises.b, "braises : plus de rouge")
	var fin: Color = LumiereDuRoyaume.etalonnage(12.999)["ombres"]
	var debut: Color = LumiereDuRoyaume.etalonnage(1.0)["ombres"]
	assert_almost_eq(fin.r, debut.r, 0.01, "pas de saut d'une année à l'autre")


# ─── Vie et retours (R3) ───

func test_seuls_vivres_culture_et_bains_fument() -> void:
	var ville := AidesDeTest.ville_neuve()
	ville.tresor = 100000
	ville.main_d_oeuvre_ignoree = true
	for b in [["temple", 10, 10], ["puits", 12, 10], ["ferme", 14, 10], ["thermes", 16, 10], ["vigiles", 18, 10]]:
		ReglesVille.construire(ville, b[0], b[1], b[2])
	var sortes: Array[String] = []
	for s in Fumees.sources_de(ville):
		sortes.append(String(s["sorte"]))
	assert_true(sortes.has("culture"), "le sanctuaire fume (encens)")
	assert_true(sortes.has("vivres"), "le potager fume")
	assert_true(sortes.has("sante"), "les bains fument (vapeur)")
	assert_eq(sortes.size(), 3, "ni le puits ni les pompiers")


func test_les_chiffres_flottants_s_effacent() -> void:
	var c := ChiffresFlottants.new()
	add_child_autofree(c)
	c.ajouter("−150", Affichage.HUD_OR, Vector2(10, 10))
	assert_eq(c.nombre(), 1)
	await wait_seconds(ChiffresFlottants.DUREE + 0.3)
	assert_eq(c.nombre(), 0, "effacé après sa durée")


func test_un_vol_de_chauves_souris_passe_puis_s_en_va() -> void:
	var v := ChauvesSouris.new(Vector2(1000, 600))
	add_child_autofree(v)
	assert_false(v.en_vol())
	v.lancer_maintenant()
	assert_true(v.en_vol())
	# Le vol suit l'horloge du décor (arrêtée en pause) : ici, c'est le test qui la fait avancer.
	var fige_avant := HorlogeDuDecor.fige
	HorlogeDuDecor.fige = false
	HorlogeDuDecor.avancer(ChauvesSouris.DUREE + 0.3)
	HorlogeDuDecor.fige = fige_avant
	await wait_frames(2)
	assert_false(v.en_vol(), "le vol a traversé et s'en est allé")


func test_un_vol_de_chauves_souris_s_arrete_en_pause() -> void:
	var v := ChauvesSouris.new(Vector2(1000, 600))
	add_child_autofree(v)
	v.lancer_maintenant()
	var fige_avant := HorlogeDuDecor.fige
	HorlogeDuDecor.fige = true
	HorlogeDuDecor.avancer(ChauvesSouris.DUREE + 0.3)
	HorlogeDuDecor.fige = fige_avant
	await wait_frames(2)
	assert_true(v.en_vol(), "en pause, le vol reste suspendu dans le ciel")


## 2026-11-18 : le mécontentement est toujours visible dans la barre du haut (Max ne le voyait plus).
func test_la_jauge_de_mecontentement_est_dans_la_barre_du_haut() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.mecontentement = 85
	var haut := BarreDuHaut.new()
	add_child_autofree(haut)
	haut.placer(853.33)
	haut.mettre_a_jour(TableauDeBord.barre_du_haut(ville, {}, {}))
	await wait_frames(2)
	assert_true(haut._mecontentement.visible, "la jauge a sa place")
	assert_eq(haut._mecontentement.chiffre.text, "85")
	assert_eq(haut._mecontentement.couleur_de_l_etat(), Affichage.ETAT_DANGER, "au-delà du seuil du refus de l'impôt : rouge")
	assert_eq(haut._mecontentement.nom.get_line_count(), 1, "« Colère » sur une ligne")
	assert_true(haut._mecontentement.details.contains("85 / 100"), "la bulle donne le chiffre")
	assert_true(haut.zones_occupees().has(haut._mecontentement.get_global_rect()), "elle arrête la souris")


func test_les_alertes_previennent_de_la_disette_avant_les_abandons() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.mois_de_famine = 1
	var a := TableauDeBord.alertes(ville)
	assert_eq(a.size(), 1)
	assert_eq(a[0]["cle"], "disette")
	assert_eq(a[0]["gravite"], TableauDeBord.ALERTE_ATTENTION)
	assert_true(String(a[0]["texte"]).contains("dans 3 mois"), a[0]["texte"])
	ville.mois_de_famine = DonneesEconomie.MOIS_DE_FAMINE_TOLERES
	assert_true(String(TableauDeBord.alertes(ville)[0]["texte"]).contains("le mois prochain"))
	ville.mois_de_famine = DonneesEconomie.MOIS_DE_FAMINE_TOLERES + 1
	assert_eq(TableauDeBord.alertes(ville)[0]["gravite"], TableauDeBord.ALERTE_DANGER)


func test_les_alertes_montrent_les_quartiers_exposes_a_la_contagion() -> void:
	var ville := AidesDeTest.ville_d_essai()
	for y in 3:
		for x in 3:
			ReglesVille.construire(ville, "parcelle", x, y)
			ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = "tente"
	var a := TableauDeBord.alertes(ville)
	# Nuit 5 : ces habitations n'ont pas d'eau non plus : une seconde alerte, après celle de la maladie.
	assert_eq(a.size(), 2)
	assert_eq(a[0]["cle"], "contagion")
	assert_eq(a[1]["cle"], "sans_eau")
	assert_eq((a[1]["cases"] as Array).size(), 9, "les habitations sans eau sont montrées sur la carte")
	assert_eq((a[0]["cases"] as Array).size(), 9, "un clic montre ces habitations")
	assert_true(String(a[0]["details"]).contains(String(DonneesBatiments.BATIMENTS["thermes"]["nom"])), "dit quoi bâtir")


func test_les_dangers_passent_avant_les_avertissements_et_le_bandeau_en_montre_deux_et_plus() -> void:
	var ville := AidesDeTest.ville_d_essai()
	for y in 3:
		for x in 3:
			ReglesVille.construire(ville, "parcelle", x, y)
			ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = "tente"
	ville.mois_de_famine = 1
	ville.mois_de_dette = 2
	ville.mecontentement = 90
	ReglesCarte.lire_case(ville.carte, 0, 0).en_feu = true
	var a := TableauDeBord.alertes(ville)
	assert_eq(a.size(), 6, "dont les habitations sans eau (nuit 5)")
	assert_eq(a[0]["gravite"], TableauDeBord.ALERTE_DANGER)
	assert_eq(a[a.size() - 1]["gravite"], TableauDeBord.ALERTE_ATTENTION)
	var bandeau := BandeauDesAlertes.new()
	add_child_autofree(bandeau)
	bandeau.placer(Vector2(853.33, 480), 29)
	bandeau.mettre_a_jour(a)
	await wait_frames(2)
	# 2026-12-01 : 2 alertes, puis le bouton « +4 autres alertes : tout voir ».
	assert_eq(bandeau.nombre(), BandeauDesAlertes.ALERTES_MAX + 1)
	assert_not_null(bandeau.find_child("ToutesLesAlertes", true, false))
	for r in bandeau.zones_occupees():
		assert_true(Rect2(0, 29, 853.33, 200).encloses(r), "sous la barre du haut : %s" % r)
		assert_true(r.size.x <= BandeauDesAlertes.LARGEUR_MAX + 0.01)


func test_le_journal_nomme_le_batiment_maudit_par_le_passeur() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ReglesVille.construire(ville, "marche", 3, 3)
	var maudits: Array[Vector2i] = [Vector2i(3, 3)]
	var imprevus := {"feux_eteints": [], "batiments_brules": [], "nouveaux_feux": [], "crue": true,
			"fermes_inondees": maudits, "mauvaise_recolte_annoncee": false, "epidemie": [], "effondrements": []}
	var messages := Journal.messages_du_mois({"imprevus": imprevus, "emeute": [], "famine": false, "habitations_abandonnees": 0,
			"tribut": 0, "tribut_impaye": false}, ville)
	assert_eq(messages.size(), 1)
	assert_true(String(messages[0]["texte"]).contains("Marché"), messages[0]["texte"])
	assert_true(String(messages[0]["texte"]).contains("%d mois" % DonneesImprevus.MOIS_D_INONDATION))


func test_les_montees_de_rang_ne_font_pas_de_pastille() -> void:
	var j := Journal.new()
	add_child_autofree(j)
	j.ajouter("3 habitations montent en rang.", Journal.GRAVITE_BON, "An 1, mois 2", false)
	assert_eq(j._pastilles.size(), 0)
	assert_eq(j.messages.size(), 1, "mais il est dans la liste")


func test_le_curseur_change_de_lueur_selon_l_outil() -> void:
	var normal := Curseur.fabriquer_l_image()
	var demolir := Curseur.fabriquer_l_image(Curseur.LUEUR_DEMOLIR)
	# Un pixel de la lueur (hors de la flèche) : turquoise d'un côté, braise de l'autre.
	var p := Vector2i(1, 6)
	assert_gt(normal.get_pixelv(p).g, normal.get_pixelv(p).r)
	assert_gt(demolir.get_pixelv(p).r, demolir.get_pixelv(p).g)


func test_jardins_devant_les_maisons_modestes_seulement() -> void:
	var ville := AidesDeTest.ville_neuve()
	ville.tresor = 100000
	var avec_jardin := 0
	for x in range(8, 24):
		ReglesVille.construire(ville, "route", x, 10)
		ReglesVille.construire(ville, "parcelle", x, 11)
	for x in range(8, 24):
		var c := ReglesCarte.lire_case(ville.carte, x, 11)
		if c.maison == null:
			continue
		c.maison.niveau = "tente"
		if not DecorDeLaVille.jardin_devant(c, Vector2i(x, 11)).is_empty():
			avec_jardin += 1
		c.maison.niveau = "palais"
		assert_true(DecorDeLaVille.jardin_devant(c, Vector2i(x, 11)).is_empty(), "un palais occupe sa case")
	assert_gt(avec_jardin, 3, "environ une maison modeste sur deux")
	assert_lt(avec_jardin, 14)


func test_vue_des_besoins_choisit_la_couleur_du_diagnostic() -> void:
	var base := {"va_redescendre": false, "bloquee_par": "", "niveau_suivant": "maison", "prete_pour_monter": false}
	assert_eq(VueDesBesoins.etat(base), VueDesBesoins.MANQUE)
	var prete := base.duplicate()
	prete["prete_pour_monter"] = true
	assert_eq(VueDesBesoins.etat(prete), VueDesBesoins.MONTE)
	var max := base.duplicate()
	max["niveau_suivant"] = ""
	assert_eq(VueDesBesoins.etat(max), VueDesBesoins.AU_PLUS_HAUT)
	var bloquee := prete.duplicate()
	bloquee["bloquee_par"] = "arene"
	assert_eq(VueDesBesoins.etat(bloquee), VueDesBesoins.EN_DANGER, "la nuisance passe avant tout")
	assert_eq(VueDesBesoins.couleur(VueDesBesoins.MANQUE), Affichage.ETAT_ATTENTION)


func test_vue_des_besoins_lit_toutes_les_maisons() -> void:
	var ville := AidesDeTest.ville_neuve()
	ville.tresor = 100000
	for x in range(10, 15):
		ReglesVille.construire(ville, "route", x, 10)
		ReglesVille.construire(ville, "parcelle", x, 11)
	ReglesVille.construire(ville, "puits", 9, 10)
	var maisons := 0
	for c in ville.carte.cases:
		if c.maison != null:
			maisons += 1
	assert_eq(VueDesBesoins.etats(ville).size(), maisons)


# ─── Relecture de la nuit 3 ───

func test_une_fenetre_rouverte_pendant_son_fondu_est_ouverte() -> void:
	var f := Fenetre.new("Essai")
	add_child_autofree(f)
	f.ouvrir(Vector2(853, 480))
	f.fermer()
	assert_false(f.est_ouverte(), "fermée pour le jeu dès le début du fondu")
	f.ouvrir(Vector2(853, 480))
	assert_true(f.est_ouverte(), "rouverte aussitôt : ouverte")


func test_espace_ne_valide_jamais_un_bouton() -> void:
	Raccourcis.installer()
	var espace := InputEventKey.new()
	espace.keycode = KEY_SPACE
	espace.physical_keycode = KEY_SPACE
	espace.pressed = true
	assert_false(espace.is_action_pressed("ui_accept"), "Espace met en pause, n'efface pas une partie")


func test_la_mini_carte_colore_chaque_case_a_sa_place() -> void:
	var ville := AidesDeTest.ville_neuve()
	ville.tresor = 100000
	ReglesVille.construire(ville, "temple", 16, 16)
	var carte := MiniCarte.new(ville)
	add_child_autofree(carte)
	var commandes := CommandesDeCamera.new(Node2D.new(), Affichage.taille_du_monde(32, 32).x, Affichage.taille_du_monde(32, 32).y)
	carte.brancher(commandes)
	carte.rafraichir()
	var monde := commandes.taille_du_monde()
	var p := Affichage.centre_sol(16, 16) / monde * Vector2(MiniCarte.RESOLUTION)
	assert_eq(carte._image.get_pixel(int(p.x), int(p.y)), Affichage.COULEUR_DE_CATEGORIE["culture"])
	assert_eq(carte._image.get_pixel(0, 0).a, 0.0, "le coin est hors de la carte")


func test_la_zone_d_un_service_pose_s_allume_puis_s_efface() -> void:
	var ville := AidesDeTest.ville_neuve()
	var dessin := DessinDeLaCarte.new(ville)
	add_child_autofree(dessin)
	dessin.montrer_la_zone_posee(Vector2i(10, 10), "puits")
	dessin.montrer_la_zone_posee(Vector2i(12, 10), "route")
	assert_eq(dessin._zones_recentes.size(), 1, "seul un service (avec un rayon) a une zone")
	await wait_seconds(DessinDeLaCarte.DUREE_DE_LA_ZONE_RECENTE + 0.3)
	assert_eq(dessin._zones_recentes.size(), 0, "effacée après sa durée")


func test_le_journal_accorde_ses_pluriels() -> void:
	assert_eq(Journal.accorde(1, "feu", "feux"), "1 feu")
	assert_eq(Journal.accorde(3, "feu", "feux"), "3 feux")
	var r := _rapport_vide()
	r["imprevus"]["feux_eteints"] = [Vector2i(1, 1)]
	var m := Journal.messages_du_mois(r, AidesDeTest.ville_neuve())
	assert_eq(m[0]["texte"], "Les pompiers ont éteint 1 feu.")
	for message in m:
		assert_false(String(message["texte"]).contains("(s)"), "plus de « (s) »")


func test_le_compte_a_rebours_pulse_le_mois_du_sacrifice() -> void:
	var haut := BarreDuHaut.new()
	add_child_autofree(haut)
	var d := {"oboles": 10, "ames": 5, "offrandes": 0, "date": "An 2, mois 12", "sacrifice": "Taxe du Roi : 90, ce mois-ci",
			"impot": "Normal", "sacrifice_proche": true, "sacrifice_ce_mois": true}
	haut.mettre_a_jour(d)
	assert_true(haut.is_processing(), "il pulse ce mois-là")
	d["sacrifice_ce_mois"] = false
	haut.mettre_a_jour(d)
	assert_false(haut.is_processing(), "il se calme ensuite")
	assert_eq(haut._texte_sacrifice.modulate, Color.WHITE)


func test_le_menu_principal_se_parcourt_au_clavier() -> void:
	var menu := EcranTitre.new()
	add_child_autofree(menu)
	menu.montrer(true, Vector2(853, 480), "An 1, mois 1 · 0 habitant")
	await wait_frames(2)
	assert_eq(get_viewport().gui_get_focus_owner(), menu._bouton_continuer, "Continuer a le focus d'emblée")
	for b in [menu._bouton_continuer, menu._bouton_nouvelle_partie, menu._bouton_options, menu._bouton_quitter]:
		assert_eq((b as Bouton).focus_mode, Control.FOCUS_ALL, (b as Bouton).text)
	var suivant := menu._bouton_continuer.find_valid_focus_neighbor(SIDE_BOTTOM)
	assert_not_null(suivant, "la flèche du bas mène au bouton suivant")
	var entree := InputEventKey.new()
	entree.keycode = KEY_ENTER
	entree.pressed = true
	assert_true(entree.is_action_pressed("ui_accept"), "Entrée valide")


func test_sur_la_mini_carte_les_maisons_riches_sont_plus_vives() -> void:
	var pauvre := Case.new("herbe")
	pauvre.batiment = "parcelle"
	pauvre.maison = EtatMaison.new()
	pauvre.maison.niveau = "tente"
	var riche := Case.new("herbe")
	riche.batiment = "parcelle"
	riche.maison = EtatMaison.new()
	riche.maison.niveau = "palais"
	assert_gt(MiniCarte.couleur_de_la_case(riche).get_luminance(), MiniCarte.couleur_de_la_case(pauvre).get_luminance())


func test_chaque_batiment_debout_a_une_couleur_de_lampe() -> void:
	for id in DonneesBatiments.BATIMENTS:
		if id in Affichage.POSES_A_PLAT:
			continue  # posés à plat (chemin, terrain) : pas de lampe
		var c := Case.new("herbe")
		c.batiment = id
		var categorie := DecorDeLaVille.categorie_de_la_case(c)
		assert_true(Affichage.COULEUR_DE_CATEGORIE.has(categorie), "%s → %s" % [id, categorie])


func test_le_panneau_des_objectifs_propose_la_declaration_pendant_l_avertissement() -> void:
	var ville := AidesDeTest.ville_d_essai()
	var panneau: PanneauObjectifs = autofree(PanneauObjectifs.new())
	ville.date = DateJeu.new(2, 8)
	panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
	assert_null(panneau.find_child("Declaration", true, false), "pas de bouton avant l'avertissement")

	ville.date = DateJeu.new(2, 10)
	ReglesDepenses.changer_la_declaration(ville, "arrangee")
	var d := TableauDeBord.objectifs(ville)
	panneau.mettre_a_jour(d)
	var bouton := panneau.find_child("Declaration", true, false) as Bouton
	assert_not_null(bouton, "le bouton de déclaration")
	assert_eq(bouton.text, "Un peu fausse")
	assert_eq(d["declaration_controle"], 25)
	watch_signals(panneau)
	bouton.pressed.emit()
	assert_signal_emitted(panneau, "declaration_suivante_demandee")


func test_le_journal_annonce_le_controle_et_l_amende() -> void:
	var rapport := _rapport_vide()
	rapport["tribut"] = 75
	rapport["controle"] = true
	rapport["amende"] = 42
	rapport["declaration"] = "arrangee"
	var textes: Array = Journal.messages_du_mois(rapport, AidesDeTest.ville_d_essai()).map(func(m: Dictionary) -> String: return m["texte"])
	assert_true(textes.any(func(t: String) -> bool: return t.contains("amende de 42 or")), str(textes))


func test_la_vue_des_besoins_montre_sa_legende() -> void:
	var mini: MiniCarte = autofree(MiniCarte.new(AidesDeTest.ville_d_essai()))
	assert_false(mini.legende_visible(), "cachée au départ")
	mini.marquer_la_vue(true)
	assert_true(mini.legende_visible())
	var legende := mini.find_child("LegendeDesBesoins", true, false)
	# Une ligne par état, plus le titre « Voir un service » (session « jouable »).
	assert_eq(legende.find_children("", "Label", true, false).size(), VueDesBesoins.LIGNES_DE_LA_LEGENDE.size() + 1)
	mini.marquer_la_vue(false)
	assert_false(mini.legende_visible())


func test_la_fiche_marque_les_besoins_par_des_images() -> void:
	assert_true(ResourceLoader.exists(FicheDInformation.IMAGE_OUI))
	assert_true(ResourceLoader.exists(FicheDInformation.IMAGE_NON))


func test_le_journal_fait_le_bilan_de_l_annee() -> void:
	var bon := Journal.bilan_de_l_an(3, 1200, 800, 950)
	assert_true(String(bon["texte"]).contains("Bilan de l'an 3"), bon["texte"])
	assert_true(String(bon["texte"]).contains("+400 habitants"), bon["texte"])
	assert_true(String(bon["texte"]).contains("950 or"), bon["texte"])
	assert_eq(bon["gravite"], Journal.GRAVITE_INFO)
	var mauvais := Journal.bilan_de_l_an(4, 700, 1200, -50)
	assert_true(String(mauvais["texte"]).contains("−500 habitants"), mauvais["texte"])
	assert_eq(mauvais["gravite"], Journal.GRAVITE_ATTENTION)


func test_une_defaite_donne_un_conseil_pas_une_victoire() -> void:
	var ville := AidesDeTest.ville_d_essai()
	assert_eq(FinDePartie.texte_du_conseil(ville), "", "partie en cours")
	ville.fin = DonneesScenario.FIN_VICTOIRE
	assert_eq(FinDePartie.texte_du_conseil(ville), "")
	ville.fin = DonneesScenario.FIN_DEFAITE
	for raison: String in [DonneesScenario.RAISON_DETTE, DonneesScenario.RAISON_VILLE_VIDEE]:
		ville.raison_de_la_fin = raison
		var conseil := FinDePartie.texte_du_conseil(ville)
		assert_true(conseil.begins_with("Conseil :"), raison)
		assert_false(conseil.contains("%"), "un « %% » est resté dans : " + conseil)
	# Fin du règne (17.1) : l'écran donne le score.
	ville.fin = DonneesScenario.FIN_VICTOIRE
	assert_true(FinDePartie.texte_de_la_raison(ville).contains("score"))
	assert_true(FinDePartie.texte_des_chiffres(ville).begins_with("Score : "))


func test_le_journal_rappelle_la_declaration_au_premier_mois_d_avertissement() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.date = DateJeu.new(2, 8)
	assert_true(Journal.rappel_de_la_declaration(ville).is_empty(), "trop tôt")
	ville.date = DateJeu.new(2, 9)
	assert_true(String(Journal.rappel_de_la_declaration(ville)["texte"]).contains("déclaration"))
	ville.date = DateJeu.new(2, 10)
	assert_true(Journal.rappel_de_la_declaration(ville).is_empty(), "une seule fois par an")
	ville.date = DateJeu.new(1, 9)
	assert_true(Journal.rappel_de_la_declaration(ville).is_empty(), "l'an 1 est exempté")


func test_la_fiche_nomme_ce_qui_manque_a_une_habitation_qui_va_redescendre() -> void:
	var ville := AidesDeTest.ville_d_essai()
	var c := AidesDeTest.CENTRE_ESSAI
	ReglesVille.construire(ville, "parcelle", c, c)
	ReglesCarte.lire_case(ville.carte, c, c).maison.niveau = "maison"
	# Ni chemin, ni oubli, ni offrandes : tout ce que la tombe-maison exige manque.
	assert_eq(FicheDInformation.ce_qui_manque_au_niveau_actuel(ville, c, c, "maison"), ["chemin", "eau", "nourriture"])
	ReglesVille.construire(ville, "route", c + 1, c)
	ReglesVille.construire(ville, "puits", c, c + 1)
	assert_eq(FicheDInformation.ce_qui_manque_au_niveau_actuel(ville, c, c, "maison"), ["nourriture"])


# ─── le but du jeu, le décret et le Colosse à l'écran (REGLES.md, 15 et 17) ───

func test_l_aide_explique_le_but_du_jeu() -> void:
	var texte := Aide.texte_du_but_du_jeu()
	assert_true(texte.contains("10 ANS"))
	assert_true(texte.contains("Capitale des morts (20 000 habitants)"))
	assert_true(texte.contains("6. Couronne, %s or" % Aide._milliers(DonneesColosse.COUTS_DES_ETAGES[5])))
	assert_true(Aide.texte_de_l_aide().begins_with("LE BUT DU JEU"))
	assert_eq(Aide.chapitres()[0]["titre"], "Le but du jeu", "le premier chapitre ouvert")


func test_la_carte_du_decret_dit_la_condition_et_l_avancee() -> void:
	var ville := AidesDeTest.ville_d_essai()
	assert_eq(TableauDeBord.decret_affiche(ville), {}, "pas de ordre l'an 1")
	ville.decret = "gardiens"
	var carte := TableauDeBord.decret_affiche(ville)
	assert_eq(carte["nom"], "Assez de pompiers")
	assert_true(String(carte["condition"]).begins_with("Avoir 3 "))
	assert_eq([carte["valeur"], carte["cible"], carte["rempli"]], [0, 3, false])


func test_le_panneau_propose_l_etage_du_colosse_quand_un_sceau_attend() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.sceaux = 1
	ville.tresor = DonneesColosse.COUTS_DES_ETAGES[0] - 100
	var d := TableauDeBord.objectifs(ville)
	assert_true(d["colosse_en_attente"])
	assert_false(d["colosse_possible"], "pas assez d'or")
	assert_eq(d["colosse_cout"], DonneesColosse.COUTS_DES_ETAGES[0])
	var panneau := PanneauObjectifs.new()
	add_child_autofree(panneau)
	panneau.mettre_a_jour(d)
	var bouton := panneau.find_child("EtageDuColosse", true, false) as Button
	assert_not_null(bouton)
	assert_true(bouton.disabled)


func test_le_meilleur_score_est_garde_a_part() -> void:
	var chemin := "user://meilleur_score_essai"
	if FileAccess.file_exists(chemin):
		DirAccess.remove_absolute(chemin)
	assert_eq(Stockage.meilleur_score(chemin), 0)
	assert_eq(Stockage.retenir_le_score(12000, chemin), 0)
	assert_eq(Stockage.retenir_le_score(9000, chemin), 12000, "un score plus bas ne remplace pas le record")
	assert_eq(Stockage.meilleur_score(chemin), 12000)
	assert_eq(FinDePartie.texte_du_record(15000, 12000), "\nNouveau record ! (ancien : 12000)")
	assert_eq(FinDePartie.texte_du_record(9000, 12000), "\nMeilleur score : 12000")
	assert_eq(FinDePartie.texte_du_record(9000, -1), "")
	DirAccess.remove_absolute(chemin)


func test_le_journal_explique_un_batiment_a_l_arret() -> void:
	var ville := AidesDeTest.ville_d_essai()
	assert_eq(Journal.message_des_batiments_a_l_arret(ville), {})
	assert_true(ReglesVille.construire(ville, "theatre", 3, 3).ok)
	ReglesCarte.lire_case(ville.carte, 3, 3).travailleurs_manquants = 6
	var message := Journal.message_des_batiments_a_l_arret(ville)
	assert_true(String(message["texte"]).contains("à l'arrêt : il manque 6 travailleurs"))
	assert_true(String(message["texte"]).contains("mettez en pause"))


func test_le_bilan_des_parties_ajoute_une_ligne_par_partie() -> void:
	var chemin := "user://bilan_essai.txt"
	if FileAccess.file_exists(chemin):
		DirAccess.remove_absolute(chemin)
	var ville := AidesDeTest.ville_d_essai()
	ville.fin = DonneesScenario.FIN_VICTOIRE
	ville.raison_de_la_fin = DonneesScenario.RAISON_FIN_DU_REGNE
	var ligne := Stockage.ligne_du_bilan(ville, 42)
	assert_true(ligne.contains("score 0"))
	assert_true(ligne.contains("42 min de jeu"))
	Stockage.ajouter_au_bilan(ligne, chemin)
	Stockage.ajouter_au_bilan(ligne, chemin)
	var texte := FileAccess.get_file_as_string(chemin)
	assert_eq(texte.count("\n"), 2)
	DirAccess.remove_absolute(chemin)


func test_le_panneau_previent_si_l_etage_empeche_de_payer_le_sacrifice() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.date = DateJeu.new(3, 6)
	assert_true(ReglesVille.construire(ville, "parcelle", 5, 5).ok)
	ReglesCarte.lire_case(ville.carte, 5, 5).maison.niveau = "palais"
	ville.sceaux = 1
	ville.tresor = DonneesColosse.COUTS_DES_ETAGES[0] + 20
	assert_true(TableauDeBord.objectifs(ville)["colosse_risque"], "il resterait 20 or pour une taxe de 180")
	ville.tresor = DonneesColosse.COUTS_DES_ETAGES[0] + 5000
	assert_false(TableauDeBord.objectifs(ville)["colosse_risque"])


func test_la_barre_grise_les_batiments_sous_cadenas() -> void:
	var ville := ReglesVille.creer_ville()
	var barre := BarreDeConstruction.new()
	add_child_autofree(barre)
	barre.rafraichir_les_cadenas(ville)
	# La carte dit de quoi dépend l'ouverture (2026-11-22) : « 1re habitation », « Grande maison »… et porte un cadenas.
	assert_true((barre._cadenas["puits"] as CadenasDessine).visible, "un bâtiment fermé montre son cadenas")
	assert_false((barre._cadenas["route"] as CadenasDessine).visible, "un bâtiment ouvert n'en a pas")
	assert_eq((barre._couts["puits"] as Label).text, "1re habitation")
	assert_eq((barre._couts["ecole"] as Label).text, "Grande maison")
	assert_eq((barre._couts["route"] as Label).text, "%d or" % DonneesBatiments.BATIMENTS["route"]["cout"])
	assert_true(BarreDeConstruction.comment_l_ouvrir("puits").contains("posé une habitation"))
	assert_true(BarreDeConstruction.comment_l_ouvrir("ecole").contains("Grande maison"))
	assert_true(BarreDeConstruction.comment_l_ouvrir("ecole").contains("%d habitants" % DonneesMaisons.HABITANTS_PAR_NIVEAU["domus"]))
	# Il dit aussi ce que l'habitation demande pour y arriver (retour du testeur, 2026-11-21).
	assert_true(BarreDeConstruction.comment_l_ouvrir("ecole").contains("il lui faut"))
	assert_true(BarreDeConstruction.ce_qu_il_faut_pour("maison").contains(DonneesServices.NOM_DU_SERVICE["eau"]))
	assert_true(ReglesVille.construire(ville, "parcelle", 20, 20).ok or ReglesVille.construire(ville, "parcelle", 25, 25).ok)
	barre.rafraichir_les_cadenas(ville)
	assert_eq((barre._couts["puits"] as Label).text, "%d or" % DonneesBatiments.BATIMENTS["puits"]["cout"])
	assert_false((barre._cadenas["puits"] as CadenasDessine).visible, "le cadenas disparaît à l'ouverture")


func test_le_panneau_des_objectifs_ne_montre_pas_de_lignes_vides_au_debut() -> void:
	var ville := ReglesVille.creer_ville()
	var panneau: PanneauObjectifs = autofree(PanneauObjectifs.new())
	add_child(panneau)
	panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
	var textes: Array[String] = []
	for etiquette in panneau.find_children("*", "Label", true, false):
		textes.append((etiquette as Label).text)
	var tout := " | ".join(textes)
	assert_true(tout.contains("Prochain rang"), "le rang, pas un « objectif »")
	assert_true(tout.contains("Fin du règne"))
	assert_true(tout.contains("habitants + %s par rang" % Aide._milliers(DonneesScenario.POINTS_PAR_PALIER)), "de quoi le score est fait")
	assert_true(tout.contains("Tracer un chemin"), "session « jouable » : le premier pas à faire")
	# Nuit 5 : la taxe du Roi n'est dans le panneau que quand elle approche (sinon, dans la fenêtre Finances).
	assert_false(tout.contains("Taxe du Roi"), "la taxe est loin : elle n'encombre pas le panneau")
	assert_false(tout.contains("déclarée"), "déclaration honnête : on paie pour toutes les habitants")
	assert_false(tout.contains("Travailleurs"), "rien à dire tant que rien n'est bâti")
	assert_false(tout.contains("Frais"))


func test_le_panneau_des_objectifs_dit_ce_que_rapporte_un_decret() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.decret = "gardiens"
	var panneau: PanneauObjectifs = autofree(PanneauObjectifs.new())
	add_child(panneau)
	panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
	var textes: Array[String] = []
	for etiquette in panneau.find_children("*", "Label", true, false):
		textes.append((etiquette as Label).text)
	var tout := " | ".join(textes)
	assert_true(tout.contains("d'ici le mois %d" % DonneesDecrets.MOIS_DU_JUGEMENT))
	assert_true(tout.contains("un étage du Colosse à bâtir"))
	assert_true(tout.contains("−%d %% du trésor" % roundi(DonneesDecrets.PENALITE_PART_DU_TRESOR * 100.0)))


func test_l_aide_a_un_chapitre_des_mots_du_royaume() -> void:
	var titres: Array[String] = []
	for chapitre in Aide.chapitres():
		titres.append(chapitre["titre"])
	assert_true(titres.has("Les mots du jeu"))
	var mots := Aide.texte_des_mots()
	for terme in ["Or", "Habitant", "Nourriture", "Taxe du Roi", "Ordre du Roi", "Médaille", "Colosse", "Rang de la ville", "Incendie", "Maladie"]:
		assert_true(mots.contains(terme), terme)
	for service: String in DonneesServices.NOM_DU_SERVICE:
		assert_true(mots.contains(DonneesServices.NOM_DU_SERVICE[service]), service)
	assert_true(Aide.texte_du_but_du_jeu().contains("EN BREF"))
	assert_false(mots.contains("%s"), "tous les trous du texte sont remplis")


func test_le_message_du_debut_dit_le_but_et_le_decret() -> void:
	var message := SceneJeu.message_du_debut_de_regne()
	assert_true(message.contains("%d ans" % DonneesScenario.AN_LIMITE))
	assert_true(message.contains("ordre"))
	assert_true(message.contains("Colosse"))
	assert_true(message.contains("Espace"))
	# Mission 2 : il n'y a pas de décret en l'an 1 ; le texte dit quand ils commencent.
	assert_true(message.contains("Dès l'an %d" % DonneesDecrets.PREMIER_AN))


## Mission 2 : aucun texte ne promet un décret ou un sacrifice « chaque année » sans dire qu'ils commencent à l'an 2.
func test_les_textes_ne_promettent_pas_de_decret_en_l_an_1() -> void:
	var textes: Array[String] = [SceneJeu.message_du_debut_de_regne(), Aide.texte_du_but_du_jeu(), Aide.texte_des_mots()]
	for texte in textes:
		for phrase in texte.split("\n"):
			if phrase.contains("chaque année") and (phrase.contains("ordre") or phrase.contains("Sacrifice")):
				assert_true(phrase.contains("l'an %d" % DonneesDecrets.PREMIER_AN), "phrase qui ne dit pas « dès l'an %d » : %s" % [DonneesDecrets.PREMIER_AN, phrase])


## Mission 2 : le détail du sacrifice suit la déclaration et le bonus du Colosse.
func test_le_detail_du_sacrifice_suit_la_declaration_et_le_colosse() -> void:
	var ville := AidesDeTest.ville_d_essai()
	assert_eq(TableauDeBord.detail_du_sacrifice(ville), "%d or par habitant" % DonneesEconomie.TRIBUT_PAR_HABITANT)
	ville.declaration = "arrangee"
	assert_string_contains(TableauDeBord.detail_du_sacrifice(ville), "par habitant déclaré (%d %% des habitants)" % DonneesEconomie.DECLARATION["arrangee"]["part"])
	ville.etages_du_colosse = DonneesColosse.ETAGE_SACRIFICE
	assert_string_contains(TableauDeBord.detail_du_sacrifice(ville), "−%d %% (Colosse)" % roundi(DonneesColosse.PART_DU_SACRIFICE_EN_MOINS * 100.0))
	ville.declaration = "honnete"
	assert_false(TableauDeBord.detail_du_sacrifice(ville).contains("déclarée"))


## Mission 2 (D6 de l'audit) : l'annonce des nouveaux bâtiments cite trois noms au plus.
func test_l_annonce_des_nouveaux_batiments_reste_courte() -> void:
	# Une seule ouverture de 4 bâtiments ou plus : trois noms, puis « et N autres ».
	var premiere := SceneJeu.texte_des_ouvertures(1, 1)
	var n: int = DonneesOuverture.OUVERTURES[1]["batiments"].size()
	assert_true(premiere.begins_with("Nouveaux bâtiments : "))
	assert_string_contains(premiere, "et %d autres (menus du bas)" % (n - 3))
	assert_string_contains(premiere, String(DonneesBatiments.BATIMENTS[DonneesOuverture.OUVERTURES[1]["batiments"][0]]["nom"]))
	# Deux ouvertures d'un coup (une habitation monte de deux niveaux) : les noms s'additionnent.
	var deux := SceneJeu.texte_des_ouvertures(1, 2)
	assert_string_contains(deux, "et %d autres" % (n + DonneesOuverture.OUVERTURES[2]["batiments"].size() - 3))
	# Une petite ouverture : tous les noms, sans « autres ».
	var derniere := SceneJeu.texte_des_ouvertures(4, 4)
	assert_true(derniere.begins_with("Nouveau : "))
	for batiment: String in DonneesOuverture.OUVERTURES[4]["batiments"]:
		assert_string_contains(derniere, String(DonneesBatiments.BATIMENTS[batiment]["nom"]))


func test_le_choix_de_la_carte_lance_le_bon_numero() -> void:
	var choisis: Array[int] = []
	var f := Menus.choix_de_la_carte(func(n: int) -> void: choisis.append(n), func() -> void: pass)
	add_child_autofree(f)
	var champ := f.find_child("NumeroDeCarte", true, false) as LineEdit
	assert_not_null(champ)
	champ.text = "4213"
	champ.text_submitted.emit("4213")
	champ.text = "0"
	champ.text_submitted.emit("0")
	champ.text = "abc"
	champ.text_submitted.emit("abc")
	assert_eq(choisis, [4213] as Array[int], "0 et « abc » sont refusés dans le champ")
	assert_eq(Stockage.nom_de_la_carte(0), "Carte classique")
	assert_eq(Stockage.nom_de_la_carte(4213), "Carte n° 4213")
	assert_eq(Stockage.chemin_du_meilleur_score(0), Stockage.CHEMIN_MEILLEUR_SCORE)
	assert_ne(Stockage.chemin_du_meilleur_score(4213), Stockage.CHEMIN_MEILLEUR_SCORE)
	# Session « jouable » : un record par difficulté ; « Normal » garde l'ancien fichier.
	assert_eq(Stockage.chemin_du_meilleur_score(0, DonneesDifficulte.NORMAL), Stockage.CHEMIN_MEILLEUR_SCORE)
	assert_ne(Stockage.chemin_du_meilleur_score(0, DonneesDifficulte.DOUX), Stockage.CHEMIN_MEILLEUR_SCORE)
	assert_ne(Stockage.chemin_du_meilleur_score(0, DonneesDifficulte.DOUX), Stockage.chemin_du_meilleur_score(0, DonneesDifficulte.EXIGEANT))


# ─── « Comment jouer » en chapitres (2026-11-21) ───

func test_l_aide_est_rangee_en_chapitres_courts() -> void:
	var liste := Aide.chapitres()
	assert_gt(liste.size(), 8, "plusieurs chapitres, pas un seul bloc")
	for chapitre in liste:
		var titre := String(chapitre["titre"])
		var texte := String(chapitre["texte"])
		assert_ne(titre, "", "un titre")
		assert_gt(texte.length(), 80, "texte de " + titre)
		assert_lt(texte.length(), 1800, "page courte : " + titre)
		assert_false(texte.contains("%d") or texte.contains("%s"), "un « %d » ou « %s » est resté dans " + titre)


func test_le_chapitre_des_habitations_explique_les_niveaux() -> void:
	var texte := Aide.texte_des_habitations()
	for niveau in DonneesMaisons.NIVEAUX_MAISON:
		assert_true(texte.contains(String(DonneesMaisons.NOM_DU_NIVEAU[niveau])), niveau)
	assert_true(texte.contains("à %d cases ou moins" % DonneesMaisons.DISTANCE_MAX_AU_CHEMIN), "la règle du chemin")
	assert_true(texte.contains("puits"), "quel bâtiment apporte l'eau")
	assert_true(texte.contains("Habitation"), "le nom du bouton à poser")


func test_un_clic_dans_le_sommaire_ouvre_le_chapitre() -> void:
	var aide := Aide.new()
	add_child_autofree(aide)
	aide.placer(Rect2(0, 40, 853, 400))
	aide.montrer()
	assert_eq(aide.chapitre_ouvert(), "Le but du jeu")
	aide._boutons_des_chapitres[3].pressed.emit()
	assert_eq(aide.chapitre_ouvert(), "Les habitations")
	assert_true(aide._texte.text.contains(String(DonneesMaisons.NOM_DU_NIVEAU["tente"])))



## Mission 2 : les cartes d'annonce peuvent être coupées dans les Options (réglage rangé avec les autres).
func test_le_reglage_des_annonces_est_garde_et_retabli() -> void:
	var r := Reglages.new()
	assert_true(r.annonces, "les cartes sont montrées par défaut")
	r.annonces = false
	assert_eq(r.ecrire(CHEMIN_D_ESSAI), OK)
	assert_false(Reglages.lire(CHEMIN_D_ESSAI).annonces)
	r.retablir()
	assert_true(r.annonces)


func test_les_options_choisissent_cartes_ou_journal_seul() -> void:
	var r := Reglages.new()
	var avant := FileAccess.get_modified_time(Reglages.CHEMIN) if FileAccess.file_exists(Reglages.CHEMIN) else 0
	var f := Menus.options(r, null, func() -> void: pass, CHEMIN_D_ESSAI)
	add_child_autofree(f)
	var journal_seul := f.find_child("AnnoncesJournal", true, false) as Bouton
	var cartes := f.find_child("AnnoncesCartes", true, false) as Bouton
	assert_not_null(journal_seul)
	assert_not_null(cartes)
	journal_seul.pressed.emit()
	assert_false(r.annonces)
	cartes.pressed.emit()
	assert_true(r.annonces)
	assert_true(Reglages.lire(CHEMIN_D_ESSAI).annonces, "rangé dans le fichier d'essai")
	var apres := FileAccess.get_modified_time(Reglages.CHEMIN) if FileAccess.file_exists(Reglages.CHEMIN) else 0
	assert_eq(apres, avant, "les vrais réglages du joueur ne sont jamais touchés par les tests")


## Mission 2 (vu pendant un règne complet joué dans la vraie scène) : le bâtiment maudit par le Passeur a disparu le
## même mois (brûlé, effondré) ; le journal ne doit pas planter en cherchant son nom.
func test_le_journal_ne_plante_pas_si_le_batiment_maudit_a_disparu() -> void:
	var ville := AidesDeTest.ville_d_essai()
	var maudits: Array[Vector2i] = [Vector2i(3, 3)] # case vide : le bâtiment n'est plus là
	var imprevus := {"feux_eteints": [], "batiments_brules": [], "nouveaux_feux": [], "crue": true,
			"fermes_inondees": maudits, "mauvaise_recolte_annoncee": false, "epidemie": [], "effondrements": []}
	var messages := Journal.messages_du_mois({"imprevus": imprevus, "emeute": [], "famine": false, "habitations_abandonnees": 0,
			"tribut": 0, "tribut_impaye": false}, ville)
	assert_eq(messages.size(), 1, "le message du Passeur est quand même écrit")
	assert_string_contains(String(messages[0]["texte"]), "Le Passeur a maudit : un bâtiment")


## Mission 2 : avec le score, le bilan de l'année dit ce que l'année a rapporté (comme la carte du jugement).
func test_le_bilan_de_l_annee_du_journal_dit_le_score() -> void:
	var bilan := Journal.bilan_de_l_an(3, 1200, 800, 950, 4200, 1800)
	assert_string_contains(String(bilan["texte"]), "score 4 200 (+2 400)")
	assert_false(String(Journal.bilan_de_l_an(3, 1200, 800, 950)["texte"]).contains("score"), "sans score : comme avant")
	assert_string_contains(String(Journal.bilan_de_l_an(4, 700, 1200, 50, 2700, 3200)["texte"]), "score 2 700 (−500)", "une année qui recule le dit")


func test_le_panneau_propose_de_voir_le_quartier_presque_illumine() -> void:
	var ville := AidesDeTest.ville_d_essai()
	var d := TableauDeBord.objectifs(ville)
	d["quartier_conseil"] = "Presque illuminé : il manque l'eau à 2 habitations"
	d["quartier_presque"] = Vector2i(2, 3)
	var panneau := PanneauObjectifs.new()
	add_child_autofree(panneau)
	panneau.mettre_a_jour(d)
	var bouton := panneau.find_child("VoirLeQuartier", true, false) as Button
	assert_not_null(bouton, "session « jouable » : un clic mène au quartier")
	watch_signals(panneau)
	bouton.pressed.emit()
	assert_signal_emitted_with_parameters(panneau, "quartier_demande", [Vector2i(2, 3) * DonneesQuartiers.COTE + Vector2i.ONE * (DonneesQuartiers.COTE / 2)])


func test_l_aide_explique_les_quartiers_les_ordres_et_la_difficulte() -> void:
	var titres: Array = Aide.chapitres().map(func(c: Dictionary) -> String: return c["titre"])
	assert_true(titres.has("Quartiers, ordres, difficulté"))
	var texte := Aide.texte_de_la_session_jouable()
	for mot in ["QUARTIERS ILLUMINÉS", "Garder de l'or", "Deuil", "GRÂCE DU ROI", "Doux", "Exigeant"]:
		assert_true(texte.contains(mot), mot)
	assert_false(texte.contains("%s") or texte.contains("%d"), "tous les trous du texte sont remplis")


func test_le_deuil_conseille_un_lieu_et_le_montre() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ReglesVille.construire(ville, "parcelle", 10, 10)
	ReglesCarte.lire_case(ville.carte, 10, 10).maison.niveau = "villa"
	ReglesVille.construire(ville, "temple", 12, 10)
	ville.date = DateJeu.new(3, 2)
	ville.decret = "deuil"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	var carte := TableauDeBord.decret_affiche(ville)
	assert_eq(carte["conseil"], Vector2i(12, 10))
	assert_eq(carte["nom_du_conseil"], DonneesBatiments.BATIMENTS["temple"]["nom"])
	var panneau := PanneauObjectifs.new()
	add_child_autofree(panneau)
	panneau.mettre_a_jour(TableauDeBord.objectifs(ville))
	assert_not_null(panneau.find_child("VoirLeLieuDuDeuil", true, false))


func test_entree_dans_nouvelle_partie_lance_la_carte_classique() -> void:
	var lancee := [-1]
	var f := Menus.choix_de_la_carte(func(numero: int) -> void: lancee[0] = numero, func() -> void: pass)
	add_child_autofree(f)
	f.donner_le_focus()
	var focus := get_viewport().gui_get_focus_owner() as Button
	assert_not_null(focus)
	assert_eq(focus.text, "Carte classique", "session « jouable » : pas le bouton de difficulté")


func test_la_vue_des_besoins_propose_un_bouton_par_service() -> void:
	var mini := MiniCarte.new(AidesDeTest.ville_d_essai())
	add_child_autofree(mini)
	mini.marquer_la_vue(true)
	watch_signals(mini)
	for service in DonneesServices.SERVICES:
		assert_not_null(mini.find_child("Service_" + service, true, false), service)
	(mini.find_child("Service_eau", true, false) as Button).pressed.emit()
	assert_signal_emitted_with_parameters(mini, "service_choisi", ["eau"])
	mini.marquer_le_service("eau")
	(mini.find_child("Service_eau", true, false) as Button).pressed.emit()
	assert_signal_emitted_with_parameters(mini, "service_choisi", [""], 1)



func test_la_bulle_de_la_date_rappelle_la_difficulte() -> void:
	var ville := ReglesVille.creer_ville(DonneesGeneration.NUMERO_CLASSIQUE, DonneesDifficulte.DOUX)
	var texte := String(TableauDeBord.barre_du_haut(ville, {}, {})["details_date"])
	assert_string_contains(texte, "Difficulté : Doux")
	assert_string_contains(texte, "3 grâces du Roi restantes")



func test_une_alerte_previent_quand_la_taxe_depassera_le_tresor() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ReglesVille.construire(ville, "parcelle", 5, 5)
	ReglesCarte.lire_case(ville.carte, 5, 5).maison.niveau = "palais"
	ville.date = DateJeu.new(3, 10)
	ville.tresor = 10
	var cles: Array = TableauDeBord.alertes(ville).map(func(a: Dictionary) -> String: return a["cle"])
	assert_true(cles.has("taxe_trop_lourde"))
	ville.tresor = 1000000
	cles = TableauDeBord.alertes(ville).map(func(a: Dictionary) -> String: return a["cle"])
	assert_false(cles.has("taxe_trop_lourde"), "assez d'or : pas d'alerte")


func test_nouvelle_partie_au_clavier_difficulte_atteignable_et_echap_ferme() -> void:
	var ferme := [false]
	var f := Menus.choix_de_la_carte(func(_n: int) -> void: pass, func() -> void: ferme[0] = true)
	add_child_autofree(f)
	var bouton := f.find_child("Difficulte", true, false) as Button
	assert_eq(bouton.focus_mode, Control.FOCUS_ALL, "Tab atteint le bouton de difficulté")
	var avant := SceneJeu.difficulte_voulue
	bouton.pressed.emit()
	assert_ne(SceneJeu.difficulte_voulue, avant, "un appui change la difficulté")
	SceneJeu.difficulte_voulue = avant
	f.retour_demande.emit()
	assert_true(ferme[0], "Échap (retour) ferme la fenêtre")


func test_un_nom_repete_est_ecrit_une_fois_avec_son_nombre() -> void:
	var ville := AidesDeTest.ville_d_essai()
	var rapport := _rapport_vide()
	rapport["emeute"] = [{"batiment": "theatre"}, {"batiment": "puits"}, {"batiment": "theatre"}]
	var texte := ""
	for m in Journal.messages_du_mois(rapport, ville):
		if m.get("sorte", "") == "troubles":
			texte = m["texte"]
	assert_eq(texte, "Révolte : Théâtre (×2), %s détruits." % DonneesBatiments.BATIMENTS["puits"]["nom"])


func test_l_ecran_de_fin_separe_les_milliers() -> void:
	var ville := AidesDeTest.ville_d_essai()
	ville.tresor = 123456
	assert_true(FinDePartie.texte_des_chiffres(ville).contains("Trésor : %s or" % Aide._milliers(123456)))
