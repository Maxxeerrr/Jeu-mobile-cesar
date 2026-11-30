class_name DonneesImprevus
extends RefCounted
## Les imprévus, recopiés de REGLES.md (section 11).
## Les chances sont des probabilités entre 0 et 1, **par mois** sauf mention.

# ─── 11.1 Incendies ───

## Chance qu'un bâtiment prenne feu, chaque mois.
const CHANCE_DE_FEU: float = 0.01

## Pas de nouveau départ de feu pendant cette année de la partie (et avant) :
## le temps de s'installer et de pouvoir payer des vigiles.
const DERNIERE_ANNEE_SANS_INCENDIE: int = 1

## Près de l'eau, le risque de feu est divisé par ce nombre.
const DIVISEUR_DE_FEU_PRES_DE_L_EAU: int = 2

## Un bâtiment à cette distance (ou moins) d'une case d'eau est protégé.
const DISTANCE_DE_LA_RIVIERE_QUI_PROTEGE: int = 2

## Chance que chacun des 4 voisins d'un bâtiment brûlé prenne feu à son tour.
const CHANCE_DE_PROPAGATION: float = 0.25

# ─── 11.2 Malédiction du Passeur (« crue » et « inondation » dans les noms internes) ───

## Production d'une ferme qui touche l'eau par l'un de ses 4 côtés.
## Nuit 5 (à relire) : 40 (avant : 20), le double, comme le jardin ordinaire.
const PRODUCTION_DUNE_FERME_AU_BORD_DE_L_EAU: int = 40

## Chance, chaque mois, que le Passeur maudisse un bâtiment près du fleuve (2026-11-18, ajusté de 8 à 20 % : « plus
## mordante », REGLES.md 11.7 ; avant la refonte : 20 % une fois
## par an, au mois 4, sur tous les jardins au bord de l'eau).
const CHANCE_DE_MALEDICTION: float = 0.2

## Pas de malédiction pendant cette année de la partie (et avant), comme pour les flammes errantes.
const DERNIERE_ANNEE_SANS_MALEDICTION: int = 1

## Le Passeur ne maudit que les bâtiments à cette distance (ou moins, en carré) d'une case d'eau.
const DISTANCE_DE_LA_MALEDICTION: int = 2

## Le Passeur vise d'abord ce bâtiment (les jardins d'asphodèles), s'il y en a près du fleuve (2026-11-18, Max).
const CIBLE_PREFEREE_DU_PASSEUR: String = "ferme"

## Un bâtiment maudit est à l'arrêt pendant ce nombre de mois.
const MOIS_D_INONDATION: int = 4

# ─── 11.3 Mauvaise récolte ───

## Le tirage a lieu à ce mois-là de chaque année.
const MOIS_DE_LA_MAUVAISE_RECOLTE: int = 1

## Chance de mauvaise récolte, une fois par an.
const CHANCE_DE_MAUVAISE_RECOLTE: float = 0.15

## Pendant une mauvaise récolte, la production est divisée par ce nombre (arrondi vers le bas).
const DIVISEUR_DE_MAUVAISE_RECOLTE: int = 2

# ─── 11.4 Épidémie ───

## Un quartier est dense à partir de ce nombre d'autres habitations occupées autour.
const VOISINES_POUR_UN_QUARTIER_DENSE: int = 8

## Distance (en carré) à laquelle on compte les voisines, et que l'épidémie atteint.
const DISTANCE_DU_QUARTIER: int = 2

## Chance qu'une habitation dense et sans hygiène déclenche une épidémie.
const CHANCE_D_EPIDEMIE: float = 0.02

# ─── 11.5 Effondrement ───

## Au-delà de cet âge, en mois, un bâtiment est vieux.
const DUREE_DE_VIE_EN_MOIS: int = 60

## Chance qu'un vieux bâtiment s'effondre.
## Nuit 5 (à relire) : 1 % (avant : 2 %). Les éboulements en série des ans 7 à 10 lassaient Max.
const CHANCE_D_EFFONDREMENT_VIEUX: float = 0.01

## Avec un trésor négatif, le risque des vieux bâtiments est multiplié par ce nombre.
const MULTIPLICATEUR_D_EFFONDREMENT_EN_DETTE: int = 2

## Avec un trésor négatif, même un bâtiment jeune risque de s'effondrer.
const CHANCE_D_EFFONDREMENT_JEUNE_EN_DETTE: float = 0.02
