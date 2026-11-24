class_name SauvegardeDifferee
extends RefCounted
## Plan des à-coups, phase 2 (2026-11-24) : la partie n'est plus écrite dans le fichier au moment même d'une action
## (≈ 16 ms sur une grande ville, qui s'ajoutaient au redessin). Une action DEMANDE une sauvegarde ; elle est écrite
## sur une image suivante, au plus une fois toutes les INTERVALLE_MS. Certains moments la FORCENT tout de suite :
## le changement de mois, l'ouverture d'un menu, la fermeture de la fenêtre, la perte de focus, la sortie de la scène.
##
## Ce n'est pas une règle du jeu : seulement le moment où le fichier est écrit. Le contenu est le même.
## L'écriture elle-même est donnée par la scène (`ecrire`), ce qui permet de tester l'horloge seule.

## Au plus une écriture toutes les 2 secondes (hors écritures forcées).
const INTERVALLE_MS: int = 2000

var _ecrire: Callable
var _en_attente: bool = false
## L'image où la dernière demande a été faite : on n'écrit jamais pendant l'image de l'action elle-même.
var _image_de_la_demande: int = -1
var _derniere_ecriture_ms: int = -INTERVALLE_MS
## Nombre d'écritures faites (pour les tests et les outils de mesure).
var ecritures: int = 0


func _init(ecrire: Callable) -> void:
	_ecrire = ecrire


## Une action a changé la partie : elle sera écrite plus tard.
func demander(image: int) -> void:
	_en_attente = true
	_image_de_la_demande = image


## Une sauvegarde est-elle en attente ?
func en_attente() -> bool:
	return _en_attente


## À chaque image : écrit si une demande attend, depuis une image précédente, et que l'intervalle est passé.
## Renvoie true si la partie vient d'être écrite.
func tic(maintenant_ms: int, image: int) -> bool:
	if not _en_attente or image <= _image_de_la_demande:
		return false
	if maintenant_ms - _derniere_ecriture_ms < INTERVALLE_MS:
		return false
	_ecrire_maintenant(maintenant_ms)
	return true


## Écrit tout de suite ce qui attend (rien si rien n'attend). Renvoie true si la partie vient d'être écrite.
func forcer(maintenant_ms: int) -> bool:
	if not _en_attente:
		return false
	_ecrire_maintenant(maintenant_ms)
	return true


## Écrit tout de suite, même si rien n'attend (le mois qui passe : la partie est toujours rangée).
func ecrire_maintenant(maintenant_ms: int) -> void:
	_ecrire_maintenant(maintenant_ms)


## Oublie ce qui attend (nouvelle partie : la sauvegarde vient d'être effacée, rien ne doit la réécrire).
func oublier() -> void:
	_en_attente = false


func _ecrire_maintenant(maintenant_ms: int) -> void:
	_en_attente = false
	_derniere_ecriture_ms = maintenant_ms
	ecritures += 1
	_ecrire.call()
