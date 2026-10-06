class_name DonneesServices
extends RefCounted
## Les services qu'une habitation peut recevoir, recopiés de REGLES.md (section 8).
##
## Un service ne connaît pas les bâtiments qui le fournissent : c'est chaque
## bâtiment qui déclare le sien, dans donnees_batiments.gd. Plusieurs bâtiments
## peuvent donc fournir le même service avec des rayons différents.

const SERVICES: Array[String] = [
	"eau",
	"nourriture",
	"religion",
	"divertissement",
	"hygiene",
	"education",
]

## Le nom à montrer au joueur.
const NOM_DU_SERVICE: Dictionary = {
	"eau": "eau",
	"nourriture": "nourriture",
	"religion": "religion",
	"divertissement": "divertissement",
	"hygiene": "hygiène",
	"education": "éducation",
}

## Le service que le grenier alimente : un marché ne nourrit personne si le
## grenier de la ville est vide (REGLES.md, section 3).
const SERVICE_NOURRITURE: String = "nourriture"
