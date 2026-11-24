extends GutTest
## Plan des à-coups, phase 2 (2026-11-24) : la sauvegarde différée (game/sauvegarde_differee.gd).
## Une action demande une sauvegarde, écrite sur une image suivante, au plus une fois toutes les 2 s ; la fermeture
## (et les autres moments forcés) écrit ce qui attend. Le branchement dans la vraie scène (fermeture de la fenêtre,
## sortie de la scène) est vérifié par outils/verifier_sauvegarde.gd : sa dernière action, le changement d'impôt,
## n'est rangée que par la fermeture.

const FICHIER_DE_TEST: String = "user://sauvegarde_differee_de_test.json"
const C := AidesDeTest.CENTRE_ESSAI
const INTERVALLE := SauvegardeDifferee.INTERVALLE_MS

var _ecritures_faites: int = 0


func after_each() -> void:
	Stockage.effacer(FICHIER_DE_TEST)
	Stockage.effacer(FICHIER_DE_TEST + ".tmp")


func _compteur() -> SauvegardeDifferee:
	_ecritures_faites = 0
	return SauvegardeDifferee.new(func() -> void: _ecritures_faites += 1)


# ─── L'horloge ───

func test_rien_n_est_ecrit_pendant_l_image_de_l_action() -> void:
	var s := _compteur()
	s.demander(10)
	assert_false(s.tic(100000, 10), "même image que la demande : on n'écrit pas")
	assert_eq(_ecritures_faites, 0)
	assert_true(s.tic(100000, 11), "image suivante : on écrit")
	assert_eq(_ecritures_faites, 1)
	assert_false(s.en_attente())


func test_au_plus_une_ecriture_toutes_les_deux_secondes() -> void:
	var s := _compteur()
	var image := 0
	# Une action toutes les 100 ms pendant 5 s, et une image toutes les 16 ms.
	for t in range(0, 5000, 16):
		image += 1
		if t % 96 == 0:
			s.demander(image)
		s.tic(100000 + t, image)
	# Écritures possibles : au début, puis à +2 s, puis à +4 s.
	assert_eq(_ecritures_faites, 3, "trois écritures en 5 s, pas une par action")


func test_rien_n_est_ecrit_sans_demande() -> void:
	var s := _compteur()
	for image in range(1, 300):
		s.tic(100000 + image * 16, image)
	assert_eq(_ecritures_faites, 0)
	assert_false(s.forcer(200000), "forcer sans rien en attente n'écrit rien")
	assert_eq(_ecritures_faites, 0)


func test_forcer_ecrit_tout_de_suite_ce_qui_attend() -> void:
	var s := _compteur()
	s.demander(1)
	assert_true(s.tic(100000, 2))
	s.demander(3)
	assert_false(s.tic(100500, 4), "moins de 2 s après la dernière écriture : on attend")
	assert_true(s.forcer(100600), "fermeture, menu, perte de focus : on écrit sans attendre")
	assert_eq(_ecritures_faites, 2)
	assert_false(s.en_attente())


func test_le_mois_ecrit_toujours() -> void:
	var s := _compteur()
	s.ecrire_maintenant(100000)
	s.ecrire_maintenant(100001)
	assert_eq(_ecritures_faites, 2, "le changement de mois range la partie, même sans action en attente")


func test_oublier_empeche_de_reecrire_une_partie_effacee() -> void:
	var s := _compteur()
	s.demander(1)
	s.oublier()
	assert_false(s.forcer(100000), "nouvelle partie : l'ancienne ne revient pas par-dessus la sauvegarde effacée")
	assert_false(s.tic(200000, 50))
	assert_eq(_ecritures_faites, 0)


# ─── Une fermeture normale ne perd aucune action ───

func test_une_fermeture_normale_ne_perd_aucune_action() -> void:
	var ville := AidesDeTest.ville_d_essai()
	var s := SauvegardeDifferee.new(func() -> void: Stockage.ecrire(ville, FICHIER_DE_TEST))
	var image := 0
	var maintenant := 100000
	# Une rafale d'actions rapides (une toutes les 50 ms), comme un joueur qui pose une rue.
	for x in range(3, 18):
		image += 1
		maintenant += 50
		ReglesVille.construire(ville, "route", x, C)
		s.demander(image)
		image += 1
		s.tic(maintenant, image)
	ReglesVille.construire(ville, "puits", C, C + 1)
	s.demander(image + 1)
	ReglesDepenses.changer_le_taux_d_impot(ville, "haut")
	s.demander(image + 1)
	var attendu := Sauvegarde.vers_dictionnaire(ville)
	assert_true(s.en_attente(), "les dernières actions ne sont pas encore écrites (moins de 2 s)")
	assert_ne(Sauvegarde.vers_dictionnaire(Stockage.lire(FICHIER_DE_TEST)), attendu, "le fichier est en retard sur la ville")

	# La fenêtre se ferme : la scène force la sauvegarde.
	assert_true(s.forcer(maintenant + 10))

	var relue := Stockage.lire(FICHIER_DE_TEST)
	assert_not_null(relue)
	assert_eq(Sauvegarde.vers_dictionnaire(relue), attendu, "après la fermeture, le fichier contient toutes les actions")
