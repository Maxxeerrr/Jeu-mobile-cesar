class_name ReglesJalons
extends RefCounted
## Les premiers pas du règne (REGLES.md, 21.7). Logique pure : aucun nœud, aucun affichage.


## Les jalons sont-ils actifs dans cette partie ? (Pas dans la partie d'apprentissage.)
static func actifs(ville: Ville) -> bool:
	return not ville.est_un_tutoriel


## Ce jalon est-il rempli par la ville telle qu'elle est ?
static func est_rempli(ville: Ville, jalon: Dictionary) -> bool:
	match jalon["genre"]:
		"batiments":
			var n := 0
			for c in ville.carte.cases:
				if c.batiment in jalon["batiments"]:
					n += 1
			return n >= int(jalon["nombre"])
		"tous":
			for batiment: String in jalon["batiments"]:
				if ReglesVille.compter_batiments(ville, batiment) == 0:
					return false
			return true
		"habitants":
			return ReglesMaisons.population(ville) >= int(jalon["nombre"])
		"niveau":
			var rang := ReglesMaisons.rang_de(jalon["niveau"])
			for c in ville.carte.cases:
				if c.maison != null and ReglesMaisons.rang_de(c.maison.niveau) >= rang:
					return true
			return false
		"allumee":
			var services := ReglesRayons.services_par_case(ReglesRayons.couverture_de_la_ville(ville))
			for index in ville.carte.cases.size():
				if ReglesQuartiers.est_allumee(ville.carte.cases[index], services[index]):
					return true
			return false
	return false


## Coche les jalons remplis (une seule fois chacun) et verse leur or. Rend les jalons cochés à l'instant.
## `apres_une_action` : vrai juste après une action réussie du joueur ; le pas est alors rattaché à cette action
## (« Retour » le décoche et reprend son or). Sinon (mois, pose refusée…), il ne se rattache à rien.
static func verifier(ville: Ville, apres_une_action: bool = false) -> Array[Dictionary]:
	var nouveaux: Array[Dictionary] = []
	if not actifs(ville):
		return nouveaux
	for jalon in DonneesJalons.JALONS:
		if ville.jalons.has(jalon["id"]) or not est_rempli(ville, jalon):
			continue
		ville.jalons.append(jalon["id"])
		ville.tresor += int(jalon["or"])
		# La dernière action le reprend si elle est défaite (« Retour »).
		if apres_une_action and not ville.historique.is_empty():
			var action: ActionAnnulable = ville.historique.back()
			action.ecart_tresor += int(jalon["or"])
			action.jalons.append(jalon["id"])
		nouveaux.append(jalon)
	return nouveaux


## Le prochain jalon à remplir, dans l'ordre de la liste ({} quand tous sont faits ou s'ils sont inactifs).
static func prochain(ville: Ville) -> Dictionary:
	if not actifs(ville):
		return {}
	for jalon in DonneesJalons.JALONS:
		if not ville.jalons.has(jalon["id"]):
			return jalon
	return {}


## Une ancienne sauvegarde (sans jalons) : ce que la ville remplit déjà compte comme fait, sans or.
static func deja_remplis(ville: Ville) -> Array[String]:
	var faits: Array[String] = []
	for jalon in DonneesJalons.JALONS:
		if est_rempli(ville, jalon):
			faits.append(jalon["id"])
	return faits
