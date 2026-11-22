class_name Journal
extends Control
## Le journal des événements (nuit 3) : ce qui arrive à la ville (imprévus, disette, troubles,
## sacrifice payé, maisons qui montent…) s'affiche en **pastilles** en bas à droite, colorées par
## gravité, qui se tassent puis s'effacent ; le bouton « journal » ouvre la **liste complète**.
##
## Il ne décide rien : la scène lui passe le rapport du mois (de la simulation), il le met en mots.

signal fermeture_demandee

const GRAVITE_DANGER: String = "danger"
const GRAVITE_ATTENTION: String = "attention"
const GRAVITE_BON: String = "bon"
const GRAVITE_INFO: String = "info"

const PASTILLES_MAX: int = 3
const DUREE_D_UNE_PASTILLE: float = 9.0
const DUREE_DU_FONDU: float = 0.8
const LARGEUR_PASTILLE: float = 176.0
const LARGEUR_FENETRE: float = 190.0
const MESSAGES_GARDES: int = 40

## Tous les messages : { texte, gravite, date }. Le plus récent à la fin.
var messages: Array[Dictionary] = []
var _pastilles: Array[Dictionary] = []   # { noeud: Panel, age: float }
var _fenetre: Panel
var _liste: VBoxContainer
var _defilement: ScrollContainer
var _bas_libre: float = 400.0
var _ecran := Vector2(853, 480)
var _haut: float = 30.0
var _decalage: float = 0.0


static func couleur_de(gravite: String) -> Color:
	match gravite:
		GRAVITE_DANGER:
			return Affichage.ETAT_DANGER
		GRAVITE_ATTENTION:
			return Affichage.ETAT_ATTENTION
		GRAVITE_BON:
			return Affichage.ETAT_BON
	return Affichage.HUD_ACTIF


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fenetre = Panel.new()
	_fenetre.add_theme_stylebox_override("panel", ThemeHud.panneau(true))
	_fenetre.mouse_filter = Control.MOUSE_FILTER_STOP
	_fenetre.visible = false
	add_child(_fenetre)
	var titre := ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TITRE)
	titre.text = "Journal"
	titre.position = Vector2(8, 4)
	_fenetre.add_child(titre)
	var fermer := Bouton.new("", func() -> void: fermeture_demandee.emit()).en_rond("fermer")
	fermer.deplacer(LARGEUR_FENETRE - 18.0, 3.0, 15.0, 15.0)
	_fenetre.add_child(fermer)
	_defilement = ScrollContainer.new()
	_defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_defilement.position = Vector2(6, 25)
	_fenetre.add_child(_defilement)
	_liste = VBoxContainer.new()
	_liste.add_theme_constant_override("separation", 3)
	_liste.custom_minimum_size = Vector2(LARGEUR_FENETRE - 16.0, 0)
	_defilement.add_child(_liste)


## Ajoute un message : il entre dans la liste, et une pastille apparaît (sauf `avec_pastille` faux :
## les nouvelles ordinaires, comme les montées de rang, restent dans la liste sans encombrer l'écran).
func ajouter(texte: String, gravite: String, date: String, avec_pastille: bool = true) -> void:
	messages.append({"texte": texte, "gravite": gravite, "date": date})
	while messages.size() > MESSAGES_GARDES:
		messages.pop_front()
	if not avec_pastille:
		if _fenetre.visible:
			_remplir_la_liste()
		return
	var pastille := _fabriquer_une_pastille(texte, gravite, LARGEUR_PASTILLE, self)
	pastille.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pastille.modulate.a = 0.0
	pastille.visible = not _fenetre.visible
	_pastilles.append({"noeud": pastille, "age": 0.0})
	while _pastilles.size() > PASTILLES_MAX:
		(_pastilles.pop_front()["noeud"] as Node).queue_free()
	_ranger_les_pastilles()
	if _fenetre.visible:
		_remplir_la_liste()


## Fabrique une pastille et la range dans `parent`. C'est un conteneur : sa hauteur suit son texte
## (une, deux ou trois lignes) toute seule.
func _fabriquer_une_pastille(texte: String, gravite: String, largeur: float, parent: Node) -> PanelContainer:
	var p := PanelContainer.new()
	var style := ThemeHud.bulle()
	style.content_margin_left = 10
	style.content_margin_top = 3
	style.content_margin_bottom = 4
	p.add_theme_stylebox_override("panel", style)
	var etiquette := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE)
	etiquette.text = texte
	etiquette.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	etiquette.custom_minimum_size = Vector2(largeur - 17.0, 0)
	p.add_child(etiquette)
	var couleur := couleur_de(gravite)
	p.draw.connect(func() -> void:
		p.draw_rect(Rect2(3, 3, 2.5, p.size.y - 6), couleur)
		p.draw_rect(Rect2(3, 3, 2.5, p.size.y - 6), Color(couleur, 0.35), false, 1.0))
	p.custom_minimum_size = Vector2(largeur, 0)
	parent.add_child(p)
	return p


func _process(delta: float) -> void:
	if _pastilles.is_empty():
		return
	var a_retirer: Array[Dictionary] = []
	for p in _pastilles:
		p["age"] += delta
		var age: float = p["age"]
		var noeud: Control = p["noeud"]
		noeud.modulate.a = clampf(age / 0.25, 0.0, 1.0) * clampf((DUREE_D_UNE_PASTILLE - age) / DUREE_DU_FONDU, 0.0, 1.0)
		if age >= DUREE_D_UNE_PASTILLE:
			a_retirer.append(p)
	for p in a_retirer:
		_pastilles.erase(p)
		(p["noeud"] as Node).queue_free()
	# Rangées à chaque image : la hauteur d'une pastille n'est connue qu'une fois son texte mis en page.
	_ranger_les_pastilles()


## Les pastilles s'empilent en bas à droite, la plus récente en bas (à gauche du panneau des objectifs
## quand il est ouvert : voir decaler_les_pastilles).
func _ranger_les_pastilles() -> void:
	var y := _bas_libre
	for i in range(_pastilles.size() - 1, -1, -1):
		var noeud: Control = _pastilles[i]["noeud"]
		y -= noeud.size.y
		noeud.position = Vector2(_ecran.x - LARGEUR_PASTILLE - 4.0 - _decalage, y)
		y -= 3.0


## Pousse les pastilles vers la gauche de `decalage` points (0 : contre le bord droit).
func decaler_les_pastilles(decalage: float) -> void:
	_decalage = decalage
	_ranger_les_pastilles()


## `bas_libre` : le bas de la place libre à droite (au-dessus du plateau de construction).
func placer(ecran: Vector2, haut: float, bas_libre: float) -> void:
	_ecran = ecran
	_haut = haut
	_bas_libre = bas_libre
	position = Vector2.ZERO
	size = ecran
	_ranger_les_pastilles()
	var hauteur := clampf(bas_libre - haut - 40.0, 80.0, 230.0)
	_fenetre.position = Vector2(ecran.x - LARGEUR_FENETRE - 3.0, haut + 3.0)
	_fenetre.size = Vector2(LARGEUR_FENETRE, hauteur)
	_defilement.size = Vector2(LARGEUR_FENETRE - 10.0, hauteur - 31.0)


func fenetre_ouverte() -> bool:
	return _fenetre.visible


func montrer_la_fenetre(oui: bool) -> void:
	_fenetre.visible = oui
	# La liste complète remplace les pastilles (elles disent la même chose).
	for p in _pastilles:
		(p["noeud"] as Control).visible = not oui
	if oui:
		_remplir_la_liste()


func _remplir_la_liste() -> void:
	for enfant in _liste.get_children():
		enfant.queue_free()
	if messages.is_empty():
		var vide := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
		vide.text = "Rien à signaler pour l'instant."
		_liste.add_child(vide)
		return
	for i in range(messages.size() - 1, -1, -1):
		var m: Dictionary = messages[i]
		var date := ThemeHud.texte(Affichage.TEXTE_HUD_MIN, Affichage.HUD_TEXTE_DISCRET)
		date.text = m["date"]
		_liste.add_child(date)
		_fabriquer_une_pastille(m["texte"], m["gravite"], LARGEUR_FENETRE - 18.0, _liste)


func zones_occupees() -> Array[Rect2]:
	var zones: Array[Rect2] = []
	if _fenetre.visible:
		zones.append(_fenetre.get_global_rect())
	return zones


## « 1 jardin inondé », « 3 jardins inondés » : le nombre et le mot accordé.
static func accorde(nombre: int, singulier: String, pluriel: String) -> String:
	return "%d %s" % [nombre, singulier if nombre <= 1 else pluriel]


## Le premier mois où l'on peut choisir sa déclaration (REGLES.md, section 14) : un rappel.
## Rend {} les autres mois.
static func rappel_de_la_declaration(ville: Ville) -> Dictionary:
	if not ReglesDepenses.peut_declarer(ville) \
			or ReglesDepenses.mois_avant_le_tribut(ville.date) != DonneesEconomie.MOIS_D_AVERTISSEMENT_DU_TRIBUT:
		return {}
	return {"texte": "Le sacrifice approche : choisissez votre déclaration dans le panneau des objectifs.", "gravite": GRAVITE_INFO}


## Le bilan d'une année qui se termine : les âmes gagnées ou perdues, et le trésor.
## `score` et `score_au_debut` (mission 2, facultatifs) : le score et ce que l'année lui a rapporté, comme sur la carte.
static func bilan_de_l_an(an: int, ames: int, ames_au_debut: int, tresor: int, score: int = -1, score_au_debut: int = -1) -> Dictionary:
	var ecart := ames - ames_au_debut
	var mouvement := "autant d'âmes qu'au début"
	if ecart > 0:
		mouvement = "+%d âmes" % ecart
	elif ecart < 0:
		mouvement = "−%d âmes" % -ecart
	return {
		"texte": "Bilan de l'an %d : %s (%s), trésor de %d oboles%s." % [an, Affichage.ames(ames), mouvement, tresor,
				(", score %s (%s%s)" % [Aide._milliers(score), "+" if score >= score_au_debut else "−",
						Aide._milliers(absi(score - score_au_debut))]) if score >= 0 and score_au_debut >= 0 else ""],
		"gravite": GRAVITE_ATTENTION if ecart < 0 or tresor < 0 else GRAVITE_INFO,
	}


## Des cases, mises au format des bâtiments perdus ({ batiment }) pour les nommer.
static func _perdus(cases: Array, ville: Ville) -> Array:
	var perdus: Array = []
	for p: Vector2i in cases:
		perdus.append({"batiment": ReglesCarte.lire_case(ville.carte, p.x, p.y).batiment})
	return perdus


## Les messages d'un mois qui vient de passer, tirés du rapport de la simulation :
## [{ texte, gravite }], les plus graves d'abord. Ne décide rien : il met en mots.
static func messages_du_mois(rapport: Dictionary, ville: Ville) -> Array[Dictionary]:
	var liste: Array[Dictionary] = []
	if rapport.is_empty():
		return liste
	var imprevus: Dictionary = rapport["imprevus"]
	var noms := func(perdus: Array) -> String:
		var n: Array[String] = []
		for perdu in perdus:
			# Une habitation occupée : on dit « habitation » (minuscule), pas le nom du bouton.
			if perdu["batiment"] == DonneesMaisons.BATIMENT_HABITATION:
				n.append("habitation")
			# Mission 2 : le bâtiment a disparu le même mois (brûlé, effondré) : la case est vide, on ne plante pas.
			elif not DonneesBatiments.BATIMENTS.has(perdu["batiment"]):
				n.append("un bâtiment")
			else:
				n.append(String(DonneesBatiments.BATIMENTS[perdu["batiment"]]["nom"]))
		return ", ".join(n)

	if not rapport["emeute"].is_empty():
		liste.append({"texte": "Troubles des ombres : %s %s." % [noms.call(rapport["emeute"]), "détruit" if rapport["emeute"].size() == 1 else "détruits"], "gravite": GRAVITE_DANGER})
	if not imprevus["nouveaux_feux"].is_empty():
		liste.append({"texte": "Flamme errante : %s en feu. Des gardiens, vite !" % accorde(imprevus["nouveaux_feux"].size(), "bâtiment", "bâtiments"), "gravite": GRAVITE_DANGER})
	if not imprevus["batiments_brules"].is_empty():
		liste.append({"texte": "La flamme errante a détruit : %s." % noms.call(imprevus["batiments_brules"]), "gravite": GRAVITE_DANGER})
	if not imprevus["effondrements"].is_empty():
		liste.append({"texte": "Éboulement : %s." % noms.call(imprevus["effondrements"]), "gravite": GRAVITE_DANGER})
	if imprevus["crue"]:
		# 11.2 (2026-11-18) : un seul bâtiment à la fois, près du fleuve.
		liste.append({"texte": "Le Passeur a maudit : %s, à l'arrêt %d mois. Rien à faire : il repartira seul." % [
				noms.call(_perdus(imprevus["fermes_inondees"], ville)), DonneesImprevus.MOIS_D_INONDATION], "gravite": GRAVITE_ATTENTION})
	if not imprevus["epidemie"].is_empty():
		liste.append({"texte": "Contagion d'oubli : %s (quartier dense sans hygiène). Des « %s » à portée l'empêchent." % [
				accorde(imprevus["epidemie"].size(), "habitation abandonnée", "habitations abandonnées"),
				DonneesBatiments.BATIMENTS["thermes"]["nom"]], "gravite": GRAVITE_DANGER})
	if imprevus["mauvaise_recolte_annoncee"]:
		liste.append({"texte": "Offrandes gâtées : les jardins produiront moins cette année.", "gravite": GRAVITE_ATTENTION})
	if rapport["famine"]:
		var abandons: int = rapport["habitations_abandonnees"]
		liste.append({"texte": "Disette d'offrandes (%d mois)%s." % [ville.mois_de_famine, " : %s, faute d'offrandes" % accorde(abandons, "habitation abandonnée", "habitations abandonnées") if abandons > 0 else ""], "gravite": GRAVITE_DANGER})
	# Les décrets du Roi (section 15), les paliers (17.2).
	var jugement: Dictionary = rapport.get("decret", {})
	if not jugement.is_empty():
		var nom_du_decret: String = DonneesDecrets.DEFINITIONS[jugement["decret"]]["nom"]
		if jugement["respecte"]:
			var en_attente := ReglesColosse.a_un_sceau_en_attente(ville)
			liste.append({"texte": "Décret « %s » tenu !%s" % [nom_du_decret,
					" Vous pouvez bâtir un étage du Colosse (panneau des objectifs)." if en_attente else ""], "gravite": GRAVITE_BON, "temps_fort": true})
		else:
			liste.append({"texte": "Décret « %s » raté : le Roi prend %d oboles, la ville grogne." % [nom_du_decret, jugement["penalite"]], "gravite": GRAVITE_DANGER, "temps_fort": true})
	var annonce: String = rapport.get("decret_annonce", DonneesDecrets.AUCUN)
	if annonce != DonneesDecrets.AUCUN:
		var carte := TableauDeBord.decret_affiche(ville)
		# 2026-11-21, retour du testeur (« décrets pas compris ») : ce que rapporte et coûte un décret.
		liste.append({"texte": "Le Roi ordonne pour l'année (décret « %s ») : %s, d'ici le mois %d. Tenu : vous pouvez bâtir un étage de son Colosse. Raté : il prend %d %% du trésor." % [DonneesDecrets.DEFINITIONS[annonce]["nom"],
				carte.get("condition", ""), DonneesDecrets.MOIS_DU_JUGEMENT, roundi(ReglesColosse.part_de_la_penalite(ville) * 100.0)], "gravite": GRAVITE_ATTENTION, "temps_fort": true})
	var palier: int = rapport.get("palier_atteint", 0)
	if palier > 0:
		liste.append({"texte": "Palier atteint : votre ville devient « %s » (+%d au score)." % [ReglesScenario.nom_du_palier(palier), DonneesScenario.POINTS_PAR_PALIER], "gravite": GRAVITE_BON, "temps_fort": true})
	if rapport.get("controle", false):
		liste.append({"texte": "Contrôle du Roi Sans-Tête : déclaration fausse, amende de %d oboles." % rapport["amende"], "gravite": GRAVITE_DANGER, "temps_fort": true})
	elif rapport["tribut"] > 0 and rapport.get("declaration", DonneesEconomie.DECLARATION_DE_DEPART) != DonneesEconomie.DECLARATION_DE_DEPART:
		liste.append({"texte": "Pas de contrôle : la déclaration est passée.", "gravite": GRAVITE_BON, "temps_fort": true})
	if rapport["tribut"] > 0:
		if rapport["tribut_impaye"]:
			liste.append({"texte": "Sacrifice au Roi Sans-Tête impayé : %d oboles manquent !" % (int(rapport["tribut"]) + int(rapport.get("amende", 0))), "gravite": GRAVITE_DANGER, "temps_fort": true})
		else:
			liste.append({"texte": "Sacrifice au Roi Sans-Tête payé : %d oboles." % rapport["tribut"], "gravite": GRAVITE_INFO, "temps_fort": true})
	if not imprevus["feux_eteints"].is_empty():
		liste.append({"texte": "Les gardiens ont éteint %s." % accorde(imprevus["feux_eteints"].size(), "feu", "feux"), "gravite": GRAVITE_BON})
	return liste


## Des bâtiments à l'arrêt faute de travailleurs (`TODO.md`, point 12) : le message dit lequel, ce qu'il manque,
## et comment s'en sortir. {} s'il n'y en a pas.
static func message_des_batiments_a_l_arret(ville: Ville) -> Dictionary:
	var nombre := 0
	var premier := ""
	var manquants := 0
	for c in ville.carte.cases:
		if c.travailleurs_manquants > 0:
			nombre += 1
			if premier == "":
				premier = c.batiment
				manquants = c.travailleurs_manquants
	if nombre == 0:
		return {}
	var nom := String(DonneesBatiments.BATIMENTS[premier]["nom"])
	var autres := "" if nombre == 1 else " (et %s)" % accorde(nombre - 1, "autre bâtiment", "autres bâtiments")
	return {"texte": "%s à l'arrêt%s : il manque %s. Bâtissez des habitations, ou mettez au repos un bâtiment moins utile (dans sa fiche) pour libérer ses travailleurs." % [
			nom, autres, accorde(manquants, "travailleur", "travailleurs")], "gravite": GRAVITE_ATTENTION}
