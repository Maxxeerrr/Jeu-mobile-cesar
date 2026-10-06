class_name Carte
extends RefCounted
## La carte : sa taille, et toutes ses cases.
##
## Les cases sont rangées dans une seule liste, ligne par ligne.
## La case (x, y) se trouve à la position `y * largeur + x`.
## Les règles qui la lisent sont dans regles_carte.gd.

var largeur: int
var hauteur: int
var cases: Array[Case] = []


func _init(largeur_carte: int, hauteur_carte: int, toutes_les_cases: Array[Case]) -> void:
	largeur = largeur_carte
	hauteur = hauteur_carte
	cases = toutes_les_cases
