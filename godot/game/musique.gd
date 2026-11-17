class_name Musique
extends Node
## La musique d'Asphodèle (mission audio, `AUDIO_AUDIT.md` §3) : un **lit** qui boucle sans couture,
## et des **phrases** (piano, cordes, cloches, chœur) tirées au hasard avec de longs silences. On
## n'entend jamais deux fois la même suite. Deux **motifs** : le Roi (décret annoncé, écran titre)
## et le Colosse (étage bâti).
##
## Fichiers : `assets/sons/musique/`, fabriqués par `outils/creer_audio.py`. Joue sur le bus
## « Musique ». Ne décide rien du jeu, et n'utilise pas le hasard de la partie.

const DOSSIER: String = "res://assets/sons/musique/"
const THEME_TITRE: String = "titre"
const THEME_VILLE: String = "ville"

## Les phrases que chaque thème peut tirer.
const PHRASES: Dictionary = {
	THEME_TITRE: ["choeur_1", "choeur_2", "cloche_1", "cordes_2", "piano_4"],
	THEME_VILLE: ["piano_1", "piano_2", "piano_3", "piano_4", "cordes_1", "cordes_2",
			"cloche_1", "cloche_2", "clochettes", "choeur_1", "choeur_2"],
}
## Silence entre la fin d'une phrase et la suivante (secondes) : de quoi respirer.
const SILENCE_MIN: float = 10.0
const SILENCE_MAX: float = 32.0
## Une phrase ne revient pas tant que les N dernières n'ont pas été jouées.
const MEMOIRE: int = 3
const FONDU: float = 4.0
const SILENCE_DB: float = -60.0
## Pendant un motif, le lit et les phrases s'effacent un peu.
const BAISSE_PENDANT_UN_MOTIF_DB: float = -7.0
## Délai avant le motif du Roi sur l'écran titre.
const ATTENTE_DU_MOTIF_TITRE: float = 2.5

var theme: String = ""
var _lits: Array[AudioStreamPlayer] = []
var _lit_actif: int = 0
var _phrase: AudioStreamPlayer
var _motif: AudioStreamPlayer
var _flux: Dictionary = {}
var _recentes: Array[String] = []
var _attente: float = 0.0
var _hasard := RandomNumberGenerator.new()
## Un fondu en cours par lecteur : un nouveau fondu remplace l'ancien au lieu de se battre avec lui.
var _fondus: Dictionary = {}
var _motif_du_titre_joue: bool = false


func _ready() -> void:
	_hasard.randomize()
	for i in 2:
		var lit := _lecteur()
		lit.volume_db = SILENCE_DB
		_lits.append(lit)
	_phrase = _lecteur()
	_motif = _lecteur()
	_motif.finished.connect(_fin_du_motif)


func _lecteur() -> AudioStreamPlayer:
	var lecteur := AudioStreamPlayer.new()
	lecteur.bus = Sons.BUS_MUSIQUE
	add_child(lecteur)
	return lecteur


func _exit_tree() -> void:
	arreter()


## Arrête tout et lâche les flux (à la fermeture : sinon le moteur les garde).
func arreter() -> void:
	theme = ""
	for lecteur: AudioStreamPlayer in _lits + [_phrase, _motif]:
		if lecteur != null:
			lecteur.stop()
			lecteur.stream = null


## Un fichier de musique (gardé en mémoire après le premier chargement).
func _charger(nom: String, boucle: bool = false) -> AudioStream:
	if _flux.has(nom):
		return _flux[nom]
	var chemin := DOSSIER + nom + ".wav"
	if not ResourceLoader.exists(chemin):
		return null
	var flux := load(chemin) as AudioStreamWAV
	if flux != null and boucle:
		flux = flux.duplicate()
		flux.loop_mode = AudioStreamWAV.LOOP_FORWARD
		flux.loop_begin = 0
		flux.loop_end = int(round(flux.get_length() * flux.mix_rate))
	_flux[nom] = flux
	return flux


## Passe au thème demandé : le nouveau lit monte pendant que l'ancien s'éteint.
func jouer_le_theme(nouveau: String) -> void:
	if nouveau == theme or not PHRASES.has(nouveau):
		return
	theme = nouveau
	var flux := _charger("lit_" + nouveau, true)
	if flux == null:
		return
	var ancien := _lits[_lit_actif]
	_lit_actif = 1 - _lit_actif
	var lit := _lits[_lit_actif]
	lit.stream = flux
	lit.volume_db = SILENCE_DB
	lit.play()
	_fondre(lit, 0.0, FONDU)
	_fondre(ancien, SILENCE_DB, FONDU, true)
	_fondre(_phrase, SILENCE_DB, FONDU, true)
	_recentes.clear()
	_motif_du_titre_joue = false
	if nouveau == THEME_TITRE:
		_attente = ATTENTE_DU_MOTIF_TITRE
	else:
		_attente = _hasard.randf_range(SILENCE_MIN * 0.5, SILENCE_MIN)


## Joue un motif (« roi » ou « colosse ») par-dessus, en baissant le reste.
func jouer_un_motif(nom: String) -> void:
	var flux := _charger("motif_" + nom)
	if flux == null:
		return
	_motif.stream = flux
	_motif.volume_db = 0.0
	_motif.play()
	_fondre(_lits[_lit_actif], BAISSE_PENDANT_UN_MOTIF_DB, 1.5)
	_fondre(_phrase, SILENCE_DB, 1.5, true)
	_attente = maxf(_attente, flux.get_length() + SILENCE_MIN * 0.5)


func _fin_du_motif() -> void:
	_fondre(_lits[_lit_actif], 0.0, FONDU)


func _process(delta: float) -> void:
	if theme == "" or _phrase.playing or _motif.playing:
		return
	_attente -= delta
	if _attente > 0.0:
		return
	if theme == THEME_TITRE and _recentes.is_empty() and not _motif_du_titre_joue:
		_motif_du_titre_joue = true
		jouer_un_motif("roi")
		return
	var nom := Musique.choisir_la_suivante(PHRASES[theme], _recentes, _hasard.randi())
	var flux := _charger("phrase_" + nom)
	_recentes.append(nom)
	while _recentes.size() > MEMOIRE:
		_recentes.pop_front()
	if flux != null:
		var fondu: Tween = _fondus.get(_phrase)
		if fondu != null and fondu.is_valid():
			fondu.kill()
		_phrase.stream = flux
		_phrase.volume_db = _hasard.randf_range(-3.0, 0.0)
		_phrase.play()
		_attente = flux.get_length() + _hasard.randf_range(SILENCE_MIN, SILENCE_MAX)
	else:
		_attente = SILENCE_MIN


## Choisit la phrase suivante parmi celles qui n'ont pas été jouées récemment.
## Fonction pure (testée) : `tirage` est un entier au hasard.
static func choisir_la_suivante(liste: Array, recentes: Array[String], tirage: int) -> String:
	var possibles: Array[String] = []
	for nom: String in liste:
		if not recentes.has(nom):
			possibles.append(nom)
	if possibles.is_empty():
		for nom: String in liste:
			possibles.append(nom)
	return possibles[absi(tirage) % possibles.size()]


func _fondre(lecteur: AudioStreamPlayer, cible_db: float, duree: float, arreter_a_la_fin: bool = false) -> void:
	if not lecteur.playing:
		return
	var ancien: Tween = _fondus.get(lecteur)
	if ancien != null and ancien.is_valid():
		ancien.kill()
	var fondu := create_tween()
	_fondus[lecteur] = fondu
	fondu.tween_property(lecteur, "volume_db", cible_db, duree).set_trans(Tween.TRANS_SINE)
	if arreter_a_la_fin:
		fondu.tween_callback(lecteur.stop)
