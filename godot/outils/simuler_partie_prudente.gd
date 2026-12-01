extends SceneTree
## Outil d'équilibrage (pas une partie du jeu) : un joueur automatique
## **prudent** joue plusieurs parties de 10 ans, chacune avec un hasard
## différent. Il sert à répondre à la question « le jeu est-il gagnable, et en
## combien de temps ? » avant et après un changement de règle.
##
## Il suit le même plan de ville que `simuler_partie.gd`, mais réagit comme un
## joueur attentif :
##   - il pose des postes de gardiens (là où un feu vient d'éclater, puis
##     partout où un bâtiment n'est pas protégé) ;
##   - il reconstruit ce que le feu, un éboulement ou des troubles ont détruit ;
##   - il n'ouvre pas un bâtiment qu'il n'a pas assez de travailleurs pour faire
##     tourner ;
##   - il met de côté le sacrifice tout au long de l'année ;
##   - il baisse l'impôt quand la ville gronde ;
##   - (session « jouable », 2026-11-26) il nourrit sa ville avant d'épargner pour la taxe du Roi : quand la
##     nourriture ne suit plus, ses potagers ne touchent pas à l'or mis de côté pour la taxe ;
##   - il ne bâtit un étage du Colosse que s'il lui reste ensuite de quoi payer une taxe du Roi entière et les frais
##     du mois.
## Il ne lit que l'état de la ville et n'utilise que les actions du joueur
## (construire, changer le taux d'impôt) : aucune règle n'est contournée.
##
## Utilisation (depuis godot/) :
##   Godot_v4.7.1-stable_win64_console.exe --headless -s outils/simuler_partie_prudente.gd
##   … -- --parties 20   (nombre de parties, 10 par défaut)
##   … -- --detail       (une ligne par an pour chaque partie)
##   … -- --declaration arrangee   (ou truquee : ce qu'il déclare à l'audit chaque année)
##   … -- --sans-decrets   (il ignore les décrets du Roi, REGLES.md section 15 ; par défaut il les joue)
##   … -- --graine 5   (commence à la partie 5 : avec --parties 1, rejoue cette seule partie)
##   … -- --difficulte doux   (ou normal, exigeant : REGLES.md section 21 ; normal par défaut)
##   … -- --prix 1.5   (essai : tous les prix sauf chemins et habitations multipliés)
##   … -- --regle cle=valeur   (essai : remplace un réglage de la difficulté, valeur en JSON, par exemple
##                              --regle taxe_par_habitant=[3,4,5] ; plusieurs --regle permis)
##   … -- --carte 42   (joue la carte à numéro 42 : le plan de ville, dessiné pour la carte classique, y est
##                      retourné ou tourné pour que ses jardins tombent près de la rivière ; une mesure grossière)
##   … -- --symetrie 3 (avec --carte : impose l'une des 8 symétries du plan, de 0 à 7)

const PlanDuJoueur := preload("res://outils/plan_du_joueur.gd")

const PARTIES_PAR_DEFAUT: int = 10
const MOIS_A_JOUER: int = 120
## L'argent que le joueur garde toujours en plus de l'entretien du mois.
const MARGE_DE_TRESOR: int = 30
## La récolte doit dépasser ce que la ville mange de cette marge.
const MARGE_D_OFFRANDES: float = 1.25
## Le mois à partir duquel il couvre la ville de gardiens (les flammes
## errantes commencent à l'an 2 : il s'y prépare à la fin de l'an 1).
const MOIS_DES_PREMIERS_GARDIENS: int = 10
## Au-dessus de ce mécontentement il passe à l'impôt bas, en dessous de l'autre
## il revient à l'impôt normal.
const MECONTENTEMENT_QUI_INQUIETE: int = 30
const MECONTENTEMENT_CALME: int = 5

## Les paliers d'âmes dont on note la date (pour choisir un objectif).
const PALIERS: Array[int] = [1500, 2500, 4000, 5000, 7000, 10000, 15000, 20000]

const VIGILES: String = DonneesBatiments.BATIMENT_VIGILES

## Ce que le joueur déclare à l'audit, chaque année (REGLES.md, section 14).
var _declaration: String = DonneesEconomie.DECLARATION_DE_DEPART
## Les décrets du Roi (section 15, session D4) : le joueur les joue-t-il ? Et le bilan de toutes les parties :
## { caprice: [tenus, ratés] }, et la pénalité payée par chaque partie.
var _joue_les_decrets: bool = true
var _bilan_des_decrets: Dictionary = {}
var _penalites_par_partie: Array[int] = []
var _sceaux_par_partie: Array[int] = []
## Le Colosse et le score (section 17) : par partie, les étages bâtis, le score, et l'an de chaque étage.
var _etages_par_partie: Array[int] = []
var _scores_par_partie: Array[int] = []
var _etages_bates_le_mois: Dictionary = {}
## Les quartiers illuminés (REGLES.md, 21.5) : par partie, combien à la fin de l'an 8 et de l'an 10.
var _quartiers_an_8: Array[int] = []
var _quartiers_an_10: Array[int] = []
## Par partie : combien de mois un quartier illuminé s'est éteint (le journal le dit à chaque fois).
var _mois_de_quartiers_eteints: Array[int] = []
var _eteints_cette_partie: int = 0
var _ans_des_etages: Dictionary = {}

const Mesures := preload("res://outils/mesures_des_decrets.gd")
const MesuresFines := preload("res://outils/mesures_fines_des_decrets.gd")
## Le profil du joueur : il n'agit qu'un mois sur `_rythme` (1 : chaque mois ; 2 : joueur lent ;
## 3 : joueur très lent). Les autres mois, il regarde sa ville sans rien poser.
var _rythme: int = 1
## Le joueur maladroit : chaque mois, il perd ce pourcentage de ses impôts du mois précédent en
## constructions inutiles (un bassin posé puis démoli : la démolition ne rend rien). C'est une
## façon honnête d'imiter un joueur qui place mal et recommence.
var _gaspillage: int = 0
const BATIMENT_GASPILLE: String = "bassin"
## Essai du Jubilé des Flammes : l'outil allume lui-même une seconde série de flammes chaque
## mois, avec la même chance que le jeu, pour mesurer une fréquence doublée sans toucher au jeu.
var _jubile: bool = false
## Essai du Jeûne Royal : l'outil rend chaque mois la moitié des offrandes mangées.
var _jeune: bool = false
## Essai du Jeûne Royal une seule année (0 = jamais) : mesure la première année réelle du décret.
var _an_du_jeune: int = 0
## Avec l'essai du Jubilé : le joueur double chaque poste de gardiens qu'il pose.
var _renfort: bool = false
## Essai des Grandeurs (option C) : cette année-là, le joueur bâtit un quartier de plus au sud,
## les habitations montent en rang en 1 mois et un terrain coûte 50 oboles (0 : pas d'essai).
var _an_des_grandeurs: int = 0
var _quartier_du_sud: Dictionary = {}
const SURCOUT_D_UN_TERRAIN: int = 40
## La difficulté jouée et les réglages d'essai (REGLES.md, section 21).
var _difficulte: String = DonneesDifficulte.DIFFICULTE_DE_DEPART
var _reglages_d_essai: Dictionary = {}
## --carte N : joue la carte à numéro N au lieu de la carte classique (ronde « débutant »).
var _numero_de_carte: int = DonneesGeneration.NUMERO_CLASSIQUE


func _initialize() -> void:
	var arguments := OS.get_cmdline_user_args()
	var parties := PARTIES_PAR_DEFAUT
	var place := arguments.find("--parties")
	if place >= 0 and place + 1 < arguments.size():
		parties = maxi(1, int(arguments[place + 1]))
	var detail := arguments.has("--detail")
	place = arguments.find("--rythme")
	if place >= 0 and place + 1 < arguments.size():
		_rythme = maxi(1, int(arguments[place + 1]))
	_jubile = arguments.has("--jubile")
	_joue_les_decrets = not arguments.has("--sans-decrets")
	_sans_terres = arguments.has("--sans-terres")
	print("Décrets du Roi : %s" % ("joués" if _joue_les_decrets else "ignorés"))
	_jeune = arguments.has("--jeune")
	_renfort = arguments.has("--renfort")
	place = arguments.find("--jeune-an")
	if place >= 0 and place + 1 < arguments.size():
		_an_du_jeune = int(arguments[place + 1])
	place = arguments.find("--grandeurs")
	if place >= 0 and place + 1 < arguments.size():
		_an_des_grandeurs = int(arguments[place + 1])
	place = arguments.find("--gaspillage")
	if place >= 0 and place + 1 < arguments.size():
		_gaspillage = clampi(int(arguments[place + 1]), 0, 90)
	print("Profil : le joueur agit 1 mois sur %d et gaspille %d %% de ses impôts" % [_rythme, _gaspillage])
	place = arguments.find("--carte")
	if place >= 0 and place + 1 < arguments.size():
		_numero_de_carte = clampi(int(arguments[place + 1]), 0, DonneesGeneration.NUMERO_MAXIMUM)
		print("Carte n° %d" % _numero_de_carte)
	place = arguments.find("--symetrie")
	if place >= 0 and place + 1 < arguments.size():
		_symetrie_forcee = clampi(int(arguments[place + 1]), 0, 7)
		print("Symétrie du plan imposée : %d" % _symetrie_forcee)
	place = arguments.find("--difficulte")
	if place >= 0 and place + 1 < arguments.size():
		_difficulte = ReglesDifficulte.difficulte_connue(arguments[place + 1])
	for i in arguments.size() - 1:
		if arguments[i] == "--regle" and arguments[i + 1].contains("="):
			var morceaux: PackedStringArray = arguments[i + 1].split("=", true, 1)
			_reglages_d_essai[morceaux[0]] = JSON.parse_string(morceaux[1])
	if arguments.has("--sans-memoire"):
		ReglesRayons.memoire_active = false
	place = arguments.find("--prix")
	if place >= 0 and place + 1 < arguments.size():
		ReglesVille.facteur_des_prix_d_essai = float(arguments[place + 1])
	print("Difficulté : %s ; réglages d'essai : %s ; prix × %.2f" % [_difficulte, JSON.stringify(_reglages_d_essai), ReglesVille.facteur_des_prix_d_essai])
	var mesures_par_an: Dictionary = {}
	place = arguments.find("--declaration")
	if place >= 0 and place + 1 < arguments.size() and DonneesEconomie.DECLARATIONS.has(arguments[place + 1]):
		_declaration = arguments[place + 1]
	print("Déclaration à l'audit : %s" % DonneesEconomie.DECLARATION[_declaration]["nom"])
	var gains_de_l_audit: Array[int] = []
	var controles := 0
	var sacrifices := 0

	print("partie | victoire  | pic d'âmes | âmes an 10 | trésor | bâtiments | gardiens | fin")
	var victoires := 0
	var mois_des_victoires: Array[int] = []
	var pics: Array[int] = []
	var mois_des_paliers: Dictionary = {}
	var tresors_par_an: Dictionary = {}
	# --graine N : commence à la partie N (pour rejouer une seule partie : --parties 1 --graine 5).
	var premiere := 1
	place = arguments.find("--graine")
	if place >= 0 and place + 1 < arguments.size():
		premiere = maxi(1, int(arguments[place + 1]))
	for graine in range(premiere, premiere + parties):
		var bilan := _jouer_une_partie(graine, detail)
		pics.append(bilan["pic"])
		for an: int in bilan["mesures"]:
			if not mesures_par_an.has(an):
				mesures_par_an[an] = []
			mesures_par_an[an].append(bilan["mesures"][an])
		gains_de_l_audit.append(bilan["gain_de_l_audit"])
		controles += bilan["controles"]
		sacrifices += bilan["sacrifices"]
		for palier: int in bilan["paliers"]:
			if not mois_des_paliers.has(palier):
				mois_des_paliers[palier] = []
			mois_des_paliers[palier].append(bilan["paliers"][palier])
		for an: int in bilan["tresors"]:
			if not tresors_par_an.has(an):
				tresors_par_an[an] = []
			tresors_par_an[an].append(bilan["tresors"][an])
		if bilan["mois_de_victoire"] > 0:
			victoires += 1
			mois_des_victoires.append(bilan["mois_de_victoire"])
	pics.sort()
	mois_des_victoires.sort()
	print("")
	print("Victoires : %d sur %d" % [victoires, parties])
	if not mois_des_victoires.is_empty():
		print("Victoire la plus rapide : %s ; médiane : %s ; la plus lente : %s" % [
			_date(mois_des_victoires[0]), _date(mois_des_victoires[mois_des_victoires.size() / 2]),
			_date(mois_des_victoires[-1])])
	print("Pic d'âmes : de %d à %d (médiane %d)" % [pics[0], pics[-1], pics[pics.size() / 2]])
	if _declaration != DonneesEconomie.DECLARATION_DE_DEPART:
		gains_de_l_audit.sort()
		print("Audit : %d contrôles sur %d sacrifices ; gain net par partie (somme cachée moins amendes) : de %d à %d oboles (médiane %d)" % [
			controles, sacrifices, gains_de_l_audit[0], gains_de_l_audit[-1], gains_de_l_audit[gains_de_l_audit.size() / 2]])
	_afficher_le_bilan_des_decrets(parties)
	_afficher_le_colosse_et_le_score(parties)
	print("")
	print("palier d'âmes | parties qui l'atteignent | la plus rapide | médiane | la plus lente")
	for palier in PALIERS:
		var mois: Array = mois_des_paliers.get(palier, [])
		mois.sort()
		if mois.is_empty():
			print("%13d | %24s |" % [palier, "0 sur %d" % parties])
		else:
			print("%13d | %24s | %14s | %-14s | %s" % [palier, "%d sur %d" % [mois.size(), parties],
				_date(mois[0]), _date(mois[mois.size() / 2]), _date(mois[-1])])
	print("")
	print("Trésor médian à la fin de chaque an (après le sacrifice) :")
	for an in range(1, MOIS_A_JOUER / 12 + 1):
		var tresors: Array = tresors_par_an.get(an, [])
		tresors.sort()
		if not tresors.is_empty():
			print("  an %2d : %6d oboles" % [an, tresors[tresors.size() / 2]])
	if arguments.has("--mesures"):
		Mesures.afficher(mesures_par_an, Mesures.berges_constructibles(ReglesVille.creer_ville()))
		MesuresFines.afficher(mesures_par_an)
	quit()


static func _date(mois: int) -> String:
	return "an %d mois %d" % [(mois - 1) / 12 + 1, (mois - 1) % 12 + 1]


## Joue 10 ans et rend { "mois_de_victoire" (0 si jamais), "pic" }.
func _jouer_une_partie(graine: int, detail: bool) -> Dictionary:
	seed(graine)
	var ville := ReglesVille.creer_ville(_numero_de_carte, _difficulte, _reglages_d_essai)
	var hasard := Hasard.du_jeu()
	_choisir_la_symetrie(ville)
	var plan: Array = _plan_etendu()
	_terres_a_jardins = _terres_de_l_ouest(ville, plan)
	# Pour chaque ligne du plan : a-t-elle déjà été construite une fois ?
	var construit: Array[bool] = []
	construit.resize(plan.size())
	construit.fill(false)
	var prochaine_ferme := 0
	var mois_de_victoire := 0
	var pic := 0
	var fin := "an 10 terminé"
	var mois_en_detail := OS.get_cmdline_user_args().has("--mois")
	var paliers: Dictionary = {}
	var gain_de_l_audit := 0
	var controles := 0
	var sacrifices := 0
	var tresors: Dictionary = {}
	var mesures: Dictionary = {}
	var annee := Mesures.nouvelle_annee(ville)
	var suivi := MesuresFines.nouveau_suivi()
	var palais_vises := 0
	var mois_des_palais := 0
	var impots_du_mois_dernier := 0
	var penalites := 0

	for mois in range(1, MOIS_A_JOUER + 1):
		var grandeurs := _an_des_grandeurs > 0 and (mois - 1) / 12 + 1 == _an_des_grandeurs
		if grandeurs and (mois - 1) % 12 == 0:
			_ouvrir_le_quartier_du_sud(plan, construit)
			palais_vises = ceili(1.1 * int(suivi["palais_debut"]))
		var terrains_avant := ReglesVille.compter_batiments(ville, DonneesMaisons.BATIMENT_HABITATION)
		var tresor_avant := ville.tresor
		_gaspiller(ville, impots_du_mois_dernier)
		var gaspille := tresor_avant - ville.tresor
		tresor_avant = ville.tresor
		if (mois - 1) % _rythme == 0:
			prochaine_ferme = _jouer_le_tour(ville, plan, construit, prochaine_ferme, mois)
		if grandeurs:
			ville.tresor -= SURCOUT_D_UN_TERRAIN * maxi(0, ReglesVille.compter_batiments(ville, DonneesMaisons.BATIMENT_HABITATION) - terrains_avant)
		var depense := tresor_avant - ville.tresor
		var sacrifice_complet := ReglesDepenses.tribut_prevu(ville)
		var a_propager: Array[Vector2i] = []
		if _jubile:
			a_propager = _appliquer_la_limite_des_postes(ville, annee)
		var rapport := ReglesTemps.passer_un_mois(ville, hasard)
		impots_du_mois_dernier = int(rapport["impots"])
		if int(rapport.get("quartiers_eteints", 0)) > 0:
			_eteints_cette_partie += 1
		var jugement: Dictionary = rapport["decret"]
		if not jugement.is_empty():
			var compte: Array = _bilan_des_decrets.get(jugement["decret"], [0, 0])
			compte[0 if jugement["respecte"] else 1] += 1
			_bilan_des_decrets[jugement["decret"]] = compte
			penalites += int(jugement["penalite"])
		if grandeurs:
			_monter_en_un_mois(ville)
		_compter_les_flammes(ville, annee, rapport)
		if _jubile:
			var seconde_serie := _allumer_une_seconde_fois(ville)
			annee["feux"] = int(annee["feux"]) + seconde_serie
			annee["j_seconde_serie"] = int(annee.get("j_seconde_serie", 0)) + seconde_serie
			annee["j_propagees"] = int(annee.get("j_propagees", 0)) + _propager(ville, a_propager)
		MesuresFines.noter_les_rangs(suivi, ville)
		if grandeurs and mois_des_palais == 0 and _compter_les_palais(ville, false) >= palais_vises:
			mois_des_palais = (mois - 1) % 12 + 1
		Mesures.noter_le_mois(annee, ville, rapport, depense)
		if _jeune or (_an_du_jeune > 0 and (mois - 1) / 12 + 1 == _an_du_jeune):
			# Essai du Jeûne Royal : la moitié de ce qui a été mangé revient dans les entrepôts ;
			# ce qui n'y tient pas est compté comme vendu au Roi.
			var rendu := int(rapport["ble_consomme"]) / 2
			var place := maxi(0, ReglesVille.capacite_de_stockage(ville) - ville.ble)
			ville.ble += mini(rendu, place)
			annee["vendues"] = int(annee["vendues"]) + maxi(0, rendu - place)
		annee["gaspille"] = int(annee.get("gaspille", 0)) + gaspille
		if mois % 12 == 0:
			mesures[mois / 12] = Mesures.fin_d_annee(annee, ville)
			var m12: Dictionary = mesures[mois / 12]
			m12.merge(MesuresFines.bilan_des_rangs(suivi))
			m12.merge(MesuresFines.analyse_de_la_veille(ville))
			m12.merge(MesuresFines.analyse_des_odeurs(ville))
			var en_cours := 0
			for c in ville.carte.cases:
				if c.en_feu:
					en_cours += 1
			m12["j_en_cours"] = en_cours
			m12.merge(MesuresFines.analyse_des_veilles(ville))
			if _jubile:
				print("JUB|%d|%d|%d|%d|%d|%d" % [graine, mois / 12, m12["eteints"], m12.get("j_non_prises", 0), m12["brules"], m12["postes"]])
			if _an_du_jeune > 0 and mois / 12 == _an_du_jeune:
				print("JEU|%d|%d|vendues %d|consommation du mois 12 : %d|ames %d|stockage %d" % [graine, mois / 12, m12["vendues"], m12["consommation"],
					m12["ames"], ReglesVille.capacite_de_stockage(ville)])
			if grandeurs:
				print("GRC|%d|%d|palais %d>%d|vises %d au mois %d|habitations %d|quartier : %d terrains, %d occupes, %d palais, %d oboles|travailleurs %d/%d|tresor %d|arret max %d" % [
					graine, mois / 12, m12["palais_debut"], m12["palais_fin"], palais_vises, mois_des_palais, m12["habitations_fin"],
					_quartier_du_sud.size(), _compter_le_quartier(ville, 1), _compter_les_palais(ville, true), _cout_du_quartier(ville),
					m12["travailleurs_utilises"], m12["travailleurs"], ville.tresor, m12["arret_max"]])
			annee = Mesures.nouvelle_annee(ville)
		if rapport["tribut"] > 0:
			sacrifices += 1
			if rapport["controle"]:
				controles += 1
				gain_de_l_audit -= rapport["amende"]
			else:
				# Approché : les âmes sont comptées juste avant le mois.
				gain_de_l_audit += maxi(0, sacrifice_complet - rapport["tribut"])
		var population := ReglesMaisons.population(ville)
		pic = maxi(pic, population)
		for palier in PALIERS:
			if population >= palier and not paliers.has(palier):
				paliers[palier] = mois
		if mois % 12 == 0:
			tresors[mois / 12] = ville.tresor
			# 2026-12-01 : combien une révolte détruirait à cette taille de ville (REGLES.md 10.7).
			if OS.get_cmdline_user_args().has("--revolte"):
				print("    an %2d : %5d âmes, une révolte détruirait %d bâtiments" % [mois / 12, population,
						ReglesMecontentement.batiments_detruits_par_l_emeute(ville)])
		if mois == 96:
			_quartiers_an_8.append(ville.quartiers_illumines)
			if OS.get_cmdline_user_args().has("--analyse-quartiers"):
				_analyser_les_quartiers(ville, graine)
		if mois_de_victoire == 0 and population >= DonneesScenario.PALIERS_D_AMES[1]:
			mois_de_victoire = mois
		if detail and (mois % 12 == 0 or (mois_en_detail and mois > 60 and mois <= 84)):
			print("    an %2d m%2d : %5d âmes, trésor %6d, mécont. %3d, arrêt %2d, offrandes %4d, sans oubli %3d, disette %d, impôt %s%s, sacrifice %d, quartiers %d" % [
				(mois - 1) / 12 + 1, (mois - 1) % 12 + 1, population, ville.tresor, ville.mecontentement,
				rapport["travail"]["batiments_a_l_arret"], ville.ble, ReglesMecontentement.habitations_sans_eau(ville),
				ville.mois_de_famine, ville.taux_d_impot, " REFUSÉ" if rapport["impot_refuse"] else "", rapport["tribut"],
				ville.quartiers_illumines])
		# La victoire ne termine pas la mesure : on veut voir si la ville tient 10 ans.
		if rapport["defaite"] and mois_de_victoire == 0:
			fin = "défaite (%s) %s" % [ville.raison_de_la_fin, _date(mois)]
			break

	var batiments := 0
	for c in ville.carte.cases:
		if c.batiment != Case.AUCUN_BATIMENT:
			batiments += 1
	print("%6d | %-9s | %10d | %10d | %6d | %9d | %8d | %s" % [
		graine, "non" if mois_de_victoire == 0 else "an %d m%d" % [(mois_de_victoire - 1) / 12 + 1, (mois_de_victoire - 1) % 12 + 1],
		pic, ReglesMaisons.population(ville), ville.tresor, batiments,
		ReglesVille.compter_batiments(ville, VIGILES), fin])
	_penalites_par_partie.append(penalites)
	_sceaux_par_partie.append(ville.sceaux)
	_etages_par_partie.append(ville.etages_du_colosse)
	_scores_par_partie.append(ReglesScenario.score(ville))
	_quartiers_an_10.append(ville.quartiers_illumines)
	_mois_de_quartiers_eteints.append(_eteints_cette_partie)
	_eteints_cette_partie = 0
	for etage: int in _etages_bates_le_mois:
		if not _ans_des_etages.has(etage):
			_ans_des_etages[etage] = []
		_ans_des_etages[etage].append(_etages_bates_le_mois[etage])
	_etages_bates_le_mois = {}
	return {"mois_de_victoire": mois_de_victoire, "pic": pic, "paliers": paliers, "tresors": tresors,
			"gain_de_l_audit": gain_de_l_audit, "controles": controles, "sacrifices": sacrifices, "mesures": mesures}


## Essai du Jubilé, la limite « un poste éteint une flamme par mois ». Avant que le jeu règle les
## flammes : dans l'ordre de lecture de la carte, chaque flamme prend le premier poste libre à
## portée. Une flamme à portée d'un poste, mais sans poste libre, n'est pas prise en charge :
## l'outil rase le bâtiment, comme le jeu le fait pour un bâtiment brûlé. Rend les cases voisines,
## que `_propager` allumera après le mois (une chance sur quatre, comme dans le jeu).
func _appliquer_la_limite_des_postes(ville: Ville, annee: Dictionary) -> Array[Vector2i]:
	var a_propager: Array[Vector2i] = []
	var rayon: int = DonneesBatiments.BATIMENTS[VIGILES]["rayon"]
	var carte := ville.carte
	var postes: Array[Vector2i] = []
	for index in carte.cases.size():
		var c := carte.cases[index]
		if c.batiment == VIGILES and not c.est_a_l_arret():
			postes.append(Vector2i(index % carte.largeur, index / carte.largeur))
	var pris := {}
	for index in carte.cases.size():
		var c := carte.cases[index]
		if not c.en_feu:
			continue
		var p := Vector2i(index % carte.largeur, index / carte.largeur)
		var a_portee := false
		var prise := false
		for poste in postes:
			if ReglesRayons.est_dans_le_rayon(poste.x, poste.y, p.x, p.y, rayon):
				a_portee = true
				if not pris.has(poste):
					pris[poste] = true
					prise = true
					break
		if a_portee and not prise:
			annee["j_non_prises"] = int(annee.get("j_non_prises", 0)) + 1
			ReglesVille.raser(ville, p.x, p.y)
			c.en_feu = false
			for d in ReglesImprevus.QUATRE_COTES:
				a_propager.append(p + d)
	return a_propager


func _propager(ville: Ville, voisines: Array[Vector2i]) -> int:
	var allumees := 0
	for v in voisines:
		if not ReglesCarte.est_dans_la_carte(ville.carte, v.x, v.y):
			continue
		var c := ReglesCarte.lire_case(ville.carte, v.x, v.y)
		if ReglesImprevus.peut_bruler(c) and not c.en_feu and randf() < DonneesImprevus.CHANCE_DE_PROPAGATION:
			c.en_feu = true
			allumees += 1
	return allumees


## Les flammes apparues dans le jeu ce mois-ci, et celles qui touchent un bâtiment brûlé ce
## mois-ci (elles viennent très probablement d'une propagation).
func _compter_les_flammes(_ville: Ville, annee: Dictionary, rapport: Dictionary) -> void:
	var imprevus: Dictionary = rapport["imprevus"]
	var apparues: Array = imprevus["nouveaux_feux"]
	annee["j_apparues_jeu"] = int(annee.get("j_apparues_jeu", 0)) + apparues.size()
	var voisines := 0
	for feu: Vector2i in apparues:
		for brule: Dictionary in imprevus["batiments_brules"]:
			if absi(feu.x - int(brule["x"])) + absi(feu.y - int(brule["y"])) == 1:
				voisines += 1
				break
	annee["j_voisines"] = int(annee.get("j_voisines", 0)) + voisines


## Un second poste tout près du premier (le joueur qui se prépare au Jubilé).
func _poser_un_second_poste(ville: Ville, premier: Vector2i, reserve: int) -> void:
	for distance in [1, 2]:
		for dy in range(-distance, distance + 1):
			for dx in range(-distance, distance + 1):
				var x := premier.x + dx
				var y := premier.y + dy
				if ReglesVille._peut_poser(ville, x, y).ok and not _est_reservee(x, y):
					_construire_si_possible(ville, VIGILES, x, y, reserve)
					return


## Essai des Grandeurs : un quartier de plus sur la bande sud de la carte. Une rue (rangée 45),
## deux rangées de terrains (44 et 46), des services sur la rangée 47 (les marchés de la rangée 42
## suffisent : un marché collé aux habitations les bloquerait au rang de caveau).
const SERVICES_DU_SUD: Array[String] = ["thermes", "puits", "ecole", "temple", "theatre"]


func _ouvrir_le_quartier_du_sud(plan: Array, construit: Array[bool]) -> void:
	var colonnes := range(13, 48)
	var ajout: Array = []
	for x: int in colonnes:
		ajout.append(["route", x, 45])
	for x: int in colonnes:
		if SERVICES_DU_SUD[(x - 13) % SERVICES_DU_SUD.size()] in ["puits", "thermes"]:
			ajout.append([SERVICES_DU_SUD[(x - 13) % SERVICES_DU_SUD.size()], x, 47])
	for y: int in [44, 46]:
		for x: int in colonnes:
			ajout.append(["parcelle", x, y])
			_quartier_du_sud[_t(x, y)] = true
	for x: int in colonnes:
		if not SERVICES_DU_SUD[(x - 13) % SERVICES_DU_SUD.size()] in ["puits", "thermes"]:
			ajout.append([SERVICES_DU_SUD[(x - 13) % SERVICES_DU_SUD.size()], x, 47])
	plan.append_array(_plan_tourne(ajout))
	var debut := construit.size()
	construit.resize(plan.size())
	for i in range(debut, plan.size()):
		construit[i] = false
		_cases_du_plan[Vector2i(plan[i][1], plan[i][2])] = true


## Sous le Décret des Grandeurs, une habitation monte en rang en 1 mois : dès que le jeu a compté
## un mois de patience, l'outil la fait monter (au lieu d'attendre le second mois).
func _monter_en_un_mois(ville: Ville) -> void:
	var niveaux := DonneesMaisons.NIVEAUX_MAISON
	for c in ville.carte.cases:
		if c.maison != null and c.maison.mois_de_patience >= 1:
			var rang := ReglesMaisons.rang_de(c.maison.niveau)
			if rang + 1 < niveaux.size():
				c.maison.niveau = niveaux[rang + 1]
				c.maison.mois_de_patience = 0


func _compter_les_palais(ville: Ville, seulement_le_quartier: bool) -> int:
	var palais := 0
	var plus_haut: String = DonneesMaisons.NIVEAUX_MAISON[DonneesMaisons.NIVEAUX_MAISON.size() - 1]
	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		if c.maison == null or c.maison.niveau != plus_haut:
			continue
		if seulement_le_quartier and not _quartier_du_sud.has(Vector2i(index % ville.carte.largeur, index / ville.carte.largeur)):
			continue
		palais += 1
	return palais


## Les terrains du quartier qui ont au moins ce rang.
func _compter_le_quartier(ville: Ville, rang_minimum: int) -> int:
	var total := 0
	for p: Vector2i in _quartier_du_sud:
		var c := ReglesCarte.lire_case(ville.carte, p.x, p.y)
		if c.maison != null and ReglesMaisons.rang_de(c.maison.niveau) >= rang_minimum:
			total += 1
	return total


## Ce que le quartier a coûté, tel qu'il est debout : rue, services de la rangée 47, terrains à 50 oboles.
func _cout_du_quartier(ville: Ville) -> int:
	var cout := 0
	for y: int in [44, 45, 46, 47]:
		for x in range(13, 48):
			var q := _t(x, y)
			var c := ReglesCarte.lire_case(ville.carte, q.x, q.y)
			if c.batiment == Case.AUCUN_BATIMENT:
				continue
			cout += ReglesVille.cout_de(c.batiment)
			if c.maison != null:
				cout += SURCOUT_D_UN_TERRAIN
	return cout


## Rend le nombre de flammes allumées. Rien pendant l'an 1, comme dans le jeu.
func _allumer_une_seconde_fois(ville: Ville) -> int:
	if ville.date.an <= DonneesImprevus.DERNIERE_ANNEE_SANS_INCENDIE:
		return 0
	var allumes := 0
	var eau: PackedByteArray = ReglesRayons.couverture_de_la_ville(ville)["eau"]
	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		if c.en_feu or not ReglesImprevus.peut_bruler(c):
			continue
		var x := index % ville.carte.largeur
		var y := index / ville.carte.largeur
		var protege := eau[index] != 0 or ReglesImprevus.pres_de_la_riviere(ville, x, y)
		if randf() < ReglesImprevus._chance_de_feu_selon(protege):
			c.en_feu = true
			allumes += 1
	return allumes


## Le joueur maladroit pose puis démolit des bassins, jusqu'à avoir perdu sa part des impôts.
func _gaspiller(ville: Ville, impots: int) -> void:
	var a_perdre := impots * _gaspillage / 100
	var prix := ReglesVille.cout_de(BATIMENT_GASPILLE)
	if a_perdre < prix:
		return
	var libre := Vector2i(-1, -1)
	for index in ville.carte.cases.size():
		var x := index % ville.carte.largeur
		var y := index / ville.carte.largeur
		if ReglesVille._peut_poser(ville, x, y).ok and not _est_reservee(x, y):
			libre = Vector2i(x, y)
			break
	while libre.x >= 0 and a_perdre >= prix and ville.tresor >= prix:
		if not ReglesVille.construire(ville, BATIMENT_GASPILLE, libre.x, libre.y).ok:
			return
		ReglesVille.demolir(ville, libre.x, libre.y)
		a_perdre -= prix


## Ce que le joueur fait entre deux mois. Rend l'index de la prochaine ferme.
func _jouer_le_tour(ville: Ville, plan: Array, construit: Array[bool], prochaine_ferme: int, mois: int) -> int:
	_regler_l_impot(ville)
	if _declaration != ville.declaration and ReglesDepenses.peut_declarer(ville):
		ReglesDepenses.changer_la_declaration(ville, _declaration)
	var reserve := _reserve(ville)
	if ville.decret != "deuil":
		_cases_en_deuil.clear()
	if _joue_les_decrets:
		_jouer_le_decret(ville, reserve)
		# « Garder de l'or » (REGLES.md 21.6) : il met l'or demandé de côté petit à petit, comme la taxe du Roi
		# (rien en janvier, tout en décembre).
		if ville.decret == "garder_l_or":
			var part := float(ville.date.mois) / float(DonneesTemps.MOIS_PAR_AN)
			reserve += int(int(ReglesDecrets.progression(ville)["cible"]) * part)
	# Le Colosse (REGLES.md, 17.3) : il bâtit l'étage dès qu'un sceau attend et que l'argent dépasse sa réserve.
	while ReglesColosse.a_un_sceau_en_attente(ville) \
			and ville.tresor - ReglesColosse.cout_du_prochain_etage(ville) \
				>= maxi(reserve, ReglesDepenses.tribut_prevu(ville) + ReglesDepenses.entretien_du_mois(ville)):
		ReglesColosse.batir_l_etage(ville)
		_etages_bates_le_mois[ville.etages_du_colosse] = ville.date.an
	# Nouvelles terres (REGLES.md, 23) : il achète une terre dès que le Roi la vend et qu'il lui reste de quoi payer la
	# taxe et les frais (la même prudence que pour le Colosse), puis ajoute son plan à la suite du sien.
	if not _sans_terres:
		_acheter_une_terre(ville, plan, construit, reserve)

	# 1. L'urgence : un feu sans gardiens à portée (on a un mois pour réagir).
	_proteger(ville, reserve, true)
	# 2. Remettre debout ce qui a été détruit.
	_reconstruire(ville, plan, construit, reserve)
	# 2 bis. L'oubli : un puits là où une habitation n'en a pas (un rocher a pris la place prévue).
	_donner_l_oubli(ville, reserve)
	# 3. Les offrandes : un jardin de plus dès que la récolte ne suit plus.
	prochaine_ferme = _nourrir(ville, prochaine_ferme, mini(reserve, ReglesDepenses.entretien_du_mois(ville) + MARGE_DE_TRESOR))
	# 4. Des gardiens partout, avant que les flammes errantes commencent.
	if mois >= MOIS_DES_PREMIERS_GARDIENS:
		_proteger(ville, reserve, false)
	# 5. La suite du plan.
	_avancer_le_plan(ville, plan, construit, reserve)
	return prochaine_ferme


## --sans-terres : il n'achète jamais de terre (pour comparer avec avant).
var _sans_terres := false
## L'an de chaque terre achetée, pour les mesures.
var _terres_achetees_l_an: Array[int] = []


func _acheter_une_terre(ville: Ville, plan: Array, construit: Array[bool], reserve: int) -> void:
	if not ReglesTerres.a_des_terres(ville):
		return
	var prix := ReglesTerres.prix_de_la_prochaine(ville)
	if prix < 0 or ville.terres_achetees.size() >= ReglesTerres.nombre_permis(ville):
		return
	if ville.tresor - prix < maxi(reserve, ReglesDepenses.tribut_prevu(ville) + ReglesDepenses.entretien_du_mois(ville)):
		return
	# La terre où il y a le plus de terre constructible.
	var meilleure := ""
	var meilleure_place := -1
	for terre in DonneesTerres.TERRES:
		if ville.terres_achetees.has(terre):
			continue
		var place := 0
		for c in ReglesTerres.cases_de(terre):
			if ReglesCarte.lire_case(ville.carte, c.x, c.y).terrain == "herbe":
				place += 1
		if place > meilleure_place:
			meilleure = terre
			meilleure_place = place
	if ReglesTerres.acheter(ville, meilleure) != ReglesTerres.ACHAT_POSSIBLE:
		return
	_terres_achetees_l_an.append(ville.date.an)
	var ajout := PlanDuJoueur.plan_d_une_terre(meilleure)
	plan.append_array(ajout)
	for i in ajout.size():
		construit.append(false)


func _regler_l_impot(ville: Ville) -> void:
	# Session « jouable » : comme un joueur qui lit l'alerte « Taxe du Roi : il manque … », il remonte l'impôt quand la
	# taxe qui approche dépasse son trésor, si la colère reste sous le seuil qui l'inquiète.
	if ReglesDepenses.tribut_en_approche(ville.date) and ville.date.an >= DonneesEconomie.PREMIER_AN_DU_TRIBUT \
			and ReglesDepenses.tribut_declare(ville, ville.declaration) > ville.tresor \
			and ville.mecontentement < MECONTENTEMENT_QUI_INQUIETE:
		ReglesDepenses.changer_le_taux_d_impot(ville, "normal")
		return
	if ville.mecontentement >= MECONTENTEMENT_QUI_INQUIETE:
		ReglesDepenses.changer_le_taux_d_impot(ville, "bas")
	elif ville.mecontentement <= MECONTENTEMENT_CALME:
		ReglesDepenses.changer_le_taux_d_impot(ville, "normal")


## L'argent auquel le joueur ne touche pas : l'entretien du mois, une petite
## marge, et la part du sacrifice déjà « gagnée » depuis le début de l'année.
func _reserve(ville: Ville) -> int:
	var reserve := ReglesDepenses.entretien_du_mois(ville) + MARGE_DE_TRESOR
	if ville.date.an >= DonneesEconomie.PREMIER_AN_DU_TRIBUT:
		var mois_restants := ReglesDepenses.mois_avant_le_tribut(ville.date)
		var part := float(DonneesTemps.MOIS_PAR_AN - mois_restants) / float(DonneesTemps.MOIS_PAR_AN)
		reserve += int(ReglesDepenses.tribut_prevu(ville) * part)
	return reserve


func _travailleurs_libres(ville: Ville) -> int:
	return ReglesMainDOeuvre.travailleurs_disponibles(ville) - int(ReglesMainDOeuvre.bilan(ville)["utilises"])


## Construit si la case est libre, si l'argent reste au-dessus de la réserve et
## s'il y a assez de travailleurs pour faire tourner le bâtiment.
func _construire_si_possible(ville: Ville, batiment: String, x: int, y: int, reserve: int) -> bool:
	if _joue_les_decrets and ville.decret == "silence" and batiment in DonneesDecrets.DEFINITIONS["silence"]["batiments"]:
		return false
	if _en_deuil(ville, batiment):
		return false
	if ville.tresor - ReglesVille.cout_de(batiment) < reserve:
		return false
	if ReglesMainDOeuvre.travailleurs_de(batiment) > _travailleurs_libres(ville):
		return false
	return ReglesVille.construire(ville, batiment, x, y).ok


func _reconstruire(ville: Ville, plan: Array, construit: Array[bool], reserve: int) -> void:
	for i in plan.size():
		if not construit[i]:
			continue
		var p: Array = plan[i]
		# « Deuil » : le lieu démoli pour le Roi n'est pas reconstruit avant la fin de l'année.
		if _cases_en_deuil.has(Vector2i(p[1], p[2])):
			continue
		if ReglesCarte.lire_case(ville.carte, p[1], p[2]).batiment == Case.AUCUN_BATIMENT:
			_construire_si_possible(ville, p[0], p[1], p[2], reserve)


func _nourrir(ville: Ville, prochaine_ferme: int, reserve: int) -> int:
	var terres := _terres_a_jardins
	# Un entrepôt de plus quand la récolte d'un mois dépasse la moitié de la place totale.
	if ReglesTemps.production_du_mois(ville) * 2 > ReglesVille.capacite_de_stockage(ville):
		prochaine_ferme = _poser_sur_la_prochaine_terre(ville, "grenier", prochaine_ferme, reserve)
	while prochaine_ferme < terres.size() \
			and ReglesTemps.production_du_mois(ville) < ReglesTemps.consommation_du_mois(ville) * MARGE_D_OFFRANDES + 10:
		var avant := prochaine_ferme
		prochaine_ferme = _poser_sur_la_prochaine_terre(ville, "ferme", prochaine_ferme, reserve)
		if prochaine_ferme == avant:
			break
		ReglesMainDOeuvre.repartir(ville)
	return prochaine_ferme


## Pose le bâtiment sur la prochaine terre libre de la liste. Rend l'index suivant, ou le même
## index s'il n'a pas pu construire (argent ou travailleurs).
func _poser_sur_la_prochaine_terre(ville: Ville, batiment: String, index: int, reserve: int) -> int:
	var terres := _terres_a_jardins
	while index < terres.size():
		var t: Array = terres[index]
		if ReglesCarte.lire_case(ville.carte, t[0], t[1]).batiment != Case.AUCUN_BATIMENT:
			index += 1
			continue
		if not _construire_si_possible(ville, batiment, t[0], t[1], reserve):
			return index
		return index + 1
	return index


## Les terres où le joueur met ses jardins et ses entrepôts : d'abord celles du plan d'origine,
## puis toute la bande ouest de la carte (loin des maisons : jardins et entrepôts les gênent).
var _terres_a_jardins: Array = []

const BANDE_OUEST: int = 9


func _terres_de_l_ouest(ville: Ville, plan: Array) -> Array:
	var prises := {}
	for p in plan:
		prises[Vector2i(p[1], p[2])] = true
	var terres: Array = _fermes()
	for f in terres:
		prises[Vector2i(f[0], f[1])] = true
	for y in ville.carte.hauteur:
		for x in range(0, BANDE_OUEST + 1):
			var q := _t(x, y)
			if not prises.has(q) and ReglesVille._peut_poser(ville, q.x, q.y).ok:
				terres.append([q.x, q.y])
	return terres


## Le plan d'origine (le coin nord-ouest), puis les mêmes quartiers répétés sur la nouvelle
## terre : au sud du coin d'origine, et sur toute la colonne est.
const SERVICES_D_UNE_RANGEE: Array[String] = ["thermes", "puits", "ecole", "marche", "temple", "theatre"]
const ORDRE_DES_SERVICES: Array[String] = ["puits", "marche", "thermes", "temple", "theatre", "ecole"]


func _plan_etendu() -> Array:
	return _plan_tourne(_plan_d_origine())


## Le plan tel qu'il est dessiné pour la carte classique (avant la symétrie).
func _plan_d_origine() -> Array:
	var plan: Array = PlanDuJoueur.plan_du_coeur()
	for y0: int in [30, 36]:
		_ajouter_un_quartier(plan, [[13, 20], [21, 29]], y0)
	for y0: int in [0, 6, 12, 18, 24, 30, 36]:
		_ajouter_un_quartier(plan, [[31, 38], [39, 47]], y0)
	return plan


# ─── Une carte à numéro (--carte N) : le plan retourné ou tourné pour suivre la rivière ───

## Laquelle des 8 symétries du carré on applique au plan (0 : aucune). Bit 4 : on échange x et y ; bit 1 : miroir
## gauche-droite ; bit 2 : miroir haut-bas.
var _symetrie: int = 0
## --symetrie N (0 à 7) : impose la symétrie au lieu de la deviner (la deviner d'après la carte se trompe parfois).
var _symetrie_forcee: int = -1


## La case de la carte où va la case (x, y) du plan.
func _t(x: int, y: int) -> Vector2i:
	# Nouvelles terres : le plan est écrit sur le cœur ; il est d'abord décalé sur la carte (le cœur est au milieu,
	# donc les symétries de la carte restent celles du cœur).
	var cote := DonneesCarte.LARGEUR_CARTE
	x += DonneesCarte.DECALAGE_DU_COEUR
	y += DonneesCarte.DECALAGE_DU_COEUR
	var p := Vector2i(y, x) if _symetrie & 4 else Vector2i(x, y)
	if _symetrie & 1:
		p.x = cote - 1 - p.x
	if _symetrie & 2:
		p.y = DonneesCarte.HAUTEUR_CARTE - 1 - p.y
	return p


func _plan_tourne(plan: Array) -> Array:
	var tourne: Array = []
	for e: Array in plan:
		var q := _t(e[1], e[2])
		tourne.append([e[0], q.x, q.y])
	return tourne


## Les jardins du plan d'origine, une fois la symétrie appliquée.
func _fermes() -> Array:
	var fermes: Array = []
	for f: Array in PlanDuJoueur.FERMES:
		var q := _t(f[0], f[1])
		fermes.append([q.x, q.y])
	return fermes


## Garde la symétrie où le plus de cases du plan sont constructibles (un jardin près de la rivière compte triple).
## La carte classique garde le plan tel quel (les mesures d'avant restent identiques).
func _choisir_la_symetrie(ville: Ville) -> void:
	_symetrie = 0
	_cases_du_plan.clear()
	if _symetrie_forcee >= 0:
		_symetrie = _symetrie_forcee
		return
	if _numero_de_carte == DonneesGeneration.NUMERO_CLASSIQUE:
		return
	var origine := _plan_d_origine()
	var meilleure := -1
	var choisie := 0
	for sym in 8:
		_symetrie = sym
		var note := 0
		for e: Array in origine:
			var q := _t(e[1], e[2])
			if ReglesVille._peut_poser(ville, q.x, q.y).ok:
				note += 1
		for f: Array in PlanDuJoueur.FERMES:
			var q := _t(f[0], f[1])
			if ReglesVille._peut_poser(ville, q.x, q.y).ok and ReglesImprevus.pres_de_la_riviere(ville, q.x, q.y):
				note += 3
		if note > meilleure:
			meilleure = note
			choisie = sym
	_symetrie = choisie


## Un quartier : une rue (y0 + 3), deux rangées de maisons (y0 + 2 et y0 + 4), une rangée de
## services au-dessus (y0) et une au-dessous (y0 + 6). L'oubli et les offrandes d'abord.
func _ajouter_un_quartier(plan: Array, morceaux: Array, y0: int) -> void:
	for m: Array in morceaux:
		var services: Array = []
		for x in range(m[0], m[1] + 1):
			services.append([SERVICES_D_UNE_RANGEE[(x - m[0]) % SERVICES_D_UNE_RANGEE.size()], x])
		services.sort_custom(func(a: Array, b: Array) -> bool: return ORDRE_DES_SERVICES.find(a[0]) < ORDRE_DES_SERVICES.find(b[0]))
		for x in range(m[0], m[1] + 1):
			plan.append(["route", x, y0 + 3])
		for rangee: int in [y0, y0 + 6]:
			for sv: Array in services.slice(0, 3):
				plan.append([sv[0], sv[1], rangee])
		for rangee: int in [y0 + 2, y0 + 4]:
			for x in range(m[0], m[1] + 1):
				plan.append(["parcelle", x, rangee])
		for rangee: int in [y0, y0 + 6]:
			for sv: Array in services.slice(3):
				plan.append([sv[0], sv[1], rangee])


func _avancer_le_plan(ville: Ville, plan: Array, construit: Array[bool], reserve: int) -> void:
	for i in plan.size():
		if construit[i]:
			continue
		var p: Array = plan[i]
		if ReglesCarte.lire_case(ville.carte, p[1], p[2]).batiment != Case.AUCUN_BATIMENT:
			construit[i] = true # déjà là (un jardin posé par _nourrir, par exemple)
			continue
		if ville.tresor - ReglesVille.cout_de(p[0]) < reserve:
			return # plus d'argent : la suite attendra le mois prochain
		if ReglesMainDOeuvre.travailleurs_de(p[0]) > _travailleurs_libres(ville):
			return # pas assez de bras : on attend que les maisons se remplissent
		# Un bâtiment encore sous cadenas (REGLES.md, 18) reste dans le plan : on passe à la suite, il sera bâti
		# quand il s'ouvrira.
		if not ReglesOuverture.est_ouvert(ville, p[0]):
			continue
		# « Deuil » (21.6) : pas de nouveau lieu de culte ou de loisirs cette année ; il attend l'an prochain.
		if _en_deuil(ville, p[0]):
			continue
		var res := ReglesVille.construire(ville, p[0], p[1], p[2])
		# Une case où on ne peut pas bâtir (rocher…) est rayée du plan.
		construit[i] = true
		if not res.ok and res.raison == Resultat.FONDS_INSUFFISANTS:
			construit[i] = false
			return


## Un puits près de chaque habitation occupée qui n'a pas l'oubli (quelques-uns par mois).
const PUITS_PAR_MOIS: int = 4


func _donner_l_oubli(ville: Ville, reserve: int) -> void:
	var rayon: int = DonneesBatiments.BATIMENTS["puits"]["rayon"]
	var poses := 0
	for m in ReglesMecontentement.habitations_occupees(ville):
		if poses >= PUITS_PAR_MOIS:
			return
		var mx: int = m["x"]
		var my: int = m["y"]
		if ReglesRayons.est_couvert_par(ville, "eau", mx, my):
			continue
		# La case libre la plus proche de l'habitation, hors du plan.
		var meilleure := Vector2i(-1, -1)
		var meilleure_distance := 99
		for y in range(my - rayon, my + rayon + 1):
			for x in range(mx - rayon, mx + rayon + 1):
				var distance := maxi(absi(x - mx), absi(y - my))
				if distance < meilleure_distance and ReglesVille._peut_poser(ville, x, y).ok and not _est_reservee(x, y):
					meilleure_distance = distance
					meilleure = Vector2i(x, y)
		if meilleure.x >= 0 and _construire_si_possible(ville, "puits", meilleure.x, meilleure.y, reserve):
			poses += 1


## Pose des postes de gardiens. `seulement_les_feux` : ne s'occuper que des
## bâtiments qui brûlent en ce moment.
func _proteger(ville: Ville, reserve: int, seulement_les_feux: bool) -> void:
	var rayon: int = DonneesBatiments.BATIMENTS[VIGILES]["rayon"]
	var carte := ville.carte
	while true:
		var a_proteger: Array[Vector2i] = []
		for index in carte.cases.size():
			var c := carte.cases[index]
			if not ReglesImprevus.peut_bruler(c) or (seulement_les_feux and not c.en_feu):
				continue
			var p := Vector2i(index % carte.largeur, index / carte.largeur)
			if not ReglesImprevus.protege_par_les_vigiles(ville, p.x, p.y):
				a_proteger.append(p)
		if a_proteger.is_empty():
			return

		# La meilleure case libre autour du premier bâtiment sans protection :
		# celle d'où un poste en couvre le plus.
		var cible := a_proteger[0]
		var meilleure := Vector2i(-1, -1)
		var meilleur_compte := 0
		for y in range(cible.y - rayon, cible.y + rayon + 1):
			for x in range(cible.x - rayon, cible.x + rayon + 1):
				if not ReglesVille._peut_poser(ville, x, y).ok or _est_reservee(x, y):
					continue
				var compte := 0
				for p in a_proteger:
					if ReglesRayons.est_dans_le_rayon(x, y, p.x, p.y, rayon):
						compte += 1
				if compte > meilleur_compte:
					meilleur_compte = compte
					meilleure = Vector2i(x, y)
		if meilleure.x < 0 or not _construire_si_possible(ville, VIGILES, meilleure.x, meilleure.y, reserve):
			return
		if _renfort:
			_poser_un_second_poste(ville, meilleure, reserve)
		ReglesMainDOeuvre.repartir(ville)


var _cases_du_plan: Dictionary = {}


## Une case que le plan de ville compte utiliser : on n'y met pas de gardiens.
func _est_reservee(x: int, y: int) -> bool:
	if _cases_du_plan.is_empty():
		for p in _plan_etendu():
			_cases_du_plan[Vector2i(p[1], p[2])] = true
		# Seuls les jardins du plan d'origine sont réservés : dans la bande ouest, les
		# gardiens passent d'abord (les jardins prennent la terre libre suivante).
		for f in _fermes():
			_cases_du_plan[Vector2i(f[0], f[1])] = true
	return _cases_du_plan.has(Vector2i(x, y))


# ─── Les décrets du Roi (REGLES.md, section 15 ; session D4) ───

## Le joueur tient le décret de l'année quand une action simple y suffit : poser des Autels du souvenir
## (Veillées) ou des Postes des gardiens (Gardiens) près des habitations, ne poser aucun Bassin d'oubli
## (Silence, voir _construire_si_possible). « Ville vivante » et « Grande ville » ne demandent rien de plus
## que son plan : il ne fait rien de spécial (ce que mesure aussi le bilan).
func _jouer_le_decret(ville: Ville, reserve: int) -> void:
	if ville.decret == DonneesDecrets.AUCUN:
		return
	var progression := ReglesDecrets.progression(ville)
	if progression["rempli"]:
		return
	var definition: Dictionary = DonneesDecrets.DEFINITIONS[ville.decret]
	if definition["genre"] == "perte_de_batiments" and _joue_les_decrets:
		for i in int(progression["cible"]) - int(progression["valeur"]):
			# Le lieu qui prive le moins de maisons : le même conseil que le panneau du joueur (ReglesDecrets).
			var lieu := ReglesDecrets.lieu_conseille_pour_le_deuil(ville)
			if lieu.x < 0:
				return
			ReglesVille.demolir(ville, lieu.x, lieu.y)
			_cases_en_deuil[lieu] = true
		return
	if definition["genre"] in ["gain_de_batiments", "batiments_presents", "batiments_par_habitations"]:
		var manque: int = int(progression["cible"]) - int(progression["valeur"])
		for i in manque:
			if not _poser_pres_des_habitations(ville, definition["batiment"], reserve):
				return


## Pose ce bâtiment sur la première case libre voisine d'une habitation occupée (hors des cases du plan).
func _poser_pres_des_habitations(ville: Ville, batiment: String, reserve: int) -> bool:
	for m in ReglesMecontentement.habitations_occupees(ville):
		var mx: int = m["x"]
		var my: int = m["y"]
		for y in range(my - 1, my + 2):
			for x in range(mx - 1, mx + 2):
				if ReglesVille._peut_poser(ville, x, y).ok and not _est_reservee(x, y) \
						and _construire_si_possible(ville, batiment, x, y, reserve):
					return true
	return false


func _afficher_le_bilan_des_decrets(parties: int) -> void:
	if _bilan_des_decrets.is_empty():
		return
	print("")
	print("Décrets (%s) : caprice | tenus | ratés" % ("joués" if _joue_les_decrets else "ignorés"))
	var tenus := 0
	var rates := 0
	for caprice in DonneesDecrets.CAPRICES:
		var compte: Array = _bilan_des_decrets.get(caprice, [0, 0])
		tenus += int(compte[0])
		rates += int(compte[1])
		print("  %-14s | %5d | %5d" % [DonneesDecrets.DEFINITIONS[caprice]["nom"], compte[0], compte[1]])
	print("  %-14s | %5d | %5d" % ["total", tenus, rates])
	_penalites_par_partie.sort()
	_sceaux_par_partie.sort()
	print("Pénalités payées par partie : de %d à %d oboles (médiane %d) ; sceaux par partie : de %d à %d (médiane %d), sur %d parties" % [
		_penalites_par_partie[0], _penalites_par_partie[-1], _penalites_par_partie[_penalites_par_partie.size() / 2],
		_sceaux_par_partie[0], _sceaux_par_partie[-1], _sceaux_par_partie[_sceaux_par_partie.size() / 2], parties])


func _afficher_le_colosse_et_le_score(parties: int) -> void:
	if _scores_par_partie.is_empty():
		return
	_etages_par_partie.sort()
	_scores_par_partie.sort()
	print("Colosse : étages bâtis par partie de %d à %d (médiane %d) ; score de %d à %d (médiane %d), sur %d parties" % [
		_etages_par_partie[0], _etages_par_partie[-1], _etages_par_partie[_etages_par_partie.size() / 2],
		_scores_par_partie[0], _scores_par_partie[-1], _scores_par_partie[_scores_par_partie.size() / 2], parties])
	# Nouvelles terres (REGLES.md, 23) : l'an de chaque achat, toutes parties confondues.
	var ans_des_terres := _terres_achetees_l_an.duplicate()
	ans_des_terres.sort()
	print("Terres achetées : %d en tout sur %d parties ; ans des achats : %s" % [ans_des_terres.size(), parties, str(ans_des_terres)])
	var q8 := _quartiers_an_8.duplicate()
	var q10 := _quartiers_an_10.duplicate()
	q8.sort()
	q10.sort()
	if not q8.is_empty():
		print("Quartiers illuminés : an 8 de %d à %d (médiane %d) ; an 10 de %d à %d (médiane %d)" % [
			q8[0], q8[-1], q8[q8.size() / 2], q10[0], q10[-1], q10[q10.size() / 2]])
		var e := _mois_de_quartiers_eteints.duplicate()
		e.sort()
		print("Mois où un quartier illuminé s'éteint (message du journal), par partie : de %d à %d (médiane %d)" % [e[0], e[-1], e[e.size() / 2]])
	for etage in range(1, ReglesColosse.nombre_d_etages() + 1):
		var ans: Array = _ans_des_etages.get(etage, [])
		ans_des_terres.sort()
		if not ans.is_empty():
			print("  étage %d : bâti dans %d parties, an médian %d" % [etage, ans.size(), ans[ans.size() / 2]])


## --analyse-quartiers : à l'an 8, une ligne par quartier qui a des habitations (pour choisir les seuils de 21.5
## sans relancer de parties) : QRT|partie|qx|qy|habitations|avec 4 services|avec 5|avec 6|sans nourriture|grandes maisons et palais.
func _analyser_les_quartiers(ville: Ville, graine: int) -> void:
	var cou := ReglesRayons.couverture_de_la_ville(ville)
	var services := ReglesRayons.services_par_case(cou)
	var nourriture: PackedByteArray = cou["nourriture"]
	var cote := DonneesQuartiers.COTE
	for qy in ville.carte.hauteur / cote:
		for qx in ville.carte.largeur / cote:
			var h := 0
			var s4 := 0
			var s5 := 0
			var s6 := 0
			var sn := 0
			var hauts := 0
			for y in range(qy * cote, (qy + 1) * cote):
				for x in range(qx * cote, (qx + 1) * cote):
					var i := y * ville.carte.largeur + x
					var c := ville.carte.cases[i]
					if not ReglesQuartiers.est_habitee(c):
						continue
					h += 1
					s4 += 1 if services[i] >= 4 else 0
					s5 += 1 if services[i] >= 5 else 0
					s6 += 1 if services[i] >= 6 else 0
					sn += 1 if nourriture[i] == 0 else 0
					hauts += 1 if ReglesMaisons.rang_de(c.maison.niveau) >= 4 else 0
			if h > 0:
				print("QRT|%d|%d|%d|%d|%d|%d|%d|%d|%d" % [graine, qx, qy, h, s4, s5, s6, sn, hauts])


## « Deuil » (REGLES.md 21.6) : les cases démolies pour le Roi cette année (à ne pas reconstruire).
var _cases_en_deuil: Dictionary = {}


## Pendant « Deuil », le joueur qui joue les ordres ne bâtit aucun lieu de culte ou de loisirs (sinon le compte ne
## baisse pas).
func _en_deuil(ville: Ville, batiment: String) -> bool:
	return _joue_les_decrets and ville.decret == "deuil" \
			and DonneesBatiments.BATIMENTS[batiment]["service"] in DonneesDecrets.DEFINITIONS["deuil"]["services"]
