class_name ReglesColosse
extends RefCounted
## Le Colosse (REGLES.md, sections 17.3 et 17.4). Logique pure : aucun nœud, aucun affichage.
## Un étage se bâtit avec un sceau gagné (section 15) **et** ses oboles.


static func nombre_d_etages() -> int:
	return DonneesColosse.NOMS_DES_ETAGES.size()


## Le prix du prochain étage ; -1 si le Colosse est terminé.
static func cout_du_prochain_etage(ville: Ville) -> int:
	if ville.etages_du_colosse >= nombre_d_etages():
		return -1
	return int(ReglesDifficulte.couts_des_etages(ville)[ville.etages_du_colosse])


## Un sceau attend-il son étage ? (Le joueur a gagné plus de sceaux qu'il n'a bâti d'étages.)
static func a_un_sceau_en_attente(ville: Ville) -> bool:
	return ville.sceaux > ville.etages_du_colosse and ville.etages_du_colosse < nombre_d_etages()


## Peut-on bâtir l'étage suivant maintenant ? Il faut un sceau en attente et assez d'oboles.
static func peut_batir_l_etage(ville: Ville) -> bool:
	return a_un_sceau_en_attente(ville) and ville.tresor >= cout_du_prochain_etage(ville)


## Bâtit l'étage suivant (le prix est prélevé tout de suite). Renvoie false si ce n'est pas possible.
static func batir_l_etage(ville: Ville) -> bool:
	if not peut_batir_l_etage(ville):
		return false
	ville.tresor -= cout_du_prochain_etage(ville)
	ville.etages_du_colosse += 1
	return true


## Le bonus de cet étage est-il acquis ?
static func a_le_bonus(ville: Ville, etage: int) -> bool:
	return ville.etages_du_colosse >= etage


## Ce que les étages bâtis changent aux règles (lu par les règles concernées).
static func facteur_des_flammes(ville: Ville) -> float:
	return 1.0 - DonneesColosse.PART_DES_FLAMMES_EN_MOINS if a_le_bonus(ville, DonneesColosse.ETAGE_MOINS_DE_FLAMMES) else 1.0


static func offrandes_en_plus_par_jardin(ville: Ville) -> int:
	return DonneesColosse.OFFRANDES_EN_PLUS_PAR_JARDIN if a_le_bonus(ville, DonneesColosse.ETAGE_JARDINS) else 0


static func facteur_du_sacrifice(ville: Ville) -> float:
	return 1.0 - DonneesColosse.PART_DU_SACRIFICE_EN_MOINS if a_le_bonus(ville, DonneesColosse.ETAGE_SACRIFICE) else 1.0


static func calme_en_plus(ville: Ville) -> int:
	return DonneesColosse.CALME_EN_PLUS_PAR_MOIS if a_le_bonus(ville, DonneesColosse.ETAGE_CALME) else 0


static func facteur_de_l_impot(ville: Ville) -> float:
	return 1.0 + DonneesColosse.PART_D_IMPOT_EN_PLUS if a_le_bonus(ville, DonneesColosse.ETAGE_IMPOT) else 1.0


static func part_de_la_penalite(ville: Ville) -> float:
	return DonneesColosse.PENALITE_AVEC_LA_COURONNE if a_le_bonus(ville, DonneesColosse.ETAGE_COURONNE) \
			else DonneesDecrets.PENALITE_PART_DU_TRESOR
