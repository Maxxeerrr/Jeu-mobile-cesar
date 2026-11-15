class_name DonneesDecrets
extends RefCounted
## Les décrets du Roi Sans-Tête, recopiés de REGLES.md (section 15, validée par Max le 2026-11-15).
## Les valeurs de départ des caprices sont à recalibrer par simulation (tâche D4).

## Un décret par an, de l'an 2 à l'an 10 (l'an 1 est exempté, comme le tribut).
const PREMIER_AN: int = 2
const DERNIER_AN: int = 10
## Annoncé au mois 1, jugé au mois 12, au moment du prélèvement du sacrifice (15.1).
const MOIS_D_ANNONCE: int = 1
const MOIS_DU_JUGEMENT: int = 12

## Décret raté : pénalité de 10 % du trésor du mois 12 mesuré AVANT le prélèvement, plafonnée au trésor
## restant, et +5 de mécontentement (15.3 et 15.7).
const PENALITE_PART_DU_TRESOR: float = 0.10
const MECONTENTEMENT_D_UN_ECHEC: int = 5

## Aucun décret en cours.
const AUCUN: String = ""

## Les cinq caprices (15.2). Genres de condition :
##   gain_de_batiments      : `cible` bâtiments de plus qu'au mois 1 (bâtiments en marche) ;
##   pas_plus_de_batiments  : jamais plus de bâtiments qu'au mois 1 (`cible` = 0 posé de plus) ;
##   batiments_presents     : au moins `cible` bâtiments en marche ;
##   maisons_servies        : au moins `cible` % des habitations occupées servies par `services` services ou plus ;
##   gain_d_ames            : au moins `cible` % d'âmes de plus qu'au mois 1.
const CAPRICES: Array[String] = ["veillees", "silence", "gardiens", "ville_vivante", "grande_ville"]
const DEFINITIONS: Dictionary = {
	"veillees": {"nom": "Veillées", "genre": "gain_de_batiments", "batiment": "petitAutel", "cible": 2},
	"silence": {"nom": "Silence", "genre": "pas_plus_de_batiments", "batiment": "bassin", "cible": 0},
	"gardiens": {"nom": "Gardiens", "genre": "batiments_presents", "batiment": "vigiles", "cible": 3},
	"ville_vivante": {"nom": "Ville vivante", "genre": "maisons_servies", "services": 2, "cible": 40},
	"grande_ville": {"nom": "Grande ville", "genre": "gain_d_ames", "cible": 20},
}
