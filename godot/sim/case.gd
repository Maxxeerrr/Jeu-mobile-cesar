class_name Case
extends RefCounted
## Une case de la carte.

## Le terrain. Il ne change que lorsqu'un rocher est déblayé (REGLES.md, 1.1) : il devient de la terre.
var terrain: String
## Le bâtiment posé sur la case, ou AUCUN_BATIMENT ("") si elle est vide.
var batiment: String = AUCUN_BATIMENT
## L'habitation portée par la case, ou null.
## Seules les parcelles d'habitation en ont une.
var maison: EtatMaison = null
## L'âge du bâtiment en mois, depuis sa construction (REGLES.md, 11.5).
var age: int = 0
## Le bâtiment brûle : il sera sauvé ou détruit au début du mois prochain.
var en_feu: bool = false
## Mois pendant lesquels la ferme, inondée, ne produit plus rien.
var mois_d_inondation: int = 0
## Les travailleurs qui lui manquaient au début du mois (REGLES.md, 12.2).
## Plus de 0 : le bâtiment est à l'arrêt.
var travailleurs_manquants: int = 0
## Le joueur a mis ce bâtiment au repos (REGLES.md, section 20) : il ne fonctionne plus et ne prend aucun travailleur.
var au_repos: bool = false

## Une case sans bâtiment. (En TypeScript, c'était `null`.)
const AUCUN_BATIMENT: String = ""


func _init(terrain_de_la_case: String) -> void:
	terrain = terrain_de_la_case


## Le bâtiment est-il à l'arrêt (faute de travailleurs, ou mis au repos par le joueur, section 20) ?
func est_a_l_arret() -> bool:
	return travailleurs_manquants > 0 or au_repos


## Une copie indépendante, pour pouvoir remettre la case telle quelle plus tard.
func copier() -> Case:
	var copie := Case.new(terrain)
	copie.batiment = batiment
	copie.maison = null if maison == null else maison.copier()
	copie.age = age
	copie.en_feu = en_feu
	copie.mois_d_inondation = mois_d_inondation
	copie.travailleurs_manquants = travailleurs_manquants
	copie.au_repos = au_repos
	return copie
