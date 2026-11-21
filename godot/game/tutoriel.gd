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

## Touché : « Suivant » (étapes d'information) ou « Passer l'étape » (les autres).
signal suivant_demande
## Touché : « Quitter le tutoriel ».
signal quitter_demande

const LARGEUR: float = 250.0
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
## Réduite de base : une petite languette, que le joueur touche pour lire.
var _replie := true
var _derniere_etape: String = ""
var _rang := Vector2i.ZERO
## Une étape nouvelle n'a pas encore été lue : la languette clignote doucement.
var _a_lire := true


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

	var rang := ReglesTuto.progression(ville)
	_rang = rang
	_ecrire_le_titre(etape["id"])
	_texte.text = texte_de_l_etape(etape["id"])

	var fait := ReglesTuto.avancement(ville, etape)
	_avancement.text = "Posés : %d / %d" % [fait.x, fait.y] if fait.y > 0 else ""

	if etape.get("manuelle", false):
		_bouton_suivant.text = "Terminer" if ville.tuto_etape == DonneesTuto.ETAPES.size() - 1 else "Suivant"
	else:
		_bouton_suivant.text = "Passer l'étape"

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
	_bouton_suivant.visible = not _replie
	_bouton_quitter.visible = not _replie
	if _replie:
		size = Vector2(largeur, HAUTEUR_TITRE + 2.0)
		return

	var hauteur_avancement := 16.0 if _avancement.text != "" else 0.0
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
		"route": return "Le chemin"
		"maisons": return "Les habitations"
		"eau": return "L'oubli"
		"ble": return "Les offrandes"
		"patience": return "Patience"
		"marche": return "Le marché"
		"vigiles": return "Les gardiens"
		"evoluer": return "Faire grandir une habitation"
		"quartiers": return "Les quartiers serrés"
		"conseils": return "Pour la suite"
	return id


## Ce qu'on demande au joueur dans cette étape. Les chiffres viennent de data/.
static func texte_de_l_etape(id: String) -> String:
	var b := DonneesBatiments.BATIMENTS
	var eco := DonneesEconomie
	var tente: int = DonneesMaisons.HABITANTS_PAR_NIVEAU["tente"]
	var etapes := {}
	for e in DonneesTuto.ETAPES:
		etapes[e["id"]] = e

	# De quoi faire tourner la ferme et le grenier : la moitié des habitants travaille.
	var travailleurs_du_ble: int = int(b["ferme"]["travailleurs"]) + int(b["grenier"]["travailleurs"])
	var habitants_du_ble := ceili(travailleurs_du_ble / eco.PART_DES_HABITANTS_QUI_TRAVAILLENT)
	var maisons_du_ble := ceili(habitants_du_ble / float(tente))

	match id:
		"accueil":
			return "Votre règne dure %d ans. Le but : finir avec le plus gros score possible (vos âmes, les paliers de la ville et les étages du Colosse du Roi). Vous partez de rien : %d oboles. Voici, pas à pas, comment bien commencer. Le jeu est en pause tant que vous n'avez pas posé le chemin." % [DonneesScenario.AN_LIMITE, DonneesBatiments.TRESOR_DE_DEPART]
		"route":
			return "Menu « Base » → Chemin d'ombre : posez %d cases de chemin, en ligne. Astuce : glissez avec le clic gauche sur la carte pour en poser plusieurs d'un coup. Une habitation ne peut grandir que si un chemin passe à %d cases ou moins (diagonales comprises)." % [etapes["route"]["nombre"], DonneesMaisons.DISTANCE_MAX_AU_CHEMIN]
		"maisons":
			return "Menu « Base » → Habitation : posez %d habitations près du chemin (un glissé avec le clic gauche en pose tout un rectangle). Deux mois plus tard, chacune devient un abri de brume de %d âmes. Les âmes sont aussi vos travailleurs : sans eux, vos bâtiments restent à l'arrêt (grisés). Relancez le temps avec ×1 ou ×2 quand vous voulez." % [etapes["maisons"]["nombre"], tente]
		"eau":
			return "Menu « Santé » → Puits d'oubli : posez un puits à %d cases au plus des habitations. Sans oubli, une habitation ne dépasse pas le niveau abri de brume, et la ville finit par s'énerver." % b["puits"]["rayon"]
		"ble":
			return "Menu « Vivres » : posez un Jardin d'asphodèles et un Entrepôt d'offrandes (sans entrepôt, la récolte est perdue). Gardez-les à 3 cases au moins des habitations (trop près, elles ne montent pas au-dessus de « Tombe-maison »), mais pas trop loin pour que les gardiens les protègent. Bord du fleuve : le jardin produit %d offrandes au lieu de %d." % [DonneesImprevus.PRODUCTION_DUNE_FERME_AU_BORD_DE_L_EAU, eco.PRODUCTION_DUNE_FERME]
		"patience":
			return "Le jardin et l'entrepôt demandent %d travailleurs : il faut %d âmes, soit au moins %d abris de brume. Le temps tourne en ×2 : survolez vos âmes, en haut à gauche, pour voir les travailleurs. Quand ils fonctionnent (plus grisés), l'étape se valide toute seule." % [travailleurs_du_ble, habitants_du_ble, maisons_du_ble]
		"marche":
			return "Menu « Vivres » → Marché des oboles : il apporte les offrandes aux habitations à %d cases ou moins. Posez-le à 2 cases au moins des habitations (collé, il les bloque au niveau « Caveau »). Il demande %d travailleurs." % [b["marche"]["rayon"], b["marche"]["travailleurs"]]
		"vigiles":
			return "Pas de flamme errante la 1re année : rien ne presse, mais prévoyez-le avant l'an 2. Ensuite un bâtiment peut prendre feu : s'il brûle, la flamme gagne ses voisins et ravage une rue entière. Menu « Sécurité » → Poste des gardiens (%d travailleurs) : il éteint les feux à %d cases. Posez-le au milieu de ce qui compte (habitations, jardin, entrepôt)." % [b["vigiles"]["travailleurs"], b["vigiles"]["rayon"]]
		"evoluer":
			return "Cliquez une habitation (sans rien en main) : sa fiche dit ce qui lui manque pour monter. Avec chemin, oubli et offrandes, elle devient une « Tombe-maison » (%d âmes). Attendez qu'une habitation atteigne ce niveau, c'est votre première évolution." % DonneesMaisons.HABITANTS_PAR_NIVEAU["maison"]
		"quartiers":
			var imp := DonneesImprevus
			return "Attention quand la ville grandit : une habitation entourée d'au moins %d habitations occupées (à %d cases ou moins) est dans un quartier serré. Sans purification à portée, la contagion d'oubli peut y frapper (chaque mois, une chance sur %d par habitation) et vider d'un coup l'habitation et toutes ses voisines : elles redeviennent des habitations vides. Pour l'éviter : menu « Santé » → %s (%d cases de portée) ou, plus tard, %s (%d cases). Un bandeau orange, au centre en haut, prévient quand des habitations sont exposées : cliquez-le pour les voir." % [
				imp.VOISINES_POUR_UN_QUARTIER_DENSE, imp.DISTANCE_DU_QUARTIER, roundi(1.0 / imp.CHANCE_D_EPIDEMIE),
				b["thermes"]["nom"], b["thermes"]["rayon"], b["bains"]["nom"], b["bains"]["rayon"]]
		"conseils":
			return "Bravo ! Pour la suite : 1) gardez toujours de l'argent pour l'entretien, et pour le sacrifice au Roi Sans-Tête (mois %d de l'an %d) ; 2) agrandissez par petits morceaux, habitations et services ensemble ; 3) un bâtiment à l'arrêt ? il manque des âmes ; 4) dès l'an %d, le Roi impose un décret par an : tenez-le jusqu'au mois %d et il appose un sceau ; chaque sceau permet de bâtir un étage de son Colosse (et chaque étage donne un petit bonus) ; 5) le livre (en haut à droite) explique tout ; la jauge du haut montre le mécontentement, le bandeau du centre les dangers en cours (un clic montre où), le panneau de droite le décret et le score. La partie s'arrête à la fin de l'an %d : faites le plus gros score !" % [
				eco.MOIS_DU_TRIBUT, eco.PREMIER_AN_DU_TRIBUT, DonneesDecrets.PREMIER_AN, DonneesDecrets.MOIS_DU_JUGEMENT, DonneesScenario.AN_LIMITE]
	return ""
