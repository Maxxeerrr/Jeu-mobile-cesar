extends GutTest
## G1 « moins de cubes » : le masque du sol (game/masque_du_sol.gd), un pixel par case,
## que les shaders du sol et du fleuve agrandissent en bords organiques.

var ville: Ville


func before_each() -> void:
	ville = ReglesVille.creer_ville()
	ville.tresor = 100000


## Une case d'herbe libre dont la voisine de droite est aussi de l'herbe libre.
func _deux_cases_d_herbe() -> Array[Vector2i]:
	for p in AidesDeTest.positions_du_terrain(ville.carte, "herbe", true):
		var voisine: Vector2i = p + Vector2i(1, 0)
		if voisine.x < ville.carte.largeur and ReglesCarte.lire_case(ville.carte, voisine.x, voisine.y).terrain == "herbe" \
				and ReglesCarte.lire_case(ville.carte, voisine.x, voisine.y).batiment == Case.AUCUN_BATIMENT:
			return [p, voisine]
	return []


func test_le_masque_a_un_pixel_par_case() -> void:
	var m := MasqueDuSol.fabriquer(ville.carte)
	assert_eq(m.get_size(), Vector2i(ville.carte.largeur, ville.carte.hauteur))


func test_chemin_eau_et_terre_retournee_ont_chacun_leur_canal() -> void:
	var cases := _deux_cases_d_herbe()
	var route: Vector2i = cases[0]
	var parcelle: Vector2i = cases[1]
	assert_true(ReglesVille.construire(ville, DonneesBatiments.BATIMENT_ROUTE, route.x, route.y).ok)
	assert_true(ReglesVille.construire(ville, "parcelle", parcelle.x, parcelle.y).ok)
	var eau := AidesDeTest.premiere_case(ville.carte, DonneesCarte.TERRAIN_EAU)
	var herbe_nue := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true)[0]
	var m := MasqueDuSol.fabriquer(ville.carte)
	assert_eq(m.get_pixelv(route).r, 1.0)
	assert_eq(m.get_pixelv(route).b, 0.0)
	assert_eq(m.get_pixelv(eau).g, 1.0)
	assert_eq(m.get_pixelv(parcelle).b, 1.0)
	assert_eq(m.get_pixelv(herbe_nue), Color(0, 0, 0, 1))


func test_la_terre_retournee_disparait_quand_la_maison_depasse_l_abri() -> void:
	var p: Vector2i = _deux_cases_d_herbe()[0]
	assert_true(ReglesVille.construire(ville, "parcelle", p.x, p.y).ok)
	var c := ReglesCarte.lire_case(ville.carte, p.x, p.y)
	c.maison.niveau = "tente"
	assert_eq(MasqueDuSol.fabriquer(ville.carte).get_pixelv(p).b, 1.0)
	c.maison.niveau = "maison"
	assert_eq(MasqueDuSol.fabriquer(ville.carte).get_pixelv(p).b, 0.0)


func test_une_case_maudite_reste_de_la_terre_dans_le_masque() -> void:
	var p: Vector2i = _deux_cases_d_herbe()[0]
	ReglesCarte.lire_case(ville.carte, p.x, p.y).mois_d_inondation = 2
	assert_eq(MasqueDuSol.fabriquer(ville.carte).get_pixelv(p).g, 0.0)


func test_le_bruit_est_pret_tout_de_suite() -> void:
	var t := MasqueDuSol.bruit(64, 1)
	var image := t.get_image()
	assert_eq(image.get_size(), Vector2i(64, 64))
	# Pas une image vide : le bruit varie.
	assert_ne(image.get_pixel(3, 5), image.get_pixel(40, 21))


# ─── Deux chemins en diagonale ne se touchent pas (le jeu ne les relie pas) ───

## Un masque 4 × 4 vide, avec du chemin (rouge) sur ces cases.
func _masque_avec_chemins(cases: Array[Vector2i]) -> Image:
	var m := Image.create(4, 4, false, Image.FORMAT_RGBA8)
	m.fill(Color(0, 0, 0, 1))
	for p in cases:
		m.set_pixelv(p, Color(1, 0, 0, 1))
	return m


func test_deux_chemins_en_diagonale_ne_forment_pas_de_pont() -> void:
	var m := _masque_avec_chemins([Vector2i(1, 1), Vector2i(2, 2)])
	# Le coin partagé est le point (2, 2) en cases. Même avec le bruit le plus fort (+0,175),
	# on doit rester sous le seuil bas du sable (0,40).
	assert_lt(ShaderDuSol.valeur_du_chemin(m, Vector2(2.0, 2.0)) + 0.175, 0.40)
	# Le centre d'une case de chemin reste du sable franc.
	assert_gt(ShaderDuSol.valeur_du_chemin(m, Vector2(1.5, 1.5)), 0.6)


func test_deux_chemins_cote_a_cote_restent_relies() -> void:
	var m := _masque_avec_chemins([Vector2i(1, 1), Vector2i(2, 1)])
	# Entre les centres de deux cases voisines, le sable est continu.
	assert_almost_eq(ShaderDuSol.valeur_du_chemin(m, Vector2(2.0, 1.5)), 1.0, 0.001)
