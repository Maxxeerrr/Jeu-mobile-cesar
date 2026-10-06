extends GutTest
## Règle n°1 : sim/ et data/ ne connaissent ni l'affichage, ni game/.

const DOSSIERS: Array[String] = ["res://sim", "res://data"]
const INTERDITS: Array[String] = [
	"extends Node", "extends Control", "extends Sprite", "Node2D", "TileMap",
	"get_tree(", "get_node(", "$", "preload(\"res://game", "load(\"res://game",
	"res://game", "Input.", "DisplayServer", "RenderingServer",
]


func _fichiers_gd(dossier: String) -> Array[String]:
	var resultat: Array[String] = []
	var dir := DirAccess.open(dossier)
	if dir == null:
		return resultat
	for nom in dir.get_files():
		if nom.ends_with(".gd"):
			resultat.append(dossier + "/" + nom)
	for sous in dir.get_directories():
		resultat.append_array(_fichiers_gd(dossier + "/" + sous))
	return resultat


func test_sim_et_data_nutilisent_pas_laffichage() -> void:
	var fautes: Array[String] = []
	for dossier in DOSSIERS:
		for chemin in _fichiers_gd(dossier):
			var texte := FileAccess.get_file_as_string(chemin)
			for mot in INTERDITS:
				if texte.contains(mot):
					fautes.append("%s contient « %s »" % [chemin, mot])
	assert_eq(fautes, [], "sim/ et data/ ne doivent jamais utiliser l'affichage")


func test_les_dossiers_existent() -> void:
	for dossier in ["res://sim", "res://data", "res://game", "res://assets/sprites", "res://tests"]:
		assert_true(DirAccess.dir_exists_absolute(dossier), dossier + " doit exister")


func _contient_un_interdit(texte: String) -> bool:
	for mot in INTERDITS:
		if texte.contains(mot):
			return true
	return false


func test_le_detecteur_repere_un_fichier_fautif() -> void:
	assert_true(_contient_un_interdit("extends Node2D\nfunc f(): get_tree()"), "doit repérer l'affichage")
	assert_false(_contient_un_interdit("extends RefCounted\nvar tresor: int = 0"), "une classe de sim propre passe")
