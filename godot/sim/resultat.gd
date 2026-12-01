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
## Partie d'apprentissage (retour de testeur du 2026-11-24) : on ne pose que ce que l'étape demande, là où elle le montre.
const HORS_DU_TUTO: String = "hors-du-tuto"
## Partie d'apprentissage : on ne démolit pas (le tutoriel suit un plan qui marche).
const DEMOLITION_DU_TUTO: String = "demolition-du-tuto"
## Nouvelles terres (REGLES.md, 23) : une case d'une terre pas encore achetée.
const TERRE_SCELLEE: String = "terre-scellee"

const MESSAGES: Dictionary = {
	HORS_CARTE: "Cette case est en dehors de la carte.",
	TERRAIN_INTERDIT: "On ne peut construire que sur la terre des morts.",
	CASE_OCCUPEE: "Il y a déjà un bâtiment sur cette case.",
	FONDS_INSUFFISANTS: "Pas assez d’or.",
	CASE_VIDE: "Il n’y a rien à démolir sur cette case.",
	BATIMENT_FERME: "Ce bâtiment n’est pas encore ouvert.",
	HORS_DU_TUTO: "Tutoriel : posez seulement sur les cases qui brillent.",
	DEMOLITION_DU_TUTO: "Tutoriel : on ne démolit pas pendant l’apprentissage.",
	TERRE_SCELLEE: "Cette terre est encore sous la brume : achetez-la d’abord (Terres du Roi).",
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
