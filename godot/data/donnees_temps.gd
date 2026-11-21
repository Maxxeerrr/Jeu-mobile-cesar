class_name DonneesTemps
extends RefCounted
## Le temps qui passe, recopié de REGLES.md (sections 2 et 6).

## Un tick de simulation vaut un mois.
const MOIS_PAR_AN: int = 12

const AN_DE_DEPART: int = 1
const MOIS_DE_DEPART: int = 1

## Durée réelle d'un mois à la vitesse x1, en millisecondes.
const DUREE_DUN_MOIS_MS: int = 15000

## Les vitesses de jeu, et le nombre de mois qu'elles font passer par tour d'horloge.
const VITESSES: Dictionary = {
	"pause": 0,
	"x1": 1,
	"x2": 2,
}
