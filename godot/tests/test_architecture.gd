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


# ─── Audit A2 (2026-11-24) : pas de règle de jeu écrite dans game/ ───
# On ne peut pas reconnaître toute règle à coup sûr ; on vérifie deux choses précises.

## Une écriture dans l'état de la ville : `ville.tresor = …`, `_ville.carte.cases[i].en_feu = …`, `ville.ble -= …`.
## (Une comparaison `ville.tresor == 0` n'en est pas une.)
const MOTIF_ECRITURE_DANS_LA_VILLE := r"\b_?ville(\.[A-Za-z_][A-Za-z_0-9]*|\[[^\]]*\])+\s*([-+*/]?=)(?!=)"
## Compter soi-même les services d'une case ou en fixer le seuil : c'est le travail de la simulation (A1).
const COMPTAGE_DES_SERVICES_INTERDIT: Array[String] = ["DonneesServices.SERVICES", "const SERVICES_POUR"]


func _ecritures_dans_la_ville(texte: String) -> Array[String]:
	var motif := RegEx.new()
	motif.compile(MOTIF_ECRITURE_DANS_LA_VILLE)
	var trouvees: Array[String] = []
	for ligne in texte.split("\n"):
		var code := ligne.get_slice("#", 0)
		if motif.search(code) != null:
			trouvees.append(ligne.strip_edges())
	return trouvees


func test_le_detecteur_d_ecriture_dans_la_ville_fonctionne() -> void:
	assert_eq(_ecritures_dans_la_ville("\tville.tresor = 5").size(), 1)
	assert_eq(_ecritures_dans_la_ville("\t_ville.ble -= 3").size(), 1)
	assert_eq(_ecritures_dans_la_ville("\tville.carte.cases[i].en_feu = true").size(), 1)
	assert_eq(_ecritures_dans_la_ville("\tif ville.tresor == 0:").size(), 0, "une comparaison n'est pas une écriture")
	assert_eq(_ecritures_dans_la_ville("\tvar t := ville.tresor").size(), 0, "une lecture n'est pas une écriture")
	assert_eq(_ecritures_dans_la_ville("\t# ville.tresor = 5").size(), 0, "un commentaire ne compte pas")


func test_game_ne_modifie_jamais_l_etat_de_la_ville() -> void:
	for chemin in _fichiers_gd("res://game"):
		var trouvees := _ecritures_dans_la_ville(FileAccess.get_file_as_string(chemin))
		assert_eq(trouvees.size(), 0, "%s écrit dans la ville (c'est le rôle de sim/) : %s" % [chemin, trouvees])


func test_game_ne_compte_pas_les_services_d_une_case() -> void:
	for chemin in _fichiers_gd("res://game"):
		var texte := FileAccess.get_file_as_string(chemin)
		for interdit in COMPTAGE_DES_SERVICES_INTERDIT:
			assert_false(texte.contains(interdit), "%s contient « %s » : le comptage des services est dans sim/ (A1)" % [chemin, interdit])
