class_name AmesEnAttente
extends Node2D
## Session « jouable » (G8, les premières secondes) : au début d'une partie, la lande est vide et la nuit éteint tout.
## Une dizaine d'âmes attendent une maison au milieu de la carte : des lueurs turquoise qui tournent lentement, en
## grappe. Elles s'en vont quand la ville compte ses premiers habitants. Un décor : aucune règle, rien ne change dans
## la simulation.

## Combien d'âmes attendent.
const NOMBRE: int = 10
## Elles partent quand la ville atteint ce nombre d'habitants (le 3e premier pas, REGLES.md 21.7).
static var HABITANTS_POUR_PARTIR: int = _habitants_du_premier_pas()


## Les habitants du premier pas « habitants » (data/donnees_jalons.gd) : quand il est rempli, elles s'en vont.
static func _habitants_du_premier_pas() -> int:
	for jalon in DonneesJalons.JALONS:
		if jalon["genre"] == "habitants":
			return int(jalon["nombre"])
	return 30
## Le rayon de la grappe, en cases.
const RAYON_EN_CASES: float = 1.6

var _ville: Ville
var _centre := Vector2.ZERO
## Chaque âme : { angle, vitesse, rayon (0 à 1), phase }.
var _ames: Array[Dictionary] = []
## De 1 (là) à 0 (parties) : elles s'effacent doucement.
var _presence: float = 1.0


func _init(ville: Ville) -> void:
	_ville = ville
	material = Affichage.materiau_additif()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var hasard := RandomNumberGenerator.new()
	hasard.seed = 20261126
	for i in NOMBRE:
		_ames.append({"angle": hasard.randf() * TAU, "vitesse": hasard.randf_range(0.15, 0.35) * (1.0 if i % 2 == 0 else -1.0),
				"rayon": hasard.randf_range(0.25, 1.0), "phase": hasard.randf() * TAU})
	_centre = Affichage.centre_sol(_case_de_terre_au_milieu().x, _case_de_terre_au_milieu().y)
	_presence = 1.0 if ReglesMaisons.population(ville) < HABITANTS_POUR_PARTIR else 0.0
	visible = _presence > 0.0


## La case la plus proche du milieu de la carte (là où la vue se pose au départ) entourée de terre libre (un carré de
## 5 × 5) : les âmes attendent là où on peut commencer à bâtir. À défaut, la case libre la plus proche du milieu.
func _case_de_terre_au_milieu() -> Vector2i:
	var carte := _ville.carte
	var milieu := Vector2i(carte.largeur / 2, carte.hauteur / 2)
	var libre_au_plus_pres := Vector2i(-1, -1)
	for rayon in maxi(carte.largeur, carte.hauteur):
		for dy in range(-rayon, rayon + 1):
			for dx in range(-rayon, rayon + 1):
				if maxi(absi(dx), absi(dy)) != rayon:
					continue
				var p := milieu + Vector2i(dx, dy)
				if not _libre(p):
					continue
				if libre_au_plus_pres.x < 0:
					libre_au_plus_pres = p
				if _degagee(p):
					return p
	return libre_au_plus_pres if libre_au_plus_pres.x >= 0 else milieu


func _libre(p: Vector2i) -> bool:
	return ReglesCarte.est_dans_la_carte(_ville.carte, p.x, p.y) and ReglesVille._peut_poser(_ville, p.x, p.y).ok


## Toutes les cases à 2 cases ou moins sont libres.
func _degagee(p: Vector2i) -> bool:
	for dy in range(-2, 3):
		for dx in range(-2, 3):
			if not _libre(p + Vector2i(dx, dy)):
				return false
	return true


func _process(delta: float) -> void:
	if not visible:
		return
	var parties := ReglesMaisons.population(_ville) >= HABITANTS_POUR_PARTIR
	_presence = clampf(_presence + (-delta / 3.0 if parties else delta / 3.0), 0.0, 1.0)
	if _presence <= 0.0:
		visible = false
		return
	for ame in _ames:
		ame["angle"] = float(ame["angle"]) + float(ame["vitesse"]) * delta
	queue_redraw()


func _draw() -> void:
	var halo := Affichage.disque_flou(16)
	var t := Affichage.TAILLE_CASE
	var teinte := Color(0.3, 1.0, 0.9)
	for ame in _ames:
		var a := float(ame["angle"])
		var r := float(ame["rayon"]) * RAYON_EN_CASES * t * 0.5
		# Une ellipse aplatie comme le sol, et une ondulation : elles flottent.
		var p := _centre + Vector2(cos(a) * r, sin(a) * r * 0.5) \
				+ Vector2(0, -6.0 + sin(HorlogeDuDecor.secondes * 1.7 + float(ame["phase"])) * 2.0)
		var scintillement := 0.7 + 0.3 * sin(HorlogeDuDecor.secondes * 4.0 + float(ame["phase"]))
		draw_texture_rect(halo, Rect2(p - Vector2(7, 7), Vector2(14, 14)), false, Color(teinte, 0.55 * scintillement * _presence))
		draw_circle(p, 1.0, Color(teinte.lightened(0.6), 0.95 * _presence))
