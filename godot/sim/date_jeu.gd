class_name DateJeu
extends RefCounted
## La date du jeu : un an, un mois.

var an: int
var mois: int


func _init(an_de_depart: int = DonneesTemps.AN_DE_DEPART, mois_de_depart: int = DonneesTemps.MOIS_DE_DEPART) -> void:
	an = an_de_depart
	mois = mois_de_depart
