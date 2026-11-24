extends GutTest
## Nuit 2 : le sol dessiné par le code (game/dessin_de_la_carte.gd), les sprites
## normalisés (outils/preparer_sprites.py) et les petits outils d'affichage.

var ville: Ville
var dessin: DessinDeLaCarte


func before_each() -> void:
	ville = AidesDeTest.ville_neuve()
	ville.tresor = 100000
	dessin = DessinDeLaCarte.new(ville)
	add_child_autofree(dessin)


func _premiere_case(terrain: String) -> Vector2i:
	return AidesDeTest.premiere_case(ville.carte, terrain)


func test_le_terrain_rocher_est_bien_un_terrain_du_jeu() -> void:
	assert_true(DonneesCarte.TERRAINS.has(Affichage.TERRAIN_ROCHER))


func test_chaque_sorte_de_sol_a_sa_classe() -> void:
	assert_eq(dessin._classe_du_sol(_premiere_case("herbe").x, _premiere_case("herbe").y), "herbe")
	assert_eq(dessin._classe_du_sol(_premiere_case("eau").x, _premiere_case("eau").y), DonneesCarte.TERRAIN_EAU)
	assert_eq(dessin._classe_du_sol(_premiere_case("rocher").x, _premiere_case("rocher").y), Affichage.TERRAIN_ROCHER)


func test_une_route_et_un_terrain_nu_sont_des_classes_a_part() -> void:
	var herbe := _premiere_case("herbe")
	var voisine := herbe + Vector2i(1, 0)
	assert_true(ReglesVille.construire(ville, DonneesBatiments.BATIMENT_ROUTE, herbe.x, herbe.y).ok)
	assert_true(ReglesVille.construire(ville, "parcelle", voisine.x, voisine.y).ok)
	dessin.rafraichir()
	assert_eq(dessin._classe_du_sol(herbe.x, herbe.y), DonneesBatiments.BATIMENT_ROUTE)
	assert_eq(dessin._classe_du_sol(voisine.x, voisine.y), DonneesMaisons.NIVEAU_LE_PLUS_BAS)


func test_un_batiment_debout_laisse_la_classe_du_terrain() -> void:
	var herbe := _premiere_case("herbe")
	assert_true(ReglesVille.construire(ville, "puits", herbe.x, herbe.y).ok)
	dessin.rafraichir()
	assert_eq(dessin._classe_du_sol(herbe.x, herbe.y), "herbe")


func test_un_jardin_maudit_reste_sur_la_terre_et_porte_la_malediction() -> void:
	# La malédiction du Passeur a remplacé le débordement : plus d'eau sur la case.
	var herbe := _premiere_case("herbe")
	ReglesVille.construire(ville, "ferme", herbe.x, herbe.y)
	var c := ReglesCarte.lire_case(ville.carte, herbe.x, herbe.y)
	c.mois_d_inondation = 2
	dessin.rafraichir()
	assert_eq(dessin._classe_du_sol(herbe.x, herbe.y), "herbe")
	assert_eq(dessin._cases_maudites, [herbe] as Array[Vector2i])
	assert_true(dessin.passeur.en_route(), "le Passeur paraît quand la malédiction tombe")
	c.mois_d_inondation = 0
	dessin.rafraichir()
	assert_eq(dessin._cases_maudites.size(), 0)


func test_hors_de_la_carte_la_classe_est_dehors() -> void:
	assert_eq(dessin._classe_du_sol(-1, 0), DessinDeLaCarte.CLASSE_DEHORS)
	assert_eq(dessin._classe_du_sol(0, ville.carte.hauteur), DessinDeLaCarte.CLASSE_DEHORS)


func test_les_sprites_ont_tous_la_largeur_visee_sauf_les_tours_limitees_par_la_hauteur() -> void:
	for nom in Affichage.IMAGES_DE_BATIMENTS:
		var image := Affichage.image(nom).get_image()
		var utilise := image.get_used_rect()
		var largeur := float(utilise.size.x) / float(image.get_width())
		var hauteur := float(utilise.size.y) / float(image.get_height())
		if hauteur >= 0.94:
			# Une tour haute est limitée par sa hauteur (95 % au plus) : plus étroite que la cible.
			assert_lte(largeur, Affichage.LARGEUR_BATIMENT_DANS_L_IMAGE + 0.03, "%s : trop large" % nom)
		else:
			assert_almost_eq(largeur, Affichage.LARGEUR_BATIMENT_DANS_L_IMAGE, 0.03, "%s : largeur normalisée" % nom)


func test_la_hauteur_visible_est_mesuree_et_mise_en_cache() -> void:
	var haut_temple := Affichage.haut_visible_du_sprite("temple")
	var haut_bassin := Affichage.haut_visible_du_sprite("bassin")
	assert_gt(haut_bassin, haut_temple, "un bassin est plus bas qu'un sanctuaire")
	assert_gte(haut_temple, 0.0)
	assert_lt(haut_bassin, 1.0)
	assert_eq(Affichage.haut_visible_du_sprite("temple"), haut_temple)
	assert_eq(Affichage.haut_visible_du_sprite(""), 0.5, "sans image : le milieu")


func test_la_fumee_d_un_bassin_monte_moins_haut_que_celle_d_un_sanctuaire() -> void:
	var herbe := _premiere_case("herbe")
	var voisine := herbe + Vector2i(2, 0)
	ReglesVille.construire(ville, "temple", herbe.x, herbe.y)
	ReglesVille.construire(ville, "bassin", voisine.x, voisine.y)
	var rect_temple := Affichage.rect_debout(herbe.x, herbe.y)
	var haut_temple: Vector2 = dessin.effets._haut_du_batiment(herbe)
	var haut_bassin: Vector2 = dessin.effets._haut_du_batiment(voisine)
	# Mesuré depuis le pied (le bas du sprite) : le bassin est plus bas.
	var pied_temple := rect_temple.end.y - haut_temple.y
	var pied_bassin := Affichage.rect_debout(voisine.x, voisine.y).end.y - haut_bassin.y
	assert_gt(pied_temple, pied_bassin)


func test_le_pluriel_des_ames() -> void:
	assert_eq(Affichage.ames(0), "0 habitant")
	assert_eq(Affichage.ames(1), "1 habitant")
	assert_eq(Affichage.ames(75), "75 habitants")


# ─── Le sol « cuit » dans des carreaux de texture (refaits seulement là où la carte change) ───

func _figer_les_cuissons() -> void:
	for vue in dessin.vues_du_sol():
		vue.render_target_update_mode = SubViewport.UPDATE_DISABLED
	dessin._vue_des_contours.render_target_update_mode = SubViewport.UPDATE_DISABLED


func _carreaux_recuits() -> int:
	var n := 0
	for vue in dessin.vues_du_sol():
		if vue.render_target_update_mode == SubViewport.UPDATE_ONCE:
			n += 1
	return n


func test_la_cuisson_est_refaite_quand_la_carte_change() -> void:
	dessin.rafraichir()
	var avant := dessin._classes.duplicate()
	assert_eq(dessin._classes_cuites, avant, "la première photo est cuite")
	var herbe := _premiere_case("herbe")
	ReglesVille.construire(ville, DonneesBatiments.BATIMENT_ROUTE, herbe.x, herbe.y)
	_figer_les_cuissons()
	dessin.rafraichir()
	assert_ne(dessin._classes_cuites, avant, "la route est dans la nouvelle cuisson")
	assert_gt(_carreaux_recuits(), 0, "on redessine le carreau de la route")


func test_seuls_les_carreaux_autour_du_changement_sont_recuits() -> void:
	dessin.rafraichir()
	var herbe := _premiere_case("herbe")
	ReglesVille.construire(ville, DonneesBatiments.BATIMENT_ROUTE, herbe.x, herbe.y)
	_figer_les_cuissons()
	dessin.rafraichir()
	var total := dessin.vues_du_sol().size()
	assert_eq(total, DessinDeLaCarte.CARREAUX_DU_SOL.x * DessinDeLaCarte.CARREAUX_DU_SOL.y)
	assert_lte(_carreaux_recuits(), 4, "une case ne touche que les carreaux voisins (au plus 4 à un coin)")
	assert_eq(dessin._vue_des_contours.render_target_update_mode, SubViewport.UPDATE_DISABLED, "les contours ne changent jamais")


func test_le_carreau_recuit_est_celui_de_la_case() -> void:
	dessin.rafraichir()
	var herbe := _premiere_case("herbe")
	ReglesVille.construire(ville, DonneesBatiments.BATIMENT_ROUTE, herbe.x, herbe.y)
	_figer_les_cuissons()
	dessin.rafraichir()
	var centre := Affichage.centre_sol(herbe.x, herbe.y)
	for carreau in dessin._carreaux_du_sol:
		if (carreau["zone"] as Rect2).has_point(centre):
			assert_eq((carreau["vue"] as SubViewport).render_target_update_mode, SubViewport.UPDATE_ONCE)


func test_la_cuisson_n_est_pas_refaite_si_rien_n_a_change() -> void:
	dessin.rafraichir()
	_figer_les_cuissons()
	dessin.rafraichir()
	assert_eq(_carreaux_recuits(), 0)
	assert_eq(dessin._vue_des_contours.render_target_update_mode, SubViewport.UPDATE_DISABLED)


func test_une_montee_de_niveau_recuit_son_carreau() -> void:
	var herbe := _premiere_case("herbe")
	ReglesVille.construire(ville, DonneesMaisons.BATIMENT_HABITATION, herbe.x, herbe.y)
	ReglesCarte.lire_case(ville.carte, herbe.x, herbe.y).maison.niveau = "tente"
	dessin.rafraichir()
	_figer_les_cuissons()
	ReglesCarte.lire_case(ville.carte, herbe.x, herbe.y).maison.niveau = "maison"
	dessin.rafraichir()
	assert_gt(_carreaux_recuits(), 0, "la terre retournée et la tache d'ancrage changent")


func test_poser_un_batiment_sur_de_l_herbe_refait_la_cuisson_pour_cacher_la_vegetation() -> void:
	dessin.rafraichir()
	var herbe := _premiere_case("herbe")
	ReglesVille.construire(ville, "puits", herbe.x, herbe.y)
	_figer_les_cuissons()
	dessin.rafraichir()
	assert_gt(_carreaux_recuits(), 0, "l'herbe sous le puits ne doit plus être dessinée")


func test_les_carreaux_couvrent_le_monde_au_facteur_voulu() -> void:
	var monde := Affichage.taille_du_monde(ville.carte.largeur, ville.carte.hauteur)
	var couvert := Rect2()
	for carreau in dessin._carreaux_du_sol:
		var zone: Rect2 = carreau["zone"]
		couvert = zone if couvert.size == Vector2.ZERO else couvert.merge(zone)
		var attendu := Vector2i((zone.grow(DessinDeLaCarte.MARGE_DES_CARREAUX).size * DessinDeLaCarte.FACTEUR_DE_LA_TEXTURE_DU_SOL).ceil())
		assert_eq((carreau["vue"] as SubViewport).size, attendu)
		assert_lte(attendu.x, 8192, "pas plus grand que la limite de texture des cartes graphiques courantes")
		assert_lte(attendu.y, 8192)
	assert_true(couvert.encloses(Rect2(Vector2.ZERO, monde)), "les carreaux couvrent tout le monde")


# ─── Les ressources en couleur dans la barre du haut ───

func test_le_texte_colore_perd_ses_balises_en_alerte() -> void:
	var texte := "An 1 · %s · %s" % [Affichage.coloree("100 or", Affichage.COULEUR_OBOLES), Affichage.coloree("5 habitants", Affichage.COULEUR_AMES)]
	assert_true(texte.contains("[color=#"))
	assert_eq(Affichage.sans_couleur(texte), "An 1 · 100 or · 5 habitants")
	assert_eq(Affichage.sans_couleur("rien à retirer"), "rien à retirer")


# ─── G1 : sol organique ───

func test_le_sol_se_recuit_quand_un_abri_devient_une_tombe_maison() -> void:
	var p := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true)[0]
	assert_true(ReglesVille.construire(ville, "parcelle", p.x, p.y).ok)
	var c := ReglesCarte.lire_case(ville.carte, p.x, p.y)
	c.maison.niveau = "tente"
	dessin.rafraichir()
	assert_eq(dessin._masque.get_pixelv(p).b, 1.0)
	_figer_les_cuissons()
	c.maison.niveau = "maison"
	dessin.rafraichir()
	assert_eq(dessin._masque.get_pixelv(p).b, 0.0, "plus de terre retournée sous une tombe-maison")
	assert_gt(_carreaux_recuits(), 0, "le sol est recuit")


func test_il_n_y_a_plus_de_joint_entre_les_cases() -> void:
	# Seul le bord de la carte garde son contour : 2 × (largeur + hauteur) segments.
	var p := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true)[0]
	assert_true(ReglesVille.construire(ville, DonneesBatiments.BATIMENT_ROUTE, p.x, p.y).ok)
	dessin.rafraichir()
	assert_eq(dessin._aretes_du_contour().size() / 2, 2 * (ville.carte.largeur + ville.carte.hauteur))


func test_le_contour_suit_le_bord_exterieur_de_la_carte() -> void:
	# Chaque segment a la carte d'un côté et le vide de l'autre (pas de trait à l'intérieur).
	var aretes := dessin._aretes_du_contour()
	var centre := (Affichage.losange(0, 0)[0] + Affichage.losange(ville.carte.largeur - 1, ville.carte.hauteur - 1)[2]) / 2.0
	for i in range(0, aretes.size(), 2):
		var milieu := (aretes[i] + aretes[i + 1]) / 2.0
		var vers_le_dehors := (milieu - centre).normalized()
		var dedans := Affichage.case_sous(milieu - vers_le_dehors)
		var dehors := Affichage.case_sous(milieu + vers_le_dehors)
		assert_true(dedans.x >= 0 and dedans.y >= 0 and dedans.x < ville.carte.largeur and dedans.y < ville.carte.hauteur, "segment %d : pas de carte dedans" % i)
		assert_false(dehors.x >= 0 and dehors.y >= 0 and dehors.x < ville.carte.largeur and dehors.y < ville.carte.hauteur, "segment %d : de la carte dehors" % i)


# ─── G1 : quadrillage pendant la pose, ancrage ───

func test_pas_de_quadrillage_sans_outil() -> void:
	dessin.case_visee = Vector2i(5, 5)
	dessin.outil_apercu = ""
	assert_false(dessin._quadrillage_visible())
	dessin.outil_apercu = "puits"
	assert_true(dessin._quadrillage_visible())
	dessin.case_visee = Vector2i(-1, -1)
	assert_false(dessin._quadrillage_visible())


func test_le_quadrillage_entoure_la_case_visee_et_s_estompe() -> void:
	var aretes := dessin.aretes_du_quadrillage(Vector2i(10, 10))
	var r := Affichage.RAYON_DU_QUADRILLAGE
	assert_gt(aretes.size(), 0)
	assert_lte(aretes.size(), (2 * r + 1) * (2 * r + 1) * 4)
	var plus_forte := 0.0
	for a in aretes:
		assert_between(float(a["force"]), 0.0, 1.0)
		plus_forte = maxf(plus_forte, a["force"])
	assert_almost_eq(plus_forte, 1.0, 0.001)


func test_le_quadrillage_s_arrete_au_bord_de_la_carte() -> void:
	var monde := Rect2(Vector2.ZERO, Affichage.taille_du_monde(ville.carte.largeur, ville.carte.hauteur))
	for a in dessin.aretes_du_quadrillage(Vector2i(0, 0)):
		assert_true(monde.grow(0.01).has_point(a["de"]) and monde.grow(0.01).has_point(a["a"]))
	# Au coin, il y a moins de cases qu'au milieu.
	assert_lt(dessin.aretes_du_quadrillage(Vector2i(0, 0)).size(), dessin.aretes_du_quadrillage(Vector2i(10, 10)).size())


func test_la_tache_d_ancrage_reste_autour_du_pied() -> void:
	var t := Affichage.tache_d_ancrage(Vector2(100, 50), 10.0, 7)
	assert_eq(t, Affichage.tache_d_ancrage(Vector2(100, 50), 10.0, 7), "toujours la même pour une case")
	assert_gte(t.size(), 8)
	for p in t:
		assert_lt(absf(p.x - 100.0), 11.01)
		assert_lt(absf(p.y - 50.0), 5.51)


func test_le_sol_se_recuit_quand_une_maison_grandit_pour_agrandir_sa_tache_de_terre() -> void:
	var p := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true)[0]
	assert_true(ReglesVille.construire(ville, "parcelle", p.x, p.y).ok)
	var c := ReglesCarte.lire_case(ville.carte, p.x, p.y)
	c.maison.niveau = "maison"
	dessin.rafraichir()
	_figer_les_cuissons()
	c.maison.niveau = "palais"
	dessin.rafraichir()
	assert_gt(_carreaux_recuits(), 0)


func test_le_quadrillage_reste_pendant_le_trace_d_une_serie() -> void:
	# En traçant un chemin au glissé, la case visée est effacée et l'aperçu passe en série :
	# la grille doit rester, centrée sur la dernière case de la série.
	dessin.case_visee = Vector2i(-1, -1)
	dessin.serie_posable = [Vector2i(5, 5), Vector2i(6, 5)]
	dessin.serie_refusee = [Vector2i(7, 5)]
	assert_true(dessin._quadrillage_visible())
	assert_eq(dessin._centre_du_quadrillage(), Vector2i(7, 5))


func test_les_ames_errantes_passent_derriere_les_batiments() -> void:
	# Elles flottent sur les chemins, au ras du sol : un bâtiment devant elles doit les cacher.
	assert_lt(dessin.ames.get_index(), dessin._batiments.get_index())


func test_le_fleuve_se_trouble_pendant_la_malediction_du_passeur() -> void:
	dessin.rafraichir()
	assert_eq(dessin._eau.material.get_shader_parameter("agitation"), 0.0)
	assert_false(dessin.ames_du_fleuve.agite)
	var p := AidesDeTest.positions_du_terrain(ville.carte, "herbe", true)[0]
	ReglesVille.construire(ville, "ferme", p.x, p.y)
	ReglesCarte.lire_case(ville.carte, p.x, p.y).mois_d_inondation = 2
	dessin.rafraichir()
	assert_eq(dessin._eau.material.get_shader_parameter("agitation"), 1.0)
	assert_true(dessin.ames_du_fleuve.agite)
