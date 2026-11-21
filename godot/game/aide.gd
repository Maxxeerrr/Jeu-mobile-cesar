class_name Aide
extends Panel
## Le mini tuto « Que faire quand… » : flamme errante, troubles, débordement, disette…
##
## Il ne décide rien : il explique les règles au joueur. Tous les chiffres
## sont lus dans data/, pour que le texte suive tout seul si une valeur change
## dans REGLES.md.
##
## Son fond arrête le doigt : on peut faire défiler le texte sans toucher la
## carte dessous.

signal fermee
## Le joueur confirme qu'il veut recommencer à zéro.
signal nouvelle_partie_demandee
## Le joueur veut revoir le tutoriel du début.
signal tutoriel_demande

var _defilement: ScrollContainer
var _texte: Label
var _bouton_fermer: Bouton
var _bouton_nouvelle_partie: Bouton
var _bouton_tutoriel: Bouton
var _bouton_son: Bouton
var _titre: Label
## Largeur maximale de la fenêtre d'aide (au-delà, les lignes seraient trop longues à lire).
const LARGEUR_MAXIMALE: float = 600.0
## « Nouvelle partie » demande une confirmation : un premier toucher arme le
## bouton, un second le valide (on perd sinon toute la ville sans le vouloir).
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

	# Le défilement au doigt est géré ici (voir _gui_input) : celui de Godot
	# ne marche qu'au doigt sur téléphone, pas à la souris sur PC.
	_defilement = ScrollContainer.new()
	_defilement.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_defilement.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_defilement)

	_texte = ThemeHud.texte(Affichage.TEXTE_HUD + 1, Affichage.HUD_TEXTE)
	_texte.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texte.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_texte.text = texte_de_l_aide()
	_defilement.add_child(_texte)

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

	visible = false


## Prend tout l'écran entre les deux barres, avec une petite marge.
func placer(zone: Rect2) -> void:
	var largeur := minf(zone.size.x - 16.0, LARGEUR_MAXIMALE)
	position = Vector2(zone.position.x + (zone.size.x - largeur) / 2.0, zone.position.y + 8.0).round()
	size = Vector2(largeur, zone.size.y - 16.0)
	_titre.position = Vector2(14, 8)
	_titre.size = Vector2(160, 22)
	_defilement.position = Vector2(16, 40)
	_defilement.size = size - Vector2(16 + 14, 40 + 12)
	_bouton_fermer.deplacer(size.x - 26, 8, 19, 19)
	var x := size.x - 26 - 8
	for b in [[_bouton_nouvelle_partie, 104.0], [_bouton_tutoriel, 118.0], [_bouton_son, 72.0]]:
		x -= b[1]
		(b[0] as Bouton).deplacer(x, 7, b[1], 21)
		x -= 5
	_ecrire_le_bouton_son()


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


## Glisser le doigt (ou la souris, bouton appuyé) fait défiler le texte ;
## la molette aussi.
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


func _au_toucher_nouvelle_partie() -> void:
	if _nouvelle_partie_armee:
		_desarmer()
		nouvelle_partie_demandee.emit()
	else:
		_nouvelle_partie_armee = true
		_bouton_nouvelle_partie.text = "Sûr ? Cliquer encore"
		_bouton_nouvelle_partie.marquer_choisi(true)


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
		paliers.append("%s (%s âmes)" % [sc.NOMS_DES_PALIERS[i], _milliers(sc.PALIERS_D_AMES[i])])
	var etages: Array[String] = []
	for i in DonneesColosse.COUTS_DES_ETAGES.size():
		etages.append("%d. %s, %s oboles : %s" % [i + 1, DonneesColosse.NOMS_DES_ETAGES[i],
				_milliers(DonneesColosse.COUTS_DES_ETAGES[i]), DonneesColosse.BONUS_EXPLIQUES[i]])
	return """VOTRE RÈGNE DURE %d ANS
Il n'y a pas de victoire à un nombre d'âmes : la partie s'arrête à la fin de l'an %d, et vous cherchez le plus gros score.
Score = vos âmes à la fin + %s par palier atteint + %s par étage du Colosse bâti.

LES PALIERS DE LA VILLE
%s.
Un palier atteint reste acquis, même si la ville perd des âmes ensuite.

LES DÉCRETS DU ROI ET LES SCEAUX
De l'an %d à l'an %d, le Roi Sans-Tête impose un décret chaque année : il est annoncé au mois %d et jugé au mois %d (le panneau des objectifs le montre, avec votre avancée).
Tenu : le Roi appose un sceau. Raté : il prend %d %% du trésor et la ville grogne (+%d de mécontentement).

LE COLOSSE DU ROI
Chaque sceau permet de bâtir l'étage suivant de son Colosse, en payant ses oboles quand vous le décidez (bouton dans le panneau des objectifs). Chaque étage donne un petit bonus pour toute la partie :
%s""" % [sc.AN_LIMITE, sc.AN_LIMITE, _milliers(sc.POINTS_PAR_PALIER), _milliers(sc.POINTS_PAR_ETAGE_DU_COLOSSE),
		" ; ".join(paliers), DonneesDecrets.PREMIER_AN, DonneesDecrets.DERNIER_AN, DonneesDecrets.MOIS_D_ANNONCE,
		DonneesDecrets.MOIS_DU_JUGEMENT, roundi(DonneesDecrets.PENALITE_PART_DU_TRESOR * 100.0), DonneesDecrets.MECONTENTEMENT_D_UN_ECHEC,
		"
".join(etages)]


## Le texte du tuto, avec les chiffres de data/.
static func texte_de_l_aide() -> String:
	var b := DonneesBatiments.BATIMENTS
	var eco := DonneesEconomie
	var imp := DonneesImprevus
	var b_nuisance := DonneesBatiments.NUISANCES
	var pourcent := _pourcent

	var sections: Array[String] = [
		"LE BUT DU JEU",

		texte_du_but_du_jeu(),

		"QUE FAIRE QUAND…",

		"""LA FLAMME ERRANTE
Pas de flamme errante la 1re année. Ensuite, tout bâtiment peut prendre feu (%s par mois), sauf les chemins et les habitations vides. Le risque est divisé par %d à portée d'un point d'oubli (puits, fontaine…) ou à %d cases du fleuve d'Oubli.
Un bâtiment en feu brûle d'une flamme violette, signalée par une petite flamme au-dessus de lui. Il brûle au début du mois suivant, et la flamme peut gagner ses 4 voisins.
Pour le sauver : posez un %s (menu Sécurité). Il éteint les feux dans un rayon de %d cases. Mieux : posez-en avant, au milieu des quartiers.""" % [
			pourcent.call(imp.CHANCE_DE_FEU), imp.DIVISEUR_DE_FEU_PRES_DE_L_EAU,
			imp.DISTANCE_DE_LA_RIVIERE_QUI_PROTEGE, String(b["vigiles"]["nom"]).to_lower(), b["vigiles"]["rayon"]],

		"""LE MÉCONTENTEMENT ET LES TROUBLES DES OMBRES
La jauge monte chaque mois avec : la disette d'offrandes (+%d), l'impôt haut (+%d), un trésor négatif (+%d), chaque habitation sans oubli (+%d, au plus +%d), un sacrifice impayé (+%d).
Elle baisse de %d par mois s'il n'y a aucune de ces causes, et l'impôt bas la fait baisser de %d de plus.
À %d, les âmes refusent l'impôt. À %d, ce sont les troubles des ombres : les %d bâtiments les plus chers sont détruits, puis la jauge retombe à %d.
Pour la calmer : passez l'impôt sur « Bas », amenez l'oubli partout, apportez des offrandes à la ville et gardez de quoi payer le sacrifice.""" % [
			eco.MECONTENTEMENT_FAMINE, eco.MECONTENTEMENT_DU_TAUX["haut"], eco.MECONTENTEMENT_TRESOR_NEGATIF,
			eco.MECONTENTEMENT_PAR_HABITATION_SANS_EAU, eco.MECONTENTEMENT_SANS_EAU_AU_PLUS, eco.MECONTENTEMENT_TRIBUT_IMPAYE,
			-eco.MECONTENTEMENT_CALME, -eco.MECONTENTEMENT_DU_TAUX["bas"],
			eco.SEUIL_DE_REFUS_DE_L_IMPOT, eco.SEUIL_D_EMEUTE, eco.BATIMENTS_DETRUITS_PAR_EMEUTE, eco.MECONTENTEMENT_APRES_EMEUTE],

		"""LA MALÉDICTION DU PASSEUR
Le Passeur rôde sur le fleuve d'Oubli. Dès l'an %d, chaque mois, il a %s de chance de maudire un bâtiment à %d cases ou moins de l'eau : un jardin d'abord s'il y en a, sinon un autre bâtiment (pas les chemins ni les habitations). On le voit s'arrêter face à lui et le frapper de sa lanterne violette.
Le bâtiment maudit est à l'arrêt pendant %d mois : un jardin ne récolte rien, un service ne sert plus personne. Ses travailleurs vont ailleurs, son entretien reste dû, puis il repart tout seul. Il n'y a rien à faire.
En échange, un jardin qui touche le fleuve produit %d offrandes au lieu de %d.
Pour tenir : ne mettez pas tous vos jardins ni tous vos services importants au bord de l'eau, et gardez des offrandes d'avance à l'entrepôt.""" % [
			imp.DERNIERE_ANNEE_SANS_MALEDICTION + 1, pourcent.call(imp.CHANCE_DE_MALEDICTION), imp.DISTANCE_DE_LA_MALEDICTION,
			imp.MOIS_D_INONDATION, imp.PRODUCTION_DUNE_FERME_AU_BORD_DE_L_EAU, eco.PRODUCTION_DUNE_FERME],

		"""LES OFFRANDES GÂTÉES
Au mois %d de chaque année, il y a %s de risque que les offrandes se gâtent : tous les jardins produisent %d fois moins pendant toute l'année.
Pour tenir : remplissez les entrepôts les bonnes années (%d offrandes par entrepôt) et ayez quelques jardins de plus que le strict nécessaire.""" % [
			imp.MOIS_DE_LA_MAUVAISE_RECOLTE, pourcent.call(imp.CHANCE_DE_MAUVAISE_RECOLTE),
			imp.DIVISEUR_DE_MAUVAISE_RECOLTE, eco.CAPACITE_DUN_GRENIER],

		"""LA DISETTE D'OFFRANDES
Une offrande contente %d âmes par mois. Sans entrepôt, les offrandes récoltées sont perdues ; sans offrandes, les marchés ne servent personne et les habitations redescendent.
Après %d mois de disette d'affilée, %s des habitations sont abandonnées chaque mois.
Pour l'éviter : jardins + entrepôts + marchés, et surveillez les offrandes dans la barre du haut.""" % [
			eco.HABITANTS_NOURRIS_PAR_UNITE, eco.MOIS_DE_FAMINE_TOLERES, pourcent.call(eco.PART_DES_HABITATIONS_ABANDONNEES)],

		"""LA CONTAGION D'OUBLI
Une habitation entourée d'au moins %d autres habitations occupées (à %d cases ou moins) et sans purification risque la contagion d'oubli (%s par mois) : elle et toutes ses voisines sans purification, à %d cases ou moins, sont abandonnées d'un coup et redeviennent des habitations vides. C'est elle qui vide des quartiers entiers.
Le bandeau orange, en haut au centre, compte les habitations exposées ; un clic dessus les montre une à une.
Pour l'éviter : posez des %s (%d cases de portée) ou des %s (%d cases) dans les quartiers serrés. Une habitation purifiée n'est jamais touchée.""" % [
			imp.VOISINES_POUR_UN_QUARTIER_DENSE, imp.DISTANCE_DU_QUARTIER, pourcent.call(imp.CHANCE_D_EPIDEMIE), imp.DISTANCE_DU_QUARTIER,
			String(b["thermes"]["nom"]).to_lower(), b["thermes"]["rayon"], String(b["bains"]["nom"]).to_lower(), b["bains"]["rayon"]],

		"""L'ÉBOULEMENT
Au-delà de %d mois, un bâtiment est vieux : %s de risque par mois de s'ébouler (%d fois plus en dette). Avec un trésor négatif, même un bâtiment jeune risque de tomber (%s). Les chemins et les habitations ne s'éboulent pas.
Pour l'éviter : gardez un trésor positif, et reconstruisez les vieux bâtiments importants (la fiche d'info donne leur âge).""" % [
			imp.DUREE_DE_VIE_EN_MOIS, pourcent.call(imp.CHANCE_D_EFFONDREMENT_VIEUX),
			imp.MULTIPLICATEUR_D_EFFONDREMENT_EN_DETTE, pourcent.call(imp.CHANCE_D_EFFONDREMENT_JEUNE_EN_DETTE)],

		"""LES TRAVAILLEURS
La moitié des âmes travaille (%d %%). Chaque bâtiment a besoin d'un nombre fixe de travailleurs (la fiche d'info le dit) ; sans eux, il est À L'ARRÊT et grisé : le jardin ne produit plus, le service ne sert plus personne, les gardiens n'éteignent plus rien. L'entretien reste dû.
Les travailleurs vont d'abord aux vivres (jardins, entrepôts, marchés), puis à l'oubli, aux gardiens, à la purification, et enfin à la culture. Ils sont répartis au début de chaque mois.
Pour en avoir plus : faites grandir la ville avant de construire de grands bâtiments (fosse des spectres, tribunal des âmes…). Le panneau des objectifs (à droite) affiche « Travailleurs utilisés / disponibles ».
Il en manque ? Ouvrez la fiche d'un bâtiment moins utile et cliquez « Mettre au repos » : il ne sert plus, son entretien baisse de moitié, et ses travailleurs vont ailleurs dès le mois suivant. « Réveiller » le remet en marche.""" % [roundi(eco.PART_DES_HABITANTS_QUI_TRAVAILLENT * 100.0)],

		"""LES NUISANCES
Un jardin ou un entrepôt à %d cases ou moins d'une habitation l'empêche de dépasser le niveau « %s ». Un marché collé à une habitation (%d case) l'empêche de dépasser « %s ».
Pour des caveaux et des palais : gardez les jardins et les entrepôts à l'écart, et posez le marché à 2 cases au moins (il nourrit jusqu'à %d cases).""" % [
			b_nuisance["ferme"]["rayon"], DonneesMaisons.NOM_DU_NIVEAU[b_nuisance["ferme"]["niveau_max"]],
			b_nuisance["marche"]["rayon"], DonneesMaisons.NOM_DU_NIVEAU[b_nuisance["marche"]["niveau_max"]],
			b["marche"]["rayon"]],

		"""LA FIN DE PARTIE
La partie s'arrête à la fin de l'an %d, sur votre score. Vous pouvez alors « Continuer à jouer » (partie libre, le score ne bouge plus) ou recommencer pour faire mieux.
On peut perdre avant : le trésor reste négatif %d mois d'affilée, ou la ville se vide (moins de %d âmes pendant %d mois après avoir dépassé %d).""" % [
			DonneesScenario.AN_LIMITE, eco.MOIS_DE_DETTE_AVANT_DEFAITE, DonneesScenario.SEUIL_DE_VILLE_VIDE,
			DonneesScenario.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE, DonneesScenario.SEUIL_DE_VILLE_PEUPLEE],

		"""LE SACRIFICE ET LA DETTE
À partir de l'an %d, le Roi Sans-Tête prend chaque mois %d un sacrifice de %d oboles par âme. En haut à droite, sous la date, le compte à rebours passe en ambre %d mois avant.
Chaque bâtiment coûte aussi un entretien tous les mois. Le trésor peut passer sous zéro, mais après %d mois d'affilée en dette, la partie est perdue.
Pour tenir : mettez de côté avant le mois %d, et n'empilez pas les bâtiments chers sans âmes pour payer.
La déclaration : le Roi ne voit rien, c'est vous qui déclarez vos âmes. Pendant le compte à rebours en ambre, cliquez votre déclaration dans le panneau des objectifs. « %s » : vous payez tout, aucun contrôle. « %s » : vous payez pour %d %% des âmes, %d %% de chance de contrôle. « %s » : %d %% des âmes, %d %% de chance de contrôle.
En cas de contrôle : vous payez le sacrifice complet, plus une amende de %d fois la somme cachée, et le mécontentement monte de %d.""" % [
			eco.PREMIER_AN_DU_TRIBUT, eco.MOIS_DU_TRIBUT, eco.TRIBUT_PAR_HABITANT, eco.MOIS_D_AVERTISSEMENT_DU_TRIBUT,
			eco.MOIS_DE_DETTE_AVANT_DEFAITE, eco.MOIS_DU_TRIBUT,
			eco.DECLARATION["honnete"]["nom"],
			eco.DECLARATION["arrangee"]["nom"], eco.DECLARATION["arrangee"]["part"], roundi(eco.DECLARATION["arrangee"]["controle"] * 100.0),
			eco.DECLARATION["truquee"]["nom"], eco.DECLARATION["truquee"]["part"], roundi(eco.DECLARATION["truquee"]["controle"] * 100.0),
			eco.AMENDE_PAR_OBOLE_CACHEE, eco.MECONTENTEMENT_DU_CONTROLE],

		"L'ÉCRAN
En haut à gauche : vos oboles, vos âmes et vos offrandes, avec ce qu'elles ont gagné ou perdu le mois dernier ; passez la souris dessus pour les détails. Le bouton de la balance change l'impôt.
En haut au milieu : la jauge du mécontentement (le trait clair marque le seuil où l'impôt est refusé) ; passez la souris dessus pour voir ce qui la fait monter.
Juste dessous, au centre : le bandeau des alertes, les dangers en cours (disette et son compte à rebours, dette, feux, impôt refusé, habitations exposées à la contagion). Il reste tant que le danger dure ; la souris dessus dit quoi faire, un clic montre l'endroit sur la carte.
En haut à droite : la date et le compte à rebours du sacrifice, la vitesse du temps, « Retour » (défaire), puis les objectifs, le journal, cette aide et le menu.
À droite : les objectifs (âmes, décret, Colosse, sacrifice, travailleurs). En bas à droite : les derniers événements, qui s'effacent ; le bouton du journal les garde tous.
En bas à gauche : la carte entière en petit (un clic y déplace la vue) ; l'œil montre les besoins des maisons (vert : elle va monter, ambre : il lui manque quelque chose, rouge : elle va redescendre).
En bas : les catégories de bâtiments ; cliquez-en une pour voir ses bâtiments (nom et prix). Passez la souris sur un bâtiment pour lire ce qu'il apporte.",

		"CONSTRUIRE
Cliquez un bâtiment du menu : un aperçu suit la souris sur la carte, vert si la case convient, rouge sinon (la raison s'affiche). Un clic pose le bâtiment ; il reste en main pour en poser un autre. Un clic droit (ou Échap) le repose.
Chemins et habitations : glissez avec le clic gauche pour tracer une ligne (chemins) ou un rectangle (habitations). Les cases vertes seront posées, les rouges sont ignorées (occupées, ou plus assez d'oboles). Le prix total est affiché ; relâchez pour tout poser. « Retour » défait tout le lot d'un coup, tant que le mois n'est pas fini.
Les bâtiments marqués « Fermé » s'ouvrent quand vos habitations montent de niveau (la bulle dit lequel).
Un rocher gêne ? Prenez « Démolir » et cliquez-le : il est déblayé pour " + str(DonneesCarte.COUT_DU_DEBLAIEMENT) + " oboles et la case devient constructible. « Retour » le remet.
Sans rien en main, passez la souris sur une case pour voir ce qu'il y a dessus, et cliquez (gauche ou droit) pour ouvrir sa fiche.",

		"SOURIS ET CLAVIER
Clic gauche : choisir, poser, ouvrir une fiche. Clic droit : annuler (tracé, bâtiment en main, fiche, menu).
Déplacer la carte : glisser avec le clic droit ou le clic molette, ou les flèches, ou Z Q S D (W A S D sur un clavier anglais).
Zoomer : la molette (autour de la souris), ou + et -.
Espace : pause. 1 : vitesse ×1. 2 : vitesse ×2.
Ctrl+Z : « Retour ». Échap : annuler ; s'il n'y a rien à annuler, ouvrir le menu. F11 : plein écran.",

		"LA SAUVEGARDE
Votre partie est sauvegardée toute seule, après chaque action et chaque mois, et reprise au prochain lancement. Le bouton « Nouvelle partie » (en haut de cette fiche, à cliquer deux fois) efface tout et recommence à zéro. « Revoir le tutoriel » lance la partie d'apprentissage (aussi dans le menu principal) : votre vraie partie est gardée.

Le bouton « Son » (en haut de cette fiche) coupe ou remet le son ; les volumes se règlent dans Menu > Options.

Le jeu est en pause pendant que vous lisez.",
	]

	# Sans le retrait des « \r », un fichier enregistré sous Windows ajouterait des lignes vides.
	return "\n\n".join(sections).replace("\r", "")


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
		resultat = " " + texte.substr(texte.length() - 3) + resultat
		texte = texte.substr(0, texte.length() - 3)
	return ("-" if n < 0 else "") + texte + resultat
