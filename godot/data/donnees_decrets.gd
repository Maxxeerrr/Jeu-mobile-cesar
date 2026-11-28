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

## Les trois humeurs du Roi (REGLES.md, 17.6, session J5) : la cible d'un décret monte avec les années.
## Niveau 0 jusqu'à l'an 4, niveau 1 jusqu'à l'an 7, niveau 2 ensuite.
const DERNIER_AN_DES_NIVEAUX: Array[int] = [4, 7]
## « Grande ville » n'est tirée que jusqu'à cet an (la carte se remplit ensuite, 15.10).
const DERNIER_AN_DE_GRANDE_VILLE: int = 6

## Les cinq caprices (15.2, durcis en J5 : 17.6). Genres de condition :
##   gain_de_batiments          : `cibles[niveau]` bâtiments de plus qu'au mois 1 (bâtiments en marche) ;
##   pas_plus_de_batiments      : aucun des `batiments` posé de plus qu'au mois 1 ;
##   batiments_par_habitations  : au moins un `batiment` en marche pour `habitations_par_batiment[niveau]` habitations
##                                occupées (au moins `cible`) ;
##   maisons_servies            : au moins `cibles[niveau]` % des habitations occupées servies par `services` services ;
##   gain_d_ames                : au moins `cibles[niveau]` % d'âmes de plus qu'au mois 1.
## `cible` : la valeur de départ de D3 (gardée pour mémoire et comme minimum).
## Session « jouable » (REGLES.md 21.6, à relire) : « Maisons bien servies » (ville_vivante) et « Pas de fontaine »
## (silence) étaient tenus sans rien faire (17 fois sur 17 et 10 sur 10 par l'expert qui ignore les ordres). Ils ne
## sont plus tirés (leurs définitions restent : une ancienne sauvegarde peut en avoir un en cours) ; « Garder de
## l'or » et « Deuil » les remplacent.
##   or_garde            : au mois 12, le trésor (avant la taxe du Roi) vaut au moins `part_de_janvier` du trésor du
##                         mois 1, **plus** `or_par_habitant[niveau]` or par habitant compté au mois 1 (un joueur riche
##                         doit renoncer à une grosse dépense de l'année, comme un étage du Colosse) ;
##   perte_de_batiments  : au mois 12, au moins `cible` bâtiment(s) de `services` de moins qu'au mois 1 (bâtiments
##                         existants, en marche ou non).
const CAPRICES: Array[String] = ["veillees", "gardiens", "garder_l_or", "deuil", "grande_ville"]
const DEFINITIONS: Dictionary = {
	"veillees": {"nom": "Plus d'autels", "genre": "gain_de_batiments", "batiment": "petitAutel", "cible": 2, "cibles": [3, 5, 8]},
	"silence": {"nom": "Pas de fontaine", "genre": "pas_plus_de_batiments", "batiment": "bassin", "batiments": ["bassin", "fontaine"], "cible": 0},
	"gardiens": {"nom": "Assez de pompiers", "genre": "batiments_par_habitations", "batiment": "vigiles", "cible": 3, "habitations_par_batiment": [6, 5, 4]},
	"ville_vivante": {"nom": "Maisons bien servies", "genre": "maisons_servies", "services": DonneesMaisons.SERVICES_POUR_UNE_MAISON_SERVIE, "cible": 40, "cibles": [70, 85, 95]},
	"grande_ville": {"nom": "Plus d'habitants", "genre": "gain_d_ames", "cible": 20, "cibles": [60, 40, 40]},
	"garder_l_or": {"nom": "Garder de l'or", "genre": "or_garde", "cible": 0, "or_par_habitant": [1, 2, 3], "part_de_janvier": 1.0},
	"deuil": {"nom": "Deuil", "genre": "perte_de_batiments", "cible": 1, "services": ["religion", "divertissement"]},
}
