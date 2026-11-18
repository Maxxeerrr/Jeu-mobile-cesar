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
	{"id": "route", "nombre": 6},
	{"id": "maisons", "nombre": 6},
	{"id": "eau"},
	{"id": "ble"},
	{"id": "patience"},
	{"id": "marche"},
	{"id": "vigiles"},
	{"id": "evoluer", "niveau": "maison"},
	# 2026-11-18 (retour du test de Max) : la contagion d'oubli vidait des quartiers entiers sans prévenir.
	{"id": "quartiers", "manuelle": true},
	{"id": "conseils", "manuelle": true},
]

## Pas de tutoriel (partie sans tutoriel, ou tutoriel terminé / quitté).
const ETAPE_AUCUNE: int = -1
