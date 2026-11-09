class_name Sons
extends Node
## Les sons du jeu (S14) : bruitages des actions. La musique d'ambiance synthétisée a été
## retirée à la demande de Max (2026-11-07) ; une vraie musique viendra avec G5.
## Les fichiers sont fabriqués par `outils/creer_sons.py` (synthèse, aucun droit
## à payer). Le joueur coupe ou remet le son depuis l'Aide ; ce choix est
## rangé à part de la partie (`user://son_coupe`).
##
## Ne décide rien du jeu : on lui dit quoi jouer.

const DOSSIER: String = "res://assets/sons/"
## G5 : bruitages générés avec Scenario (Mirelo SFX), choisis par Max ; 4 nouveaux pour les aléas.
const BRUITAGES: Array[String] = ["pose", "demolition", "evolution", "feu", "alerte", "clic", "victoire", "defaite",
		"eboulement", "contagion", "debordement", "feu_eteint"]
const CHEMIN_SON_COUPE: String = "user://son_coupe"
## Volume des bruitages, en décibels.
const VOLUME_BRUITAGES: float = -6.0
## Plusieurs voix : deux bruitages rapprochés ne se coupent pas.
const VOIX: int = 4

## Le seul lecteur de sons, pour que n'importe quel bouton puisse faire « clic ».
static var instance: Sons

var coupe: bool = false
## Volumes réglés dans les options (0 à 1), en plus du volume général.
var volume_effets: float = 1.0
var volume_ambiance: float = 0.7
var _flux: Dictionary = {}
var _voix: Array[AudioStreamPlayer] = []
var _prochaine_voix: int = 0
## Pas de musique pour l'instant (G5) : reste nul.
var _musique: AudioStreamPlayer = null
## Nuit 3 : l'ambiance de fond en boucle (bourdon, vent, souffles, clochettes), par synthèse
## (`outils/creer_sons.py --ambiance`). Réglée par le curseur « Ambiance » des options.
const VOLUME_AMBIANCE: float = -15.0
var _ambiance: AudioStreamPlayer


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

	var chemin_ambiance := DOSSIER + "ambiance.wav"
	# Sans écran (tests, contrôles en ligne de commande), pas d'ambiance : le moteur la garderait à la fermeture.
	if ResourceLoader.exists(chemin_ambiance) and DisplayServer.get_name() != "headless":
		var flux := load(chemin_ambiance) as AudioStreamWAV
		if flux != null:
			flux = flux.duplicate()
			flux.loop_mode = AudioStreamWAV.LOOP_FORWARD
			flux.loop_begin = 0
			flux.loop_end = int(flux.get_length() * flux.mix_rate)
			_ambiance = AudioStreamPlayer.new()
			_ambiance.stream = flux
			add_child(_ambiance)
			_regler_l_ambiance()


func _exit_tree() -> void:
	if instance == self:
		instance = null
	# L'ambiance joue encore quand le jeu se ferme : on l'arrête, sinon le moteur garde son flux.
	if _ambiance != null:
		_ambiance.stop()
		_ambiance.stream = null


## Joue un bruitage (s'il existe et si le son n'est pas coupé).
func jouer(nom: String) -> void:
	if coupe or not _flux.has(nom):
		return
	var lecteur := _voix[_prochaine_voix]
	_prochaine_voix = (_prochaine_voix + 1) % _voix.size()
	lecteur.stream = _flux[nom]
	lecteur.play()


## Les bruitages d'un mois qui vient de passer : la fin de partie couvre tout le reste ; sinon
## les dangers (alerte, feu, imprévus), puis les bonnes nouvelles (une maison qui monte).
## `detruites` : des bâtiments ont disparu (feu, éboulement ou révolte).
static func bruitages_du_mois(rapport: Dictionary, detruites: bool, montees: int, fin: String) -> Array[String]:
	var noms: Array[String] = []
	if fin != DonneesScenario.FIN_AUCUNE:
		noms.append("victoire" if fin == DonneesScenario.FIN_VICTOIRE else "defaite")
		return noms
	var imprevus: Dictionary = rapport["imprevus"]
	if rapport["famine"] or not rapport["emeute"].is_empty():
		noms.append("alerte")
	if not imprevus["nouveaux_feux"].is_empty():
		noms.append("feu")
	if not imprevus["feux_eteints"].is_empty():
		noms.append("feu_eteint")
	if not imprevus["effondrements"].is_empty():
		noms.append("eboulement")
	elif detruites:
		noms.append("demolition")
	if imprevus["crue"]:
		noms.append("debordement")
	if not imprevus["epidemie"].is_empty():
		noms.append("contagion")
	if montees > 0:
		noms.append("evolution")
	return noms


## Les volumes des options : bruitages et ambiance (l'ambiance sonore arrive en R3).
func regler_les_volumes(effets: float, ambiance: float) -> void:
	volume_effets = effets
	volume_ambiance = ambiance
	for lecteur in _voix:
		lecteur.volume_db = VOLUME_BRUITAGES + Reglages.en_decibels(effets)
	_regler_l_ambiance()


## L'ambiance joue en continu, sauf son coupé ou curseur à zéro.
func _regler_l_ambiance() -> void:
	if _ambiance == null:
		return
	_ambiance.volume_db = VOLUME_AMBIANCE + Reglages.en_decibels(volume_ambiance)
	var doit_jouer := not coupe and volume_ambiance > 0.001
	if doit_jouer and not _ambiance.playing:
		_ambiance.play()
	elif not doit_jouer and _ambiance.playing:
		_ambiance.stop()


## Pour les boutons : joue si un lecteur existe (pas dans les tests).
static func jouer_si_possible(nom: String) -> void:
	if instance != null:
		instance.jouer(nom)


## Coupe ou remet tout le son ; le choix est retenu pour les prochaines parties.
func basculer() -> void:
	coupe = not coupe
	_regler_l_ambiance()
	if coupe:
		var fichier := FileAccess.open(CHEMIN_SON_COUPE, FileAccess.WRITE)
		if fichier != null:
			fichier.store_string("1")
			fichier.close()
	else:
		if FileAccess.file_exists(CHEMIN_SON_COUPE):
			DirAccess.remove_absolute(CHEMIN_SON_COUPE)
