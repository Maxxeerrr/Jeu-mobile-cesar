class_name DonneesTrace
extends RefCounted
## Les bâtiments qu'on pose en série, d'un glissé de souris (S12.4).
## Choix de confort, pas une règle de jeu : chaque case coûte son prix normal.

const FORME_LIGNE: String = "ligne"
const FORME_RECTANGLE: String = "rectangle"

## Bâtiment → forme du tracé : une ligne droite pour les routes, un
## rectangle plein pour les parcelles d'habitation.
const FORMES: Dictionary = {
	"route": FORME_LIGNE,
	"parcelle": FORME_RECTANGLE,
}
