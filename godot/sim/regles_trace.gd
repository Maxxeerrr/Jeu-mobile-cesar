class_name ReglesTrace
extends RefCounted
## Les cases d'un tracé : le joueur glisse la souris d'une case de départ à une
## case d'arrivée, et on lui donne toutes les cases entre les deux.
##
## - routes : une ligne droite, dans le sens où la souris est allée le plus loin ;
## - parcelles d'habitation : un rectangle plein.
##
## Les cases sont rangées en partant du départ : si l'argent manque, ce sont
## les plus éloignées qui ne sont pas posées.


## Ce bâtiment se pose-t-il en série ?
static func est_en_serie(batiment: String) -> bool:
	return DonneesTrace.FORMES.has(batiment)


static func cases_du_trace(batiment: String, depart: Vector2i, arrivee: Vector2i) -> Array[Vector2i]:
	var cases: Array[Vector2i] = []

	if not est_en_serie(batiment):
		cases.append(depart)
		return cases

	if DonneesTrace.FORMES[batiment] == DonneesTrace.FORME_LIGNE:
		var dx := arrivee.x - depart.x
		var dy := arrivee.y - depart.y

		if absi(dx) >= absi(dy):
			for i in range(0, absi(dx) + 1):
				cases.append(Vector2i(depart.x + i * signi(dx), depart.y))
		else:
			for i in range(0, absi(dy) + 1):
				cases.append(Vector2i(depart.x, depart.y + i * signi(dy)))
		return cases

	var pas_x := 1 if arrivee.x >= depart.x else -1
	var pas_y := 1 if arrivee.y >= depart.y else -1

	for j in range(0, absi(arrivee.y - depart.y) + 1):
		for i in range(0, absi(arrivee.x - depart.x) + 1):
			cases.append(Vector2i(depart.x + i * pas_x, depart.y + j * pas_y))
	return cases
