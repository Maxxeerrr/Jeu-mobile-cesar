class_name Tutoriel
extends Panel
## La bulle du tutoriel (session S12.1) : une étape à la fois, en haut à droite.
##
## Elle ne décide rien : la simulation (ReglesTuto) dit où on en est, la bulle
## l'écrit. Les chiffres des textes sont lus dans data/, pour qu'ils restent
## justes si une valeur change dans REGLES.md.
##
## - elle ne dépasse jamais la barre du bas (même quand un menu est ouvert) : le
##   texte défile (molette) quand il ne tient pas ;
## - « Réduire » la replie sur son titre, pour voir toute la carte pendant qu'on
##   construit. Elle se rouvre toute seule à chaque nouvelle étape.
##
## Depuis le 2026-11-21, le tutoriel se joue dans une partie à part (bouton « Tutoriel » du menu principal).

## Cliqué (ou Entrée) : « Suivant » (étapes de lecture seulement). Retour de testeur du 2026-11-24 : les étapes d'action n'ont
## plus de bouton « Passer l'étape » ; elles se valident seules quand c'est fait.
signal suivant_demande
## « Quitter le tutoriel », cliqué deux fois (audit du 2026-11-25 : un seul clic raté faisait tout perdre).
signal quitter_demande

const LARGEUR: float = 320.0
## Largeur de la languette quand la bulle est réduite (c'est son état de base).
const LARGEUR_REDUITE: float = 190.0
const MARGE_INTERNE: float = 10.0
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
## Premier clic sur « Quitter le tutoriel » : le bouton demande de confirmer, le second clic quitte.
var _quitter_arme := false
## Dernière étape : « Terminer » suffit, « Quitter » est caché (sinon le tuto fini compterait comme abandonné).
var _derniere_etape_du_tuto := false

const TEXTE_QUITTER: String = "Quitter le tutoriel"
const TEXTE_QUITTER_CONFIRMER: String = "Vraiment quitter ?"
const LARGEUR_BOUTON_SUIVANT: float = 130.0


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

	# Le défilement à la molette est géré ici (voir _gui_input).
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
	_bouton_quitter = Bouton.new(TEXTE_QUITTER, _clic_sur_quitter)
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
		_desarmer_quitter()

	var rang := ReglesTuto.progression(ville)
	_rang = rang
	_ecrire_le_titre(etape["id"])
	_texte.text = texte_de_l_etape(etape["id"])

	var fait := ReglesTuto.avancement(ville, etape)
	var lignes: Array[String] = []
	if fait.y > 0:
		lignes.append("Posées : %d / %d" % [fait.x, fait.y])
	lignes.append_array(ce_qui_manque(ville, etape["id"]))
	_avancement.text = insecable("\n".join(lignes))

	_avec_suivant = etape.get("manuelle", false)
	_derniere_etape_du_tuto = ville.tuto_etape == DonneesTuto.ETAPES.size() - 1
	_bouton_suivant.text = ("Terminer" if _derniere_etape_du_tuto else "Suivant") + " (Entrée)"

	visible = true
	_dimensionner()


## La languette réduite pulse tant que l'étape n'a pas été ouverte.
func _process(_delta: float) -> void:
	if visible and _replie and _a_lire:
		modulate.a = 0.65 + 0.35 * sin(Time.get_ticks_msec() / 1000.0 * 5.0)
	else:
		modulate.a = 1.0


## Entrée : comme un clic sur « Suivant », quand la bulle en montre un. Renvoie true si la touche a servi.
func suivant_au_clavier() -> bool:
	if not visible or _replie or not _avec_suivant:
		return false
	suivant_demande.emit()
	return true


## Premier clic : le bouton demande confirmation ; second clic : on quitte.
func _clic_sur_quitter() -> void:
	if _quitter_arme:
		_desarmer_quitter()
		quitter_demande.emit()
		return
	_quitter_arme = true
	_bouton_quitter.text = TEXTE_QUITTER_CONFIRMER


func _desarmer_quitter() -> void:
	_quitter_arme = false
	_bouton_quitter.text = TEXTE_QUITTER


## « Quitter » est-il proposé ? (Pour les tests.)
func propose_quitter() -> bool:
	return _bouton_quitter.visible


## « Quitter » attend-il le clic de confirmation ? (Pour les tests.)
func quitter_attend_confirmation() -> bool:
	return _quitter_arme


func _basculer_le_repli() -> void:
	_desarmer_quitter()
	_replie = not _replie
	if not _replie:
		_a_lire = false
	if _derniere_etape != "":
		_ecrire_le_titre(_derniere_etape)
	_dimensionner()


## Réduite : « Tuto 3/10 · cliquez » ; ouverte : le titre de l'étape.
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
	_bouton_quitter.visible = not _replie and not _derniere_etape_du_tuto
	if _replie:
		size = Vector2(largeur, HAUTEUR_TITRE + 2.0)
		return

	# La hauteur des lignes en direct, une fois coupées à la largeur de la bulle (avec un peu d'air sous la
	# dernière : avant, elle touchait le bouton).
	_avancement.size = Vector2(largeur_texte, 0.0)
	var hauteur_avancement := 0.0
	if _avancement.text != "":
		hauteur_avancement = _avancement.get_line_count() * (_avancement.get_line_height() + 2.0) + 6.0
		# Le texte se coupe à sa propre taille : on lui donne toute la hauteur (avant, le bas de la dernière ligne
		# était rogné).
		_avancement.size = Vector2(largeur_texte, hauteur_avancement)
	var fixe := HAUTEUR_TITRE + hauteur_avancement + 4.0 + HAUTEUR_BOUTON + MARGE_INTERNE
	var hauteur_possible := (_bas_max - 4.0) - (_haut + 4.0)

	# La hauteur du texte, une fois mis à la largeur voulue.
	_texte.size = Vector2.ZERO
	# + 8 : un peu d'air sous la dernière ligne (le défilement la rognait de quelques pixels).
	var hauteur_texte := _texte.get_combined_minimum_size().y + 8.0
	var hauteur_zone := clampf(hauteur_texte, 48.0, maxf(48.0, hauteur_possible - fixe))

	_defilement.position = Vector2(MARGE_INTERNE, HAUTEUR_TITRE)
	_defilement.size = Vector2(largeur_texte, hauteur_zone)
	var y_avancement := HAUTEUR_TITRE + hauteur_zone + 2.0
	_avancement.position = Vector2(MARGE_INTERNE, y_avancement)
	var y_boutons := y_avancement + hauteur_avancement + 4.0
	_bouton_suivant.deplacer(MARGE_INTERNE, y_boutons, LARGEUR_BOUTON_SUIVANT, HAUTEUR_BOUTON)
	_bouton_quitter.deplacer(LARGEUR - MARGE_INTERNE - 124, y_boutons, 124, HAUTEUR_BOUTON)
	size = Vector2(LARGEUR, y_boutons + HAUTEUR_BOUTON + MARGE_INTERNE)


## La molette fait défiler le texte. (Le glissé au doigt de la version téléphone est retiré : audit du 2026-11-25.)
func _gui_input(evenement: InputEvent) -> void:
	# Réduite, toute la languette est un bouton : un clic l'ouvre.
	if _replie and evenement is InputEventMouseButton:
		var clic := evenement as InputEventMouseButton
		if clic.button_index == MOUSE_BUTTON_LEFT and not clic.pressed:
			_basculer_le_repli()
		accept_event()
		return
	if evenement is InputEventMouseButton and (evenement as InputEventMouseButton).pressed:
		var bouton := (evenement as InputEventMouseButton).button_index
		if bouton == MOUSE_BUTTON_WHEEL_UP or bouton == MOUSE_BUTTON_WHEEL_DOWN:
			_defilement.scroll_vertical += -30 if bouton == MOUSE_BUTTON_WHEEL_UP else 30
			accept_event()


## L'étape « La barre du haut » fait briller ce dont elle parle (or, habitants, nourriture, impôt, colère).
static func montre_la_barre_du_haut(id: String) -> bool:
	return id == "barre"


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
		"barre": return "La barre du haut"
		"camera": return "La vue"
		"route": return "Le chemin"
		"maisons": return "Les habitations"
		"arrivee": return "Le temps"
		"eau": return "L'eau"
		"ble": return "La nourriture"
		"patience": return "Les travailleurs"
		"marche": return "Le marché"
		"fiche": return "La fiche"
		"evoluer": return "Grandir"
		"vigiles": return "Le feu"
		"quartiers": return "La maladie"
		"roi": return "Le Roi"
		"terres": return "Les terres du Roi"
		"illumines": return "Les quartiers illuminés"
		"conseils": return "À vous de jouer"
	return id


## Ce qu'on demande au joueur dans cette étape : l'action, puis « Pourquoi ? » en une phrase. Retour de
## testeur du 2026-11-24 (« trop complexe, coupé par endroits ») : des phrases courtes, des mots simples, et des
## espaces insécables pour qu'un nom (« Petite maison ») ou un chiffre ne soit jamais coupé en fin de ligne.
## Les chiffres viennent de data/.
static func texte_de_l_etape(id: String) -> String:
	var faire := action_de_l_etape(id)
	var raison := pourquoi_de_l_etape(id)
	return insecable(faire if raison == "" else "%s\nPourquoi ? %s" % [faire, raison])


## Colle les guillemets à leur mot et un chiffre au mot qui le suit (espace insécable).
static func insecable(texte: String) -> String:
	var t := texte.replace("« ", "«\u00a0").replace(" »", "\u00a0»").replace(" :", "\u00a0:").replace(" ?", "\u00a0?").replace(" !", "\u00a0!")
	# Un nom entre guillemets reste d'un seul tenant (\u00ab Petite maison \u00bb), comme le nom d'un b\u00e2timent (Poste de pompiers).
	for nom in RegEx.create_from_string("\u00ab[^\u00bb]*\u00bb").search_all(t):
		t = t.replace(nom.get_string(), nom.get_string().replace(" ", "\u00a0"))
	for id: String in DonneesBatiments.BATIMENTS:
		var nom_du_batiment := String(DonneesBatiments.BATIMENTS[id]["nom"])
		if nom_du_batiment.contains(" "):
			t = t.replace(nom_du_batiment, nom_du_batiment.replace(" ", "\u00a0"))
	var chiffre := RegEx.create_from_string("(\\d) ")
	return chiffre.sub(t, "$1\u00a0", true)


## La partie « que faire » d'une étape.
## Demande de Max (28/11) : des mots très simples, des phrases courtes, une seule chose par phrase.
static func action_de_l_etape(id: String) -> String:
	var b := DonneesBatiments.BATIMENTS
	var etapes := _etapes_par_id()
	match id:
		"accueil":
			return "Vous avez %d ans pour bâtir une ville. Le but : y faire vivre le plus d'habitants possible." % DonneesScenario.AN_LIMITE
		"barre":
			return "En haut à gauche : votre or (%s au début), vos habitants et votre nourriture. Au milieu : la colère de la ville." % Aide._milliers(DonneesBatiments.TRESOR_DE_DEPART)
		"camera":
			return "Pour bouger la vue : gardez le clic droit appuyé, ou utilisez les flèches (ou Z, Q, S, D). Pour zoomer : la molette."
		"route":
			return "Ouvrez le menu « Base » et choisissez %s. Posez-le sur les %d cases qui brillent : gardez le clic gauche appuyé et glissez." % [b["route"]["nom"], etapes["route"]["nombre"]]
		"maisons":
			return "Ouvrez le menu « Base » et choisissez %s. Posez-la sur les %d cases qui brillent." % [b["parcelle"]["nom"], etapes["maisons"]["nombre"]]
		"arrivee":
			return "Lancez le temps avec le bouton ▶, en haut à droite. Le bouton d'à côté va deux fois plus vite. Attendez les premiers habitants."
		"eau":
			return "Ouvrez le menu « Santé » et choisissez %s. Posez-le sur la case qui brille." % b["puits"]["nom"]
		"ble":
			return "Ouvrez le menu « Nourriture ». Posez un %s, puis un %s, sur les cases qui brillent." % [b["ferme"]["nom"], b["grenier"]["nom"]]
		"patience":
			var travailleurs := _travailleurs_du_ble()
			return "Attendez que le potager et le grenier se mettent en marche. Il leur faut %d travailleurs, donc %d habitants." % [travailleurs, _ames_pour(travailleurs)]
		"marche":
			return "Ouvrez le menu « Nourriture » et choisissez %s. Posez-le sur la case qui brille." % b["marche"]["nom"]
		"fiche":
			return "Sans bâtiment choisi, cliquez sur une habitation. Sa fiche s'ouvre : elle dit ce qui lui manque."
		"evoluer":
			return "Attendez qu'une habitation devienne une « %s ». Ce qui lui manque s'affiche ici." % DonneesMaisons.NOM_DU_NIVEAU["maison"]
		"vigiles":
			return "Ouvrez le menu « Sécurité » et choisissez %s. Posez-le sur la case qui brille." % b["vigiles"]["nom"]
		"quartiers":
			return "Plus tard : si %d habitations ou plus sont serrées autour d'une habitation, posez des %s juste à côté (menu « Santé »)." % [
				DonneesImprevus.VOISINES_POUR_UN_QUARTIER_DENSE, b["thermes"]["nom"]]
		"roi":
			return "Dès l'an %d, au mois %d, le Roi prend de l'or : c'est la taxe. Elle augmente avec les années. Gardez de l'or de côté. Chaque année, le Roi donne aussi un ordre, puis un caprice. Ils arrivent sur un parchemin : le jeu attend que vous le lisiez." % [
				DonneesEconomie.PREMIER_AN_DU_TRIBUT, DonneesEconomie.MOIS_DU_TRIBUT]
		"terres":
			return "Plus tard : autour de la ville, la brume cache %d terres. On n'y bâtit pas. Dès l'an %d, le Roi en vend une chaque année. Touche T pour les voir." % [
				DonneesTerres.TERRES.size(), DonneesTerres.PREMIER_AN]
		"illumines":
			return "Plus tard : une habitation qui a %d services près d'elle (eau, nourriture, %s…) s'allume. Si un carré de %d × %d cases a au moins %d habitations, toutes allumées, ce carré brille : c'est un quartier illuminé." % [
				DonneesMaisons.SERVICES_POUR_UNE_MAISON_ALLUMEE, String(b["temple"]["nom"]).to_lower(), DonneesQuartiers.COTE, DonneesQuartiers.COTE,
				DonneesQuartiers.HABITATIONS_MINIMUM]
		"conseils":
			return "Bravo, le tutoriel est fini ! Dans le menu, cliquez « Jouer ». Pour commencer, choisissez « %s » : c'est plus facile. Ensuite, suivez les « Premiers pas », à droite de l'écran." % DonneesDifficulte.NOMS[DonneesDifficulte.DOUX]
	return ""


## La partie « pourquoi » d'une étape ("" = pas de pourquoi).
static func pourquoi_de_l_etape(id: String) -> String:
	match id:
		"accueil":
			return "Plus votre ville a d'habitants, plus votre score monte."
		"barre":
			return "Tout coûte de l'or. Si la colère est trop forte, la ville se révolte. Le bouton « Finances » (la balance) ouvre l'impôt, la taxe du Roi et le Colosse."
		"route":
			return "Les habitants ne viennent vivre que près d'un chemin."
		"maisons":
			return "C'est là que les habitants vont vivre."
		"arrivee":
			return "Quand le temps est arrêté, rien ne bouge."
		"eau":
			return "Sans eau, une habitation ne peut pas grandir."
		"ble":
			return "Le potager fait pousser la nourriture. Le grenier la garde."
		"patience":
			return "Vos habitants sont aussi vos travailleurs."
		"marche":
			return "Le marché apporte la nourriture aux habitations."
		"fiche":
			return "C'est le meilleur moyen de savoir quoi construire."
		"evoluer":
			return "Une habitation plus grande accueille plus d'habitants."
		"vigiles":
			return "Dès l'an %d, le feu peut prendre. Les pompiers éteignent le feu autour d'eux." % (DonneesImprevus.DERNIERE_ANNEE_SANS_INCENDIE + 1)
		"quartiers":
			return "Sinon, une maladie peut vider ces habitations. Un bandeau orange, en haut de l'écran, vous prévient."
		"roi":
			return "Un ordre réussi donne une médaille. Avec une médaille, vous bâtissez un étage du Colosse, la statue du Roi. Chaque étage donne des points. En « %s », si vous n'avez pas assez d'or pour la taxe, le Roi l'annule %s." % [DonneesDifficulte.NOMS[DonneesDifficulte.NORMAL], _fois(int(DonneesDifficulte.REGLAGES[DonneesDifficulte.NORMAL]["graces_du_roi"]))]
		"terres":
			return "Quand votre ville est pleine, une terre achetée lui donne de la place pour grandir."
		"illumines":
			return "Un quartier illuminé rapporte plus d'or et %d points. La touche V montre où il manque un service." % [DonneesQuartiers.POINTS_PAR_QUARTIER]
		"conseils":
			return "Votre score : vos habitants, plus des points pour le rang de la ville, les étages du Colosse et les quartiers illuminés."
	return ""


## « une fois », « 2 fois »…
static func _fois(n: int) -> String:
	return "une fois" if n == 1 else "%d fois" % n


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
			lignes.append("Le temps doit tourner : bouton ▶ en haut à droite.")
		"patience":
			lignes.append("Travailleurs : %d (il en faut %d)" % [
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
			return "%s : à l'arrêt (il manque %d travailleurs)" % [nom, c.travailleurs_manquants]
		if c.est_a_l_arret():
			return "%s : à l'arrêt" % nom
		if c.age < 1:
			return "%s : démarre le mois prochain" % nom
		return "%s : en marche" % nom
	return "%s : pas encore posé" % nom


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
	lignes.append("Votre plus grande habitation (%s) :" % String(DonneesMaisons.NOM_DU_NIVEAU[d["niveau"]]))
	if d["route_exigee"] and not d["touche_une_route"]:
		lignes.append("• Chemin : non")
	for besoin in d["besoins"]:
		var etat := "oui"
		if not besoin["couvert"]:
			etat = "non"
			if besoin["arrete_par_le_grenier"]:
				etat = "non (grenier vide)"
			elif besoin["arrete_faute_de_travailleurs"]:
				etat = "non (pas assez de travailleurs)"
		lignes.append("• %s : %s" % [String(DonneesServices.NOM_DU_SERVICE[besoin["service"]]).capitalize(), etat])
	if d["bloquee_par"] != "":
		lignes.append("Bloquée : %s trop proche" % String(DonneesBatiments.BATIMENTS[d["bloquee_par"]]["nom"]).to_lower())
	elif d["prete_pour_monter"]:
		lignes.append("Tout y est : elle grandit dans %d mois." % d["mois_avant_montee"])
	lignes.append("Grenier : %d de nourriture" % ville.ble)
	return lignes


## De quoi faire tourner le jardin et l'entrepôt.
static func _travailleurs_du_ble() -> int:
	var b := DonneesBatiments.BATIMENTS
	return int(b["ferme"]["travailleurs"]) + int(b["grenier"]["travailleurs"])


## Combien d'âmes pour tant de travailleurs (une partie seulement des âmes travaille).
static func _ames_pour(travailleurs: int) -> int:
	return ceili(travailleurs / DonneesEconomie.PART_DES_HABITANTS_QUI_TRAVAILLENT)
