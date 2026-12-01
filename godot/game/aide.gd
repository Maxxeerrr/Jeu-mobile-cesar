class_name Aide
extends Panel
## « Comment jouer », rangé en chapitres (2026-11-21, retour du premier testeur : un seul énorme bloc,
## personne ne le lit). À gauche, le sommaire ; à droite, une page courte à la fois.
##
## Il ne décide rien : il explique les règles au joueur. Tous les chiffres
## sont lus dans data/, pour que le texte suive tout seul si une valeur change
## dans REGLES.md.
##
## Son fond arrête la souris : on peut faire défiler une page sans toucher la
## carte dessous.

signal fermee
## Le joueur confirme qu'il veut recommencer à zéro.
signal nouvelle_partie_demandee
## Le joueur veut revoir le tutoriel du début.
signal tutoriel_demande

var _sommaire_defilement: ScrollContainer
var _sommaire: VBoxContainer
var _boutons_des_chapitres: Array[Bouton] = []
var _defilement: ScrollContainer
var _titre_du_chapitre: Label
var _texte: Label
var _bouton_fermer: Bouton
var _bouton_nouvelle_partie: Bouton
var _bouton_tutoriel: Bouton
var _bouton_son: Bouton
var _titre: Label
var _chapitres: Array[Dictionary] = []
## Le chapitre affiché (gardé d'une ouverture à l'autre).
var _chapitre: int = 0
## Largeur maximale de la fenêtre d'aide (au-delà, les lignes seraient trop longues à lire).
const LARGEUR_MAXIMALE: float = 720.0
## La colonne du sommaire.
const LARGEUR_DU_SOMMAIRE: float = 168.0
const HAUTEUR_D_UN_CHAPITRE: float = 18.0
## « Nouvelle partie » : la scène demande confirmation dans sa fenêtre (audit PC ; avant, un premier toucher armait
## le bouton et un second le validait).
var _nouvelle_partie_armee := false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	var style := ThemeHud.panneau(true)
	style.fond_haut = Color(Affichage.HUD_ENCRE, 0.98)
	style.fond_bas = Color(Affichage.HUD_ENCRE_PROFONDE, 0.98)
	add_theme_stylebox_override("panel", style)
	_titre = ThemeHud.texte(Affichage.TEXTE_HUD_TITRE, Affichage.HUD_TITRE)
	_titre.text = "Comment jouer"
	add_child(_titre)

	# Le sommaire : un bouton par chapitre.
	_chapitres = chapitres()
	_sommaire_defilement = ScrollContainer.new()
	_sommaire_defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(_sommaire_defilement)
	_sommaire = VBoxContainer.new()
	_sommaire.add_theme_constant_override("separation", 2)
	_sommaire.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sommaire_defilement.add_child(_sommaire)
	for i in _chapitres.size():
		var b := Bouton.new(String(_chapitres[i]["titre"]), choisir_le_chapitre.bind(i))
		b.custom_minimum_size = Vector2(0, HAUTEUR_D_UN_CHAPITRE)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		# Un peu plus petit que le texte de la page : tout le sommaire tient sans défiler.
		b.add_theme_font_size_override("font_size", Affichage.TEXTE_HUD_MIN)
		_sommaire.add_child(b)
		_boutons_des_chapitres.append(b)

	# La page : le défilement à la molette est géré ici (voir _gui_input).
	_defilement = ScrollContainer.new()
	_defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_defilement.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_defilement)
	var page := VBoxContainer.new()
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation", 8)
	_defilement.add_child(page)
	_titre_du_chapitre = ThemeHud.texte(Affichage.TEXTE_HUD_TITRE, Affichage.HUD_OR)
	page.add_child(_titre_du_chapitre)
	_texte = ThemeHud.texte(Affichage.TEXTE_HUD + 1, Affichage.HUD_TEXTE)
	_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texte.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.add_child(_texte)

	_bouton_fermer = Bouton.new("", cacher).en_rond("fermer")
	add_child(_bouton_fermer)

	_bouton_nouvelle_partie = Bouton.new("", _au_toucher_nouvelle_partie)
	add_child(_bouton_nouvelle_partie)

	_bouton_tutoriel = Bouton.new("Revoir le tutoriel", func() -> void: tutoriel_demande.emit())
	add_child(_bouton_tutoriel)

	# Couper ou remettre le son (les bruitages).
	_bouton_son = Bouton.new("", _basculer_le_son)
	add_child(_bouton_son)
	_ecrire_le_bouton_son()
	_desarmer()
	choisir_le_chapitre(0)

	visible = false


## Prend tout l'écran entre les deux barres, avec une petite marge.
func placer(zone: Rect2) -> void:
	var largeur := minf(zone.size.x - 16.0, LARGEUR_MAXIMALE)
	position = Vector2(zone.position.x + (zone.size.x - largeur) / 2.0, zone.position.y + 8.0).round()
	size = Vector2(largeur, zone.size.y - 16.0)
	_titre.position = Vector2(14, 8)
	_titre.size = Vector2(160, 22)
	var haut := 40.0
	_sommaire_defilement.position = Vector2(12, haut)
	_sommaire_defilement.size = Vector2(LARGEUR_DU_SOMMAIRE, size.y - haut - 12.0)
	var gauche := 12.0 + LARGEUR_DU_SOMMAIRE + 16.0
	_defilement.position = Vector2(gauche, haut)
	_defilement.size = Vector2(size.x - gauche - 14.0, size.y - haut - 12.0)
	_bouton_fermer.deplacer(size.x - 26, 8, 19, 19)
	var x := size.x - 26 - 8
	for b in [[_bouton_nouvelle_partie, 104.0], [_bouton_tutoriel, 118.0], [_bouton_son, 72.0]]:
		x -= b[1]
		(b[0] as Bouton).deplacer(x, 7, b[1], 21)
		x -= 5
	_ecrire_le_bouton_son()


## Montre le chapitre n (sommaire : le bouton du chapitre ouvert est marqué).
func choisir_le_chapitre(n: int) -> void:
	_chapitre = clampi(n, 0, _chapitres.size() - 1)
	_titre_du_chapitre.text = String(_chapitres[_chapitre]["titre"])
	_texte.text = String(_chapitres[_chapitre]["texte"])
	_defilement.scroll_vertical = 0
	for i in _boutons_des_chapitres.size():
		_boutons_des_chapitres[i].marquer_choisi(i == _chapitre)


## Le chapitre ouvert (pour les tests).
func chapitre_ouvert() -> String:
	return String(_chapitres[_chapitre]["titre"])


## Le son a pu changer ailleurs (écran titre).
func rafraichir_le_son() -> void:
	_ecrire_le_bouton_son()


func _basculer_le_son() -> void:
	if Sons.instance != null:
		Sons.instance.basculer()
	_ecrire_le_bouton_son()


func _ecrire_le_bouton_son() -> void:
	var coupe := Sons.instance != null and Sons.instance.coupe
	_bouton_son.text = "Son : non" if coupe else "Son : oui"


## Glisser la souris (bouton appuyé) fait défiler la page ; la molette aussi.
func _gui_input(evenement: InputEvent) -> void:
	if evenement is InputEventMouseMotion and (evenement as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_LEFT:
		_defilement.scroll_vertical -= int((evenement as InputEventMouseMotion).relative.y)
		accept_event()
	elif evenement is InputEventMouseButton and (evenement as InputEventMouseButton).pressed:
		var bouton := (evenement as InputEventMouseButton).button_index
		if bouton == MOUSE_BUTTON_WHEEL_UP or bouton == MOUSE_BUTTON_WHEEL_DOWN:
			_defilement.scroll_vertical += -40 if bouton == MOUSE_BUTTON_WHEEL_UP else 40
			accept_event()


func montrer() -> void:
	_defilement.scroll_vertical = 0
	_desarmer()
	visible = true


## Audit PC (2026-12-01) : plus de « Sûr ? Cliquer encore » sur le même bouton (habitude du téléphone) ; la scène
## ouvre la vraie fenêtre de confirmation, comme depuis le menu principal.
func _au_toucher_nouvelle_partie() -> void:
	nouvelle_partie_demandee.emit()


func _desarmer() -> void:
	_nouvelle_partie_armee = false
	_bouton_nouvelle_partie.text = "Nouvelle partie"
	_bouton_nouvelle_partie.marquer_choisi(false)


func cacher() -> void:
	_desarmer()
	if visible:
		visible = false
		fermee.emit()


## « Le but du jeu » : durée, score, paliers, décrets, sceaux et Colosse (REGLES.md, sections 15 et 17).
## Les chiffres viennent de data/.
static func texte_du_but_du_jeu() -> String:
	var sc := DonneesScenario
	var paliers: Array[String] = []
	for i in sc.PALIERS_D_AMES.size():
		paliers.append("%s (%s habitants)" % [sc.NOMS_DES_PALIERS[i], _milliers(sc.PALIERS_D_AMES[i])])
	var etages: Array[String] = []
	for i in DonneesColosse.COUTS_DES_ETAGES.size():
		etages.append("%d. %s, %s or : %s" % [i + 1, DonneesColosse.NOMS_DES_ETAGES[i],
				_milliers(DonneesColosse.COUTS_DES_ETAGES[i]), DonneesColosse.BONUS_EXPLIQUES[i]])
	return """VOTRE RÈGNE DURE %d ANS
EN BREF : posez des habitations et des services pour que des habitants s'y installent et montent de niveau. Dès l'an %d, le Roi donne chaque année un ordre : le tenir vous donne le droit de bâtir un étage de son Colosse. À la fin du règne, plus la ville est grande et plus le Colosse est haut, meilleur est votre score.

Il n'y a pas de victoire à un nombre d'habitants : la partie s'arrête à la fin de l'an %d, et vous cherchez le plus gros score.
Score = vos habitants à la fin + %s par rang atteint + %s par étage du Colosse bâti + %s par quartier illuminé.

LES RANGS DE LA VILLE
%s.
Un rang atteint reste acquis, même si la ville perd des habitants ensuite.

LES ORDRES DU ROI ET LES MÉDAILLES
De l'an %d à l'an %d, le Roi Sans-Tête donne un ordre chaque année : il est annoncé au mois %d et jugé au mois %d (le panneau des objectifs le montre, avec votre avancée).
Tenu : le Roi vous donne une médaille (elle vaut un étage du Colosse). Raté : il prend %d %% du trésor et la ville grogne (+%d de colère).

LE COLOSSE DU ROI
Chaque médaille permet de bâtir l'étage suivant de son Colosse, en payant en or quand vous le décidez (bouton dans le panneau des objectifs). Chaque étage donne un petit bonus pour toute la partie (prix en Normal) :
%s""" % [sc.AN_LIMITE, DonneesDecrets.PREMIER_AN, sc.AN_LIMITE, _milliers(sc.POINTS_PAR_PALIER), _milliers(sc.POINTS_PAR_ETAGE_DU_COLOSSE), _milliers(DonneesQuartiers.POINTS_PAR_QUARTIER),
		" ; ".join(paliers), DonneesDecrets.PREMIER_AN, DonneesDecrets.DERNIER_AN, DonneesDecrets.MOIS_D_ANNONCE,
		DonneesDecrets.MOIS_DU_JUGEMENT, roundi(DonneesDecrets.PENALITE_PART_DU_TRESOR * 100.0), DonneesDecrets.MECONTENTEMENT_D_UN_ECHEC,
		"
".join(etages)]


## Les chapitres de « Comment jouer », dans l'ordre du sommaire : [{ titre, texte }]. Les chiffres viennent de data/.
static func chapitres() -> Array[Dictionary]:
	var b := DonneesBatiments.BATIMENTS
	var eco := DonneesEconomie
	var imp := DonneesImprevus
	var b_nuisance := DonneesBatiments.NUISANCES
	var pourcent := _pourcent

	var liste: Array[Dictionary] = [
		{"titre": "Le but du jeu", "texte": texte_du_but_du_jeu()},

		{"titre": "Premiers pas", "texte": """Le bon ordre pour bien démarrer (le tutoriel le montre pas à pas) :
1. Un %s (menu Base).
2. Des habitations à %d cases ou moins du chemin. %d mois plus tard, des habitants s'y installent.
3. Un %s à %d cases ou moins des habitations.
4. Un %s et un %s, un peu à l'écart des habitations.
5. Un %s près des habitations, pour leur porter la nourriture.
6. Un %s au milieu de la ville, avant l'an %d.
7. Cliquez une habitation : sa fiche dit ce qui lui manque pour monter. Construisez ce qu'elle demande.

Grandissez par petits morceaux : habitations et services ensemble. Gardez toujours de l'or pour les frais et la taxe du Roi.""" % [
			b["route"]["nom"], DonneesMaisons.DISTANCE_MAX_AU_CHEMIN, DonneesMaisons.MOIS_POUR_MONTER_DUN_NIVEAU,
			b["puits"]["nom"], b["puits"]["rayon"], b["ferme"]["nom"], b["grenier"]["nom"], b["marche"]["nom"],
			b["vigiles"]["nom"], DonneesImprevus.DERNIERE_ANNEE_SANS_INCENDIE + 1]},

		{"titre": "Les mots du jeu", "texte": texte_des_mots()},

		{"titre": "Les habitations", "texte": texte_des_habitations()},

		{"titre": "Les travailleurs", "texte": """La moitié des habitants travaille (%d %%). Chaque bâtiment a besoin d'un nombre fixe de travailleurs (la fiche d'info le dit) ; sans eux, il est À L'ARRÊT et grisé : le potager ne produit plus, le service ne sert plus personne, les pompiers n'éteignent plus rien. Les frais restent dus.

Les travailleurs vont d'abord à la nourriture (potagers, greniers, marchés), puis à l'eau, aux pompiers, à l'hygiène, et enfin à la culture. Ils sont répartis au début de chaque mois.

Pour en avoir plus : faites grandir la ville avant de construire de grands bâtiments (arène, grande école…). Le panneau des objectifs (à droite) affiche « Travailleurs utilisés / disponibles ».

Il en manque ? Ouvrez la fiche d'un bâtiment moins utile et cliquez « Mettre en pause » : il ne sert plus, ses frais baissent de moitié, et ses travailleurs vont ailleurs dès le mois suivant. « Relancer » le remet en marche.""" % [roundi(eco.PART_DES_HABITANTS_QUI_TRAVAILLENT * 100.0)]},

		{"titre": "Construire", "texte": "Cliquez un bâtiment du menu du bas : un aperçu suit la souris sur la carte, vert si la case convient, rouge sinon (la raison s'affiche). Un clic pose le bâtiment ; il reste en main pour en poser un autre. Un clic droit (ou Échap) le repose.

Chemins et habitations : glissez avec le clic gauche pour tracer une ligne (chemins) ou un rectangle (habitations). Les cases vertes seront posées, les rouges sont ignorées (occupées, ou plus assez d'or). Le prix total est affiché ; relâchez pour tout poser. « Retour » défait tout le lot d'un coup, tant que le mois n'est pas fini.

Les bâtiments grisés, marqués d'un petit cadenas, s'ouvrent quand vos habitations montent de niveau (la bulle dit lequel).

Un rocher gêne ? Prenez « Démolir » et cliquez-le : il est déblayé pour " + str(DonneesCarte.COUT_DU_DEBLAIEMENT) + " or et la case devient constructible. « Retour » le remet.

Sans rien en main, passez la souris sur une case pour voir ce qu'il y a dessus, et cliquez (gauche ou droit) pour ouvrir sa fiche."},

		{"titre": "La taxe du Roi et la dette", "texte": """À partir de l'an %d, le Roi Sans-Tête prend chaque année, au mois %d, une taxe par habitant déclaré qui grossit avec les années (%s ; %d %% de moins une fois le %s du Colosse bâti). En haut, à côté de la date, le compte à rebours apparaît %d mois avant. Tout est aussi dans la fenêtre « Finances » (touche F).

Chaque bâtiment coûte aussi des frais tous les mois. Le trésor peut passer sous zéro, mais après %d mois d'affilée en dette, la partie est perdue.

Pour tenir : mettez de côté avant le mois %d, et n'empilez pas les bâtiments chers sans habitants pour payer.

La déclaration : le Roi ne voit rien, c'est vous qui déclarez vos habitants. Pendant le compte à rebours, choisissez votre déclaration dans la fenêtre « Finances ». « %s » : vous payez tout, aucun contrôle. « %s » : vous payez pour %d %% des habitants, %d %% de chance de contrôle. « %s » : %d %% des habitants, %d %% de chance de contrôle.
En cas de contrôle : vous payez la taxe complète, plus une amende de %d fois la somme cachée, et la colère monte de %d.""" % [
			eco.PREMIER_AN_DU_TRIBUT, eco.MOIS_DU_TRIBUT, taxe_selon_les_annees(),
			roundi(DonneesColosse.PART_DU_SACRIFICE_EN_MOINS * 100.0), DonneesColosse.NOMS_DES_ETAGES[DonneesColosse.ETAGE_SACRIFICE - 1].to_lower(),
			eco.MOIS_D_AVERTISSEMENT_DU_TRIBUT,
			eco.MOIS_DE_DETTE_AVANT_DEFAITE, eco.MOIS_DU_TRIBUT,
			eco.DECLARATION["honnete"]["nom"],
			eco.DECLARATION["arrangee"]["nom"], eco.DECLARATION["arrangee"]["part"], roundi(eco.DECLARATION["arrangee"]["controle"] * 100.0),
			eco.DECLARATION["truquee"]["nom"], eco.DECLARATION["truquee"]["part"], roundi(eco.DECLARATION["truquee"]["controle"] * 100.0),
			eco.AMENDE_PAR_OBOLE_CACHEE, eco.MECONTENTEMENT_DU_CONTROLE]},

		{"titre": "La colère", "texte": """La jauge monte chaque mois avec : la famine (+%d), l'impôt haut (+%d), un trésor négatif (+%d), chaque habitation sans eau (+%d, au plus +%d ; dans une grande ville, +1 seulement par %d %% des habitations sans eau), une taxe du Roi impayée (+%d).
Elle baisse de %d par mois s'il n'y a aucune de ces causes, et l'impôt bas la fait baisser de %d de plus.

À %d, les habitants refusent l'impôt. À %d, c'est la révolte : les bâtiments les plus chers sont détruits (%d au moins, %d %% des bâtiments dans une grande ville), puis la jauge retombe à %d.

Pour la calmer : passez l'impôt sur « Bas », amenez l'eau partout, apportez de la nourriture à la ville et gardez de quoi payer la taxe du Roi.""" % [
			eco.MECONTENTEMENT_FAMINE, eco.MECONTENTEMENT_DU_TAUX["haut"], eco.MECONTENTEMENT_TRESOR_NEGATIF,
			eco.MECONTENTEMENT_PAR_HABITATION_SANS_EAU, eco.MECONTENTEMENT_SANS_EAU_AU_PLUS, eco.POURCENT_SANS_EAU_PAR_POINT, eco.MECONTENTEMENT_TRIBUT_IMPAYE,
			-eco.MECONTENTEMENT_CALME, -eco.MECONTENTEMENT_DU_TAUX["bas"],
			eco.SEUIL_DE_REFUS_DE_L_IMPOT, eco.SEUIL_D_EMEUTE, eco.BATIMENTS_DETRUITS_PAR_EMEUTE, roundi(eco.PART_DETRUITE_PAR_EMEUTE * 100.0), eco.MECONTENTEMENT_APRES_EMEUTE]},

		{"titre": "Nourriture et famine", "texte": """Une part de nourriture nourrit %d habitants par mois. Sans grenier, la nourriture récoltée est perdue ; sans nourriture, les marchés ne servent personne et les habitations redescendent.
Après %d mois de famine d'affilée, %s des habitations sont abandonnées chaque mois.
Pour l'éviter : potagers + greniers + marchés, et surveillez la nourriture dans la barre du haut.

LA MAUVAISE RÉCOLTE
Au mois %d de chaque année, il y a %s de risque de mauvaise récolte : tous les potagers produisent %d fois moins pendant toute l'année.
Pour tenir : remplissez les greniers les bonnes années (%d de nourriture par grenier) et ayez quelques potagers de plus que le strict nécessaire.""" % [
			eco.HABITANTS_NOURRIS_PAR_UNITE, eco.MOIS_DE_FAMINE_TOLERES, pourcent.call(eco.PART_DES_HABITATIONS_ABANDONNEES),
			imp.MOIS_DE_LA_MAUVAISE_RECOLTE, pourcent.call(imp.CHANCE_DE_MAUVAISE_RECOLTE),
			imp.DIVISEUR_DE_MAUVAISE_RECOLTE, eco.CAPACITE_DUN_GRENIER]},

		{"titre": "Les incendies", "texte": """Pas d'incendie la 1re année. Ensuite, tout bâtiment peut prendre feu (%s par mois), sauf les chemins et les habitations vides. Le risque est divisé par %d à portée d'un point d'eau (puits, fontaine…) ou à %d cases du fleuve d'Oubli.

Un bâtiment en feu brûle d'une flamme violette, signalée par une petite flamme au-dessus de lui. Il brûle au début du mois suivant, et la flamme peut gagner ses 4 voisins.

Pour le sauver : posez un %s (menu Sécurité). Il éteint les feux dans un rayon de %d cases. Mieux : posez-en avant, au milieu des quartiers.

L'EFFONDREMENT
Au-delà de %d mois, un bâtiment est vieux : %s de risque par mois de s'effondrer (%d fois plus en dette). Avec un trésor négatif, même un bâtiment jeune risque de tomber (%s). Les chemins et les habitations ne s'effondrent pas.
Pour l'éviter : gardez un trésor positif, et reconstruisez les vieux bâtiments importants (la fiche d'info donne leur âge).""" % [
			pourcent.call(imp.CHANCE_DE_FEU), imp.DIVISEUR_DE_FEU_PRES_DE_L_EAU,
			imp.DISTANCE_DE_LA_RIVIERE_QUI_PROTEGE, String(b["vigiles"]["nom"]).to_lower(), b["vigiles"]["rayon"],
			imp.DUREE_DE_VIE_EN_MOIS, pourcent.call(imp.CHANCE_D_EFFONDREMENT_VIEUX),
			imp.MULTIPLICATEUR_D_EFFONDREMENT_EN_DETTE, pourcent.call(imp.CHANCE_D_EFFONDREMENT_JEUNE_EN_DETTE)]},

		{"titre": "La maladie", "texte": """Une habitation entourée d'au moins %d autres habitations occupées (à %d cases ou moins) et sans hygiène risque la maladie (%s par mois) : elle et toutes ses voisines sans hygiène, à %d cases ou moins, sont abandonnées d'un coup et redeviennent des habitations vides. C'est elle qui vide des quartiers entiers.

Le bandeau orange, en haut au centre, compte les habitations exposées ; un clic dessus les montre une à une.

Pour l'éviter : posez des %s (%d cases de portée) ou des %s (%d cases) dans les quartiers serrés. Une habitation qui a l'hygiène n'est jamais touchée.""" % [
			imp.VOISINES_POUR_UN_QUARTIER_DENSE, imp.DISTANCE_DU_QUARTIER, pourcent.call(imp.CHANCE_D_EPIDEMIE), imp.DISTANCE_DU_QUARTIER,
			String(b["thermes"]["nom"]).to_lower(), b["thermes"]["rayon"], String(b["bains"]["nom"]).to_lower(), b["bains"]["rayon"]]},

		{"titre": "Le Passeur", "texte": """Le Passeur rôde sur le fleuve d'Oubli. Dès l'an %d, chaque mois, il a %s de chance de maudire un bâtiment à %d cases ou moins de l'eau : un potager d'abord s'il y en a, sinon un autre bâtiment (pas les chemins ni les habitations). On le voit s'arrêter face à lui et le frapper de sa lanterne violette.

Le bâtiment maudit est à l'arrêt pendant %d mois : un potager ne récolte rien, un service ne sert plus personne. Ses travailleurs vont ailleurs, ses frais restent dus, puis il repart tout seul. Il n'y a rien à faire.

En échange, un potager qui touche le fleuve produit %d de nourriture au lieu de %d.

Pour tenir : ne mettez pas tous vos potagers ni tous vos services importants au bord de l'eau, et gardez de la nourriture d'avance au grenier.""" % [
			imp.DERNIERE_ANNEE_SANS_MALEDICTION + 1, pourcent.call(imp.CHANCE_DE_MALEDICTION), imp.DISTANCE_DE_LA_MALEDICTION,
			imp.MOIS_D_INONDATION, imp.PRODUCTION_DUNE_FERME_AU_BORD_DE_L_EAU, eco.PRODUCTION_DUNE_FERME]},

		{"titre": "L'écran", "texte": "En haut à gauche : or, habitants, nourriture (et leur variation du mois), puis la colère. La souris dessus donne le détail. « Finances » (touche F) : l'impôt, la taxe du Roi et le Colosse, jeu en pause.
En haut au milieu : la date et la vitesse. À droite : « Retour », objectifs, journal, aide, menu.

Dessous : les 2 alertes les plus graves (« +N » : toutes les autres). La souris dessus dit quoi faire, un clic montre l'endroit. « Reconstruire… » liste ce qui a été détruit, sorte par sorte.

Survolez ou cliquez une alerte : la carte montre où (goutte bleue = sans eau, croix violette = maladie, losange rouge = bâtiment détruit).

Les ordres et caprices du Roi arrivent sur un grand parchemin : le jeu attend que vous le fermiez.

À droite : les objectifs en bref ; « Tout voir » ouvre le détail. En bas à droite : les derniers événements (le journal les garde tous).

En bas à gauche : la carte en petit (un clic y déplace la vue) ; l'œil montre les besoins des maisons (vert : monte, ambre : il manque un besoin, rouge : redescend), et la touche V un service.

En bas : les catégories de bâtiments ; la souris sur un bâtiment dit ce qu'il apporte."},

		{"titre": "Souris et clavier", "texte": "Clic gauche : choisir, poser, ouvrir une fiche.
Clic droit : annuler (tracé, bâtiment en main, fiche, menu).
Déplacer la carte : glisser avec le clic droit ou le clic molette, ou les flèches, ou Z Q S D (W A S D sur un clavier anglais).
Zoomer : la molette (autour de la souris), ou + et -.
Espace : pause. 1 : vitesse ×1. 2 : vitesse ×2.
Ctrl+Z : « Retour ».
Échap : annuler ; s'il n'y a rien à annuler, ouvrir le menu.
Construire : B Base, N Nourriture, H Santé, C Culture, G Sécurité ; X (ou Suppr) Démolir.
F Finances, O Objectifs, J Journal, T Terres du Roi, V un service sur la carte, F1 cette aide.
F11 : plein écran."},

		{"titre": "Fin et sauvegarde", "texte": """La partie s'arrête à la fin de l'an %d, sur votre score. Vous pouvez alors « Continuer à jouer » (partie libre, le score ne bouge plus) ou recommencer pour faire mieux.
On peut perdre avant : le trésor reste négatif %d mois d'affilée, ou la ville se vide (moins de %d habitants pendant %d mois après avoir dépassé %d). Dans les deux cas, une alerte en haut compte les mois qui restent, et une carte vous prévient dès le premier mois.

LA SAUVEGARDE
Votre partie est sauvegardée toute seule, après chaque action et chaque mois, et reprise au prochain lancement. Le bouton « Nouvelle partie » (en haut de cette fiche, à cliquer deux fois) efface tout et recommence à zéro. « Revoir le tutoriel » lance la partie d'apprentissage (aussi dans le menu principal) : votre vraie partie est gardée.

Le bouton « Son » (en haut de cette fiche) coupe ou remet le son ; les volumes se règlent dans Menu > Options.

Le jeu est en pause pendant que vous lisez.""" % [
			DonneesScenario.AN_LIMITE, eco.MOIS_DE_DETTE_AVANT_DEFAITE, DonneesScenario.SEUIL_DE_VILLE_VIDE,
			DonneesScenario.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE, DonneesScenario.SEUIL_DE_VILLE_PEUPLEE]},
	]
	# Sans le retrait des « \r », un fichier enregistré sous Windows ajouterait des lignes vides.
	for chapitre in liste:
		chapitre["texte"] = String(chapitre["texte"]).replace("\r", "")
	# Session « jouable » (REGLES.md, section 21) : à la fin, pour garder la place des autres chapitres.
	liste.append({"titre": "Quartiers, ordres, difficulté", "texte": texte_de_la_session_jouable()})
	# Nuit 5 : les demandes du Roi (REGLES.md, 22).
	liste.append({"titre": "Les caprices du Roi", "texte": "Des ans %d à %d, au mois %d, le Roi a aussi un caprice : de nouveaux bâtiments, plus d'habitants, des réserves de nourriture, une ville plus calme, ou (si le trésor est riche) une offrande d'or qu'il prendra au verdict. Vous avez jusqu'à la fin du mois %d.\n\nTenu : +%s au score et −%d de colère. Raté : rien de grave, le Roi oublie.\n\nLe caprice en cours est dans le panneau des objectifs." % [
			DonneesDemandes.PREMIER_AN, DonneesDemandes.DERNIER_AN, DonneesDemandes.MOIS_D_ANNONCE, DonneesDemandes.MOIS_DU_VERDICT,
			Aide._milliers(DonneesDemandes.POINTS_D_UNE_DEMANDE_TENUE), DonneesDemandes.CALME_D_UNE_DEMANDE_TENUE]})
	# Nouvelles terres (REGLES.md, 23).
	var prix: Array[String] = []
	for p in DonneesTerres.PRIX_DES_TERRES:
		prix.append(Aide._milliers(p))
	liste.append({"titre": "Les terres du Roi", "texte": "Autour de la ville, quatre terres dorment sous la brume : on n'y bâtit pas.\n\nLe Roi les vend : une dès l'an %d, puis une de plus chaque année. Vous choisissez laquelle. La 1re coûte %s or, puis %s, %s et %s.\n\nUne terre achetée s'ouvre tout de suite : la ville peut grandir à nouveau.\n\nOù les acheter : la fenêtre Finances, ou la touche T." % [
			DonneesTerres.PREMIER_AN, prix[0], prix[1], prix[2], prix[3]]})
	return liste


## Le vocabulaire du jeu en mots simples (2026-11-22, retour du testeur : « termes trop compliqués »). Aucun mot
## nouveau : chaque terme de THEME_MORTS.md est dit en une phrase, avec le mot de tous les jours entre parenthèses.
static func texte_des_mots() -> String:
	var simples := {"eau": "l'eau", "nourriture": "la nourriture", "religion": "la religion", "divertissement": "les loisirs",
			"hygiene": "l'hygiène", "education": "l'école"}
	var besoins: Array[String] = []
	for service: String in DonneesServices.NOM_DU_SERVICE:
		besoins.append("• %s (%s) : %s" % [DonneesServices.NOM_DU_SERVICE[service], simples[service], ", ".join(batiments_du_service(service))])
	var niveaux: Array[String] = []
	for niveau: String in DonneesMaisons.NIVEAUX_MAISON:
		niveaux.append(String(DonneesMaisons.NOM_DU_NIVEAU[niveau]))
	return """L'ARGENT ET LES HABITANTS
• Or : l'argent du jeu.
• Habitant : il vit dans une habitation. La moitié des habitants travaille dans les bâtiments.
• Nourriture : un potager la cultive, un grenier la garde, un marché la porte aux habitations.

LES SIX BESOINS D'UNE HABITATION
%s

LES NIVEAUX D'UNE HABITATION
%s.

LE ROI SANS-TÊTE
• Taxe du Roi : l'or que le Roi prend chaque année dès l'an %d (par habitant déclaré : %s).
• Ordre du Roi : ce que le Roi demande chaque année dès l'an %d (bâtir tant de choses, ne pas en bâtir d'autres…). Tenu, il donne une médaille ; raté, il coûte une part du trésor.
• Médaille : gagnée pour un ordre tenu. Une médaille permet de bâtir un étage du Colosse.
• Colosse : la grande statue du Roi, en %d étages. Chaque étage rapporte des points et un petit bonus.
• Rang de la ville : un nombre d'habitants à atteindre (« Hameau »…). Il rapporte des points une fois atteint.

LES MALHEURS
• Incendie : un bâtiment brûle. Les pompiers l'éteignent.
• Maladie : elle vide d'un coup les quartiers serrés sans hygiène.
• Famine : quand il n'y a plus assez de nourriture.
• Malédiction du Passeur : un bâtiment près du fleuve s'arrête quelques mois.
• Effondrement : un bâtiment trop vieux (ou en dette) s'écroule.
• Révolte : quand la jauge de colère est pleine, des bâtiments sont détruits.""" % [
			"\n".join(besoins), " → ".join(niveaux), DonneesEconomie.PREMIER_AN_DU_TRIBUT, taxe_selon_les_annees(),
			DonneesDecrets.PREMIER_AN, DonneesColosse.COUTS_DES_ETAGES.size()]


## « Les habitations » : chaque niveau, ses âmes et ce qu'il demande en plus, puis le chemin, la montée,
## la descente et les nuisances (REGLES.md, sections 4 et 12.1). Tout vient de data/.
static func texte_des_habitations() -> String:
	var b := DonneesBatiments.BATIMENTS
	var b_nuisance := DonneesBatiments.NUISANCES
	var lignes: Array[String] = []
	var deja: Array = []
	for niveau: String in DonneesMaisons.NIVEAUX_MAISON:
		var en_plus: Array[String] = []
		if DonneesMaisons.ROUTE_EXIGEE[niveau] and not deja.has("chemin"):
			en_plus.append("un chemin à %d cases ou moins" % DonneesMaisons.DISTANCE_MAX_AU_CHEMIN)
			deja.append("chemin")
		for service: String in DonneesMaisons.SERVICES_EXIGES[niveau]:
			if not deja.has(service):
				en_plus.append("%s (%s)" % [DonneesServices.NOM_DU_SERVICE[service], ", ".join(batiments_du_service(service))])
				deja.append(service)
		var demande := "rien" if en_plus.is_empty() else ", ".join(en_plus)
		lignes.append("• %s, %d habitants : %s" % [DonneesMaisons.NOM_DU_NIVEAU[niveau], DonneesMaisons.HABITANTS_PAR_NIVEAU[niveau],
				demande if niveau == DonneesMaisons.NIVEAU_LE_PLUS_BAS else "+ " + demande])
	return """Vous posez une %s (menu Base) : elle commence vide, puis grandit niveau par niveau. Chaque niveau demande tout ce que demandait le précédent, plus :
%s

Un chemin compte s'il passe à %d cases ou moins, diagonales comprises (un carré de %d × %d autour de l'habitation).
Une habitation monte d'un niveau après %d mois avec tout ce qu'il faut. Si un service disparaît, elle redescend d'un niveau par mois.
Une habitation est pleine dès qu'elle atteint son niveau.

Le plus simple : cliquez une habitation. Sa fiche coche ce qu'elle a et dit ce qui lui manque. L'œil, en bas à gauche, colore toutes les maisons d'un coup.

LES NUISANCES
Un potager ou un grenier à %d cases ou moins d'une habitation l'empêche de dépasser « %s ». Un marché collé à une habitation (%d case) l'empêche de dépasser « %s ».
Pour des maisons et des palais : gardez les potagers et les greniers à l'écart, et posez le marché à 2 cases au moins (il nourrit jusqu'à %d cases).""" % [
		b["parcelle"]["nom"], "\n".join(lignes),
		DonneesMaisons.DISTANCE_MAX_AU_CHEMIN, DonneesMaisons.DISTANCE_MAX_AU_CHEMIN * 2 + 1, DonneesMaisons.DISTANCE_MAX_AU_CHEMIN * 2 + 1,
		DonneesMaisons.MOIS_POUR_MONTER_DUN_NIVEAU,
		b_nuisance["ferme"]["rayon"], DonneesMaisons.NOM_DU_NIVEAU[b_nuisance["ferme"]["niveau_max"]],
		b_nuisance["marche"]["rayon"], DonneesMaisons.NOM_DU_NIVEAU[b_nuisance["marche"]["niveau_max"]],
		b["marche"]["rayon"]]


## Les noms des bâtiments qui apportent ce service, dans l'ordre de data/.
static func batiments_du_service(service: String) -> Array[String]:
	var noms: Array[String] = []
	for id: String in DonneesBatiments.BATIMENTS:
		if DonneesBatiments.BATIMENTS[id]["service"] == service:
			noms.append(String(DonneesBatiments.BATIMENTS[id]["nom"]).to_lower())
	return noms


## Tout le texte d'un bloc (chapitres en capitales, dans l'ordre) : pour les tests et la version texte.
static func texte_de_l_aide() -> String:
	var morceaux: Array[String] = []
	for chapitre in chapitres():
		morceaux.append(String(chapitre["titre"]).to_upper())
		morceaux.append(String(chapitre["texte"]))
	return "\n\n".join(morceaux)


## Une chance (entre 0 et 1) écrite en pourcentage, à la française : « 1 % », « 0,5 % ».
static func _pourcent(chance: float) -> String:
	var valeur := chance * 100.0
	if is_equal_approx(valeur, roundf(valeur)):
		return "%d %%" % roundi(valeur)
	return ("%.1f %%" % valeur).replace(".", ",")


## Un nombre écrit avec une espace tous les trois chiffres, à la française : « 12 000 ».
static func _milliers(n: int) -> String:
	var texte := str(absi(n))
	var resultat := ""
	while texte.length() > 3:
		# Espace insécable : un nombre n'est jamais coupé en fin de ligne (« 93 910 »).
		resultat = " " + texte.substr(texte.length() - 3) + resultat
		texte = texte.substr(0, texte.length() - 3)
	return ("-" if n < 0 else "") + texte + resultat


## La taxe du Roi selon les années (REGLES.md, 21.4) : « 3 or les ans 2 à 4, 4 or les ans 5 à 7, 5 or les ans 8 à 10
## en Normal ». Lu dans data/.
static func taxe_selon_les_annees(difficulte: String = DonneesDifficulte.NORMAL) -> String:
	var taxes: Array = DonneesDifficulte.REGLAGES[difficulte]["taxe_par_habitant"]
	var bornes: Array[int] = [DonneesEconomie.PREMIER_AN_DU_TRIBUT]
	for dernier in DonneesDecrets.DERNIER_AN_DES_NIVEAUX:
		bornes.append(dernier + 1)
	bornes.append(DonneesScenario.AN_LIMITE + 1)
	var morceaux: Array[String] = []
	for i in taxes.size():
		morceaux.append("%s or les ans %d à %d" % [TableauDeBord._chiffre(float(taxes[i])), bornes[i], bornes[i + 1] - 1])
	return ", ".join(morceaux) + " en %s" % ReglesDifficulte.nom(difficulte)


## Session « jouable » (REGLES.md, section 21) : quartiers illuminés, ordres qui coûtent, grâce du Roi, difficultés.
## Les chiffres viennent de data/.
static func texte_de_la_session_jouable() -> String:
	var q := DonneesQuartiers
	var noms_des_difficultes: Array[String] = []
	for d in DonneesDifficulte.DIFFICULTES:
		noms_des_difficultes.append("« %s » : %s" % [DonneesDifficulte.NOMS[d], DonneesDifficulte.EXPLICATIONS[d]])
	return """QUARTIERS ILLUMINÉS
La carte est découpée en carrés de %d × %d cases. Quand toutes les maisons d'un carré (%d au moins) sont allumées (4 services ou plus) et mangent à leur faim, le quartier s'illumine : un rayon de lumière monte au-dessus de lui. Ses habitants paient %d %% d'impôt en plus, et il vaut %d points au score tant qu'il brille. Le panneau des objectifs dit ce qui manque au quartier le plus proche de s'illuminer.

ORDRES QUI COÛTENT
« Garder de l'or » : avoir au mois %d une réserve d'or (selon vos habitants et votre or de janvier), avant la taxe.
« Deuil » : démolir un temple, un autel ou un théâtre, sans en bâtir d'autre de l'année.

GRÂCE DU ROI
Si vous ne pouvez pas payer la taxe du Roi, il prend ce que vous avez et efface le reste, sans colère. Une fois par règne en « Normal ».

DIFFICULTÉ (choisie dans « Nouvelle partie »)
%s""" % [q.COTE, q.COTE, q.HABITATIONS_MINIMUM, roundi(q.BONUS_D_IMPOT * 100.0), q.POINTS_PAR_QUARTIER,
			DonneesDecrets.MOIS_DU_JUGEMENT, "
".join(noms_des_difficultes)]
