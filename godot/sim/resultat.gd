class_name Resultat
extends RefCounted
## Le résultat d'une construction ou d'une démolition.
## Soit ça a marché, soit on sait pourquoi ça a été refusé.

## Les raisons de refus possibles.
const HORS_CARTE: String = "hors-carte"
const TERRAIN_INTERDIT: String = "terrain-interdit"
const CASE_OCCUPEE: String = "case-occupee"
const FONDS_INSUFFISANTS: String = "fonds-insuffisants"
const CASE_VIDE: String = "case-vide"
const BATIMENT_FERME: String = "batiment-ferme"

const MESSAGES: Dictionary = {
	HORS_CARTE: "Cette case est en dehors de la carte.",
	TERRAIN_INTERDIT: "On ne peut construire que sur la terre des morts.",
	CASE_OCCUPEE: "Il y a déjà un bâtiment sur cette case.",
	FONDS_INSUFFISANTS: "Pas assez d’oboles.",
	CASE_VIDE: "Il n’y a rien à démolir sur cette case.",
	BATIMENT_FERME: "Ce bâtiment n’est pas encore ouvert.",
}

var ok: bool
## Vide quand ça a marché.
var raison: String
## Vide quand ça a marché.
var message: String


func _init(reussi: bool, raison_du_refus: String = "") -> void:
	ok = reussi
	raison = raison_du_refus
	message = "" if reussi else MESSAGES[raison_du_refus]


static func reussite() -> Resultat:
	return Resultat.new(true)


static func refus(raison_du_refus: String) -> Resultat:
	return Resultat.new(false, raison_du_refus)
