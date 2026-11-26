class_name ReglesDifficulte
extends RefCounted
## Lit les réglages de la difficulté de la partie (REGLES.md, section 21 ; data/donnees_difficulte.gd).
## Logique pure : aucun nœud, aucun affichage.


## La valeur d'un réglage pour cette ville. Un réglage d'essai (posé par un outil d'équilibrage, jamais par le jeu)
## passe avant celui de la difficulté.
static func valeur(ville: Ville, cle: String) -> Variant:
	if ville.reglages_d_essai.has(cle):
		return ville.reglages_d_essai[cle]
	return DonneesDifficulte.REGLAGES[difficulte_connue(ville.difficulte)][cle]


## Une difficulté inconnue (sauvegarde abîmée) vaut la difficulté de départ.
static func difficulte_connue(difficulte: String) -> String:
	return difficulte if DonneesDifficulte.REGLAGES.has(difficulte) else DonneesDifficulte.DIFFICULTE_DE_DEPART


## La taxe du Roi par habitant cette année (selon l'humeur du Roi, comme les ordres : 17.6).
static func taxe_par_habitant(ville: Ville) -> float:
	var taxes: Array = valeur(ville, "taxe_par_habitant")
	return float(taxes[mini(ReglesDecrets.niveau_du_roi(ville.date.an), taxes.size() - 1)])


## Les frais d'un bâtiment, multipliés par le réglage (arrondis vers le haut ; 0 reste 0).
static func frais(ville: Ville, frais_de_base: int) -> int:
	var facteur := float(valeur(ville, "facteur_des_frais"))
	return frais_de_base if is_equal_approx(facteur, 1.0) else ceili(frais_de_base * facteur)


static func facteur_des_imprevus(ville: Ville) -> float:
	return float(valeur(ville, "facteur_des_imprevus"))


static func couts_des_etages(ville: Ville) -> Array:
	return valeur(ville, "couts_des_etages")


static func nom(difficulte: String) -> String:
	return DonneesDifficulte.NOMS[difficulte_connue(difficulte)]
