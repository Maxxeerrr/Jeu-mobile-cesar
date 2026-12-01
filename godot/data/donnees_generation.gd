class_name DonneesGeneration
extends RefCounted
## Les cartes différentes à chaque partie (REGLES.md, section 19, plan validé par Max le 2026-11-16).

## Le numéro 0 est la carte classique (DonneesCarte.DESSIN_CARTE_DE_DEPART) ; les autres vont de 1 à NUMERO_MAXIMUM.
const NUMERO_CLASSIQUE: int = 0
const NUMERO_MAXIMUM: int = 99999

## Le fleuve (19.2) : 3 cases de large, entre à au moins 8 cases d'un coin, dévie d'une case une fois sur quatre de
## chaque côté, jamais à moins de 3 cases d'un bord parallèle.
const LARGEUR_DU_FLEUVE: int = 3
const ENTREE_LOIN_DU_COIN: int = 8
const CHANCE_DE_DEVIER: float = 0.25
const MARGE_DU_FLEUVE: int = 3

## Le lac (19.2, revu en K2 après mesure) : toujours, un ovale de 9 à 15 cases de long et 7 à 11 de large, accolé au fleuve.
const CHANCE_D_UN_LAC: float = 1.0
const DEMI_LONGUEUR_DU_LAC: Vector2i = Vector2i(4, 7)
const DEMI_LARGEUR_DU_LAC: Vector2i = Vector2i(3, 5)

## L'affluent (19.2, ajouté en K2) : une fois sur deux, un bras de 2 cases de large part d'un bord et rejoint le fleuve.
const CHANCE_D_UN_AFFLUENT: float = 0.5
const LARGEUR_DE_L_AFFLUENT: int = 2

## Les rochers (19.2) : 12 à 16 massifs de 1 à 11 cases, jamais sur l'eau ni contre elle.
const MASSIFS: Vector2i = Vector2i(12, 16)
const TAILLE_D_UN_MASSIF: Vector2i = Vector2i(1, 11)

## Les garanties (19.3). Une carte qui ne les tient pas est retirée en secret (même numéro, essai suivant).
const TERRE_MINIMUM: float = 0.78
const EAU_MAXIMUM: float = 0.18
const BERGES_MINIMUM: int = 140
const PLUS_GRAND_MORCEAU_MINIMUM: float = 0.40
const ESSAIS_MAXIMUM: int = 50
## Nouvelles terres (REGLES.md, 23) : dans l'anneau, le fleuve continue tout droit jusqu'au bord, et quelques massifs
## de rochers (de TAILLE_D_UN_MASSIF cases) sont posés, jamais sur l'eau ni contre elle.
const MASSIFS_DE_L_ANNEAU: Vector2i = Vector2i(4, 7)
