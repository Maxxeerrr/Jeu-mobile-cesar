class_name DonneesTerres
extends RefCounted
## Les nouvelles terres (REGLES.md, section 23 ; décision de Max le 2026-12-01, docs/PLAN_NOUVELLES_TERRES.md).
## La carte fait 64 × 64 cases : les 48 × 48 du milieu sont ouvertes dès le début ; autour, un anneau de 8 cases de
## large est partagé en 4 terres de 448 cases (en moulinet : chacune prend un côté et un coin). Elles restent sous la
## brume tant que le joueur ne les a pas achetées.

## Le côté d'une carte qui a des terres à acheter (une ancienne partie en 48 × 48 n'en a pas).
const COTE_DE_LA_CARTE: int = DonneesCarte.LARGEUR_CARTE
## La largeur de l'anneau des terres, autour du cœur de 48 × 48.
const LARGEUR_DE_L_ANNEAU: int = DonneesCarte.DECALAGE_DU_COEUR

const TERRES: Array[String] = ["nord", "est", "sud", "ouest"]
## Le nom montré au joueur (mots simples).
const NOM_DE_LA_TERRE: Dictionary = {
	"nord": "Terres du Nord",
	"est": "Terres de l'Est",
	"sud": "Terres du Sud",
	"ouest": "Terres de l'Ouest",
}

## Le prix de la 1re, 2e, 3e et 4e terre achetée (dans l'ordre d'achat, quelle que soit la terre) : proposé par
## Claude d'après les mesures (un bon joueur a 50 000 à 140 000 or vers les ans 5 à 7), validé par Max comme point
## de départ le 2026-12-01 (15 000 / 30 000 / 60 000 / 100 000), puis ajusté après les mesures du même jour : l'expert
## achetait tout dès l'an 7 et finissait avec 200 000 à 440 000 or ; les dernières terres coûtent donc plus (à relire).
const PRIX_DES_TERRES: Array[int] = [15000, 40000, 100000, 200000]
## La 1re terre peut s'acheter dès le 1er mois de cette année ; une de plus chaque année ensuite.
const PREMIER_AN: int = 4
