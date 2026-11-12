class_name DonneesScenario
extends RefCounted
## Le scénario, recopié de REGLES.md (section 13, validée par Max).

## Victoire : atteindre ce nombre d'habitants (vérifié à la fin de chaque mois).
const OBJECTIF_DE_POPULATION: int = 5000

## L'an qui est la date limite : la partie est perdue quand il se termine
## (fin du mois 12 de cet an) sans avoir atteint l'objectif.
const AN_LIMITE: int = 10

## Défaite « ville vidée » : après avoir dépassé SEUIL_DE_VILLE_PEUPLEE
## habitants, la population tombe sous SEUIL_DE_VILLE_VIDE pendant
## MOIS_DE_VILLE_VIDE_AVANT_DEFAITE mois d'affilée.
const SEUIL_DE_VILLE_PEUPLEE: int = 100
const SEUIL_DE_VILLE_VIDE: int = 10
const MOIS_DE_VILLE_VIDE_AVANT_DEFAITE: int = 6

## L'objectif passe en couleur d'alerte pendant les derniers mois avant la limite.
const MOIS_D_ALERTE_AVANT_LA_LIMITE: int = 12

## Les fins possibles d'une partie.
const FIN_AUCUNE: String = ""
const FIN_VICTOIRE: String = "victoire"
const FIN_DEFAITE: String = "defaite"

## Pourquoi on a perdu.
const RAISON_DETTE: String = "dette"
const RAISON_TEMPS: String = "temps"
const RAISON_VILLE_VIDEE: String = "ville_videe"
