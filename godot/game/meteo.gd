class_name Meteo
extends Node2D
## G4 : la météo du royaume des morts, un décor rare (≈ 1 mois sur 4) : pluie de cendres pâles,
## brume épaisse qui roule, éclairs turquoise silencieux sur l'horizon, averse de petits cristaux.
## Elle est tirée de la date avec son propre hasard (jamais celui de la simulation) et n'apparaît
## jamais un mois où un imprévu est montré, pour ne pas les confondre.

const SORTES: Array[String] = ["cendres", "brume", "eclairs", "cristaux"]
## Part des mois qui ont une météo (en pour cent).
const CHANCE: int = 25

## La météo en cours ("" = aucune).
var sorte: String = ""
## La force de l'éclair en cours (0..1), que la scène passe à l'horizon.
var eclair: float = 0.0

var _cendres: CPUParticles2D
var _cristaux: CPUParticles2D
var _prochain_eclair: float = 0.0
var _hasard := RandomNumberGenerator.new()


## La météo d'un mois : toujours la même pour une date donnée.
static func meteo_du_mois(an: int, mois: int, imprevu_montre: bool) -> String:
	if imprevu_montre:
		return ""
	var h := absi(hash(Vector3i(an, mois, 4242)))
	if h % 100 >= CHANCE:
		return ""
	return SORTES[(h >> 8) % SORTES.size()]


## Un imprévu se voit-il sur la carte ? Des cases montrées ce mois-ci, un bâtiment en feu, ou un
## jardin encore inondé : la météo ne doit pas s'y mêler (on les confondrait).
static func imprevu_visible(ville: Ville, cases_montrees: Array[Vector2i]) -> bool:
	if not cases_montrees.is_empty():
		return true
	for c in ville.carte.cases:
		if c.en_feu or c.mois_d_inondation > 0:
			return true
	return false


func _init(monde: Vector2) -> void:
	_hasard.seed = 20261107
	_cendres = _pluie(monde, 420, Color(0.86, 0.86, 0.88), Color(0.62, 0.62, 0.66), 9.0, false, 0.35, 0.6)
	_cristaux = _pluie(monde, 320, Color(0.8, 1.0, 0.97), Color(0.35, 0.95, 0.88), 18.0, true, 0.25, 0.45)
	add_child(_cendres)
	add_child(_cristaux)


## Une pluie qui tombe en biais sur toute la carte.
func _pluie(monde: Vector2, nombre: int, clair: Color, sombre: Color, vitesse: float, brillante: bool, taille_min: float, taille_max: float) -> CPUParticles2D:
	var e := CPUParticles2D.new()
	# Les particules suivent la carte quand on la fait glisser ou qu'on zoome.
	e.local_coords = true
	e.position = monde / 2.0 - Vector2(0, monde.y * 0.1)
	e.emitting = false
	e.amount = nombre
	e.lifetime = 6.0
	e.preprocess = 6.0
	e.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	e.emission_rect_extents = Vector2(monde.x * 0.55, monde.y * 0.45)
	e.direction = Vector2(0.35, 1.0)
	e.spread = 8.0
	e.gravity = Vector2(0, vitesse * 0.3)
	e.initial_velocity_min = vitesse * 0.8
	e.initial_velocity_max = vitesse * 1.2
	e.scale_amount_min = taille_min
	e.scale_amount_max = taille_max
	e.texture = Affichage.disque_flou(16)
	e.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var rampe := Gradient.new()
	rampe.set_color(0, Color(clair, 0.0))
	rampe.set_color(1, Color(sombre, 0.0))
	rampe.add_point(0.2, Color(clair, 0.9))
	rampe.add_point(0.8, Color(sombre, 0.6))
	e.color_ramp = rampe
	if brillante:
		e.material = Affichage.materiau_additif()
	return e


func particules_actives() -> bool:
	return _cendres.emitting or _cristaux.emitting


## Change la météo (au début d'un mois). La brume épaisse est appliquée par la carte, qui lit `sorte`.
func changer(nouvelle: String) -> void:
	sorte = nouvelle
	_cendres.emitting = sorte == "cendres"
	_cristaux.emitting = sorte == "cristaux"
	_prochain_eclair = _hasard.randf_range(0.5, 2.0)
	set_process(sorte == "eclairs" or eclair > 0.0)


## Les éclairs : de brefs flashs de l'horizon, à intervalles irréguliers (souvent par deux).
func _process(delta: float) -> void:
	eclair = maxf(0.0, eclair - delta * 4.0)
	if sorte != "eclairs":
		if eclair <= 0.0:
			set_process(false)
		return
	_prochain_eclair -= delta
	if _prochain_eclair <= 0.0:
		eclair = 1.0
		_prochain_eclair = 0.15 if _hasard.randf() < 0.35 else _hasard.randf_range(3.0, 8.0)
