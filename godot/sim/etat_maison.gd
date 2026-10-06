class_name EtatMaison
extends RefCounted
## L'état d'une habitation posée sur une case.

var niveau: String = DonneesMaisons.NIVEAU_LE_PLUS_BAS
## Mois d'affilée où les conditions du niveau suivant sont réunies.
var mois_de_patience: int = 0


func _init(niveau_de_depart: String = DonneesMaisons.NIVEAU_LE_PLUS_BAS, patience: int = 0) -> void:
	niveau = niveau_de_depart
	mois_de_patience = patience


## Une copie indépendante : la modifier ne touche pas l'original.
func copier() -> EtatMaison:
	return EtatMaison.new(niveau, mois_de_patience)
