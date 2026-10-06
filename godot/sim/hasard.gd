class_name Hasard
extends RefCounted
## Le hasard du jeu (REGLES.md, section 11.6) — traduction de src/sim/hasard.ts.
##
## **Tout** tirage au sort passe par un « hasard » : une fonction (Callable)
## sans paramètre qui renvoie un nombre entre 0 (compris) et 1 (non compris).
## Le jeu lui donne `du_jeu()` ; les tests lui donnent des tirages fixés à
## l'avance, pour que chaque imprévu soit reproductible.


## Le vrai hasard, celui de la partie.
static func du_jeu() -> Callable:
	return func() -> float: return randf()


## Un tirage : l'évènement arrive-t-il, avec cette chance (entre 0 et 1) ?
static func arrive(hasard: Callable, chance: float) -> bool:
	if chance <= 0.0:
		return false

	return float(hasard.call()) < chance


## Un hasard qui ne fait jamais rien arriver : pratique pour les tests.
static func jamais() -> Callable:
	return func() -> float: return 0.999999


## Un hasard qui fait tout arriver : pratique pour les tests.
static func toujours() -> Callable:
	return func() -> float: return 0.0


## Un hasard qui rejoue des tirages fixés, dans l'ordre, puis ne fait plus
## rien arriver une fois la liste épuisée.
static func tirages_fixes(tirages: Array) -> Callable:
	# Piège GDScript : une fonction anonyme garde une **copie** des nombres
	# qu'elle utilise. Le rang est donc rangé dans un tableau, qui, lui, est
	# partagé : c'est ce qui lui permet d'avancer d'un appel à l'autre.
	var rang := [0]

	return func() -> float:
		var tirage: float = tirages[rang[0]] if rang[0] < tirages.size() else 0.999999
		rang[0] += 1
		return tirage
