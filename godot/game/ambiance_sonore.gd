class_name AmbianceSonore
extends Node
## L'ambiance du royaume (mission audio) : le vent de la lande toujours là, le fleuve plus bas, et de
## rares événements (craquement de pierre, grondement, souffle, écho de cloche, plainte du Colosse)
## tirés au hasard. Tout ne joue jamais en même temps : l'ambiance reste respirable.
##
## Fichiers : `assets/sons/ambiance/`, fabriqués par `outils/creer_audio.py`. Bus « Ambiance ».
## N'utilise pas le hasard de la partie.

const DOSSIER: String = "res://assets/sons/ambiance/"
## Les deux nappes qui bouclent, et leur volume relatif (dB).
## Retour de testeur du 2026-11-24 (« le souffle du vent en permanence n'est pas agréable », « pas de musique,
## juste le vent ») : mesuré, le vent seul est à −36 dB, la musique à −29 dB, mais ce souffle continu couvrait
## le piano. Le vent passe de 0 à −14 dB : on le devine sous la musique, le fleuve porte l'ambiance.
const NAPPES: Dictionary = {"vent": -14.0, "fleuve": -4.0}
const EVENEMENTS: Array[String] = ["craquement", "grondement", "souffle", "echo_cloche", "echo_colosse"]
## Écart entre deux événements (secondes).
const ECART_MIN: float = 20.0
const ECART_MAX: float = 50.0
## Petites variations pour qu'un même événement ne sonne pas deux fois pareil.
const HAUTEUR_MIN: float = 0.9
const HAUTEUR_MAX: float = 1.06
const VOLUME_VARIATION_DB: float = 4.0

var _nappes: Array[AudioStreamPlayer] = []
var _evenement: AudioStreamPlayer
var _flux_evenements: Dictionary = {}
var _dernier: String = ""
var _attente: float = 0.0
var _hasard := RandomNumberGenerator.new()


func _ready() -> void:
	_hasard.randomize()
	for nom: String in NAPPES:
		var chemin := DOSSIER + nom + ".wav"
		if not ResourceLoader.exists(chemin):
			continue
		var flux := (load(chemin) as AudioStreamWAV).duplicate() as AudioStreamWAV
		flux.loop_mode = AudioStreamWAV.LOOP_FORWARD
		flux.loop_begin = 0
		flux.loop_end = int(round(flux.get_length() * flux.mix_rate))
		var lecteur := AudioStreamPlayer.new()
		lecteur.bus = Sons.BUS_AMBIANCE
		lecteur.stream = flux
		lecteur.volume_db = NAPPES[nom]
		add_child(lecteur)
		_nappes.append(lecteur)
	for nom in EVENEMENTS:
		var chemin := DOSSIER + "evt_" + nom + ".wav"
		if ResourceLoader.exists(chemin):
			_flux_evenements[nom] = load(chemin)
	_evenement = AudioStreamPlayer.new()
	_evenement.bus = Sons.BUS_AMBIANCE
	add_child(_evenement)
	_attente = _hasard.randf_range(ECART_MIN * 0.5, ECART_MIN)


func _exit_tree() -> void:
	arreter()


## Arrête tout et lâche les flux (à la fermeture : sinon le moteur les garde).
func arreter() -> void:
	set_process(false)
	for lecteur: AudioStreamPlayer in _nappes + [_evenement]:
		if lecteur != null:
			lecteur.stop()
			lecteur.stream = null


## Démarre ou arrête toute l'ambiance (son coupé, curseur à zéro).
func activer(oui: bool) -> void:
	for lecteur in _nappes:
		if oui and not lecteur.playing:
			lecteur.play()
		elif not oui and lecteur.playing:
			lecteur.stop()
	if not oui:
		_evenement.stop()
	set_process(oui)


func _process(delta: float) -> void:
	if _evenement.playing or _flux_evenements.is_empty():
		return
	_attente -= delta
	if _attente > 0.0:
		return
	var noms: Array[String] = []
	for nom: String in _flux_evenements:
		if nom != _dernier:
			noms.append(nom)
	if noms.is_empty():
		noms.append(_dernier)
	_dernier = noms[_hasard.randi() % noms.size()]
	_evenement.stream = _flux_evenements[_dernier]
	_evenement.pitch_scale = _hasard.randf_range(HAUTEUR_MIN, HAUTEUR_MAX)
	_evenement.volume_db = -_hasard.randf_range(0.0, VOLUME_VARIATION_DB)
	_evenement.play()
	_attente = _hasard.randf_range(ECART_MIN, ECART_MAX)
