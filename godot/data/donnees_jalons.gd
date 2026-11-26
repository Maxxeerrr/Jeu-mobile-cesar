class_name DonneesJalons
extends RefCounted
## Les premiers pas du règne (REGLES.md, section 21.7 — session « jouable », 2026-11-26 ; valeurs choisies par Claude,
## à relire par Max). Une échelle de petits objectifs pour les premières minutes : chacun se coche dès que la ville le
## remplit, une seule fois, et rapporte un peu d'or. Pas dans la partie d'apprentissage.
##
## Genres de condition :
##   batiments : au moins `nombre` bâtiments parmi `batiments` ;
##   tous      : au moins un de chacun des `batiments` ;
##   habitants : au moins `nombre` habitants ;
##   niveau    : au moins une habitation au niveau `niveau` ou plus ;
##   allumee   : au moins une habitation allumée (4 services ou plus, REGLES.md 21.5).
## `menu` (facultatif) : la catégorie du menu de construction qui brille tant que ce pas est le prochain.
const JALONS: Array[Dictionary] = [
	{"id": "chemin", "texte": "Tracer un chemin", "genre": "batiments", "batiments": ["route"], "nombre": 3, "or": 0, "menu": "base"},
	{"id": "habitations", "texte": "Poser 6 habitations près du chemin", "genre": "batiments", "batiments": ["parcelle"], "nombre": 6, "or": 50, "menu": "base"},
	{"id": "habitants", "texte": "Accueillir 30 habitants", "genre": "habitants", "nombre": 30, "or": 50},
	{"id": "eau", "texte": "Donner de l'eau : un puits", "genre": "batiments", "batiments": ["puits", "fontaine", "bassin"], "nombre": 1, "or": 50, "menu": "sante"},
	{"id": "nourriture", "texte": "Nourrir : potager, grenier et marché", "genre": "tous", "batiments": ["ferme", "grenier", "marche"], "or": 100, "menu": "vivres"},
	{"id": "petite_maison", "texte": "Une « Petite maison » (eau et nourriture)", "genre": "niveau", "niveau": "maison", "or": 100},
	{"id": "deux_cents", "texte": "Atteindre 200 habitants", "genre": "habitants", "nombre": 200, "or": 150},
	{"id": "allumee", "texte": "Une maison allumée (4 services)", "genre": "allumee", "or": 200},
]
