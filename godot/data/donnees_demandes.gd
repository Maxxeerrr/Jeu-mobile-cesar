class_name DonneesDemandes
extends RefCounted
## Les demandes du Roi (REGLES.md, section 22 — nuit 5, 2026-11-30, proposées par Claude en autonomie, à relire).
## En plus de l'ordre de l'année, le Roi fait chaque année une petite demande au milieu de l'année : elle donne un
## but court (3 mois) à la deuxième moitié de la partie, quand la ville est déjà grande.

const AUCUNE: String = ""
## Premières et dernières années où le Roi demande quelque chose.
const PREMIER_AN: int = 3
const DERNIER_AN: int = 10
## Annoncée quand on entre dans ce mois ; jugée à la fin de ce mois-là (le joueur a 4 mois de jeu : 6, 7, 8 et 9).
const MOIS_D_ANNONCE: int = 6
const MOIS_DU_VERDICT: int = 9

## Tenue : des points de score et un peu de calme. Ratée : rien (c'est une chance, pas une menace).
const POINTS_D_UNE_DEMANDE_TENUE: int = 1000
const CALME_D_UNE_DEMANDE_TENUE: int = 10

## Les sortes de demandes :
##   batir   : `nombre[niveau]` bâtiments de plus d'un service que la ville a déjà (tiré parmi `batiments`) ;
##   ames    : `part` d'habitants de plus qu'à l'annonce (au moins `au_moins`) ; jusqu'à l'an `dernier_an` seulement
##             (comme l'ordre « Grande ville » : ensuite la carte est presque pleine) ;
##   reserve : au verdict, assez de nourriture en réserve pour `mois` mois de repas ;
##   calme   : au verdict, la colère a baissé d'au moins `baisse` (tirée seulement si la colère est d'au moins `baisse`) ;
##   offrande: (nuit 5, suite) au verdict, le trésor a encore `part` de ce qu'il avait à l'annonce (arrondi à `arrondi`) ;
##             le Roi prend cet or. Tirée seulement si le trésor a au moins `tresor_minimum` (l'or qui dort en fin de partie).
## Le niveau suit l'humeur du Roi, comme les ordres (ReglesDecrets.niveau_du_roi : 0, 1 ou 2).
const SORTES: Array[String] = ["batir", "ames", "reserve", "calme", "offrande"]
const DEFINITIONS: Dictionary = {
	"batir": {"nom": "De nouveaux bâtiments", "nombre": [2, 3, 4],
			"batiments": ["temple", "ecole", "theatre", "bains", "vigiles", "marche", "fontaine", "petitAutel"]},
	"ames": {"nom": "Plus d'habitants", "part": 0.10, "au_moins": 300, "dernier_an": 6},
	"reserve": {"nom": "Des réserves", "mois": 3},
	"calme": {"nom": "Une ville calme", "baisse": 20},
	"offrande": {"nom": "Une offrande d'or", "part": 0.25, "tresor_minimum": 20000, "arrondi": 500},
}
