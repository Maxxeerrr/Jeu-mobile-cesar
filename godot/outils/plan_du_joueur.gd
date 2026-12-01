extends RefCounted
## Le plan de ville des joueurs automatiques (outils d'équilibrage, pas une
## partie du jeu). Partagé par `simuler_partie.gd` (le joueur d'origine, qui
## sert de point de comparaison) et `simuler_partie_prudente.gd`.
##
## Plan : 5 quartiers de 2 rangées de maisons séparées par une rue, avec une
## rangée de services à 2 cases des maisons, et des fermes au bord de la rivière.

const SERVICES_PAR_RANGEE: Array = [
	["thermes", 13], ["puits", 14], ["ecole", 15], ["marche", 16], ["temple", 17], ["theatre", 18],
	["thermes", 19], ["puits", 20], ["ecole", 21], ["marche", 22], ["temple", 23], ["theatre", 24],
	["thermes", 25], ["puits", 26], ["ecole", 27], ["marche", 28], ["temple", 29],
]
## Les quartiers : une rangée de services tous les 6 rangs (y = 0, 6, 12…),
## puis deux rangées de maisons (y + 2 et y + 4) séparées par une rue
## (y + 3). Chaque maison est ainsi à 2 cases d'une rangée de services.
const RANGEES_DE_SERVICES: Array[int] = [0, 6, 12, 18, 24, 30]
const FERMES: Array = [[2, 14], [2, 15], [2, 16], [2, 17], [3, 18], [3, 19], [4, 20], [5, 21],
	[0, 3], [0, 5], [0, 7], [0, 9], [0, 11], [0, 13], [1, 3], [1, 5], [1, 7], [1, 9], [1, 11], [1, 13],
	[0, 20], [0, 22], [0, 24], [0, 26], [0, 28], [1, 20], [1, 22], [1, 24], [1, 26], [1, 28]]


## Nouvelles terres : le plan est écrit sur le cœur (48 × 48) ; sur la carte, tout est décalé de 8 cases.
static func plan() -> Array:
	return plan_du_coeur().map(func(e: Array) -> Array:
		return [e[0], int(e[1]) + DonneesCarte.DECALAGE_DU_COEUR, int(e[2]) + DonneesCarte.DECALAGE_DU_COEUR])


## Les fermes, sur la carte (décalées comme le plan).
static func fermes() -> Array:
	return FERMES.map(func(f: Array) -> Array:
		return [int(f[0]) + DonneesCarte.DECALAGE_DU_COEUR, int(f[1]) + DonneesCarte.DECALAGE_DU_COEUR])


## La liste des choses à construire, dans l'ordre où le joueur les paie (positions du cœur).
static func plan_du_coeur() -> Array:
	var plan: Array = []
	var ordre := ["puits", "marche", "thermes", "temple", "theatre", "ecole"]
	var morceaux := [[13, 20], [21, 29]]

	# Début de partie : une rue, 8 maisons (elles deviennent des tentes avec
	# la route, et donnent des travailleurs), puis l'eau, le blé et le marché.
	for x in range(13, 21):
		plan.append(["route", x, 3])
	for x in range(13, 21):
		plan.append(["parcelle", x, 2])
	plan.append(["puits", 14, 0])
	plan.append(["ferme", FERMES[0][0], FERMES[0][1]])
	plan.append(["grenier", 0, 14])
	plan.append(["marche", 16, 0])
	for x in range(13, 21):
		plan.append(["parcelle", x, 4])
	plan.append(["ferme", FERMES[1][0], FERMES[1][1]])

	var ferme_suivante := 2
	for n in 5:
		var y0: int = RANGEES_DE_SERVICES[n]
		var y1: int = RANGEES_DE_SERVICES[n + 1]
		for m in morceaux:
			for x in range(m[0], m[1] + 1):
				plan.append(["route", x, y0 + 3])
			for rangee in [y0, y1]:
				var services := SERVICES_PAR_RANGEE.filter(func(sv: Array) -> bool: return sv[1] >= m[0] and sv[1] <= m[1])
				services.sort_custom(func(a: Array, b: Array) -> bool: return ordre.find(a[0]) < ordre.find(b[0]))
				# L'eau et la nourriture avant les maisons, le reste après.
				for sv in services.slice(0, 3):
					plan.append([sv[0], sv[1], rangee])
			for x in range(m[0], m[1] + 1):
				plan.append(["parcelle", x, y0 + 2])
			for x in range(m[0], m[1] + 1):
				plan.append(["parcelle", x, y0 + 4])
			for rangee in [y0, y1]:
				var services := SERVICES_PAR_RANGEE.filter(func(sv: Array) -> bool: return sv[1] >= m[0] and sv[1] <= m[1])
				services.sort_custom(func(a: Array, b: Array) -> bool: return ordre.find(a[0]) < ordre.find(b[0]))
				for sv in services.slice(3):
					plan.append([sv[0], sv[1], rangee])
		# Du blé en plus à mesure que la ville grandit.
		for k in 2:
			if ferme_suivante < FERMES.size():
				plan.append(["ferme", FERMES[ferme_suivante][0], FERMES[ferme_suivante][1]])
				ferme_suivante += 1
		if n == 1:
			plan.append(["grenier", 0, 15])
	return plan


## Nouvelles terres (REGLES.md, 23) : le plan d'une terre achetée, en positions de la carte. Une terre est une bande
## de 8 cases de large ; en travers de la bande, le même motif que le cœur : services (rang 0), maisons (2), rue (3),
## maisons (4), services (6). Les services tournent le long de la bande. Par morceaux de 8 cases : la rue, l'eau et la
## nourriture, les maisons, puis le reste.
static func plan_d_une_terre(terre: String) -> Array:
	var cases := ReglesTerres.cases_de(terre)
	var mini_ := Vector2i(999, 999)
	var maxi_ := Vector2i(-1, -1)
	for c in cases:
		mini_ = Vector2i(mini(mini_.x, c.x), mini(mini_.y, c.y))
		maxi_ = Vector2i(maxi(maxi_.x, c.x), maxi(maxi_.y, c.y))
	var en_largeur := (maxi_.x - mini_.x) > (maxi_.y - mini_.y)
	var longueur := (maxi_.x - mini_.x + 1) if en_largeur else (maxi_.y - mini_.y + 1)
	var ordre := ["puits", "marche", "thermes", "temple", "theatre", "ecole"]
	# (le long de la bande, en travers) -> case de la carte.
	var case_de := func(l: int, t: int) -> Vector2i:
		return Vector2i(mini_.x + l, mini_.y + t) if en_largeur else Vector2i(mini_.x + t, mini_.y + l)
	var plan: Array = []
	var debut := 0
	while debut < longueur:
		var fin := mini(debut + 8, longueur)
		var morceau := range(debut, fin)
		for l in morceau:
			var q: Vector2i = case_de.call(l, 3)
			plan.append(["route", q.x, q.y])
		for rang in [0, 6]:
			for l in morceau:
				var sorte: String = ordre[l % ordre.size()]
				if sorte in ["puits", "marche", "thermes"]:
					var q: Vector2i = case_de.call(l, rang)
					plan.append([sorte, q.x, q.y])
		for rang in [2, 4]:
			for l in morceau:
				var q: Vector2i = case_de.call(l, rang)
				plan.append(["parcelle", q.x, q.y])
		for rang in [0, 6]:
			for l in morceau:
				var sorte: String = ordre[l % ordre.size()]
				if not sorte in ["puits", "marche", "thermes"]:
					var q: Vector2i = case_de.call(l, rang)
					plan.append([sorte, q.x, q.y])
		debut = fin
	return plan
