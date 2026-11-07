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
	[8.0, Color(0.84, 0.88, 0.98)],   # nuit des âmes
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


static func force_des_lueurs(mois: float) -> float:
	var e := _entre(mois)
	return lerpf(LUEURS[e[0]], LUEURS[e[1]], e[2])
