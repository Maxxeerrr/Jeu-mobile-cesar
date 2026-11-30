class_name DonneesTemps
extends RefCounted
## Le temps qui passe, recopié de REGLES.md (sections 2 et 6).

## Un tick de simulation vaut un mois.
const MOIS_PAR_AN: int = 12

const AN_DE_DEPART: int = 1
const MOIS_DE_DEPART: int = 1

## Durée réelle d'un mois à la vitesse x1, en millisecondes.
## Nuit 5 (à relire) : 12 secondes (avant : 15). Une partie de 10 ans dure 24 min en x1 (Max vise 20-25 min).
const DUREE_DUN_MOIS_MS: int = 12000

## Les vitesses de jeu, et le nombre de mois qu'elles font passer par tour d'horloge.
const VITESSES: Dictionary = {
	"pause": 0,
	"x1": 1,
	"x2": 2,
}
