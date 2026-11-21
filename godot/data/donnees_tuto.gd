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
## - manuelle : true = on passe à la suivante en touchant « Suivant » (pas de test).

const ETAPES: Array = [
	{"id": "accueil", "manuelle": true},
	# 2026-11-21 (retour du premier testeur : trop de lecture d'un coup, pas assez expliqué en jeu) : des étapes
	# plus courtes (une action + un « pourquoi »), et de nouvelles étapes pour la vue, le temps, la fiche et le Roi.
	{"id": "camera", "manuelle": true},
	{"id": "route", "nombre": 6},
	{"id": "maisons", "nombre": 6},
	{"id": "arrivee"},
	{"id": "eau"},
	{"id": "ble"},
	{"id": "patience"},
	{"id": "marche"},
	{"id": "fiche", "manuelle": true},
	{"id": "evoluer", "niveau": "maison"},
	{"id": "vigiles"},
	# 2026-11-18 (retour du test de Max) : la contagion d'oubli vidait des quartiers entiers sans prévenir.
	{"id": "quartiers", "manuelle": true},
	{"id": "roi", "manuelle": true},
	{"id": "conseils", "manuelle": true},
]

## La carte de la partie d'apprentissage : la carte classique, la même pour tout le monde.
const CARTE_DU_TUTO: int = DonneesGeneration.NUMERO_CLASSIQUE

## Pas de tutoriel (partie sans tutoriel, ou tutoriel terminé / quitté).
const ETAPE_AUCUNE: int = -1
