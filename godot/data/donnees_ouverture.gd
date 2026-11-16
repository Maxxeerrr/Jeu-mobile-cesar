class_name DonneesOuverture
extends RefCounted
## Les bâtiments sous cadenas (REGLES.md, section 18 ; conception validée par Max le 2026-11-02).
## Chaque ouverture : le niveau d'habitation à atteindre ("" = dès le départ) et les bâtiments qu'elle ouvre.

const OUVERTURES: Array = [
	{"niveau": "", "batiments": ["route", "parcelle"]},
	{"niveau": "parcelle", "batiments": ["puits", "bassin", "fontaine", "ferme", "grenier", "marche", "vigiles"]},
	{"niveau": "maison", "batiments": ["petitAutel", "temple", "odeon", "theatre"]},
	{"niveau": "villa", "batiments": ["thermes", "bains", "grandTemple", "arene"]},
	{"niveau": "domus", "batiments": ["ecole", "forum"]},
]
