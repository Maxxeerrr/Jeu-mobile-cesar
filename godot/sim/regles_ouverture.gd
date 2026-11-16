class_name ReglesOuverture
extends RefCounted
## Les bâtiments sous cadenas (REGLES.md, section 18). Logique pure : aucun nœud, aucun affichage.
## `ville.cadenas_ouverts` retient la plus haute ouverture atteinte ; elle ne redescend jamais.


## La plus haute ouverture que justifient les habitations présentes (sans lire `cadenas_ouverts`).
static func ouverture_meritee(ville: Ville) -> int:
	var plus_haut_rang := -1
	for placee in ReglesMaisons.maisons_de_la_ville(ville):
		plus_haut_rang = maxi(plus_haut_rang, ReglesMaisons.rang_de((placee["etat"] as EtatMaison).niveau))
	var meritee := 0
	for i in range(1, DonneesOuverture.OUVERTURES.size()):
		if plus_haut_rang >= ReglesMaisons.rang_de(DonneesOuverture.OUVERTURES[i]["niveau"]):
			meritee = i
	return meritee


## Ouvre ce que la ville mérite (plusieurs ouvertures d'un coup si besoin). Ne referme jamais rien.
static func mettre_a_jour(ville: Ville) -> void:
	ville.cadenas_ouverts = maxi(ville.cadenas_ouverts, ouverture_meritee(ville))


## L'ouverture qui contient ce bâtiment.
static func ouverture_de(batiment: String) -> int:
	for i in DonneesOuverture.OUVERTURES.size():
		if batiment in DonneesOuverture.OUVERTURES[i]["batiments"]:
			return i
	return 0


static func est_ouvert(ville: Ville, batiment: String) -> bool:
	return ville.cadenas_ignores or ouverture_de(batiment) <= ville.cadenas_ouverts
