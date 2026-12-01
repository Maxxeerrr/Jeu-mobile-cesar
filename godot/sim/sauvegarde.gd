class_name Sauvegarde
extends RefCounted
## Transforme une ville en texte JSON, et inversement (session S11).
##
## Ici, aucun fichier : la simulation ne sait pas où le texte est rangé. C'est
## game/stockage.gd qui l'écrit dans user:// (qui marche aussi sur téléphone).
##
## Ce qu'on sauvegarde : tout ce qui décrit la ville (carte, bâtiments,
## habitations, argent, blé, date, impôt, mécontentement, compteurs de famine
## et de dette, feux, crues, âge des bâtiments, travailleurs manquants).
##
## Ce qu'on ne sauvegarde pas : la liste des actions du bouton « Retour » (elle
## repart vide après un chargement), et le hasard (chaque partie reprise a un
## avenir neuf).

## Le numéro du format. À augmenter si la forme du texte change un jour.
const VERSION: int = 2


## La ville en texte JSON.
static func vers_texte(ville: Ville) -> String:
	return JSON.stringify(vers_dictionnaire(ville))


## Le texte JSON en ville, ou null (avec une erreur) s'il est abîmé.
static func depuis_texte(texte: String) -> Ville:
	var json := JSON.new()
	if json.parse(texte) != OK or not (json.data is Dictionary):
		push_error("Sauvegarde illisible : ce n'est pas du JSON valide.")
		return null
	return depuis_dictionnaire(json.data)


## La ville en dictionnaire (ce que JSON.stringify sait écrire).
static func vers_dictionnaire(ville: Ville) -> Dictionary:
	var carte := ville.carte
	var symbole_du_terrain := {}
	for symbole in DonneesCarte.SYMBOLE_TERRAIN:
		symbole_du_terrain[DonneesCarte.SYMBOLE_TERRAIN[symbole]] = symbole

	# Le terrain, une ligne de texte par rangée (comme le dessin de la carte).
	var rangees: Array = []
	for y in carte.hauteur:
		var rangee := ""
		for x in carte.largeur:
			rangee += symbole_du_terrain[ReglesCarte.lire_case(carte, x, y).terrain]
		rangees.append(rangee)

	# Seules les cases occupées sont écrites : une carte vide reste toute petite.
	var occupees: Array = []
	for index in carte.cases.size():
		var c := carte.cases[index]
		if c.batiment == Case.AUCUN_BATIMENT:
			continue
		@warning_ignore("integer_division")
		var y: int = index / carte.largeur
		var entree := {
			"x": index % carte.largeur,
			"y": y,
			"batiment": c.batiment,
			"age": c.age,
			"en_feu": c.en_feu,
			"mois_d_inondation": c.mois_d_inondation,
			"travailleurs_manquants": c.travailleurs_manquants,
		}
		# REGLES.md, section 20 (nuit 4) : écrit seulement s'il est vrai, les anciennes sauvegardes restent lisibles.
		if c.au_repos:
			entree["au_repos"] = true
		if c.maison != null:
			entree["niveau"] = c.maison.niveau
			entree["mois_de_patience"] = c.maison.mois_de_patience
		occupees.append(entree)

	return {
		"version": VERSION,
		"terrain": rangees,
		"cases": occupees,
		"tresor": ville.tresor,
		"ble": ville.ble,
		"an": ville.date.an,
		"mois": ville.date.mois,
		"taux_d_impot": ville.taux_d_impot,
		"declaration": ville.declaration,
		"mecontentement": ville.mecontentement,
		"mois_de_famine": ville.mois_de_famine,
		"mois_de_dette": ville.mois_de_dette,
		"mauvaise_recolte": ville.mauvaise_recolte,
		# La fin de partie (S12). Facultatif à la lecture : une sauvegarde
		# d'avant S12 reste lisible (partie en cours, sans fin).
		"fin": ville.fin,
		"raison_de_la_fin": ville.raison_de_la_fin,
		"fin_an": ville.fin_an,
		"fin_mois": ville.fin_mois,
		"partie_libre": ville.partie_libre,
		"population_max": ville.population_max,
		"mois_de_ville_videe": ville.mois_de_ville_videe,
		# Le tutoriel (S12.1), facultatif à la lecture : -1 si absent.
		"tuto_etape": ville.tuto_etape,
		# Les décrets du Roi (section 15), facultatifs à la lecture : absents d'une ancienne sauvegarde.
		"decret": ville.decret,
		"decret_depart": ville.decret_depart,
		"dernier_decret": ville.dernier_decret,
		"sceaux": ville.sceaux,
		# Les verdicts des décrets (mission 2), facultatifs : une ancienne sauvegarde n'a pas d'historique.
		"jugements": ville.jugements,
		# La courbe du règne (mission 2), facultative : une ancienne sauvegarde n'en a pas.
		"ames_par_an": ville.ames_par_an,
		# Le Colosse et le palier (section 17), facultatifs à la lecture.
		"etages_du_colosse": ville.etages_du_colosse,
		"palier": ville.palier,
		# Les cadenas (section 18), facultatifs : une ancienne sauvegarde les recalcule.
		"cadenas_ouverts": ville.cadenas_ouverts,
		# Le numéro de la carte (section 19), facultatif : une ancienne sauvegarde est sur la carte classique.
		"numero_de_carte": ville.numero_de_carte,
		# La difficulté et les grâces du Roi (section 21, session « jouable »), facultatives : une ancienne sauvegarde
		# est en « Normal », sans grâce utilisée.
		"difficulte": ville.difficulte,
		"graces_utilisees": ville.graces_utilisees,
		# Les quartiers illuminés (21.5), facultatifs : une ancienne sauvegarde les recompte au premier mois.
		"quartiers_illumines": ville.quartiers_illumines,
		"habitants_illumines": ville.habitants_illumines,
		"quartiers_record": ville.quartiers_record,
		# Les premiers pas du règne (21.7), facultatifs : voir la lecture.
		"jalons": ville.jalons,
		# Les demandes du Roi (section 22, nuit 5), facultatives : une ancienne sauvegarde n'en a pas.
		"demande": ville.demande,
		"demande_depart": ville.demande_depart,
		"derniere_demande": ville.derniere_demande,
		"demandes_tenues": ville.demandes_tenues,
		# Les ruines à reconstruire (nuit 5), facultatives : [[x, y, bâtiment], …].
		"ruines": ville.ruines.keys().map(func(p: Vector2i) -> Array: return [p.x, p.y, ville.ruines[p]]),
		# Les nouvelles terres achetées (section 23), facultatives : ["nord", …].
		"terres_achetees": ville.terres_achetees,
	}


## Le dictionnaire en ville, ou null (avec une erreur) s'il est incohérent :
## mieux vaut refuser une sauvegarde abîmée que charger une ville fausse.
static func depuis_dictionnaire(donnees: Dictionary) -> Ville:
	var erreur := _verifier(donnees)
	if erreur != "":
		push_error("Sauvegarde refusée : %s" % erreur)
		return null

	var dessin: Array[String] = []
	for rangee in donnees["terrain"]:
		dessin.append(rangee)
	var carte := ReglesCarte.creer_carte_depuis_dessin(dessin)

	var ville := Ville.new(carte, int(donnees["tresor"]))
	ville.ble = int(donnees["ble"])
	ville.date = DateJeu.new(int(donnees["an"]), int(donnees["mois"]))
	ville.taux_d_impot = donnees["taux_d_impot"]
	# Absente des parties enregistrées avant l'audit : déclaration honnête.
	var declaration: Variant = donnees.get("declaration", DonneesEconomie.DECLARATION_DE_DEPART)
	ville.declaration = declaration if declaration is String and DonneesEconomie.DECLARATIONS.has(declaration) else DonneesEconomie.DECLARATION_DE_DEPART
	var decret: Variant = donnees.get("decret", DonneesDecrets.AUCUN)
	ville.decret = decret if decret is String and (decret == DonneesDecrets.AUCUN or DonneesDecrets.DEFINITIONS.has(decret)) else DonneesDecrets.AUCUN
	var dernier: Variant = donnees.get("dernier_decret", DonneesDecrets.AUCUN)
	ville.dernier_decret = dernier if dernier is String and (dernier == DonneesDecrets.AUCUN or DonneesDecrets.DEFINITIONS.has(dernier)) else DonneesDecrets.AUCUN
	var depart: Variant = donnees.get("decret_depart", {})
	ville.decret_depart = {}
	if depart is Dictionary and not (depart as Dictionary).is_empty():
		for cle in ReglesDecrets.BATIMENTS_PHOTOGRAPHIES + ["ames", ReglesDecrets.CLE_DU_DEUIL, ReglesDecrets.CLE_DU_TRESOR]:
			if (depart as Dictionary).has(cle):
				ville.decret_depart[cle] = int((depart as Dictionary)[cle])
	ville.sceaux = maxi(0, int(donnees.get("sceaux", 0)))
	var demande: Variant = donnees.get("demande", DonneesDemandes.AUCUNE)
	var depart_demande: Variant = donnees.get("demande_depart", {})
	if demande is String and DonneesDemandes.DEFINITIONS.has(demande) and depart_demande is Dictionary:
		ville.demande = demande
		ville.demande_depart = {}
		for cle in (depart_demande as Dictionary):
			var v: Variant = (depart_demande as Dictionary)[cle]
			ville.demande_depart[String(cle)] = v if v is String else int(v)
	var derniere: Variant = donnees.get("derniere_demande", DonneesDemandes.AUCUNE)
	ville.derniere_demande = derniere if derniere is String and DonneesDemandes.DEFINITIONS.has(derniere) else DonneesDemandes.AUCUNE
	ville.demandes_tenues = maxi(0, int(donnees.get("demandes_tenues", 0)))
	var ruines: Variant = donnees.get("ruines", [])
	if ruines is Array:
		for r in ruines:
			if r is Array and (r as Array).size() == 3 and DonneesBatiments.BATIMENTS.has(String(r[2])):
				ville.ruines[Vector2i(int(r[0]), int(r[1]))] = String(r[2])
	var terres: Variant = donnees.get("terres_achetees", [])
	if terres is Array:
		for t in terres:
			if t is String and DonneesTerres.TERRES.has(t) and not ville.terres_achetees.has(t):
				ville.terres_achetees.append(t)
	ville.jugements = _lire_les_jugements(donnees.get("jugements", []))
	ville.ames_par_an = _lire_les_ames_par_an(donnees.get("ames_par_an", []))
	ville.etages_du_colosse = clampi(int(donnees.get("etages_du_colosse", 0)), 0, ReglesColosse.nombre_d_etages())
	ville.palier = clampi(int(donnees.get("palier", 0)), 0, DonneesScenario.PALIERS_D_AMES.size())
	ville.numero_de_carte = clampi(int(donnees.get("numero_de_carte", 0)), 0, DonneesGeneration.NUMERO_MAXIMUM)
	ville.cadenas_ouverts = clampi(int(donnees.get("cadenas_ouverts", 0)), 0, DonneesOuverture.OUVERTURES.size() - 1)
	var difficulte: Variant = donnees.get("difficulte", DonneesDifficulte.DIFFICULTE_DE_DEPART)
	ville.difficulte = ReglesDifficulte.difficulte_connue(difficulte if difficulte is String else "")
	ville.graces_utilisees = maxi(0, int(donnees.get("graces_utilisees", 0)))
	ville.quartiers_illumines = maxi(0, int(donnees.get("quartiers_illumines", 0)))
	ville.habitants_illumines = maxi(0, int(donnees.get("habitants_illumines", 0)))
	ville.quartiers_record = maxi(ville.quartiers_illumines, int(donnees.get("quartiers_record", 0)))
	ville.mecontentement = int(donnees["mecontentement"])
	ville.mois_de_famine = int(donnees["mois_de_famine"])
	ville.mois_de_dette = int(donnees["mois_de_dette"])
	ville.mauvaise_recolte = bool(donnees["mauvaise_recolte"])
	ville.fin = donnees.get("fin", DonneesScenario.FIN_AUCUNE)
	ville.raison_de_la_fin = donnees.get("raison_de_la_fin", "")
	ville.fin_an = int(donnees.get("fin_an", 0))
	ville.fin_mois = int(donnees.get("fin_mois", 0))
	ville.partie_libre = bool(donnees.get("partie_libre", false))
	ville.population_max = int(donnees.get("population_max", 0))
	ville.mois_de_ville_videe = int(donnees.get("mois_de_ville_videe", 0))
	ville.tuto_etape = int(donnees.get("tuto_etape", DonneesTuto.ETAPE_AUCUNE))

	for entree in donnees["cases"]:
		var c := ReglesCarte.lire_case(carte, int(entree["x"]), int(entree["y"]))
		c.batiment = entree["batiment"]
		c.age = int(entree["age"])
		c.en_feu = bool(entree["en_feu"])
		c.mois_d_inondation = int(entree["mois_d_inondation"])
		c.travailleurs_manquants = int(entree["travailleurs_manquants"])
		c.au_repos = bool(entree.get("au_repos", false))
		if entree.has("niveau"):
			c.maison = EtatMaison.new(entree["niveau"], int(entree["mois_de_patience"]))

	# Une ancienne sauvegarde (sans cadenas) ouvre ce que ses habitations méritent (section 18).
	ReglesOuverture.mettre_a_jour(ville)
	# Les premiers pas (21.7) : une ancienne sauvegarde coche sans or ce que sa ville remplit déjà.
	var jalons: Variant = donnees.get("jalons", null)
	if jalons is Array:
		var connus: Array[String] = []
		for jalon in DonneesJalons.JALONS:
			connus.append(jalon["id"])
		# Un premier pas inconnu ou en double (sauvegarde modifiée à la main) est ignoré.
		for id in jalons:
			if id is String and connus.has(id) and not ville.jalons.has(id):
				ville.jalons.append(id)
	else:
		ville.jalons = ReglesJalons.deja_remplis(ville)
	return ville


## Les verdicts des décrets relus : les entrées abîmées (an, décret inconnu, verdict absent) sont écartées une à
## une, sans refuser la sauvegarde (ce n'est qu'un historique, aucune règle ne le lit).
static func _lire_les_jugements(brut: Variant) -> Array[Dictionary]:
	var jugements: Array[Dictionary] = []
	if not brut is Array:
		return jugements
	for entree: Variant in brut:
		if not entree is Dictionary:
			continue
		var e: Dictionary = entree
		if not (e.has("an") and e.has("decret") and e.has("respecte")):
			continue
		if not (e["decret"] is String and DonneesDecrets.DEFINITIONS.has(e["decret"]) and e["respecte"] is bool):
			continue
		jugements.append({"an": int(e["an"]), "decret": String(e["decret"]), "respecte": bool(e["respecte"])})
	return jugements


## La courbe du règne relue : seulement des nombres positifs ; le reste est écarté (ce n'est qu'un historique).
static func _lire_les_ames_par_an(brut: Variant) -> Array[int]:
	var ames: Array[int] = []
	if not brut is Array:
		return ames
	for valeur: Variant in brut:
		if (valeur is int or valeur is float) and valeur >= 0:
			ames.append(int(valeur))
	return ames


## Cherche ce qui cloche dans les données ; renvoie "" si tout va bien.
static func _verifier(donnees: Dictionary) -> String:
	for cle in ["version", "terrain", "cases", "tresor", "ble", "an", "mois", "taux_d_impot",
			"mecontentement", "mois_de_famine", "mois_de_dette", "mauvaise_recolte"]:
		if not donnees.has(cle):
			return "il manque « %s »" % cle

	if int(donnees["version"]) != VERSION:
		return "version %s inconnue (attendue : %d)" % [str(donnees["version"]), VERSION]

	for cle in ["tresor", "ble", "an", "mois", "mecontentement", "mois_de_famine", "mois_de_dette"]:
		if not (donnees[cle] is float or donnees[cle] is int):
			return "« %s » n'est pas un nombre" % cle

	if not (donnees["mauvaise_recolte"] is bool):
		return "« mauvaise_recolte » n'est pas vrai/faux"
	if not (donnees["taux_d_impot"] is String) or not DonneesEconomie.TAUX_D_IMPOT.has(donnees["taux_d_impot"]):
		return "taux d'impôt inconnu"
	if int(donnees["mois"]) < 1 or int(donnees["mois"]) > DonneesTemps.MOIS_PAR_AN or int(donnees["an"]) < 1:
		return "date impossible"

	# La fin de partie (facultative : absente des sauvegardes d'avant S12).
	if donnees.has("fin"):
		if not (donnees["fin"] is String) or not [DonneesScenario.FIN_AUCUNE, DonneesScenario.FIN_VICTOIRE, DonneesScenario.FIN_DEFAITE].has(donnees["fin"]):
			return "fin de partie inconnue"
		if not (donnees.get("raison_de_la_fin", "") is String):
			return "raison de la fin illisible"
		for cle in ["fin_an", "fin_mois", "population_max", "mois_de_ville_videe"]:
			if donnees.has(cle) and not (donnees[cle] is float or donnees[cle] is int):
				return "« %s » n'est pas un nombre" % cle
		if donnees.has("partie_libre") and not (donnees["partie_libre"] is bool):
			return "« partie_libre » n'est pas vrai/faux"

	if donnees.has("tuto_etape") and not (donnees["tuto_etape"] is float or donnees["tuto_etape"] is int):
		return "« tuto_etape » n'est pas un nombre"

	# La carte.
	var terrain: Variant = donnees["terrain"]
	if not (terrain is Array) or terrain.is_empty():
		return "carte vide"
	var largeur := -1
	for rangee in terrain:
		if not (rangee is String):
			return "une rangée de la carte n'est pas du texte"
		if largeur == -1:
			largeur = rangee.length()
		if rangee.length() != largeur or largeur == 0:
			return "les rangées de la carte n'ont pas la même longueur"
		for symbole in rangee:
			if not DonneesCarte.SYMBOLE_TERRAIN.has(symbole):
				return "terrain inconnu « %s »" % symbole

	# Les bâtiments.
	var cases: Variant = donnees["cases"]
	if not (cases is Array):
		return "« cases » n'est pas une liste"
	var deja_vues := {}
	for entree in cases:
		if not (entree is Dictionary):
			return "une case n'est pas un dictionnaire"
		for cle in ["x", "y", "batiment", "age", "en_feu", "mois_d_inondation", "travailleurs_manquants"]:
			if not entree.has(cle):
				return "il manque « %s » dans une case" % cle
		if not (entree["x"] is float or entree["x"] is int) or not (entree["y"] is float or entree["y"] is int):
			return "coordonnées illisibles"
		var x := int(entree["x"])
		var y := int(entree["y"])
		if x < 0 or y < 0 or x >= largeur or y >= terrain.size():
			return "case (%d, %d) hors de la carte" % [x, y]
		if deja_vues.has(Vector2i(x, y)):
			return "case (%d, %d) en double" % [x, y]
		deja_vues[Vector2i(x, y)] = true
		if not (entree["batiment"] is String) or not DonneesBatiments.BATIMENTS.has(entree["batiment"]):
			return "bâtiment inconnu en (%d, %d)" % [x, y]
		var symbole: String = terrain[y][x]
		if not DonneesCarte.TERRAIN_CONSTRUCTIBLE[DonneesCarte.SYMBOLE_TERRAIN[symbole]]:
			return "bâtiment sur un terrain interdit en (%d, %d)" % [x, y]
		if entree.has("niveau"):
			if entree["batiment"] != DonneesMaisons.BATIMENT_HABITATION:
				return "habitation sur un autre bâtiment en (%d, %d)" % [x, y]
			if not (entree["niveau"] is String) or not DonneesMaisons.NIVEAUX_MAISON.has(entree["niveau"]) \
					or not entree.has("mois_de_patience"):
				return "niveau d'habitation illisible en (%d, %d)" % [x, y]
		elif entree["batiment"] == DonneesMaisons.BATIMENT_HABITATION:
			return "parcelle sans habitation en (%d, %d)" % [x, y]

	return ""
