extends GutTest
## Tests de la carte (traduction de src/sim/carte.test.ts).
##
## Le test « refuse les coordonnées qui ne sont pas des nombres entiers » n'a
## pas été recopié : en GDScript typé, x et y sont forcément des entiers.


# ─── taille de la carte ───

## Nouvelles terres (REGLES.md, 23) : 64 × 64 depuis le 2026-12-01 (le cœur de 48 × 48 au milieu).
func test_fait_64_x_64_cases_comme_dans_regles() -> void:
	var carte := ReglesCarte.creer_carte_de_depart()

	assert_eq(carte.largeur, DonneesCarte.LARGEUR_CARTE)
	assert_eq(carte.hauteur, DonneesCarte.HAUTEUR_CARTE)
	assert_eq(carte.largeur, 64)
	assert_eq(carte.hauteur, 64)


func test_contient_une_case_par_position_soit_4096() -> void:
	var carte := ReglesCarte.creer_carte_de_depart()

	assert_eq(carte.cases.size(), 64 * 64)


# ─── lecture d'une case ───

# Petite carte de 3 × 2 pour que chaque case soit vérifiable à l'œil :
#   .~#
#   #.~
func _petite_carte() -> Carte:
	return ReglesCarte.creer_carte_depuis_dessin([".~#", "#.~"] as Array[String])


func test_lit_le_bon_terrain_a_chaque_position() -> void:
	var carte := _petite_carte()

	assert_eq(ReglesCarte.lire_terrain(carte, 0, 0), "herbe")
	assert_eq(ReglesCarte.lire_terrain(carte, 1, 0), "eau")
	assert_eq(ReglesCarte.lire_terrain(carte, 2, 0), "rocher")
	assert_eq(ReglesCarte.lire_terrain(carte, 0, 1), "rocher")
	assert_eq(ReglesCarte.lire_terrain(carte, 1, 1), "herbe")
	assert_eq(ReglesCarte.lire_terrain(carte, 2, 1), "eau")


func test_ne_confond_pas_x_et_y() -> void:
	# (2, 0) est un rocher, (0, 1) aussi, mais (0, 2) n'existe pas :
	# c'est ce qui trahirait une inversion.
	var carte := _petite_carte()

	assert_eq(ReglesCarte.lire_terrain(carte, 2, 0), "rocher")
	assert_null(ReglesCarte.lire_case(carte, 0, 2))
	assert_push_error("en dehors de la carte")


func test_rend_une_case_sans_batiment_au_depart() -> void:
	var carte := ReglesCarte.creer_carte_de_depart()

	assert_eq(ReglesCarte.lire_case(carte, 0, 0).batiment, Case.AUCUN_BATIMENT)
	assert_true(carte.cases.all(func(c: Case) -> bool: return c.batiment == Case.AUCUN_BATIMENT))


# ─── coordonnées hors carte ───

func test_accepte_les_quatre_coins() -> void:
	var carte := ReglesCarte.creer_carte_de_depart()

	assert_true(ReglesCarte.est_dans_la_carte(carte, 0, 0))
	assert_true(ReglesCarte.est_dans_la_carte(carte, 47, 0))
	assert_true(ReglesCarte.est_dans_la_carte(carte, 0, 47))
	assert_true(ReglesCarte.est_dans_la_carte(carte, 63, 63))


func test_refuse_une_case_juste_en_dehors_de_chaque_bord() -> void:
	var carte := ReglesCarte.creer_carte_de_depart()

	assert_false(ReglesCarte.est_dans_la_carte(carte, -1, 0))
	assert_false(ReglesCarte.est_dans_la_carte(carte, 0, -1))
	assert_false(ReglesCarte.est_dans_la_carte(carte, 64, 0))
	assert_false(ReglesCarte.est_dans_la_carte(carte, 0, 64))


func test_lire_case_signale_une_erreur_claire_en_dehors_de_la_carte() -> void:
	var carte := ReglesCarte.creer_carte_de_depart()

	assert_null(ReglesCarte.lire_case(carte, 64, 0))
	assert_push_error("La case (64, 0) est en dehors de la carte.")
	assert_null(ReglesCarte.lire_case(carte, -1, 5))
	assert_push_error("La case (-1, 5) est en dehors de la carte.")


# ─── carte de départ ───

func _terrains(carte: Carte) -> Array:
	return carte.cases.map(func(c: Case) -> String: return c.terrain)


func _rangee(carte: Carte, y: int) -> Array[String]:
	var rangee: Array[String] = []
	for x in carte.largeur:
		rangee.append(ReglesCarte.lire_terrain(carte, x, y))
	return rangee


func test_est_toujours_la_meme_elle_est_fixe() -> void:
	var premiere := ReglesCarte.creer_carte_de_depart()
	var seconde := ReglesCarte.creer_carte_de_depart()

	assert_eq(_terrains(seconde), _terrains(premiere))


func test_donne_deux_cartes_independantes() -> void:
	var premiere := ReglesCarte.creer_carte_de_depart()
	var seconde := ReglesCarte.creer_carte_de_depart()

	ReglesCarte.lire_case(premiere, 20, 20).batiment = "route"

	assert_eq(ReglesCarte.lire_case(seconde, 20, 20).batiment, Case.AUCUN_BATIMENT)


func test_contient_les_trois_terrains_dont_une_riviere_de_haut_en_bas() -> void:
	var carte := ReglesCarte.creer_carte_de_depart()
	var differents := {}
	for t in _terrains(carte):
		differents[t] = true

	assert_eq(differents.size(), 3)
	for t in ["herbe", "eau", "rocher"]:
		assert_has(differents, t)

	for y in carte.hauteur:
		assert_has(_rangee(carte, y), "eau", "la rangée %d n'a pas d'eau : la rivière ne traverse pas" % y)


func test_laisse_de_la_place_a_batir_des_deux_cotes_de_la_riviere() -> void:
	var carte := ReglesCarte.creer_carte_de_depart()

	for y in carte.hauteur:
		var rangee := _rangee(carte, y)
		var premiere_eau := rangee.find("eau")
		var derniere_eau := rangee.rfind("eau")

		assert_has(rangee.slice(0, premiere_eau), "herbe", "rangée %d, rive gauche" % y)
		assert_has(rangee.slice(derniere_eau + 1), "herbe", "rangée %d, rive droite" % y)


# ─── dessin de carte ───

func test_refuse_un_dessin_vide() -> void:
	assert_null(ReglesCarte.creer_carte_depuis_dessin([] as Array[String]))
	assert_push_error("vide")


func test_refuse_des_lignes_de_longueurs_differentes() -> void:
	assert_null(ReglesCarte.creer_carte_depuis_dessin(["...", ".."] as Array[String]))
	assert_push_error("même longueur")


func test_refuse_un_symbole_inconnu() -> void:
	assert_null(ReglesCarte.creer_carte_depuis_dessin(["..X"] as Array[String]))
	assert_push_error("Symbole inconnu")


# ─── terrains ───

func test_seule_l_herbe_est_constructible() -> void:
	assert_true(DonneesCarte.TERRAIN_CONSTRUCTIBLE["herbe"])
	assert_false(DonneesCarte.TERRAIN_CONSTRUCTIBLE["eau"])
	assert_false(DonneesCarte.TERRAIN_CONSTRUCTIBLE["rocher"])
