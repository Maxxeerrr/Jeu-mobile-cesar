class_name Tutoriel
extends Panel
## La bulle du tutoriel (session S12.1) : une étape à la fois, en haut à droite.
##
## Elle ne décide rien : la simulation (ReglesTuto) dit où on en est, la bulle
## l'écrit. Les chiffres des textes sont lus dans data/, pour qu'ils restent
## justes si une valeur change dans REGLES.md.
##
## Deux choses la rendent utilisable sur un petit écran :
## - elle ne dépasse jamais la barre du bas (même quand un menu est ouvert) : le
##   texte défile quand il ne tient pas ;
## - « Réduire » la replie sur son titre, pour voir toute la carte pendant qu'on
##   construit. Elle se rouvre toute seule à chaque nouvelle étape.
##
## Depuis le 2026-11-21, le tutoriel se joue dans une partie à part (bouton « Tutoriel » du menu principal).

## Touché : « Suivant » (étapes de lecture seulement). Retour de testeur du 2026-11-24 : les étapes d'action n'ont
## plus de bouton « Passer l'étape » ; elles se valident seules quand c'est fait.
signal suivant_demande
## Touché : « Quitter le tutoriel ».
signal quitter_demande

const LARGEUR: float = 300.0
## Largeur de la languette quand la bulle est réduite (c'est son état de base).
const LARGEUR_REDUITE: float = 190.0
const MARGE_INTERNE: float = 8.0
const HAUTEUR_TITRE: float = 24.0
const HAUTEUR_BOUTON: float = 26.0

var _titre: Label
var _defilement: ScrollContainer
var _texte: Label
var _avancement: Label
var _bouton_suivant: Bouton
var _bouton_quitter: Bouton
var _bouton_replier: Bouton
var _haut: float = 0.0
var _bas_max: float = 308.0
var _largeur_ecran: float = 640.0
## Ouverte de base (2026-11-21 : réduite, le premier testeur ne la lisait pas) ; « Réduire » la replie.
var _replie := false
var _derniere_etape: String = ""
var _rang := Vector2i.ZERO
## Une étape nouvelle n'a pas encore été lue : la languette clignote doucement.
var _a_lire := true
## L'étape en cours se passe avec « Suivant » (étape de lecture) ; sinon, pas de bouton : elle se valide seule.
var _avec_suivant := true


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var style := ThemeHud.panneau(true)
	style.bord = Affichage.HUD_ACTIF.darkened(0.2)
	style.lueur = Color(Affichage.HUD_ACTIF, 0.35)
	add_theme_stylebox_override("panel", style)

	_titre = ThemeHud.texte(Affichage.TEXTE_HUD + 1, Affichage.HUD_TITRE)
	_titre.position = Vector2(MARGE_INTERNE, 4)
	_titre.clip_text = true
	add_child(_titre)

	# Le défilement au doigt est géré ici (voir _gui_input), comme dans l'Aide.
	_defilement = ScrollContainer.new()
	_defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_defilement.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_defilement)

	_texte = ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.HUD_TEXTE)
	_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texte.custom_minimum_size.x = LARGEUR - MARGE_INTERNE * 2.0 - 14.0
	_defilement.add_child(_texte)

	_avancement = ThemeHud.texte(Affichage.TEXTE_HUD, Affichage.ETAT_BON)
	_avancement.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_avancement.custom_minimum_size.x = LARGEUR - MARGE_INTERNE * 2.0
	add_child(_avancement)

	_bouton_suivant = Bouton.new("", func() -> void: suivant_demande.emit())
	add_child(_bouton_suivant)
	_bouton_quitter = Bouton.new("Quitter le tutoriel", func() -> void: quitter_demande.emit())
	add_child(_bouton_quitter)
	_bouton_replier = Bouton.new("Réduire", _basculer_le_repli)
	add_child(_bouton_replier)

	visible = false


## Place la bulle en haut à droite, juste sous la barre du haut, sans jamais
## descendre plus bas que `bas_max` (le haut de la barre du bas).
func placer(largeur_ecran: float, haut: float, bas_max: float) -> void:
	_largeur_ecran = largeur_ecran
	_haut = haut
	_bas_max = bas_max
	_dimensionner()


## Écrit l'étape en cours. Ne fait rien (et se cache) s'il n'y a pas de tutoriel.
func rafraichir(ville: Ville) -> void:
	var etape := ReglesTuto.etape_actuelle(ville)
	if etape.is_empty():
		visible = false
		_derniere_etape = ""
		return

	# Nouvelle étape : le texte repart du début (la bulle garde son état).
	if etape["id"] != _derniere_etape:
		_derniere_etape = etape["id"]
		_defilement.scroll_vertical = 0
		_a_lire = true
		_replie = false

	var rang := ReglesTuto.progression(ville)
	_rang = rang
	_ecrire_le_titre(etape["id"])
	_texte.text = texte_de_l_etape(etape["id"])

	var fait := ReglesTuto.avancement(ville, etape)
	var lignes: Array[String] = []
	if fait.y > 0:
		lignes.append("Posés : %d / %d" % [fait.x, fait.y])
	lignes.append_array(ce_qui_manque(ville, etape["id"]))
	_avancement.text = "\n".join(lignes)

	_avec_suivant = etape.get("manuelle", false)
	_bouton_suivant.text = "Terminer" if ville.tuto_etape == DonneesTuto.ETAPES.size() - 1 else "Suivant"

	visible = true
	_dimensionner()


## La languette réduite pulse tant que l'étape n'a pas été ouverte.
func _process(_delta: float) -> void:
	if visible and _replie and _a_lire:
		modulate.a = 0.65 + 0.35 * sin(Time.get_ticks_msec() / 1000.0 * 5.0)
	else:
		modulate.a = 1.0


func _basculer_le_repli() -> void:
	_replie = not _replie
	if not _replie:
		_a_lire = false
	if _derniere_etape != "":
		_ecrire_le_titre(_derniere_etape)
	_dimensionner()


## Réduite : « Tuto 3/10 · touchez » ; ouverte : le titre de l'étape.
func _ecrire_le_titre(id: String) -> void:
	if _replie:
		_titre.text = "Tuto %d/%d · cliquez" % [_rang.x, _rang.y]
	else:
		_titre.text = "%s  (%d/%d)" % [titre_de_l_etape(id), _rang.x, _rang.y]


func _dimensionner() -> void:
	var largeur_texte := LARGEUR - MARGE_INTERNE * 2.0
	var largeur := LARGEUR_REDUITE if _replie else LARGEUR
	_bouton_replier.text = "Réduire"
	_bouton_replier.visible = not _replie
	_bouton_replier.deplacer(LARGEUR - MARGE_INTERNE - 70.0, 3, 70, 20)
	_titre.size = Vector2(largeur - MARGE_INTERNE * 2.0 - (0.0 if _replie else 76.0), 18)
	position = Vector2(_largeur_ecran - largeur - 4.0, _haut + 4.0)

	# Replié : juste le titre.
	_defilement.visible = not _replie
	_avancement.visible = not _replie
	_bouton_suivant.visible = not _replie and _avec_suivant
	_bouton_quitter.visible = not _replie
	if _replie:
		size = Vector2(largeur, HAUTEUR_TITRE + 2.0)
		return

	_avancement.size = Vector2.ZERO
	var hauteur_avancement := _avancement.get_combined_minimum_size().y if _avancement.text != "" else 0.0
	var fixe := HAUTEUR_TITRE + hauteur_avancement + 4.0 + HAUTEUR_BOUTON + MARGE_INTERNE
	var hauteur_possible := (_bas_max - 4.0) - (_haut + 4.0)

	# La hauteur du texte, une fois mis à la largeur voulue.
	_texte.size = Vector2.ZERO
	var hauteur_texte := _texte.get_combined_minimum_size().y
	var hauteur_zone := clampf(hauteur_texte, 48.0, maxf(48.0, hauteur_possible - fixe))

	_defilement.position = Vector2(MARGE_INTERNE, HAUTEUR_TITRE)
	_defilement.size = Vector2(largeur_texte, hauteur_zone)
	var y_avancement := HAUTEUR_TITRE + hauteur_zone + 2.0
	_avancement.position = Vector2(MARGE_INTERNE, y_avancement)
	var y_boutons := y_avancement + hauteur_avancement + 4.0
	_bouton_suivant.deplacer(MARGE_INTERNE, y_boutons, 100, HAUTEUR_BOUTON)
	_bouton_quitter.deplacer(LARGEUR - MARGE_INTERNE - 124, y_boutons, 124, HAUTEUR_BOUTON)
	size = Vector2(LARGEUR, y_boutons + HAUTEUR_BOUTON + MARGE_INTERNE)


## Glisser le doigt (ou la souris, bouton appuyé) fait défiler le texte ; la molette aussi.
func _gui_input(evenement: InputEvent) -> void:
	# Réduite, toute la languette est un bouton : un toucher l'ouvre.
	if _replie and evenement is InputEventMouseButton:
		var clic := evenement as InputEventMouseButton
		if clic.button_index == MOUSE_BUTTON_LEFT and not clic.pressed:
			_basculer_le_repli()
		accept_event()
		return
	if evenement is InputEventMouseMotion and (evenement as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		_defilement.scroll_vertical -= int((evenement as InputEventMouseMotion).relative.y)
		accept_event()
	elif evenement is InputEventMouseButton and (evenement as InputEventMouseButton).pressed:
		var bouton := (evenement as InputEventMouseButton).button_index
		if bouton == MOUSE_BUTTON_WHEEL_UP or bouton == MOUSE_BUTTON_WHEEL_DOWN:
			_defilement.scroll_vertical += -30 if bouton == MOUSE_BUTTON_WHEEL_UP else 30
			accept_event()


## Où cliquer dans le menu pour cette étape : la catégorie et les bâtiments, ou {} s'il n'y a rien à
## montrer. Les catégories viennent de data/ : le tutoriel n'en invente aucune.
static func menu_a_montrer(id: String) -> Dictionary:
	var batiments: Array[String] = []
	match id:
		"route": batiments = ["route"]
		"maisons": batiments = ["parcelle"]
		"eau": batiments = ["puits"]
		"ble": batiments = ["ferme", "grenier"]
		"marche": batiments = ["marche"]
		"vigiles": batiments = ["vigiles"]
		_: return {}
	return {"categorie": DonneesBatiments.BATIMENTS[batiments[0]]["categorie"], "batiments": batiments}


## Le titre court d'une étape.
static func titre_de_l_etape(id: String) -> String:
	match id:
		"accueil": return "Bienvenue"
		"camera": return "Regarder la carte"
		"route": return "Le chemin"
		"maisons": return "Les habitations"
		"arrivee": return "Le temps qui passe"
		"eau": return "L'eau"
		"ble": return "La nourriture"
		"patience": return "Des bras pour travailler"
		"marche": return "Le marché"
		"fiche": return "Ce qui manque"
		"evoluer": return "Faire grandir une habitation"
		"vigiles": return "Les incendies"
		"quartiers": return "Les quartiers serrés"
		"roi": return "Le Roi Sans-Tête"
		"conseils": return "À vous de jouer"
	return id


## Ce qu'on demande au joueur dans cette étape (2026-11-21) : d'abord l'action, en une ou deux phrases,
## puis « Pourquoi ? » en une ou deux phrases. Les chiffres viennent de data/.
static func texte_de_l_etape(id: String) -> String:
	var faire := action_de_l_etape(id)
	var raison := pourquoi_de_l_etape(id)
	return faire if raison == "" else "%s\n\nPourquoi ? %s" % [faire, raison]


## La partie « que faire » d'une étape.
static func action_de_l_etape(id: String) -> String:
	var b := DonneesBatiments.BATIMENTS
	var etapes := _etapes_par_id()
	match id:
		"accueil":
			return "Vous bâtissez une ville pendant %d ans. Le but : y faire vivre beaucoup d'habitants pour gagner le plus de points (le score). Le temps est arrêté : prenez le temps de lire." % DonneesScenario.AN_LIMITE
		"camera":
			return "Déplacez la vue : glissez avec le clic droit, ou flèches / ZQSD. Zoomez avec la molette. Puis cliquez « Suivant »."
		"route":
			return "En bas : menu « Base » → %s. Posez les %d cases de chemin qui brillent sur la carte (maintenez le clic gauche et glissez le long des cases)." % [b["route"]["nom"], etapes["route"]["nombre"]]
		"maisons":
			return "Menu « Base » → %s. Posez les %d habitations sur les cases qui brillent, le long du chemin (glissez pour les poser d'un coup)." % [b["parcelle"]["nom"], etapes["maisons"]["nombre"]]
		"arrivee":
			return "Lancez le temps : bouton ▶ en haut à droite (ou touche 1 ; 2 pour aller plus vite, Espace pour la pause). Attendez que des habitants s'installent."
		"eau":
			return "Menu « Santé » → %s. Posez-le sur la case qui brille : il donne de l'eau aux habitations à %d cases ou moins." % [b["puits"]["nom"], b["puits"]["rayon"]]
		"ble":
			return "Menu « Nourriture » : posez un %s et un %s sur les cases qui brillent, un peu à l'écart des habitations." % [b["ferme"]["nom"], b["grenier"]["nom"]]
		"patience":
			var travailleurs := _travailleurs_du_ble()
			return "Attendez que le potager et le grenier tournent (ils ne sont plus grisés). Il leur faut %d travailleurs, soit %d habitants. Le temps passe en ×2." % [travailleurs, _ames_pour(travailleurs)]
		"marche":
			return "Menu « Nourriture » → %s. Posez-le sur la case qui brille : il sert les habitations à %d cases ou moins." % [b["marche"]["nom"], b["marche"]["rayon"]]
		"fiche":
			return "Sans rien en main, cliquez une habitation : sa fiche dit son niveau et ce qui lui manque pour monter. Puis « Suivant »."
		"evoluer":
			return "Attendez qu'une habitation devienne une « %s » (%d habitants). Ce qui lui manque s'affiche juste en dessous." % [DonneesMaisons.NOM_DU_NIVEAU["maison"], DonneesMaisons.HABITANTS_PAR_NIVEAU["maison"]]
		"vigiles":
			return "Menu « Sécurité » → %s. Posez-le sur la case qui brille, au milieu de la ville : il éteint les feux à %d cases ou moins." % [b["vigiles"]["nom"], b["vigiles"]["rayon"]]
		"quartiers":
			return "Pour plus tard : quand une habitation a %d habitations occupées ou plus autour d'elle (à %d cases ou moins), posez près d'elles des %s (menu « Santé »)." % [
				DonneesImprevus.VOISINES_POUR_UN_QUARTIER_DENSE, DonneesImprevus.DISTANCE_DU_QUARTIER, b["thermes"]["nom"]]
		"roi":
			return "Au mois %d de chaque année, dès l'an %d, le Roi prend une taxe en or : gardez-en de côté. Dès l'an %d, il donne aussi un ordre par an : une carte l'annonce en haut de l'écran, le panneau de droite suit votre avancée." % [
				DonneesEconomie.MOIS_DU_TRIBUT, DonneesEconomie.PREMIER_AN_DU_TRIBUT, DonneesDecrets.PREMIER_AN]
		"conseils":
			return "Le tutoriel est fini. Le score, à la fin de l'an %d : vos habitants, plus des points à chaque rang de la ville (Hameau, Village… : des seuils d'habitants) et à chaque étage du Colosse. Grandissez par petits morceaux : habitations et services ensemble. Le livre (en haut à droite) explique tout. « Terminer » vous ramène au menu : lancez une vraie partie avec « Jouer »." % DonneesScenario.AN_LIMITE
	return ""


## La partie « pourquoi » d'une étape ("" = pas de pourquoi).
static func pourquoi_de_l_etape(id: String) -> String:
	var b := DonneesBatiments.BATIMENTS
	var nuisances := DonneesBatiments.NUISANCES
	match id:
		"accueil":
			return "Tout se paie en or : vous en avez %d (en haut à gauche). Chaque bâtiment coûte à la pose, et certains coûtent aussi un peu chaque mois. Les impôts des habitants en rapportent." % DonneesBatiments.TRESOR_DE_DEPART
		"route":
			return "Le chemin, c'est la rue de la ville. Une habitation sans chemin à %d cases ou moins reste vide : personne ne vient y vivre." % DonneesMaisons.DISTANCE_MAX_AU_CHEMIN
		"maisons":
			return "C'est là que vivent les habitants. Deux mois plus tard, chaque habitation passe au niveau « %s » (%d habitants)." % [DonneesMaisons.NOM_DU_NIVEAU["tente"], DonneesMaisons.HABITANTS_PAR_NIVEAU["tente"]]
		"arrivee":
			return "Rien ne bouge tant que le temps est arrêté. Un mois dure %d secondes en vitesse normale." % roundi(DonneesTemps.DUREE_DUN_MOIS_MS / 1000.0)
		"eau":
			return "Sans eau, une habitation reste au niveau « %s » et la ville finit par s'énerver." % DonneesMaisons.NOM_DU_NIVEAU["tente"]
		"ble":
			return "Le potager fait pousser de la nourriture chaque mois, le grenier la garde (sans lui, la récolte est perdue). Trop près, ils empêchent les habitations de dépasser « %s »." % \
				DonneesMaisons.NOM_DU_NIVEAU[nuisances["ferme"]["niveau_max"]]
		"patience":
			return "Les habitants sont aussi vos travailleurs : sans assez d'habitants, un bâtiment reste à l'arrêt. Survolez le nombre d'habitants, en haut à gauche, pour voir les travailleurs."
		"marche":
			return "Le marché porte la nourriture du grenier jusqu'aux habitations. Collé à elles, il les bloque au niveau « %s »." % DonneesMaisons.NOM_DU_NIVEAU[nuisances["marche"]["niveau_max"]]
		"fiche":
			return "Chaque niveau demande un service de plus (eau, nourriture, religion…). La fiche est le meilleur moyen de savoir quoi construire ensuite."
		"evoluer":
			return "Une habitation qui monte loge plus d'habitants : plus d'impôts, plus de travailleurs, plus de score."
		"vigiles":
			return "Dès l'an %d, un bâtiment peut prendre feu, et la flamme gagne ses voisins. Le poste demande %d travailleurs." % [DonneesImprevus.DERNIERE_ANNEE_SANS_INCENDIE + 1, b["vigiles"]["travailleurs"]]
		"quartiers":
			return "Dans un quartier serré sans hygiène, la maladie peut vider d'un coup plusieurs habitations (une chance sur %d par mois et par habitation) : elles redeviennent des habitations vides. Un bandeau orange, en haut, prévient : cliquez-le pour les voir." % roundi(1.0 / DonneesImprevus.CHANCE_D_EPIDEMIE)
		"roi":
			return "Tenez l'ordre jusqu'au mois %d : le Roi vous donne une médaille. Le Colosse est sa grande statue, au bord de la carte : chaque médaille permet d'en bâtir un étage, et chaque étage rapporte des points et un petit bonus." % DonneesDecrets.MOIS_DU_JUGEMENT
	return ""


static func _etapes_par_id() -> Dictionary:
	var etapes := {}
	for e in DonneesTuto.ETAPES:
		etapes[e["id"]] = e
	return etapes


## Retour de testeur du 2026-11-24 (« je suis bloqué, je ne comprends pas pourquoi les habitations manquent de
## nourriture ») : pendant les étapes où l'on attend, ce qui avance et ce qui bloque, en direct. Lit l'état de la
## simulation (ReglesMaisons, ReglesMainDOeuvre), ne décide rien. [] pour les autres étapes.
static func ce_qui_manque(ville: Ville, id: String) -> Array[String]:
	var lignes: Array[String] = []
	match id:
		"arrivee":
			lignes.append("Les habitations sont encore vides : le temps doit tourner (bouton ▶ en haut à droite).")
		"patience":
			lignes.append("Travailleurs : %d sur les %d qu'il faut." % [
				ReglesMainDOeuvre.travailleurs_disponibles(ville), _travailleurs_du_ble()])
			for batiment in [DonneesBatiments.BATIMENT_FERME, DonneesBatiments.BATIMENT_GRENIER]:
				lignes.append(_etat_du_batiment(ville, batiment))
		"evoluer":
			lignes.append_array(_etat_de_la_meilleure_habitation(ville))
	return lignes


## « Potager : tourne », « Potager : à l'arrêt, il manque 4 travailleurs »…
static func _etat_du_batiment(ville: Ville, batiment: String) -> String:
	var nom := String(DonneesBatiments.BATIMENTS[batiment]["nom"])
	for c in ville.carte.cases:
		if c.batiment != batiment:
			continue
		if c.travailleurs_manquants > 0:
			return "%s : à l'arrêt, il manque %d travailleurs." % [nom, c.travailleurs_manquants]
		if c.est_a_l_arret():
			return "%s : à l'arrêt." % nom
		if c.age < 1:
			return "%s : il démarre au début du mois prochain." % nom
		return "%s : il tourne." % nom
	return "%s : pas encore posé." % nom


## L'habitation la plus avancée, et ce qui lui manque pour monter d'un niveau (comme sa fiche).
static func _etat_de_la_meilleure_habitation(ville: Ville) -> Array[String]:
	var lignes: Array[String] = []
	var meilleure: Dictionary = {}
	for m in ReglesMaisons.maisons_de_la_ville(ville):
		if meilleure.is_empty() or ReglesMaisons.rang_de((m["etat"] as EtatMaison).niveau) > ReglesMaisons.rang_de((meilleure["etat"] as EtatMaison).niveau):
			meilleure = m
	if meilleure.is_empty():
		return lignes
	var d: Variant = ReglesMaisons.diagnostic_de_la_maison(ville, meilleure["x"], meilleure["y"])
	if d == null or String(d["niveau_suivant"]) == "":
		return lignes
	lignes.append("Votre habitation la plus avancée (%s) :" % String(DonneesMaisons.NOM_DU_NIVEAU[d["niveau"]]))
	if d["route_exigee"] and not d["touche_une_route"]:
		lignes.append("• Chemin : non")
	for besoin in d["besoins"]:
		var etat := "oui"
		if not besoin["couvert"]:
			etat = "non"
			if besoin["arrete_par_le_grenier"]:
				etat = "non (grenier vide : il se remplit chaque mois si le potager tourne)"
			elif besoin["arrete_faute_de_travailleurs"]:
				etat = "non (à l'arrêt : pas assez de travailleurs)"
		lignes.append("• %s : %s" % [String(DonneesServices.NOM_DU_SERVICE[besoin["service"]]).capitalize(), etat])
	if d["bloquee_par"] != "":
		lignes.append("Bloquée : %s trop proche." % String(DonneesBatiments.BATIMENTS[d["bloquee_par"]]["nom"]).to_lower())
	elif d["prete_pour_monter"]:
		lignes.append("Tout y est : elle monte dans %d mois." % d["mois_avant_montee"])
	lignes.append("Nourriture au grenier : %d" % ville.ble)
	return lignes


## De quoi faire tourner le jardin et l'entrepôt.
static func _travailleurs_du_ble() -> int:
	var b := DonneesBatiments.BATIMENTS
	return int(b["ferme"]["travailleurs"]) + int(b["grenier"]["travailleurs"])


## Combien d'âmes pour tant de travailleurs (une partie seulement des âmes travaille).
static func _ames_pour(travailleurs: int) -> int:
	return ceili(travailleurs / DonneesEconomie.PART_DES_HABITANTS_QUI_TRAVAILLENT)
