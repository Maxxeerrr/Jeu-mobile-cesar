extends GutTest
## Règle n°1 : sim/ et data/ ne connaissent ni l'affichage ni les scènes.

const DOSSIERS: Array[String] = ["res://sim", "res://data"]
const INTERDITS: Array[String] = [
	"extends Node", "extends Control", "extends Sprite", "extends Node2D",
	"get_tree", "res://game", "preload(\"res://game", "load(\"res://game",
	"Input.", "DisplayServer",
]

func _fichiers_gd(dossier: String) -> Array[String]:
	var resultat: Array[String] = []
	for nom in DirAccess.get_files_at(dossier):
		if nom.ends_with(".gd"):
			resultat.append(dossier + "/" + nom)
	for sous in DirAccess.get_directories_at(dossier):
		resultat.append_array(_fichiers_gd(dossier + "/" + sous))
	return resultat

func _contient_interdit(texte: String) -> bool:
	for interdit in INTERDITS:
		if texte.contains(interdit):
			return true
	return false

func test_le_detecteur_fonctionne() -> void:
	assert_true(_contient_interdit("extends Node2D"), "doit détecter un nœud")
	assert_true(_contient_interdit("get_tree().quit()"), "doit détecter get_tree")
	assert_false(_contient_interdit("extends RefCounted"), "RefCounted est autorisé")

func test_sim_et_data_sans_affichage() -> void:
	pass_test("dossiers vides au départ : rien à vérifier tant que M2 n'a pas commencé")
	for dossier in DOSSIERS:
		for chemin in _fichiers_gd(dossier):
			var texte: String = FileAccess.get_file_as_string(chemin)
			for interdit in INTERDITS:
				assert_false(texte.contains(interdit), "%s contient « %s »" % [chemin, interdit])
