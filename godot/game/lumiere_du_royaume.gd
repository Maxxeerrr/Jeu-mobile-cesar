class_name LumiereDuRoyaume
extends RefCounted
## G4 : la lumière du royaume des morts change au fil de l'année, en « marées de brume » :
## brume claire (mois 1-3), crépuscule (4-6), nuit des âmes (7-9), aube pâle (10-12). Elle glisse
## en continu d'une saison à l'autre. Dans le sombre, les lueurs turquoise ressortent.
## C'est un décor : rien ici ne décide du jeu.

## Le milieu de chaque saison (mois continu) et sa teinte ; l'écart de luminosité reste doux
## (≈ 15 % au plus) pour que la ville reste lisible.
const SAISONS: Array = [
	[2.0, Color(1.0, 1.0, 0.98)],     # brume claire
	[5.0, Color(0.98, 0.90, 0.95)],   # crépuscule
	[8.0, Color(1.0, 0.92, 0.90)],    # nuit des âmes (étape 1, D5 : chaque canal entre 0,90 et 1,00 ; avant 1.0, 0.84, 0.79)
	[11.0, Color(0.93, 0.96, 1.0)],   # aube pâle
]
const LUEURS: Array[float] = [1.0, 1.2, 1.6, 1.15]


## Le mois de l'année en continu (1 au début du mois 1, 12,99 à la fin du mois 12). À ×2, un tour
## d'horloge fait passer deux mois : la lumière avance alors de deux mois pendant le tour, sans saut.
static func mois_continu(mois: int, avancement_du_tour: float, mois_par_tour: int = 1) -> float:
	return float(mois) + clampf(avancement_du_tour, 0.0, 1.0) * mois_par_tour


## Les deux saisons qui encadrent ce moment de l'année, et la part de la seconde (0..1, adoucie).
static func _entre(mois: float) -> Array:
	var m := fposmod(mois - 2.0, 12.0)  # 0 = milieu de la brume claire
	var i := int(m / 3.0) % 4
	var t := (m - i * 3.0) / 3.0
	return [i, (i + 1) % 4, t * t * (3.0 - 2.0 * t)]


static func teinte(mois: float) -> Color:
	var e := _entre(mois)
	return (SAISONS[e[0]][1] as Color).lerp(SAISONS[e[1]][1], e[2])


## Nuit 3 : l'étalonnage de l'écran par saison (game/etalonnage.gd) : teinte des ombres, teinte des
## lumières, force de la nuit. Nuit turquoise → crépuscule violet → braises → aube bleue.
const ETALONNAGES: Array = [
	[Color(0.10, 0.50, 0.50), Color(1.00, 0.93, 0.80), 0.50],   # nuit turquoise (mois 1-3)
	[Color(0.42, 0.20, 0.58), Color(1.00, 0.84, 0.86), 0.58],   # crépuscule violet (4-6)
	[Color(0.55, 0.16, 0.10), Color(1.00, 0.76, 0.56), 0.66],   # braises rouges (7-9)
	[Color(0.16, 0.30, 0.50), Color(0.94, 0.96, 1.00), 0.46],   # aube bleue (10-12)
]


static func etalonnage(mois: float) -> Dictionary:
	var e := _entre(mois)
	var a: Array = ETALONNAGES[e[0]]
	var b: Array = ETALONNAGES[e[1]]
	return {
		"ombres": (a[0] as Color).lerp(b[0], e[2]),
		"lumieres": (a[1] as Color).lerp(b[1], e[2]),
		"nuit": lerpf(a[2], b[2], e[2]),
	}


static func force_des_lueurs(mois: float) -> float:
	var e := _entre(mois)
	return lerpf(LUEURS[e[0]], LUEURS[e[1]], e[2])
