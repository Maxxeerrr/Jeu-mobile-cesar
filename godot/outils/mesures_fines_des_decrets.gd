extends RefCounted
## Mesures fines pour la V3.2 des décrets du Roi (outil d'équilibrage, pas une partie du jeu).
## Elles ne changent rien à la ville : elles la lisent et calculent ce que donnerait une règle
## proposée (portée des services + 2, marchés éclaircis…). Session du 2026-11-12.
##
## Utilisées par `simuler_partie_prudente.gd -- --mesures`.

const PORTEE_EN_PLUS_DE_LA_VEILLE: int = 2
const PORTEE_DU_MARCHE_SOUS_L_EDIT: int = 6
const DISTANCE_DU_BON_AIR: int = 2
const MARCHE: String = "marche"
const VIVRES_QUI_SENTENT: Array[String] = ["ferme", "grenier"]


# ─── Grandeurs : le suivi des rangs, mois après mois ───

static func nouveau_suivi() -> Dictionary:
	return {"rangs": {}, "montees": 0, "descentes": 0, "palais_debut": 0, "habitations_debut": 0}


## À appeler après chaque mois : compte les rangs gagnés et perdus par les habitations.
static func noter_les_rangs(suivi: Dictionary, ville: Ville) -> void:
	var avant: Dictionary = suivi["rangs"]
	var maintenant := {}
	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		if c.maison == null:
			continue
		var rang := ReglesMaisons.rang_de(c.maison.niveau)
		maintenant[index] = rang
		var rang_d_avant: int = avant.get(index, 0)
		if rang > rang_d_avant:
			suivi["montees"] += rang - rang_d_avant
		elif rang < rang_d_avant:
			suivi["descentes"] += rang_d_avant - rang
	suivi["rangs"] = maintenant


## À la fin du mois 12 : le bilan de l'année, puis le compteur repart.
static func bilan_des_rangs(suivi: Dictionary) -> Dictionary:
	var rangs: Dictionary = suivi["rangs"]
	var plus_haut := DonneesMaisons.NIVEAUX_MAISON.size() - 1
	var habitations := 0
	var palais := 0
	for index: int in rangs:
		if rangs[index] > 0:
			habitations += 1
		if rangs[index] == plus_haut:
			palais += 1
	var bilan := {
		"montees": suivi["montees"], "descentes": suivi["descentes"],
		"palais_debut": suivi["palais_debut"], "palais_fin": palais,
		"habitations_debut": suivi["habitations_debut"], "habitations_fin": habitations,
	}
	suivi["montees"] = 0
	suivi["descentes"] = 0
	suivi["palais_debut"] = palais
	suivi["habitations_debut"] = habitations
	return bilan


# ─── Grande Veille : que donneraient deux cases de portée en plus ? ───

## Le plus petit nombre de fournisseurs qui couvrent toutes les cases de `a_couvrir`
## (on prend à chaque fois celui qui en couvre le plus). `couvertures` : une liste de cases par fournisseur.
static func _fournisseurs_necessaires(couvertures: Array, a_couvrir: Dictionary) -> int:
	var reste := a_couvrir.duplicate()
	var gardes := 0
	while not reste.is_empty():
		var meilleur := -1
		var meilleur_compte := 0
		for i in couvertures.size():
			var compte := 0
			for index: int in couvertures[i]:
				if reste.has(index):
					compte += 1
			if compte > meilleur_compte:
				meilleur_compte = compte
				meilleur = i
		if meilleur < 0:
			break
		gardes += 1
		for index: int in couvertures[meilleur]:
			reste.erase(index)
	return gardes


static func analyse_de_la_veille(ville: Ville) -> Dictionary:
	var carte := ville.carte
	var largeur := carte.largeur
	var normale := ReglesRayons.couverture_de_la_ville(ville)
	var rangs_permis := ReglesMaisons.rangs_permis_par_les_nuisances(ville)
	var marches_garnis := ReglesRayons.approvisionnement_actuel(ville)

	var maisons: Array[int] = []
	# Les terres libres où l'on pourrait bâtir : la Veille en dessert-elle davantage ?
	var terres: Array[int] = []
	for index in carte.cases.size():
		if carte.cases[index].maison != null:
			maisons.append(index)
		elif carte.cases[index].batiment == Case.AUCUN_BATIMENT and ReglesVille._peut_poser(ville, index % largeur, index / largeur).ok:
			terres.append(index)
	var terres_etendues := {}

	# Les fournisseurs de chaque service (en marche), et ce qu'ils couvrent avec et sans la Veille.
	var etendue := {}
	var evitees := 0
	var valeur_evitee := 0
	var fournisseurs := 0
	for service: String in DonneesServices.SERVICES:
		etendue[service] = {}
		terres_etendues[service] = {}
		var avec: Array = []
		var sans: Array = []
		var prix_total := 0
		for index in carte.cases.size():
			var c := carte.cases[index]
			if c.batiment == Case.AUCUN_BATIMENT or c.maison != null or c.est_a_l_arret():
				continue
			var fiche: Dictionary = DonneesBatiments.BATIMENTS[c.batiment]
			if fiche["service"] != service or fiche["rayon"] == null:
				continue
			if c.batiment == MARCHE and not marches_garnis:
				continue
			var rayon: int = fiche["rayon"]
			var bx := index % largeur
			var by := index / largeur
			var couvre_sans: Array[int] = []
			var couvre_avec: Array[int] = []
			for m in maisons:
				var mx := m % largeur
				var my := m / largeur
				if ReglesRayons.est_dans_le_rayon(bx, by, mx, my, rayon + PORTEE_EN_PLUS_DE_LA_VEILLE):
					couvre_avec.append(m)
					etendue[service][m] = true
					if ReglesRayons.est_dans_le_rayon(bx, by, mx, my, rayon):
						couvre_sans.append(m)
			for t in terres:
				if ReglesRayons.est_dans_le_rayon(bx, by, t % largeur, t / largeur, rayon + PORTEE_EN_PLUS_DE_LA_VEILLE):
					terres_etendues[service][t] = true
			avec.append(couvre_avec)
			sans.append(couvre_sans)
			prix_total += int(fiche["cout"])
		fournisseurs += avec.size()
		# Les habitations servies aujourd'hui : combien de bâtiments faut-il pour elles, avec et sans la Veille ?
		var servies := {}
		for m in maisons:
			if (normale[service] as PackedByteArray)[m] == 1:
				servies[m] = true
		var de_moins := _fournisseurs_necessaires(sans, servies) - _fournisseurs_necessaires(avec, servies)
		evitees += de_moins
		if not avec.is_empty():
			valeur_evitee += de_moins * prix_total / avec.size()

	# Le rang que chaque habitation peut atteindre, avec et sans la Veille.
	var mieux_desservies := 0
	var qui_montent := 0
	var rangs_gagnes := 0
	var ames_sans := 0
	var ames_avec := 0
	for m in maisons:
		var x := m % largeur
		var y := m / largeur
		var route := ReglesMaisons.touche_une_route(ville, x, y)
		var sans_veille := ReglesRayons.couverture_de_la_case(normale, m)
		var avec_veille := {}
		var un_service_de_plus := false
		for service: String in DonneesServices.SERVICES:
			avec_veille[service] = sans_veille[service] or etendue[service].has(m)
			if avec_veille[service] and not sans_veille[service]:
				un_service_de_plus = true
		if un_service_de_plus:
			mieux_desservies += 1
		var niveau_sans := ReglesMaisons._niveau_d_apres(sans_veille, route, rangs_permis[m])
		var niveau_avec := ReglesMaisons._niveau_d_apres(avec_veille, route, rangs_permis[m])
		ames_sans += int(DonneesMaisons.HABITANTS_PAR_NIVEAU[niveau_sans])
		ames_avec += int(DonneesMaisons.HABITANTS_PAR_NIVEAU[niveau_avec])
		var gain := ReglesMaisons.rang_de(niveau_avec) - ReglesMaisons.rang_de(niveau_sans)
		if gain > 0:
			qui_montent += 1
			rangs_gagnes += gain
	# Les terres libres qui ont déjà les six services (un palais y serait possible), avec et sans la Veille.
	var terres_sans := 0
	var terres_avec := 0
	for t in terres:
		var tout_sans := true
		var tout_avec := true
		for service: String in DonneesServices.SERVICES:
			var a_le_service: bool = (normale[service] as PackedByteArray)[t] == 1
			if not a_le_service:
				tout_sans = false
				if not terres_etendues[service].has(t):
					tout_avec = false
		if tout_sans:
			terres_sans += 1
		if tout_avec:
			terres_avec += 1
	return {
		"v_terres_sans": terres_sans, "v_terres_avec": terres_avec,
		"v_terrains": maisons.size(), "v_mieux_desservies": mieux_desservies, "v_qui_montent": qui_montent,
		"v_rangs_gagnes": rangs_gagnes, "v_ames_sans": ames_sans, "v_ames_avec": ames_avec,
		"v_fournisseurs": fournisseurs, "v_evitees": evitees, "v_valeur_evitee": valeur_evitee,
	}


# ─── Bonnes Odeurs : que coûte et que rapporte l'éclaircie des marchés ? ───

static func _marquer(cases: Dictionary, centre: Vector2i, distance: int) -> void:
	for dy in range(-distance, distance + 1):
		for dx in range(-distance, distance + 1):
			cases[Vector2i(centre.x + dx, centre.y + dy)] = true


## Garde les marchés nécessaires pour nourrir (à 8 cases) toutes les habitations nourries aujourd'hui.
## `sobre` : à chaque choix, on retire du compte les habitations que le marché mettrait dans les odeurs.
static func _marches_gardes(marches: Array[Vector2i], maisons: Array[Vector2i], odeurs_fixes: Dictionary, sobre: bool,
		portee: int = PORTEE_DU_MARCHE_SOUS_L_EDIT) -> Array[Vector2i]:
	var a_nourrir := {}
	for h in maisons:
		for mq in marches:
			if ReglesRayons.est_dans_le_rayon(mq.x, mq.y, h.x, h.y, portee):
				a_nourrir[h] = true
				break
	var gardes: Array[Vector2i] = []
	while not a_nourrir.is_empty():
		var meilleur := Vector2i(-1, -1)
		var meilleure_note := -999999
		var meilleur_compte := 0
		for mq in marches:
			if gardes.has(mq):
				continue
			var compte := 0
			for h: Vector2i in a_nourrir:
				if ReglesRayons.est_dans_le_rayon(mq.x, mq.y, h.x, h.y, portee):
					compte += 1
			if compte == 0:
				continue
			var note := compte
			if sobre:
				for h in maisons:
					if not odeurs_fixes.has(h) and ReglesRayons.est_dans_le_rayon(mq.x, mq.y, h.x, h.y, DISTANCE_DU_BON_AIR):
						note -= 3
			if note > meilleure_note:
				meilleure_note = note
				meilleur = mq
				meilleur_compte = compte
		if meilleur_compte == 0:
			break
		gardes.append(meilleur)
		for h: Vector2i in a_nourrir.keys():
			if ReglesRayons.est_dans_le_rayon(meilleur.x, meilleur.y, h.x, h.y, portee):
				a_nourrir.erase(h)
	return gardes


static func analyse_des_odeurs(ville: Ville) -> Dictionary:
	var carte := ville.carte
	var marches: Array[Vector2i] = []
	var odeurs_fixes := {}
	for index in carte.cases.size():
		var c := carte.cases[index]
		var p := Vector2i(index % carte.largeur, index / carte.largeur)
		if c.batiment == MARCHE:
			marches.append(p)
		elif VIVRES_QUI_SENTENT.has(c.batiment):
			_marquer(odeurs_fixes, p, DISTANCE_DU_BON_AIR)
	var maisons: Array[Vector2i] = []
	var ames := {}
	var total_des_ames := 0
	for h in ReglesMecontentement.habitations_occupees(ville):
		var p := Vector2i(h["x"], h["y"])
		maisons.append(p)
		ames[p] = ReglesMaisons.habitants_de(h["etat"])
		total_des_ames += int(ames[p])

	# Aujourd'hui, puis après l'éclaircie (la meilleure des deux façons de choisir).
	var compter := func(gardes: Array[Vector2i]) -> Array:
		var odeurs := odeurs_fixes.duplicate()
		for g in gardes:
			_marquer(odeurs, g, DISTANCE_DU_BON_AIR)
		var habitations := 0
		var ames_au_bon_air := 0
		for h in maisons:
			if not odeurs.has(h):
				habitations += 1
				ames_au_bon_air += int(ames[h])
		return [habitations, ames_au_bon_air]
	var avant: Array = compter.call(marches)
	var gardes := _marches_gardes(marches, maisons, odeurs_fixes, false)
	var apres: Array = compter.call(gardes)
	var gardes_sobres := _marches_gardes(marches, maisons, odeurs_fixes, true)
	var apres_sobre: Array = compter.call(gardes_sobres)
	if apres_sobre[0] > apres[0]:
		gardes = gardes_sobres
		apres = apres_sobre

	# La même éclaircie si les marchés portaient moins loin (5 = la portée normale, sans bonus).
	var autres_portees := {}
	for portee: int in [5, 7, 8]:
		var a: Array = compter.call(_marches_gardes(marches, maisons, odeurs_fixes, false, portee))
		var b: Array = compter.call(_marches_gardes(marches, maisons, odeurs_fixes, true, portee))
		autres_portees[portee] = maxi(a[0], b[0])

	# Au retour à la portée normale : les habitations que les marchés gardés ne nourrissent plus.
	var portee_normale: int = DonneesBatiments.BATIMENTS[MARCHE]["rayon"]
	var sans_offrandes := 0
	for h in maisons:
		var nourrie_avant := false
		var nourrie_apres := false
		for mq in marches:
			if ReglesRayons.est_dans_le_rayon(mq.x, mq.y, h.x, h.y, portee_normale):
				nourrie_avant = true
				if gardes.has(mq):
					nourrie_apres = true
					break
		if nourrie_avant and not nourrie_apres:
			sans_offrandes += 1
	var resultat := {
		"o_habitations": maisons.size(), "o_ames": total_des_ames, "o_marches": marches.size(), "o_gardes": gardes.size(),
		"o_bon_air_avant": avant[0], "o_ames_avant": avant[1], "o_bon_air_apres": apres[0], "o_ames_apres": apres[1],
		"o_sans_offrandes_au_retour": sans_offrandes,
		"o_apres_5": autres_portees[5], "o_apres_6": autres_portees[7], "o_apres_7": autres_portees[8],
		"o_a_rebatir": _a_rebatir(marches, gardes, maisons, portee_normale),
	}
	resultat.merge(_deplacer_les_marches(ville, marches, maisons, ames, odeurs_fixes, portee_normale))
	return resultat


# ─── L'affichage ───

static func _mediane(par_an: Dictionary, an: int, cle: String) -> int:
	var valeurs: Array = []
	for m: Dictionary in par_an.get(an, []):
		valeurs.append(int(m.get(cle, 0)))
	if valeurs.is_empty():
		return 0
	valeurs.sort()
	return valeurs[valeurs.size() / 2]


static func _pourcent(part: int, total: int) -> int:
	return 0 if total <= 0 else roundi(100.0 * part / total)


static func afficher(par_an: Dictionary) -> void:
	var ans: Array = par_an.keys()
	ans.sort()
	var prix_du_marche: int = DonneesBatiments.BATIMENTS[MARCHE]["cout"]
	print("")
	print("GRANDEURS (rangs gagnes et perdus dans l'annee)")
	print("an | habitations debut>fin | palais debut>fin | %% palais fin | rangs gagnes | rangs perdus | rangs gagnes par habitation")
	for an: int in ans:
		var med := func(cle: String) -> int: return _mediane(par_an, an, cle)
		print("%2d | %4d>%4d | %4d>%4d | %3d | %5d | %4d | %4.1f" % [an, med.call("habitations_debut"), med.call("habitations_fin"),
			med.call("palais_debut"), med.call("palais_fin"), _pourcent(med.call("palais_fin"), med.call("habitations_fin")),
			med.call("montees"), med.call("descentes"), float(med.call("montees")) / maxf(1.0, med.call("habitations_fin"))])
	print("")
	print("GRANDE VEILLE (portee + 2, ville du mois 12)")
	print("an | terrains | mieux desservis | qui monteraient | rangs gagnes | ames possibles sans>avec | gain %% | services en marche | constructions evitees | valeur evitee | terres libres a six services sans>avec")
	for an: int in ans:
		var med := func(cle: String) -> int: return _mediane(par_an, an, cle)
		print("%2d | %4d | %4d | %4d | %4d | %6d>%6d | %3d | %4d | %3d | %6d | %4d>%4d" % [an, med.call("v_terrains"), med.call("v_mieux_desservies"),
			med.call("v_qui_montent"), med.call("v_rangs_gagnes"), med.call("v_ames_sans"), med.call("v_ames_avec"),
			_pourcent(med.call("v_ames_avec") - med.call("v_ames_sans"), med.call("v_ames_sans")),
			med.call("v_fournisseurs"), med.call("v_evitees"), med.call("v_valeur_evitee"),
			med.call("v_terres_sans"), med.call("v_terres_avec")])
	print("")
	print("BONNES ODEURS (eclaircie des marches, ville du mois 12)")
	print("an | marches > gardes | a rebatir (oboles) | %% habitations bon air avant>apres | %% ames bon air avant>apres | impot avant>apres en %% | habitations sans offrandes au retour | %% bon air apres eclaircie si portee 5 / 7 / 8 | marches a rebatir au moins")
	for an: int in ans:
		var med := func(cle: String) -> int: return _mediane(par_an, an, cle)
		var avant := _pourcent(med.call("o_ames_avant"), med.call("o_ames"))
		var apres := _pourcent(med.call("o_ames_apres"), med.call("o_ames"))
		var demolis: int = med.call("o_marches") - med.call("o_gardes")
		print("%2d | %3d>%3d | %3d (%5d) | %3d>%3d | %3d>%3d | %+3d>%+3d | %4d | %3d/%3d/%3d | %3d" % [an, med.call("o_marches"), med.call("o_gardes"),
			demolis, demolis * prix_du_marche,
			_pourcent(med.call("o_bon_air_avant"), med.call("o_habitations")), _pourcent(med.call("o_bon_air_apres"), med.call("o_habitations")),
			avant, apres, roundi(-25.0 + 0.5 * avant), roundi(-25.0 + 0.5 * apres), med.call("o_sans_offrandes_au_retour"),
			_pourcent(med.call("o_apres_5"), med.call("o_habitations")), _pourcent(med.call("o_apres_6"), med.call("o_habitations")),
			_pourcent(med.call("o_apres_7"), med.call("o_habitations")), med.call("o_a_rebatir")])
	print("")
	print("BONNES ODEURS, MARCHES DEPLACES (portee %d)" % PORTEE_DU_MARCHE_SOUS_L_EDIT)
	print("an | marches | gardes | nouveaux | demolis | habitations non nourries | %% habitations bon air | %% ames bon air | impot %% | a rebatir ensuite | cout total")
	for an: int in ans:
		var med := func(cle: String) -> int: return _mediane(par_an, an, cle)
		var part := _pourcent(med.call("d_ames_bon_air"), med.call("o_ames"))
		print("%2d | %3d | %3d | %3d | %3d | %3d | %3d | %3d | %+3d | %3d | %6d" % [an, med.call("o_marches"), med.call("d_gardes"),
			med.call("d_nouveaux"), med.call("o_marches") - med.call("d_gardes"), med.call("d_non_nourries"),
			_pourcent(med.call("d_bon_air"), med.call("o_habitations")), part, roundi(-25.0 + 0.5 * part),
			med.call("d_a_rebatir"), (med.call("d_nouveaux") + med.call("d_a_rebatir")) * prix_du_marche])
	print("")
	print("VEILLES (trois variantes, ville du mois 12)")
	print("an | ames | trav. utilises %% | maigre %% | si 1 ame sur 5 / 7 / 8 / 10 / 12 travaille : batiments arretes | ames gardees %% | ames gardees %% apres menage (7/8/10/12) | services en double | habitations denses %% | vieux si usure de 12 / 24 / 36 mois (sur N batiments)")
	for an: int in ans:
		var med := func(cle: String) -> int: return _mediane(par_an, an, cle)
		print("%2d | %6d | %3d | %3d | %3d/%3d/%3d/%3d/%3d | %3d/%3d/%3d/%3d/%3d | %3d/%3d/%3d/%3d | %3d | %3d | %3d/%3d/%3d (%3d)" % [an, med.call("w_ames"),
			_pourcent(med.call("w_utilises"), med.call("w_ames")), _pourcent(med.call("w_maigre"), med.call("w_ames")),
			med.call("w_arretes_5"), med.call("w_arretes_7"), med.call("w_arretes_8"), med.call("w_arretes_10"), med.call("w_arretes_12"),
			med.call("w_gardees_5"), med.call("w_gardees_7"), med.call("w_gardees_8"), med.call("w_gardees_10"), med.call("w_gardees_12"),
			med.call("w_menage_7"), med.call("w_menage_8"), med.call("w_menage_10"), med.call("w_menage_12"), med.call("w_doubles"),
			_pourcent(med.call("w_denses"), med.call("w_habitations")),
			med.call("w_vieux_12"), med.call("w_vieux_24"), med.call("w_vieux_36"), med.call("w_batiments")])
	print("")
	print("JUBILE (seulement avec --jubile : frequence doublee et un poste = une flamme par mois)")
	print("an | apparues jeu | dont voisines d'un brule | 2e serie | propagees par l'outil | eteintes | non prises en charge | brules sans poste | en cours fin | reglees | perdues | %% perdues | postes")
	for an: int in ans:
		var med := func(cle: String) -> int: return _mediane(par_an, an, cle)
		var reglees: int = med.call("eteints") + med.call("j_non_prises") + med.call("brules")
		var perdues: int = med.call("j_non_prises") + med.call("brules")
		print("%2d | %4d | %3d | %4d | %3d | %4d | %3d | %3d | %3d | %4d | %3d | %3d | %3d" % [an, med.call("j_apparues_jeu"),
			med.call("j_voisines"), med.call("j_seconde_serie"), med.call("j_propagees"), med.call("eteints"),
			med.call("j_non_prises"), med.call("brules"), med.call("j_en_cours"), reglees, perdues, _pourcent(perdues, reglees), med.call("postes")])


# ─── Bonnes Odeurs, suite : rebâtir après l'année, et déplacer les marchés ───

## Quand la portée redevient normale : combien de marchés démolis faut-il rebâtir (au même
## endroit) pour nourrir de nouveau toutes les habitations qui l'étaient ?
static func _a_rebatir(anciens: Array[Vector2i], en_place: Array[Vector2i], maisons: Array[Vector2i], portee: int) -> int:
	var reste := {}
	for h in maisons:
		var nourrie_avant := false
		var nourrie := false
		for mq in anciens:
			if ReglesRayons.est_dans_le_rayon(mq.x, mq.y, h.x, h.y, portee):
				nourrie_avant = true
				break
		for mq in en_place:
			if ReglesRayons.est_dans_le_rayon(mq.x, mq.y, h.x, h.y, portee):
				nourrie = true
				break
		if nourrie_avant and not nourrie:
			reste[h] = true
	var rebatis := 0
	while not reste.is_empty():
		var meilleur := Vector2i(-1, -1)
		var meilleur_compte := 0
		for mq in anciens:
			if en_place.has(mq):
				continue
			var compte := 0
			for h: Vector2i in reste:
				if ReglesRayons.est_dans_le_rayon(mq.x, mq.y, h.x, h.y, portee):
					compte += 1
			if compte > meilleur_compte:
				meilleur_compte = compte
				meilleur = mq
		if meilleur_compte == 0:
			break
		rebatis += 1
		for h: Vector2i in reste.keys():
			if ReglesRayons.est_dans_le_rayon(meilleur.x, meilleur.y, h.x, h.y, portee):
				reste.erase(h)
	return rebatis


## Le joueur qui déplace ses marchés : il choisit, parmi ses marchés et les cases libres, les
## emplacements qui nourrissent tout le monde (à la portée de l'édit) en gênant le moins d'habitations.
static func _deplacer_les_marches(ville: Ville, marches: Array[Vector2i], maisons: Array[Vector2i], ames: Dictionary,
		odeurs_fixes: Dictionary, portee_normale: int) -> Dictionary:
	var carte := ville.carte
	var portee := PORTEE_DU_MARCHE_SOUS_L_EDIT
	var a_nourrir := {}
	for h in maisons:
		for mq in marches:
			if ReglesRayons.est_dans_le_rayon(mq.x, mq.y, h.x, h.y, portee_normale):
				a_nourrir[h] = true
				break
	# Les emplacements possibles : les marchés actuels, et les cases libres à portée d'une habitation.
	var candidats: Array[Vector2i] = marches.duplicate()
	for index in carte.cases.size():
		if carte.cases[index].batiment != Case.AUCUN_BATIMENT:
			continue
		var p := Vector2i(index % carte.largeur, index / carte.largeur)
		if not ReglesVille._peut_poser(ville, p.x, p.y).ok:
			continue
		for h: Vector2i in a_nourrir:
			if ReglesRayons.est_dans_le_rayon(p.x, p.y, h.x, h.y, portee):
				candidats.append(p)
				break
	var nourrit: Array = []
	var gene: Array = []
	for c in candidats:
		var n: Array[Vector2i] = []
		var g: Array[Vector2i] = []
		for h in maisons:
			if a_nourrir.has(h) and ReglesRayons.est_dans_le_rayon(c.x, c.y, h.x, h.y, portee):
				n.append(h)
			if not odeurs_fixes.has(h) and ReglesRayons.est_dans_le_rayon(c.x, c.y, h.x, h.y, DISTANCE_DU_BON_AIR):
				g.append(h)
		nourrit.append(n)
		gene.append(g)
	var reste := a_nourrir.duplicate()
	var genees := {}
	var choisis: Array[Vector2i] = []
	var gardes := 0
	while not reste.is_empty() and choisis.size() < 120:
		var meilleur := -1
		var meilleure_note := -999999
		for i in candidats.size():
			var couvre := 0
			for h: Vector2i in nourrit[i]:
				if reste.has(h):
					couvre += 1
			if couvre == 0:
				continue
			var note := couvre * 2 + (1 if i < marches.size() else 0)
			for h: Vector2i in gene[i]:
				if not genees.has(h):
					note -= 8
			if note > meilleure_note:
				meilleure_note = note
				meilleur = i
		if meilleur < 0:
			break
		choisis.append(candidats[meilleur])
		if meilleur < marches.size():
			gardes += 1
		for h: Vector2i in nourrit[meilleur]:
			reste.erase(h)
		for h: Vector2i in gene[meilleur]:
			genees[h] = true
	var bon_air := 0
	var ames_bon_air := 0
	for h in maisons:
		if not odeurs_fixes.has(h) and not genees.has(h):
			bon_air += 1
			ames_bon_air += int(ames[h])
	return {
		"d_gardes": gardes, "d_nouveaux": choisis.size() - gardes, "d_non_nourries": reste.size(),
		"d_bon_air": bon_air, "d_ames_bon_air": ames_bon_air,
		"d_a_rebatir": _a_rebatir(marches, choisis, maisons, portee_normale),
	}


# ─── Grande Veille : trois variantes ───

## Les âmes que la ville peut loger si certains bâtiments (`exclus`) ne servent plus personne.
static func _ames_possibles(ville: Ville, exclus: Dictionary) -> int:
	var carte := ville.carte
	var largeur := carte.largeur
	var rangs_permis := ReglesMaisons.rangs_permis_par_les_nuisances(ville)
	var garnis := ReglesRayons.approvisionnement_actuel(ville)
	var maisons: Array[int] = []
	for index in carte.cases.size():
		if carte.cases[index].maison != null:
			maisons.append(index)
	var couvert := {}
	for service: String in DonneesServices.SERVICES:
		couvert[service] = {}
	for index in carte.cases.size():
		var c := carte.cases[index]
		if c.batiment == Case.AUCUN_BATIMENT or c.maison != null or c.est_a_l_arret() or exclus.has(index):
			continue
		var fiche: Dictionary = DonneesBatiments.BATIMENTS[c.batiment]
		if fiche["service"] == null or fiche["rayon"] == null or (c.batiment == MARCHE and not garnis):
			continue
		var rayon: int = fiche["rayon"]
		var bx := index % largeur
		var by := index / largeur
		for m in maisons:
			if ReglesRayons.est_dans_le_rayon(bx, by, m % largeur, m / largeur, rayon):
				couvert[fiche["service"]][m] = true
	var ames := 0
	for m in maisons:
		var services := {}
		for service: String in DonneesServices.SERVICES:
			services[service] = couvert[service].has(m)
		var niveau := ReglesMaisons._niveau_d_apres(services, ReglesMaisons.touche_une_route(ville, m % largeur, m / largeur), rangs_permis[m])
		ames += int(DonneesMaisons.HABITANTS_PAR_NIVEAU[niveau])
	return ames


## Les bâtiments qui s'arrêteraient s'il n'y avait que `disponibles` travailleurs (même ordre de
## priorité que le jeu). `absents` : des bâtiments que le joueur a démolis avant.
static func _arretes_si(ville: Ville, disponibles: int, absents: Dictionary) -> Dictionary:
	var a_servir: Array[Vector2i] = []
	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		if ReglesMainDOeuvre.travailleurs_de(c.batiment) > 0 and not absents.has(index):
			a_servir.append(Vector2i(DonneesBatiments.PRIORITE_DU_TRAVAIL[c.batiment], index))
	a_servir.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return a.x < b.x or (a.x == b.x and a.y < b.y))
	var restants := disponibles
	var arretes := {}
	for entree in a_servir:
		var besoin := ReglesMainDOeuvre.travailleurs_de(ville.carte.cases[entree.y].batiment)
		if restants >= besoin:
			restants -= besoin
		else:
			arretes[entree.y] = true
	return arretes


## Les services en double : ceux qu'on peut démolir sans qu'une habitation perde un service.
static func _services_en_double(ville: Ville) -> Dictionary:
	var carte := ville.carte
	var largeur := carte.largeur
	var normale := ReglesRayons.couverture_de_la_ville(ville)
	var en_double := {}
	for service: String in DonneesServices.SERVICES:
		var a_servir := {}
		for index in carte.cases.size():
			if carte.cases[index].maison != null and (normale[service] as PackedByteArray)[index] == 1:
				a_servir[index] = true
		var fournisseurs: Array[int] = []
		var couvre: Array = []
		for index in carte.cases.size():
			var c := carte.cases[index]
			if c.batiment == Case.AUCUN_BATIMENT or c.maison != null or c.est_a_l_arret():
				continue
			var fiche: Dictionary = DonneesBatiments.BATIMENTS[c.batiment]
			if fiche["service"] != service or fiche["rayon"] == null:
				continue
			var liste: Array[int] = []
			for m: int in a_servir:
				if ReglesRayons.est_dans_le_rayon(index % largeur, index / largeur, m % largeur, m / largeur, fiche["rayon"]):
					liste.append(m)
			fournisseurs.append(index)
			couvre.append(liste)
		var gardes := {}
		while not a_servir.is_empty():
			var meilleur := -1
			var meilleur_compte := 0
			for i in fournisseurs.size():
				var compte := 0
				for m: int in couvre[i]:
					if a_servir.has(m):
						compte += 1
				if compte > meilleur_compte:
					meilleur_compte = compte
					meilleur = i
			if meilleur < 0:
				break
			gardes[fournisseurs[meilleur]] = true
			for m: int in couvre[meilleur]:
				a_servir.erase(m)
		for index in fournisseurs:
			if not gardes.has(index):
				en_double[index] = true
	return en_double


static func analyse_des_veilles(ville: Ville) -> Dictionary:
	var carte := ville.carte
	var ames := ReglesMaisons.population(ville)
	var travail := ReglesMainDOeuvre.bilan(ville)
	var possibles := maxi(1, _ames_possibles(ville, {}))
	var en_double := _services_en_double(ville)
	var maigre := 0
	for index in carte.cases.size():
		if not en_double.has(index):
			maigre += ReglesMainDOeuvre.travailleurs_de(carte.cases[index].batiment)
	var m := {"w_ames": ames, "w_utilises": int(travail["utilises"]), "w_maigre": maigre, "w_doubles": en_double.size()}
	# Variante 1 : moins d'âmes au travail. Sans rien changer, puis après avoir démoli les doubles.
	for diviseur: int in [5, 7, 8, 10, 12]:
		var arretes := _arretes_si(ville, ames / diviseur, {})
		m["w_arretes_%d" % diviseur] = arretes.size()
		m["w_gardees_%d" % diviseur] = _pourcent(_ames_possibles(ville, arretes), possibles)
		if diviseur != 5:
			var apres_menage := _arretes_si(ville, ames / diviseur, en_double)
			apres_menage.merge(en_double)
			m["w_menage_%d" % diviseur] = _pourcent(_ames_possibles(ville, apres_menage), possibles)
	# Variante 2 : les habitations en quartier dense.
	var habitations := 0
	var denses := 0
	for h in ReglesMecontentement.habitations_occupees(ville):
		habitations += 1
		if ReglesImprevus.est_dans_un_quartier_dense(ville, h["x"], h["y"]):
			denses += 1
	m["w_habitations"] = habitations
	m["w_denses"] = denses
	# Variante 3 : les bâtiments qui deviendraient vieux si on les usait de 12, 24 ou 36 mois.
	var batiments := 0
	for usure: int in [12, 24, 36]:
		m["w_vieux_%d" % usure] = 0
	for c in carte.cases:
		if c.batiment == Case.AUCUN_BATIMENT or c.batiment == DonneesBatiments.BATIMENT_ROUTE or c.maison != null:
			continue
		batiments += 1
		for usure: int in [12, 24, 36]:
			if c.age + usure > DonneesImprevus.DUREE_DE_VIE_EN_MOIS:
				m["w_vieux_%d" % usure] += 1
	m["w_batiments"] = batiments
	return m
