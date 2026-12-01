class_name Reglages
extends RefCounted
## Les réglages du joueur (nuit 3, menu Options) : volumes, plein écran et cartes d'annonce (mission 2).
##
## Rangés à part, dans `user://reglages.cfg` (un `ConfigFile`), **jamais dans la sauvegarde de
## la partie** : effacer une partie ne touche pas aux réglages, et l'inverse. Rien ici n'est une
## règle du jeu.

const CHEMIN: String = "user://reglages.cfg"
const SECTION: String = "reglages"

const VOLUME_GENERAL_PAR_DEFAUT: float = 0.8
const VOLUME_EFFETS_PAR_DEFAUT: float = 1.0
const VOLUME_AMBIANCE_PAR_DEFAUT: float = 0.7
## Mission audio : la musique a son propre curseur.
const VOLUME_MUSIQUE_PAR_DEFAUT: float = 0.7
const PLEIN_ECRAN_PAR_DEFAUT: bool = false
## Mission 2 : les cartes d'annonce des temps forts du règne (décrets, paliers, Colosse). Sans elles, le
## journal seul les raconte, comme avant.
const ANNONCES_PAR_DEFAUT: bool = true
## Audit PC (2026-12-01) : la pause quand la fenêtre du jeu n'est plus au premier plan (Alt+Tab).
const PAUSE_HORS_FENETRE_PAR_DEFAUT: bool = true

## Volumes de 0 (muet) à 1 (plein).
var volume_general: float = VOLUME_GENERAL_PAR_DEFAUT
var volume_effets: float = VOLUME_EFFETS_PAR_DEFAUT
var volume_ambiance: float = VOLUME_AMBIANCE_PAR_DEFAUT
var volume_musique: float = VOLUME_MUSIQUE_PAR_DEFAUT
var plein_ecran: bool = PLEIN_ECRAN_PAR_DEFAUT
var annonces: bool = ANNONCES_PAR_DEFAUT
## Audit PC : « petite », « moyenne » ou « grande » (Affichage.ECHELLES_DE_L_INTERFACE).
var taille_interface: String = Affichage.TAILLE_D_INTERFACE_PAR_DEFAUT
var pause_hors_fenetre: bool = PAUSE_HORS_FENETRE_PAR_DEFAUT

## Les réglages du jeu en cours (lus au lancement).
static var actuels: Reglages


## Lit les réglages ; un fichier absent ou abîmé donne les valeurs par défaut.
static func lire(chemin: String = CHEMIN) -> Reglages:
	var r := Reglages.new()
	var fichier := ConfigFile.new()
	if fichier.load(chemin) != OK:
		return r
	r.volume_general = clampf(float(fichier.get_value(SECTION, "volume_general", VOLUME_GENERAL_PAR_DEFAUT)), 0.0, 1.0)
	r.volume_effets = clampf(float(fichier.get_value(SECTION, "volume_effets", VOLUME_EFFETS_PAR_DEFAUT)), 0.0, 1.0)
	r.volume_ambiance = clampf(float(fichier.get_value(SECTION, "volume_ambiance", VOLUME_AMBIANCE_PAR_DEFAUT)), 0.0, 1.0)
	r.volume_musique = clampf(float(fichier.get_value(SECTION, "volume_musique", VOLUME_MUSIQUE_PAR_DEFAUT)), 0.0, 1.0)
	r.plein_ecran = bool(fichier.get_value(SECTION, "plein_ecran", PLEIN_ECRAN_PAR_DEFAUT))
	r.annonces = bool(fichier.get_value(SECTION, "annonces", ANNONCES_PAR_DEFAUT))
	var taille := String(fichier.get_value(SECTION, "taille_interface", Affichage.TAILLE_D_INTERFACE_PAR_DEFAUT))
	r.taille_interface = taille if Affichage.ECHELLES_DE_L_INTERFACE.has(taille) else Affichage.TAILLE_D_INTERFACE_PAR_DEFAUT
	r.pause_hors_fenetre = bool(fichier.get_value(SECTION, "pause_hors_fenetre", PAUSE_HORS_FENETRE_PAR_DEFAUT))
	return r


func ecrire(chemin: String = CHEMIN) -> Error:
	var fichier := ConfigFile.new()
	fichier.set_value(SECTION, "volume_general", volume_general)
	fichier.set_value(SECTION, "volume_effets", volume_effets)
	fichier.set_value(SECTION, "volume_ambiance", volume_ambiance)
	fichier.set_value(SECTION, "volume_musique", volume_musique)
	fichier.set_value(SECTION, "plein_ecran", plein_ecran)
	fichier.set_value(SECTION, "annonces", annonces)
	fichier.set_value(SECTION, "taille_interface", taille_interface)
	fichier.set_value(SECTION, "pause_hors_fenetre", pause_hors_fenetre)
	return fichier.save(chemin)


## Remet les valeurs par défaut (bouton « Rétablir »).
func retablir() -> void:
	volume_general = VOLUME_GENERAL_PAR_DEFAUT
	volume_effets = VOLUME_EFFETS_PAR_DEFAUT
	volume_ambiance = VOLUME_AMBIANCE_PAR_DEFAUT
	volume_musique = VOLUME_MUSIQUE_PAR_DEFAUT
	plein_ecran = PLEIN_ECRAN_PAR_DEFAUT
	annonces = ANNONCES_PAR_DEFAUT
	taille_interface = Affichage.TAILLE_D_INTERFACE_PAR_DEFAUT
	pause_hors_fenetre = PAUSE_HORS_FENETRE_PAR_DEFAUT


## Un volume de 0 à 1 en décibels (0 → silence).
static func en_decibels(volume: float) -> float:
	return -80.0 if volume <= 0.001 else linear_to_db(volume)


## Applique les volumes (bus principal, bruitages, ambiance, musique) et le mode de la fenêtre.
func appliquer(fenetre: Window) -> void:
	AudioServer.set_bus_volume_db(0, en_decibels(volume_general))
	if Sons.instance != null:
		Sons.instance.regler_les_volumes(volume_effets, volume_ambiance, volume_musique)
	if fenetre != null and DisplayServer.get_name() != "headless":
		var voulu := Window.MODE_FULLSCREEN if plein_ecran else Window.MODE_WINDOWED
		if fenetre.mode != voulu and not (fenetre.mode == Window.MODE_MAXIMIZED and not plein_ecran):
			fenetre.mode = voulu
	if fenetre != null:
		appliquer_l_echelle(fenetre)


## La taille de l'interface choisie, d'après la hauteur actuelle de la fenêtre (refaite quand elle change).
func appliquer_l_echelle(fenetre: Window) -> void:
	var echelle := Affichage.echelle_pour(taille_interface, float(fenetre.size.y))
	if not is_equal_approx(fenetre.content_scale_factor, echelle):
		fenetre.content_scale_factor = echelle
