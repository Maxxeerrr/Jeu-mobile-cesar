extends GutTest
## Les âmes qui flânent sur les chemins (game/ames_errantes.gd) : un décor, mais il doit
## rester sur les chemins et suivre la population.

var ville: Ville
var ames: AmesErrantes


func before_each() -> void:
	ville = ReglesVille.creer_ville()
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
