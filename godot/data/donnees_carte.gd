class_name DonneesCarte
extends RefCounted
## Valeurs de la carte, recopiées de REGLES.md (section 1).

## Les trois terrains de la V1.
const TERRAINS: Array[String] = ["herbe", "eau", "rocher"]

## La rivière : elle protège du feu et nourrit les fermes au bord (section 11).
const TERRAIN_EAU: String = "eau"

## Taille de la carte : 32 × 32 cases.
const LARGEUR_CARTE: int = 32
const HAUTEUR_CARTE: int = 32

## Le nom de chaque terrain, montré au joueur (royaume des morts, THEME_MORTS.md).
const NOM_DU_TERRAIN: Dictionary = {
	"herbe": "Terre des morts",
	"eau": "Fleuve d'Oubli",
	"rocher": "Rocher",
}

## Seule l'herbe est constructible (REGLES.md, section 1).
const TERRAIN_CONSTRUCTIBLE: Dictionary = {
	"herbe": true,
	"eau": false,
	"rocher": false,
}

## Le symbole utilisé pour dessiner chaque terrain dans la carte ci-dessous.
const SYMBOLE_TERRAIN: Dictionary = {
	".": "herbe",
	"~": "eau",
	"#": "rocher",
}

## La carte de départ, **fixe** : c'est toujours la même partie qui commence.
##
## Elle est écrite comme un dessin pour rester lisible et modifiable à la main :
##   `.` herbe   `~` eau (rivière)   `#` rocher
##
## Une ligne = une rangée de cases (y = 0 en haut).
const DESSIN_CARTE_DE_DEPART: Array[String] = [
	"......~~~.......................",
	".......~~~......................",
	"........~~~.....................",
	"........~~~.....................",
	".........~~~...........##.......",
	".........~~~............#.......",
	".........~~~....................",
	".........~~~....................",
	"........~~~.....................",
	".......~~~......................",
	"......~~~.......................",
	"......~~~........##.............",
	".....~~~........................",
	"....~~~.........................",
	"...~~~.....................##...",
	"...~~~.....................##...",
	"...~~~..........................",
	"...~~~..........................",
	"....~~~.........................",
	"....~~~.........................",
	".....~~~........................",
	"......~~~.....##................",
	".......~~~.....#................",
	"........~~~.....................",
	"........~~~.....................",
	".........~~~.............##.....",
	".........~~~..............#.....",
	".........~~~....................",
	".........~~~....................",
	"........~~~.........#...........",
	".......~~~......................",
	"......~~~.......................",
]
