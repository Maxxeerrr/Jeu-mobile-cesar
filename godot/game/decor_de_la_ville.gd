class_name DecorDeLaVille
extends RefCounted
## Nuit 3 : le décor qui donne de l'« air » à la ville (DESIGN_REFONTE.md, palette v2 et §2.B du
## cahier des charges) : lanternes, arbres morts, cyprès, asphodèles, bancs d'os, murets, grilles,
## urnes, bougies, paniers d'offrandes, posés **sur les cases d'herbe vides voisines d'un bâtiment**.
##
## - Déterministe : la graine est la case (jamais le hasard du jeu) ; la même ville a toujours le
##   même décor.
## - Sans effet sur le jeu : n'occupe pas de case (on construit par-dessus, il disparaît), ne change
##   aucune règle ; jamais sur un chemin (un chemin est un bâtiment, sa case n'est pas vide).
## - Le genre du décor suit la catégorie du voisin : paniers d'offrandes près des vivres, urnes près
##   de l'oubli, bougies près du souvenir, grilles près des gardiens, bancs et fleurs près des maisons.

## Les éléments : leur hauteur à l'écran (en largeur de case) et leur lumière (transparente : aucune) ;
## pour ceux qui éclairent, où est la flamme dans l'image (mesuré sur les images : hauteur depuis le
## pied, et écart au milieu en largeur).
const ELEMENTS: Dictionary = {
	"lanterne": {"hauteur": 0.62, "lumiere": Color(1.0, 0.72, 0.32), "flamme": 0.53, "flamme_x": 0.07},
	"lanterne_os": {"hauteur": 0.56, "lumiere": Color(0.3, 0.95, 0.85), "flamme": 0.39, "flamme_x": 0.09},
	# Nuit 4 : bougies redessinées, flamme blanc glacé (avant : violette, couleur réservée à la malédiction, D5).
	"bougies": {"hauteur": 0.32, "lumiere": Color(0.9, 0.98, 0.98), "flamme": 0.88, "flamme_x": 0.02},
	"urne": {"hauteur": 0.46, "lumiere": Color(0.3, 0.95, 0.85), "flamme": 0.65, "flamme_x": 0.0},
	"arbre_mort": {"hauteur": 0.66, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"cypres": {"hauteur": 0.72, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"asphodeles": {"hauteur": 0.34, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"muret": {"hauteur": 0.34, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"banc": {"hauteur": 0.26, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"offrandes": {"hauteur": 0.32, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"grille": {"hauteur": 0.40, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	# Troisième planche (fin de la nuit 3).
	"champignons": {"hauteur": 0.30, "lumiere": Color(0.3, 0.95, 0.85), "flamme": 0.53, "flamme_x": -0.02},
	"stele": {"hauteur": 0.34, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"cairn": {"hauteur": 0.36, "lumiere": Color(1.0, 0.72, 0.32), "flamme": 0.73, "flamme_x": 0.01},
	"arche_d_os": {"hauteur": 0.40, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"saule": {"hauteur": 0.70, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"vasque": {"hauteur": 0.36, "lumiere": Color(0.3, 0.95, 0.85), "flamme": 0.73, "flamme_x": 0.0},
	# Étape 3 (mission de nuit) : les ruines d'anciennes maisons des trois familles de quartier, dans la lande
	# (images Scenario, outils/preparer_familles.py). Aucune lumière : la ville d'avant, oubliée.
	"ruine_os_1": {"hauteur": 0.95, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"ruine_os_2": {"hauteur": 0.95, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"ruine_ardoise_1": {"hauteur": 0.95, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"ruine_ardoise_2": {"hauteur": 0.95, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"ruine_cuivre_1": {"hauteur": 0.95, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"ruine_cuivre_2": {"hauteur": 0.95, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	# Fin de l'étape 3 (2026-11-15) : les ruines de la famille « taillé dans le roc ».
	"ruine_roc_1": {"hauteur": 0.95, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"ruine_roc_2": {"hauteur": 0.95, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	# Nuit 4 (16-17/11/2026) : les rochers peints des cases de roche (images Scenario, outils/preparer_decor_nuit4.py).
	"rocher_1": {"hauteur": 0.80, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"rocher_2": {"hauteur": 0.86, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"rocher_3": {"hauteur": 0.78, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	# Nuit 4 : trois décors de la lande (la stèle a aussi été redessinée).
	"steles_penchees": {"hauteur": 0.66, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"cercle_de_pierres": {"hauteur": 0.74, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
	"souche": {"hauteur": 0.52, "lumiere": Color(0, 0, 0, 0), "flamme": 0.0},
}

## Nuit 4 : les dessins des cases de roche (on ne construit pas sur la roche). Le rocher bas et plat (3) est le plus
## fréquent ; le monolithe (2), plus rare, dépasse.
const ROCHERS: Array[String] = ["rocher_1", "rocher_3", "rocher_1", "rocher_3", "rocher_2"]

## Ce qu'on pose près de chaque catégorie de voisin (le premier est le plus fréquent).
const CHOIX_PAR_CATEGORIE: Dictionary = {
	"habitation": ["asphodeles", "banc", "lanterne", "arbre_mort", "cypres", "asphodeles", "stele", "saule", "champignons"],
	"vivres": ["offrandes", "asphodeles", "lanterne", "offrandes", "cairn"],
	"sante": ["urne", "lanterne_os", "cypres", "asphodeles", "vasque", "champignons"],
	"culture": ["bougies", "cypres", "urne", "grille", "arche_d_os", "stele", "cairn"],
	"securite": ["lanterne", "grille", "muret", "lanterne"],
	# Étape 1 (D6) : plus de lanterne au hasard le long d'un chemin ; les lampes d'un chemin sont celles
	# des chemins habités (voir lampe_du_chemin) et rien d'autre. Avant : lanterne, lanterne_os en tête.
	"chemin": ["stele", "cypres", "arbre_mort", "cypres", "arche_d_os"],
}

## D6 : un chemin n'est éclairé que là où quelqu'un habite, c'est-à-dire quand une maison existe
## réellement à côté (`maison != null` : une parcelle vide n'éclaire pas). Une lampe de fer toutes
## les trois cases le long de ce chemin, posée sur son bord, du côté de la maison.
const PAS_DES_LAMPES_DE_CHEMIN: int = 3
const LAMPE_DE_CHEMIN: String = "lanterne"
const COTES: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

## Étape 2 : autour d'une habitation, le décor raconte son état (CarteDeLumiere) : fleurs, bancs et
## lanternes là où l'on est servi ; arbres morts et stèles, sans aucune lumière, là où l'on est oublié.
## Une maison tiède garde le choix ordinaire (« habitation »).
const CHOIX_SELON_L_ETAT: Dictionary = {
	"allumee": ["asphodeles", "banc", "lanterne", "asphodeles", "offrandes", "lanterne", "saule", "champignons"],
	"froide": ["arbre_mort", "stele", "cypres", "arbre_mort", "asphodeles", "stele"],
	"eteinte": ["stele", "arbre_mort", "asphodeles"],
}

## Part des cases d'herbe voisines d'un bâtiment qui reçoivent un décor (sur 100) ; le long d'un
## chemin seulement, c'est plus rare (des lanternes de loin en loin).
const CHANCE_PRES_D_UN_BATIMENT: int = 58
const CHANCE_LE_LONG_D_UN_CHEMIN: int = 14

const DOSSIER: String = "res://assets/decor/"
const VOISINS: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]


## La catégorie d'affichage d'une case bâtie : « habitation », une catégorie de bâtiment, « chemin »,
## ou "" (vide). Le terrain nu sans maison compte comme habitation (on y attend des âmes).
static func categorie_de_la_case(c: Case) -> String:
	if c.batiment == Case.AUCUN_BATIMENT:
		return ""
	if c.batiment == DonneesBatiments.BATIMENT_ROUTE:
		return "chemin"
	if c.maison != null or c.batiment == "parcelle":
		return "habitation"
	return String(DonneesBatiments.BATIMENTS[c.batiment]["categorie"])


## Le décor de toute la carte : { case: { nom, decalage (en fraction de case), miroir } }.
## `etats` : { case: état } des habitations (CarteDeLumiere.etats), ou {} pour le décor ordinaire.
static func calculer(carte: Carte, etats: Dictionary = {}) -> Dictionary:
	var decor := {}
	var l := carte.largeur
	var haut := carte.hauteur
	# Lu une fois par case pour toute la carte (2026-11-21 : chaque case vide relisait ses 8 voisines deux
	# fois, ~30 ms à chaque rafraîchissement) : habitée ?, catégorie d'affichage, eau ?
	var habitees := PackedByteArray()
	habitees.resize(carte.cases.size())
	var categories := PackedStringArray()
	categories.resize(carte.cases.size())
	var eau := PackedByteArray()
	eau.resize(carte.cases.size())
	for i in carte.cases.size():
		var ci := carte.cases[i]
		habitees[i] = 1 if CarteDeLumiere.est_habitee(ci) else 0
		categories[i] = categorie_de_la_case(ci)
		eau[i] = 1 if ci.terrain == DonneesCarte.TERRAIN_EAU else 0
	var lieux := {}
	for y in haut:
		for x in l:
			var c := carte.cases[y * l + x]
			if c.batiment == DonneesBatiments.BATIMENT_ROUTE:
				var lampe := lampe_du_chemin(carte, x, y, habitees)
				if not lampe.is_empty():
					decor[Vector2i(x, y)] = lampe
				continue
			if c.batiment != Case.AUCUN_BATIMENT or c.terrain != "herbe" or c.mois_d_inondation > 0:
				continue
			var voisin := ""
			var chemin := false
			for d in VOISINS:
				var vx := x + d.x
				var vy := y + d.y
				if vx < 0 or vy < 0 or vx >= l or vy >= haut:
					continue
				var cat := categories[vy * l + vx]
				if cat == "chemin":
					chemin = true
				elif cat != "" and voisin == "":
					voisin = cat
					if cat == "habitation" and CHOIX_SELON_L_ETAT.has(etats.get(Vector2i(x + d.x, y + d.y), "")):
						voisin = etats[Vector2i(x + d.x, y + d.y)]
			var h := absi(hash(Vector3i(x, y, 313)))
			if voisin == "" and not chemin:
				# Loin de la ville : un décor sauvage clairsemé, un peu plus dense sur les berges du fleuve.
				var bloc := Vector2i(x / COTE_D_UN_BLOC, y / COTE_D_UN_BLOC)
				if not lieux.has(bloc):
					lieux[bloc] = lieu_du_bloc(x, y)
				var berge := false
				for d in VOISINS:
					var vx := x + d.x
					var vy := y + d.y
					if vx >= 0 and vy >= 0 and vx < l and vy < haut and eau[vy * l + vx] == 1:
						berge = true
						break
				var sauvage := _sauvage(x, y, h, berge, lieux[bloc])
				if not sauvage.is_empty():
					decor[Vector2i(x, y)] = sauvage
				continue
			var chance := CHANCE_PRES_D_UN_BATIMENT if voisin != "" else CHANCE_LE_LONG_D_UN_CHEMIN
			if h % 100 >= chance:
				continue
			var liste: Array = CHOIX_SELON_L_ETAT[voisin] if CHOIX_SELON_L_ETAT.has(voisin) else CHOIX_PAR_CATEGORIE[voisin if voisin != "" else "chemin"]
			var nom: String = liste[(h / 100) % liste.size()]
			var dx := (float((h / 7) % 100) / 100.0 - 0.5) * 0.36
			var dy := (float((h / 13) % 100) / 100.0 - 0.5) * 0.36
			decor[Vector2i(x, y)] = {"nom": nom, "decalage": Vector2(dx, dy), "miroir": (h / 3) % 2 == 0}
	return decor


## Nuit 4 : un rocher peint sur chaque case de roche sans bâtiment (affichage seul ; à part de `calculer`, dont le
## décor ne pousse que sur l'herbe). Déterministe : la graine est la case.
static func rochers(carte: Carte) -> Dictionary:
	var rocs := {}
	for y in carte.hauteur:
		for x in carte.largeur:
			var c := ReglesCarte.lire_case(carte, x, y)
			if c.terrain != Affichage.TERRAIN_ROCHER or c.batiment != Case.AUCUN_BATIMENT:
				continue
			var h := absi(hash(Vector3i(x, y, 4242)))
			var dx := (float((h / 7) % 100) / 100.0 - 0.5) * 0.2
			var dy := (float((h / 13) % 100) / 100.0 - 0.5) * 0.2
			rocs[Vector2i(x, y)] = {"nom": ROCHERS[(h / 100) % ROCHERS.size()], "decalage": Vector2(dx, dy), "miroir": (h / 3) % 2 == 0}
	return rocs


## La lampe du chemin de cette case, ou {} : il faut une maison (pas une parcelle vide) sur un des
## huit voisins, et la case tombe sur le rythme d'une lampe toutes les trois cases. Recalculée à
## chaque rafraîchissement : si la maison disparaît, la lampe aussi.
## `habitees` : une valeur par case (1 = des âmes y vivent), calculée une fois par `calculer` ; vide,
## on la lit case par case.
static func lampe_du_chemin(carte: Carte, x: int, y: int, habitees: PackedByteArray = PackedByteArray()) -> Dictionary:
	if (x + y) % PAS_DES_LAMPES_DE_CHEMIN != 0:
		return {}
	if habitees.is_empty():
		habitees.resize(carte.cases.size())
		for i in carte.cases.size():
			habitees[i] = 1 if CarteDeLumiere.est_habitee(carte.cases[i]) else 0
	var l := carte.largeur
	var h := carte.hauteur
	var cote := Vector2i.ZERO
	var habite := false
	# Étape 2 : « habitée » = des âmes y vivent ; un terrain nu (niveau sans habitant) n'éclaire pas.
	# Les quatre côtés d'abord (la lampe se pose du côté de la maison), puis les diagonales.
	for d in VOISINS:
		var px := x + d.x
		var py := y + d.y
		if px >= 0 and py >= 0 and px < l and py < h and habitees[py * l + px] == 1:
			habite = true
			if d.x == 0 or d.y == 0:
				cote = d
				break
	if not habite:
		return {}
	# Sur le bord du chemin, du côté de la maison (au milieu de la case si elle n'est qu'en diagonale).
	var decalage := Vector2(cote) * 0.34
	return {"nom": LAMPE_DE_CHEMIN, "decalage": decalage, "miroir": (x + y) % 2 == 0}


## Le décor sauvage (avant même la première construction, l'île vit) : sur les berges, 9 cases sur
## 100 (cyprès, asphodèles, arbres morts, et quelques lanternes d'os qui éclairent l'eau) ; ailleurs, 2.
const CHANCE_SUR_LES_BERGES: int = 9
## Nuit 4 : 2 → 4 (la lande vide était un aplat sur des dizaines de cases ; reste bien sous une case sur huit).
const CHANCE_DANS_LA_LANDE: int = 4
const SAUVAGE_DES_BERGES: Array[String] = ["cypres", "asphodeles", "saule", "lanterne_os", "champignons", "saule"]
const SAUVAGE_DE_LA_LANDE: Array[String] = ["arbre_mort", "asphodeles", "cypres", "champignons", "stele",
	"souche", "steles_penchees", "asphodeles", "souche", "cercle_de_pierres"]


## Les lieux de la lande : loin de la ville, le décor se rassemble en petits endroits qu'on
## reconnaît de loin (sinon la grande carte paraît vide). La carte est découpée en blocs ; un peu
## plus d'un bloc sur deux abrite un lieu, dont le cœur éclaire souvent la nuit.
## Comme tout le décor : aucune règle, on construit par-dessus.
const COTE_D_UN_BLOC: int = 7
const RAYON_D_UN_LIEU: int = 2
const BLOCS_AVEC_UN_LIEU: int = 55
## La chance d'un décor selon la distance au cœur du lieu (0, 1 ou 2 cases), sur 100.
const CHANCE_DANS_UN_LIEU: Array[int] = [100, 50, 15]
const LIEUX: Array[Dictionary] = [
	{"nom": "bosquet", "coeur": "saule", "autour": ["cypres", "cypres", "arbre_mort", "asphodeles"]},
	{"nom": "cercle_de_steles", "coeur": "cairn", "autour": ["stele", "stele", "bougies", "asphodeles"]},
	{"nom": "clairiere", "coeur": "vasque", "autour": ["champignons", "champignons", "lanterne_os", "asphodeles"]},
	# Étape 3 : un quartier oublié, ruines d'une même famille, stèles et arbres morts.
	{"nom": "quartier_oublie_os", "coeur": "ruine_os_1", "autour": ["ruine_os_2", "stele", "arbre_mort", "ruine_os_1", "asphodeles"]},
	{"nom": "quartier_oublie_ardoise", "coeur": "ruine_ardoise_1", "autour": ["ruine_ardoise_2", "stele", "arbre_mort", "ruine_ardoise_1", "asphodeles"]},
	{"nom": "quartier_oublie_cuivre", "coeur": "ruine_cuivre_1", "autour": ["ruine_cuivre_2", "stele", "cypres", "ruine_cuivre_1", "asphodeles"]},
	{"nom": "quartier_oublie_roc", "coeur": "ruine_roc_1", "autour": ["ruine_roc_2", "stele", "arbre_mort", "ruine_roc_1", "asphodeles"]},
]


## Le lieu du bloc de cette case : { "lieu" (un de LIEUX), "coeur" (sa case) }, ou {} s'il n'y en a pas.
static func lieu_du_bloc(x: int, y: int) -> Dictionary:
	var bloc := Vector2i(x / COTE_D_UN_BLOC, y / COTE_D_UN_BLOC)
	var hb := absi(hash(Vector3i(bloc.x, bloc.y, 777)))
	if hb % 100 >= BLOCS_AVEC_UN_LIEU:
		return {}
	# Le cœur reste assez loin du bord du bloc pour que le lieu y tienne en entier.
	var libre := COTE_D_UN_BLOC - 2 * RAYON_D_UN_LIEU
	var coeur := bloc * COTE_D_UN_BLOC + Vector2i(RAYON_D_UN_LIEU + (hb / 100) % libre, RAYON_D_UN_LIEU + (hb / 700) % libre)
	return {"lieu": LIEUX[(hb / 4900) % LIEUX.size()], "coeur": coeur}


static func _decor_d_un_lieu(x: int, y: int, h: int, trouve: Dictionary) -> Dictionary:
	if trouve.is_empty():
		return {}
	var coeur: Vector2i = trouve["coeur"]
	var distance := maxi(absi(x - coeur.x), absi(y - coeur.y))
	if distance > RAYON_D_UN_LIEU or h % 100 >= CHANCE_DANS_UN_LIEU[distance]:
		return {}
	var lieu: Dictionary = trouve["lieu"]
	var autour: Array = lieu["autour"]
	var nom: String = lieu["coeur"] if distance == 0 else autour[(h / 100) % autour.size()]
	var ecart := 0.0 if distance == 0 else 0.36
	var dx := (float((h / 7) % 100) / 100.0 - 0.5) * ecart
	var dy := (float((h / 13) % 100) / 100.0 - 0.5) * ecart
	return {"nom": nom, "decalage": Vector2(dx, dy), "miroir": (h / 3) % 2 == 0}


static func _decor_sauvage(carte: Carte, x: int, y: int, h: int) -> Dictionary:
	var berge := false
	for d in VOISINS:
		if ReglesCarte.est_dans_la_carte(carte, x + d.x, y + d.y) \
				and ReglesCarte.lire_case(carte, x + d.x, y + d.y).terrain == DonneesCarte.TERRAIN_EAU:
			berge = true
			break
	return _sauvage(x, y, h, berge, lieu_du_bloc(x, y))


## Le décor sauvage d'une case, sachant si elle borde le fleuve et le lieu de son bloc (voir lieu_du_bloc).
static func _sauvage(x: int, y: int, h: int, berge: bool, lieu: Dictionary) -> Dictionary:
	var d_un_lieu := _decor_d_un_lieu(x, y, h, lieu)
	if not d_un_lieu.is_empty():
		return d_un_lieu
	var chance := CHANCE_SUR_LES_BERGES if berge else CHANCE_DANS_LA_LANDE
	if h % 100 >= chance:
		return {}
	var liste: Array[String] = SAUVAGE_DES_BERGES if berge else SAUVAGE_DE_LA_LANDE
	var dx := (float((h / 7) % 100) / 100.0 - 0.5) * 0.36
	var dy := (float((h / 13) % 100) / 100.0 - 0.5) * 0.36
	return {"nom": liste[(h / 100) % liste.size()], "decalage": Vector2(dx, dy), "miroir": (h / 3) % 2 == 0}


## Les jardins devant les maisons modestes (abri, tombe-maison, caveau : leur dessin laisse du sol
## autour). Une maison sur deux environ, posé au coin avant de sa case, à gauche ou à droite.
const JARDINS: Array[String] = ["asphodeles", "asphodeles", "banc", "lanterne_os", "lanterne", "offrandes"]
## Étape 2 : devant une maison froide (ou un terrain nu), le jardin n'a plus de lanterne.
const JARDINS_SANS_LUMIERE: Array[String] = ["asphodeles", "asphodeles", "banc", "stele", "asphodeles", "banc"]
const ECHELLE_MAXIMALE_POUR_UN_JARDIN: float = 0.85


## Le jardin devant la maison de cette case, ou {} (pas de maison modeste, ou pas de jardin ici).
static func jardin_devant(c: Case, p: Vector2i, etat: String = "") -> Dictionary:
	if c.maison == null or Affichage.echelle_de_la_case(c, p) > ECHELLE_MAXIMALE_POUR_UN_JARDIN:
		return {}
	var h := absi(hash(Vector3i(p.x, p.y, 777)))
	if h % 100 >= 50:
		return {}
	var a_gauche := (h / 100) % 2 == 0
	# Le coin avant de la case : vers le bas, un peu à gauche ou à droite (fraction de case le long de x, y).
	var decalage := Vector2(0.36, 0.12) if a_gauche else Vector2(0.12, 0.36)
	var liste := JARDINS_SANS_LUMIERE if etat == "froide" or etat == "eteinte" else JARDINS
	return {"nom": liste[(h / 200) % liste.size()], "decalage": decalage, "miroir": a_gauche}


## Le point du monde où se pose le pied d'un élément de décor.
static func pied(case_: Vector2i, element: Dictionary) -> Vector2:
	var d: Vector2 = element["decalage"]
	# Un décalage dans la case : d.x le long de x (vers le bas à droite), d.y le long de y.
	return Affichage.centre_sol(case_.x, case_.y) + Vector2((d.x - d.y) * Affichage.TAILLE_CASE / 2.0,
			(d.x + d.y) * Affichage.HAUTEUR_CASE / 2.0)


## Le point du monde où brille la flamme d'un élément (l'image peut être retournée).
static func flamme(case_: Vector2i, element: Dictionary) -> Vector2:
	var definition: Dictionary = ELEMENTS[element["nom"]]
	var r := rect(case_, element)
	var dx := float(definition.get("flamme_x", 0.0)) * r.size.x * (-1.0 if element["miroir"] else 1.0)
	return Vector2(r.get_center().x + dx, r.end.y - r.size.y * float(definition.get("flamme", 0.5)))


## Le rectangle du dessin d'un élément (son image est carrée, pied en bas au milieu).
static func rect(case_: Vector2i, element: Dictionary) -> Rect2:
	var cote := Affichage.TAILLE_CASE * float(ELEMENTS[element["nom"]]["hauteur"])
	var p := pied(case_, element)
	return Rect2(p.x - cote / 2.0, p.y - cote, cote, cote)


static var _images: Dictionary = {}


static func image(nom: String) -> Texture2D:
	if not _images.has(nom):
		var chemin := DOSSIER + nom + ".png"
		_images[nom] = load(chemin) if ResourceLoader.exists(chemin) else null
	return _images[nom]
