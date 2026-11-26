class_name ActionAnnulable
extends RefCounted
## Ce qu'il faut retenir pour défaire une action.
##
## Pour la case, on garde une copie de son état d'avant : cela remet le niveau
## d'une habitation démolie, ce qu'un simple « reconstruire » perdrait.
##
## Pour l'argent et le blé, on garde au contraire **ce que l'action a changé**,
## pas leur valeur d'avant. Des mois ont pu passer depuis : remettre l'ancien
## trésor effacerait tous les impôts gagnés entre-temps.

var x: int
var y: int
var case_avant: Case
## Ce que l'action a fait gagner (positif) ou coûter (négatif) au trésor.
var ecart_tresor: int
## Le blé que l'action a détruit, en démolissant un grenier.
var ble_detruit: int
## Les actions d'une pose en série portent le même numéro (non nul) : « Retour »
## les défait toutes d'un coup. 0 = une action seule.
var lot: int = 0
## Session « jouable » (REGLES.md 21.7) : les premiers pas que cette action a fait cocher. « Retour » les décoche (et
## reprend leur or, compté dans `ecart_tresor`).
var jalons: Array[String] = []


func _init(ax: int, ay: int, copie_de_la_case: Case, ecart: int, ble: int) -> void:
	x = ax
	y = ay
	case_avant = copie_de_la_case
	ecart_tresor = ecart
	ble_detruit = ble
