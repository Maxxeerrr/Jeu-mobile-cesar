class_name Fumees
extends Node2D
## Nuit 3 : ce qui monte des bâtiments, en continu, décalé de l'un à l'autre : une fumée tiède des
## jardins, entrepôts et marchés (les vivres), un encens violet des lieux du souvenir et des
## veillées (la culture), une vapeur turquoise des bains (purification). C'est un décor : il lit
## la carte, ne décide rien et ne change aucun chiffre.

## Par catégorie : couleur de la volute, nombre de volutes, durée d'une montée (secondes).
const SORTES: Dictionary = {
	"vivres": {"couleur": Color(0.7, 0.66, 0.6, 0.5), "nombre": 4, "duree": 4.2},
	# Encens pâle, gris lilas, fin : la flamme errante (feu d'âme violet vif) doit rester seule à être violette.
	"culture": {"couleur": Color(0.78, 0.74, 0.88, 0.3), "nombre": 3, "duree": 4.0},
	"sante": {"couleur": Color(0.5, 0.95, 0.9, 0.34), "nombre": 3, "duree": 3.0},
}
## Les bâtiments de santé qui fument (les bains ; pas les puits ni les fontaines).
const VAPEURS: Array[String] = ["thermes", "bains"]
## Hauteur (unités du monde) que monte une volute.
const MONTEE: float = 22.0

var _ville: Ville
## Les sources : { haut (monde), sorte, graine }.
var _sources: Array[Dictionary] = []
var _texture: Texture2D = Affichage.disque_flou(32)


func _init(ville: Ville) -> void:
	_ville = ville
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


## Relit la carte (après une construction, un mois qui passe).
func rafraichir() -> void:
	_sources = sources_de(_ville)


## Les bâtiments qui fument, et d'où sort la fumée (le haut visible de leur dessin).
static func sources_de(ville: Ville) -> Array[Dictionary]:
	var liste: Array[Dictionary] = []
	var cases := ville.carte.cases
	var largeur := ville.carte.largeur
	for y in ville.carte.hauteur:
		for x in largeur:
			var c := cases[y * largeur + x]
			if c.batiment == Case.AUCUN_BATIMENT or c.est_a_l_arret() or c.en_feu or c.mois_d_inondation > 0:
				continue
			var sorte := DecorDeLaVille.categorie_de_la_case(c)
			if not SORTES.has(sorte) or (sorte == "sante" and not VAPEURS.has(c.batiment)):
				continue
			var nom := Affichage.variante(c.batiment, x, y)
			var rect := Affichage.rect_debout(x, y, Affichage.echelle_de_la_case(c))
			var haut := Affichage.haut_visible_du_sprite(nom)
			var point := Vector2(rect.get_center().x, rect.position.y + rect.size.y * (haut + 0.06))
			liste.append({"haut": point, "sorte": sorte, "graine": float(absi(hash(Vector2i(x, y))) % 1000) / 1000.0})
	return liste


var _attente: float = 0.0


## Redessinées 30 fois par seconde (assez pour des volutes lentes, et moins coûteux).
func _process(delta: float) -> void:
	_attente -= delta
	if not _sources.is_empty() and _attente <= 0.0:
		_attente = 1.0 / 30.0
		queue_redraw()


func _draw() -> void:
	var temps := Time.get_ticks_msec() / 1000.0
	for s in _sources:
		var sorte: Dictionary = SORTES[s["sorte"]]
		var duree: float = sorte["duree"]
		var nombre: int = sorte["nombre"]
		var couleur: Color = sorte["couleur"]
		for k in nombre:
			# Chaque volute a sa phase : elles se suivent, et chaque bâtiment a son rythme.
			var t := fposmod(temps / duree + float(k) / nombre + float(s["graine"]), 1.0)
			var derive := sin(temps * 0.7 + float(s["graine"]) * 9.0 + k) * 3.0 * t
			var ou: Vector2 = s["haut"] + Vector2(derive, -MONTEE * t)
			var rayon := 2.5 + 8.0 * t
			var alpha := couleur.a * sin(PI * t)
			draw_texture_rect(_texture, Rect2(ou - Vector2(rayon, rayon), Vector2(rayon, rayon) * 2.0), false, Color(couleur, alpha))
