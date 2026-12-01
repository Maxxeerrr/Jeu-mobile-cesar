class_name AnnoncesDuRegne
extends RefCounted
## Les temps forts du règne, mis en mots pour les cartes d'annonce (game/proclamation.gd) : le début du
## règne, le jugement d'un décret, le nouveau décret de l'année, un palier atteint, un étage du Colosse bâti.
##
## Mission 2 (2026-11-22). Avant, ces moments n'étaient qu'une ligne du journal, effacée au bout de
## 9 secondes ; le premier testeur n'avait compris ni le but ni les décrets. Le journal les garde aussi.
##
## Rien ne se décide ici : tout est lu dans la ville, le rapport du mois (sim/) et data/. Les mots viennent
## de THEME_MORTS.md (Roi Sans-Tête, décret, sceau, Colosse, palier, sacrifice, âmes, oboles).
##
## Une carte : { genre, sur_titre, titre, lignes: [{ texte, gravite }], embleme, batiment, sceau, action }, et parfois :
##   genre    : GENRE_DEBUT, GENRE_JUGEMENT, GENRE_DECRET, GENRE_AVANCEE, GENRE_SACRIFICE, GENRE_PALIER, GENRE_COLOSSE ;
##   gravite  : celle du journal (Journal.GRAVITE_*), qui donne la couleur de la ligne ;
##   embleme  : une icône de l'interface (ThemeHud.icone) ; batiment : sinon, la miniature de ce bâtiment ;
##   interdit : true si le décret défend ce bâtiment (« Silence ») : sa miniature est barrée ;
##   sceau    : SCEAU_TENU ou SCEAU_RATE (le Roi appose ou brise son sceau, animé), "" sinon ;
##   action   : ACTION_VOIR_LE_COLOSSE ou ACTION_VOIR_L_ETAGE (un bouton fait glisser la vue jusqu'à la statue), "" sinon ;
##   texte_de_l_action : le texte de ce bouton, s'il n'est pas « Voir le Colosse » ;
##   frise    : { jugements, an, mis_en_valeur } pour la frise des sceaux (carte du jugement) ;
##   couleur  : la teinte de la carte, si elle ne suit pas son genre (décret rempli : vert ; plus rempli : ambre) ;
##   exemple  : true pour l'exemple du tutoriel (il s'en va avec son étape) ;
##   moment_du_sceau : ajouté par la scène, l'instant où sonne le jugement (le sceau tombe avec lui).

const GENRE_DEBUT: String = "debut"
const GENRE_JUGEMENT: String = "jugement"
const GENRE_DECRET: String = "decret"
const GENRE_PALIER: String = "palier"
const GENRE_COLOSSE: String = "colosse"
## Nuit 5 : une demande du Roi (annonce ou verdict, REGLES.md 22).
const GENRE_DEMANDE: String = "demande"
## En cours d'année : le décret vient d'être rempli, ou ne l'est plus.
const GENRE_AVANCEE: String = "avancee"
## Le premier sacrifice approche : la déclaration des âmes au Roi (REGLES.md, 14) expliquée une fois.
const GENRE_SACRIFICE: String = "sacrifice"
## Le trésor passe sous zéro (premier mois d'une dette) : le temps qui reste, et comment remonter (REGLES.md, 10.2 et 20).
const GENRE_DETTE: String = "dette"
## La ville tombe sous le seuil des âmes (premier mois) : l'autre défaite (REGLES.md, 13).
const GENRE_VILLE_VIDEE: String = "ville_videe"
## Le conseil pour repeupler, le même que celui de l'écran de fin après cette défaite (FinDePartie.texte_du_conseil).
const CONSEIL_POUR_REPEUPLER: String = "La famine et la maladie vident les habitations. Prévoyez assez de potagers, un grenier, et l'hygiène dans les quartiers serrés."

## Ce qu'il faut annoncer quand le décret change d'état en cours d'année (suivre_le_decret).
const DECRET_REMPLI: String = "rempli"
const DECRET_PERDU: String = "perdu"

const SCEAU_TENU: String = "tenu"
const SCEAU_RATE: String = "rate"

const ACTION_VOIR_LE_COLOSSE: String = "voir_le_colosse"
## Même chose après un étage bâti : arrivée sur la statue, la montée du nouvel étage se rejoue.
const ACTION_VOIR_L_ETAGE: String = "voir_l_etage"
## La carte d'un décret quand le panneau des objectifs est fermé : un bouton le rouvre (c'est là qu'on suit le décret).
const ACTION_OUVRIR_LES_OBJECTIFS: String = "ouvrir_les_objectifs"
## La carte du jugement, quand l'étage gagné se paie sans risque : un bouton le bâtit tout de suite.
const ACTION_BATIR_L_ETAGE: String = "batir_l_etage"

## L'emblème du Roi Sans-Tête (déjà celui de l'écran titre et de l'écran de fin).
const EMBLEME_DU_ROI: String = "sacrifice"


## Le début d'une vraie partie neuve : le but du règne en trois lignes (REGLES.md, 17), le temps arrêté.
## Court exprès : la carte doit laisser voir la ville, même sur une petite fenêtre (le détail est dans l'Aide).
static func debut_de_regne() -> Dictionary:
	var sc := DonneesScenario
	# Le décret et le sacrifice commencent la même année (an 2) : une seule phrase les annonce.
	var an_du_roi := mini(DonneesDecrets.PREMIER_AN, DonneesEconomie.PREMIER_AN_DU_TRIBUT)
	return _carte(GENRE_DEBUT, "AN 1 SUR %d · LE ROI VOUS CONFIE SA VILLE" % sc.AN_LIMITE,
			"Votre règne commence", [
				# Session « jouable » (G8) : trois lignes courtes, une idée chacune ; le détail est dans l'Aide.
				_ligne("%d ans pour bâtir la ville des morts : visez le score." % sc.AN_LIMITE, Journal.GRAVITE_INFO),
				_ligne("Dès l'an %d, chaque année : un ordre du Roi et sa taxe." % an_du_roi, Journal.GRAVITE_ATTENTION),
				_ligne("Posez un chemin. Espace ou ▶ lance le temps.", Journal.GRAVITE_INFO),
			], EMBLEME_DU_ROI)


## Les cartes d'un mois qui vient de passer, dans l'ordre où les montrer : le jugement du décret (avec le bilan
## de l'année), le nouveau décret, puis un palier atteint. [] s'il ne s'est rien passé de marquant.
## `ames_au_debut_de_l_an` : les âmes au mois 1 de l'année qui vient de finir (pour le bilan).
## `score_au_debut_de_l_an` : le score au mois 1 de cette année (-1 : ne pas en parler).
static func cartes_du_mois(rapport: Dictionary, ville: Ville, ames_au_debut_de_l_an: int, score_au_debut_de_l_an: int = -1) -> Array[Dictionary]:
	var cartes: Array[Dictionary] = []
	if rapport.is_empty() or ville.fin != DonneesScenario.FIN_AUCUNE:
		return cartes # l'écran de fin dit tout
	var nouvel_an := ville.date.mois == DonneesDecrets.MOIS_D_ANNONCE and ville.date.an > 1
	var bilan: Array[Dictionary] = bilan_de_l_an(rapport, ville, ames_au_debut_de_l_an, score_au_debut_de_l_an) if nouvel_an else ([] as Array[Dictionary])
	var jugement: Dictionary = rapport.get("decret", {})
	if not jugement.is_empty():
		cartes.append(jugement_du_decret(jugement, ville, bilan))
		bilan = []
	var annonce: String = rapport.get("decret_annonce", DonneesDecrets.AUCUN)
	if annonce != DonneesDecrets.AUCUN:
		cartes.append(nouveau_decret(annonce, ville, bilan))
	# Nuit 5 : les demandes du Roi (REGLES.md, 22), sur le grand parchemin comme les ordres.
	var verdict: Dictionary = rapport.get("demande_jugee", {})
	if not verdict.is_empty():
		cartes.append(verdict_de_la_demande(verdict, ville))
	var demande: String = rapport.get("demande_annoncee", DonneesDemandes.AUCUNE)
	if demande != DonneesDemandes.AUCUNE:
		cartes.append(nouvelle_demande(ville))
	var palier: int = rapport.get("palier_atteint", 0)
	if palier > 0:
		cartes.append(palier_atteint(palier, ville))
	return cartes


## Nuit 5 : ce que demande le Roi, en une phrase simple, avec où en est la ville.
static func texte_de_la_demande(ville: Ville) -> String:
	var depart := ville.demande_depart
	var p := ReglesDemandes.progression(ville)
	if p.is_empty():
		return ""
	match ville.demande:
		"batir":
			var nom := String(DonneesBatiments.BATIMENTS[String(depart["batiment"])]["nom"])
			return "Avoir %d « %s » (vous en avez %d)" % [int(p["cible"]), nom, int(p["valeur"])]
		"ames":
			return "Atteindre %s habitants (vous en avez %s)" % [Aide._milliers(int(p["cible"])), Aide._milliers(int(p["valeur"]))]
		"reserve":
			return "Garder %s de nourriture en réserve (vous en avez %s)" % [Aide._milliers(int(p["cible"])), Aide._milliers(int(p["valeur"]))]
		"calme":
			return "Faire descendre la colère à %d ou moins (elle est à %d)" % [int(p["cible"]), int(p["valeur"])]
		"offrande":
			return "Avoir encore %s or au trésor (vous en avez %s)" % [Aide._milliers(int(p["cible"])), Aide._milliers(int(p["valeur"]))]
	return ""


## La même demande en quelques mots, pour le panneau des objectifs : « 1 142 / 1 442 habitants ».
static func court_de_la_demande(ville: Ville) -> String:
	var p := ReglesDemandes.progression(ville)
	if p.is_empty():
		return ""
	var avoir := "%s / %s" % [Aide._milliers(int(p["valeur"])), Aide._milliers(int(p["cible"]))]
	match ville.demande:
		"batir":
			return "%s « %s »" % [avoir, String(DonneesBatiments.BATIMENTS[String(ville.demande_depart["batiment"])]["nom"])]
		"ames":
			return avoir + " habitants"
		"reserve":
			return avoir + " de nourriture"
		"calme":
			return "Colère %d → %d ou moins" % [int(p["valeur"]), int(p["cible"])]
		"offrande":
			return "Garder %s or" % Aide._milliers(int(p["cible"]))
	return ""


static func nouvelle_demande(ville: Ville) -> Dictionary:
	var lignes: Array[Dictionary] = []
	lignes.append(_ligne("%s, d'ici la fin du mois %d." % [texte_de_la_demande(ville), DonneesDemandes.MOIS_DU_VERDICT], Journal.GRAVITE_ATTENTION))
	if ville.demande == "offrande":
		lignes.append(_ligne("À la fin du mois %d, le Roi prendra cet or." % DonneesDemandes.MOIS_DU_VERDICT, Journal.GRAVITE_INFO))
	lignes.append(_ligne("Tenue : +%s au score et −%d de colère." % [Aide._milliers(DonneesDemandes.POINTS_D_UNE_DEMANDE_TENUE),
			DonneesDemandes.CALME_D_UNE_DEMANDE_TENUE], Journal.GRAVITE_BON))
	lignes.append(_ligne("Ratée : rien de grave, le Roi oublie.", Journal.GRAVITE_INFO))
	var carte := _carte(GENRE_DEMANDE, "AN %d, MOIS %d · DEMANDE DU ROI" % [ville.date.an, ville.date.mois],
			"Le Roi demande : « %s »" % DonneesDemandes.DEFINITIONS[ville.demande]["nom"], lignes, EMBLEME_DU_ROI)
	if ville.demande == "batir":
		carte["batiment"] = String(ville.demande_depart["batiment"])
	return carte


static func verdict_de_la_demande(verdict: Dictionary, ville: Ville) -> Dictionary:
	var nom := String(DonneesDemandes.DEFINITIONS[String(verdict["demande"])]["nom"])
	var lignes: Array[Dictionary] = []
	var carte: Dictionary
	if verdict["tenue"]:
		if String(verdict["demande"]) == "offrande":
			lignes.append(_ligne("Le Roi a pris %s or au trésor." % Aide._milliers(int(verdict["cible"])), Journal.GRAVITE_INFO))
		lignes.append(_ligne("Le Roi est content : +%s au score, −%d de colère." % [Aide._milliers(DonneesDemandes.POINTS_D_UNE_DEMANDE_TENUE),
				DonneesDemandes.CALME_D_UNE_DEMANDE_TENUE], Journal.GRAVITE_BON))
		lignes.append(_ligne("Demandes tenues ce règne : %d." % ville.demandes_tenues, Journal.GRAVITE_BON))
		carte = _carte(GENRE_DEMANDE, "FIN DU MOIS %d · LE ROI JUGE" % DonneesDemandes.MOIS_DU_VERDICT, "Demande « %s » tenue !" % nom, lignes, EMBLEME_DU_ROI)
		carte["sceau"] = SCEAU_TENU
	else:
		lignes.append(_ligne("Pas cette fois. Rien n'est perdu : une autre demande viendra l'an prochain.", Journal.GRAVITE_ATTENTION))
		carte = _carte(GENRE_DEMANDE, "FIN DU MOIS %d · LE ROI JUGE" % DonneesDemandes.MOIS_DU_VERDICT, "Demande « %s » ratée" % nom, lignes, EMBLEME_DU_ROI)
		carte["sceau"] = SCEAU_RATE
	return carte


## Le bilan de l'année qui vient de finir, en une ligne : les âmes (et leur écart), le sacrifice, le trésor ;
## et, si la déclaration n'était pas honnête, une ligne pour le contrôle du Roi (passé ou non).
## Exemple : « L'an 2 : 820 âmes (+340). Sacrifice payé : 150. Trésor : 2 100 oboles. »
static func bilan_de_l_an(rapport: Dictionary, ville: Ville, ames_au_debut_de_l_an: int, score_au_debut_de_l_an: int = -1) -> Array[Dictionary]:
	var ames := ReglesMaisons.population(ville)
	var ecart := ames - ames_au_debut_de_l_an
	var texte := "L'an %d : %s" % [ville.date.an - 1, Affichage.ames(ames)]
	if ecart != 0:
		texte += " (%s%d)" % ["+" if ecart > 0 else "−", absi(ecart)]
	var gravite := Journal.GRAVITE_BON if ecart > 0 else (Journal.GRAVITE_ATTENTION if ecart < 0 else Journal.GRAVITE_INFO)
	var tribut: int = int(rapport.get("tribut", 0)) + int(rapport.get("amende", 0))
	if tribut > 0:
		var impaye: bool = rapport.get("tribut_impaye", false)
		texte += ". Taxe du Roi %s : %s" % ["impayée" if impaye else "payée", Aide._milliers(tribut)]
		if impaye:
			gravite = Journal.GRAVITE_DANGER
	texte += ". Trésor : %s or." % Aide._milliers(ville.tresor)
	if ville.tresor < 0:
		gravite = Journal.GRAVITE_DANGER
	var lignes: Array[Dictionary] = [_ligne(texte, gravite)]
	# Mission 2 : le score et ce que l'année lui a apporté (on sent le règne avancer vers son but).
	if score_au_debut_de_l_an >= 0:
		var score := ReglesScenario.score(ville)
		var gain := score - score_au_debut_de_l_an
		lignes.append(_ligne("Score : %s (%s%s cette année)." % [Aide._milliers(score), "+" if gain >= 0 else "−", Aide._milliers(absi(gain))],
				Journal.GRAVITE_BON if gain > 0 else Journal.GRAVITE_INFO))
	# L'audit (14) : avec une déclaration arrangée ou truquée, le verdict du contrôle.
	var declaration := String(rapport.get("declaration", DonneesEconomie.DECLARATION_DE_DEPART))
	if rapport.get("controle", false):
		lignes.append(_ligne("Contrôle du Roi : déclaration fausse, amende de %s or." % Aide._milliers(int(rapport.get("amende", 0))), Journal.GRAVITE_DANGER))
	elif tribut > 0 and declaration != DonneesEconomie.DECLARATION_DE_DEPART:
		lignes.append(_ligne("Pas de contrôle : votre déclaration « %s » est passée." % DonneesEconomie.DECLARATION[declaration]["nom"],
				Journal.GRAVITE_BON))
	return lignes


## Le jugement d'un décret au mois 12 (REGLES.md, 15.3) : le sceau apposé ou brisé, ce que ça donne ou coûte.
static func jugement_du_decret(jugement: Dictionary, ville: Ville, bilan: Array[Dictionary] = []) -> Dictionary:
	var nom: String = DonneesDecrets.DEFINITIONS[jugement["decret"]]["nom"]
	var an := ville.date.an - 1 if ville.date.mois == DonneesDecrets.MOIS_D_ANNONCE else ville.date.an
	var lignes: Array[Dictionary] = []
	var carte: Dictionary
	if jugement["respecte"]:
		lignes.append(_ligne("Le Roi vous donne une médaille.", Journal.GRAVITE_BON))
		if ReglesColosse.a_un_sceau_en_attente(ville):
			lignes.append(_ligne("Vous pouvez bâtir un étage de son Colosse (« %s », %s or) : %s." % [
					String(DonneesColosse.NOMS_DES_ETAGES[ville.etages_du_colosse]),
					Aide._milliers(ReglesColosse.cout_du_prochain_etage(ville)),
					"bouton ci-dessous, dans Finances ou dans les objectifs" if etage_batissable_sans_risque(ville) \
							else "bouton dans Finances ou dans les objectifs"], Journal.GRAVITE_BON))
		lignes.append_array(bilan)
		carte = _carte(GENRE_JUGEMENT, "FIN DE L'AN %d · JUGEMENT DU ROI" % an, "Ordre « %s » tenu !" % nom, lignes, EMBLEME_DU_ROI)
		carte["sceau"] = SCEAU_TENU
		if ReglesColosse.a_un_sceau_en_attente(ville):
			carte["action"] = ACTION_VOIR_LE_COLOSSE
			# L'étage se paie, et il resterait de quoi payer le prochain sacrifice : on le bâtit d'ici.
			if etage_batissable_sans_risque(ville):
				carte["action"] = ACTION_BATIR_L_ETAGE
				carte["texte_de_l_action"] = "Bâtir : %s or" % Aide._milliers(ReglesColosse.cout_du_prochain_etage(ville))
			# Aucun étage encore : on ne verra que l'îlot (le bouton le dit, pour ne pas chercher une statue absente).
			elif ville.etages_du_colosse == 0:
				carte["texte_de_l_action"] = "Voir l'îlot du Colosse"
	else:
		lignes.append(_ligne("Pas de médaille : le Roi prend %s or du trésor." % Aide._milliers(int(jugement["penalite"])), Journal.GRAVITE_DANGER))
		lignes.append(_ligne("La ville grogne : +%d de colère." % DonneesDecrets.MECONTENTEMENT_D_UN_ECHEC, Journal.GRAVITE_DANGER))
		# De combien le décret a été manqué : c'est ce qui aide à faire mieux l'an prochain.
		if jugement.has("valeur") and jugement.has("cible"):
			lignes.append(_ligne("Au jugement : %s." % avancee_lisible({"valeur": jugement["valeur"], "cible": jugement["cible"]},
					est_en_pourcentage(String(jugement["decret"]))),
					Journal.GRAVITE_ATTENTION))
		lignes.append_array(bilan)
		carte = _carte(GENRE_JUGEMENT, "FIN DE L'AN %d · JUGEMENT DU ROI" % an, "Ordre « %s » raté" % nom, lignes, EMBLEME_DU_ROI)
		carte["sceau"] = SCEAU_RATE
	# La frise des sceaux du règne, l'année jugée mise en valeur (FriseDesSceaux).
	carte["frise"] = {"jugements": ville.jugements.duplicate(true), "an": ville.date.an, "mis_en_valeur": an}
	return carte


## Un étage du Colosse peut-il se bâtir d'un clic sur la carte ? Il faut un sceau, le prix, et qu'il reste de quoi payer le
## prochain sacrifice (sinon, le panneau des objectifs, qui prévient du risque, reste le seul chemin).
static func etage_batissable_sans_risque(ville: Ville) -> bool:
	if not ReglesColosse.peut_batir_l_etage(ville):
		return false
	var sacrifice := ReglesDepenses.tribut_declare(ville, ville.declaration)
	return ville.tresor - ReglesColosse.cout_du_prochain_etage(ville) >= sacrifice


## Le nouveau décret de l'année (REGLES.md, 15.1) : ce qu'il faut faire, d'ici quand, ce que ça rapporte et coûte.
static func nouveau_decret(decret: String, ville: Ville, bilan: Array[Dictionary] = []) -> Dictionary:
	var definition: Dictionary = DonneesDecrets.DEFINITIONS[decret]
	var affiche := TableauDeBord.decret_affiche(ville)
	var premier := ville.date.an == DonneesDecrets.PREMIER_AN
	var lignes: Array[Dictionary] = []
	lignes.append_array(bilan)
	lignes.append(_ligne("%s, d'ici le mois %d.%s" % [String(affiche.get("condition", "")), DonneesDecrets.MOIS_DU_JUGEMENT,
			ou_en_est_la_ville(definition, affiche)], Journal.GRAVITE_ATTENTION))
	lignes.append(_ligne("Tenu : une médaille, donc un étage du Colosse à bâtir.", Journal.GRAVITE_BON))
	lignes.append(_ligne("Raté : −%d %% du trésor et +%d de colère." % [
			roundi(ReglesColosse.part_de_la_penalite(ville) * 100.0), DonneesDecrets.MECONTENTEMENT_D_UN_ECHEC], Journal.GRAVITE_DANGER))
	var sur_titre := "AN %d SUR %d · %s" % [ville.date.an, DonneesScenario.AN_LIMITE,
			"PREMIER ORDRE DU ROI" if premier else "ORDRE DU ROI"]
	var carte := _carte(GENRE_DECRET, sur_titre, "Le Roi ordonne : « %s »" % definition["nom"], lignes, EMBLEME_DU_ROI)
	if definition.has("batiment"):
		carte["batiment"] = String(definition["batiment"])
		# « Silence » interdit ce bâtiment : sa miniature est barrée (sinon on lirait « bâtissez-en »).
		carte["interdit"] = String(definition["genre"]) == "pas_plus_de_batiments"
	return carte


## Pour la partie d'apprentissage (étape « Le Roi Sans-Tête ») : une carte d'exemple, celle que montrera le premier
## vrai décret (« Veillées », sa cible de départ). Tout est lu dans data/ ; aucun décret n'est lancé.
static func exemple_de_decret() -> Dictionary:
	var definition: Dictionary = DonneesDecrets.DEFINITIONS["veillees"]
	var nom_du_batiment := String(DonneesBatiments.BATIMENTS[definition["batiment"]]["nom"])
	var lignes: Array[Dictionary] = [
		_ligne("Bâtir %d « %s » de plus, d'ici le mois %d." % [int(definition["cibles"][0]), nom_du_batiment, DonneesDecrets.MOIS_DU_JUGEMENT],
				Journal.GRAVITE_ATTENTION),
		_ligne("Tenu : une médaille, donc un étage du Colosse à bâtir.", Journal.GRAVITE_BON),
		_ligne("Raté : −%d %% du trésor et +%d de colère." % [
				roundi(DonneesDecrets.PENALITE_PART_DU_TRESOR * 100.0), DonneesDecrets.MECONTENTEMENT_D_UN_ECHEC], Journal.GRAVITE_DANGER),
	]
	var carte := _carte(GENRE_DECRET, "EXEMPLE · CE QUI VOUS ATTEND DÈS L'AN %d" % DonneesDecrets.PREMIER_AN,
			"Le Roi ordonne : « %s »" % definition["nom"], lignes, EMBLEME_DU_ROI)
	carte["batiment"] = String(definition["batiment"])
	carte["exemple"] = true
	return carte


## Le décret se mesure-t-il en pourcentage (part des habitations servies, âmes gagnées) ?
static func est_en_pourcentage(decret: String) -> bool:
	return String(DonneesDecrets.DEFINITIONS[decret]["genre"]) in ["maisons_servies", "gain_d_ames"]


## Pour un décret qui compte ce que la ville a déjà (des postes, une part d'habitations servies) : où elle en est au
## moment de l'annonce (« Vous en avez 1. », « Aujourd'hui : 45 %. »). "" pour ceux qui partent de zéro.
static func ou_en_est_la_ville(definition: Dictionary, affiche: Dictionary) -> String:
	match String(definition.get("genre", "")):
		"batiments_par_habitations", "batiments_presents":
			return " Vous en avez %d." % int(affiche.get("valeur", 0))
		"maisons_servies":
			return " Aujourd'hui : %d %%." % int(affiche.get("valeur", 0))
	return ""


## Pour le tutoriel, après l'exemple du décret : l'exemple de son jugement, le sceau qui tombe et ce qu'il permet.
static func exemple_de_jugement() -> Dictionary:
	var definition: Dictionary = DonneesDecrets.DEFINITIONS["veillees"]
	var carte := _carte(GENRE_JUGEMENT, "EXEMPLE · À LA FIN DE L'ANNÉE, LE ROI JUGE", "Ordre « %s » tenu !" % definition["nom"], [
		_ligne("Le Roi vous donne une médaille.", Journal.GRAVITE_BON),
		_ligne("Vous pouvez bâtir un étage de son Colosse (« %s », %s or) : bouton dans Finances ou dans les objectifs." % [
				DonneesColosse.NOMS_DES_ETAGES[0], Aide._milliers(DonneesColosse.COUTS_DES_ETAGES[0])], Journal.GRAVITE_BON),
		_ligne("Chaque étage rapporte %s au score et un petit bonus." % Aide._milliers(DonneesScenario.POINTS_PAR_ETAGE_DU_COLOSSE), Journal.GRAVITE_INFO),
	], EMBLEME_DU_ROI)
	carte["sceau"] = SCEAU_TENU
	carte["exemple"] = true
	return carte


## Un palier de population atteint (REGLES.md, 17.2).
static func palier_atteint(palier: int, ville: Ville) -> Dictionary:
	var lignes: Array[Dictionary] = [_ligne("+%s au score, acquis pour de bon." % Aide._milliers(DonneesScenario.POINTS_PAR_PALIER), Journal.GRAVITE_BON)]
	var suivant := ReglesScenario.ames_du_palier_suivant(ville)
	if suivant > 0:
		lignes.append(_ligne("Prochain rang : « %s », à %s habitants." % [ReglesScenario.nom_du_palier(palier + 1), Aide._milliers(suivant)], Journal.GRAVITE_INFO))
	else:
		lignes.append(_ligne("C'est le dernier rang : chaque habitant de plus compte encore au score.", Journal.GRAVITE_INFO))
	return _carte(GENRE_PALIER, "NOUVEAU RANG · %s" % Affichage.ames(ReglesMaisons.population(ville)).to_upper(),
			"Votre ville devient « %s »" % ReglesScenario.nom_du_palier(palier), lignes, "ames")


## Suit le décret de l'année entre deux regards (après chaque mois, chaque pose, chaque démolition) et dit s'il
## faut annoncer qu'il vient d'être rempli (DECRET_REMPLI) ou qu'il ne l'est plus (DECRET_PERDU) ; "" sinon.
## `suivi` est la mémoire du suivi (un dictionnaire que la scène garde) : il est mis à jour ici.
## Un nouveau décret (ou une partie relue) ne s'annonce pas : on note seulement son état. Chaque sorte d'annonce
## ne vient qu'une fois par décret, pour qu'une condition qui hésite (« +80 % d'âmes ») ne répète pas tous les mois.
static func suivre_le_decret(suivi: Dictionary, decret: String, an: int, rempli: bool) -> String:
	if decret == DonneesDecrets.AUCUN:
		suivi.clear()
		return ""
	if suivi.get("decret", "") != decret or int(suivi.get("an", 0)) != an:
		suivi.clear()
		suivi.merge({"decret": decret, "an": an, "rempli": rempli, "deja": []})
		return ""
	if rempli == bool(suivi["rempli"]):
		return ""
	suivi["rempli"] = rempli
	var sorte := DECRET_REMPLI if rempli else DECRET_PERDU
	if (suivi["deja"] as Array).has(sorte):
		return ""
	(suivi["deja"] as Array).append(sorte)
	return sorte


## La carte d'un décret qui vient d'être rempli, ou qui ne l'est plus (en cours d'année).
static func avancee_du_decret(ville: Ville, rempli: bool) -> Dictionary:
	var affiche := TableauDeBord.decret_affiche(ville)
	var definition: Dictionary = DonneesDecrets.DEFINITIONS[ville.decret]
	var nom := String(affiche.get("nom", ""))
	var lignes: Array[Dictionary] = []
	var carte: Dictionary
	if rempli:
		lignes.append(_ligne("Gardez-le ainsi jusqu'à la fin du mois %d : c'est là que le Roi juge." % DonneesDecrets.MOIS_DU_JUGEMENT, Journal.GRAVITE_BON))
		carte = _carte(GENRE_AVANCEE, "AN %d · ORDRE DU ROI" % ville.date.an, "Ordre « %s » rempli" % nom, lignes, EMBLEME_DU_ROI)
		carte["couleur"] = Affichage.ETAT_BON
	else:
		lignes.append(_ligne("%s : %s." % [String(affiche.get("condition", "")), avancee_lisible(affiche, est_en_pourcentage(ville.decret))], Journal.GRAVITE_ATTENTION))
		lignes.append(_ligne("Il reste jusqu'à la fin du mois %d pour y revenir." % DonneesDecrets.MOIS_DU_JUGEMENT, Journal.GRAVITE_INFO))
		carte = _carte(GENRE_AVANCEE, "AN %d · ORDRE DU ROI" % ville.date.an, "Ordre « %s » : plus rempli" % nom, lignes, EMBLEME_DU_ROI)
		carte["couleur"] = Affichage.ETAT_ATTENTION
	if definition.has("batiment"):
		carte["batiment"] = String(definition["batiment"])
		carte["interdit"] = String(definition["genre"]) == "pas_plus_de_batiments"
	return carte


## La même nouvelle, en une ligne pour le journal : { texte, gravite }.
static func avancee_pour_le_journal(ville: Ville, rempli: bool) -> Dictionary:
	var affiche := TableauDeBord.decret_affiche(ville)
	if rempli:
		return {"texte": "Ordre « %s » rempli : gardez-le ainsi jusqu'au mois %d." % [affiche.get("nom", ""), DonneesDecrets.MOIS_DU_JUGEMENT],
				"gravite": Journal.GRAVITE_BON}
	return {"texte": "Ordre « %s » : plus rempli (%s)." % [affiche.get("nom", ""), avancee_lisible(affiche, est_en_pourcentage(ville.decret))],
			"gravite": Journal.GRAVITE_ATTENTION}


## L'avancée d'un décret en mots : « 2 / 3 » d'ordinaire ; pour un décret qui interdit (« Silence », cible 0),
## « 1 posé depuis le mois 1, il n'en faut aucun » (« 1 / 0 » ne voulait rien dire).
## `pourcent` : un décret mesuré en pourcentage (« Ville vivante », « Grande ville ») : « 45 % sur 70 % ».
static func avancee_lisible(affiche: Dictionary, pourcent: bool = false) -> String:
	var valeur := int(affiche.get("valeur", 0))
	var cible := int(affiche.get("cible", 0))
	if pourcent:
		return "%d %% sur %d %%" % [valeur, cible]
	if cible == 0:
		return "%d posé%s depuis le mois %d, il n'en faut aucun" % [valeur, "s" if valeur > 1 else "", DonneesDecrets.MOIS_D_ANNONCE]
	return "%d / %d" % [valeur, cible]


## Le premier sacrifice approche (mois 9 de l'an 2) : combien, quand, et la déclaration des âmes expliquée (REGLES.md,
## 10.3 et 14). Montrée une seule fois par partie : ensuite, le journal le rappelle chaque année.
static func sacrifice_en_approche(ville: Ville) -> Dictionary:
	var eco := DonneesEconomie
	var mois := ReglesDepenses.mois_avant_le_tribut(ville.date)
	var arrangee: Dictionary = eco.DECLARATION["arrangee"]
	var truquee: Dictionary = eco.DECLARATION["truquee"]
	return _carte(GENRE_SACRIFICE, "AN %d · LA TAXE DU ROI APPROCHE" % ville.date.an,
			"Dans %d mois, le Roi prend sa taxe" % mois, [
				_ligne("%s or (%s), à la fin du mois %d." % [
						Aide._milliers(ReglesDepenses.tribut_declare(ville, ville.declaration)), TableauDeBord.detail_du_sacrifice(ville), eco.MOIS_DU_TRIBUT],
						Journal.GRAVITE_ATTENTION),
				_ligne("Vous déclarez vos habitants : « %s », vous payez pour %d %% d'entre eux (%d %% de contrôle) ; « %s », %d %% (%d %%)." % [
						arrangee["nom"], arrangee["part"], roundi(float(arrangee["controle"]) * 100.0),
						truquee["nom"], truquee["part"], roundi(float(truquee["controle"]) * 100.0)], Journal.GRAVITE_INFO),
				_ligne("Contrôlé : toute la taxe, plus une amende de %d fois la somme cachée." % eco.AMENDE_PAR_OBOLE_CACHEE, Journal.GRAVITE_DANGER),
			], EMBLEME_DU_ROI)


## Le premier mois d'une dette (REGLES.md, 10.2) : la défaite approche ; combien de temps il reste, ce que coûte la ville
## chaque mois, et les trois façons de remonter qui existent dans le jeu (impôt, mise au repos de la section 20, démolir).
static func entree_en_dette(ville: Ville) -> Dictionary:
	var eco := DonneesEconomie
	var reste := maxi(eco.MOIS_DE_DETTE_AVANT_DEFAITE - ville.mois_de_dette, 0)
	var carte := _carte(GENRE_DETTE, "AN %d · MOIS %d · LE TRÉSOR EST EN DETTE" % [ville.date.an, ville.date.mois],
			"Le Roi vous laisse %d mois" % reste, [
				_ligne("Trésor : %s or. Négatif %d mois d'affilée, et le Roi vous retire la ville." % [
						Aide._milliers(ville.tresor), eco.MOIS_DE_DETTE_AVANT_DEFAITE], Journal.GRAVITE_DANGER),
				_ligne("Frais de la ville : %s or par mois." % Aide._milliers(ReglesDepenses.entretien_du_mois(ville)), Journal.GRAVITE_ATTENTION),
				_ligne("Pour remonter : l'impôt plus haut (la balance, en haut ; la ville grogne) ; un bâtiment en pause (sa fiche) ne coûte que %d %% de ses frais ; ou démolissez ce qui ne sert pas." \
						% roundi(DonneesBatiments.PART_DE_L_ENTRETIEN_AU_REPOS * 100.0), Journal.GRAVITE_INFO),
			], "oboles")
	carte["couleur"] = Affichage.ETAT_DANGER
	return carte


## Le premier mois où la ville tombe sous le seuil des âmes (REGLES.md, 13) : la défaite approche.
static func ville_qui_se_vide(ville: Ville) -> Dictionary:
	var sc := DonneesScenario
	var reste := maxi(sc.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE - ville.mois_de_ville_videe, 0)
	var carte := _carte(GENRE_VILLE_VIDEE, "AN %d · MOIS %d · LA VILLE SE VIDE" % [ville.date.an, ville.date.mois],
			"Le Roi vous laisse %d mois" % reste, [
				_ligne("La ville compte %s. Moins de %d habitants %d mois d'affilée, et le Roi vous retire la ville." % [
						Affichage.ames(ReglesMaisons.population(ville)), sc.SEUIL_DE_VILLE_VIDE, sc.MOIS_DE_VILLE_VIDE_AVANT_DEFAITE],
						Journal.GRAVITE_DANGER),
				_ligne(CONSEIL_POUR_REPEUPLER, Journal.GRAVITE_INFO),
			], "ames")
	carte["couleur"] = Affichage.ETAT_DANGER
	return carte


## Un étage du Colosse vient d'être bâti (REGLES.md, 17.3 et 17.4). `etage` : son rang, de 0 (le socle) à 5.
static func etage_bati(etage: int) -> Dictionary:
	var total := DonneesColosse.NOMS_DES_ETAGES.size()
	var carte := _carte(GENRE_COLOSSE, "LE COLOSSE DU ROI · ÉTAGE %d SUR %d" % [etage + 1, total],
			"%s du Colosse bâti" % DonneesColosse.NOMS_DES_ETAGES[etage], [
				_ligne("Bonus pour toute la partie : %s." % DonneesColosse.BONUS_EXPLIQUES[etage], Journal.GRAVITE_BON),
				_ligne("+%s au score." % Aide._milliers(DonneesScenario.POINTS_PAR_ETAGE_DU_COLOSSE), Journal.GRAVITE_BON),
			], EMBLEME_DU_ROI)
	carte["sceau"] = SCEAU_TENU
	carte["action"] = ACTION_VOIR_L_ETAGE
	return carte


## Le texte entier d'une carte (pour les tests et les outils) : sur-titre, titre, puis une ligne par ligne.
static func texte_entier(carte: Dictionary) -> String:
	var morceaux: Array[String] = [String(carte["sur_titre"]), String(carte["titre"])]
	for ligne: Dictionary in carte["lignes"]:
		morceaux.append(String(ligne["texte"]))
	return "\n".join(morceaux)


static func _carte(genre: String, sur_titre: String, titre: String, lignes: Array[Dictionary], embleme: String) -> Dictionary:
	return {"genre": genre, "sur_titre": sur_titre, "titre": titre, "lignes": lignes, "embleme": embleme,
			"batiment": "", "sceau": "", "action": ""}


static func _ligne(texte: String, gravite: String) -> Dictionary:
	return {"texte": texte, "gravite": gravite}

