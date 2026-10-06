extends SceneTree
## Outil de contrôle : joue quelques actions dans le vrai jeu, « ferme » le
## jeu, le relance, et compare la ville avant et après. Utilise la vraie
## sauvegarde (user://sauvegarde.json) : à lancer avec un autre profil, voir
## les commandes de CLAUDE.md. Affiche OK ou ÉCHEC.

var _etape := 0
var _scene: SceneJeu
var _avant: Dictionary
var _attente := 5


func _initialize() -> void:
	Stockage.effacer()
	_lancer()


func _lancer() -> void:
	_scene = load("res://game/main.tscn").instantiate()
	root.add_child(_scene)


func _process(_delta: float) -> bool:
	if _attente > 0:
		_attente -= 1
		return false
	match _etape:
		0:
			# Partie neuve : on joue.
			var v := _scene.ville
			v.tresor = 5000
			for x in range(12, 18):
				ReglesVille.construire(v, "route", x, 15)
				ReglesVille.construire(v, "parcelle", x, 14)
			ReglesVille.construire(v, "puits", 14, 13)
			_scene.sauvegarder()
			for i in 5:
				_scene.passer_un_mois()
			_scene.changer_l_impot()
			_avant = Sauvegarde.vers_dictionnaire(_scene.ville)
			print("Partie jouée : an %d mois %d, %d deniers, %d habitants" % [v.date.an, v.date.mois, v.tresor, ReglesMaisons.population(v)])
			_scene.queue_free()
			_etape = 1
			_attente = 3
		1:
			print("Jeu fermé, taille du fichier : ", FileAccess.get_file_as_bytes(Stockage.CHEMIN).size(), " octets")
			_lancer()
			_etape = 2
			_attente = 5
		2:
			var apres := Sauvegarde.vers_dictionnaire(_scene.ville)
			print("RÉSULTAT : ", "OK, ville identique après relance" if apres == _avant else "ÉCHEC, la ville a changé")
			Stockage.effacer()
			quit()
	return false
