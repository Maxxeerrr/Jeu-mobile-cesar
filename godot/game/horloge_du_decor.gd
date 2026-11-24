class_name HorlogeDuDecor
extends RefCounted
## Le temps du décor (retour de testeur du 2026-11-24 : « si je fais pause, il faut que tout se fige, y compris
## le décor ») : une horloge à part, qui avance avec les images et s'arrête quand le jeu est en pause.
##
## Le décor (âmes, fumées, rochers, Colosse, lampes, ciel, fleuve, cascade) lit `secondes` au lieu de l'horloge
## réelle, et les shaders lisent le paramètre global `temps_du_decor` (déclaré dans project.godot). Les retours
## au joueur (sélection qui pulse, chiffres flottants, anneau d'une pose) restent sur l'horloge réelle : ils
## répondent à un geste, ils ne font pas partie du monde.
##
## Pur affichage : aucune règle du jeu ne lit cette horloge.

## Le nom du paramètre global des shaders (project.godot, section [shader_globals]).
const PARAMETRE: StringName = &"temps_du_decor"

## Les secondes de décor écoulées depuis le lancement (arrêtées pendant la pause).
static var secondes: float = 0.0
## Le décor est-il figé ?
static var fige: bool = false


## Une image passe : le décor avance de `delta` secondes, sauf s'il est figé.
static func avancer(delta: float) -> void:
	secondes += pas(delta)
	RenderingServer.global_shader_parameter_set(PARAMETRE, secondes)


## Le pas d'une image pour le décor : `delta`, ou 0 quand il est figé.
static func pas(delta: float) -> float:
	return 0.0 if fige else delta
