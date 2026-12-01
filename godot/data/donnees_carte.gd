class_name DonneesCarte
extends RefCounted
## Valeurs de la carte, recopiées de REGLES.md (section 1).

## Les trois terrains de la V1.
const TERRAINS: Array[String] = ["herbe", "eau", "rocher"]

## La rivière : elle protège du feu et nourrit les fermes au bord (section 11).
const TERRAIN_EAU: String = "eau"

## Taille de la carte : 48 × 48 cases (32 × 32 jusqu'au 2026-11-11 ; l'ancienne carte est
## restée telle quelle dans le coin en haut à gauche, la nouvelle terre s'étend à l'est et au sud).
## Nouvelles terres (REGLES.md, 23, 2026-12-01) : la carte fait 64 × 64 ; le cœur de 48 × 48 (l'ancienne carte, et
## le dessin ci-dessous) est au milieu, décalé de 8 cases ; autour, l'anneau des terres à acheter.
const LARGEUR_CARTE: int = 64
const HAUTEUR_CARTE: int = 64
const COTE_DU_COEUR: int = 48
const DECALAGE_DU_COEUR: int = 8
## Le même décalage, pour les positions écrites à la main (tutoriel, plan des joueurs automatiques).
const DECALAGE: Vector2i = Vector2i(8, 8)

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

## Le rocher : on peut le déblayer avec « Démolir », en payant (REGLES.md, 1.1, ajouté le 2026-11-18).
const TERRAIN_ROCHER: String = "rocher"
## Ce que devient une case de rocher déblayée.
const TERRAIN_DEBLAYE: String = "herbe"
## Prix du déblaiement d'une case de rocher, en oboles (proposé par Claude le 2026-11-18, à valider par Max).
const COUT_DU_DEBLAIEMENT: int = 30

## Le symbole utilisé pour dessiner chaque terrain dans la carte ci-dessous.
const SYMBOLE_TERRAIN: Dictionary = {
	".": "herbe",
	"~": "eau",
	"#": "rocher",
}

## La carte de départ, **fixe** : c'est toujours la même partie qui commence. Depuis les nouvelles terres, ce dessin
## est le **cœur** (48 × 48) : ReglesGeneration.agrandir l'entoure de l'anneau.
##
## Elle est écrite comme un dessin pour rester lisible et modifiable à la main :
##   `.` herbe   `~` eau (rivière)   `#` rocher
##
## Une ligne = une rangée de cases (y = 0 en haut).
const DESSIN_CARTE_DE_DEPART: Array[String] = [
	"......~~~.......................................",
	".......~~~......................................",
	"........~~~.....................................",
	"........~~~........................###..........",
	".........~~~...........##.........#####......#..",
	".........~~~............#..........###......###.",
	".........~~~.................................#..",
	".........~~~....................................",
	"........~~~.....................................",
	".......~~~......................................",
	"......~~~.......................................",
	"......~~~........##...................~~~~~~....",
	".....~~~.............................~~~~~~~~...",
	"....~~~..............................~~~~~~~~...",
	"...~~~.....................##........~~~~~~~~...",
	"...~~~.....................##........~~~~~~~~...",
	"...~~~...............................~~~~~~~....",
	"...~~~...............................~~.........",
	"....~~~...............................~~........",
	"....~~~...............................~~........",
	".....~~~..............................~~........",
	"......~~~.....##.......................~~.......",
	".......~~~.....#.......................~~.......",
	"........~~~......................###....~~......",
	"........~~~......................###....~~...#..",
	".........~~~.............##......###....~~..###.",
	".........~~~..............#.............~~..###.",
	".........~~~............................~~..###.",
	".........~~~...........................~~....#..",
	"........~~~.........#..................~~.......",
	".......~~~.............................~~.......",
	"......~~~.............................~~........",
	".......~~~............................~~........",
	"........~~~..........###.............~~.....#...",
	".........~~~........#####............~~....###..",
	"..........~~~........###.............~~.....#...",
	"..........~~~......~~~~~.............~~.........",
	"...........~~~..~~~~~~~~~~~~.........~~.........",
	"...........~~~~~~~~.....~~~~~~.......~~.........",
	"..........~~~~~~............~~~~~.....~~........",
	"..........~~~~................~~~~~~~~~~........",
	"...........~~~...................~~~~~..........",
	"..........~~~...................................",
	".###.....~~~.................###...........~~~~.",
	".###.....~~~.....#..........#####..........~~~~.",
	".###....~~~.....###..........###...........~~~~.",
	".......~~~.......#..............................",
	"......~~~.......................................",
]
