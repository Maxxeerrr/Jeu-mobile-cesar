class_name DonneesTuto
extends RefCounted
## Le tutoriel du début (session S12.1) : les étapes, dans l'ordre.
##
## Ce ne sont pas des règles du jeu : ce sont des conseils. Les seuils
## (6 cases de route, 6 maisons) sont ceux de l'ouverture vérifiée par
## tests/test_tuto.gd : suivie à la lettre, elle donne une ville qui tient.
##
## Chaque étape :
## - id : ce qu'on demande (voir regles_tuto.gd pour comment on sait que c'est fait) ;
## - nombre : le seuil, pour les étapes qui comptent quelque chose ;
## - manuelle : true = on passe à la suivante en touchant « Suivant » (pas de test) ;
## - cases : (retour de testeur du 2026-11-24 : « que je ne puisse construire que 6 chemins, à un endroit
##   prévu ») dans la partie d'apprentissage, ce qu'on peut poser pendant cette étape, et où. Ailleurs, et
##   pendant les étapes sans « cases », rien ne se pose. Ce sont les cases de l'ouverture vérifiée.

## L'ouverture enseignée, sur la carte du tutoriel (la carte classique).
const CHEMINS: Array[Vector2i] = [Vector2i(14, 15) + DonneesCarte.DECALAGE, Vector2i(15, 15) + DonneesCarte.DECALAGE, Vector2i(16, 15) + DonneesCarte.DECALAGE, Vector2i(17, 15) + DonneesCarte.DECALAGE, Vector2i(18, 15) + DonneesCarte.DECALAGE, Vector2i(19, 15) + DonneesCarte.DECALAGE]
const HABITATIONS: Array[Vector2i] = [Vector2i(14, 14) + DonneesCarte.DECALAGE, Vector2i(15, 14) + DonneesCarte.DECALAGE, Vector2i(16, 14) + DonneesCarte.DECALAGE, Vector2i(17, 14) + DonneesCarte.DECALAGE, Vector2i(18, 14) + DonneesCarte.DECALAGE, Vector2i(19, 14) + DonneesCarte.DECALAGE]
const PUITS: Vector2i = Vector2i(16, 12) + DonneesCarte.DECALAGE
const POTAGER: Vector2i = Vector2i(11, 11) + DonneesCarte.DECALAGE
const GRENIER: Vector2i = Vector2i(11, 9) + DonneesCarte.DECALAGE
const MARCHE: Vector2i = Vector2i(18, 12) + DonneesCarte.DECALAGE
const POMPIERS: Vector2i = Vector2i(14, 11) + DonneesCarte.DECALAGE

const ETAPES: Array = [
	{"id": "accueil", "manuelle": true},
	# 2026-11-21 (retour du premier testeur : trop de lecture d'un coup, pas assez expliqué en jeu) : des étapes
	# plus courtes (une action + un « pourquoi »), et de nouvelles étapes pour la vue, le temps, la fiche et le Roi.
	# 2026-11-25 (audit) : la barre du haut n'était jamais présentée.
	{"id": "barre", "manuelle": true},
	# « camera » et « fiche » passent aussi toutes seules quand le joueur fait le geste (ReglesTuto.signaler).
	{"id": "camera", "manuelle": true},
	{"id": "route", "nombre": 6, "cases": {"route": CHEMINS}},
	{"id": "maisons", "nombre": 6, "cases": {"parcelle": HABITATIONS}},
	{"id": "arrivee"},
	{"id": "eau", "cases": {"puits": [PUITS]}},
	{"id": "ble", "cases": {"ferme": [POTAGER], "grenier": [GRENIER]}},
	{"id": "patience"},
	{"id": "marche", "cases": {"marche": [MARCHE]}},
	{"id": "fiche", "manuelle": true},
	{"id": "evoluer", "niveau": "maison"},
	{"id": "vigiles", "cases": {"vigiles": [POMPIERS]}},
	# 2026-11-18 (retour du test de Max) : la contagion d'oubli vidait des quartiers entiers sans prévenir.
	{"id": "quartiers", "manuelle": true},
	{"id": "roi", "manuelle": true},
	# 2026-12-01 (nouvelles terres, REGLES.md 23) : la brume autour de la ville, et comment l'acheter.
	{"id": "terres", "manuelle": true},
	# 2026-11-28 (session « jouable ») : les quartiers illuminés, la grande nouveauté, sont présentés.
	{"id": "illumines", "manuelle": true},
	{"id": "conseils", "manuelle": true},
]

## La carte de la partie d'apprentissage : la carte classique, la même pour tout le monde.
const CARTE_DU_TUTO: int = DonneesGeneration.NUMERO_CLASSIQUE

## Pas de tutoriel (partie sans tutoriel, ou tutoriel terminé / quitté).
const ETAPE_AUCUNE: int = -1
