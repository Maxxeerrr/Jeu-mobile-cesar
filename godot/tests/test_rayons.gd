extends GutTest
## Tests des rayons d'influence (traduction de src/sim/rayons.test.ts).
##
## Le test « une case décimale ne reçoit aucun service » n'a pas été recopié :
## en GDScript typé, x et y sont forcément des entiers.

const C := AidesDeTest.CENTRE_ESSAI
const COTE := AidesDeTest.COTE_ESSAI

var ville: Ville


func before_each() -> void:
	ville = AidesDeTest.ville_d_essai()


## Les bâtiments qui fournissent un service, avec leur propre rayon :
## [batiment, service, rayon].
static func fournisseurs() -> Array:
	var liste := []
	for id in DonneesBatiments.IDENTIFIANTS_BATIMENTS:
		var definition: Dictionary = DonneesBatiments.BATIMENTS[id]
		if definition["service"] != null and definition["rayon"] != null:
			liste.append([id, definition["service"], definition["rayon"]])
	return liste


func _couvert(service: String, x: int, y: int) -> bool:
	return ReglesRayons.est_couvert_par(ville, service, x, y)


func _construire(batiment: String, x: int, y: int) -> Resultat:
	return ReglesVille.construire(ville, batiment, x, y)


func _rayon(batiment: String) -> int:
	return DonneesBatiments.BATIMENTS[batiment]["rayon"]


func _service(batiment: String) -> Variant:
	return DonneesBatiments.BATIMENTS[batiment]["service"]


# ─── distance mesurée en carré ───

func test_compte_1_pour_une_case_en_diagonale() -> void:
	assert_eq(ReglesRayons.distance_en_cases(0, 0, 1, 1), 1)


func test_compte_le_plus_grand_des_deux_ecarts_pas_leur_somme() -> void:
	# En losange cette distance vaudrait 5 ; en carré elle vaut 3.
	assert_eq(ReglesRayons.distance_en_cases(0, 0, 3, 2), 3)


func test_vaut_0_sur_place_et_ne_depend_pas_du_sens() -> void:
	assert_eq(ReglesRayons.distance_en_cases(4, 9, 4, 9), 0)
	assert_eq(ReglesRayons.distance_en_cases(2, 1, 5, 7), ReglesRayons.distance_en_cases(5, 7, 2, 1))


# ─── chaque fournisseur, sur son propre rayon ───
# (les 5 vérifications du describe.each TypeScript, regroupées par bâtiment)

func test_chaque_fournisseur_respecte_son_rayon(params = use_parameters(fournisseurs())) -> void:
	ville = AidesDeTest.ville_d_essai()
	var batiment: String = params[0]
	var service: String = params[1]
	var rayon: int = params[2]
	var nom := "%s (fournit « %s », rayon %d)" % [batiment, service, rayon]
	_construire(batiment, C, C)

	# couvre sa propre case
	assert_true(_couvert(service, C, C), nom + " : sa propre case")

	# couvre une case pile à la limite de son rayon
	assert_true(_couvert(service, C + rayon, C), nom + " : limite à droite")
	assert_true(_couvert(service, C - rayon, C), nom + " : limite à gauche")
	assert_true(_couvert(service, C, C + rayon), nom + " : limite en bas")

	# ne couvre pas une case une de plus
	assert_false(_couvert(service, C + rayon + 1, C), nom + " : une de plus à droite")
	assert_false(_couvert(service, C, C + rayon + 1), nom + " : une de plus en bas")

	# couvre le coin en diagonale à son rayon (mesure en carré) : c'est ici que
	# carré et losange se séparent ; en losange, ce coin serait hors de portée.
	assert_true(_couvert(service, C + rayon, C + rayon), nom + " : coin en diagonale")

	# ne fournit que son propre service
	var couverture := ReglesRayons.services_qui_couvrent(ville, C, C)
	var autres := DonneesServices.SERVICES.filter(func(s: String) -> bool: return s != service and couverture[s])
	assert_eq(autres, [], nom + " : rien d'autre")


# ─── deux bâtiments pour le même service ───

func test_la_fontaine_porte_plus_loin_que_le_puits() -> void:
	assert_eq(_service("fontaine"), "eau")
	assert_eq(_service("puits"), "eau")
	assert_gt(_rayon("fontaine"), _rayon("puits"))


func test_chaque_batiment_est_juge_sur_son_rayon_pas_sur_celui_du_service() -> void:
	var rayon_puits := _rayon("puits")

	_construire("puits", C, C)
	assert_false(_couvert("eau", C + rayon_puits + 1, C))

	# Une fontaine au même endroit porte plus loin.
	ReglesVille.demolir(ville, C, C)
	_construire("fontaine", C, C)
	assert_true(_couvert("eau", C + rayon_puits + 1, C))


func test_l_arene_porte_plus_loin_que_le_theatre_le_grand_temple_que_le_temple() -> void:
	assert_gt(_rayon("arene"), _rayon("theatre"))
	assert_gt(_rayon("grandTemple"), _rayon("temple"))
	assert_eq(_service("arene"), _service("theatre"))
	assert_eq(_service("grandTemple"), _service("temple"))


func test_un_seul_des_deux_suffit() -> void:
	_construire("theatre", C, C)
	assert_true(_couvert("divertissement", C, C))

	ReglesVille.demolir(ville, C, C)
	assert_false(_couvert("divertissement", C, C))

	_construire("arene", C, C)
	assert_true(_couvert("divertissement", C, C))


# ─── la couverture suit les constructions et les démolitions ───

func test_une_case_non_couverte_le_devient_des_qu_on_batit_le_puits() -> void:
	assert_false(_couvert("eau", C, C))

	_construire("puits", C, C)

	assert_true(_couvert("eau", C, C))


func test_elle_retombe_des_qu_on_demolit_le_puits() -> void:
	_construire("puits", C, C)
	ReglesVille.demolir(ville, C, C)

	assert_false(_couvert("eau", C, C))


func test_un_deuxieme_puits_garde_la_case_couverte_quand_le_premier_tombe() -> void:
	_construire("puits", C, C)
	_construire("puits", C + 1, C)

	ReglesVille.demolir(ville, C, C)

	assert_true(_couvert("eau", C, C))


func test_un_batiment_refuse_ne_couvre_rien() -> void:
	ville.tresor = 0

	assert_false(_construire("puits", C, C).ok)
	assert_false(_couvert("eau", C, C))


# ─── plusieurs services à la fois ───

func test_additionne_les_services_des_batiments_poses() -> void:
	_construire("puits", C, C)
	_construire("temple", C + 1, C)

	assert_eq_deep(ReglesRayons.services_qui_couvrent(ville, C, C), {
		"eau": true,
		"nourriture": false,
		"religion": true,
		"divertissement": false,
		"hygiene": false,
		"education": false,
	})


func test_dit_ce_qui_manque() -> void:
	_construire("puits", C, C)

	assert_eq(ReglesRayons.services_manquants(ville, C, C),
		["nourriture", "religion", "divertissement", "hygiene", "education"] as Array[String])


func test_ne_manque_plus_rien_quand_tous_les_services_sont_fournis() -> void:
	# Un bâtiment par service, serrés autour de la case visée : à une case,
	# ils sont tous à portée, même le plus court rayon du jeu.
	var autour := [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1)]
	var liste := fournisseurs()

	for i in DonneesServices.SERVICES.size():
		var service := DonneesServices.SERVICES[i]
		var batiment: String = liste.filter(func(f: Array) -> bool: return f[1] == service)[0][0]
		var d: Vector2i = autour[i]

		assert_true(_construire(batiment, C + d.x, C + d.y).ok)

	assert_eq(ReglesRayons.services_manquants(ville, C, C), [] as Array[String])


# ─── cas limites ───

func test_une_case_hors_de_la_carte_ne_recoit_aucun_service() -> void:
	var rien := ReglesRayons.aucun_service()

	# Les puits sont posés dans les coins, pour que les cases testées juste
	# en dehors de la carte soient **à portée** : sans le contrôle des
	# limites, elles passeraient pour couvertes.
	_construire("puits", 0, 0)
	_construire("puits", COTE - 1, COTE - 1)

	assert_eq_deep(ReglesRayons.services_qui_couvrent(ville, -1, 0), rien)
	assert_eq_deep(ReglesRayons.services_qui_couvrent(ville, 0, -1), rien)
	assert_eq_deep(ReglesRayons.services_qui_couvrent(ville, COTE, COTE - 1), rien)
	assert_eq_deep(ReglesRayons.services_qui_couvrent(ville, COTE - 1, COTE), rien)


func test_les_rayons_sont_bien_ceux_de_regles() -> void:
	assert_eq(_rayon("puits"), 3)
	assert_eq(_rayon("fontaine"), 5)
	assert_eq(_rayon("marche"), 5)
	assert_eq(_rayon("temple"), 5)
	assert_eq(_rayon("grandTemple"), 8)
	assert_eq(_rayon("theatre"), 6)
	assert_eq(_rayon("arene"), 8)
	assert_eq(_rayon("thermes"), 4)
	assert_eq(_rayon("ecole"), 4)


func test_un_marche_ne_nourrit_personne_si_le_grenier_est_vide() -> void:
	_construire("marche", C, C)
	assert_true(_couvert("nourriture", C, C))

	ville.ble = 0

	assert_false(_couvert("nourriture", C, C))


func test_le_grenier_vide_ne_coupe_que_la_nourriture() -> void:
	_construire("puits", C, C)
	ville.ble = 0

	assert_true(_couvert("eau", C, C))


func test_une_ville_sans_aucun_batiment_ne_couvre_rien() -> void:
	assert_eq(ReglesRayons.services_manquants(ville, C, C), DonneesServices.SERVICES)
