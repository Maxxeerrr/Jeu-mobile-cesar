class_name ReglesDecrets
extends RefCounted
## Les décrets du Roi Sans-Tête (REGLES.md, section 15). Aucun nœud, aucun affichage : de la logique pure.
## Un décret est annoncé au mois 1 et jugé au mois 12 ; respecté = un sceau, raté = une pénalité (15.3).


## Les décrets existent-ils cette année-là ?
static func est_une_annee_de_decret(an: int) -> bool:
	return an >= DonneesDecrets.PREMIER_AN and an <= DonneesDecrets.DERNIER_AN


## Le décret doit-il être annoncé quand on entre dans cette date ?
static func est_le_mois_d_annonce(date: DateJeu) -> bool:
	return date.mois == DonneesDecrets.MOIS_D_ANNONCE and est_une_annee_de_decret(date.an)


## Le décret est-il jugé pendant ce mois-ci ?
static func est_le_mois_du_jugement(date: DateJeu) -> bool:
	return date.mois == DonneesDecrets.MOIS_DU_JUGEMENT and est_une_annee_de_decret(date.an)


## Annonce le décret de l'année : tire un caprice (jamais le même que l'an dernier) par le hasard du jeu (11.6)
## et prend la photo de la ville (Autels, Bassins, âmes), base des conditions « de plus ».
static func annoncer(ville: Ville, hasard: Callable) -> String:
	var possibles: Array[String] = []
	for caprice in DonneesDecrets.CAPRICES:
		if caprice == "grande_ville" and ville.date.an > DonneesDecrets.DERNIER_AN_DE_GRANDE_VILLE:
			continue
		# « Deuil » (21.6) : impossible à tenir sans un lieu de culte ou de loisirs à démolir : il n'est pas tiré.
		if caprice == "deuil" and nombre_de_lieux_du_deuil(ville) < int(DonneesDecrets.DEFINITIONS["deuil"]["cible"]):
			continue
		if caprice != ville.dernier_decret:
			possibles.append(caprice)
	var rang := clampi(int(float(hasard.call()) * possibles.size()), 0, possibles.size() - 1)
	ville.decret = possibles[rang]
	ville.dernier_decret = ville.decret
	ville.decret_depart = photo_de_depart(ville)
	return ville.decret


static func photo_de_depart(ville: Ville) -> Dictionary:
	var photo := {"ames": ReglesMaisons.population(ville), CLE_DU_TRESOR: ville.tresor}
	for batiment in BATIMENTS_PHOTOGRAPHIES:
		photo[batiment] = nombre_de(ville, batiment)
	# « Deuil » (21.6) : les lieux de culte et de loisirs existants.
	photo[CLE_DU_DEUIL] = nombre_de_lieux_du_deuil(ville)
	return photo


## La clé de la photo du mois 1 pour « Garder de l'or » : le trésor de janvier.
const CLE_DU_TRESOR: String = "tresor"
## La clé de la photo du mois 1 pour « Deuil ».
const CLE_DU_DEUIL: String = "lieux_du_deuil"


## Les bâtiments qui comptent pour « Deuil » (21.6) : ceux qui fournissent la religion ou les loisirs, qu'ils
## tournent ou non (un bâtiment à l'arrêt n'est pas démoli).
static func nombre_de_lieux_du_deuil(ville: Ville) -> int:
	var services: Array = DonneesDecrets.DEFINITIONS["deuil"]["services"]
	var total := 0
	for c in ville.carte.cases:
		if c.batiment != Case.AUCUN_BATIMENT and DonneesBatiments.BATIMENTS[c.batiment]["service"] in services:
			total += 1
	return total


## Les bâtiments comptés au mois 1 (pour les conditions « de plus »).
const BATIMENTS_PHOTOGRAPHIES: Array[String] = ["petitAutel", "bassin", "puits", "fontaine"]


## L'humeur du Roi cette année (17.6) : 0, 1 ou 2.
static func niveau_du_roi(an: int) -> int:
	var niveau := 0
	for dernier in DonneesDecrets.DERNIER_AN_DES_NIVEAUX:
		if an > dernier:
			niveau += 1
	return niveau


## La cible du décret cette année (ses `cibles` suivent l'humeur du Roi ; sinon `cible`).
static func cible_de_l_annee(definition: Dictionary, an: int) -> int:
	if definition.has("cibles"):
		var cibles: Array = definition["cibles"]
		return int(cibles[mini(niveau_du_roi(an), cibles.size() - 1)])
	return int(definition["cible"])


## Combien de ce bâtiment existent (ceux à l'arrêt, faute de travailleurs, ne comptent pas : section 8).
static func nombre_de(ville: Ville, batiment: String) -> int:
	var total := 0
	for c in ville.carte.cases:
		if c.batiment == batiment and not c.est_a_l_arret():
			total += 1
	return total


## Les habitations occupées (au moins un habitant possible) et celles servies par `services` services ou plus :
## Vector2i(servies, occupees). Le seuil du décret est DonneesMaisons.SERVICES_POUR_UNE_MAISON_SERVIE, le même que
## l'état « tiède » de l'affichage ; le comptage est ReglesRayons.services_par_case, partagé avec lui (audit A1).
## `couverture` : celle de la ville si on l'a déjà (voir ReglesRayons.couverture_ou_calcul), sinon {}.
static func maisons_servies(ville: Ville, services: int, couverture: Dictionary = {}) -> Vector2i:
	var nombres := ReglesRayons.services_par_case(ReglesRayons.couverture_ou_calcul(ville, couverture))
	var occupees := 0
	var servies := 0
	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		if c.maison == null or int(DonneesMaisons.HABITANTS_PAR_NIVEAU.get(c.maison.niveau, 0)) <= 0:
			continue
		occupees += 1
		if nombres[index] >= services:
			servies += 1
	return Vector2i(servies, occupees)


## Où en est le décret en cours : { "valeur", "cible", "rempli" } ; {} s'il n'y en a pas. La valeur sert à la jauge
## (« 1 / 2 ») ; pour « Silence », c'est le nombre de Bassins posés en plus (la cible est de 0).
## `couverture` : celle de la ville si on l'a déjà (voir ReglesRayons.couverture_ou_calcul), sinon {}.
## `tresor_du_jugement` : le trésor d'avant la taxe, au jugement (« Garder de l'or ») ; sinon le trésor du moment.
static func progression(ville: Ville, couverture: Dictionary = {}, tresor_du_jugement: int = -999999999) -> Dictionary:
	if ville.decret == DonneesDecrets.AUCUN:
		return {}
	var definition: Dictionary = DonneesDecrets.DEFINITIONS[ville.decret]
	var cible := cible_de_l_annee(definition, ville.date.an)
	match definition["genre"]:
		"gain_de_batiments":
			var gain := nombre_de(ville, definition["batiment"]) - int(ville.decret_depart.get(definition["batiment"], 0))
			return {"valeur": maxi(0, gain), "cible": cible, "rempli": gain >= cible}
		"pas_plus_de_batiments":
			var en_plus := 0
			for batiment: String in definition.get("batiments", [definition["batiment"]]):
				en_plus += nombre_de(ville, batiment) - int(ville.decret_depart.get(batiment, 0))
			return {"valeur": maxi(0, en_plus), "cible": cible, "rempli": en_plus <= cible}
		"batiments_par_habitations":
			var habitations := ReglesMecontentement.nombre_d_habitations_occupees(ville)
			var par: Array = definition["habitations_par_batiment"]
			var exige := maxi(int(definition["cible"]), ceili(habitations / float(par[mini(niveau_du_roi(ville.date.an), par.size() - 1)])))
			var postes := nombre_de(ville, definition["batiment"])
			return {"valeur": postes, "cible": exige, "rempli": postes >= exige}
		"batiments_presents":
			var present := nombre_de(ville, definition["batiment"])
			return {"valeur": present, "cible": cible, "rempli": present >= cible}
		"or_garde":
			# Au mois 12, le trésor d'avant la taxe ; en cours d'année, le trésor du moment (pour la jauge).
			var par: Array = definition["or_par_habitant"]
			# Garder sa part de l'or de janvier, **plus** quelques or par habitant de janvier (21.6) : un joueur riche doit
			# renoncer à une grosse dépense de l'année (un étage du Colosse), un joueur sans réserve à quelques bâtiments.
			var exige := int(par[mini(niveau_du_roi(ville.date.an), par.size() - 1)]) * int(ville.decret_depart.get("ames", 0)) 					+ int(float(definition.get("part_de_janvier", 0.0)) * maxi(0, int(ville.decret_depart.get(CLE_DU_TRESOR, 0))))
			var tresor := ville.tresor if tresor_du_jugement < -999999998 else tresor_du_jugement
			return {"valeur": maxi(0, tresor), "cible": exige, "rempli": tresor >= exige}
		"perte_de_batiments":
			var perdus := int(ville.decret_depart.get(CLE_DU_DEUIL, 0)) - nombre_de_lieux_du_deuil(ville)
			return {"valeur": maxi(0, perdus), "cible": cible, "rempli": perdus >= cible}
		"maisons_servies":
			var m := maisons_servies(ville, int(definition["services"]), couverture)
			var pourcent := 0 if m.y == 0 else m.x * 100 / m.y
			return {"valeur": pourcent, "cible": cible, "rempli": m.y > 0 and m.x * 100 >= cible * m.y}
		_:
			# « gain_d_ames » : au moins `cible` % d'âmes de plus qu'au mois 1 (base d'au moins 1 âme).
			var base := maxi(int(ville.decret_depart.get("ames", 0)), 1)
			var ames := ReglesMaisons.population(ville)
			return {"valeur": maxi(0, (ames - base) * 100 / base), "cible": cible, "rempli": ames * 100 >= base * (100 + cible)}


## La pénalité d'un décret raté : 10 % du trésor d'AVANT le prélèvement du sacrifice (15.3, 15.7).
static func penalite_pour(tresor_avant_le_prelevement: int, part: float = DonneesDecrets.PENALITE_PART_DU_TRESOR) -> int:
	return int(float(maxi(tresor_avant_le_prelevement, 0)) * part)


## Juge le décret au mois 12 (à appeler APRÈS le prélèvement du sacrifice et de l'amende). Respecté : un sceau.
## Raté : la pénalité est prélevée, **plafonnée au trésor qui reste** (elle ne fait pas, à elle seule, passer sous
## zéro), et le mécontentement monte de 5 (non plafonné). Renvoie { "decret", "respecte", "penalite", "valeur", "cible" }
## (l'avancée du décret au moment du jugement) ; {} s'il
## n'y a pas de décret.
static func juger(ville: Ville, tresor_avant_le_prelevement: int) -> Dictionary:
	if ville.decret == DonneesDecrets.AUCUN:
		return {}
	var decret := ville.decret
	var avancee := progression(ville, {}, tresor_avant_le_prelevement)
	var respecte: bool = avancee["rempli"]
	var penalite := 0
	if respecte:
		ville.sceaux += 1
	else:
		penalite = mini(penalite_pour(tresor_avant_le_prelevement, ReglesColosse.part_de_la_penalite(ville)), maxi(ville.tresor, 0))
		ville.tresor -= penalite
		ville.mecontentement = clampi(ville.mecontentement + DonneesDecrets.MECONTENTEMENT_D_UN_ECHEC,
				DonneesEconomie.MECONTENTEMENT_MINIMUM, DonneesEconomie.MECONTENTEMENT_MAXIMUM)
	ville.decret = DonneesDecrets.AUCUN
	ville.decret_depart = {}
	# La frise des sceaux du règne (mission 2) : on garde le verdict de chaque année.
	ville.jugements.append({"an": ville.date.an, "decret": decret, "respecte": respecte})
	# « valeur » et « cible » : où en était la ville au jugement (mission 2 : la carte d'un décret raté dit de combien).
	return {"decret": decret, "respecte": respecte, "penalite": penalite, "valeur": avancee["valeur"], "cible": avancee["cible"]}


## « Deuil » (21.6) : le lieu de culte ou de loisirs dont la démolition prive le moins d'habitations de leur service
## (celles à sa portée que rien d'autre ne couvre). À égalité, le premier dans l'ordre de lecture. Vector2i(-1, -1)
## s'il n'y en a pas. Un conseil au joueur, pas une règle.
static func lieu_conseille_pour_le_deuil(ville: Ville) -> Vector2i:
	var services: Array = DonneesDecrets.DEFINITIONS["deuil"]["services"]
	var largeur := ville.carte.largeur
	var hauteur := ville.carte.hauteur
	# Combien de bâtiments qui tournent couvrent chaque case, pour chaque service du deuil.
	var compte := {}
	for service in services:
		var cases := PackedByteArray()
		cases.resize(ville.carte.cases.size())
		compte[service] = cases
	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		if c.batiment == Case.AUCUN_BATIMENT or c.est_a_l_arret():
			continue
		var d: Dictionary = DonneesBatiments.BATIMENTS[c.batiment]
		if not d["service"] in services or d["rayon"] == null:
			continue
		var rayon: int = d["rayon"]
		var cases: PackedByteArray = compte[d["service"]]
		for y in range(maxi(0, index / largeur - rayon), mini(hauteur, index / largeur + rayon + 1)):
			for x in range(maxi(0, index % largeur - rayon), mini(largeur, index % largeur + rayon + 1)):
				cases[y * largeur + x] = mini(255, cases[y * largeur + x] + 1)
		compte[d["service"]] = cases
	var meilleur := Vector2i(-1, -1)
	var moins := 999999
	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		if c.batiment == Case.AUCUN_BATIMENT:
			continue
		var d: Dictionary = DonneesBatiments.BATIMENTS[c.batiment]
		if not d["service"] in services or d["rayon"] == null:
			continue
		var perdantes := 0
		if not c.est_a_l_arret():
			var rayon: int = d["rayon"]
			var cases: PackedByteArray = compte[d["service"]]
			for y in range(maxi(0, index / largeur - rayon), mini(hauteur, index / largeur + rayon + 1)):
				for x in range(maxi(0, index % largeur - rayon), mini(largeur, index % largeur + rayon + 1)):
					if cases[y * largeur + x] < 2 and ReglesQuartiers.est_habitee(ville.carte.cases[y * largeur + x]):
						perdantes += 1
		if perdantes < moins:
			moins = perdantes
			meilleur = Vector2i(index % largeur, index / largeur)
	return meilleur
