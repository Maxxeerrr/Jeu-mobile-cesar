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
##   - il baisse l'impôt quand la ville gronde.
## Il ne lit que l'état de la ville et n'utilise que les actions du joueur
## (construire, changer le taux d'impôt) : aucune règle n'est contournée.
##
## Utilisation (depuis godot/) :
##   Godot_v4.7.1-stable_win64_console.exe --headless -s outils/simuler_partie_prudente.gd
##   … -- --parties 20   (nombre de parties, 10 par défaut)
##   … -- --detail       (une ligne par an pour chaque partie)
##   … -- --declaration arrangee   (ou truquee : ce qu'il déclare à l'audit chaque année)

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
const PALIERS: Array[int] = [1500, 2500, 4000, 5000, 6000, 7000]

const VIGILES: String = DonneesBatiments.BATIMENT_VIGILES

## Ce que le joueur déclare à l'audit, chaque année (REGLES.md, section 14).
var _declaration: String = DonneesEconomie.DECLARATION_DE_DEPART


func _initialize() -> void:
	var arguments := OS.get_cmdline_user_args()
	var parties := PARTIES_PAR_DEFAUT
	var place := arguments.find("--parties")
	if place >= 0 and place + 1 < arguments.size():
		parties = maxi(1, int(arguments[place + 1]))
	var detail := arguments.has("--detail")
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
	for graine in range(1, parties + 1):
		var bilan := _jouer_une_partie(graine, detail)
		pics.append(bilan["pic"])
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
	quit()


static func _date(mois: int) -> String:
	return "an %d mois %d" % [(mois - 1) / 12 + 1, (mois - 1) % 12 + 1]


## Joue 10 ans et rend { "mois_de_victoire" (0 si jamais), "pic" }.
func _jouer_une_partie(graine: int, detail: bool) -> Dictionary:
	seed(graine)
	var ville := ReglesVille.creer_ville()
	var hasard := Hasard.du_jeu()
	var plan: Array = PlanDuJoueur.plan()
	# Pour chaque ligne du plan : a-t-elle déjà été construite une fois ?
	var construit: Array[bool] = []
	construit.resize(plan.size())
	construit.fill(false)
	var prochaine_ferme := 0
	var mois_de_victoire := 0
	var pic := 0
	var fin := "an 10 terminé"
	var paliers: Dictionary = {}
	var gain_de_l_audit := 0
	var controles := 0
	var sacrifices := 0
	var tresors: Dictionary = {}

	for mois in range(1, MOIS_A_JOUER + 1):
		prochaine_ferme = _jouer_le_tour(ville, plan, construit, prochaine_ferme, mois)
		var sacrifice_complet := ReglesDepenses.tribut_prevu(ville)
		var rapport := ReglesTemps.passer_un_mois(ville, hasard)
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
		if mois_de_victoire == 0 and population >= DonneesScenario.OBJECTIF_DE_POPULATION:
			mois_de_victoire = mois
		if detail and mois % 12 == 0:
			print("    an %2d : %5d âmes, trésor %6d, mécontentement %3d, à l'arrêt %2d, offrandes %4d" % [
				mois / 12, population, ville.tresor, ville.mecontentement,
				rapport["travail"]["batiments_a_l_arret"], ville.ble])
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
	return {"mois_de_victoire": mois_de_victoire, "pic": pic, "paliers": paliers, "tresors": tresors,
			"gain_de_l_audit": gain_de_l_audit, "controles": controles, "sacrifices": sacrifices}


## Ce que le joueur fait entre deux mois. Rend l'index de la prochaine ferme.
func _jouer_le_tour(ville: Ville, plan: Array, construit: Array[bool], prochaine_ferme: int, mois: int) -> int:
	_regler_l_impot(ville)
	if _declaration != ville.declaration and ReglesDepenses.peut_declarer(ville):
		ReglesDepenses.changer_la_declaration(ville, _declaration)
	var reserve := _reserve(ville)

	# 1. L'urgence : un feu sans gardiens à portée (on a un mois pour réagir).
	_proteger(ville, reserve, true)
	# 2. Remettre debout ce qui a été détruit.
	_reconstruire(ville, plan, construit, reserve)
	# 3. Les offrandes : un jardin de plus dès que la récolte ne suit plus.
	prochaine_ferme = _nourrir(ville, prochaine_ferme, reserve)
	# 4. Des gardiens partout, avant que les flammes errantes commencent.
	if mois >= MOIS_DES_PREMIERS_GARDIENS:
		_proteger(ville, reserve, false)
	# 5. La suite du plan.
	_avancer_le_plan(ville, plan, construit, reserve)
	return prochaine_ferme


func _regler_l_impot(ville: Ville) -> void:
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
		if ReglesCarte.lire_case(ville.carte, p[1], p[2]).batiment == Case.AUCUN_BATIMENT:
			_construire_si_possible(ville, p[0], p[1], p[2], reserve)


func _nourrir(ville: Ville, prochaine_ferme: int, reserve: int) -> int:
	var fermes: Array = PlanDuJoueur.FERMES
	while prochaine_ferme < fermes.size() \
			and ReglesTemps.production_du_mois(ville) < ReglesTemps.consommation_du_mois(ville) * MARGE_D_OFFRANDES + 10:
		var f: Array = fermes[prochaine_ferme]
		if ReglesCarte.lire_case(ville.carte, f[0], f[1]).batiment != Case.AUCUN_BATIMENT:
			prochaine_ferme += 1
			continue
		if not _construire_si_possible(ville, "ferme", f[0], f[1], reserve):
			break
		prochaine_ferme += 1
		ReglesMainDOeuvre.repartir(ville)
	return prochaine_ferme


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
		var res := ReglesVille.construire(ville, p[0], p[1], p[2])
		# Une case où on ne peut pas bâtir (rocher…) est rayée du plan.
		construit[i] = true
		if not res.ok and res.raison == Resultat.FONDS_INSUFFISANTS:
			construit[i] = false
			return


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
		ReglesMainDOeuvre.repartir(ville)


var _cases_du_plan: Dictionary = {}


## Une case que le plan de ville compte utiliser : on n'y met pas de gardiens.
func _est_reservee(x: int, y: int) -> bool:
	if _cases_du_plan.is_empty():
		for p in PlanDuJoueur.plan():
			_cases_du_plan[Vector2i(p[1], p[2])] = true
		for f in PlanDuJoueur.FERMES:
			_cases_du_plan[Vector2i(f[0], f[1])] = true
	return _cases_du_plan.has(Vector2i(x, y))
