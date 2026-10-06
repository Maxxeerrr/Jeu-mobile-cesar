class_name Case
extends RefCounted
## Une case de la carte.

## Le terrain ne change jamais.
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

## Une case sans bâtiment. (En TypeScript, c'était `null`.)
const AUCUN_BATIMENT: String = ""


func _init(terrain_de_la_case: String) -> void:
	terrain = terrain_de_la_case


## Une copie indépendante, pour pouvoir remettre la case telle quelle plus tard.
func copier() -> Case:
	var copie := Case.new(terrain)
	copie.batiment = batiment
	copie.maison = null if maison == null else maison.copier()
	copie.age = age
	copie.en_feu = en_feu
	copie.mois_d_inondation = mois_d_inondation
	return copie
