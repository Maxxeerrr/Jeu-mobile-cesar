class_name DonneesColosse
extends RefCounted
## Le Colosse du Roi Sans-Tête (REGLES.md, section 17.3 et 17.4, validées par Max le 2026-11-16).
## Chaque sceau (section 15) donne le droit de bâtir l'étage suivant, payé en oboles quand le joueur le décide.

## Le prix de chaque étage, du socle (étage 1) à la couronne (étage 6).
## Session « jouable » (REGLES.md 21.4, à relire) : le Colosse devient la grande dépense de fin de partie, pour que l'or
## ne déborde plus (avant : 500 / 2 000 / 5 000 / 12 000 / 25 000 / 50 000, soit 94 500 en tout). Ce sont les prix en
## « Normal » ; chaque difficulté a les siens (donnees_difficulte.gd).
const COUTS_DES_ETAGES: Array[int] = [2000, 10000, 40000, 150000, 250000, 250000]
const NOMS_DES_ETAGES: Array[String] = ["Socle", "Deuxième étage", "Troisième étage", "Quatrième étage", "Cinquième étage", "Couronne"]

## Les petits bonus, permanents et cumulés : chacun s'obtient en bâtissant l'étage indiqué (17.4).
const ETAGE_MOINS_DE_FLAMMES: int = 1
const PART_DES_FLAMMES_EN_MOINS: float = 0.20
const ETAGE_JARDINS: int = 2
const OFFRANDES_EN_PLUS_PAR_JARDIN: int = 2
const ETAGE_SACRIFICE: int = 3
const PART_DU_SACRIFICE_EN_MOINS: float = 0.10
const ETAGE_CALME: int = 4
const CALME_EN_PLUS_PAR_MOIS: int = 1
const ETAGE_IMPOT: int = 5
const PART_D_IMPOT_EN_PLUS: float = 0.05
const ETAGE_COURONNE: int = 6
const PENALITE_AVEC_LA_COURONNE: float = 0.05

## Ce que dit chaque bonus au joueur (même ordre que les étages).
const BONUS_EXPLIQUES: Array[String] = [
	"20 % d'incendies en moins",
	"+2 de nourriture par potager chaque mois",
	"taxe du Roi 10 % moins chère",
	"la colère baisse de 1 de plus chaque mois",
	"impôt +5 %",
	"un ordre raté ne coûte plus que 5 % du trésor",
]
