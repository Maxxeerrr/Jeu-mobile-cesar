class_name ChiffresFlottants
extends Node2D
## Nuit 3 : les petits textes qui montent de la carte et s'effacent (« −150 » quand on construit,
## « + rang » quand une maison monte, « −225 » au sacrifice). C'est un retour visuel : il ne décide
## rien, la scène lui dit quoi écrire et où.

const DUREE: float = 1.7
## Hauteur (unités du monde) parcourue en montant.
const MONTEE: float = 18.0
const TAILLE: int = 9

## Chaque texte : { texte, couleur, depart (monde), naissance (secondes) }.
var _textes: Array[Dictionary] = []


func _init() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	z_index = 5


func ajouter(texte: String, couleur: Color, position_monde: Vector2, retard: float = 0.0) -> void:
	_textes.append({"texte": texte, "couleur": couleur, "depart": position_monde,
			"naissance": Time.get_ticks_msec() / 1000.0 + retard})
	queue_redraw()


func nombre() -> int:
	return _textes.size()


func _process(_delta: float) -> void:
	if _textes.is_empty():
		return
	var maintenant := Time.get_ticks_msec() / 1000.0
	_textes = _textes.filter(func(t: Dictionary) -> bool: return maintenant - float(t["naissance"]) < DUREE)
	queue_redraw()


func _draw() -> void:
	var police := ThemeDB.fallback_font
	var maintenant := Time.get_ticks_msec() / 1000.0
	for t in _textes:
		var age := maintenant - float(t["naissance"])
		if age < 0.0:
			continue
		var avance := age / DUREE
		# Monte vite puis ralentit ; apparaît d'un coup, s'efface à la fin.
		var y := -MONTEE * (1.0 - pow(1.0 - avance, 2.0))
		var alpha := clampf((1.0 - avance) * 2.5, 0.0, 1.0)
		var texte: String = t["texte"]
		var largeur := police.get_string_size(texte, HORIZONTAL_ALIGNMENT_LEFT, -1, TAILLE).x
		var ou: Vector2 = t["depart"] + Vector2(-largeur / 2.0, y)
		var couleur: Color = t["couleur"]
		draw_string_outline(police, ou, texte, HORIZONTAL_ALIGNMENT_LEFT, -1, TAILLE, 3, Color(0.02, 0.04, 0.05, 0.85 * alpha))
		draw_string(police, ou, texte, HORIZONTAL_ALIGNMENT_LEFT, -1, TAILLE, Color(couleur, alpha))
