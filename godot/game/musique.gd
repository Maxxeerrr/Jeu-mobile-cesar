class_name Musique
extends Node
## La musique d'Asphodèle (mission audio, retouche après écoute de Max) : quatre **morceaux** composés
## avec Google Lyria 3.5 (Scenario), et deux **motifs** (le Roi, le Colosse) qui passent par-dessus.
## - écran titre : « titre » en boucle ;
## - dans la ville, la musique suit l'**humeur** de la ville :
##   « calme » tant que le premier palier n'est pas atteint, « vie » ensuite, « crise » pendant une
##   famine ou une révolte. La crise arrive tout de suite (fondu) ; les autres changements attendent
##   la fin du morceau en cours, pour ne pas couper une mélodie au milieu.
##
## Fichiers : `assets/sons/musique/`. Joue sur le bus « Musique ». Ne décide rien du jeu : on lui
## dit l'humeur, il ne lit pas la ville lui-même.

const DOSSIER: String = "res://assets/sons/musique/"
const THEME_TITRE: String = "titre"
const THEME_VILLE: String = "ville"
const HUMEUR_CALME: String = "calme"
const HUMEUR_VIE: String = "vie"
const HUMEUR_CRISE: String = "crise"

## Le morceau de chaque moment, et son volume relatif (dB) : les quatre morceaux n'ont pas la même
## sonie ; ces gains les ramènent au même niveau, sous les bruitages et l'ambiance (mesuré, voir
## `BILAN_AUDIO.md` §9).
const PISTES: Dictionary = {
	THEME_TITRE: "piste_titre",
	HUMEUR_CALME: "piste_calme",
	HUMEUR_VIE: "piste_ville",
	HUMEUR_CRISE: "piste_crise",
}
const GAINS_DB: Dictionary = {
	# Mesuré : titre −10,8, calme −11,5, ville −10,8, crise −11,6 LUFS ; cible −20 LUFS par morceau
	# (un peu plus présent que l'ancien lit à −23 : Max trouvait la musique trop effacée).
	# Retour de testeur du 2026-11-24 (« pas de musique en jeu, juste le vent ») : +3 dB pour chaque morceau.
	"piste_titre": -6.2,
	"piste_calme": -5.5,
	"piste_ville": -6.2,
	"piste_crise": -5.4,
}
const FONDU: float = 4.0
const SILENCE_DB: float = -60.0
## Pendant un motif, le morceau s'efface un peu.
const BAISSE_PENDANT_UN_MOTIF_DB: float = -7.0

var theme: String = ""
var humeur: String = HUMEUR_CALME
## Le morceau qui joue (nom du fichier sans extension).
var piste: String = ""
var _lecteurs: Array[AudioStreamPlayer] = []
var _actif: int = 0
var _motif: AudioStreamPlayer
var _flux: Dictionary = {}
## Un fondu en cours par lecteur : un nouveau fondu remplace l'ancien au lieu de se battre avec lui.
var _fondus: Dictionary = {}


func _ready() -> void:
	for i in 2:
		var lecteur := _lecteur()
		lecteur.volume_db = SILENCE_DB
		lecteur.finished.connect(_fin_du_morceau.bind(lecteur))
		_lecteurs.append(lecteur)
	_motif = _lecteur()
	_motif.finished.connect(_fin_du_motif)
	# Chargés dès le départ (≈ 3 Mo chacun) : changer d'humeur en pleine partie ne fait pas d'à-coup.
	for nom: String in PISTES.values():
		_charger(nom)
	for nom in ["motif_roi", "motif_colosse"]:
		_charger(nom)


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
	piste = ""
	for lecteur: AudioStreamPlayer in _lecteurs + [_motif]:
		if lecteur != null:
			lecteur.stop()
			lecteur.stream = null


## Un fichier de musique (gardé en mémoire après le premier chargement).
func _charger(nom: String) -> AudioStream:
	if _flux.has(nom):
		return _flux[nom]
	var flux: AudioStream = null
	for extension in [".mp3", ".wav"]:
		if ResourceLoader.exists(DOSSIER + nom + extension):
			flux = load(DOSSIER + nom + extension)
			break
	_flux[nom] = flux
	return flux


## L'humeur de la ville, d'après ce que la scène sait déjà. Fonction pure (testée).
static func humeur_de_la_ville(palier: int, crise: bool) -> String:
	if crise:
		return HUMEUR_CRISE
	return HUMEUR_VIE if palier > 0 else HUMEUR_CALME


## Le morceau qui va avec un thème et une humeur. Fonction pure (testée).
static func piste_pour(theme_: String, humeur_: String) -> String:
	if theme_ == THEME_TITRE:
		return PISTES[THEME_TITRE]
	return PISTES.get(humeur_, PISTES[HUMEUR_CALME])


## Passe au thème demandé (« titre » ou « ville ») : fondu enchaîné de 4 s.
func jouer_le_theme(nouveau: String) -> void:
	if nouveau == theme or (nouveau != THEME_TITRE and nouveau != THEME_VILLE):
		return
	theme = nouveau
	_enchainer(Musique.piste_pour(theme, humeur))


## L'humeur de la ville change : la crise arrive tout de suite, le reste à la fin du morceau.
func changer_l_humeur(nouvelle: String) -> void:
	if nouvelle == humeur:
		return
	humeur = nouvelle
	if theme == THEME_VILLE and nouvelle == HUMEUR_CRISE:
		_enchainer(Musique.piste_pour(theme, humeur))


## Fait monter un morceau pendant que l'autre s'éteint.
func _enchainer(nom: String) -> void:
	var flux := _charger(nom)
	if flux == null:
		return
	var ancien := _lecteurs[_actif]
	_actif = 1 - _actif
	var lecteur := _lecteurs[_actif]
	piste = nom
	lecteur.stream = flux
	lecteur.volume_db = SILENCE_DB
	lecteur.play()
	_fondre(lecteur, _volume_de(nom), FONDU)
	_fondre(ancien, SILENCE_DB, FONDU, true)


func _volume_de(nom: String) -> float:
	var gain: float = GAINS_DB.get(nom, 0.0)
	return gain + (BAISSE_PENDANT_UN_MOTIF_DB if _motif != null and _motif.playing else 0.0)


## Un morceau est fini : on rejoue celui de l'humeur du moment (le même, ou le nouveau).
func _fin_du_morceau(lecteur: AudioStreamPlayer) -> void:
	if theme == "" or lecteur != _lecteurs[_actif]:
		return
	var nom := Musique.piste_pour(theme, humeur)
	var flux := _charger(nom)
	if flux == null:
		return
	piste = nom
	lecteur.stream = flux
	lecteur.volume_db = _volume_de(nom)
	lecteur.play()


## Joue un motif (« roi » ou « colosse ») par-dessus, en baissant le morceau.
func jouer_un_motif(nom: String) -> void:
	var flux := _charger("motif_" + nom)
	if flux == null:
		return
	_motif.stream = flux
	_motif.volume_db = 0.0
	_motif.play()
	_fondre(_lecteurs[_actif], _volume_de(piste), 1.5)


func _fin_du_motif() -> void:
	_fondre(_lecteurs[_actif], _volume_de(piste), FONDU)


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
