class_name Raccourcis
extends RefCounted
## Les raccourcis clavier du jeu, sous forme d'« actions nommées » de Godot.
##
## Ils sont déclarés ici, dans le code, plutôt que dans les réglages du projet :
## tout se lit d'un coup d'œil, et les tests peuvent les vérifier.
##
## Les touches de déplacement sont des touches **physiques** : la touche
## « W » d'un clavier QWERTY est à la même place que « Z » sur un AZERTY. Ainsi
## ZQSD (AZERTY) et WASD (QWERTY) marchent tous les deux, sans réglage.

const GAUCHE: StringName = &"camera_gauche"
const DROITE: StringName = &"camera_droite"
const HAUT: StringName = &"camera_haut"
const BAS: StringName = &"camera_bas"
const ZOOM_PLUS: StringName = &"zoom_plus"
const ZOOM_MOINS: StringName = &"zoom_moins"
const PAUSE: StringName = &"pause"
const VITESSE_1: StringName = &"vitesse_1"
const VITESSE_2: StringName = &"vitesse_2"
const ANNULER: StringName = &"annuler"
const PLEIN_ECRAN: StringName = &"plein_ecran"
const RETOUR: StringName = &"retour"
## Nuit 5 : la fenêtre des finances (touche marquée « F »).
const FINANCES: StringName = &"finances"
## Audit PC (2026-12-01) : sur téléphone, tout passait par le doigt ; sur PC, chaque fenêtre et chaque catégorie de
## construction a sa touche (lettres choisies loin de Z Q S D / W A S D, qui déplacent la carte).
const JOURNAL: StringName = &"journal"
const OBJECTIFS: StringName = &"objectifs"
const AIDE: StringName = &"aide"
const DEMOLIR: StringName = &"demolir"
## Nouvelles terres : la fenêtre des terres du Roi.
const TERRES: StringName = &"terres"
## Une touche par catégorie du menu de construction (DonneesBatiments.CATEGORIES).
const TOUCHES_DES_CATEGORIES: Dictionary = {"base": KEY_B, "vivres": KEY_N, "sante": KEY_H, "culture": KEY_C, "securite": KEY_G}
## Ce qui est écrit sur ces touches (pour l'aide et les bulles).
const NOM_DES_TOUCHES: Dictionary = {"base": "B", "vivres": "N", "sante": "H", "culture": "C", "securite": "G", "demolir": "X"}


## L'action d'une catégorie de construction.
static func categorie(nom: String) -> StringName:
	return StringName("categorie_" + nom)


## Déclare toutes les actions (sans effet si c'est déjà fait).
static func installer() -> void:
	# Espace met le temps en pause : elle ne doit jamais « valider » un bouton qui a le focus
	# (« Nouvelle partie » sur l'écran de fin effacerait la partie). Entrée suffit.
	for evenement in InputMap.action_get_events("ui_accept"):
		if evenement is InputEventKey and ((evenement as InputEventKey).keycode == KEY_SPACE \
				or (evenement as InputEventKey).physical_keycode == KEY_SPACE):
			InputMap.action_erase_event("ui_accept", evenement)
	_action(GAUCHE, [_physique(KEY_LEFT), _physique(KEY_A)])
	_action(DROITE, [_physique(KEY_RIGHT), _physique(KEY_D)])
	_action(HAUT, [_physique(KEY_UP), _physique(KEY_W)])
	_action(BAS, [_physique(KEY_DOWN), _physique(KEY_S)])
	# + et - : la touche qui porte ce signe, quelle que soit sa place.
	_action(ZOOM_PLUS, [_touche(KEY_PLUS), _touche(KEY_EQUAL), _touche(KEY_KP_ADD)])
	_action(ZOOM_MOINS, [_touche(KEY_MINUS), _touche(KEY_KP_SUBTRACT)])
	_action(PAUSE, [_physique(KEY_SPACE)])
	# La rangée des chiffres (sans Maj sur un AZERTY) ou le pavé numérique.
	_action(VITESSE_1, [_physique(KEY_1), _touche(KEY_KP_1)])
	_action(VITESSE_2, [_physique(KEY_2), _touche(KEY_KP_2)])
	_action(ANNULER, [_physique(KEY_ESCAPE)])
	_action(PLEIN_ECRAN, [_physique(KEY_F11)])
	_action(FINANCES, [_touche(KEY_F)])
	_action(JOURNAL, [_touche(KEY_J)])
	_action(OBJECTIFS, [_touche(KEY_O)])
	_action(AIDE, [_physique(KEY_F1)])
	_action(DEMOLIR, [_touche(KEY_X), _physique(KEY_DELETE)])
	_action(TERRES, [_touche(KEY_T)])
	for nom: String in TOUCHES_DES_CATEGORIES:
		_action(categorie(nom), [_touche(TOUCHES_DES_CATEGORIES[nom])])
	# Ctrl+Z : la touche marquée « Z », là où elle est sur le clavier.
	var ctrl_z := _touche(KEY_Z)
	ctrl_z.ctrl_pressed = true
	_action(RETOUR, [ctrl_z])


static func _action(nom: StringName, touches: Array[InputEventKey]) -> void:
	if InputMap.has_action(nom):
		return
	InputMap.add_action(nom)
	for touche in touches:
		InputMap.action_add_event(nom, touche)


## Une touche repérée par sa place sur le clavier.
static func _physique(code: Key) -> InputEventKey:
	var evenement := InputEventKey.new()
	evenement.physical_keycode = code
	return evenement


## Une touche repérée par ce qui est écrit dessus.
static func _touche(code: Key) -> InputEventKey:
	var evenement := InputEventKey.new()
	evenement.keycode = code
	return evenement
