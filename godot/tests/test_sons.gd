extends GutTest
## Les sons du jeu (game/sons.gd). La musique d'ambiance synthétisée (S14) est retirée à la
## demande de Max (2026-11-07) en attendant G5 ; les bruitages restent.


func test_aucune_musique_ne_joue() -> void:
	var sons := Sons.new()
	add_child_autofree(sons)
	assert_null(sons._musique, "plus de lecteur de musique")
	sons.basculer()
	sons.basculer()
	assert_null(sons._musique, "remettre le son ne relance pas de musique")


func test_les_bruitages_restent() -> void:
	var sons := Sons.new()
	add_child_autofree(sons)
	assert_true(sons._flux.has("pose"))
