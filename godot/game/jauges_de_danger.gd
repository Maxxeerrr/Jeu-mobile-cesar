class_name JaugesDeDanger
extends Control
## Petites barres de chargement sous la barre du haut, pour les dangers qui
## montent peu à peu : mécontentement, famine, dette. Une barre n'apparaît que
## si elle est au-dessus de zéro ; elle passe du jaune au rouge en se remplissant.
## Les aléas (feu, crue…) n'y sont pas : on ne peut pas les voir venir.
##
## Elle ne décide rien : on lui donne les valeurs, elle les dessine.

const LARGEUR_BARRE: float = 68.0
const HAUTEUR_BARRE: float = 11.0
const ECART: float = 4.0

## Chaque jauge : { "nom", "valeur", "maximum", "seuil" (marque facultative, -1 sinon) }.
var _jauges: Array[Dictionary] = []
var _largeur_ecran: float = 640.0


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


## Place les jauges au milieu de l'écran, juste sous la barre du haut.
func placer(largeur_ecran: float, haut: float) -> void:
	_largeur_ecran = largeur_ecran
	position = Vector2(0, haut + 2.0)
	size = Vector2(largeur_ecran, HAUTEUR_BARRE)
	queue_redraw()


func mettre_a_jour(jauges: Array) -> void:
	_jauges.assign(jauges.filter(func(j: Dictionary) -> bool: return j["valeur"] > 0))
	queue_redraw()


func _draw() -> void:
	var total := _jauges.size() * LARGEUR_BARRE + maxi(0, _jauges.size() - 1) * ECART
	var x := (_largeur_ecran - total) / 2.0
	var police := ThemeDB.fallback_font

	for j in _jauges:
		var rapport := clampf(float(j["valeur"]) / float(j["maximum"]), 0.0, 1.0)
		var couleur := Color("e8d34a").lerp(Color("e0453a"), rapport)
		var cadre := Rect2(x, 0, LARGEUR_BARRE, HAUTEUR_BARRE)

		draw_rect(cadre, Color(0.1, 0.1, 0.09, 0.8))
		draw_rect(Rect2(x, 0, LARGEUR_BARRE * rapport, HAUTEUR_BARRE), Color(couleur, 0.9))
		if j["seuil"] >= 0:
			var xs := x + LARGEUR_BARRE * float(j["seuil"]) / float(j["maximum"])
			draw_line(Vector2(xs, 0), Vector2(xs, HAUTEUR_BARRE), Color.WHITE, 1.0)
		draw_rect(cadre, Color(0.9, 0.85, 0.7, 0.8), false, 1.0)
		draw_string_outline(police, Vector2(x + 3, HAUTEUR_BARRE - 2.5), j["nom"], HORIZONTAL_ALIGNMENT_LEFT,
				LARGEUR_BARRE - 4, 8, 3, Color(0, 0, 0, 0.9))
		draw_string(police, Vector2(x + 3, HAUTEUR_BARRE - 2.5), j["nom"], HORIZONTAL_ALIGNMENT_LEFT,
				LARGEUR_BARRE - 4, 8, Color.WHITE)
		x += LARGEUR_BARRE + ECART
