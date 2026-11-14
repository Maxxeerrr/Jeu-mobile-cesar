extends "res://outils/capture_belle_ville.gd"
## Outil de la mission nocturne (hors du jeu) : remplit la carte comme une ville de fin de partie
## (rangées d'habitations entre des chemins, services réguliers) pour juger la densité à l'écran.
## Utilisation, depuis godot/ :
##   Godot --resolution 1920x1080 -s ../experimentation_visuelle/outils/capture_grande_ville.gd -- <dossier>

const SERVICES_EN_RONDE: Array[String] = ["puits", "marche", "temple", "theatre", "vigiles", "ecole", "thermes", "fontaine",
	"forum", "arene", "grandTemple", "bains", "odeon", "bassin", "petitAutel", "grenier"]


func _composer() -> void:
	var ville := _scene.ville
	ville.tresor = 100000000
	_scene.changer_la_vitesse("pause")
	var tour := 0
	for y in range(2, 46):
		for x in range(2, 46):
			if y % 3 == 0 or x % 8 == 0:
				ReglesVille.construire(ville, "route", x, y)
			elif x < 7:
				ReglesVille.construire(ville, "ferme" if y % 3 == 1 else "grenier", x, y)
			elif x % 8 == 4 and y % 3 == 1:
				ReglesVille.construire(ville, SERVICES_EN_RONDE[tour % SERVICES_EN_RONDE.size()], x, y)
				tour += 1
			elif ReglesVille.construire(ville, "parcelle", x, y).ok:
				var niveau := "palais"
				if (x * 7 + y * 13) % 10 == 0:
					niveau = "domus"
				elif (x * 5 + y * 3) % 17 == 0:
					niveau = "villa"
				ReglesCarte.lire_case(ville.carte, x, y).maison.niveau = niveau
	_scene.dessin.rafraichir()
	_scene.rafraichir_l_interface()
