extends RefCounted
## Instruments de mesure du joueur automatique (outil d'équilibrage, pas une partie du jeu).
## Ils ne changent rien à la ville : ils lisent son état et le rapport de chaque mois, et font
## le bilan de chaque année. Servent à chiffrer les décrets du Roi avant de les écrire dans
## REGLES.md (session du 2026-11-12).
##
## Utilisés par `simuler_partie_prudente.gd -- --mesures`.

## Les bâtiments de vivres, et la distance en dessous de laquelle une habitation est « près ».
const VIVRES: Array[String] = ["ferme", "grenier", "marche"]
const DISTANCE_DES_VIVRES: int = 3
const JARDIN: String = "ferme"

## Ce qu'on additionne mois après mois.
const SOMMES: Array[String] = ["impots", "entretien", "sacrifice", "construction", "feux", "eteints",
	"eteints_en_trop", "brules", "eboulements", "offrandes_perdues", "mois_de_disette",
	"mois", "impots_6", "impots_8", "impots_10", "produites", "consommees", "vendues", "entretien_des_services"]

## La portée d'un marché sous l'Édit des Bonnes Odeurs (proposition V3).
const PORTEE_DU_MARCHE_SOUS_L_EDIT: int = 8
const DISTANCE_DU_BON_AIR: int = 2


static func nouvelle_annee(ville: Ville) -> Dictionary:
	var a := {"ames_debut": ReglesMaisons.population(ville), "mecontentement_max": 0, "arret_max": 0}
	for cle in SOMMES:
		a[cle] = 0
	return a


## À appeler après chaque mois. `depense` : ce que le joueur a dépensé en constructions ce mois-ci.
static func noter_le_mois(a: Dictionary, ville: Ville, rapport: Dictionary, depense: int) -> void:
	var imprevus: Dictionary = rapport["imprevus"]
	a["impots"] += int(rapport["impots"])
	a["mois"] += 1
	for limite: int in [6, 8, 10]:
		if a["mois"] <= limite:
			a["impots_%d" % limite] += int(rapport["impots"])
	a["produites"] += int(rapport["ble_produit"])
	a["consommees"] += int(rapport["ble_consomme"])
	a["vendues"] += int(rapport["ble_perdu"])
	for c in ville.carte.cases:
		if c.batiment != Case.AUCUN_BATIMENT and c.maison == null and DonneesBatiments.BATIMENTS[c.batiment]["service"] != null:
			a["entretien_des_services"] += int(DonneesBatiments.BATIMENTS[c.batiment]["entretien"])
	a["entretien"] += int(rapport["entretien"])
	a["sacrifice"] += int(rapport["tribut"]) + int(rapport.get("amende", 0))
	a["construction"] += depense
	a["feux"] += imprevus["nouveaux_feux"].size()
	a["eteints"] += imprevus["feux_eteints"].size()
	a["eteints_en_trop"] += _eteints_en_trop(ville, imprevus["feux_eteints"])
	a["brules"] += imprevus["batiments_brules"].size()
	a["eboulements"] += imprevus["effondrements"].size()
	a["offrandes_perdues"] += int(rapport["ble_perdu"])
	a["mois_de_disette"] += 1 if rapport["famine"] else 0
	a["mecontentement_max"] = maxi(a["mecontentement_max"], ville.mecontentement)
	a["arret_max"] = maxi(a["arret_max"], int(rapport["travail"]["batiments_a_l_arret"]))


## Si un poste de gardiens n'éteignait qu'une flamme par mois : combien de flammes éteintes ce
## mois-ci n'auraient trouvé aucun poste libre (chaque flamme prend le premier poste à portée).
static func _eteints_en_trop(ville: Ville, eteints: Array) -> int:
	if eteints.size() < 2:
		return 0
	var rayon: int = DonneesBatiments.BATIMENTS[DonneesBatiments.BATIMENT_VIGILES]["rayon"]
	var carte := ville.carte
	var postes: Array[Vector2i] = []
	for index in carte.cases.size():
		var c := carte.cases[index]
		if c.batiment == DonneesBatiments.BATIMENT_VIGILES and not c.est_a_l_arret():
			postes.append(Vector2i(index % carte.largeur, index / carte.largeur))
	var pris := {}
	var en_trop := 0
	for feu: Vector2i in eteints:
		var trouve := false
		for poste in postes:
			if not pris.has(poste) and ReglesRayons.est_dans_le_rayon(poste.x, poste.y, feu.x, feu.y, rayon):
				pris[poste] = true
				trouve = true
				break
		if not trouve:
			en_trop += 1
	return en_trop


## À appeler à la fin du mois 12 : ajoute la photo de la ville aux sommes de l'année.
static func fin_d_annee(a: Dictionary, ville: Ville) -> Dictionary:
	var carte := ville.carte
	var travail := ReglesMainDOeuvre.bilan(ville)
	var m := a.duplicate()
	m["ames"] = ReglesMaisons.population(ville)
	m["tresor"] = ville.tresor
	m["mecontentement"] = ville.mecontentement
	m["travailleurs"] = int(travail["disponibles"])
	m["travailleurs_utilises"] = int(travail["utilises"])
	m["offrandes"] = ville.ble
	m["stockage"] = ReglesVille.capacite_de_stockage(ville)
	m["production"] = ReglesTemps.production_du_mois(ville)
	m["consommation"] = ReglesTemps.consommation_du_mois(ville)

	var vivres: Array[Vector2i] = []
	var jardins := 0
	var jardins_de_berge := 0
	var postes := 0
	var vieux := 0
	var poses := 0
	var batiments := 0
	var terres_libres := 0
	for index in carte.cases.size():
		var c := carte.cases[index]
		var x := index % carte.largeur
		var y := index / carte.largeur
		if c.batiment == Case.AUCUN_BATIMENT:
			if ReglesVille._peut_poser(ville, x, y).ok:
				terres_libres += 1
			continue
		if c.batiment == DonneesBatiments.BATIMENT_ROUTE or c.maison != null:
			continue
		batiments += 1
		if c.age <= DonneesTemps.MOIS_PAR_AN:
			poses += 1
		if ReglesImprevus.est_vieux(c):
			vieux += 1
		if c.batiment == DonneesBatiments.BATIMENT_VIGILES:
			postes += 1
		if VIVRES.has(c.batiment):
			vivres.append(Vector2i(x, y))
		if c.batiment == JARDIN:
			jardins += 1
			if ReglesImprevus.au_bord_de_l_eau(ville, x, y):
				jardins_de_berge += 1
	m["jardins"] = jardins
	m["jardins_de_berge"] = jardins_de_berge
	m["postes"] = postes
	m["vieux"] = vieux
	m["poses"] = poses
	m["batiments"] = batiments
	m["terres_libres"] = terres_libres

	# Les habitations occupées : combien d'abris de brume, combien « loin des vivres ».
	var pres := {}
	for v in vivres:
		for dy in range(-DISTANCE_DES_VIVRES, DISTANCE_DES_VIVRES + 1):
			for dx in range(-DISTANCE_DES_VIVRES, DISTANCE_DES_VIVRES + 1):
				pres[Vector2i(v.x + dx, v.y + dy)] = true
	# La même chose à 2 cases, et le nombre de marchés (pour l'Édit des Bonnes Odeurs).
	var tout_pres := {}
	var marches := 0
	for v in vivres:
		if carte.cases[v.y * carte.largeur + v.x].batiment == "marche":
			marches += 1
		for dy in range(-2, 3):
			for dx in range(-2, 3):
				tout_pres[Vector2i(v.x + dx, v.y + dy)] = true
	var habitations := 0
	var abris := 0
	var loin := 0
	var loin_a_2 := 0
	var hautes := 0
	var palais := 0
	var maisons: Array[Vector2i] = []
	for h in ReglesMecontentement.habitations_occupees(ville):
		habitations += 1
		maisons.append(Vector2i(h["x"], h["y"]))
		var niveau: String = (h["etat"] as EtatMaison).niveau
		if niveau == "palais":
			palais += 1
		if niveau == "tente":
			abris += 1
		if niveau == "domus" or niveau == "palais":
			hautes += 1
		if not pres.has(Vector2i(h["x"], h["y"])):
			loin += 1
		if not tout_pres.has(Vector2i(h["x"], h["y"])):
			loin_a_2 += 1
	m["loin_a_2"] = loin_a_2
	m["marches"] = marches
	m["hautes"] = hautes
	m["palais"] = palais
	m["bon_air_possible"] = _bon_air_apres_eclaircie(ville, vivres, maisons)
	m["habitations"] = habitations
	m["abris"] = abris
	m["loin"] = loin
	return m


static func _marquer(cases: Dictionary, centre: Vector2i, distance: int) -> void:
	for dy in range(-distance, distance + 1):
		for dx in range(-distance, distance + 1):
			cases[Vector2i(centre.x + dx, centre.y + dy)] = true


## Sous l'Édit des Bonnes Odeurs, un marché porte plus loin : combien d'habitations seraient
## « au bon air » si le joueur ne gardait que les marchés nécessaires (sans en déplacer aucun) ?
## On garde, un par un, le marché qui nourrit le plus d'habitations pas encore servies.
static func _bon_air_apres_eclaircie(ville: Ville, vivres: Array[Vector2i], maisons: Array[Vector2i]) -> int:
	var carte := ville.carte
	var marches: Array[Vector2i] = []
	var odeurs := {}
	for v in vivres:
		if carte.cases[v.y * carte.largeur + v.x].batiment == "marche":
			marches.append(v)
		else:
			_marquer(odeurs, v, DISTANCE_DU_BON_AIR)
	var a_nourrir := {}
	for h in maisons:
		for mq in marches:
			if ReglesRayons.est_dans_le_rayon(mq.x, mq.y, h.x, h.y, PORTEE_DU_MARCHE_SOUS_L_EDIT):
				a_nourrir[h] = true
				break
	while not a_nourrir.is_empty():
		var meilleur := Vector2i(-1, -1)
		var meilleur_compte := 0
		for mq in marches:
			var compte := 0
			for h: Vector2i in a_nourrir:
				if ReglesRayons.est_dans_le_rayon(mq.x, mq.y, h.x, h.y, PORTEE_DU_MARCHE_SOUS_L_EDIT):
					compte += 1
			if compte > meilleur_compte:
				meilleur_compte = compte
				meilleur = mq
		if meilleur_compte == 0:
			break
		_marquer(odeurs, meilleur, DISTANCE_DU_BON_AIR)
		for h: Vector2i in a_nourrir.keys():
			if ReglesRayons.est_dans_le_rayon(meilleur.x, meilleur.y, h.x, h.y, PORTEE_DU_MARCHE_SOUS_L_EDIT):
				a_nourrir.erase(h)
	var au_bon_air := 0
	for h in maisons:
		if not odeurs.has(h):
			au_bon_air += 1
	return au_bon_air


## Les cases où l'on peut bâtir et qui touchent le fleuve par un côté (un jardin y produit plus).
static func berges_constructibles(ville: Ville) -> int:
	var total := 0
	for y in ville.carte.hauteur:
		for x in ville.carte.largeur:
			if ReglesVille._peut_poser(ville, x, y).ok and ReglesImprevus.au_bord_de_l_eau(ville, x, y):
				total += 1
	return total


static func _mediane(par_an: Dictionary, an: int, cle: String) -> int:
	var valeurs: Array = []
	for m: Dictionary in par_an.get(an, []):
		valeurs.append(int(m[cle]))
	if valeurs.is_empty():
		return 0
	valeurs.sort()
	return valeurs[valeurs.size() / 2]


static func _pourcent(part: int, total: int) -> int:
	return 0 if total <= 0 else roundi(100.0 * part / total)


## Affiche les médianes de chaque année. `par_an` : { an: [mesures de chaque partie] }.
static func afficher(par_an: Dictionary, berges: int) -> void:
	var ans: Array = par_an.keys()
	ans.sort()
	print("")
	print("Cases de berge constructibles sur la carte vide : %d" % berges)
	print("")
	print("ARGENT (médianes ; « recensement » = +50 % d'impôt moins 6 oboles par âme de plus au sacrifice)")
	print("an | ames debut>fin | impots | entretien | sacrifice | construction | tresor fin | recensement")
	for an: int in ans:
		var med := func(cle: String) -> int: return _mediane(par_an, an, cle)
		print("%2d | %6d>%6d | %7d | %7d | %7d | %8d | %8d | %8d" % [an, med.call("ames_debut"), med.call("ames"),
			med.call("impots"), med.call("entretien"), med.call("sacrifice"), med.call("construction"), med.call("tresor"),
			med.call("impots") / 2 - 6 * med.call("ames")])
	print("")
	print("TRAVAIL ET VIVRES (au mois 12 ; « si jeune » = offrandes par an au-dela de la demi-consommation)")
	print("an | trav. utilises/dispo | demande %% ames | arret max | offrandes/stockage | mois reserve | prod | conso | perdues/an | si jeune | disette")
	for an: int in ans:
		var med := func(cle: String) -> int: return _mediane(par_an, an, cle)
		var conso: int = med.call("consommation")
		print("%2d | %6d/%6d | %3d | %3d | %6d/%6d | %4.1f | %5d | %5d | %6d | %6d | %2d" % [an,
			med.call("travailleurs_utilises"), med.call("travailleurs"), _pourcent(med.call("travailleurs_utilises"), med.call("ames")),
			med.call("arret_max"), med.call("offrandes"), med.call("stockage"),
			float(med.call("offrandes")) / maxf(1.0, conso), med.call("production"), conso, med.call("offrandes_perdues"),
			12 * maxi(0, med.call("production") - conso / 2), med.call("mois_de_disette")])
	print("")
	print("FEUX, HABITAT, CHANTIERS (au mois 12, sommes sur l'annee)")
	print("an | feux | eteints | en trop | brules | postes | eboul. | vieux | batiments | poses | terres libres | habitations | %% abris | %% loin | jardins berge/tous | mecont. fin/max | %% loin a 2 | marches | %% mausolees et palais")
	for an: int in ans:
		var med := func(cle: String) -> int: return _mediane(par_an, an, cle)
		print("%2d | %4d | %4d | %3d | %3d | %3d | %3d | %4d | %5d | %4d | %5d | %5d | %3d | %3d | %3d/%3d | %3d/%3d | %3d | %3d | %3d" % [an,
			med.call("feux"), med.call("eteints"), med.call("eteints_en_trop"), med.call("brules"), med.call("postes"),
			med.call("eboulements"), med.call("vieux"), med.call("batiments"), med.call("poses"), med.call("terres_libres"),
			med.call("habitations"), _pourcent(med.call("abris"), med.call("habitations")), _pourcent(med.call("loin"), med.call("habitations")),
			med.call("jardins_de_berge"), med.call("jardins"), med.call("mecontentement"), med.call("mecontentement_max"),
			_pourcent(med.call("loin_a_2"), med.call("habitations")), med.call("marches"), _pourcent(med.call("hautes"), med.call("habitations"))])
	print("")
	print("PRECISIONS (V3.1)")
	print("an | entretien services | %% impots | impots 6/8/10 premiers mois en %% de l'annee | %% palais | %% bon air | %% bon air apres eclaircie | produites | consommees | vendues | vendues en mois de conso")
	for an: int in ans:
		var med := func(cle: String) -> int: return _mediane(par_an, an, cle)
		var impots: int = med.call("impots")
		print("%2d | %6d | %3d | %3d/%3d/%3d | %3d | %3d | %3d | %6d | %6d | %6d | %4.1f" % [an,
			med.call("entretien_des_services"), _pourcent(med.call("entretien_des_services"), impots),
			_pourcent(med.call("impots_6"), impots), _pourcent(med.call("impots_8"), impots), _pourcent(med.call("impots_10"), impots),
			_pourcent(med.call("palais"), med.call("habitations")), _pourcent(med.call("loin_a_2"), med.call("habitations")),
			_pourcent(med.call("bon_air_possible"), med.call("habitations")),
			med.call("produites"), med.call("consommees"), med.call("vendues"),
			float(med.call("vendues")) / maxf(1.0, med.call("consommation"))])
