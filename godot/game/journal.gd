class_name Journal
extends Control
## Le journal des événements (nuit 3) : ce qui arrive à la ville (imprévus, disette, troubles,
## sacrifice payé, maisons qui montent…) entre dans la **liste complète** (bouton « journal »).
##
## Refonte du HUD (2026-11-24, docs/HUD.md) : seuls les messages importants ou critiques font une
## **pastille** en bas à droite, et c'est la file des notifications (FileDesNotifications) qui décide quand :
## plafond à l'écran (carte d'annonce comprise), délai entre deux, fusion des doublons (« ×2 »). Ce que
## le bandeau des alertes montre déjà (disette, feux) ne fait plus de pastille. Le bouton du journal porte une
## pastille rouge « ! » tant qu'il y a des nouvelles non lues.
##
## Il ne décide rien : la scène lui passe le rapport du mois (de la simulation), il le met en mots.

signal fermeture_demandee
## Le nombre de nouvelles non lues a changé (le bouton du journal l'affiche).
signal non_lus_change(nombre: int, gravite: String)

const GRAVITE_DANGER: String = "danger"
const GRAVITE_ATTENTION: String = "attention"
const GRAVITE_BON: String = "bon"
const GRAVITE_INFO: String = "info"

## La priorité de chaque sorte de message à l'écran (FileDesNotifications) : CRITIQUE interrompt,
## IMPORTANTE attend son tour, INFO va au journal sans pastille. Une sorte absente suit sa gravité
## (danger et attention : importante ; bon et info : info).
const PRIORITE_DES_SORTES: Dictionary = {
	"troubles": FileDesNotifications.CRITIQUE,
	"sacrifice_impaye": FileDesNotifications.CRITIQUE,
	"controle": FileDesNotifications.CRITIQUE,
	"dette": FileDesNotifications.CRITIQUE,
	"ville_videe": FileDesNotifications.CRITIQUE,
	"destruction": FileDesNotifications.INFO, # 2026-12-01 : déjà dit ailleurs (alerte, panneau ou parchemin)
	"eboulement": FileDesNotifications.INFO, # 2026-12-01 : déjà dit ailleurs (alerte, panneau ou parchemin)
	"contagion": FileDesNotifications.INFO, # 2026-12-01 : déjà dit ailleurs (alerte, panneau ou parchemin)
	"arret": FileDesNotifications.INFO, # 2026-12-01 : déjà dit ailleurs (alerte, panneau ou parchemin)
	"ouverture": FileDesNotifications.INFO, # audit PC : un point d'or sur le menu de construction le dit
	"recolte": FileDesNotifications.IMPORTANTE,
	"ferme": FileDesNotifications.INFO, # audit PC : la bulle du bâtiment fermé le dit au survol
	"debut": FileDesNotifications.IMPORTANTE,
	"sauvegarde": FileDesNotifications.IMPORTANTE,
	"jugement": FileDesNotifications.IMPORTANTE,
	"decret": FileDesNotifications.IMPORTANTE,
	"avancee_decret": FileDesNotifications.INFO, # 2026-12-01 : déjà dit ailleurs (alerte, panneau ou parchemin)
	"palier": FileDesNotifications.IMPORTANTE,
	"colosse": FileDesNotifications.IMPORTANTE,
	"disette": FileDesNotifications.IMPORTANTE,
	"feu": FileDesNotifications.IMPORTANTE,
	"passeur": FileDesNotifications.INFO,
	"rappel_sacrifice": FileDesNotifications.INFO,
	"sacrifice": FileDesNotifications.INFO,
	"controle_passe": FileDesNotifications.INFO,
	"feux_eteints": FileDesNotifications.INFO,
	"bilan": FileDesNotifications.INFO,
	"quartier_eteint": FileDesNotifications.INFO, # audit PC : le panneau des objectifs et le journal le disent
}
## Les sortes qu'une alerte du bandeau dit déjà tant qu'elle est là (sorte → clé de l'alerte,
## TableauDeBord.alertes) : elles vont au journal sans pastille.
const ALERTE_QUI_LE_DIT: Dictionary = {"disette": "disette", "feu": "feu"}

## Au plus, en même temps (pour les anciens appels) : le plafond de la file.
const PASTILLES_MAX: int = FileDesNotifications.PLAFOND_A_L_ECRAN
const DUREE_DE_L_APPARITION: float = 0.25
const DUREE_DU_FONDU: float = 0.8
const LARGEUR_PASTILLE: float = 176.0
const LARGEUR_FENETRE: float = 190.0
const MESSAGES_GARDES: int = 40

## Tous les messages : { texte, gravite, date }. Le plus récent à la fin.
var messages: Array[Dictionary] = []
## Les pastilles affichées : { noeud: PanelContainer, id: int } (l'id de la file).
var _pastilles: Array[Dictionary] = []
## La file qui décide quand une pastille apparaît.
var file := FileDesNotifications.new()
## Les clés des alertes du bandeau en ce moment (la scène les donne).
var alertes_en_cours: Array[String] = []
## Les nouvelles non lues depuis la dernière ouverture de la liste, et la plus grave d'entre elles.
var non_lus: int = 0
var gravite_non_lue: String = ""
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


## Ajoute un message : il entre toujours dans la liste. Il peut faire une pastille si `avec_pastille` (faux :
## les nouvelles ordinaires, ou ce qu'une carte d'annonce dit déjà) : la file décide selon sa `sorte`
## (PRIORITE_DES_SORTES) et sa gravité.
func ajouter(texte: String, gravite: String, date: String, avec_pastille: bool = true, sorte: String = "") -> void:
	messages.append({"texte": texte, "gravite": gravite, "date": date, "sorte": sorte})
	while messages.size() > MESSAGES_GARDES:
		messages.pop_front()
	if _fenetre.visible:
		_remplir_la_liste()
	if not avec_pastille:
		return
	# Ce qui mérite d'être lu compte comme une nouvelle (le bouton du journal le montre), liste fermée.
	if not _fenetre.visible:
		non_lus += 1
		if gravite_non_lue == "" or _rang_de_gravite(gravite) > _rang_de_gravite(gravite_non_lue):
			gravite_non_lue = gravite
		non_lus_change.emit(non_lus, gravite_non_lue)
	file.proposer(sorte, texte, gravite, priorite_de(sorte, gravite, alertes_en_cours))
	_appliquer_les_changements()


## La priorité à l'écran d'un message (FileDesNotifications) : celle de sa sorte, ou de sa gravité ; INFO si
## une alerte du bandeau le dit déjà.
static func priorite_de(sorte: String, gravite: String, alertes: Array[String] = []) -> int:
	if ALERTE_QUI_LE_DIT.has(sorte) and alertes.has(String(ALERTE_QUI_LE_DIT[sorte])):
		return FileDesNotifications.INFO
	if PRIORITE_DES_SORTES.has(sorte):
		return int(PRIORITE_DES_SORTES[sorte])
	return FileDesNotifications.IMPORTANTE if gravite in [GRAVITE_DANGER, GRAVITE_ATTENTION] else FileDesNotifications.INFO


static func _rang_de_gravite(gravite: String) -> int:
	return {GRAVITE_DANGER: 3, GRAVITE_ATTENTION: 2, GRAVITE_BON: 1}.get(gravite, 0)


## La carte d'annonce prend une place du plafond tant qu'elle est affichée (la scène le dit).
func reserver_des_places(nombre: int) -> void:
	if file.places_prises == nombre:
		return
	file.places_prises = nombre
	file.avancer(0.0)
	_appliquer_les_changements()


## Les textes des pastilles affichées et de celles qui attendent leur tour (pour les tests et les outils).
func textes_proposes() -> Array[String]:
	var textes: Array[String] = []
	for n in file.visibles + file.en_attente:
		textes.append(FileDesNotifications.texte_affiche(n))
	return textes


## Oublie les pastilles (nouvelle partie) ; la liste reste.
func effacer_les_pastilles() -> void:
	file.vider()
	_appliquer_les_changements()


## Met l'écran à jour d'après la file : pastilles apparues, retirées, regroupées.
func _appliquer_les_changements() -> void:
	var c := file.relever_les_changements()
	for id: int in c["retirees"]:
		for p in _pastilles.duplicate():
			if int(p["id"]) == id:
				_pastilles.erase(p)
				(p["noeud"] as Node).queue_free()
	for id: int in c["modifiees"] + c["apparues"]:
		var n := file.pastille(id)
		if n.is_empty():
			continue
		var ancienne: Dictionary = {}
		for p in _pastilles:
			if int(p["id"]) == id:
				ancienne = p
		var noeud := _fabriquer_une_pastille(FileDesNotifications.texte_affiche(n), String(n["gravite"]), LARGEUR_PASTILLE, self)
		noeud.mouse_filter = Control.MOUSE_FILTER_IGNORE
		noeud.visible = not _fenetre.visible
		if ancienne.is_empty():
			noeud.modulate.a = 0.0
			_pastilles.append({"noeud": noeud, "id": id})
		else:
			(ancienne["noeud"] as Node).queue_free()
			ancienne["noeud"] = noeud
	_ranger_les_pastilles()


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
	if file.visibles.is_empty() and file.en_attente.is_empty():
		return
	file.avancer(delta)
	_appliquer_les_changements()
	for p in _pastilles:
		var n := file.pastille(int(p["id"]))
		if n.is_empty():
			continue
		var age := float(n["age"])
		(p["noeud"] as Control).modulate.a = clampf(age / DUREE_DE_L_APPARITION, 0.0, 1.0) \
				* clampf((float(n["duree"]) - age) / DUREE_DU_FONDU, 0.0, 1.0)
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
	# Refonte du HUD : la liste prend toute la colonne de droite (les objectifs sont cachés quand elle est ouverte).
	var hauteur := maxf(bas_libre - haut - 6.0, 80.0)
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
		# Tout est lu.
		non_lus = 0
		gravite_non_lue = ""
		non_lus_change.emit(0, "")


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
	return {"texte": "La taxe du Roi approche : choisissez votre déclaration dans le panneau des objectifs.", "gravite": GRAVITE_INFO, "sorte": "rappel_sacrifice"}


## Le bilan d'une année qui se termine : les âmes gagnées ou perdues, et le trésor.
## `score` et `score_au_debut` (mission 2, facultatifs) : le score et ce que l'année lui a rapporté, comme sur la carte.
static func bilan_de_l_an(an: int, ames: int, ames_au_debut: int, tresor: int, score: int = -1, score_au_debut: int = -1) -> Dictionary:
	var ecart := ames - ames_au_debut
	var mouvement := "autant d'habitants qu'au début"
	if ecart > 0:
		mouvement = "+%d habitants" % ecart
	elif ecart < 0:
		mouvement = "−%d habitants" % -ecart
	return {
		"texte": "Bilan de l'an %d : %s (%s), trésor de %s or%s." % [an, Affichage.ames(ames), mouvement, Aide._milliers(tresor),
				(", score %s (%s%s)" % [Aide._milliers(score), "+" if score >= score_au_debut else "−",
						Aide._milliers(absi(score - score_au_debut))]) if score >= 0 and score_au_debut >= 0 else ""],
		"gravite": GRAVITE_ATTENTION if ecart < 0 or tresor < 0 else GRAVITE_INFO,
		"sorte": "bilan",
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
		# Session « jouable » (textes) : un même nom n'est écrit qu'une fois, avec son nombre (« Théâtre (×2) » au lieu
		# de « Théâtre, Théâtre »), dans l'ordre où il apparaît.
		var combien := {}
		var uniques: Array[String] = []
		for nom in n:
			if not combien.has(nom):
				uniques.append(nom)
			combien[nom] = int(combien.get(nom, 0)) + 1
		n.clear()
		for nom in uniques:
			n.append(nom if combien[nom] == 1 else "%s (×%d)" % [nom, combien[nom]])
		# Refonte du HUD : trois noms au plus (la pastille restait sur cinq lignes) ; la carte montre le reste.
		if n.size() > 3:
			return "%s et %d autres" % [", ".join(n.slice(0, 3)), n.size() - 3]
		return ", ".join(n)

	if not rapport["emeute"].is_empty():
		liste.append({"texte": "Révolte : %s %s." % [noms.call(rapport["emeute"]), "détruit" if rapport["emeute"].size() == 1 else "détruits"], "gravite": GRAVITE_DANGER, "sorte": "troubles"})
	if not imprevus["nouveaux_feux"].is_empty():
		liste.append({"texte": "Incendie : %s en feu. Des pompiers, vite !" % accorde(imprevus["nouveaux_feux"].size(), "bâtiment", "bâtiments"), "gravite": GRAVITE_DANGER, "sorte": "feu"})
	if not imprevus["batiments_brules"].is_empty():
		liste.append({"texte": "L'incendie a détruit : %s." % noms.call(imprevus["batiments_brules"]), "gravite": GRAVITE_DANGER, "sorte": "destruction"})
	if not imprevus["effondrements"].is_empty():
		liste.append({"texte": "Effondrement : %s." % noms.call(imprevus["effondrements"]), "gravite": GRAVITE_DANGER, "sorte": "eboulement"})
	if imprevus["crue"]:
		# 11.2 (2026-11-18) : un seul bâtiment à la fois, près du fleuve.
		liste.append({"texte": "Le Passeur a maudit : %s, à l'arrêt %d mois. Rien à faire : il repartira seul." % [
				noms.call(_perdus(imprevus["fermes_inondees"], ville)), DonneesImprevus.MOIS_D_INONDATION], "gravite": GRAVITE_ATTENTION, "sorte": "passeur"})
	if not imprevus["epidemie"].is_empty():
		liste.append({"texte": "Maladie : %s (quartier dense sans hygiène). Des « %s » à portée l'empêchent." % [
				accorde(imprevus["epidemie"].size(), "habitation abandonnée", "habitations abandonnées"),
				DonneesBatiments.BATIMENTS["thermes"]["nom"]], "gravite": GRAVITE_DANGER, "sorte": "contagion"})
	if imprevus["mauvaise_recolte_annoncee"]:
		liste.append({"texte": "Mauvaise récolte : les potagers produiront moins cette année.", "gravite": GRAVITE_ATTENTION, "sorte": "recolte"})
	if rapport["famine"]:
		var abandons: int = rapport["habitations_abandonnees"]
		liste.append({"texte": "Famine (%d mois)%s." % [ville.mois_de_famine, " : %s, faute de nourriture" % accorde(abandons, "habitation abandonnée", "habitations abandonnées") if abandons > 0 else ""], "gravite": GRAVITE_DANGER, "sorte": "disette"})
	# Les décrets du Roi (section 15), les paliers (17.2).
	var jugement: Dictionary = rapport.get("decret", {})
	if not jugement.is_empty():
		var nom_du_decret: String = DonneesDecrets.DEFINITIONS[jugement["decret"]]["nom"]
		if jugement["respecte"]:
			var en_attente := ReglesColosse.a_un_sceau_en_attente(ville)
			liste.append({"texte": "Ordre « %s » tenu !%s" % [nom_du_decret,
					" Vous pouvez bâtir un étage du Colosse (panneau des objectifs)." if en_attente else ""], "gravite": GRAVITE_BON, "temps_fort": true, "sorte": "jugement"})
		else:
			liste.append({"texte": "Ordre « %s » raté : le Roi prend %s or, la ville grogne." % [nom_du_decret, Aide._milliers(int(jugement["penalite"]))], "gravite": GRAVITE_DANGER, "temps_fort": true, "sorte": "jugement"})
	var annonce: String = rapport.get("decret_annonce", DonneesDecrets.AUCUN)
	if annonce != DonneesDecrets.AUCUN:
		var carte := TableauDeBord.decret_affiche(ville)
		# 2026-11-21, retour du testeur (« décrets pas compris ») : ce que rapporte et coûte un décret.
		liste.append({"texte": "Le Roi ordonne pour l'année (ordre « %s ») : %s, d'ici le mois %d. Tenu : vous pouvez bâtir un étage de son Colosse. Raté : il prend %d %% du trésor." % [DonneesDecrets.DEFINITIONS[annonce]["nom"],
				carte.get("condition", ""), DonneesDecrets.MOIS_DU_JUGEMENT, roundi(ReglesColosse.part_de_la_penalite(ville) * 100.0)], "gravite": GRAVITE_ATTENTION, "temps_fort": true, "sorte": "decret"})
	# Nuit 5 : les demandes du Roi (REGLES.md, 22).
	var verdict: Dictionary = rapport.get("demande_jugee", {})
	if not verdict.is_empty():
		var nom_de_la_demande := String(DonneesDemandes.DEFINITIONS[String(verdict["demande"])]["nom"])
		liste.append({"texte": ("Demande « %s » tenue : +%s au score." % [nom_de_la_demande, Aide._milliers(DonneesDemandes.POINTS_D_UNE_DEMANDE_TENUE)]) if verdict["tenue"]
				else "Demande « %s » ratée (rien de perdu)." % nom_de_la_demande,
				"gravite": GRAVITE_BON if verdict["tenue"] else GRAVITE_INFO, "temps_fort": true, "sorte": "demande"})
	if String(rapport.get("demande_annoncee", "")) != "":
		liste.append({"texte": "Le Roi demande : %s, d'ici la fin du mois %d (+%s au score si c'est tenu)." % [
				AnnoncesDuRegne.texte_de_la_demande(ville), DonneesDemandes.MOIS_DU_VERDICT, Aide._milliers(DonneesDemandes.POINTS_D_UNE_DEMANDE_TENUE)],
				"gravite": GRAVITE_ATTENTION, "temps_fort": true, "sorte": "demande"})
	var palier: int = rapport.get("palier_atteint", 0)
	if palier > 0:
		liste.append({"texte": "Nouveau rang : votre ville devient « %s » (+%d au score)." % [ReglesScenario.nom_du_palier(palier), DonneesScenario.POINTS_PAR_PALIER], "gravite": GRAVITE_BON, "temps_fort": true, "sorte": "palier"})
	if rapport.get("controle", false):
		liste.append({"texte": "Contrôle du Roi Sans-Tête : déclaration fausse, amende de %s or." % Aide._milliers(int(rapport["amende"])), "gravite": GRAVITE_DANGER, "temps_fort": true, "sorte": "controle"})
	elif rapport["tribut"] > 0 and rapport.get("declaration", DonneesEconomie.DECLARATION_DE_DEPART) != DonneesEconomie.DECLARATION_DE_DEPART:
		liste.append({"texte": "Pas de contrôle : la déclaration est passée.", "gravite": GRAVITE_BON, "temps_fort": true, "sorte": "controle_passe"})
	if rapport["tribut"] > 0:
		if rapport["tribut_impaye"]:
			liste.append({"texte": "Taxe du Roi impayée : %s or manque !" % Aide._milliers(int(rapport["tribut"]) + int(rapport.get("amende", 0))), "gravite": GRAVITE_DANGER, "temps_fort": true, "sorte": "sacrifice_impaye"})
		else:
			liste.append({"texte": "Taxe du Roi payée : %s or." % Aide._milliers(int(rapport["tribut"])), "gravite": GRAVITE_INFO, "temps_fort": true, "sorte": "sacrifice"})
	# Session « jouable » : les premiers pas du règne remplis pendant le mois (21.7).
	for jalon: Dictionary in rapport.get("jalons", []):
		liste.append({"texte": texte_d_un_premier_pas(jalon, ville), "gravite": GRAVITE_BON, "sorte": "premier_pas"})
	# Session « jouable » : la grâce du Roi (REGLES.md, 21.3).
	if int(rapport.get("grace_du_roi", 0)) > 0:
		var restantes := maxi(0, int(ReglesDifficulte.valeur(ville, "graces_du_roi")) - ville.graces_utilisees)
		liste.append({"texte": "Grâce du Roi : votre trésor ne suffisait pas, il efface les %s or qui manquaient. %s" % [
				Aide._milliers(int(rapport["grace_du_roi"])), "Plus de grâce pour ce règne : gardez de quoi payer !" if restantes == 0 else
				"Il le fera encore %s." % accorde(restantes, "fois", "fois")], "gravite": GRAVITE_ATTENTION, "temps_fort": true, "sorte": "grace"})
	# Un quartier illuminé qui s'éteint : le bonus et les points s'en vont, on le dit (session « jouable »).
	var eteints: int = rapport.get("quartiers_eteints", 0)
	if eteints > 0:
		liste.append({"texte": "%s : une maison y a perdu un service ou la nourriture. L'œil de la mini-carte (touche V) montre ce qui manque." % (
				"Un quartier illuminé s'est éteint" if eteints == 1 else "%d quartiers illuminés se sont éteints" % eteints),
				"gravite": GRAVITE_ATTENTION, "sorte": "quartier_eteint"})
	# Les quartiers illuminés (21.5) : le premier, puis quelques records marquants.
	if rapport.get("nouveau_record_de_quartiers", false) and ville.quartiers_record in RECORDS_DE_QUARTIERS_ANNONCES:
		if ville.quartiers_record == 1:
			liste.append({"texte": "Premier quartier illuminé ! Ses habitants paient %d %% d'impôt en plus, et il vaut %d points au score tant qu'il brille." % [
					roundi(DonneesQuartiers.BONUS_D_IMPOT * 100.0), DonneesQuartiers.POINTS_PAR_QUARTIER], "gravite": GRAVITE_BON, "sorte": "quartier"})
		else:
			liste.append({"texte": "%d quartiers illuminés : votre plus belle ville jusqu'ici." % ville.quartiers_record, "gravite": GRAVITE_BON, "sorte": "quartier"})
	if not imprevus["feux_eteints"].is_empty():
		liste.append({"texte": "Les pompiers ont éteint %s." % accorde(imprevus["feux_eteints"].size(), "feu", "feux"), "gravite": GRAVITE_BON, "sorte": "feux_eteints"})
	return liste


## Les records de quartiers illuminés que le journal annonce (pas tous : la ville pleine en battrait un par mois).
const RECORDS_DE_QUARTIERS_ANNONCES: Array[int] = [1, 3, 5, 10, 15, 20, 30, 40, 50]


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
	# Session « jouable » (TODO.md, point 12) : on nomme un bâtiment qu'on peut mettre en pause sans priver personne.
	var a_reposer := ReglesMainDOeuvre.batiment_a_mettre_en_pause(ville)
	var conseil := "mettez en pause un bâtiment moins utile (dans sa fiche) pour libérer ses travailleurs"
	if a_reposer.x >= 0:
		var lequel := ReglesCarte.lire_case(ville.carte, a_reposer.x, a_reposer.y).batiment
		conseil = "mettez en pause le « %s » cerclé sur la carte (personne n'y perd son service) : clic dessus, puis « Mettre en pause »" % \
				String(DonneesBatiments.BATIMENTS[lequel]["nom"])
	return {"texte": "%s à l'arrêt%s : il manque %s. Bâtissez des habitations, ou %s." % [
			nom, autres, accorde(manquants, "travailleur", "travailleurs"), conseil], "gravite": GRAVITE_ATTENTION, "sorte": "arret",
			"case": a_reposer}



## « Premier pas réussi : Tracer un chemin (+50 or). Ensuite : Poser 6 habitations près du chemin. » (REGLES.md 21.7)
static func texte_d_un_premier_pas(jalon: Dictionary, ville: Ville) -> String:
	var gain := " (+%d or)" % int(jalon["or"]) if int(jalon["or"]) > 0 else ""
	var suivant := ReglesJalons.prochain(ville)
	var ensuite := " Ensuite : %s." % String(suivant["texte"]) if not suivant.is_empty() else " Tous les premiers pas sont faits !"
	return "Premier pas réussi : %s%s.%s" % [String(jalon["texte"]), gain, ensuite]
