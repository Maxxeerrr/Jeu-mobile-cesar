extends GutTest
## Les âmes qui flânent sur les chemins (game/ames_errantes.gd) : un décor, mais il doit
## rester sur les chemins et suivre la population.

var ville: Ville
var ames: AmesErrantes


func before_each() -> void:
	ville = AidesDeTest.ville_neuve()
	ville.tresor = 1000000
	ames = AmesErrantes.new(ville)
	add_child_autofree(ames)


func _poser_des_chemins(nombre: int) -> Array[Vector2i]:
	var cases := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true).slice(0, nombre)
	for p in cases:
		ReglesVille.construire(ville, DonneesBatiments.BATIMENT_ROUTE, p.x, p.y)
	return cases


func _peupler(nombre_de_maisons: int) -> void:
	var cases := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true).slice(40, 40 + nombre_de_maisons)
	for p in cases:
		ReglesVille.construire(ville, "parcelle", p.x, p.y)
		ReglesCarte.lire_case(ville.carte, p.x, p.y).maison.niveau = "palais"


func test_sans_chemin_il_n_y_a_aucune_ame() -> void:
	_peupler(5)
	ames.rafraichir()
	assert_eq(ames.nombre_d_ames(), 0)


func test_sans_population_il_n_y_a_aucune_ame() -> void:
	_poser_des_chemins(10)
	ames.rafraichir()
	assert_eq(ames.nombre_d_ames(), 0)


func test_le_nombre_suit_la_population_et_a_un_plafond() -> void:
	_poser_des_chemins(10)
	_peupler(1) # 60 âmes de palais : 60 / 5 = 12
	ames.rafraichir()
	assert_eq(ames.nombre_d_ames(), ReglesMaisons.population(ville) / AmesErrantes.AMES_DE_LA_VILLE_PAR_LUEUR)
	_peupler(40)
	ames.rafraichir()
	assert_eq(ames.nombre_d_ames(), AmesErrantes.MAXIMUM)


func test_les_ames_restent_sur_les_chemins() -> void:
	var chemins := _poser_des_chemins(12)
	_peupler(3)
	ames.rafraichir()
	assert_gt(ames.nombre_d_ames(), 0)
	for i in 80:
		ames._process(0.4)
	for ame in ames._ames:
		assert_true(chemins.has(ame["depart"]), "départ hors chemin : %s" % ame["depart"])
		assert_true(chemins.has(ame["arrivee"]) or ame["arrivee"] == ame["depart"], "arrivée hors chemin : %s" % ame["arrivee"])


func test_quand_les_chemins_disparaissent_les_ames_aussi() -> void:
	var chemins := _poser_des_chemins(6)
	_peupler(3)
	ames.rafraichir()
	assert_gt(ames.nombre_d_ames(), 0)
	for p in chemins:
		ReglesVille.raser(ville, p.x, p.y)
	ames.rafraichir()
	assert_eq(ames.nombre_d_ames(), 0)


# ─── G1 : une traînée de fantôme ───

func test_une_ame_laisse_une_trainee_qui_ne_s_allonge_pas_sans_fin() -> void:
	_poser_des_chemins(20)
	_peupler(5)
	ames.rafraichir()
	assert_gt(ames.nombre_d_ames(), 0)
	for i in 40:
		ames._process(0.05)
	for ame in ames._ames:
		assert_between((ame["trainee"] as PackedVector2Array).size(), 1, AmesErrantes.LONGUEUR_DE_TRAINEE)


func test_la_trainee_suit_l_ame() -> void:
	_poser_des_chemins(20)
	_peupler(5)
	ames.rafraichir()
	for i in 40:
		ames._process(0.05)
	var ame: Dictionary = ames._ames[0]
	var trainee: PackedVector2Array = ame["trainee"]
	assert_ne(trainee[trainee.size() - 1], trainee[trainee.size() - 2], "l'habitant avance, sa traînée aussi")


func test_nuit3_le_plus_court_chemin_suit_les_chemins() -> void:
	var chemins := {}
	for x in range(0, 5):
		chemins[Vector2i(x, 0)] = true
	for y in range(0, 4):
		chemins[Vector2i(4, y)] = true
	var trajet := AmesErrantes.chemin_le_plus_court(chemins, Vector2i(0, 0), Vector2i(4, 3))
	assert_eq(trajet.size(), 8, "5 cases en x puis 3 en y")
	assert_eq(trajet[0], Vector2i(0, 0))
	assert_eq(trajet[-1], Vector2i(4, 3))
	for i in trajet.size() - 1:
		assert_eq((trajet[i + 1] - trajet[i]).abs().x + (trajet[i + 1] - trajet[i]).abs().y, 1, "pas à pas")
	assert_eq(AmesErrantes.chemin_le_plus_court(chemins, Vector2i(0, 0), Vector2i(9, 9)).size(), 0, "hors des chemins")
