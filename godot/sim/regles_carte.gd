class_name ReglesCarte
extends RefCounted
## Les règles de la carte (traduction de src/sim/carte.ts).
##
## GDScript n'a pas d'« erreur levée » comme TypeScript : quand on demande une
## case qui n'existe pas, ou qu'un dessin est faux, on signale l'erreur avec
## push_error et on renvoie null.


## Remet une case à vide : plus de bâtiment, plus d'habitation, plus de feu.
## Le terrain, lui, ne change jamais.
static func vider_la_case(case_a_vider: Case) -> void:
	case_a_vider.batiment = Case.AUCUN_BATIMENT
	case_a_vider.maison = null
	case_a_vider.age = 0
	case_a_vider.en_feu = false
	case_a_vider.mois_d_inondation = 0
	case_a_vider.travailleurs_manquants = 0
	case_a_vider.au_repos = false


## Dit si la case (x, y) existe sur la carte.
## (x et y sont des entiers : GDScript refuse 1.5 ou NaN à cet endroit.)
static func est_dans_la_carte(carte: Carte, x: int, y: int) -> bool:
	return x >= 0 and y >= 0 and x < carte.largeur and y < carte.hauteur


## Renvoie la case (x, y).
## En dehors de la carte : signale une erreur et renvoie null.
static func lire_case(carte: Carte, x: int, y: int) -> Case:
	if not est_dans_la_carte(carte, x, y):
		push_error("La case (%d, %d) est en dehors de la carte." % [x, y])
		return null

	return carte.cases[y * carte.largeur + x]


## Renvoie le terrain de la case (x, y), ou "" en dehors de la carte.
static func lire_terrain(carte: Carte, x: int, y: int) -> String:
	var case_lue := lire_case(carte, x, y)
	return "" if case_lue == null else case_lue.terrain


## Fabrique une carte à partir d'un dessin (une ligne de texte par rangée).
## Utilisé par la carte de départ, et pratique pour écrire des tests courts.
## Renvoie null (avec une erreur) si le dessin est faux.
static func creer_carte_depuis_dessin(dessin: Array[String]) -> Carte:
	var hauteur := dessin.size()

	if hauteur == 0:
		push_error("Le dessin de la carte est vide.")
		return null

	var largeur := dessin[0].length()
	var cases: Array[Case] = []

	for y in hauteur:
		var ligne := dessin[y]

		if ligne.length() != largeur:
			push_error("Ligne %d du dessin : %d cases au lieu de %d. Toutes les lignes doivent avoir la même longueur." % [y, ligne.length(), largeur])
			return null

		for symbole in ligne:
			if not DonneesCarte.SYMBOLE_TERRAIN.has(symbole):
				push_error("Symbole inconnu « %s » dans le dessin de la carte, ligne %d." % [symbole, y])
				return null

			cases.append(Case.new(DonneesCarte.SYMBOLE_TERRAIN[symbole]))

	return Carte.new(largeur, hauteur, cases)


## Crée la carte de départ décrite dans REGLES.md : toujours la même.
static func creer_carte_de_depart() -> Carte:
	var carte := creer_carte_depuis_dessin(ReglesGeneration.agrandir(DonneesCarte.DESSIN_CARTE_DE_DEPART, DonneesGeneration.NUMERO_CLASSIQUE))

	if carte.largeur != DonneesCarte.LARGEUR_CARTE or carte.hauteur != DonneesCarte.HAUTEUR_CARTE:
		push_error("La carte de départ fait %d × %d au lieu de %d × %d." % [carte.largeur, carte.hauteur, DonneesCarte.LARGEUR_CARTE, DonneesCarte.HAUTEUR_CARTE])
		return null

	return carte
