class_name ReglesDemandes
extends RefCounted
## Les demandes du Roi (REGLES.md, section 22, nuit 5) : une petite demande annoncée au mois 6, jugée au mois 9.
## Aucun nœud, aucun affichage : de la logique pure.


## La demande doit-elle être annoncée quand on entre dans cette date ?
static func est_le_mois_d_annonce(date: DateJeu) -> bool:
	return date.mois == DonneesDemandes.MOIS_D_ANNONCE and date.an >= DonneesDemandes.PREMIER_AN and date.an <= DonneesDemandes.DERNIER_AN


## La demande est-elle jugée à la fin de ce mois-ci ?
static func est_le_mois_du_verdict(date: DateJeu) -> bool:
	return date.mois == DonneesDemandes.MOIS_DU_VERDICT


## Les sortes possibles maintenant (jamais la même deux ans de suite ; « calme » seulement si la ville est en colère ;
## « batir » seulement si la ville a déjà un des bâtiments de la liste).
static func sortes_possibles(ville: Ville) -> Array[String]:
	var possibles: Array[String] = []
	for sorte in DonneesDemandes.SORTES:
		if sorte == ville.derniere_demande:
			continue
		if sorte == "calme" and ville.mecontentement < int(DonneesDemandes.DEFINITIONS["calme"]["baisse"]):
			continue
		if sorte == "batir" and batiments_possibles(ville).is_empty():
			continue
		if sorte == "ames" and ville.date.an > int(DonneesDemandes.DEFINITIONS["ames"]["dernier_an"]):
			continue
		if sorte == "offrande" and ville.tresor < int(DonneesDemandes.DEFINITIONS["offrande"]["tresor_minimum"]):
			continue
		possibles.append(sorte)
	return possibles


## Les bâtiments que « batir » peut demander : ceux de la liste dont la ville a déjà au moins un exemplaire.
static func batiments_possibles(ville: Ville) -> Array[String]:
	var liste: Array[String] = []
	for b in DonneesDemandes.DEFINITIONS["batir"]["batiments"]:
		if compter(ville, b) > 0:
			liste.append(b)
	return liste


## Combien de ce bâtiment existent (en marche ou non).
static func compter(ville: Ville, batiment: String) -> int:
	var n := 0
	for c in ville.carte.cases:
		if c.batiment == batiment:
			n += 1
	return n


## Annonce la demande de l'année (tirée par le hasard du jeu) et retient la ville du moment. Renvoie la sorte, ou
## AUCUNE s'il n'y a rien à demander.
static func annoncer(ville: Ville, hasard: Callable) -> String:
	var possibles := sortes_possibles(ville)
	if possibles.is_empty():
		return DonneesDemandes.AUCUNE
	var sorte: String = possibles[mini(int(float(hasard.call()) * possibles.size()), possibles.size() - 1)]
	var niveau := ReglesDecrets.niveau_du_roi(ville.date.an)
	var definition: Dictionary = DonneesDemandes.DEFINITIONS[sorte]
	var depart := {"sorte": sorte, "ames": ReglesMaisons.population(ville), "colere": ville.mecontentement}
	match sorte:
		"batir":
			var possibles_b := batiments_possibles(ville)
			var batiment: String = possibles_b[mini(int(float(hasard.call()) * possibles_b.size()), possibles_b.size() - 1)]
			depart["batiment"] = batiment
			depart["avant"] = compter(ville, batiment)
			depart["cible"] = compter(ville, batiment) + int(definition["nombre"][niveau])
		"ames":
			var habitants := ReglesMaisons.population(ville)
			depart["cible"] = habitants + maxi(int(definition["au_moins"]), ceili(habitants * float(definition["part"])))
		"reserve":
			depart["cible"] = ReglesTemps.consommation_du_mois(ville) * int(definition["mois"])
		"calme":
			depart["cible"] = maxi(0, ville.mecontentement - int(definition["baisse"]))
		"offrande":
			var arrondi := int(definition["arrondi"])
			depart["cible"] = maxi(arrondi, int(ville.tresor * float(definition["part"])) / arrondi * arrondi)
	ville.demande = sorte
	ville.demande_depart = depart
	ville.derniere_demande = sorte
	return sorte


## Où en est la demande : { "valeur", "cible", "remplie" } ; {} s'il n'y en a pas.
static func progression(ville: Ville) -> Dictionary:
	if ville.demande == DonneesDemandes.AUCUNE:
		return {}
	var cible := int(ville.demande_depart.get("cible", 0))
	var valeur := 0
	var remplie := false
	match ville.demande:
		"batir":
			valeur = compter(ville, String(ville.demande_depart.get("batiment", "")))
			remplie = valeur >= cible
		"ames":
			valeur = ReglesMaisons.population(ville)
			remplie = valeur >= cible
		"reserve":
			valeur = ville.ble
			remplie = valeur >= cible
		"calme":
			valeur = ville.mecontentement
			remplie = valeur <= cible
		"offrande":
			valeur = ville.tresor
			remplie = valeur >= cible
	return {"valeur": valeur, "cible": cible, "remplie": remplie}


## Juge la demande (fin du mois 9) : tenue, des points et du calme (et, pour une offrande, le Roi prend l'or). Renvoie { "demande", "tenue", "valeur", "cible" },
## ou {} s'il n'y en avait pas. La demande est oubliée ensuite.
static func juger(ville: Ville) -> Dictionary:
	if ville.demande == DonneesDemandes.AUCUNE:
		return {}
	var p := progression(ville)
	var tenue := bool(p["remplie"])
	if tenue:
		ville.demandes_tenues += 1
		if ville.demande == "offrande":
			ville.tresor -= int(p["cible"])
		ville.mecontentement = maxi(DonneesEconomie.MECONTENTEMENT_MINIMUM, ville.mecontentement - DonneesDemandes.CALME_D_UNE_DEMANDE_TENUE)
	var verdict := {"demande": ville.demande, "tenue": tenue, "valeur": p["valeur"], "cible": p["cible"],
			"batiment": String(ville.demande_depart.get("batiment", ""))}
	ville.demande = DonneesDemandes.AUCUNE
	ville.demande_depart = {}
	return verdict
