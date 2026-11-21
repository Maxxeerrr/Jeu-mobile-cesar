class_name DonneesBatiments
extends RefCounted
## Valeurs des bâtiments, recopiées de REGLES.md (sections 2 et 3).
## En V1, tous les bâtiments occupent 1 case.

const IDENTIFIANTS_BATIMENTS: Array[String] = [
	"route",
	"parcelle",
	"ferme",
	"grenier",
	"marche",
	"puits",
	"fontaine",
	"thermes",
	"temple",
	"grandTemple",
	"ecole",
	"theatre",
	"arene",
	"petitAutel",
	"bassin",
	"bains",
	"forum",
	"odeon",
	"vigiles",
]

## Les familles de bâtiments, pour ranger le menu de construction.
const CATEGORIES: Array[String] = ["base", "vivres", "sante", "culture", "securite"]

const NOM_DE_LA_CATEGORIE: Dictionary = {
	"base": "Base",
	"vivres": "Vivres",
	"sante": "Santé",
	"culture": "Culture",
	"securite": "Sécurité",
}

## Chaque bâtiment :
## - nom : nom affiché au joueur ;
## - categorie ;
## - cout : coût en deniers ;
## - entretien : ce qu'il coûte chaque mois, en deniers (REGLES.md, section 10.1) ;
## - rayon : rayon d'influence en cases, ou null s'il n'en a pas ;
## - service : le service fourni aux habitations à portée, ou null. Le poste de
##   vigiles n'en fournit aucun : son rayon sert à éteindre les feux ;
## - travailleurs : ce qu'il lui faut pour fonctionner (REGLES.md, section 12.2).
const BATIMENTS: Dictionary = {
	"route": {"nom": "Chemin d'ombre", "categorie": "base", "cout": 5, "entretien": 0, "rayon": null, "service": null, "travailleurs": 0},
	"parcelle": {"nom": "Habitation", "categorie": "base", "cout": 10, "entretien": 0, "rayon": null, "service": null, "travailleurs": 0},

	"ferme": {"nom": "Jardin d'asphodèles", "categorie": "vivres", "cout": 150, "entretien": 2, "rayon": null, "service": null, "travailleurs": 6},
	"grenier": {"nom": "Entrepôt d'offrandes", "categorie": "vivres", "cout": 220, "entretien": 3, "rayon": null, "service": null, "travailleurs": 3},
	"marche": {"nom": "Marché des oboles", "categorie": "vivres", "cout": 180, "entretien": 2, "rayon": 5, "service": "nourriture", "travailleurs": 4},

	"puits": {"nom": "Puits d'oubli", "categorie": "sante", "cout": 60, "entretien": 1, "rayon": 3, "service": "eau", "travailleurs": 0},
	"fontaine": {"nom": "Fontaine d'oubli", "categorie": "sante", "cout": 130, "entretien": 2, "rayon": 5, "service": "eau", "travailleurs": 2},
	"thermes": {"nom": "Bains de flamme froide", "categorie": "sante", "cout": 280, "entretien": 4, "rayon": 4, "service": "hygiene", "travailleurs": 6},

	"temple": {"nom": "Sanctuaire", "categorie": "culture", "cout": 300, "entretien": 4, "rayon": 5, "service": "religion", "travailleurs": 4},
	"grandTemple": {"nom": "Grand sanctuaire", "categorie": "culture", "cout": 700, "entretien": 9, "rayon": 8, "service": "religion", "travailleurs": 10},
	"ecole": {"nom": "Salle des registres", "categorie": "culture", "cout": 250, "entretien": 3, "rayon": 4, "service": "education", "travailleurs": 5},
	"theatre": {"nom": "Théâtre d'ombres", "categorie": "culture", "cout": 380, "entretien": 5, "rayon": 6, "service": "divertissement", "travailleurs": 6},
	"arene": {"nom": "Fosse des spectres", "categorie": "culture", "cout": 800, "entretien": 10, "rayon": 8, "service": "divertissement", "travailleurs": 12},
	"petitAutel": {"nom": "Autel du souvenir", "categorie": "culture", "cout": 90, "entretien": 2, "rayon": 3, "service": "religion", "travailleurs": 0},
	"bassin": {"nom": "Bassin d'oubli", "categorie": "sante", "cout": 70, "entretien": 1, "rayon": 2, "service": "eau", "travailleurs": 0},
	"bains": {"nom": "Grands bains de brume", "categorie": "sante", "cout": 450, "entretien": 9, "rayon": 7, "service": "hygiene", "travailleurs": 10},
	"forum": {"nom": "Tribunal des âmes", "categorie": "culture", "cout": 650, "entretien": 13, "rayon": 10, "service": "education", "travailleurs": 12},
	"odeon": {"nom": "Salle des murmures", "categorie": "culture", "cout": 140, "entretien": 3, "rayon": 3, "service": "divertissement", "travailleurs": 3},

	"vigiles": {"nom": "Poste des gardiens", "categorie": "securite", "cout": 100, "entretien": 2, "rayon": 4, "service": null, "travailleurs": 4},
}

## Les bâtiments auxquels une règle du jeu fait directement appel.
## Les nommer ici évite de les écrire en dur dans la simulation : ajouter un
## bâtiment reste alors un simple ajout de valeurs.
const BATIMENT_ROUTE: String = "route"
const BATIMENT_GRENIER: String = "grenier"
const BATIMENT_FERME: String = "ferme"
## Éteint les feux dans son rayon (REGLES.md, section 11.1).
const BATIMENT_VIGILES: String = "vigiles"

## Les nuisances (REGLES.md, section 12.1) : une habitation dans le rayon de
## l'un de ces bâtiments ne peut pas monter au-dessus du niveau indiqué.
const NUISANCES: Dictionary = {
	"ferme": {"rayon": 2, "niveau_max": "maison"},
	"grenier": {"rayon": 2, "niveau_max": "maison"},
	"marche": {"rayon": 1, "niveau_max": "villa"},
}

## Qui reçoit les travailleurs en premier quand il en manque
## (REGLES.md, section 12.2) : 1 = d'abord. Les bâtiments sans travailleurs
## n'ont pas besoin d'y être.
const PRIORITE_DU_TRAVAIL: Dictionary = {
	"ferme": 1, "grenier": 1, "marche": 1,
	"fontaine": 2,
	"vigiles": 3,
	"thermes": 4, "bains": 4,
	"temple": 5, "grandTemple": 5, "ecole": 5, "forum": 5, "theatre": 5, "odeon": 5, "arene": 5,
}

## Trésor au début d'une partie (REGLES.md, section 2).
const TRESOR_DE_DEPART: int = 1500

## Part du coût rendue quand on démolit : 0 %, on ne récupère rien.
const PART_REMBOURSEE_A_LA_DEMOLITION: float = 0.0

## REGLES.md, section 20 : un bâtiment au repos ne coûte que cette part de son entretien (arrondie au-dessus).
const PART_DE_L_ENTRETIEN_AU_REPOS: float = 0.5


## Les bâtiments d'une catégorie, dans l'ordre du catalogue.
static func batiments_de_la_categorie(categorie: String) -> Array[String]:
	var resultat: Array[String] = []
	for id in IDENTIFIANTS_BATIMENTS:
		if BATIMENTS[id]["categorie"] == categorie:
			resultat.append(id)
	return resultat
