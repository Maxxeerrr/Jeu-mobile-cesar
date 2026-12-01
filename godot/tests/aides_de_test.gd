class_name AidesDeTest
extends RefCounted
## Outils **réservés aux tests** (traduction de src/sim/aides-de-test.ts).
## Aucun fichier du jeu n'a le droit de s'en servir.

## Côté de la carte d'essai.
##
## Assez grand pour que le plus long rayon du jeu (l'arène et le grand temple,
## 8 cases) tienne entièrement de part et d'autre du centre.
const COTE_ESSAI: int = 21

## Le centre de la carte d'essai.
const CENTRE_ESSAI: int = 10


## Une ville d'essai : carte carrée toute en herbe, un trésor confortable, et
## un grenier garni — sinon les marchés ne nourrissent personne et la plupart
## des tests parleraient d'autre chose que de ce qu'ils vérifient.
##
## Les tests qui portent sur le blé lui-même règlent `ble` eux-mêmes.
##
## Elle ignore aussi la main-d'œuvre (tous les bâtiments tournent) : seuls les
## tests de la main-d'œuvre la remettent, avec `avec_main_d_oeuvre = true`.
static func ville_d_essai(cote: int = COTE_ESSAI, avec_main_d_oeuvre: bool = false) -> Ville:
	var dessin: Array[String] = []
	for i in cote:
		dessin.append(".".repeat(cote))
	var ville := Ville.new(ReglesCarte.creer_carte_depuis_dessin(dessin), 100000)
	ville.ble = 1000
	ville.main_d_oeuvre_ignoree = not avec_main_d_oeuvre
	# Les cadenas (REGLES.md, 18) ne gênent pas les tests qui portent sur autre chose ; test_ouverture.gd les remet.
	ville.cadenas_ignores = true
	# La grâce du Roi (REGLES.md, 21.3, session « jouable ») ne gêne pas les tests qui portent sur autre chose :
	# une taxe impayée y reste impayée. test_difficulte.gd la remet.
	ville.reglages_d_essai = {"graces_du_roi": 0}
	# Les premiers pas (21.7) versent de l'or : dans la ville d'essai, ils sont déjà faits. test_jalons.gd les remet.
	for jalon in DonneesJalons.JALONS:
		ville.jalons.append(jalon["id"])
	return ville


## Les positions {x, y} des cases d'un terrain, dans l'ordre de la carte.
## Avec `seulement_libres`, on saute les cases qui portent déjà un bâtiment.
static func positions_du_terrain(carte: Carte, terrain: String, seulement_libres: bool = false) -> Array[Vector2i]:
	var resultat: Array[Vector2i] = []
	for y in carte.hauteur:
		for x in carte.largeur:
			var c := ReglesCarte.lire_case(carte, x, y)
			if c.terrain == terrain and (not seulement_libres or c.batiment == Case.AUCUN_BATIMENT):
				resultat.append(Vector2i(x, y))
	return resultat


## La première case d'un terrain donné.
## On ne code aucune coordonnée en dur : comme ça, les tests restent valables
## même si le dessin de la carte est modifié.
static func premiere_case(carte: Carte, terrain: String) -> Vector2i:
	return positions_du_terrain(carte, terrain)[0]


## Une vraie ville de départ (carte de départ, trésor de départ), mais **sans cadenas** (REGLES.md, 18) :
## pour les tests qui posent librement des bâtiments sur la vraie carte. Les tests des cadenas et du
## tutoriel gardent `ReglesVille.creer_ville()`.
static func ville_neuve() -> Ville:
	var ville := ReglesVille.creer_ville()
	ville.cadenas_ignores = true
	# Nouvelles terres (REGLES.md, 23) : toute la carte est ouverte, comme les cadenas (test_terres.gd les teste).
	ville.terres_achetees.assign(DonneesTerres.TERRES)
	return ville
