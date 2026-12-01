class_name TableauDeBord
extends RefCounted
## Ce que montrent la barre du haut (ressources, date, sacrifice) et le panneau des objectifs
## (objectif, sacrifice, travailleurs, entretien, menaces). Tout est lu dans la simulation ; rien
## n'est calculé ici sauf la variation des ressources depuis le début du mois (simple différence de
## chiffres). (Sorti de scene_jeu.gd le 2026-11-11.)


## Les données de la barre du haut. `rapport` : le rapport du dernier mois (vide au début) ;
## `variations` : { oboles, ames, offrandes } depuis le début du mois (vide si rien à montrer).
## Les chiffres lourds à calculer (ils parcourent toute la ville), pris une seule fois par mise à jour de
## l'écran et partagés entre la barre du haut, le panneau des objectifs et les alertes (2026-11-21 : ils
## étaient recalculés jusqu'à six fois, ce qui faisait sauter des images à chaque mois).
## Plan des à-coups (2026-11-24, P3 et option B) : la photo prend aussi la couverture des services (calculée UNE fois,
## puis passée à la simulation), la variation du mécontentement, les habitations exposées à la contagion et le
## décret affiché. Une photo ne vaut que pour l'état où elle a été prise : on en reprend une à chaque rafraîchissement.
## `quartiers` : le bilan des quartiers s'il vient d'être fait sur l'état actuel (le dessin), sinon [] (calculé ici).
static func photo(ville: Ville, quartiers: Array[Dictionary] = []) -> Dictionary:
	var couverture := ReglesRayons.couverture_de_la_ville(ville)
	var population := ReglesMaisons.population(ville)
	return {
		"couverture": couverture,
		"population": population,
		"travail": ReglesMainDOeuvre.bilan(ville),
		"score": ReglesScenario.score(ville, population),
		"entretien": ReglesDepenses.entretien_du_mois(ville),
		"sans_eau": ReglesMecontentement.habitations_sans_eau(ville, couverture),
		"variation_mecontentement": ReglesMecontentement.variation_du_mecontentement(ville, _causes_du_mois_en_cours(ville), couverture),
		"exposees": ReglesImprevus.habitations_exposees_a_la_contagion(ville, couverture),
		"decret": decret_affiche(ville, couverture),
		# Session « jouable » : les quartiers illuminés de l'état actuel (REGLES.md, 21.5).
		"quartiers": quartiers if not quartiers.is_empty() else ReglesQuartiers.bilan(ville, couverture),
	}


## Les causes de mécontentement connues avant la fin du mois (pour la prévision « le mois prochain »).
static func _causes_du_mois_en_cours(ville: Ville) -> Dictionary:
	return {"famine": ville.mois_de_famine > 0, "tribut_impaye": false}


static func _ou_photo(ville: Ville, deja: Dictionary) -> Dictionary:
	return deja if not deja.is_empty() else photo(ville)


static func barre_du_haut(ville: Ville, rapport: Dictionary, variations: Dictionary, deja: Dictionary = {}) -> Dictionary:
	var p := _ou_photo(ville, deja)
	var habitants: int = p["population"]
	var travail: Dictionary = p["travail"]
	var entretien: int = p["entretien"]
	var mois := ReglesDepenses.mois_avant_le_tribut(ville.date)
	var tribut_proche := ReglesDepenses.tribut_en_approche(ville.date)
	var montant := ReglesDepenses.tribut_declare(ville, ville.declaration)

	var details_oboles: Array[String] = ["Trésor : %s or" % Aide._milliers(ville.tresor)]
	if not rapport.is_empty():
		details_oboles.append("Impôts du dernier mois : +%d" % rapport["impots"])
	details_oboles.append("Frais : −%d par mois" % entretien)
	details_oboles.append("Taxe du Roi %s : %d" % ["ce mois-ci" if mois == 0 else "dans %d mois" % mois, montant])
	if ville.mois_de_dette > 0:
		details_oboles.append("Dette depuis %d mois !" % ville.mois_de_dette)

	var details_ames: Array[String] = ["Habitants : %d (record : %d)" % [habitants, ville.population_max],
			"Travailleurs : %d / %d" % [travail["utilises"], travail["disponibles"]]]
	if not ville.partie_libre:
		var suivant := ReglesScenario.ames_du_palier_suivant(ville)
		details_ames.append("Score : %d (la partie s'arrête à la fin de l'an %d)" % [p["score"], DonneesScenario.AN_LIMITE])
		if suivant > 0:
			details_ames.append("Prochain rang : %s, à %d habitants" % [ReglesScenario.nom_du_palier(ville.palier + 1), suivant])

	var details_offrandes: Array[String] = ["Nourriture : %d (greniers : %d au plus)" % [ville.ble, ReglesVille.capacite_de_stockage(ville)]]
	if not rapport.is_empty():
		details_offrandes.append("Le dernier mois : +%d produites, −%d données aux habitants" % [rapport["ble_stocke"], rapport["ble_consomme"]])
	if ville.mois_de_famine > 0:
		details_offrandes.append("Famine depuis %d mois !" % ville.mois_de_famine)

	return {
		"oboles": ville.tresor, "ames": habitants, "offrandes": ville.ble,
		"avec_variations": not variations.is_empty(),
		"oboles_var": variations.get("oboles", 0), "ames_var": variations.get("ames", 0), "offrandes_var": variations.get("offrandes", 0),
		"details_oboles": "\n".join(details_oboles), "details_ames": "\n".join(details_ames), "details_offrandes": "\n".join(details_offrandes),
		"date": texte_de_la_date(ville),
		# Nuit 5 : la barre du haut ne parle de la taxe que quand elle approche (le reste est dans Finances).
		"sacrifice": ("Taxe ce mois-ci : %s or" % Aide._milliers(montant) if mois == 0 else
				("Taxe dans %d mois" % mois if tribut_proche else "")),
		"sacrifice_proche": tribut_proche,
		"sacrifice_ce_mois": tribut_proche and mois == 0,
		"details_date": "Un mois passe toutes les %d secondes (à ×1).\nTaxe du Roi %s : %s or.%s" % [
				int(DonneesTemps.DUREE_DUN_MOIS_MS / 1000.0), "ce mois-ci" if mois == 0 else "dans %d mois" % mois, Aide._milliers(montant),
				fin_du_regne_en_mots(ville)]
				# Session « jouable » : la difficulté de la partie, rappelée en jeu.
				+ "\nDifficulté : %s (%d grâce%s du Roi restante%s)." % _difficulte_en_mots(ville),
		"impot": String(DonneesEconomie.NOM_DU_TAUX[ville.taux_d_impot]),
		"mecontentement": ville.mecontentement,
		"mecontentement_max": DonneesEconomie.MECONTENTEMENT_MAXIMUM,
		"mecontentement_seuil": DonneesEconomie.SEUIL_DE_REFUS_DE_L_IMPOT,
		"details_mecontentement": details_du_mecontentement(ville, p),
	}


## La date de la barre du haut. Pendant le règne, l'année sur la durée du règne (mission 2 : on sent les dix ans
## passer) : « An 3/10, mois 1 ». En partie libre (après la fin du règne), seulement l'année.
static func texte_de_la_date(ville: Ville) -> String:
	if ville.partie_libre or ville.date.an > DonneesScenario.AN_LIMITE:
		return "An %d, mois %d" % [ville.date.an, ville.date.mois]
	return "An %d/%d, mois %d" % [ville.date.an, DonneesScenario.AN_LIMITE, ville.date.mois]


## Une ligne pour la bulle de la date : combien de temps reste au règne ("" en partie libre). Le règne finit à la fin
## du mois 12 de l'an AN_LIMITE : le mois en cours compte.
static func fin_du_regne_en_mots(ville: Ville) -> String:
	if ville.partie_libre or ville.date.an > DonneesScenario.AN_LIMITE:
		return ""
	var reste := (DonneesScenario.AN_LIMITE - ville.date.an) * DonneesTemps.MOIS_PAR_AN + (DonneesTemps.MOIS_PAR_AN - ville.date.mois) + 1
	var ans := reste / DonneesTemps.MOIS_PAR_AN
	var mois := reste % DonneesTemps.MOIS_PAR_AN
	var morceaux: Array[String] = []
	if ans > 0:
		morceaux.append("%d an%s" % [ans, "s" if ans > 1 else ""])
	if mois > 0:
		morceaux.append("%d mois" % mois)
	return "\nFin du règne à la fin de l'an %d : encore %s." % [DonneesScenario.AN_LIMITE, " et ".join(morceaux)]


## La bulle de la jauge de mécontentement (REGLES.md, 10.6 et 10.7) : où elle en est, ce qui la fait
## bouger en ce moment, et ce qui arrive aux seuils. La variation est demandée à la simulation.
static func details_du_mecontentement(ville: Ville, deja: Dictionary = {}) -> String:
	var eco := DonneesEconomie
	var lignes: Array[String] = ["Colère : %d / %d" % [ville.mecontentement, eco.MECONTENTEMENT_MAXIMUM]]
	var causes: Array[String] = []
	if ville.mois_de_famine > 0:
		causes.append("famine (+%d)" % eco.MECONTENTEMENT_FAMINE)
	var du_taux: int = eco.MECONTENTEMENT_DU_TAUX[ville.taux_d_impot]
	if du_taux != 0:
		causes.append("impôt %s (%+d)" % [String(eco.NOM_DU_TAUX[ville.taux_d_impot]).to_lower(), du_taux])
	if ville.tresor < 0:
		causes.append("trésor négatif (+%d)" % eco.MECONTENTEMENT_TRESOR_NEGATIF)
	var couverture: Dictionary = deja.get("couverture", {})
	var sans_eau: int = deja["sans_eau"] if deja.has("sans_eau") else ReglesMecontentement.habitations_sans_eau(ville, couverture)
	if sans_eau > 0:
		causes.append("%s sans eau (+%d)" % [Journal.accorde(sans_eau, "habitation", "habitations"),
				ReglesMecontentement.colere_du_manque_d_eau(ville, couverture, sans_eau)])
	lignes.append("Ce qui le fait monter : %s" % (", ".join(causes) if not causes.is_empty() else "rien, la ville se calme"))
	var variation: int = deja["variation_mecontentement"] if deja.has("variation_mecontentement") \
			else ReglesMecontentement.variation_du_mecontentement(ville, _causes_du_mois_en_cours(ville), couverture)
	lignes.append("Le mois prochain : %+d (si rien ne change)" % variation)
	lignes.append("À %d : les habitants refusent l'impôt. À %d : révolte (%d bâtiments détruits)." % [
			eco.SEUIL_DE_REFUS_DE_L_IMPOT, eco.SEUIL_D_EMEUTE, ReglesMecontentement.batiments_detruits_par_l_emeute(ville)])
	return "\n".join(lignes)


## Gravités des alertes (les mêmes mots que le journal).
const ALERTE_DANGER: String = "danger"
const ALERTE_ATTENTION: String = "attention"


## Les dangers en cours, pour le bandeau sous la barre du haut : [{ cle, texte, gravite, details, cases }],
## les plus graves d'abord. `cases` : où regarder sur la carte (vide si rien à montrer). Tout est lu dans
## la simulation ; rien n'est décidé ici.
static func alertes(ville: Ville, deja: Dictionary = {}) -> Array[Dictionary]:
	var eco := DonneesEconomie
	var liste: Array[Dictionary] = []
	var vide: Array[Vector2i] = []

	# Disette (10.5) : d'abord un compte à rebours, puis les abandons.
	if ville.mois_de_famine > 0:
		var reste := eco.MOIS_DE_FAMINE_TOLERES - ville.mois_de_famine
		var jardins := String(DonneesBatiments.BATIMENTS["ferme"]["nom"])
		var entrepots := String(DonneesBatiments.BATIMENTS["grenier"]["nom"])
		if reste >= 0:
			liste.append({"cle": "disette", "gravite": ALERTE_ATTENTION if reste > 0 else ALERTE_DANGER, "cases": vide,
					"texte": "Famine : des habitations partiront %s" % ("le mois prochain" if reste == 0 else "dans %d mois" % (reste + 1)),
					"details": "Les habitants n'ont pas eu assez de nourriture (%d mois d'affilée). Après %d mois, %d %% des habitations sont abandonnées chaque mois.\nBâtissez des « %s » et des « %s »." % [
						ville.mois_de_famine, eco.MOIS_DE_FAMINE_TOLERES, roundi(eco.PART_DES_HABITATIONS_ABANDONNEES * 100.0), jardins, entrepots]})
		else:
			liste.append({"cle": "disette", "gravite": ALERTE_DANGER, "cases": vide,
					"texte": "Famine : %d %% des habitations partent chaque mois !" % roundi(eco.PART_DES_HABITATIONS_ABANDONNEES * 100.0),
					"details": "Famine depuis %d mois. Tant qu'elle dure, des habitations sont abandonnées chaque mois.\nBâtissez des « %s » et des « %s »." % [
						ville.mois_de_famine, jardins, entrepots]})

	# Ville vidée (13) : la défaite approche aussi (mission 2 : rien ne le disait avant l'écran de fin).
	if ville.mois_de_ville_videe > 0:
		var reste_vide := DonneesScenario.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE - ville.mois_de_ville_videe
		liste.append({"cle": "ville_videe", "gravite": ALERTE_DANGER, "cases": vide,
				"texte": "La ville se vide : fin du règne dans %d mois" % maxi(reste_vide, 0),
				"details": "Moins de %d âmes depuis %d mois. Au bout de %d mois, le règne s'arrête.
%s" % [
					DonneesScenario.SEUIL_DE_VILLE_VIDE, ville.mois_de_ville_videe, DonneesScenario.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE,
					AnnoncesDuRegne.CONSEIL_POUR_REPEUPLER]})

	# Dette (10.2) : la défaite approche.
	if ville.mois_de_dette > 0:
		var reste_dette := eco.MOIS_DE_DETTE_AVANT_DEFAITE - ville.mois_de_dette
		liste.append({"cle": "dette", "gravite": ALERTE_DANGER, "cases": vide,
				"texte": "Trésor négatif : fin du règne dans %d mois" % maxi(reste_dette, 0),
				"details": "Le trésor est négatif depuis %d mois. Au bout de %d mois, le règne s'arrête.\nMontez l'impôt, démolissez ou mettez en pause des bâtiments coûteux." % [
					ville.mois_de_dette, eco.MOIS_DE_DETTE_AVANT_DEFAITE]})

	# Session « jouable » (filet du débutant) : la taxe du Roi qui approche dépasse le trésor. Mesuré : c'est la taxe
	# de décembre qui fait tomber en dette un joueur resté à l'impôt bas, et la dette empêche de rien réparer ensuite.
	var taxe := ReglesDepenses.tribut_declare(ville, ville.declaration)
	if ville.mois_de_dette == 0 and ReglesDepenses.tribut_en_approche(ville.date) \
			and ville.date.an >= eco.PREMIER_AN_DU_TRIBUT and taxe > ville.tresor:
		var graces := maxi(0, int(ReglesDifficulte.valeur(ville, "graces_du_roi")) - ville.graces_utilisees)
		var mois_avant := ReglesDepenses.mois_avant_le_tribut(ville.date)
		liste.append({"cle": "taxe_trop_lourde", "gravite": ALERTE_ATTENTION, "cases": vide,
				"texte": "Taxe du Roi %s : il manque %s or" % ["ce mois-ci" if mois_avant == 0 else "dans %d mois" % mois_avant,
						Aide._milliers(taxe - ville.tresor)],
				"details": "Le Roi prendra %s or au mois %d ; le trésor n'en a que %s. Sans assez d'or, c'est la dette, et en dette on ne peut plus rien bâtir.\nRemontez l'impôt (balance, en haut), évitez les grosses dépenses, mettez en pause des bâtiments inutiles.%s" % [
					Aide._milliers(taxe), eco.MOIS_DU_TRIBUT, Aide._milliers(maxi(ville.tresor, 0)),
					"" if graces == 0 else "\n(Le Roi peut encore effacer une taxe impayée %s.)" % Journal.accorde(graces, "fois", "fois")]})

	# Flammes errantes (11.1) : un mois pour poser des gardiens.
	var en_feu: Array[Vector2i] = []
	for i in ville.carte.cases.size():
		if ville.carte.cases[i].en_feu:
			en_feu.append(Vector2i(i % ville.carte.largeur, i / ville.carte.largeur))
	if not en_feu.is_empty():
		liste.append({"cle": "feu", "gravite": ALERTE_DANGER, "cases": en_feu,
				"texte": "%s en feu" % Journal.accorde(en_feu.size(), "bâtiment", "bâtiments"),
				"details": "Sans « %s » à portée, ils seront détruits le mois prochain.\nClic : aller voir." % DonneesBatiments.BATIMENTS["vigiles"]["nom"]})

	# Mécontentement (10.7) : l'impôt refusé.
	if ReglesMecontentement.refus_de_l_impot(ville):
		liste.append({"cle": "mecontentement", "gravite": ALERTE_DANGER, "cases": vide,
				"texte": "Colère : les habitants refusent l'impôt",
				"details": details_du_mecontentement(ville, deja)})

	# Contagion d'oubli (11.4) : les quartiers denses sans hygiène.
	var exposees: Array[Vector2i] = []
	if deja.has("exposees"):
		exposees.assign(deja["exposees"])
	else:
		exposees = ReglesImprevus.habitations_exposees_a_la_contagion(ville, deja.get("couverture", {}))
	if not exposees.is_empty():
		liste.append({"cle": "contagion", "gravite": ALERTE_ATTENTION, "cases": exposees,
				"texte": "%s à la maladie" % Journal.accorde(exposees.size(), "habitation exposée", "habitations exposées"),
				"details": "Quartier dense sans hygiène : chaque mois, une maladie peut y vider d'un coup une habitation et toutes ses voisines sans hygiène.\nBâtissez des « %s » ou des « %s » à portée.\nClic : aller voir." % [
					DonneesBatiments.BATIMENTS["thermes"]["nom"], DonneesBatiments.BATIMENTS["bains"]["nom"]]})

	# Nuit 5 : la nourriture qui va manquer, AVANT la famine (Max : « j'ai failli me faire avoir »).
	if ville.mois_de_famine == 0:
		var production := ReglesTemps.production_du_mois(ville)
		var consommation := ReglesTemps.consommation_du_mois(ville)
		if consommation > production:
			var mois_de_reserve := ville.ble / maxi(consommation - production, 1)
			if mois_de_reserve <= MOIS_DE_RESERVE_POUR_ALERTER:
				liste.append({"cle": "reserve", "gravite": ALERTE_DANGER if mois_de_reserve <= 1 else ALERTE_ATTENTION, "cases": vide,
						"texte": "Nourriture : %s" % ("plus rien en réserve le mois prochain !" if mois_de_reserve <= 1 else "plus que %d mois de réserve" % mois_de_reserve),
						"details": "Vos « %s » produisent %d par mois, la ville mange %d. Il manque %d par mois.\nBâtissez des « %s » (et un « %s » pour stocker)." % [
							DonneesBatiments.BATIMENTS["ferme"]["nom"], production, consommation, consommation - production,
							DonneesBatiments.BATIMENTS["ferme"]["nom"], DonneesBatiments.BATIMENTS["grenier"]["nom"]]})

	# Nuit 5 : les habitations sans eau, montrées sur la carte (avant, seule la bulle de la colère les comptait).
	var sans_eau := habitations_sans_eau(ville, deja.get("couverture", {}))
	if not sans_eau.is_empty():
		liste.append({"cle": "sans_eau", "gravite": ALERTE_ATTENTION, "cases": sans_eau,
				"texte": "%s sans eau" % Journal.accorde(sans_eau.size(), "habitation", "habitations"),
				"details": "Sans eau, les habitants se mettent en colère et la maison ne monte plus.\nBâtissez un « %s » ou une « %s » à portée.\nClic : aller voir (une goutte bleue sur chaque maison sans eau)." % [
					DonneesBatiments.BATIMENTS["puits"]["nom"], DonneesBatiments.BATIMENTS["fontaine"]["nom"]]})

	# Les dangers d'abord, sans changer l'ordre à l'intérieur de chaque gravité.
	var triee: Array[Dictionary] = []
	triee.assign(liste.filter(func(a: Dictionary) -> bool: return a["gravite"] == ALERTE_DANGER))
	triee.append_array(liste.filter(func(a: Dictionary) -> bool: return a["gravite"] != ALERTE_DANGER))
	return triee


## Nuit 5 : l'alerte de la réserve de nourriture part quand il reste au plus ce nombre de mois (affichage seul).
const MOIS_DE_RESERVE_POUR_ALERTER: int = 3


## Nuit 5 : les cases des habitations occupées qu'aucun point d'eau ne couvre (même compte que
## ReglesMecontentement.habitations_sans_eau, mais la liste, pour la carte).
static func habitations_sans_eau(ville: Ville, couverture: Dictionary = {}) -> Array[Vector2i]:
	var eau: PackedByteArray = ReglesRayons.couverture_ou_calcul(ville, couverture)["eau"]
	var cases := ville.carte.cases
	var liste: Array[Vector2i] = []
	for index in cases.size():
		var etat := cases[index].maison
		if etat != null and etat.niveau != DonneesMaisons.NIVEAU_LE_PLUS_BAS and eau[index] == 0:
			liste.append(Vector2i(index % ville.carte.largeur, index / ville.carte.largeur))
	return liste


## Les données du panneau des objectifs.
static func objectifs(ville: Ville, deja: Dictionary = {}) -> Dictionary:
	var p := _ou_photo(ville, deja)
	var travail: Dictionary = p["travail"]
	var habitants: int = p["population"]
	var suivant := ReglesScenario.ames_du_palier_suivant(ville)
	var peut_batir := ReglesColosse.peut_batir_l_etage(ville)
	var cout_de_l_etage := ReglesColosse.cout_du_prochain_etage(ville)
	var tribut := ReglesDepenses.tribut_declare(ville, ville.declaration)
	var mois := ReglesDepenses.mois_avant_le_tribut(ville.date)
	var eco := DonneesEconomie
	return {
		# « objectif » : les âmes du prochain palier (17.2) ; les âmes actuelles quand le dernier est atteint.
		"ames": habitants, "an_limite": DonneesScenario.AN_LIMITE,
		"objectif": suivant if suivant > 0 else habitants,
		"palier_nom": ReglesScenario.nom_du_palier(ville.palier),
		"palier_suivant_nom": ReglesScenario.nom_du_palier(ville.palier + 1) if suivant > 0 else "",
		"score": p["score"],
		"carte": Stockage.nom_de_la_carte(ville.numero_de_carte),
		"decret": p["decret"] if p.has("decret") else decret_affiche(ville, p.get("couverture", {})),
		"demande_texte": AnnoncesDuRegne.court_de_la_demande(ville),
		"demande_remplie": bool(ReglesDemandes.progression(ville).get("remplie", false)),
		# Nouvelles terres (REGLES.md, 23) : le prix d'une terre que l'on peut acheter maintenant (-1 : aucune).
		"terre_a_vendre": prix_d_une_terre_achetable(ville),
		"colosse_etages": ville.etages_du_colosse, "colosse_total": ReglesColosse.nombre_d_etages(),
		"colosse_en_attente": ReglesColosse.a_un_sceau_en_attente(ville),
		"colosse_cout": cout_de_l_etage,
		"colosse_nom": DonneesColosse.NOMS_DES_ETAGES[mini(ville.etages_du_colosse, ReglesColosse.nombre_d_etages() - 1)],
		"colosse_bonus": DonneesColosse.BONUS_EXPLIQUES[mini(ville.etages_du_colosse, ReglesColosse.nombre_d_etages() - 1)],
		"colosse_possible": peut_batir,
		# La frise des sceaux du règne (mission 2) : les verdicts, l'année, un décret en cours.
		"jugements": ville.jugements, "an": ville.date.an, "decret_en_cours": ville.decret != DonneesDecrets.AUCUN,
		# Bâtir l'étage laisserait-il moins que le sacrifice à venir ? (risque de dette, mesure J5-J7)
		"colosse_risque": peut_batir and ville.date.an >= DonneesEconomie.PREMIER_AN_DU_TRIBUT \
				and ville.tresor - cout_de_l_etage < tribut,
		"partie_libre": ville.partie_libre, "objectif_en_alerte": ReglesScenario.objectif_en_alerte(ville),
		"sacrifice_mois": mois, "sacrifice_montant": tribut, "sacrifice_detail": detail_du_sacrifice(ville),
		"declaration_possible": ReglesDepenses.peut_declarer(ville),
		"declaration_nom": eco.DECLARATION[ville.declaration]["nom"],
		"declaration_controle": roundi(ReglesDepenses.chance_de_controle(ville.declaration) * 100.0),
		"declaration_amende": ReglesDepenses.amende_du_controle(ville, ville.declaration),
		"travailleurs_utilises": travail["utilises"], "travailleurs_disponibles": travail["disponibles"],
		"a_l_arret": travail["batiments_a_l_arret"], "entretien": p["entretien"],
		# Les quartiers illuminés (21.5) : combien en ce moment, et le conseil pour le plus proche de l'être.
		"quartiers_illumines": _compter_les_illumines(p),
		# Les premiers pas du règne (21.7) : le prochain à faire ("" quand tout est fait) et combien sont faits.
		"premier_pas": String(ReglesJalons.prochain(ville).get("texte", "")),
		"premiers_pas_faits": ville.jalons.size(), "premiers_pas_total": DonneesJalons.JALONS.size(),
		"quartier_conseil": conseil_du_quartier(_quartier_presque(p)),
		"quartier_presque": (_quartier_presque(p).get("quartier", Vector2i(-1, -1))),
	}


static func _quartiers_de(p: Dictionary) -> Array:
	return p.get("quartiers", [])


static func _compter_les_illumines(p: Dictionary) -> int:
	var n := 0
	for q: Dictionary in _quartiers_de(p):
		if q["illumine"]:
			n += 1
	return n


## Le quartier presque illuminé auquel il manque le moins de maisons allumées ({} s'il n'y en a pas). À égalité, le
## premier dans l'ordre de lecture de la carte.
static func _quartier_presque(p: Dictionary) -> Dictionary:
	var meilleur := {}
	for q: Dictionary in _quartiers_de(p):
		if not ReglesQuartiers.est_presque_illumine(q):
			continue
		if meilleur.is_empty() or ReglesQuartiers.maisons_a_allumer(q) < ReglesQuartiers.maisons_a_allumer(meilleur):
			meilleur = q
	return meilleur


## Ce qu'il manque à un quartier presque illuminé, en une phrase simple ("" s'il n'y en a pas).
## Exemple : « Presque illuminé : il manque l'eau à 2 habitations ».
static func conseil_du_quartier(q: Dictionary) -> String:
	if q.is_empty():
		return ""
	var service := ReglesQuartiers.service_le_plus_manquant(q)
	if service == "":
		return "Presque illuminé : encore un peu de patience"
	var combien: int = int(q["sans_nourriture"]) if service == DonneesServices.SERVICE_NOURRITURE \
			else int((q["manques"] as Dictionary).get(service, 0))
	return "Presque : il manque %s à %s" % [_article(service), Journal.accorde(combien, "habitation", "habitations")]


## « l'eau », « la nourriture », « les loisirs »… (le nom simple du service, avec son article).
static func _article(service: String) -> String:
	var nom := String(DonneesServices.NOM_DU_SERVICE[service])
	match service:
		"eau", "hygiene", "education":
			return "l'" + nom
		"divertissement":
			return "les " + nom
		_:
			return "la " + nom


## Comment se calcule le sacrifice affiché, avec la déclaration et le bonus du Colosse du moment
## (mission 2 : « 3 par âme » seul était faux pour une déclaration arrangée ou truquée).
## Exemples : « 3 oboles par âme », « 3 oboles par âme déclarée (75 % des âmes) · −10 % (Colosse) ».
static func detail_du_sacrifice(ville: Ville) -> String:
	var part: int = DonneesEconomie.DECLARATION[ville.declaration]["part"]
	var texte := "%s or par habitant" % _chiffre(ReglesDifficulte.taxe_par_habitant(ville))
	if part < 100:
		texte += " déclaré (%d %% des habitants)" % part
	if ReglesColosse.facteur_du_sacrifice(ville) < 1.0:
		texte += " · −%d %% (Colosse)" % roundi(DonneesColosse.PART_DU_SACRIFICE_EN_MOINS * 100.0)
	return texte


## Le décret en cours, prêt à afficher : { nom, condition, valeur, cible, rempli, mois } ; {} sans décret (an 1).
## Les mots viennent de data/ (noms des bâtiments, des caprices) ; la règle, de ReglesDecrets.
## `couverture` : celle de la ville si on l'a déjà (voir photo), sinon {}.
static func decret_affiche(ville: Ville, couverture: Dictionary = {}) -> Dictionary:
	if ville.decret == DonneesDecrets.AUCUN:
		return {}
	var definition: Dictionary = DonneesDecrets.DEFINITIONS[ville.decret]
	var progression := ReglesDecrets.progression(ville, couverture)
	var nom_du_batiment := String(DonneesBatiments.BATIMENTS[definition["batiment"]]["nom"]) if definition.has("batiment") else ""
	var condition := ""
	match definition["genre"]:
		"gain_de_batiments":
			condition = "Bâtir %d « %s » de plus" % [progression["cible"], nom_du_batiment]
		"pas_plus_de_batiments":
			var noms: Array[String] = []
			for batiment: String in definition.get("batiments", [definition["batiment"]]):
				noms.append(String(DonneesBatiments.BATIMENTS[batiment]["nom"]))
			# Mission 2 : « Ne poser aucun : Bassin d'oubli, Fontaine d'oubli » se lisait mal ; on dit « ni … ni … ».
			var entre_guillemets: Array[String] = []
			for nom in noms:
				entre_guillemets.append("« %s »" % nom)
			condition = ("Ne poser aucun %s" % entre_guillemets[0]) if entre_guillemets.size() == 1 \
					else "Ne poser ni %s" % " ni ".join(entre_guillemets)
		"batiments_presents":
			condition = "Avoir %d « %s »" % [progression["cible"], nom_du_batiment]
		"batiments_par_habitations":
			# Mission 2 : la cible suit la ville (un poste pour N habitations occupées) ; on dit pourquoi elle monte.
			var par: Array = definition["habitations_par_batiment"]
			var n: int = par[mini(ReglesDecrets.niveau_du_roi(ville.date.an), par.size() - 1)]
			condition = "Avoir %d « %s » (1 pour %d habitations occupées)" % [progression["cible"], nom_du_batiment, n]
		"maisons_servies":
			condition = "%d %% des habitations servies par %d services" % [progression["cible"], definition["services"]]
		# Session « jouable » (REGLES.md 21.6).
		"or_garde":
			condition = "Avoir au moins %s or au mois %d, avant la taxe" % [Aide._milliers(int(progression["cible"])), DonneesDecrets.MOIS_DU_JUGEMENT]
		"perte_de_batiments":
			condition = "Démolir %d temple, autel ou théâtre, sans le remplacer" % progression["cible"]
		_:
			condition = "+%d %% d'habitants dans l'année" % progression["cible"]
	# Session « jouable » : pour « Deuil », le lieu dont la démolition prive le moins de maisons (un conseil).
	var conseil := Vector2i(-1, -1)
	if definition["genre"] == "perte_de_batiments" and not progression["rempli"]:
		conseil = ReglesDecrets.lieu_conseille_pour_le_deuil(ville)
	var nom_du_conseil := "" if conseil.x < 0 else String(DonneesBatiments.BATIMENTS[ReglesCarte.lire_case(ville.carte, conseil.x, conseil.y).batiment]["nom"])
	return {"nom": definition["nom"], "genre": definition["genre"], "conseil": conseil, "nom_du_conseil": nom_du_conseil,
			"condition": condition, "valeur": progression["valeur"], "cible": progression["cible"],
			"rempli": progression["rempli"], "mois": DonneesDecrets.MOIS_DU_JUGEMENT,
			# La part du trésor prise si le décret est raté (5 % avec la couronne du Colosse, 17.4).
			"penalite": roundi(ReglesColosse.part_de_la_penalite(ville) * 100.0)}


## Un nombre à virgule écrit simplement : « 3 », « 4,5 ».
static func _chiffre(valeur: float) -> String:
	if is_equal_approx(valeur, roundf(valeur)):
		return "%d" % roundi(valeur)
	return ("%.1f" % valeur).replace(".", ",")



## La difficulté et les grâces du Roi qui restent, pour la bulle de la date : [nom, nombre, « s », « s »].
static func _difficulte_en_mots(ville: Ville) -> Array:
	var restantes := maxi(0, int(ReglesDifficulte.valeur(ville, "graces_du_roi")) - ville.graces_utilisees)
	var s := "s" if restantes > 1 else ""
	return [ReglesDifficulte.nom(ville.difficulte), restantes, s, s]


## Nouvelles terres : le prix de la prochaine terre si l'on peut en acheter une tout de suite (le Roi la vend et l'or
## suffit), sinon -1.
static func prix_d_une_terre_achetable(ville: Ville) -> int:
	for terre in DonneesTerres.TERRES:
		if ReglesTerres.raison_du_refus(ville, terre) == ReglesTerres.ACHAT_POSSIBLE:
			return ReglesTerres.prix_de_la_prochaine(ville)
	return -1
