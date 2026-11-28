class_name Sons
extends Node
## Le son du jeu, en un seul endroit (S14, G5, nuit 3, mission audio) :
## - les **bruitages** des actions et des événements (plusieurs voix, bus « Effets ») ;
## - la **musique** (`Musique` : lit qui boucle + phrases au hasard + motifs, bus « Musique ») ;
## - l'**ambiance** (`AmbianceSonore` : vent, fleuve, événements rares, bus « Ambiance »).
## Les 12 bruitages de G5 ont été générés avec Scenario (Mirelo SFX) et choisis par Max ; les
## autres sons sont fabriqués par `outils/creer_audio.py` (synthèse, aucun droit à payer).
## Le joueur coupe ou remet le son depuis l'Aide (`user://son_coupe`, à part de la partie) et
## règle chaque famille dans les Options.
##
## Ne décide rien du jeu : on lui dit quoi jouer.

const DOSSIER: String = "res://assets/sons/"
## G5 : bruitages générés avec Scenario (Mirelo SFX), choisis par Max ; puis ceux de la mission audio.
const BRUITAGES: Array[String] = ["pose", "demolition", "evolution", "feu", "alerte", "clic", "victoire", "defaite",
		"eboulement", "contagion", "debordement", "feu_eteint",
		"selection", "selection_service", "fenetre_ouvre", "fenetre_ferme", "curseur", "nouvel_an",
		"decret_tenu", "decret_rate", "sacrifice", "controle", "palier", "repos", "reveil"]
## Les bruitages qui varient un peu de hauteur à chaque fois (ceux qu'on entend souvent).
const VARIES: Array[String] = ["pose", "demolition", "clic", "selection", "selection_service",
		"fenetre_ouvre", "fenetre_ferme", "evolution"]
const VARIATION_DE_HAUTEUR: float = 0.07
## Un même bruitage n'est pas rejoué avant cet écart (secondes) : pas de mitraillette.
const ECART_MINIMUM: float = 0.08
## 2026-11-21, retour du testeur (« bruitages agaçants à la longue ») : ceux qu'on entend sans arrêt
## attendent plus longtemps avant de rejouer (secondes)…
const ECARTS_PARTICULIERS: Dictionary = {
	"evolution": 30.0,
	"pose": 0.25,
	"selection": 0.4,
	"selection_service": 0.4,
	"fenetre_ouvre": 0.3,
	"fenetre_ferme": 0.3,
}
## … et les plus fréquents sonnent plus bas (décibels, en plus de VOLUME_BRUITAGES).
const VOLUMES_PARTICULIERS: Dictionary = {
	"clic": -5.0,
	"curseur": -5.0,
	"selection": -3.0,
	"selection_service": -3.0,
	# Session « jouable » (28/11) : −2 → −5 dB. Mesuré : le son le plus fréquent (chaque construction) restait ~25 dB
	# au-dessus du clic.
	"pose": -5.0,
	"evolution": -3.0,
}
## Les bruitages d'un même mois s'enchaînent avec ce décalage, et pas plus de N à la fois.
const DECALAGE_DU_MOIS: float = 0.35
const BRUITAGES_PAR_MOIS: int = 3
const CHEMIN_SON_COUPE: String = "user://son_coupe"
## Volume des bruitages, en décibels (avant le curseur « Effets »).
const VOLUME_BRUITAGES: float = -9.0
## Plusieurs voix : deux bruitages rapprochés ne se coupent pas.
const VOIX: int = 6

const BUS_MUSIQUE: StringName = &"Musique"
const BUS_AMBIANCE: StringName = &"Ambiance"
const BUS_EFFETS: StringName = &"Effets"
## Le bus maître ne sature pas : un limiteur rattrape les crêtes quand tout sonne en même temps.
const PLAFOND_DU_LIMITEUR_DB: float = -1.0

## Le seul lecteur de sons, pour que n'importe quel bouton puisse faire « clic ».
static var instance: Sons

var coupe: bool = false
## Volumes réglés dans les options (0 à 1), en plus du volume général.
var volume_effets: float = 1.0
var volume_ambiance: float = 0.7
var volume_musique: float = 0.6
var _flux: Dictionary = {}
var _voix: Array[AudioStreamPlayer] = []
var _prochaine_voix: int = 0
var _dernier_depart: Dictionary = {}
var _hasard := RandomNumberGenerator.new()
## Musique et ambiance : seulement avec un écran (sans écran, tests et outils en ligne de
## commande, le moteur garderait les flux à la fermeture).
var _musique: Musique = null
var _ambiance: AmbianceSonore = null


func _ready() -> void:
	instance = self
	_hasard.randomize()
	coupe = FileAccess.file_exists(CHEMIN_SON_COUPE)
	Sons.preparer_les_bus()

	for nom in BRUITAGES:
		var chemin := DOSSIER + nom + ".wav"
		if ResourceLoader.exists(chemin):
			_flux[nom] = load(chemin)

	for i in VOIX:
		var lecteur := AudioStreamPlayer.new()
		lecteur.bus = BUS_EFFETS
		lecteur.volume_db = VOLUME_BRUITAGES
		add_child(lecteur)
		_voix.append(lecteur)

	if DisplayServer.get_name() != "headless":
		_musique = Musique.new()
		add_child(_musique)
		_ambiance = AmbianceSonore.new()
		add_child(_ambiance)
	_appliquer()


func _exit_tree() -> void:
	if instance == self:
		instance = null


## Avant de quitter : les sons longs s'arrêtent une image plus tôt, sinon le moteur garde leurs
## flux en mémoire à la fermeture (« leaked instances »). Les bruitages courts finissent seuls.
func tout_arreter() -> void:
	if _musique != null:
		_musique.arreter()
	if _ambiance != null:
		_ambiance.arreter()


func _notification(quoi: int) -> void:
	if quoi == NOTIFICATION_WM_CLOSE_REQUEST:
		tout_arreter()


## Crée les bus Musique, Ambiance et Effets (sous Master) s'ils n'existent pas, et le limiteur.
static func preparer_les_bus() -> void:
	for nom in [BUS_MUSIQUE, BUS_AMBIANCE, BUS_EFFETS]:
		if AudioServer.get_bus_index(nom) == -1:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, nom)
			AudioServer.set_bus_send(i, &"Master")
	var maitre := AudioServer.get_bus_index(&"Master")
	for e in AudioServer.get_bus_effect_count(maitre):
		if AudioServer.get_bus_effect(maitre, e) is AudioEffectHardLimiter:
			return
	var limiteur := AudioEffectHardLimiter.new()
	limiteur.ceiling_db = PLAFOND_DU_LIMITEUR_DB
	AudioServer.add_bus_effect(maitre, limiteur)


## Joue un bruitage (s'il existe, si le son n'est pas coupé et s'il n'a pas sonné à l'instant).
## `hauteur` : 1 = normal (le curseur de volume monte un peu avec la valeur).
func jouer(nom: String, hauteur: float = 1.0) -> void:
	if coupe or not _flux.has(nom):
		return
	var maintenant := Time.get_ticks_msec() / 1000.0
	if maintenant - float(_dernier_depart.get(nom, -1000.0)) < float(ECARTS_PARTICULIERS.get(nom, ECART_MINIMUM)):
		return
	_dernier_depart[nom] = maintenant
	var lecteur := _voix[_prochaine_voix]
	_prochaine_voix = (_prochaine_voix + 1) % _voix.size()
	lecteur.stream = _flux[nom]
	lecteur.volume_db = VOLUME_BRUITAGES + float(VOLUMES_PARTICULIERS.get(nom, 0.0))
	var variation := _hasard.randf_range(-VARIATION_DE_HAUTEUR, VARIATION_DE_HAUTEUR) if VARIES.has(nom) else 0.0
	lecteur.pitch_scale = hauteur * (1.0 + variation)
	lecteur.play()


## Les bruitages d'un mois, l'un après l'autre (décalés), les plus importants d'abord.
func jouer_en_suite(noms: Array[String]) -> void:
	for i in mini(noms.size(), BRUITAGES_PAR_MOIS):
		if i == 0:
			jouer(noms[i])
		elif is_inside_tree():
			get_tree().create_timer(DECALAGE_DU_MOIS * i).timeout.connect(jouer.bind(noms[i]))


## Les bruitages d'un mois qui vient de passer, du plus important au moins important : la fin de
## partie couvre tout le reste ; puis les dangers (alerte, feu, imprévus), le jugement du décret,
## la nouvelle année, les nouvelles du Roi (palier, contrôle, sacrifice), une maison qui monte.
## `detruites` : des bâtiments ont disparu (feu, éboulement ou révolte).
static func bruitages_du_mois(rapport: Dictionary, detruites: bool, montees: int, fin: String, nouvel_an: bool = false) -> Array[String]:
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
	# La cloche de l'an passe avant les nouvelles du Roi : elle ouvre l'année.
	if nouvel_an:
		noms.append("nouvel_an")
	var jugement: Dictionary = rapport.get("decret", {})
	if not jugement.is_empty():
		noms.append("decret_tenu" if jugement.get("respecte", false) else "decret_rate")
	if int(rapport.get("palier_atteint", 0)) > 0:
		noms.append("palier")
	if rapport.get("controle", false):
		noms.append("controle")
	if int(rapport.get("tribut", 0)) > 0:
		noms.append("sacrifice")
	if montees > 0:
		noms.append("evolution")
	return noms


## Dans combien de secondes `jouer_en_suite(noms)` fera entendre ce bruitage ; -1 s'il n'est pas joué
## (absent, ou au-delà des BRUITAGES_PAR_MOIS). Mission 2 : le sceau du Roi tombe sur la carte d'annonce
## au moment où sonne le jugement.
static func retard_du_bruitage(noms: Array[String], nom: String) -> float:
	var rang := noms.find(nom)
	if rang < 0 or rang >= BRUITAGES_PAR_MOIS:
		return -1.0
	return DECALAGE_DU_MOIS * rang


## Le motif musical d'un mois : le Roi quand il annonce le décret de l'année.
static func motif_du_mois(rapport: Dictionary) -> String:
	if String(rapport.get("decret_annonce", DonneesDecrets.AUCUN)) != DonneesDecrets.AUCUN:
		return "roi"
	return ""


## Change de thème musical (« titre » ou « ville »).
func jouer_le_theme(theme: String) -> void:
	if _musique != null:
		_musique.jouer_le_theme(theme)


## L'humeur de la ville pour la musique (« calme », « vie », « crise », voir `Musique`).
func regler_l_humeur(humeur: String) -> void:
	if _musique != null:
		_musique.changer_l_humeur(humeur)


## Joue un motif musical (« roi » ou « colosse »), sauf son coupé ; `delai` en secondes (le Roi
## laisse sonner la cloche de l'an avant de parler).
func jouer_un_motif(nom: String, delai: float = 0.0) -> void:
	if _musique == null or coupe or nom == "":
		return
	if delai > 0.0 and is_inside_tree():
		get_tree().create_timer(delai).timeout.connect(_musique.jouer_un_motif.bind(nom))
	else:
		_musique.jouer_un_motif(nom)


## Les volumes des options : bruitages, ambiance et musique (chacun règle son bus).
func regler_les_volumes(effets: float, ambiance: float, musique: float = -1.0) -> void:
	volume_effets = effets
	volume_ambiance = ambiance
	if musique >= 0.0:
		volume_musique = musique
	_appliquer()


func _appliquer() -> void:
	for famille in [[BUS_EFFETS, volume_effets], [BUS_AMBIANCE, volume_ambiance], [BUS_MUSIQUE, volume_musique]]:
		var i := AudioServer.get_bus_index(famille[0])
		if i == -1:
			continue
		AudioServer.set_bus_volume_db(i, Reglages.en_decibels(famille[1]))
		AudioServer.set_bus_mute(i, coupe or float(famille[1]) <= 0.001)
	if _ambiance != null:
		_ambiance.activer(not coupe and volume_ambiance > 0.001)


## Pour les boutons : joue si un lecteur existe (pas dans les tests).
static func jouer_si_possible(nom: String, hauteur: float = 1.0) -> void:
	if instance != null:
		instance.jouer(nom, hauteur)


## Coupe ou remet tout le son ; le choix est retenu pour les prochaines parties.
func basculer() -> void:
	coupe = not coupe
	_appliquer()
	if coupe:
		var fichier := FileAccess.open(CHEMIN_SON_COUPE, FileAccess.WRITE)
		if fichier != null:
			fichier.store_string("1")
			fichier.close()
	else:
		if FileAccess.file_exists(CHEMIN_SON_COUPE):
			DirAccess.remove_absolute(CHEMIN_SON_COUPE)
