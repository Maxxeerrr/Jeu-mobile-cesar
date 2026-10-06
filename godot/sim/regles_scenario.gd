class_name ReglesScenario
extends RefCounted
## Victoire et défaite (REGLES.md, section 13). Traduit l'état de la ville en
## « la partie continue », « victoire » ou « défaite ».


## Appelé à la fin de chaque mois, une fois la ville mise à jour.
## `date_du_mois` : le mois qui vient de se terminer (avant le changement de date).
##
## Ordre (la victoire passe en premier en cas d'égalité) :
## 1. victoire : l'objectif de population est atteint ;
## 2. défaite par la dette ;
## 3. défaite « ville vidée » ;
## 4. défaite par le temps : l'an limite est terminé.
## Une fois la partie terminée, la première fin est gardée.
static func verifier_la_fin(ville: Ville, date_du_mois: DateJeu) -> void:
	var habitants := ReglesMaisons.population(ville)

	ville.population_max = maxi(ville.population_max, habitants)

	# Le compteur de ville vidée avance même en partie libre.
	if ville.population_max > DonneesScenario.SEUIL_DE_VILLE_PEUPLEE and habitants < DonneesScenario.SEUIL_DE_VILLE_VIDE:
		ville.mois_de_ville_videe += 1
	else:
		ville.mois_de_ville_videe = 0

	if ville.fin != DonneesScenario.FIN_AUCUNE:
		return

	if not ville.partie_libre and habitants >= DonneesScenario.OBJECTIF_DE_POPULATION:
		_terminer(ville, DonneesScenario.FIN_VICTOIRE, "", date_du_mois)
	elif ReglesTemps.est_vaincue_par_la_dette(ville):
		_terminer(ville, DonneesScenario.FIN_DEFAITE, DonneesScenario.RAISON_DETTE, date_du_mois)
	elif ville.mois_de_ville_videe >= DonneesScenario.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE:
		_terminer(ville, DonneesScenario.FIN_DEFAITE, DonneesScenario.RAISON_VILLE_VIDEE, date_du_mois)
	elif not ville.partie_libre and date_du_mois.an >= DonneesScenario.AN_LIMITE \
			and date_du_mois.mois >= DonneesTemps.MOIS_PAR_AN:
		_terminer(ville, DonneesScenario.FIN_DEFAITE, DonneesScenario.RAISON_TEMPS, date_du_mois)


static func _terminer(ville: Ville, fin: String, raison: String, date_du_mois: DateJeu) -> void:
	ville.fin = fin
	ville.raison_de_la_fin = raison
	ville.fin_an = date_du_mois.an
	ville.fin_mois = date_du_mois.mois


## Après la victoire : « Continuer à jouer ». Plus d'objectif ni de date limite ;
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
