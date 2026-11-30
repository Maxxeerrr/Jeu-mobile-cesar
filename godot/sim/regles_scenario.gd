class_name ReglesScenario
extends RefCounted
## Victoire et défaite (REGLES.md, section 13). Traduit l'état de la ville en
## « la partie continue », « victoire » ou « défaite ».


## Appelé à la fin de chaque mois, une fois la ville mise à jour.
## `date_du_mois` : le mois qui vient de se terminer (avant le changement de date).
##
## Ordre (REGLES.md, 17.1) :
## 1. défaite par la dette ;
## 2. défaite « ville vidée » ;
## 3. fin du règne : le mois 12 de l'an limite est terminé (fin normale, sur le score).
## Une fois la partie terminée, la première fin est gardée. Le palier atteint (17.2) est mis à jour à chaque mois.
static func verifier_la_fin(ville: Ville, date_du_mois: DateJeu) -> void:
	var habitants := ReglesMaisons.population(ville)

	ville.population_max = maxi(ville.population_max, habitants)
	ville.palier = maxi(ville.palier, palier_pour(habitants))

	# Le compteur de ville vidée avance même en partie libre.
	if ville.population_max > DonneesScenario.SEUIL_DE_VILLE_PEUPLEE and habitants < DonneesScenario.SEUIL_DE_VILLE_VIDE:
		ville.mois_de_ville_videe += 1
	else:
		ville.mois_de_ville_videe = 0

	if ville.fin != DonneesScenario.FIN_AUCUNE:
		return

	if ReglesTemps.est_vaincue_par_la_dette(ville):
		_terminer(ville, DonneesScenario.FIN_DEFAITE, DonneesScenario.RAISON_DETTE, date_du_mois)
	elif ville.mois_de_ville_videe >= DonneesScenario.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE:
		_terminer(ville, DonneesScenario.FIN_DEFAITE, DonneesScenario.RAISON_VILLE_VIDEE, date_du_mois)
	elif not ville.partie_libre and date_du_mois.an >= DonneesScenario.AN_LIMITE \
			and date_du_mois.mois >= DonneesTemps.MOIS_PAR_AN:
		_terminer(ville, DonneesScenario.FIN_VICTOIRE, DonneesScenario.RAISON_FIN_DU_REGNE, date_du_mois)


## Le palier (1 à 5) que vaut ce nombre d'âmes ; 0 sous le premier.
static func palier_pour(habitants: int) -> int:
	var palier := 0
	for seuil in DonneesScenario.PALIERS_D_AMES:
		if habitants >= seuil:
			palier += 1
	return palier


## Le nom d'un palier (1 à 5) ; "" pour 0.
static func nom_du_palier(palier: int) -> String:
	return "" if palier <= 0 else DonneesScenario.NOMS_DES_PALIERS[mini(palier, DonneesScenario.NOMS_DES_PALIERS.size()) - 1]


## Les âmes qu'il faut pour le palier suivant ; -1 si le dernier est atteint.
static func ames_du_palier_suivant(ville: Ville) -> int:
	if ville.palier >= DonneesScenario.PALIERS_D_AMES.size():
		return -1
	return DonneesScenario.PALIERS_D_AMES[ville.palier]


## Le score (17.5) : âmes actuelles + points par palier atteint + points par étage du Colosse bâti.
## `population` : les âmes si on les a déjà comptées sur l'état actuel (-1 : on les compte ici).
static func score(ville: Ville, population: int = -1) -> int:
	var ames := population if population >= 0 else ReglesMaisons.population(ville)
	return ames + ville.palier * DonneesScenario.POINTS_PAR_PALIER \
			+ ville.etages_du_colosse * DonneesScenario.POINTS_PAR_ETAGE_DU_COLOSSE \
			+ ville.quartiers_illumines * DonneesQuartiers.POINTS_PAR_QUARTIER \
			+ ville.demandes_tenues * DonneesDemandes.POINTS_D_UNE_DEMANDE_TENUE


static func _terminer(ville: Ville, fin: String, raison: String, date_du_mois: DateJeu) -> void:
	ville.fin = fin
	ville.raison_de_la_fin = raison
	ville.fin_an = date_du_mois.an
	ville.fin_mois = date_du_mois.mois


## Après la fin du règne : « Continuer à jouer ». Plus de date limite (le score est figé) ;
## seules la dette et la ville vidée peuvent encore mettre fin à la partie.
## Renvoie false si la partie n'était pas gagnée.
static func continuer_en_partie_libre(ville: Ville) -> bool:
	if ville.fin != DonneesScenario.FIN_VICTOIRE:
		return false
	ville.fin = DonneesScenario.FIN_AUCUNE
	ville.raison_de_la_fin = ""
	ville.partie_libre = true
	return true


## Les mois qu'il reste avant la fin de l'an limite (0 : c'est le dernier mois).
## En partie libre, il n'y a plus de limite : renvoie -1.
static func mois_restants(ville: Ville) -> int:
	if ville.partie_libre:
		return -1
	return (DonneesScenario.AN_LIMITE - ville.date.an) * DonneesTemps.MOIS_PAR_AN + (DonneesTemps.MOIS_PAR_AN - ville.date.mois)


## L'objectif est-il en danger : on est dans les derniers mois ?
static func objectif_en_alerte(ville: Ville) -> bool:
	var restants := mois_restants(ville)
	return restants >= 0 and restants < DonneesScenario.MOIS_D_ALERTE_AVANT_LA_LIMITE
