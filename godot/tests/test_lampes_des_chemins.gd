extends GutTest
## Étape 1 (D6) : un chemin n'est éclairé que là où quelqu'un habite, c'est-à-dire quand une maison
## existe réellement à côté (pas une parcelle vide). Le décor est recalculé à chaque rafraîchissement :
## si la maison disparaît, la lampe disparaît avec elle.

var ville: Ville
const Y: int = 23 # 15 sur le cœur, décalé de 8 (nouvelles terres)


func before_each() -> void:
	ville = AidesDeTest.ville_neuve()
	ville.tresor = 1000000


func _route(x_debut: int, x_fin: int, y: int) -> void:
	for x in range(x_debut, x_fin):
		ReglesVille.construire(ville, DonneesBatiments.BATIMENT_ROUTE, x, y)


## Une habitation où vivent des âmes (une parcelle posée reste un terrain nu, sans habitant).
func _maison(x: int, y: int) -> void:
	ReglesVille.construire(ville, "parcelle", x, y)
	ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = "tente"


func _lampes() -> Array[Vector2i]:
	var liste: Array[Vector2i] = []
	var decor := DecorDeLaVille.calculer(ville.carte)
	for p: Vector2i in decor:
		if ReglesCarte.lire_case(ville.carte, p.x, p.y).batiment == DonneesBatiments.BATIMENT_ROUTE:
			liste.append(p)
	return liste


func test_un_chemin_sans_habitation_n_a_aucune_lampe() -> void:
	_route(21, 34, Y)
	assert_eq(_lampes().size(), 0)


func test_un_chemin_avec_une_maison_a_une_lampe_toutes_les_trois_cases() -> void:
	_route(21, 34, Y)
	_maison(26, Y + 1)
	assert_not_null(ReglesCarte.lire_case(ville.carte, 26, Y + 1).maison)
	var lampes := _lampes()
	assert_gt(lampes.size(), 0, "une maison à côté éclaire son chemin")
	for p in lampes:
		assert_eq((p.x + p.y) % DecorDeLaVille.PAS_DES_LAMPES_DE_CHEMIN, 0, "une lampe toutes les trois cases")
		assert_lte(absi(p.x - 26), 1, "seulement près de la maison")
		assert_lte(absi(p.y - (Y + 1)), 1)


func test_plusieurs_maisons_eclairent_plus_de_chemin() -> void:
	_route(21, 34, Y)
	_maison(23, Y + 1)
	var une := _lampes().size()
	for x in range(27, 33):
		_maison(x, Y - 1)
	assert_gt(_lampes().size(), une)


func test_une_maison_loin_du_chemin_n_eclaire_rien() -> void:
	_route(21, 34, Y)
	_maison(26, Y + 4)
	assert_eq(_lampes().size(), 0)


func test_un_terrain_nu_sans_ame_n_eclaire_pas() -> void:
	_route(21, 34, Y)
	ReglesVille.construire(ville, "parcelle", 26, Y + 1)
	assert_eq(ReglesCarte.lire_case(ville.carte, 26, Y + 1).maison.niveau, "parcelle")
	assert_eq(_lampes().size(), 0, "D6 : « habité » veut dire que des habitants y vivent")


func test_la_lampe_disparait_avec_la_maison() -> void:
	_route(21, 34, Y)
	_maison(26, Y + 1)
	assert_gt(_lampes().size(), 0)
	ReglesVille.demolir(ville, 26, Y + 1)
	assert_eq(_lampes().size(), 0, "plus de maison, plus de lampe")


func test_les_lanternes_au_hasard_ont_quitte_les_chemins_vides() -> void:
	_route(21, 34, Y)
	for nom in DecorDeLaVille.CHOIX_PAR_CATEGORIE["chemin"]:
		assert_false(DecorDeLaVille.ELEMENTS[nom]["lumiere"].a > 0.0, "%s éclaire : interdit sur un chemin sans habitation" % nom)


func test_les_lampes_sont_les_memes_a_chaque_calcul() -> void:
	_route(21, 34, Y)
	_maison(26, Y + 1)
	assert_eq(_lampes(), _lampes())
