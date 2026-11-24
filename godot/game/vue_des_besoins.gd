class_name VueDesBesoins
extends RefCounted
## Nuit 3 : la « vue des besoins » (bouton œil près de la mini-carte). Au-dessus de chaque maison,
## une pastille dit d'un coup d'œil où elle en est :
## - verte : elle va monter de rang (ou elle est au plus haut) ;
## - ambre : il lui manque quelque chose pour monter (un clic sur elle dit quoi) ;
## - rouge : elle va redescendre, ou une nuisance la bloque.
## Tout vient du diagnostic de la simulation (`ReglesMaisons.diagnostic_de_la_maison`) : rien n'est
## calculé ici, on ne fait que choisir une couleur.

const MONTE: String = "monte"
const AU_PLUS_HAUT: String = "au_plus_haut"
const MANQUE: String = "manque"
const EN_DANGER: String = "en_danger"


## L'état d'une maison d'après son diagnostic.
static func etat(diagnostic: Dictionary) -> String:
	if diagnostic["va_redescendre"] or String(diagnostic["bloquee_par"]) != "":
		return EN_DANGER
	if String(diagnostic["niveau_suivant"]) == "":
		return AU_PLUS_HAUT
	if diagnostic["prete_pour_monter"]:
		return MONTE
	return MANQUE


static func couleur(etat_: String) -> Color:
	match etat_:
		MONTE, AU_PLUS_HAUT:
			return Affichage.ETAT_BON
		EN_DANGER:
			return Affichage.ETAT_DANGER
	return Affichage.ETAT_ATTENTION


## Toutes les maisons de la ville et leur état : { case: état }.
static func etats(ville: Ville) -> Dictionary:
	var resultat := {}
	for y in ville.carte.hauteur:
		for x in ville.carte.largeur:
			var diagnostic: Variant = ReglesMaisons.diagnostic_de_la_maison(ville, x, y)
			if diagnostic != null:
				resultat[Vector2i(x, y)] = etat(diagnostic)
	return resultat


## La légende affichée à l'écran tant que la vue est montrée : [état, mots].
const LIGNES_DE_LA_LEGENDE: Array = [
	[MONTE, "va monter"],
	[MANQUE, "il manque un besoin"],
	[EN_DANGER, "va redescendre"],
]

const LEGENDE: String = "Vue des besoins des maisons :\nvert : elle va monter d'un niveau (ou elle est au plus haut)\nambre : il lui manque quelque chose (cliquez-la)\nrouge : elle va redescendre ou une nuisance la bloque"
