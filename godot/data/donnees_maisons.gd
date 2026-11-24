class_name DonneesMaisons
extends RefCounted
## Niveaux d'habitation, recopiés de REGLES.md (section 4).

## Du plus bas au plus haut. L'ordre compte : il sert à monter et à descendre.
const NIVEAUX_MAISON: Array[String] = ["parcelle", "tente", "maison", "villa", "domus", "palais"]

## Le niveau le plus bas : celui d'une habitation qui vient d'être posée.
const NIVEAU_LE_PLUS_BAS: String = "parcelle"

## Le bâtiment qui porte une habitation.
const BATIMENT_HABITATION: String = "parcelle"

## Habitants par niveau.
## Une parcelle nue n'abrite personne : elle attend une route pour devenir tente.
const HABITANTS_PAR_NIVEAU: Dictionary = {
	"parcelle": 0,
	"tente": 5,
	"maison": 12,
	"villa": 25,
	"domus": 40,
	"palais": 60,
}

## Le nom à montrer au joueur.
const NOM_DU_NIVEAU: Dictionary = {
	"parcelle": "Habitation vide",
	"tente": "Abri de brume",
	"maison": "Tombe-maison",
	"villa": "Caveau",
	"domus": "Mausolée",
	"palais": "Palais d'ossements",
}

## Une habitation « servie » : au moins ce nombre de services la couvrent (REGLES.md, section 15, décret
## « Ville vivante »). L'affichage lit le même seuil : c'est l'état « tiède » de la carte de lumière.
## Une seule source (audit A1, 2026-11-24 : le chiffre était écrit deux fois, dans data/ et dans game/).
const SERVICES_POUR_UNE_MAISON_SERVIE: int = 2
## Pour l'affichage seul : à partir de ce nombre de services, la carte de lumière montre l'habitation « allumée ».
const SERVICES_POUR_UNE_MAISON_ALLUMEE: int = 4

## Il faut tenir les conditions ce nombre de mois avant de monter d'un niveau.
const MOIS_POUR_MONTER_DUN_NIVEAU: int = 2
## Une habitation qui ne remplit plus ses conditions descend d'au plus ce nombre de niveaux par mois
## (REGLES.md, section 4 ; session J3 : avant, elle tombait d'un coup au niveau qu'elle méritait encore).
const NIVEAUX_PERDUS_PAR_MOIS: int = 1

## Les services exigés par chaque niveau.
##
## Les conditions sont **cumulatives** : une villa doit toujours avoir l'eau et
## la nourriture, en plus de la religion et du divertissement.
const SERVICES_EXIGES: Dictionary = {
	"parcelle": [],
	"tente": [],
	"maison": ["eau", "nourriture"],
	"villa": ["eau", "nourriture", "religion", "divertissement"],
	"domus": ["eau", "nourriture", "religion", "divertissement", "hygiene"],
	"palais": ["eau", "nourriture", "religion", "divertissement", "hygiene", "education"],
}

## À partir de la tente, l'habitation doit avoir un chemin proche (DISTANCE_MAX_AU_CHEMIN).
## Là encore c'est cumulatif : une villa sans route redescend.
const ROUTE_EXIGEE: Dictionary = {
	"parcelle": false,
	"tente": true,
	"maison": true,
	"villa": true,
	"domus": true,
	"palais": true,
}

## Le chemin peut être à cette distance au plus, en comptant le carré autour de l'habitation
## (diagonales comprises) : 3 = un chemin dans le carré de 7 × 7 centré sur elle.
## (2026-11-21, décision de Max après le premier testeur ; avant : toucher le chemin, 4 côtés seulement.)
const DISTANCE_MAX_AU_CHEMIN: int = 3
