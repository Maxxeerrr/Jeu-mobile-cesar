class_name ReglesTemps
extends RefCounted
## Le temps qui passe : un mois de la ville (traduction de src/sim/temps.ts).


## Ce que les fermes produisent en un mois : plus au bord de l'eau, rien
## pendant une inondation, moitié moins une année de mauvaise récolte.
static func production_du_mois(ville: Ville) -> int:
	return ReglesImprevus.production_des_fermes(ville)


## Ce que mangent en un mois un nombre donné d'habitants.
static func consommation_pour(habitants: int) -> int:
	# 1 unité pour 10 habitants : 25 habitants mangent 3 unités, pas 2,5.
	# (Piège GDScript : 25 / 10 vaudrait 2 entre entiers, d'où le float.)
	return ceili(habitants / float(DonneesEconomie.HABITANTS_NOURRIS_PAR_UNITE))


## Ce que la ville mange en un mois, d'après sa population.
static func consommation_du_mois(ville: Ville) -> int:
	return consommation_pour(ReglesMaisons.population(ville))


## Fait passer **un mois** à la ville, dans l'ordre de REGLES.md (sections 5,
## 10 et 11) :
##
## 0. les imprévus arrivent (feux, crue, mauvaise récolte, épidémie,
##    effondrement) — tout le hasard passe par `hasard` ; puis les
##    travailleurs sont répartis (un bâtiment sans eux est à l'arrêt) ;
## 1. les fermes récoltent, et le blé entre au grenier (le surplus est perdu) ;
## 2. les marchés distribuent s'il reste du blé — jugé **maintenant**, juste
##    après la récolte ;
## 3. les habitants mangent ; s'il en manque, c'est un mois de famine, et une
##    famine trop longue fait abandonner des habitations ;
## 4. l'impôt rentre, au taux choisi — sauf si le mécontentement était déjà
##    au seuil de refus en début de mois ;
## 5. l'entretien des bâtiments se paie, puis le tribut s'il tombe ce mois-ci
##    (le trésor peut passer sous zéro) ;
## 6. le mécontentement bouge ; à 100, c'est l'émeute ;
## 7. les habitations évoluent, en sachant si les marchés ont distribué ;
## 8. les bâtiments vieillissent, la date avance, et on compte les mois de dette.
##
## Conséquence voulue : la ville qui mange ses dernières unités ce mois-ci a
## quand même été nourrie ce mois-ci. La famine ne frappe que le mois suivant.
##
## Renvoie le rapport du mois (un dictionnaire) : population, ble_produit,
## ble_stocke, ble_perdu, nourriture_distribuee, ble_consomme, ble_manquant,
## impots, impot_refuse, entretien, tribut, tribut_impaye, famine,
## habitations_abandonnees, mecontentement, emeute, mois_de_dette, defaite,
## imprevus, travail (voir ReglesMainDOeuvre.repartir), fin (voir ReglesScenario).
static func passer_un_mois(ville: Ville, hasard: Callable) -> Dictionary:
	# Le mois qui va se terminer (la date avance à la fin).
	var date_du_mois := DateJeu.new(ville.date.an, ville.date.mois)
	var imprevus := ReglesImprevus.subir_les_imprevus(ville, hasard)
	var travail := ReglesMainDOeuvre.repartir(ville)
	var habitants := ReglesMaisons.population(ville)

	var ble_produit := production_du_mois(ville)
	# Seuls les greniers qui ont leurs travailleurs reçoivent la récolte ;
	# le blé déjà stocké, lui, reste.
	var place := maxi(0, ReglesVille.capacite_de_reception(ville) - ville.ble)
	var ble_stocke := mini(ble_produit, place)

	ville.ble += ble_stocke

	var nourriture_distribuee := ville.ble > 0

	# On repart du même nombre d'habitants que l'impôt : le rapport du mois
	# serait incohérent si les deux comptaient la ville à deux moments.
	var voulu := consommation_pour(habitants)
	var ble_consomme := mini(voulu, ville.ble)

	ville.ble -= ble_consomme

	var ble_manquant := voulu - ble_consomme
	var famine := ble_manquant > 0
	var habitations_abandonnees := ReglesMecontentement.compter_la_famine(ville, famine)

	var impot_refuse := ReglesMecontentement.refus_de_l_impot(ville)
	# Cinquième étage du Colosse (17.4) : impôt un peu plus fort.
	var impots := 0 if impot_refuse else floori(ReglesDepenses.impot_pour(habitants, ville.taux_d_impot) * ReglesColosse.facteur_de_l_impot(ville))
	# Les quartiers illuminés (21.5) : leurs habitants, comptés à la fin du mois dernier, paient un peu plus.
	var bonus_des_quartiers := 0 if impot_refuse else \
			floori(ReglesDepenses.impot_pour(ville.habitants_illumines, ville.taux_d_impot) * DonneesQuartiers.BONUS_D_IMPOT)
	impots += bonus_des_quartiers

	ville.tresor += impots

	var entretien := ReglesDepenses.entretien_du_mois(ville)

	ville.tresor -= entretien

	# Le décret est jugé sur le trésor d'avant le prélèvement du sacrifice (REGLES.md, 15.3).
	var tresor_avant_le_prelevement := ville.tresor

	# Le tribut compte les habitants au moment de l'échéance, donc après les
	# abandons de la famine.
	# L'audit (section 14) : on paie pour les âmes déclarées ; si le contrôle
	# tombe, on paie tout, plus l'amende. Une déclaration honnête ne tire
	# aucun hasard.
	var tribut := 0
	var amende := 0
	var controle := false
	var declaration := ville.declaration
	if ReglesDepenses.est_le_mois_du_tribut(ville.date):
		tribut = ReglesDepenses.tribut_declare(ville, declaration)
		controle = Hasard.arrive(hasard, ReglesDepenses.chance_de_controle(declaration))
		if controle:
			amende = ReglesDepenses.amende_du_controle(ville, declaration)
			tribut = ReglesDepenses.tribut_prevu(ville)
		# La déclaration repart à « honnête » pour l'année suivante.
		ville.declaration = DonneesEconomie.DECLARATION_DE_DEPART
	var tribut_impaye := tribut + amende > 0 and ville.tresor < tribut + amende

	# La grâce du Roi (REGLES.md, 21.3) : quand la taxe (et l'amende) dépasse le trésor, le Roi prend ce qui reste
	# et efface le reste, un nombre limité de fois par règne. La taxe n'est alors pas « impayée » (pas de colère).
	var grace := 0
	if tribut_impaye and ville.graces_utilisees < int(ReglesDifficulte.valeur(ville, "graces_du_roi")):
		ville.graces_utilisees += 1
		grace = tribut + amende - maxi(ville.tresor, 0)
		tribut_impaye = false

	ville.tresor -= tribut + amende - grace

	# Les décrets du Roi (section 15) : jugés au mois 12, juste après le sacrifice et l'amende.
	var decret := {}
	if not ville.decrets_ignores and ReglesDecrets.est_le_mois_du_jugement(ville.date):
		decret = ReglesDecrets.juger(ville, tresor_avant_le_prelevement)
	# Les demandes du Roi (section 22, nuit 5) : jugées à la fin du mois 9.
	var demande_jugee := {}
	if not ville.decrets_ignores and ReglesDemandes.est_le_mois_du_verdict(ville.date):
		demande_jugee = ReglesDemandes.juger(ville)

	ReglesMecontentement.mettre_a_jour_le_mecontentement(ville, {"famine": famine, "tribut_impaye": tribut_impaye, "controle": controle})

	var emeute := ReglesMecontentement.declencher_l_emeute(ville)
	noter_les_ruines(ville, [imprevus["batiments_brules"], imprevus["effondrements"], emeute])

	ReglesMaisons.faire_evoluer_les_maisons(ville, nourriture_distribuee)
	# Une habitation qui monte peut ouvrir des cadenas (section 18).
	ReglesOuverture.mettre_a_jour(ville)
	# Les quartiers illuminés de fin de mois (21.5).
	var quartiers_avant := ville.quartiers_record
	var illumines_avant := ville.quartiers_illumines
	# (Avec la nourriture du repas de ce mois, comme les maisons qui viennent d'évoluer : un grenier vidé par le
	# repas n'éteint pas les quartiers.)
	ReglesQuartiers.compter(ville, ReglesRayons.couverture_de_la_ville(ville, nourriture_distribuee))
	# Les premiers pas du règne (21.7) : ceux que le mois a remplis (l'affichage les coche aussi dès une pose).
	var jalons := ReglesJalons.verifier(ville)
	ReglesImprevus.vieillir_la_ville(ville)
	avancer_la_date(ville)
	# « Retour » ne défait que ce qui a été posé ou démoli pendant le mois (REGLES.md, section 3, session J1).
	ville.historique.clear()
	# Annoncé quand on entre au mois 1 (la ville est déjà celle du nouveau mois).
	var decret_annonce := ReglesDecrets.annoncer(ville, hasard) if not ville.decrets_ignores and ReglesDecrets.est_le_mois_d_annonce(ville.date) else DonneesDecrets.AUCUN
	var demande_annoncee := ReglesDemandes.annoncer(ville, hasard) \
			if not ville.decrets_ignores and ville.fin == DonneesScenario.FIN_AUCUNE and ReglesDemandes.est_le_mois_d_annonce(ville.date) else DonneesDemandes.AUCUNE

	ville.mois_de_dette = ville.mois_de_dette + 1 if ville.tresor < 0 else 0

	# La partie est-elle finie ? Un palier atteint ? (REGLES.md, sections 13 et 17)
	var palier_avant := ville.palier
	ReglesScenario.verifier_la_fin(ville, date_du_mois)

	return {
		"population": habitants,
		"ble_produit": ble_produit,
		"ble_stocke": ble_stocke,
		"ble_perdu": ble_produit - ble_stocke,
		"nourriture_distribuee": nourriture_distribuee,
		"ble_consomme": ble_consomme,
		"ble_manquant": ble_manquant,
		"impots": impots,
		"impot_refuse": impot_refuse,
		"entretien": entretien,
		"tribut": tribut,
		"tribut_impaye": tribut_impaye,
		# La part de la taxe effacée par la grâce du Roi (21.3) ; 0 s'il n'y a pas eu de grâce.
		"grace_du_roi": grace,
		"amende": amende,
		"controle": controle,
		"declaration": declaration,
		"decret": decret,
		"decret_annonce": decret_annonce,
		# Les demandes du Roi (section 22) : le verdict de ce mois ({} sinon) et la demande annoncée ("" sinon).
		"demande_jugee": demande_jugee,
		"demande_annoncee": demande_annoncee,
		"famine": famine,
		"habitations_abandonnees": habitations_abandonnees,
		"mecontentement": ville.mecontentement,
		"emeute": emeute,
		"mois_de_dette": ville.mois_de_dette,
		"defaite": est_vaincue_par_la_dette(ville),
		"imprevus": imprevus,
		"travail": travail,
		"fin": ville.fin,
		# Les quartiers illuminés (21.5) : combien à la fin du mois, le bonus d'impôt payé ce mois-ci, et si un nouveau
		# record vient d'être battu (pour l'annoncer).
		"quartiers_illumines": ville.quartiers_illumines,
		"bonus_des_quartiers": bonus_des_quartiers,
		"nouveau_record_de_quartiers": ville.quartiers_record > quartiers_avant,
		# Combien de quartiers illuminés se sont éteints ce mois-ci (0 si aucun) : pour le dire au joueur.
		"quartiers_eteints": maxi(0, illumines_avant - ville.quartiers_illumines),
		# Les premiers pas remplis ce mois-ci (21.7).
		"jalons": jalons,
		# Le palier atteint ce mois-ci (17.2) ; 0 si aucun.
		"palier_atteint": ville.palier if ville.palier > palier_avant else 0,
	}


## Nuit 5 (REGLES.md 22.3) : retient ce que le feu, un éboulement ou la révolte ont détruit ce mois-ci ({ case: bâtiment }),
## et oublie les cases où quelque chose a été rebâti. Ne change aucune règle : l'affichage propose de reconstruire.
static func noter_les_ruines(ville: Ville, listes: Array) -> void:
	for p: Vector2i in ville.ruines.keys():
		if ReglesCarte.lire_case(ville.carte, p.x, p.y).batiment != Case.AUCUN_BATIMENT:
			ville.ruines.erase(p)
	for liste in listes:
		for perdu in liste:
			ville.ruines[Vector2i(int(perdu["x"]), int(perdu["y"]))] = String(perdu["batiment"])


## Trop de mois d'affilée avec un trésor négatif : la partie est perdue.
static func est_vaincue_par_la_dette(ville: Ville) -> bool:
	return ville.mois_de_dette >= DonneesEconomie.MOIS_DE_DETTE_AVANT_DEFAITE


## Avance la date d'un mois, en changeant d'année après le douzième.
static func avancer_la_date(ville: Ville) -> void:
	if ville.date.mois < DonneesTemps.MOIS_PAR_AN:
		ville.date.mois += 1
		return

	# La courbe du règne (mission 2) : les âmes à la fin de chaque année. Ne sert qu'à raconter.
	ville.ames_par_an.append(ReglesMaisons.population(ville))
	ville.date.mois = 1
	ville.date.an += 1


## Le nombre de mois écoulés depuis une date.
static func mois_ecoules(ville: Ville, depuis: DateJeu) -> int:
	return (ville.date.an - depuis.an) * DonneesTemps.MOIS_PAR_AN + (ville.date.mois - depuis.mois)
