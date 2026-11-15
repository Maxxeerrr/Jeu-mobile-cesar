class_name Fumees
extends Node2D
## Nuit 3 : ce qui monte des bâtiments, en continu, décalé de l'un à l'autre : une fumée tiède des
## jardins, entrepôts et marchés (les vivres), un encens blanc glacé des lieux du souvenir et des
## veillées (la culture), une vapeur turquoise des bains (purification). C'est un décor : il lit
## la carte, ne décide rien et ne change aucun chiffre.

## Par catégorie : couleur de la volute, nombre de volutes, durée d'une montée (secondes).
const SORTES: Dictionary = {
	# Étape 2 : volutes agrandies (« taille ») : à 1, elles ne faisaient que de petites taches en vue
	# moyenne (mesuré : même noires et opaques, à peine visibles).
	"vivres": {"couleur": Color(0.7, 0.66, 0.6, 0.45), "nombre": 4, "duree": 4.2, "taille": 1.8},
	# Étape 1 (D5) : encens blanc glacé #e6fafa, comme la couleur de la culture ; le violet est réservé à la malédiction.
	"culture": {"couleur": Color("e6fafa", 0.3), "nombre": 3, "duree": 4.0, "taille": 1.7},
	"sante": {"couleur": Color(0.5, 0.95, 0.9, 0.3), "nombre": 3, "duree": 3.0, "taille": 1.8},
}
## Étape 2 : le foyer d'une maison allumée (CarteDeLumiere) : une fumée fine et tiède, une maison sur
## trois (sinon le quartier serait noyé). Une maison froide n'a pas de feu : rien ne monte.
const FOYER: Dictionary = {"couleur": Color(0.66, 0.68, 0.66, 0.5), "nombre": 3, "duree": 5.5, "taille": 1.8}
const MAISONS_SUR_UNE_QUI_FUMENT: int = 3
## Les bâtiments de santé qui fument (les bains ; pas les puits ni les fontaines).
const VAPEURS: Array[String] = ["thermes", "bains"]
## Hauteur (unités du monde) que monte une volute.
const MONTEE: float = 22.0

var _ville: Ville
## Étape 2 : la carte de lumière (donnée par le dessin) ; null : pas de foyers.
var lumiere: CarteDeLumiere = null
## Les sources : { haut (monde), sorte, graine }.
var _sources: Array[Dictionary] = []
var _texture: Texture2D = Affichage.disque_flou(32)


func _init(ville: Ville) -> void:
	_ville = ville
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR


## Relit la carte (après une construction, un mois qui passe).
func rafraichir() -> void:
	_sources = sources_de(_ville, {} if lumiere == null else lumiere.etats)


## Les bâtiments qui fument, et d'où sort la fumée (le haut visible de leur dessin).
static func sources_de(ville: Ville, etats: Dictionary = {}) -> Array[Dictionary]:
	var liste: Array[Dictionary] = []
	var cases := ville.carte.cases
	var largeur := ville.carte.largeur
	for y in ville.carte.hauteur:
		for x in largeur:
			var c := cases[y * largeur + x]
			if c.batiment == Case.AUCUN_BATIMENT or c.est_a_l_arret() or c.en_feu or c.mois_d_inondation > 0:
				continue
			var sorte := DecorDeLaVille.categorie_de_la_case(c)
			if sorte == "habitation" and etats.get(Vector2i(x, y), "") == CarteDeLumiere.ALLUMEE 					and absi(hash(Vector2i(x, y))) % MAISONS_SUR_UNE_QUI_FUMENT == 0:
				sorte = "foyer"
			elif not SORTES.has(sorte) or (sorte == "sante" and not VAPEURS.has(c.batiment)):
				continue
			# Une maison se dessine avec l'image de son niveau (pas celle de la parcelle, plate).
			var nom := Affichage.dessin(c.maison.niveau if c.maison != null else c.batiment, x, y)
			var rect := Affichage.rect_debout(x, y, Affichage.echelle_de_la_case(c, Vector2i(x, y)))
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
		var sorte: Dictionary = FOYER if s["sorte"] == "foyer" else SORTES[s["sorte"]]
		var duree: float = sorte["duree"]
		var nombre: int = sorte["nombre"]
		var couleur: Color = sorte["couleur"]
		for k in nombre:
			# Chaque volute a sa phase : elles se suivent, et chaque bâtiment a son rythme.
			var t := fposmod(temps / duree + float(k) / nombre + float(s["graine"]), 1.0)
			var derive := sin(temps * 0.7 + float(s["graine"]) * 9.0 + k) * 3.0 * t
			var ou: Vector2 = s["haut"] + Vector2(derive, -MONTEE * t)
			var rayon := (2.5 + 8.0 * t) * float(sorte.get("taille", 1.0))
			var alpha := couleur.a * sin(PI * t)
			draw_texture_rect(_texture, Rect2(ou - Vector2(rayon, rayon), Vector2(rayon, rayon) * 2.0), false, Color(couleur, alpha))
