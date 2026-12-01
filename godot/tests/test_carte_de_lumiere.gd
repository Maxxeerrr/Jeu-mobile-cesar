extends GutTest
## Étape 2 de la refonte visuelle (game/carte_de_lumiere.gd) : les quatre états d'une habitation
## (10_PALETTE_ET_ECLAIRAGE.md §4) et la carte de lumière qu'on en tire. Un décor : on lit la
## couverture des services calculée par la simulation, sans rien changer.

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_neuve()
	ville.tresor = 1000000


func _case(niveau: String) -> Case:
	var c := Case.new("herbe")
	c.batiment = "parcelle"
	c.maison = EtatMaison.new(niveau)
	return c


func _maison(x: int, y: int, niveau: String = "maison") -> void:
	if ReglesVille.construire(ville, "parcelle", x, y).ok:
		ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = niveau


func test_les_quatre_etats_suivent_le_nombre_de_services() -> void:
	assert_eq(CarteDeLumiere.etat_de(_case("parcelle"), 6), CarteDeLumiere.ETEINTE, "terrain nu : éteinte, même servie")
	assert_eq(CarteDeLumiere.etat_de(_case("tente"), 0), CarteDeLumiere.FROIDE)
	assert_eq(CarteDeLumiere.etat_de(_case("tente"), 1), CarteDeLumiere.FROIDE)
	assert_eq(CarteDeLumiere.etat_de(_case("maison"), 2), CarteDeLumiere.TIEDE)
	assert_eq(CarteDeLumiere.etat_de(_case("maison"), 3), CarteDeLumiere.TIEDE)
	assert_eq(CarteDeLumiere.etat_de(_case("villa"), 4), CarteDeLumiere.ALLUMEE)
	assert_eq(CarteDeLumiere.etat_de(_case("palais"), 6), CarteDeLumiere.ALLUMEE)


func test_une_case_sans_habitation_n_a_pas_d_etat() -> void:
	var c := Case.new("herbe")
	c.batiment = "puits"
	assert_eq(CarteDeLumiere.etat_de(c, 3), "")


func test_un_quartier_servi_est_plus_lumineux_qu_un_quartier_oublie() -> void:
	for x in range(20, 25):
		ReglesVille.construire(ville, "route", x, 23)
		ReglesVille.construire(ville, "route", x, 33)
		_maison(x, 24)
		_maison(x, 34)
	for p: Vector2i in [Vector2i(21, 25), Vector2i(23, 25)]:
		ReglesVille.construire(ville, "puits", p.x, p.y)
	ReglesVille.construire(ville, "petitAutel", 22, 22)
	ReglesVille.construire(ville, "bassin", 24, 25)
	var carte := CarteDeLumiere.calculer(ville)
	assert_eq(carte.etat(Vector2i(22, 24)), CarteDeLumiere.TIEDE, "eau + souvenir : 2 services")
	assert_eq(carte.etat(Vector2i(22, 34)), CarteDeLumiere.FROIDE, "aucun service")
	assert_gt(carte.lumiere_de(Vector2i(22, 24)), carte.lumiere_de(Vector2i(22, 34)) + 0.2)


func test_la_lumiere_reste_entre_0_et_1_et_la_lande_vide_est_noire() -> void:
	_maison(20, 20, "palais")
	var carte := CarteDeLumiere.calculer(ville)
	for v in carte.lumiere:
		assert_between(v, 0.0, 1.0)
	assert_eq(carte.lumiere_de(Vector2i(40, 5)), 0.0)
	assert_eq(carte.bati[5 * carte.largeur + 40], 0.0)


func test_un_chemin_qui_ne_dessert_personne_reste_dans_le_noir() -> void:
	for x in range(12, 20):
		ReglesVille.construire(ville, "route", x, 30)
	var carte := CarteDeLumiere.calculer(ville)
	assert_almost_eq(carte.lumiere_de(Vector2i(15, 30)), 0.0, 0.0001)
	assert_gt(carte.bati[30 * carte.largeur + 15], 0.0, "mais c'est du bâti")


func test_les_transitions_sont_douces() -> void:
	_maison(20, 20, "palais")
	for p: Vector2i in [Vector2i(19, 20), Vector2i(21, 20), Vector2i(20, 19), Vector2i(20, 21)]:
		ReglesVille.construire(ville, "puits", p.x, p.y)
	var carte := CarteDeLumiere.calculer(ville)
	assert_gt(carte.lumiere_de(Vector2i(23, 20)), 0.0, "la lumière déborde de quelques cases")
	assert_lt(carte.lumiere_de(Vector2i(23, 20)), carte.lumiere_de(Vector2i(20, 20)))


func test_l_image_a_un_pixel_par_case() -> void:
	var image := CarteDeLumiere.calculer(ville).image()
	assert_eq(image.get_width(), ville.carte.largeur)
	assert_eq(image.get_height(), ville.carte.hauteur)


func test_chaque_etat_a_sa_teinte_sa_lampe_et_sa_flaque() -> void:
	for etat in CarteDeLumiere.ETATS:
		assert_true(CarteDeLumiere.TEINTE_DE_L_ETAT.has(etat), etat)
		assert_true(CarteDeLumiere.LAMPE_DE_L_ETAT.has(etat), etat)
		assert_true(CarteDeLumiere.FLAQUE_DE_L_ETAT.has(etat), etat)
	# Plus une maison est servie, plus elle est claire et plus sa lampe brille.
	for i in range(1, CarteDeLumiere.ETATS.size()):
		var avant: String = CarteDeLumiere.ETATS[i - 1]
		var apres: String = CarteDeLumiere.ETATS[i]
		assert_gt((CarteDeLumiere.TEINTE_DE_L_ETAT[apres] as Color).get_luminance(), (CarteDeLumiere.TEINTE_DE_L_ETAT[avant] as Color).get_luminance())
		assert_gt((CarteDeLumiere.LAMPE_DE_L_ETAT[apres] as Color).a, (CarteDeLumiere.LAMPE_DE_L_ETAT[avant] as Color).a)
	# Une maison froide est plus bleue que rouge ; une allumée plus rouge que bleue.
	var froide: Color = CarteDeLumiere.TEINTE_DE_L_ETAT[CarteDeLumiere.FROIDE]
	var allumee: Color = CarteDeLumiere.TEINTE_DE_L_ETAT[CarteDeLumiere.ALLUMEE]
	assert_gt(froide.b, froide.r)
	assert_gt(allumee.r, allumee.b)


func test_le_dessin_allume_un_quartier_en_fondu_puis_le_fige() -> void:
	var dessin := DessinDeLaCarte.new(ville)
	add_child_autofree(dessin)
	assert_eq(dessin._melange_de_lumiere, 1.0, "au départ, rien à fondre")
	_maison(20, 20, "palais")
	for p: Vector2i in [Vector2i(19, 20), Vector2i(21, 20), Vector2i(20, 19), Vector2i(20, 21)]:
		ReglesVille.construire(ville, "puits", p.x, p.y)
	dessin.rafraichir()
	assert_eq(dessin._melange_de_lumiere, 0.0, "la lumière a changé : le fondu commence")
	dessin._process(CarteDeLumiere.DUREE_DU_FONDU / 2.0)
	assert_almost_eq(dessin._melange_de_lumiere, 0.5, 0.01)
	dessin._process(CarteDeLumiere.DUREE_DU_FONDU)
	assert_eq(dessin._melange_de_lumiere, 1.0)
	dessin.rafraichir()
	assert_eq(dessin._melange_de_lumiere, 1.0, "rien n'a changé : pas de nouveau fondu")


func test_une_maison_froide_est_teintee_de_froid_dans_le_dessin() -> void:
	ReglesVille.construire(ville, "route", 20, 21)
	_maison(20, 20, "tente")
	var dessin := DessinDeLaCarte.new(ville)
	add_child_autofree(dessin)
	assert_eq(dessin.lumiere.etat(Vector2i(20, 20)), CarteDeLumiere.FROIDE)
	var trouvee := false
	for f in dessin._dessin_des_batiments.fiches:
		if f.case_ == Vector2i(20, 20) and f.a_un_batiment:
			trouvee = true
			assert_eq(f.teinte, CarteDeLumiere.TEINTE_DE_L_ETAT[CarteDeLumiere.FROIDE])
	assert_true(trouvee, "la maison est dessinée")


func test_la_mini_carte_montre_les_maisons_froides_en_bleu() -> void:
	var c := _case("maison")
	var servie := MiniCarte.couleur_de_la_case(c, CarteDeLumiere.ALLUMEE)
	var froide := MiniCarte.couleur_de_la_case(c, CarteDeLumiere.FROIDE)
	var eteinte := MiniCarte.couleur_de_la_case(_case("parcelle"), CarteDeLumiere.ETEINTE)
	assert_eq(servie, MiniCarte.couleur_de_la_case(c), "une maison servie garde l'or de son rang")
	assert_gt(froide.b, froide.r, "une maison froide est bleue")
	assert_lt(eteinte.get_luminance(), MiniCarte.couleur_de_la_case(_case("parcelle")).get_luminance())


func test_le_decor_autour_d_une_maison_oubliee_n_a_aucune_lumiere() -> void:
	for etat in ["froide", "eteinte"]:
		for nom in DecorDeLaVille.CHOIX_SELON_L_ETAT[etat]:
			assert_eq((DecorDeLaVille.ELEMENTS[nom]["lumiere"] as Color).a, 0.0, "%s près d'une maison %s" % [nom, etat])
	for nom in DecorDeLaVille.JARDINS_SANS_LUMIERE:
		assert_eq((DecorDeLaVille.ELEMENTS[nom]["lumiere"] as Color).a, 0.0, nom)
	for etat in DecorDeLaVille.CHOIX_SELON_L_ETAT:
		for nom in DecorDeLaVille.CHOIX_SELON_L_ETAT[etat]:
			assert_true(DecorDeLaVille.ELEMENTS.has(nom), nom)


func test_dans_un_quartier_froid_le_decor_reste_eteint() -> void:
	for x in range(12, 24):
		ReglesVille.construire(ville, "route", x, 30)
		_maison(x, 31, "tente")
		_maison(x, 29, "tente")
	var carte := CarteDeLumiere.calculer(ville)
	var decor := DecorDeLaVille.calculer(ville.carte, carte.etats)
	var vus := 0
	for p: Vector2i in decor:
		if p.y < 27 or p.y > 33 or p.x < 11 or p.x > 24:
			continue
		var nom: String = decor[p]["nom"]
		if ReglesCarte.lire_case(ville.carte, p.x, p.y).batiment == DonneesBatiments.BATIMENT_ROUTE:
			continue  # la lampe du chemin habité (D6) reste : elle brûle bas (force_d_une_lampe_du_decor)
		var pres_d_une_maison := false
		for d: Vector2i in DecorDeLaVille.VOISINS:
			if ReglesCarte.est_dans_la_carte(ville.carte, p.x + d.x, p.y + d.y) \
					and ReglesCarte.lire_case(ville.carte, p.x + d.x, p.y + d.y).maison != null:
				pres_d_une_maison = true
		if not pres_d_une_maison:
			continue  # un « lieu » de la lande voisin, sans rapport avec le quartier
		vus += 1
		assert_eq((DecorDeLaVille.ELEMENTS[nom]["lumiere"] as Color).a, 0.0, "%s à %s" % [nom, p])
	assert_gt(vus, 0, "il y a du décor autour du quartier")


func test_seules_les_maisons_allumees_ont_un_foyer_qui_fume() -> void:
	for x in range(12, 30):
		ReglesVille.construire(ville, "route", x, 20)
		_maison(x, 21, "villa")
		_maison(x, 30, "villa")
	for x in range(12, 30, 2):
		ReglesVille.construire(ville, "puits", x, 22)
		ReglesVille.construire(ville, "petitAutel", x + 1, 22)
	for x in range(12, 30, 5):
		ReglesVille.construire(ville, "odeon", x, 19)
		ReglesVille.construire(ville, "ecole", x + 2, 19)
	var carte := CarteDeLumiere.calculer(ville)
	var foyers := 0
	for s in Fumees.sources_de(ville, carte.etats):
		if s["sorte"] != "foyer":
			continue
		foyers += 1
		var p := Affichage.case_sous(s["haut"] + Vector2(0, 30))
		assert_ne(carte.etat(Vector2i(roundi(p.x), roundi(p.y))), CarteDeLumiere.FROIDE)
	var allumees := carte.etats.values().count(CarteDeLumiere.ALLUMEE)
	assert_gt(allumees, 0)
	assert_gt(foyers, 0, "des maisons allumées fument")
	assert_lt(foyers, allumees, "mais pas toutes")
	assert_eq(Fumees.sources_de(ville).filter(func(s: Dictionary) -> bool: return s["sorte"] == "foyer").size(), 0,
			"sans carte de lumière, aucun foyer")


func test_dans_un_quartier_froid_les_lampes_ne_sont_que_des_braises() -> void:
	for x in range(12, 24):
		ReglesVille.construire(ville, "route", x, 30)
		_maison(x, 31, "tente")
		_maison(x, 29, "tente")
	var carte := CarteDeLumiere.calculer(ville)
	assert_lt(carte.force_d_une_lampe_du_decor(Vector2i(18, 30)), 0.3)
	assert_eq(carte.force_d_une_lampe_du_decor(Vector2i(40, 5)), CarteDeLumiere.FORCE_D_UNE_LAMPE_SAUVAGE, "loin de la ville, une lueur discrète")
	assert_gt(CarteDeLumiere.FORCE_D_UNE_LAMPE_SAUVAGE, carte.force_d_une_lampe_du_decor(Vector2i(18, 30)), "mais plus vive qu'un quartier oublié")


func test_une_maison_allumee_seule_n_est_pas_traitee_comme_un_quartier_froid() -> void:
	ReglesVille.construire(ville, "route", 20, 21)
	_maison(20, 20, "palais")
	for p: Vector2i in [Vector2i(19, 20), Vector2i(21, 20), Vector2i(20, 19), Vector2i(19, 19)]:
		ReglesVille.construire(ville, "puits", p.x, p.y)
	ReglesVille.construire(ville, "petitAutel", 21, 19)
	ReglesVille.construire(ville, "odeon", 19, 21)
	ReglesVille.construire(ville, "ecole", 21, 21)
	var carte := CarteDeLumiere.calculer(ville)
	assert_eq(carte.etat(Vector2i(20, 20)), CarteDeLumiere.ALLUMEE)
	assert_eq(carte.force_d_une_lampe_du_decor(Vector2i(20, 22)), 1.0, "ses lampes brûlent pleinement")


func test_les_lucioles_se_rassemblent_sur_les_quartiers_eclaires() -> void:
	var dessin := DessinDeLaCarte.new(ville)
	add_child_autofree(dessin)
	var avant: int = dessin._lucioles.amount
	var points_avant: int = dessin._lucioles.emission_points.size()
	for x in range(14, 26):
		ReglesVille.construire(ville, "route", x, 20)
		_maison(x, 21, "villa")
		_maison(x, 19, "villa")
	for x in range(14, 26, 3):
		ReglesVille.construire(ville, "puits", x, 22)
		ReglesVille.construire(ville, "petitAutel", x + 1, 22)
		ReglesVille.construire(ville, "odeon", x, 18)
		ReglesVille.construire(ville, "ecole", x + 1, 18)
	dessin.rafraichir()
	assert_gt(dessin._lucioles.amount, avant, "une ville éclairée attire plus d'habitants")
	assert_gt(dessin._lucioles.emission_points.size(), points_avant)
	assert_lte(dessin._lucioles.amount, DessinDeLaCarte.LUCIOLES_AU_PLUS)


## Le calque des bâtiments reconnaît l'état d'une maison à sa teinte (CODE_DES_FENETRES) : ces
## seuils doivent rester vrais si l'on change une couleur.
func test_la_teinte_suffit_a_reconnaitre_les_fenetres_a_rallumer_ou_eteindre() -> void:
	var chaud := func(c: Color) -> bool: return c.r - c.b >= 0.135
	var froid := func(c: Color) -> bool: return c.b - c.r >= 0.16 and maxf(c.r, maxf(c.g, c.b)) >= 0.58
	var sombre := func(c: Color) -> bool: return maxf(c.r, maxf(c.g, c.b)) <= 0.53
	var neutre := func(c: Color) -> bool: return c.r - c.b <= 0.115 and c.b - c.r <= 0.1 and maxf(c.r, maxf(c.g, c.b)) >= 0.62
	assert_true(chaud.call(CarteDeLumiere.TEINTE_DE_L_ETAT[CarteDeLumiere.ALLUMEE]))
	assert_true(chaud.call(CarteDeLumiere.TEINTE_DE_L_ETAT[CarteDeLumiere.TIEDE]))
	assert_true(froid.call(CarteDeLumiere.TEINTE_DE_L_ETAT[CarteDeLumiere.FROIDE]))
	assert_true(sombre.call(CarteDeLumiere.TEINTE_DE_L_ETAT[CarteDeLumiere.ETEINTE]), "éteinte : plus aucune lumière")
	assert_true(sombre.call(Color(0.5, 0.5, 0.52)), "un bâtiment à l'arrêt (gris) : fenêtres éteintes")
	# Un service garde ses fenêtres turquoise : sa teinte (reflet de sa lampe) reste neutre.
	for categorie in ["vivres", "sante", "culture", "securite"]:
		var teinte := Color.WHITE.lerp(Affichage.COULEUR_DE_CATEGORIE[categorie], BatimentsDeLaCarte.REFLET_DE_LA_LAMPE)
		assert_true(neutre.call(teinte), categorie)


func test_une_maison_qui_devient_servie_passe_du_froid_au_chaud_en_fondu() -> void:
	ReglesVille.construire(ville, "route", 20, 21)
	_maison(20, 20, "villa")
	var dessin := DessinDeLaCarte.new(ville)
	add_child_autofree(dessin)
	var fiche := func() -> BatimentsDeLaCarte.Fiche:
		for f in dessin._dessin_des_batiments.fiches:
			if f.case_ == Vector2i(20, 20) and f.a_un_batiment:
				return f
		return null
	assert_eq((fiche.call() as BatimentsDeLaCarte.Fiche).teinte, CarteDeLumiere.TEINTE_DE_L_ETAT[CarteDeLumiere.FROIDE])
	for p: Vector2i in [Vector2i(19, 20), Vector2i(21, 20), Vector2i(19, 19)]:
		ReglesVille.construire(ville, "puits", p.x, p.y)
	ReglesVille.construire(ville, "petitAutel", 20, 19)
	ReglesVille.construire(ville, "odeon", 21, 19)
	ReglesVille.construire(ville, "ecole", 19, 21)
	dessin.rafraichir()
	var f: BatimentsDeLaCarte.Fiche = fiche.call()
	assert_eq(dessin.lumiere.etat(Vector2i(20, 20)), CarteDeLumiere.ALLUMEE)
	assert_eq(f.teinte_avant, CarteDeLumiere.TEINTE_DE_L_ETAT[CarteDeLumiere.FROIDE], "le fondu part du froid")
	assert_eq(f.teinte, CarteDeLumiere.TEINTE_DE_L_ETAT[CarteDeLumiere.ALLUMEE], "et va vers le chaud")
	assert_eq(dessin._dessin_des_batiments.melange, 0.0)
	dessin._process(CarteDeLumiere.DUREE_DU_FONDU * 2.0)
	assert_eq(dessin._dessin_des_batiments.melange, 1.0)


func test_le_decor_d_un_quartier_oublie_prend_le_froid() -> void:
	for x in range(12, 24):
		ReglesVille.construire(ville, "route", x, 30)
		_maison(x, 31, "tente")
		_maison(x, 29, "tente")
	var carte := CarteDeLumiere.calculer(ville)
	var froid := carte.teinte_du_decor(Vector2i(18, 30))
	assert_gt(froid.b, froid.r, "un banc d'un quartier oublié est bleui")
	assert_eq(carte.teinte_du_decor(Vector2i(40, 5)), Color.WHITE, "loin de la ville, rien ne change")


func test_les_pelerins_partent_des_maisons_qui_vivent() -> void:
	# Un quartier servi au nord, un quartier oublié au sud, sur le même chemin.
	for y in range(14, 34):
		ReglesVille.construire(ville, "route", 20, y)
	for y in range(14, 20):
		_maison(21, y, "villa")
	for y in range(28, 34):
		_maison(21, y, "tente")
	for p: Vector2i in [Vector2i(19, 15), Vector2i(19, 17)]:
		ReglesVille.construire(ville, "puits", p.x, p.y)
	ReglesVille.construire(ville, "petitAutel", 22, 16)
	ReglesVille.construire(ville, "odeon", 22, 18)
	ReglesVille.construire(ville, "ecole", 19, 19)
	var ames := AmesErrantes.new(ville)
	add_child_autofree(ames)
	ames.lumiere = CarteDeLumiere.calculer(ville)
	ames.rafraichir()
	assert_gt(ames._portes_des_maisons.size(), 0)
	for porte: Vector2i in ames._portes_des_maisons:
		assert_lt(porte.y, 24, "aucun pèlerin ne part du quartier oublié")
