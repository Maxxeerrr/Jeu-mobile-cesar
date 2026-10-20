class_name Sons
extends Node
## Les sons du jeu (S14) : bruitages des actions et musique d'ambiance.
## Les fichiers sont fabriqués par `outils/creer_sons.py` (synthèse, aucun droit
## à payer). Le joueur coupe ou remet le son depuis l'Aide ; ce choix est
## rangé à part de la partie (`user://son_coupe`).
##
## Ne décide rien du jeu : on lui dit quoi jouer.

const DOSSIER: String = "res://assets/sons/"
const BRUITAGES: Array[String] = ["pose", "demolition", "evolution", "feu", "alerte", "clic", "victoire", "defaite"]
const CHEMIN_SON_COUPE: String = "user://son_coupe"
## Volumes en décibels : la musique reste discrète derrière les bruitages.
const VOLUME_MUSIQUE: float = -16.0
const VOLUME_BRUITAGES: float = -6.0
## Plusieurs voix : deux bruitages rapprochés ne se coupent pas.
const VOIX: int = 4

## Le seul lecteur de sons, pour que n'importe quel bouton puisse faire « clic ».
static var instance: Sons

var coupe: bool = false
var _flux: Dictionary = {}
var _voix: Array[AudioStreamPlayer] = []
var _prochaine_voix: int = 0
var _musique: AudioStreamPlayer


func _ready() -> void:
	instance = self
	coupe = FileAccess.file_exists(CHEMIN_SON_COUPE)

	for nom in BRUITAGES:
		var chemin := DOSSIER + nom + ".wav"
		if ResourceLoader.exists(chemin):
			_flux[nom] = load(chemin)

	for i in VOIX:
		var lecteur := AudioStreamPlayer.new()
		lecteur.volume_db = VOLUME_BRUITAGES
		add_child(lecteur)
		_voix.append(lecteur)

	_musique = AudioStreamPlayer.new()
	_musique.volume_db = VOLUME_MUSIQUE
	if ResourceLoader.exists(DOSSIER + "musique.wav"):
		_musique.stream = load(DOSSIER + "musique.wav")
	# La musique tourne en boucle.
	_musique.finished.connect(func() -> void:
		if not coupe:
			_musique.play()
	)
	add_child(_musique)
	if not coupe:
		_musique.play()


func _exit_tree() -> void:
	if instance == self:
		instance = null


## Joue un bruitage (s'il existe et si le son n'est pas coupé).
func jouer(nom: String) -> void:
	if coupe or not _flux.has(nom):
		return
	var lecteur := _voix[_prochaine_voix]
	_prochaine_voix = (_prochaine_voix + 1) % _voix.size()
	lecteur.stream = _flux[nom]
	lecteur.play()


## Pour les boutons : joue si un lecteur existe (pas dans les tests).
static func jouer_si_possible(nom: String) -> void:
	if instance != null:
		instance.jouer(nom)


## Coupe ou remet tout le son ; le choix est retenu pour les prochaines parties.
func basculer() -> void:
	coupe = not coupe
	if coupe:
		_musique.stop()
		var fichier := FileAccess.open(CHEMIN_SON_COUPE, FileAccess.WRITE)
		if fichier != null:
			fichier.store_string("1")
			fichier.close()
	else:
		if FileAccess.file_exists(CHEMIN_SON_COUPE):
			DirAccess.remove_absolute(CHEMIN_SON_COUPE)
		_musique.play()
