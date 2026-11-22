extends GutTest
## La caméra (game/commandes_de_camera.gd) : zoom autour du curseur, limites
## de la carte, glissé, et raccourcis clavier (game/raccourcis.gd).
##
## Ce sont des calculs purs sur un calque « monde » : pas besoin d'écran.

const LARGEUR_MONDE: float = 1280.0
const HAUTEUR_MONDE: float = 720.0

var _monde: Node2D
var _camera: CommandesDeCamera


func before_each() -> void:
	_monde = autofree(Node2D.new())
	_camera = CommandesDeCamera.new(_monde, LARGEUR_MONDE, HAUTEUR_MONDE)
	_camera.definir_la_zone(Rect2(0, 26, 640, 304))
	_camera.cadrer_au_depart()


## La vue entière tient dans la carte (à un cheveu près).
func _assert_vue_dans_la_carte() -> void:
	var vue := _camera.vue_du_monde()
	assert_true(vue.position.x >= -0.01 and vue.position.y >= -0.01, "la vue ne dépasse pas en haut à gauche : %s" % vue)
	assert_true(vue.end.x <= LARGEUR_MONDE + 0.01 and vue.end.y <= HAUTEUR_MONDE + 0.01, "la vue ne dépasse pas en bas à droite : %s" % vue)


func test_le_zoom_garde_sous_le_curseur_le_meme_point_de_la_carte() -> void:
	var curseur := Vector2(400, 150)
	var avant := _camera.ecran_vers_monde(curseur)
	_camera.a_la_molette(true, curseur)
	assert_gt(_camera.zoom(), Affichage.TAILLE_CASE_CONFORTABLE / Affichage.TAILLE_CASE, "la molette vers le haut rapproche")
	var apres := _camera.ecran_vers_monde(curseur)
	assert_almost_eq(apres.x, avant.x, 0.01)
	assert_almost_eq(apres.y, avant.y, 0.01)


func test_un_cran_avant_puis_arriere_revient_au_meme_zoom() -> void:
	var depart := _camera.zoom()
	_camera.a_la_molette(true, Vector2(300, 200))
	_camera.a_la_molette(false, Vector2(300, 200))
	assert_almost_eq(_camera.zoom(), depart, 0.0001)


func test_le_zoom_reste_entre_ses_limites() -> void:
	for i in 40:
		_camera.zoomer_au_milieu(true)
	assert_almost_eq(_camera.zoom(), Affichage.ZOOM_MAXIMUM, 0.0001, "on ne zoome pas au-delà du maximum")
	for i in 80:
		_camera.zoomer_au_milieu(false)
	# Au plus loin, la carte entière tient dans la zone.
	var vue := _camera.vue_du_monde()
	assert_true(vue.size.x >= LARGEUR_MONDE - 0.01 or vue.size.y >= HAUTEUR_MONDE - 0.01, "au plus loin, on voit toute la carte")


func test_la_vue_ne_sort_jamais_de_la_carte() -> void:
	_camera.deplacer_de(Vector2(100000, 100000))
	_assert_vue_dans_la_carte()
	_camera.deplacer_de(Vector2(-100000, -100000))
	_assert_vue_dans_la_carte()


func test_glisser_deplace_la_carte_avec_la_souris() -> void:
	var curseur := Vector2(300, 200)
	var sous_le_curseur := _camera.ecran_vers_monde(curseur)
	_camera.commencer_le_glisse(curseur)
	_camera.suivre_le_glisse(curseur + Vector2(-40, -30))
	assert_false(_camera.finir_le_glisse(), "un vrai glissé n'est pas un simple clic")
	# Le point de la carte qu'on a « attrapé » a suivi la souris.
	var apres := _camera.ecran_vers_monde(curseur + Vector2(-40, -30))
	assert_almost_eq(apres.x, sous_le_curseur.x, 0.01)
	assert_almost_eq(apres.y, sous_le_curseur.y, 0.01)


func test_un_tout_petit_mouvement_reste_un_clic() -> void:
	var avant := _camera.vue_du_monde()
	_camera.commencer_le_glisse(Vector2(300, 200))
	_camera.suivre_le_glisse(Vector2(303, 202))
	assert_true(_camera.finir_le_glisse(), "sous le seuil, c'est un clic (qui annule)")
	assert_eq(_camera.vue_du_monde(), avant, "la carte n'a pas bougé")


func test_les_raccourcis_existent_et_zqsd_marche_en_azerty() -> void:
	Raccourcis.installer()
	for action in [Raccourcis.GAUCHE, Raccourcis.DROITE, Raccourcis.HAUT, Raccourcis.BAS,
			Raccourcis.ZOOM_PLUS, Raccourcis.ZOOM_MOINS, Raccourcis.PAUSE, Raccourcis.VITESSE_1,
			Raccourcis.VITESSE_2, Raccourcis.ANNULER, Raccourcis.PLEIN_ECRAN, Raccourcis.RETOUR]:
		assert_true(InputMap.has_action(action), "action %s" % action)

	# La touche « Z » d'un AZERTY est à la place du « W » d'un QWERTY.
	var z_azerty := InputEventKey.new()
	z_azerty.physical_keycode = KEY_W
	z_azerty.keycode = KEY_Z
	z_azerty.pressed = true
	assert_true(z_azerty.is_action_pressed(Raccourcis.HAUT), "Z (AZERTY) monte la carte")
	assert_false(z_azerty.is_action_pressed(Raccourcis.RETOUR), "Z seul n'est pas Ctrl+Z")

	var ctrl_z := InputEventKey.new()
	ctrl_z.physical_keycode = KEY_W
	ctrl_z.keycode = KEY_Z
	ctrl_z.ctrl_pressed = true
	ctrl_z.pressed = true
	assert_true(ctrl_z.is_action_pressed(Raccourcis.RETOUR), "Ctrl+Z défait")


## Mission 2 (« Voir le Colosse ») : regarder un point à un zoom donné, sans jamais sortir de la carte.
func test_regarder_un_point_le_met_au_milieu_au_zoom_voulu() -> void:
	var milieu := Vector2(LARGEUR_MONDE / 2.0, HAUTEUR_MONDE / 2.0)
	_camera.regarder(milieu, 1.5)
	assert_almost_eq(_camera.zoom(), 1.5, 0.001)
	assert_almost_eq(_camera.centre_de_la_vue().x, milieu.x, 0.5)
	assert_almost_eq(_camera.centre_de_la_vue().y, milieu.y, 0.5)
	# Un point au bord : la vue s'arrête au bord de la carte.
	_camera.regarder(Vector2(-500, -500), 2.0)
	_assert_vue_dans_la_carte()
	# Un zoom hors limites est borné.
	_camera.regarder(milieu, 1000.0)
	assert_almost_eq(_camera.zoom(), Affichage.ZOOM_MAXIMUM, 0.001)
	assert_almost_eq(_camera.zoom_pour_voir(152.0, 1.0), clampf(304.0 / 152.0, 0.0, Affichage.ZOOM_MAXIMUM), 0.001)


## Mission 2 : un point à atteindre hors de la carte (le Colosse) peut être mis au milieu ; pas au-delà.
func test_le_point_a_atteindre_peut_etre_centre_mais_pas_depasse() -> void:
	var point := Vector2(-200.0, 100.0)
	_camera.point_a_atteindre = point
	_camera.regarder(point, 1.5)
	assert_almost_eq(_camera.centre_de_la_vue().x, point.x, 0.5, "le point hors de la carte est au milieu")
	assert_almost_eq(_camera.centre_de_la_vue().y, point.y, 0.5)
	_camera.regarder(point + Vector2(-500, 0), 1.5)
	assert_almost_eq(_camera.centre_de_la_vue().x, point.x, 0.5, "pas plus loin que le point")
	# Sans point à atteindre, la vue reste dans la carte.
	_camera.point_a_atteindre = Vector2.INF
	_camera.regarder(point, 1.5)
	_assert_vue_dans_la_carte()
