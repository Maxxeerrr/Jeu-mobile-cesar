class_name FileDesNotifications
extends RefCounted
## La file des notifications du HUD (refonte du 2026-11-24, voir docs/HUD.md) : elle décide QUAND une
## pastille apparaît à l'écran, jamais CE QUI se passe dans la ville. Aucun nœud ici : la logique est
## testée seule (tests/test_file_des_notifications.gd), le journal (Journal) l'affiche.
##
## - Trois priorités : critique (interrompt), importante (attend son tour), info (journal seul).
## - Un plafond d'éléments qui poppent en même temps, des places pouvant être prises par d'autres
##   (la carte d'annonce) : voir `places_prises`.
## - Un délai minimal entre deux apparitions (sauf critique).
## - Fusion : un message de même sorte qu'une pastille affichée ou en attente la met à jour (« 2 fois »).
## - Péremption : ce qui a trop attendu n'apparaît plus (le journal le garde).

# ─── Les réglages (à ajuster selon le goût) ───

## Combien d'éléments peuvent popper ensemble, carte d'annonce comprise.
const PLAFOND_A_L_ECRAN: int = 2
## Le temps minimal entre deux apparitions de pastilles (secondes), sauf pour une critique.
const DELAI_ENTRE_DEUX: float = 3.0
## Combien de temps une pastille reste affichée (secondes).
const DUREE_IMPORTANTE: float = 8.0
const DUREE_CRITIQUE: float = 12.0
## Au-delà de ce temps d'attente (secondes), une pastille n'apparaît plus : elle est au journal.
const PEREMPTION: float = 30.0
## Combien de pastilles peuvent attendre leur tour ; au-delà, la moins prioritaire (la plus ancienne) part.
const ATTENTE_MAX: int = 4

# ─── Les priorités ───

const INFO: int = 0
const IMPORTANTE: int = 1
const CRITIQUE: int = 2

## Ce que `proposer` a fait d'un message.
const RESULTAT_JOURNAL: String = "journal"
const RESULTAT_AFFICHEE: String = "affichee"
const RESULTAT_EN_ATTENTE: String = "en_attente"
const RESULTAT_FUSIONNEE: String = "fusionnee"

## Les pastilles à l'écran : { id, sorte, texte, gravite, priorite, nombre, age, duree }. La plus ancienne d'abord.
var visibles: Array[Dictionary] = []
## Celles qui attendent leur tour : { id, sorte, texte, gravite, priorite, nombre, attente }.
var en_attente: Array[Dictionary] = []
## Les places du plafond prises par autre chose (la carte d'annonce affichée : 1).
var places_prises: int = 0
## Le temps depuis la dernière apparition (grand au départ : la première passe tout de suite).
var _depuis_la_derniere: float = 1000.0
var _prochain_id: int = 1
## Ce qui a changé depuis le dernier `relever_les_changements` (pour l'affichage).
var _apparues: Array[int] = []
var _retirees: Array[int] = []
var _modifiees: Array[int] = []


## Propose un message. `sorte` : sa famille (« destruction », « contagion »…), "" pour ne jamais fusionner.
## Renvoie RESULTAT_* (un message INFO ne fait jamais de pastille).
func proposer(sorte: String, texte: String, gravite: String, priorite: int) -> String:
	if priorite <= INFO:
		return RESULTAT_JOURNAL
	# Fusion : même sorte déjà à l'écran ou en attente.
	if sorte != "":
		for v in visibles:
			if v["sorte"] == sorte:
				_fusionner(v, texte, gravite, priorite)
				v["age"] = 0.0
				_modifiees.append(int(v["id"]))
				return RESULTAT_FUSIONNEE
		for a in en_attente:
			if a["sorte"] == sorte:
				_fusionner(a, texte, gravite, priorite)
				_trier_l_attente()
				return RESULTAT_FUSIONNEE
	var n := {"id": _prochain_id, "sorte": sorte, "texte": texte, "gravite": gravite, "priorite": priorite,
			"nombre": 1, "attente": 0.0}
	_prochain_id += 1
	if priorite >= CRITIQUE:
		# Seul le critique interrompt : sans délai, et il prend la place de la plus ancienne non critique.
		while visibles.size() >= _places_libres_au_total() and not visibles.is_empty():
			_retirer(_la_plus_ancienne_a_ceder())
		if _places_libres_au_total() > visibles.size():
			_afficher(n)
			return RESULTAT_AFFICHEE
	elif _peut_apparaitre():
		_afficher(n)
		return RESULTAT_AFFICHEE
	en_attente.append(n)
	_trier_l_attente()
	# Trop d'attente : la moins prioritaire part, et parmi elles la plus ancienne (le journal la garde).
	while en_attente.size() > ATTENTE_MAX:
		var plus_basse := int(en_attente[-1]["priorite"])
		for a in en_attente:
			if int(a["priorite"]) == plus_basse:
				en_attente.erase(a)
				break
	return RESULTAT_EN_ATTENTE if en_attente.has(n) else RESULTAT_JOURNAL


## Le temps passe (secondes) : les pastilles vieillissent et partent, celles qui attendent prennent leur tour.
func avancer(delta: float) -> void:
	_depuis_la_derniere += delta
	for v in visibles.duplicate():
		v["age"] = float(v["age"]) + delta
		if float(v["age"]) >= float(v["duree"]):
			_retirer(v)
	for a in en_attente.duplicate():
		a["attente"] = float(a["attente"]) + delta
		if float(a["attente"]) >= PEREMPTION:
			en_attente.erase(a)
	# Le plafond a pu baisser (une carte d'annonce vient d'apparaître) : les plus anciennes cèdent leur place.
	while visibles.size() > _places_libres_au_total() and not visibles.is_empty():
		_retirer(_la_plus_ancienne_a_ceder())
	while not en_attente.is_empty():
		var premiere: Dictionary = en_attente[0]
		var critique := int(premiere["priorite"]) >= CRITIQUE
		if not (critique and visibles.size() < _places_libres_au_total()) and not _peut_apparaitre():
			break
		en_attente.pop_front()
		_afficher(premiere)


## Ferme une pastille (clic du joueur).
func fermer(id: int) -> void:
	for v in visibles:
		if int(v["id"]) == id:
			_retirer(v)
			return


## Oublie tout (nouvelle partie).
func vider() -> void:
	for v in visibles.duplicate():
		_retirer(v)
	en_attente.clear()


## Le nombre d'éléments qui poppent, carte d'annonce comprise.
func nombre_a_l_ecran() -> int:
	return visibles.size() + places_prises


## Ce qui a changé depuis le dernier appel : { apparues, retirees, modifiees } (des id).
func relever_les_changements() -> Dictionary:
	var c := {"apparues": _apparues, "retirees": _retirees, "modifiees": _modifiees}
	_apparues = []
	_retirees = []
	_modifiees = []
	return c


func pastille(id: int) -> Dictionary:
	for v in visibles:
		if int(v["id"]) == id:
			return v
	return {}


## Le texte à afficher : avec « N fois » quand plusieurs messages de même sorte ont été regroupés.
static func texte_affiche(n: Dictionary) -> String:
	var nombre := int(n.get("nombre", 1))
	return String(n["texte"]) if nombre <= 1 else "%s (%d\u00a0fois)" % [n["texte"], nombre]


# ─── Le fonctionnement ───

func _places_libres_au_total() -> int:
	return maxi(PLAFOND_A_L_ECRAN - places_prises, 0)


func _peut_apparaitre() -> bool:
	return visibles.size() < _places_libres_au_total() and _depuis_la_derniere >= DELAI_ENTRE_DEUX


func _afficher(n: Dictionary) -> void:
	n["age"] = 0.0
	n["duree"] = DUREE_CRITIQUE if int(n["priorite"]) >= CRITIQUE else DUREE_IMPORTANTE
	visibles.append(n)
	_depuis_la_derniere = 0.0
	_apparues.append(int(n["id"]))


func _retirer(v: Dictionary) -> void:
	visibles.erase(v)
	_retirees.append(int(v["id"]))


## La plus ancienne pastille non critique (ou, s'il n'y a que des critiques, la plus ancienne).
func _la_plus_ancienne_a_ceder() -> Dictionary:
	for v in visibles:
		if int(v["priorite"]) < CRITIQUE:
			return v
	return visibles[0]


## La plus grave (et, à gravité égale, la plus ancienne) d'abord.
func _trier_l_attente() -> void:
	var rang := {}
	for i in en_attente.size():
		rang[en_attente[i]["id"]] = i
	en_attente.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		if int(a["priorite"]) != int(b["priorite"]):
			return int(a["priorite"]) > int(b["priorite"])
		return int(rang[a["id"]]) < int(rang[b["id"]]))


static func _fusionner(n: Dictionary, texte: String, gravite: String, priorite: int) -> void:
	n["texte"] = texte
	n["nombre"] = int(n["nombre"]) + 1
	if priorite > int(n["priorite"]):
		n["priorite"] = priorite
		n["gravite"] = gravite
