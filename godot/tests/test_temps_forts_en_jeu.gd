extends GutTest
## Mission 2 : les temps forts du règne dans le vrai jeu (game/main.tscn chargé en entier) : une fin d'année
## montre le jugement puis le décret ; Échap ferme la carte ; « Journal seul » (Options) les coupe ; un étage
## du Colosse bâti a sa carte et fait monter la statue. Rien n'est sauvegardé (sauvegarde coupée).

var _sauvegarde_avant: bool
var _reglages_avant: Reglages
var scene: SceneJeu


func before_all() -> void:
	_sauvegarde_avant = SceneJeu.sauvegarde_active
	_reglages_avant = Reglages.actuels
	SceneJeu.sauvegarde_active = false # ne jamais toucher à la vraie partie ni aux vrais réglages


func after_all() -> void:
	SceneJeu.sauvegarde_active = _sauvegarde_avant
	Reglages.actuels = _reglages_avant


func before_each() -> void:
	scene = load("res://game/main.tscn").instantiate()
	add_child_autofree(scene)
	await wait_process_frames(3)
	scene.proclamation.tout_effacer()


## Fin de l'an 2 avec le décret « Silence » tenu (rien posé de défendu).
func _finir_l_an_2() -> void:
	var ville := scene.ville
	ville.date = DateJeu.new(2, 12)
	ville.decret = "silence"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	scene.passer_un_mois()
	await wait_process_frames(2)


func test_une_fin_d_annee_montre_le_jugement_puis_le_decret() -> void:
	await _finir_l_an_2()
	# Nuit 5 : le jugement et l'ordre passent par le grand parchemin du Roi (EditDuRoi), plus par la petite carte.
	assert_true(scene.edit_du_roi.est_ouverte())
	assert_eq(scene.edit_du_roi.genre_affiche(), AnnoncesDuRegne.GENRE_JUGEMENT, "le jugement d'abord")
	assert_eq(scene.edit_du_roi.nombre_en_attente(), 1, "l'ordre de l'an 3 attend son tour")
	assert_eq(scene.ville.jugements.size(), 1, "le verdict est gardé pour la frise")
	assert_false(scene.proclamation.est_ouverte(), "pas de petite carte en plus")


func test_echap_ferme_la_carte_et_montre_la_suivante() -> void:
	await _finir_l_an_2()
	var echap := InputEventKey.new()
	echap.physical_keycode = KEY_ESCAPE
	echap.pressed = true
	scene._touche_du_clavier(echap)
	await wait_process_frames(2)
	assert_eq(scene.edit_du_roi.genre_affiche(), AnnoncesDuRegne.GENRE_DECRET)
	assert_false(scene.menu_pause.visible, "Échap a fermé le parchemin, pas ouvert le menu")


## Nuit 5 : le parchemin arrête le temps, et le rend quand le dernier est lu.
func test_le_parchemin_arrete_le_temps_puis_le_rend() -> void:
	scene.changer_la_vitesse("x1")
	await _finir_l_an_2()
	assert_eq(scene._vitesse, "pause", "le jeu attend que le joueur lise")
	scene.edit_du_roi.retour_demande.emit()
	assert_eq(scene._vitesse, "pause", "encore un parchemin à lire")
	scene.edit_du_roi.retour_demande.emit()
	assert_eq(scene._vitesse, "x1", "la vitesse d'avant revient")


func test_journal_seul_coupe_les_cartes() -> void:
	Reglages.actuels.annonces = false
	await _finir_l_an_2()
	assert_false(scene.proclamation.est_ouverte(), "aucune carte : le journal raconte seul")
	# Et il ne perd rien : le jugement et le nouveau décret sont en bulles (affichées ou en attente de leur tour
	# dans la file des notifications, refonte du HUD), comme avant la mission 2.
	var tout := " | ".join(scene.journal.textes_proposes())
	assert_true(tout.contains("Ordre « Pas de fontaine » tenu"), "le jugement en bulle : %s" % tout)
	assert_true(tout.contains("Le Roi ordonne"), "le nouveau ordre en bulle")
	Reglages.actuels.annonces = true


func test_un_etage_bati_a_sa_carte_et_la_statue_monte() -> void:
	var ville := scene.ville
	ville.sceaux = 1
	ville.tresor = 9000
	scene.batir_l_etage_du_colosse()
	assert_eq(ville.etages_du_colosse, 1)
	assert_eq(scene.proclamation.genre_affiche(), AnnoncesDuRegne.GENRE_COLOSSE)
	assert_true(scene.dessin.colosse.monte(), "la statue monte")


func test_le_decret_rompu_en_cours_d_annee_s_annonce() -> void:
	var ville := scene.ville
	ville.date = DateJeu.new(3, 4)
	ville.decret = "silence"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	ville.cadenas_ignores = true
	scene.rafraichir_l_interface()
	assert_false(scene.proclamation.est_ouverte(), "l'ordre est noté, pas annoncé")
	var pose := false
	for p in [Vector2i(20, 20), Vector2i(22, 22), Vector2i(18, 24), Vector2i(25, 18)]:
		if ReglesVille.construire(ville, "bassin", p.x, p.y).ok:
			pose = true
			break
	assert_true(pose, "un bassin a pu être posé")
	scene.rafraichir_l_interface()
	assert_eq(scene.proclamation.genre_affiche(), AnnoncesDuRegne.GENRE_AVANCEE)


## Le vrai chemin de l'horloge du jeu : le mois étalé sur plusieurs images (passer_un_mois(true)).
func test_le_mois_etale_de_l_horloge_montre_aussi_les_cartes() -> void:
	var ville := scene.ville
	ville.date = DateJeu.new(2, 12)
	ville.decret = "silence"
	ville.decret_depart = ReglesDecrets.photo_de_depart(ville)
	scene.passer_un_mois(true)
	await wait_process_frames(8)
	assert_eq(scene.edit_du_roi.genre_affiche(), AnnoncesDuRegne.GENRE_JUGEMENT)


## La partie d'apprentissage a sa bulle de tutoriel : pas de carte d'annonce.
func test_la_partie_d_apprentissage_n_a_pas_de_carte() -> void:
	scene.ville.est_un_tutoriel = true
	await _finir_l_an_2()
	assert_false(scene.proclamation.est_ouverte())


## Le tout premier sacrifice (an 2, mois 9) a sa carte ; les années suivantes, le journal suffit.
func test_le_premier_sacrifice_a_sa_carte_une_seule_fois() -> void:
	var ville := scene.ville
	ville.date = DateJeu.new(2, 8)
	scene.passer_un_mois()
	await wait_process_frames(2)
	assert_eq(scene.proclamation.genre_affiche(), AnnoncesDuRegne.GENRE_SACRIFICE)
	scene.proclamation.tout_effacer()
	ville.date = DateJeu.new(3, 8)
	scene.passer_un_mois()
	await wait_process_frames(2)
	assert_ne(scene.proclamation.genre_affiche(), AnnoncesDuRegne.GENRE_SACRIFICE, "l'an 3 : pas de nouvelle carte du taxe du Roi")


## Dans la partie d'apprentissage, l'étape « Le Roi Sans-Tête » montre la carte d'exemple.
func test_l_etape_du_roi_du_tutoriel_montre_l_exemple() -> void:
	var ville := scene.ville
	ville.est_un_tutoriel = true
	for i in DonneesTuto.ETAPES.size():
		if DonneesTuto.ETAPES[i]["id"] == "roi":
			ville.tuto_etape = i
	scene._apres_un_changement_du_tuto()
	# 2026-12-01 : sur le grand parchemin, comme en vraie partie.
	assert_true(scene.edit_du_roi.est_ouverte())
	assert_eq(scene.edit_du_roi.genre_affiche(), AnnoncesDuRegne.GENRE_DECRET)
	assert_eq(ville.decret, DonneesDecrets.AUCUN, "aucun vrai ordre n'est lancé")


func test_l_exemple_s_en_va_avec_l_etape_du_roi() -> void:
	var ville := scene.ville
	ville.est_un_tutoriel = true
	for i in DonneesTuto.ETAPES.size():
		if DonneesTuto.ETAPES[i]["id"] == "roi":
			ville.tuto_etape = i
	scene._apres_un_changement_du_tuto()
	# Le joueur lit les deux parchemins ; l'étape ne les remontre pas ensuite.
	scene.edit_du_roi.tout_effacer()
	scene._apres_un_changement_du_tuto()
	assert_false(scene.edit_du_roi.est_ouverte(), "les exemples ne reviennent pas")


## Ce que dit la carte n'apparaît pas en double dans une bulle du journal ; le journal le garde quand même.
func test_pas_de_bulle_du_journal_en_double_avec_la_carte() -> void:
	_maison_habitee()
	await _finir_l_an_2()
	# Ni affichées, ni en attente de leur tour (refonte du HUD : la file des notifications).
	var tout := " | ".join(scene.journal.textes_proposes())
	assert_false(tout.contains("Ordre « Pas de fontaine » tenu"), "le jugement est sur la carte")
	assert_false(tout.contains("Le Roi ordonne"), "l'ordre est sur la carte")
	assert_false(tout.contains("Taxe du Roi payée"), "la taxe du Roi est dans le bilan de la carte")
	assert_false(tout.contains("Bilan de l'an"), "le bilan est sur la carte")
	var gardes: Array[String] = []
	for m: Dictionary in scene.journal.messages:
		gardes.append(String(m["texte"]))
	assert_true(" | ".join(gardes).contains("Ordre « Pas de fontaine » tenu"), "le journal garde le jugement")
	assert_true(" | ".join(gardes).contains("Taxe du Roi payée"), "la taxe du Roi a bien eu lieu (et le journal le garde)")


## Une habitation habitée, pour que le sacrifice de l'an 2 ne soit pas nul.
func _maison_habitee() -> void:
	var ville := scene.ville
	ville.cadenas_ignores = true
	for p in [Vector2i(20, 20), Vector2i(22, 22), Vector2i(18, 24), Vector2i(25, 18), Vector2i(16, 16)]:
		if ReglesVille.construire(ville, "parcelle", p.x, p.y).ok:
			ReglesCarte.lire_case(ville.carte, p.x, p.y).maison.niveau = "maison"
			return


## Sauvegarde coupée (tests, outils) : une partie qui se termine ne touche ni au meilleur score, ni au bilan des
## parties, ni à la sauvegarde du joueur (mission 2 : deux règnes de vérification l'avaient fait).
func test_une_fin_de_regne_sans_sauvegarde_ne_touche_aucun_vrai_fichier() -> void:
	var fichiers: Array[String] = [Stockage.CHEMIN, Stockage.CHEMIN_MEILLEUR_SCORE, Stockage.CHEMIN_DES_BILANS]
	var avant: Array[int] = []
	for f in fichiers:
		avant.append(FileAccess.get_modified_time(f) if FileAccess.file_exists(f) else 0)
	var ville := scene.ville
	ville.date = DateJeu.new(DonneesScenario.AN_LIMITE, 12)
	scene.passer_un_mois()
	await wait_process_frames(2)
	assert_eq(ville.fin, DonneesScenario.FIN_VICTOIRE, "le règne est bien fini")
	assert_true(scene.fin_de_partie.visible)
	for i in fichiers.size():
		var apres := FileAccess.get_modified_time(fichiers[i]) if FileAccess.file_exists(fichiers[i]) else 0
		assert_eq(apres, avant[i], fichiers[i] + " n'est pas touché")


## Le premier mois de dette a sa carte (une fois : le mois suivant, plus de nouvelle carte de dette).
func test_le_premier_mois_de_dette_a_sa_carte() -> void:
	var ville := scene.ville
	ville.date = DateJeu.new(3, 4)
	ville.tresor = -500
	scene.passer_un_mois()
	await wait_process_frames(2)
	assert_eq(ville.mois_de_dette, 1)
	assert_eq(scene.proclamation.genre_affiche(), AnnoncesDuRegne.GENRE_DETTE)
	scene.proclamation.tout_effacer()
	scene.passer_un_mois()
	await wait_process_frames(2)
	assert_ne(scene.proclamation.genre_affiche(), AnnoncesDuRegne.GENRE_DETTE, "deuxième mois de dette : pas de nouvelle carte")


## La ville tombe sous le seuil des âmes après avoir été peuplée : la carte le dit dès le premier mois.
func test_la_ville_qui_se_vide_a_sa_carte() -> void:
	var ville := scene.ville
	ville.date = DateJeu.new(4, 3)
	ville.population_max = DonneesScenario.SEUIL_DE_VILLE_PEUPLEE + 50
	scene.passer_un_mois()
	await wait_process_frames(2)
	assert_eq(ville.mois_de_ville_videe, 1)
	assert_eq(scene.proclamation.genre_affiche(), AnnoncesDuRegne.GENRE_VILLE_VIDEE)


## À l'étape du Roi : l'exemple du décret, puis celui du jugement ; quitter l'étape efface les deux.
func test_l_etape_du_roi_montre_le_decret_puis_le_jugement() -> void:
	var ville := scene.ville
	ville.est_un_tutoriel = true
	for i in DonneesTuto.ETAPES.size():
		if DonneesTuto.ETAPES[i]["id"] == "roi":
			ville.tuto_etape = i
	scene._apres_un_changement_du_tuto()
	assert_eq(scene.edit_du_roi.genre_affiche(), AnnoncesDuRegne.GENRE_DECRET)
	assert_eq(scene.edit_du_roi.nombre_en_attente(), 1, "le jugement attend son tour")




## Un étage du Colosse attend et se paie : panneau fermé, le bouton des objectifs pulse ; panneau ouvert, il s'arrête.
func test_le_bouton_des_objectifs_appelle_quand_un_etage_attend() -> void:
	var ville := scene.ville
	ville.sceaux = 1
	ville.tresor = 100000
	scene.rafraichir_l_interface()
	assert_false(scene.barre_haut.objectifs_appelles(), "panneau ouvert : le bouton « Bâtir » suffit")
	scene.basculer_les_objectifs()
	assert_true(scene.barre_haut.objectifs_appelles(), "panneau fermé : le bouton des objectifs pulse")
	scene.basculer_les_objectifs()
	assert_false(scene.barre_haut.objectifs_appelles())


## Le bouton « Bâtir » de la carte du jugement bâtit l'étage, et la carte de l'étage suit.
func test_le_bouton_batir_de_la_carte_batit_l_etage() -> void:
	scene.ville.tresor = 50000
	await _finir_l_an_2()
	var bouton := scene.edit_du_roi.find_child("Action", true, false) as Bouton
	assert_string_contains(bouton.text, "Bâtir")
	bouton.pressed.emit()
	assert_eq(scene.ville.etages_du_colosse, 1, "l'étage est bâti")
	await wait_seconds(Proclamation.DUREE_DE_DISPARITION + 0.2)
	var genres: Array[String] = [scene.proclamation.genre_affiche()]
	for c in scene.proclamation._attente:
		genres.append(String(c["genre"]))
	assert_true(genres.has(AnnoncesDuRegne.GENRE_COLOSSE), "la carte de l'étage est là ou attend son tour : %s" % [genres])


## « Voir le Colosse » : la vue glisse ; une flèche du clavier l'arrête là où elle en est.
func test_une_fleche_du_clavier_arrete_le_vol_vers_le_colosse() -> void:
	scene._glisser_vers_le_colosse()
	assert_true(scene._vol_de_la_vue.is_valid() and scene._vol_de_la_vue.is_running())
	Input.action_press(Raccourcis.DROITE)
	await wait_process_frames(2)
	Input.action_release(Raccourcis.DROITE)
	assert_false(scene._vol_de_la_vue.is_valid() and scene._vol_de_la_vue.is_running(), "le joueur a repris la main")


## L'entrée en dette entre aussi au journal (l'historique) ; avec « Journal seul », elle y fait une bulle.
func test_la_dette_entre_au_journal() -> void:
	var ville := scene.ville
	Reglages.actuels.annonces = false
	ville.date = DateJeu.new(3, 4)
	ville.tresor = -500
	scene.passer_un_mois()
	await wait_process_frames(2)
	Reglages.actuels.annonces = true
	var textes: Array[String] = []
	for m: Dictionary in scene.journal.messages:
		textes.append(String(m["texte"]))
	assert_true(" | ".join(textes).contains("Le trésor est en dette"), "le journal le garde")
	var bulles := 0
	for p: Dictionary in scene.journal._pastilles:
		for etiquette in (p["noeud"] as Node).find_children("*", "Label", true, false):
			if (etiquette as Label).text.contains("Le trésor est en dette"):
				bulles += 1
	assert_eq(bulles, 1, "Journal seul : une bulle, puisqu'il n'y a pas de carte")


## 2026-12-01 : le parchemin porte le grand sceau et la signature de Polydegmon ; le sceau suit le jugement.
func test_le_parchemin_porte_le_sceau_et_la_signature_du_roi() -> void:
	await _finir_l_an_2()
	var edit := scene.edit_du_roi
	assert_not_null(edit.find_child("SceauEtSignature", true, false), "la bande du sceau et de la signature")
	assert_eq(edit.texture_du_sceau(), EditDuRoi.SCEAU_TENU, "« Silence » tenu : la cire d'or")
	edit.retour_demande.emit()
	await wait_process_frames(2)
	assert_eq(edit.genre_affiche(), AnnoncesDuRegne.GENRE_DECRET)
	assert_eq(edit.texture_du_sceau(), EditDuRoi.SCEAU, "un nouvel ordre : la cire rouge")


func test_le_sceau_tombe_puis_reste_pose() -> void:
	await _finir_l_an_2()
	assert_lt(scene.edit_du_roi._chute, 1.0, "le sceau n'est pas encore posé à l'ouverture")
	await wait_seconds(EditDuRoi.ATTENTE_DE_LA_CHUTE + EditDuRoi.DUREE_DE_LA_CHUTE + 0.2)
	assert_eq(scene.edit_du_roi._chute, 1.0, "il est posé sur le papier")
