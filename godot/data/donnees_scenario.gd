class_name DonneesScenario
extends RefCounted
## Le scénario, recopié de REGLES.md (section 13, validée par Max).

## La partie dure jusqu'à la fin du mois 12 de cet an : elle s'arrête alors sur le score (REGLES.md, 17.1).
## Il n'y a plus de victoire à un nombre d'âmes (décision de Max, 2026-11-16).
const AN_LIMITE: int = 10

## Les paliers de la ville (17.2) : le plus haut jamais atteint compte dans le score.
const PALIERS_D_AMES: Array[int] = [1500, 5000, 10000, 15000, 20000]
const NOMS_DES_PALIERS: Array[String] = ["Hameau des ombres", "Bourg des habitants", "Cité des brumes", "Grande nécropole", "Capitale des morts"]

## Le score (17.5) : âmes + des points par palier atteint et par étage du Colosse bâti.
const POINTS_PAR_PALIER: int = 1000
const POINTS_PAR_ETAGE_DU_COLOSSE: int = 2000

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
## « victoire » : la partie est allée jusqu'au bout de l'an 10 (17.1). Le mot interne est gardé pour les sauvegardes.
const FIN_VICTOIRE: String = "victoire"
const FIN_DEFAITE: String = "defaite"

## Pourquoi on a perdu.
const RAISON_DETTE: String = "dette"
const RAISON_TEMPS: String = "temps"
const RAISON_VILLE_VIDEE: String = "ville_videe"
## La fin normale : le règne de dix ans est achevé.
const RAISON_FIN_DU_REGNE: String = "fin_du_regne"
