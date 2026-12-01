class_name ReglesGeneration
extends RefCounted
## Fabrique la carte d'un numéro (REGLES.md, section 19). Logique pure : aucun nœud, aucun affichage.
## Le même numéro donne toujours la même carte : le hasard vient d'un RandomNumberGenerator dont la graine
## est tirée du numéro (et de l'essai, quand une carte est retirée parce qu'elle ne tient pas les garanties).

const _COTES: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]


## La carte de ce numéro (0 : la carte classique).
static func carte_du_numero(numero: int) -> Carte:
	if numero == DonneesGeneration.NUMERO_CLASSIQUE:
		return ReglesCarte.creer_carte_de_depart()
	return ReglesCarte.creer_carte_depuis_dessin(agrandir(dessin_retenu(numero), numero))


## Le dessin retenu pour ce numéro : le premier essai qui tient les garanties (19.3).
static func dessin_retenu(numero: int) -> Array[String]:
	var dessin: Array[String] = []
	for essai in DonneesGeneration.ESSAIS_MAXIMUM:
		dessin = dessin_du_numero(numero, essai)
		if tient_les_garanties(dessin):
			break
	return dessin


## Un numéro au hasard (pour « Carte au hasard »).
static func numero_au_hasard(hasard: RandomNumberGenerator) -> int:
	return hasard.randi_range(1, DonneesGeneration.NUMERO_MAXIMUM)


## Le dessin (une ligne de symboles par rangée) d'un numéro, à un essai donné.
static func dessin_du_numero(numero: int, essai: int) -> Array[String]:
	var hasard := RandomNumberGenerator.new()
	hasard.seed = numero * 1000 + essai
	# Le cœur de la carte (48 × 48) ; l'anneau des nouvelles terres est ajouté ensuite (agrandir).
	var largeur := DonneesCarte.COTE_DU_COEUR
	var hauteur := DonneesCarte.COTE_DU_COEUR
	var g: Array = []
	for y in hauteur:
		var rangee: Array[String] = []
		rangee.resize(largeur)
		rangee.fill(".")
		g.append(rangee)

	# Le fleuve, tracé du haut vers le bas ; la carte est couchée ensuite une fois sur deux (de gauche à droite).
	var couchee := hasard.randf() < 0.5
	var w := DonneesGeneration.LARGEUR_DU_FLEUVE
	var bord := DonneesGeneration.MARGE_DU_FLEUVE
	var plus_loin := largeur - DonneesGeneration.MARGE_DU_FLEUVE - w
	var p := hasard.randi_range(DonneesGeneration.ENTREE_LOIN_DU_COIN, largeur - DonneesGeneration.ENTREE_LOIN_DU_COIN - w)
	var positions: Array[int] = []
	for y in hauteur:
		positions.append(p)
		for i in w:
			g[y][p + i] = "~"
		var tirage := hasard.randf()
		if tirage < DonneesGeneration.CHANCE_DE_DEVIER:
			p = maxi(bord, p - 1)
		elif tirage < 2.0 * DonneesGeneration.CHANCE_DE_DEVIER:
			p = mini(plus_loin, p + 1)

	# Le lac, accolé au fleuve.
	if hasard.randf() < DonneesGeneration.CHANCE_D_UN_LAC:
		var a := hasard.randi_range(DonneesGeneration.DEMI_LONGUEUR_DU_LAC.x, DonneesGeneration.DEMI_LONGUEUR_DU_LAC.y)
		var b := hasard.randi_range(DonneesGeneration.DEMI_LARGEUR_DU_LAC.x, DonneesGeneration.DEMI_LARGEUR_DU_LAC.y)
		var y0 := hasard.randi_range(a + 2, hauteur - a - 3)
		var cote := -1 if hasard.randf() < 0.5 else 1
		var x0 := positions[y0] + 1 + cote * (b + 1)
		for y in range(y0 - a, y0 + a + 1):
			for x in range(x0 - b, x0 + b + 1):
				if x < 0 or x >= largeur or y < 0 or y >= hauteur:
					continue
				var dx := float(x - x0) / float(b)
				var dy := float(y - y0) / float(a)
				if dx * dx + dy * dy <= 1.0:
					g[y][x] = "~"

	# L'affluent : il part d'un bord (gauche ou droite) et avance vers le fleuve jusqu'à le toucher.
	if hasard.randf() < DonneesGeneration.CHANCE_D_UN_AFFLUENT:
		var depuis_la_gauche := hasard.randf() < 0.5
		var ya := hasard.randi_range(10, hauteur - 12)
		var xa := 0 if depuis_la_gauche else largeur - 1
		var sens := 1 if depuis_la_gauche else -1
		for pas in largeur:
			if g[ya][xa] == "~" and pas > 0:
				break
			for i in DonneesGeneration.LARGEUR_DE_L_AFFLUENT:
				g[mini(ya + i, hauteur - 1)][xa] = "~"
			xa += sens
			if xa < 0 or xa >= largeur:
				break
			var tirage := hasard.randf()
			if tirage < DonneesGeneration.CHANCE_DE_DEVIER:
				ya = maxi(2, ya - 1)
			elif tirage < 2.0 * DonneesGeneration.CHANCE_DE_DEVIER:
				ya = mini(hauteur - 4, ya + 1)

	# Les rochers : des massifs qui poussent case par case, jamais sur l'eau ni contre elle.
	var massifs := hasard.randi_range(DonneesGeneration.MASSIFS.x, DonneesGeneration.MASSIFS.y)
	for m in massifs:
		var taille := hasard.randi_range(DonneesGeneration.TAILLE_D_UN_MASSIF.x, DonneesGeneration.TAILLE_D_UN_MASSIF.y)
		var depart := Vector2i(-1, -1)
		for tentative in 30:
			var c := Vector2i(hasard.randi_range(0, largeur - 1), hasard.randi_range(0, hauteur - 1))
			if _rocher_possible(g, c.x, c.y):
				depart = c
				break
		if depart.x < 0:
			continue
		var massif: Array[Vector2i] = [depart]
		g[depart.y][depart.x] = "#"
		for tentative in taille * 6:
			if massif.size() >= taille:
				break
			var c: Vector2i = massif[hasard.randi_range(0, massif.size() - 1)] + _COTES[hasard.randi_range(0, 3)]
			if _rocher_possible(g, c.x, c.y):
				g[c.y][c.x] = "#"
				massif.append(c)

	var dessin: Array[String] = []
	for y in hauteur:
		var ligne := ""
		for x in largeur:
			ligne += String(g[x][y]) if couchee else String(g[y][x])
		dessin.append(ligne)
	return dessin


## Nouvelles terres (REGLES.md, 23) : entoure un cœur de 48 × 48 de l'anneau (64 × 64 en tout). Le fleuve qui touche
## un bord du cœur continue tout droit jusqu'au bord de la carte ; quelques massifs de rochers sont posés dans
## l'anneau. Le même numéro donne toujours le même anneau.
static func agrandir(coeur: Array[String], numero: int) -> Array[String]:
	var d := DonneesCarte.DECALAGE_DU_COEUR
	var c := DonneesCarte.COTE_DU_COEUR
	var n := DonneesCarte.LARGEUR_CARTE
	var g: Array = []
	for y in n:
		var rangee: Array[String] = []
		rangee.resize(n)
		rangee.fill(".")
		g.append(rangee)
	for y in c:
		for x in c:
			g[y + d][x + d] = coeur[y][x]
	# Le fleuve continue hors du cœur, tout droit.
	for i in c:
		if coeur[0][i] == "~":
			for y in d:
				g[y][i + d] = "~"
		if coeur[c - 1][i] == "~":
			for y in range(d + c, n):
				g[y][i + d] = "~"
		if coeur[i][0] == "~":
			for x in d:
				g[i + d][x] = "~"
		if coeur[i][c - 1] == "~":
			for x in range(d + c, n):
				g[i + d][x] = "~"
	# Des rochers dans l'anneau.
	var hasard := RandomNumberGenerator.new()
	hasard.seed = numero * 1000 + 999
	var massifs := hasard.randi_range(DonneesGeneration.MASSIFS_DE_L_ANNEAU.x, DonneesGeneration.MASSIFS_DE_L_ANNEAU.y)
	for m in massifs:
		var taille := hasard.randi_range(DonneesGeneration.TAILLE_D_UN_MASSIF.x, DonneesGeneration.TAILLE_D_UN_MASSIF.y)
		var depart := Vector2i(-1, -1)
		for tentative in 40:
			var p := Vector2i(hasard.randi_range(0, n - 1), hasard.randi_range(0, n - 1))
			if ReglesTerres.terre_de(p.x, p.y) != "" and _rocher_possible(g, p.x, p.y):
				depart = p
				break
		if depart.x < 0:
			continue
		var massif: Array[Vector2i] = [depart]
		g[depart.y][depart.x] = "#"
		for tentative in taille * 6:
			if massif.size() >= taille:
				break
			var p: Vector2i = massif[hasard.randi_range(0, massif.size() - 1)] + _COTES[hasard.randi_range(0, 3)]
			if ReglesTerres.terre_de(p.x, p.y) != "" and _rocher_possible(g, p.x, p.y):
				g[p.y][p.x] = "#"
				massif.append(p)
	var dessin: Array[String] = []
	for y in n:
		dessin.append("".join(g[y]))
	return dessin


## Une case de terre libre dont aucune voisine (les 8) n'est de l'eau.
static func _rocher_possible(g: Array, x: int, y: int) -> bool:
	var hauteur := g.size()
	var largeur: int = (g[0] as Array).size()
	if x < 0 or y < 0 or x >= largeur or y >= hauteur or g[y][x] != ".":
		return false
	for dy in range(-1, 2):
		for dx in range(-1, 2):
			var nx := x + dx
			var ny := y + dy
			if nx >= 0 and ny >= 0 and nx < largeur and ny < hauteur and g[ny][nx] == "~":
				return false
	return true


## Les mesures d'un dessin (19.3) : { terre, eau, berges, plus_grand_morceau } (parts entre 0 et 1, berges en cases).
static func mesures(dessin: Array[String]) -> Dictionary:
	var hauteur := dessin.size()
	var largeur := dessin[0].length()
	var terre := 0
	var eau := 0
	var berges := 0
	for y in hauteur:
		for x in largeur:
			var s := dessin[y][x]
			if s == "~":
				eau += 1
			elif s == ".":
				terre += 1
				for d in _COTES:
					var nx := x + d.x
					var ny := y + d.y
					if nx >= 0 and ny >= 0 and nx < largeur and ny < hauteur and dessin[ny][nx] == "~":
						berges += 1
						break
	# Le plus grand morceau de terre d'un seul tenant (voisins par les côtés).
	var vu := PackedByteArray()
	vu.resize(largeur * hauteur)
	var plus_grand := 0
	for depart in largeur * hauteur:
		if vu[depart] == 1 or dessin[depart / largeur][depart % largeur] != ".":
			continue
		var pile: Array[int] = [depart]
		vu[depart] = 1
		var taille := 0
		while not pile.is_empty():
			var i: int = pile.pop_back()
			taille += 1
			var cx := i % largeur
			var cy := i / largeur
			for d in _COTES:
				var nx := cx + d.x
				var ny := cy + d.y
				if nx < 0 or ny < 0 or nx >= largeur or ny >= hauteur:
					continue
				var j := ny * largeur + nx
				if vu[j] == 0 and dessin[ny][nx] == ".":
					vu[j] = 1
					pile.append(j)
		plus_grand = maxi(plus_grand, taille)
	var total := float(largeur * hauteur)
	return {"terre": terre / total, "eau": eau / total, "berges": berges,
			"plus_grand_morceau": 0.0 if terre == 0 else plus_grand / float(terre)}


static func tient_les_garanties(dessin: Array[String]) -> bool:
	var m := mesures(dessin)
	return m["terre"] >= DonneesGeneration.TERRE_MINIMUM and m["eau"] <= DonneesGeneration.EAU_MAXIMUM \
			and m["berges"] >= DonneesGeneration.BERGES_MINIMUM \
			and m["plus_grand_morceau"] >= DonneesGeneration.PLUS_GRAND_MORCEAU_MINIMUM
