class_name ReglesImprevus
extends RefCounted
## Les imprévus (REGLES.md, section 11) : incendies, crue, mauvaise récolte,
## épidémie, effondrement. Ils arrivent **au début du mois**, avant la récolte.
## Traduction de src/sim/imprevus.ts.
##
## Une « position » est un Vector2i(x, y).
## Un « bâtiment perdu » est un dictionnaire { "x", "y", "batiment" }.
##
## Attention à l'ordre des tirages : chaque appel à `Hasard.arrive` consomme un
## tirage. L'ordre est exactement celui du TypeScript (ordre de lecture de la
## carte, et mêmes raccourcis dans les conditions), sinon les parties ne
## seraient plus reproductibles.

const QUATRE_COTES: Array[Vector2i] = [Vector2i(0, -1), Vector2i(0, 1), Vector2i(-1, 0), Vector2i(1, 0)]


## La position de la case n° `index`, dans l'ordre de lecture.
static func _position(ville: Ville, index: int) -> Vector2i:
	@warning_ignore("integer_division")
	return Vector2i(index % ville.carte.largeur, index / ville.carte.largeur)


# ─── 11.1 Incendies ───

## Peut-il brûler ? Tout bâtiment, sauf les routes et les parcelles vides.
static func peut_bruler(case_visee: Case) -> bool:
	if case_visee.batiment == Case.AUCUN_BATIMENT or case_visee.batiment == DonneesBatiments.BATIMENT_ROUTE:
		return false

	return case_visee.maison == null or case_visee.maison.niveau != DonneesMaisons.NIVEAU_LE_PLUS_BAS


## La case est-elle à quelques cases d'une case d'eau (la rivière) ?
static func pres_de_la_riviere(ville: Ville, x: int, y: int) -> bool:
	var d := DonneesImprevus.DISTANCE_DE_LA_RIVIERE_QUI_PROTEGE
	var carte := ville.carte
	var largeur := carte.largeur

	# On ne regarde que la partie du carré qui est dans la carte.
	for vy in range(maxi(0, y - d), mini(carte.hauteur, y + d + 1)):
		for vx in range(maxi(0, x - d), mini(largeur, x + d + 1)):
			if carte.cases[vy * largeur + vx].terrain == DonneesCarte.TERRAIN_EAU:
				return true

	return false


## Pour chaque case (ordre de carte.cases), 1 si elle est près de la rivière (voir pres_de_la_riviere).
static func cases_pres_de_la_riviere(ville: Ville) -> PackedByteArray:
	var carte := ville.carte
	var largeur := carte.largeur
	var d := DonneesImprevus.DISTANCE_DE_LA_RIVIERE_QUI_PROTEGE
	var resultat := PackedByteArray()
	resultat.resize(carte.cases.size())
	for index in carte.cases.size():
		if carte.cases[index].terrain != DonneesCarte.TERRAIN_EAU:
			continue
		var x := index % largeur
		@warning_ignore("integer_division")
		var y: int = index / largeur
		for vy in range(maxi(0, y - d), mini(carte.hauteur, y + d + 1)):
			for vx in range(maxi(0, x - d), mini(largeur, x + d + 1)):
				resultat[vy * largeur + vx] = 1
	return resultat


## Protégé par l'eau : dans le rayon d'un point d'eau, ou près de la rivière.
static func protege_par_l_eau(ville: Ville, x: int, y: int) -> bool:
	return pres_de_la_riviere(ville, x, y) or ReglesRayons.services_qui_couvrent(ville, x, y)["eau"]


## La chance que ce bâtiment prenne feu ce mois-ci.
static func chance_de_feu(ville: Ville, x: int, y: int) -> float:
	return _chance_de_feu_selon(protege_par_l_eau(ville, x, y)) * ReglesColosse.facteur_des_flammes(ville) 			* ReglesDifficulte.facteur_des_imprevus(ville)


static func _chance_de_feu_selon(protege: bool) -> float:
	if protege:
		return DonneesImprevus.CHANCE_DE_FEU / DonneesImprevus.DIVISEUR_DE_FEU_PRES_DE_L_EAU
	return DonneesImprevus.CHANCE_DE_FEU


## Un poste de vigiles couvre-t-il la case de son rayon ?
static func protege_par_les_vigiles(ville: Ville, x: int, y: int) -> bool:
	var rayon_vigiles: Variant = DonneesBatiments.BATIMENTS[DonneesBatiments.BATIMENT_VIGILES]["rayon"]
	var rayon: int = 0 if rayon_vigiles == null else rayon_vigiles

	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		# Des vigiles à l'arrêt, faute de travailleurs, n'éteignent rien.
		if c.batiment == DonneesBatiments.BATIMENT_VIGILES and not c.est_a_l_arret():
			var p := _position(ville, index)
			if ReglesRayons.est_dans_le_rayon(p.x, p.y, x, y, rayon):
				return true

	return false


## Les feux du mois dernier : éteints si des vigiles sont à portée, sinon le
## bâtiment brûle, et le feu peut gagner ses 4 voisins.
## Remplit `nouveaux_feux` ; renvoie { feux_eteints, batiments_brules }.
static func _regler_les_feux(ville: Ville, hasard: Callable, nouveaux_feux: Array[Vector2i]) -> Dictionary:
	var feux_eteints: Array[Vector2i] = []
	var batiments_brules: Array[Dictionary] = []
	var en_feu: Array[int] = []

	for index in ville.carte.cases.size():
		if ville.carte.cases[index].en_feu:
			en_feu.append(index)

	for index in en_feu:
		var p := _position(ville, index)
		var case_en_feu := ville.carte.cases[index]

		if protege_par_les_vigiles(ville, p.x, p.y):
			case_en_feu.en_feu = false
			feux_eteints.append(p)
			continue

		batiments_brules.append({"x": p.x, "y": p.y, "batiment": case_en_feu.batiment})
		ReglesVille.raser(ville, p.x, p.y)

		for d in QUATRE_COTES:
			var vx := p.x + d.x
			var vy := p.y + d.y

			if not ReglesCarte.est_dans_la_carte(ville.carte, vx, vy):
				continue

			var voisine := ReglesCarte.lire_case(ville.carte, vx, vy)

			if peut_bruler(voisine) and not voisine.en_feu \
					and Hasard.arrive(hasard, DonneesImprevus.CHANCE_DE_PROPAGATION):
				voisine.en_feu = true
				nouveaux_feux.append(Vector2i(vx, vy))

	return {"feux_eteints": feux_eteints, "batiments_brules": batiments_brules}


## Les nouveaux départs de feu du mois.
static func _allumer_de_nouveaux_feux(ville: Ville, hasard: Callable, nouveaux_feux: Array[Vector2i]) -> void:
	# La première année, rien ne prend feu (REGLES.md 11.1).
	if ville.date.an <= DonneesImprevus.DERNIERE_ANNEE_SANS_INCENDIE:
		return

	# Les points d'eau de toute la ville, calculés une seule fois (un feu qui démarre n'y change rien).
	var eau: PackedByteArray = ReglesRayons.couverture_de_la_ville(ville)["eau"]
	# Socle du Colosse (17.4) : moins de flammes errantes.
	var facteur_des_flammes := ReglesColosse.facteur_des_flammes(ville) * ReglesDifficulte.facteur_des_imprevus(ville)

	# Session « jouable » (G10) : les cases près du fleuve, calculées une fois pour le mois en partant de l'eau (bien
	# moins de cases d'eau que de bâtiments). Même résultat que pres_de_la_riviere case par case.
	var riviere := cases_pres_de_la_riviere(ville)
	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		if not peut_bruler(c) or c.en_feu:
			continue
		var p := _position(ville, index)
		if Hasard.arrive(hasard, _chance_de_feu_selon(eau[index] == 1 or riviere[index] == 1) * facteur_des_flammes):
			c.en_feu = true
			nouveaux_feux.append(p)


# ─── 11.2 Crue et production des fermes ───

## La ferme touche-t-elle l'eau par l'un de ses 4 côtés ?
static func au_bord_de_l_eau(ville: Ville, x: int, y: int) -> bool:
	for d in QUATRE_COTES:
		var vx := x + d.x
		var vy := y + d.y
		if ReglesCarte.est_dans_la_carte(ville.carte, vx, vy) \
				and ReglesCarte.lire_case(ville.carte, vx, vy).terrain == DonneesCarte.TERRAIN_EAU:
			return true
	return false


## Ce que produit la ferme en (x, y) ce mois-ci.
static func production_de_la_ferme(ville: Ville, x: int, y: int) -> int:
	var ferme := ReglesCarte.lire_case(ville.carte, x, y)

	# Inondée, ou à l'arrêt faute de travailleurs : elle ne produit rien.
	if ferme.mois_d_inondation > 0 or ferme.est_a_l_arret():
		return 0

	var production := DonneesImprevus.PRODUCTION_DUNE_FERME_AU_BORD_DE_L_EAU if au_bord_de_l_eau(ville, x, y) \
			else DonneesEconomie.PRODUCTION_DUNE_FERME
	# Deuxième étage du Colosse (17.4) : quelques offrandes de plus par jardin.
	production += ReglesColosse.offrandes_en_plus_par_jardin(ville)

	if ville.mauvaise_recolte:
		return floori(production / float(DonneesImprevus.DIVISEUR_DE_MAUVAISE_RECOLTE))
	return production


## Ce que toutes les fermes de la ville produisent ce mois-ci.
static func production_des_fermes(ville: Ville) -> int:
	var total := 0
	for index in ville.carte.cases.size():
		if ville.carte.cases[index].batiment == DonneesBatiments.BATIMENT_FERME:
			var p := _position(ville, index)
			total += production_de_la_ferme(ville, p.x, p.y)
	return total


## Les bâtiments que le Passeur peut maudire (REGLES.md, 11.2) : à 2 cases ou moins d'une case d'eau, hors
## chemins et habitations, pas déjà maudits. Dans l'ordre de lecture de la carte.
static func batiments_maudissables(ville: Ville) -> Array[Vector2i]:
	var cibles: Array[Vector2i] = []
	var d := DonneesImprevus.DISTANCE_DE_LA_MALEDICTION
	var carte := ville.carte
	for index in carte.cases.size():
		var c := carte.cases[index]
		if c.batiment == Case.AUCUN_BATIMENT or c.batiment == DonneesBatiments.BATIMENT_ROUTE \
				or c.batiment == DonneesMaisons.BATIMENT_HABITATION or c.est_maudit():
			continue
		var p := _position(ville, index)
		var pres := false
		for vy in range(maxi(0, p.y - d), mini(carte.hauteur, p.y + d + 1)):
			for vx in range(maxi(0, p.x - d), mini(carte.largeur, p.x + d + 1)):
				if carte.cases[vy * carte.largeur + vx].terrain == DonneesCarte.TERRAIN_EAU:
					pres = true
					break
			if pres:
				break
		if pres:
			cibles.append(p)
	return cibles


## Ceux que le Passeur vise vraiment (11.2, 2026-11-18, choix de Max) : les jardins maudissables d'abord ; s'il
## n'y en a aucun, les autres bâtiments maudissables.
static func cibles_du_passeur(ville: Ville) -> Array[Vector2i]:
	var toutes := batiments_maudissables(ville)
	var jardins: Array[Vector2i] = []
	for p in toutes:
		if ReglesCarte.lire_case(ville.carte, p.x, p.y).batiment == DonneesImprevus.CIBLE_PREFEREE_DU_PASSEUR:
			jardins.append(p)
	return jardins if not jardins.is_empty() else toutes


## La malédiction du Passeur (11.2) : à partir de l'an 2, chaque mois, une chance qu'il maudisse un bâtiment tiré
## au sort parmi ses cibles (les jardins près du fleuve d'abord). Renvoie la case maudite, ou null s'il ne frappe
## pas (aucun tirage s'il n'y a rien à maudire). Deux tirages : la chance, puis le bâtiment.
static func _peut_etre_la_crue(ville: Ville, hasard: Callable) -> Variant:
	if ville.date.an <= DonneesImprevus.DERNIERE_ANNEE_SANS_MALEDICTION:
		return null
	var cibles := cibles_du_passeur(ville)
	if cibles.is_empty() or not Hasard.arrive(hasard, DonneesImprevus.CHANCE_DE_MALEDICTION * ReglesDifficulte.facteur_des_imprevus(ville)):
		return null
	var cible: Vector2i = cibles[mini(floori(float(hasard.call()) * cibles.size()), cibles.size() - 1)]
	ReglesCarte.lire_case(ville.carte, cible.x, cible.y).mois_d_inondation = DonneesImprevus.MOIS_D_INONDATION
	return cible


# ─── 11.3 Mauvaise récolte ───

## Au début de chaque année, on tire au sort la récolte de l'année.
static func _tirer_la_recolte_de_l_annee(ville: Ville, hasard: Callable) -> bool:
	if ville.date.mois != DonneesImprevus.MOIS_DE_LA_MAUVAISE_RECOLTE:
		return false

	ville.mauvaise_recolte = Hasard.arrive(hasard, DonneesImprevus.CHANCE_DE_MAUVAISE_RECOLTE * ReglesDifficulte.facteur_des_imprevus(ville))

	return ville.mauvaise_recolte


# ─── 11.4 Épidémie ───

## `hygiene` : la couverture de toute la ville pour ce service (ReglesRayons.couverture_de_la_ville).
static func _sans_hygiene(ville: Ville, hygiene: PackedByteArray, m: Dictionary) -> bool:
	return hygiene[int(m["y"]) * ville.carte.largeur + int(m["x"])] == 0


## Les autres habitations occupées à 2 cases ou moins.
## (Pour aller vite, on ne parcourt que le carré autour de la case, dans
## l'ordre de lecture : même résultat, dans le même ordre, que de parcourir
## toutes les habitations de la ville.)
static func _voisines_occupees(ville: Ville, cx: int, cy: int) -> Array[Dictionary]:
	var voisines: Array[Dictionary] = []
	var d := DonneesImprevus.DISTANCE_DU_QUARTIER

	for y in range(cy - d, cy + d + 1):
		for x in range(cx - d, cx + d + 1):
			if (x == cx and y == cy) or not ReglesCarte.est_dans_la_carte(ville.carte, x, y):
				continue
			var etat := ReglesCarte.lire_case(ville.carte, x, y).maison
			if etat != null and etat.niveau != DonneesMaisons.NIVEAU_LE_PLUS_BAS:
				voisines.append({"x": x, "y": y, "etat": etat})

	return voisines


## L'habitation est-elle dans un quartier dense ?
## (On compte les voisines occupées sans en dresser la liste, et on s'arrête dès qu'il y en a assez.)
static func est_dans_un_quartier_dense(ville: Ville, cx: int, cy: int) -> bool:
	var d := DonneesImprevus.DISTANCE_DU_QUARTIER
	var carte := ville.carte
	var largeur := carte.largeur
	var nombre := 0

	for y in range(maxi(0, cy - d), mini(carte.hauteur, cy + d + 1)):
		for x in range(maxi(0, cx - d), mini(largeur, cx + d + 1)):
			if x == cx and y == cy:
				continue
			var etat := carte.cases[y * largeur + x].maison
			if etat != null and etat.niveau != DonneesMaisons.NIVEAU_LE_PLUS_BAS:
				nombre += 1
				if nombre >= DonneesImprevus.VOISINES_POUR_UN_QUARTIER_DENSE:
					return true

	return nombre >= DonneesImprevus.VOISINES_POUR_UN_QUARTIER_DENSE


static func _propager_les_epidemies(ville: Ville, hasard: Callable) -> Array[Vector2i]:
	var abandonnees: Array[Vector2i] = []
	# L'hygiène de toute la ville, calculée une seule fois (une maison qui se vide n'y change rien).
	var hygiene: PackedByteArray = ReglesRayons.couverture_de_la_ville(ville)["hygiene"]

	# Session « jouable » (G10) : on parcourt les cases dans l'ordre de lecture, comme la liste des habitations
	# occupées d'avant, mais sans fabriquer une fiche pour chacune (les maisons avec hygiène sont écartées tout de
	# suite). Mêmes habitations, même ordre, mêmes tirages du hasard : même résultat (vérifié sur deux parties).
	var largeur := ville.carte.largeur
	var cases := ville.carte.cases
	for index in cases.size():
		var etat: EtatMaison = cases[index].maison
		# Pas d'habitation, une habitation vide, ou déjà vidée par une épidémie plus haut sur la carte ce mois-ci.
		if etat == null or etat.niveau == DonneesMaisons.NIVEAU_LE_PLUS_BAS or hygiene[index] != 0:
			continue
		var x := index % largeur
		@warning_ignore("integer_division")
		var y: int = index / largeur
		if not est_dans_un_quartier_dense(ville, x, y) 				or not Hasard.arrive(hasard, DonneesImprevus.CHANCE_D_EPIDEMIE * ReglesDifficulte.facteur_des_imprevus(ville)):
			continue

		var maison := {"x": x, "y": y, "etat": etat}
		var touchees: Array[Dictionary] = [maison]
		touchees.append_array(_voisines_occupees(ville, maison["x"], maison["y"]))

		for m in touchees:
			if not _sans_hygiene(ville, hygiene, m):
				continue
			var etat_touche: EtatMaison = m["etat"]
			etat_touche.niveau = DonneesMaisons.NIVEAU_LE_PLUS_BAS
			etat_touche.mois_de_patience = 0
			abandonnees.append(Vector2i(m["x"], m["y"]))

	return abandonnees


## Les habitations exposées à la contagion d'oubli (REGLES.md, 11.4) : occupées, dans un quartier dense
## et sans hygiène. Ne change rien (sert à prévenir le joueur avant qu'elle frappe).
## `couverture` : celle de la ville si on l'a déjà (voir ReglesRayons.couverture_ou_calcul), sinon {}.
static func habitations_exposees_a_la_contagion(ville: Ville, couverture: Dictionary = {}) -> Array[Vector2i]:
	var exposees: Array[Vector2i] = []
	var hygiene: PackedByteArray = ReglesRayons.couverture_ou_calcul(ville, couverture)["hygiene"]
	# (Les cases lues dans l'ordre de lecture, l'hygiène vérifiée d'abord : même liste, sans fiche par maison.)
	var largeur := ville.carte.largeur
	var cases := ville.carte.cases
	for index in cases.size():
		var etat := cases[index].maison
		if etat == null or etat.niveau == DonneesMaisons.NIVEAU_LE_PLUS_BAS or hygiene[index] != 0:
			continue
		var x := index % largeur
		@warning_ignore("integer_division")
		var y: int = index / largeur
		if est_dans_un_quartier_dense(ville, x, y):
			exposees.append(Vector2i(x, y))
	return exposees


# ─── 11.5 Effondrement ───

## Routes et habitations ne s'effondrent pas.
static func _peut_s_effondrer(case_visee: Case) -> bool:
	return case_visee.batiment != Case.AUCUN_BATIMENT \
			and case_visee.batiment != DonneesBatiments.BATIMENT_ROUTE \
			and case_visee.maison == null


## Le bâtiment a-t-il dépassé sa durée de vie ?
static func est_vieux(case_visee: Case) -> bool:
	return case_visee.age > DonneesImprevus.DUREE_DE_VIE_EN_MOIS


## La chance que ce bâtiment s'effondre ce mois-ci.
static func chance_d_effondrement(ville: Ville, case_visee: Case) -> float:
	if not _peut_s_effondrer(case_visee):
		return 0.0

	var en_dette := ville.tresor < 0

	if est_vieux(case_visee):
		if en_dette:
			return DonneesImprevus.CHANCE_D_EFFONDREMENT_VIEUX * DonneesImprevus.MULTIPLICATEUR_D_EFFONDREMENT_EN_DETTE
		return DonneesImprevus.CHANCE_D_EFFONDREMENT_VIEUX

	return DonneesImprevus.CHANCE_D_EFFONDREMENT_JEUNE_EN_DETTE if en_dette else 0.0


static func _effondrer_les_batiments(ville: Ville, hasard: Callable) -> Array[Dictionary]:
	var effondres: Array[Dictionary] = []

	for index in ville.carte.cases.size():
		var c := ville.carte.cases[index]
		if Hasard.arrive(hasard, chance_d_effondrement(ville, c)):
			var p := _position(ville, index)
			effondres.append({"x": p.x, "y": p.y, "batiment": c.batiment})
			ReglesVille.raser(ville, p.x, p.y)

	return effondres


# ─── Le tout, au début du mois ───

## Fait arriver les imprévus du début de mois, dans l'ordre de REGLES.md
## (section 11.6) : les feux en cours, les nouveaux feux, la crue, la
## mauvaise récolte, l'épidémie, puis l'effondrement.
##
## Renvoie ce que les imprévus ont fait, pour l'expliquer au joueur :
## - feux_eteints : feux éteints par un poste de vigiles ;
## - batiments_brules : bâtiments détruits par le feu ;
## - nouveaux_feux : bâtiments qui viennent de prendre feu (propagation comprise) ;
## - crue, fermes_inondees : le Passeur a-t-il maudit un bâtiment, et lequel (une case au plus, 11.2) ;
## - mauvaise_recolte_annoncee ;
## - epidemie : habitations abandonnées à cause d'une épidémie ;
## - effondrements.
static func subir_les_imprevus(ville: Ville, hasard: Callable) -> Dictionary:
	var nouveaux_feux: Array[Vector2i] = []
	var feux := _regler_les_feux(ville, hasard, nouveaux_feux)

	_allumer_de_nouveaux_feux(ville, hasard, nouveaux_feux)

	var mauvaise_recolte_annoncee := _tirer_la_recolte_de_l_annee(ville, hasard)
	var epidemie := _propager_les_epidemies(ville, hasard)
	var effondrements := _effondrer_les_batiments(ville, hasard)
	# La malédiction du Passeur, en dernier (11.6) : un bâtiment éboulé ce mois-ci ne peut plus être maudit.
	var maudit: Variant = _peut_etre_la_crue(ville, hasard)
	var batiments_maudits: Array[Vector2i] = []
	if maudit != null:
		batiments_maudits.append(maudit)

	return {
		"feux_eteints": feux["feux_eteints"],
		"batiments_brules": feux["batiments_brules"],
		"nouveaux_feux": nouveaux_feux,
		"crue": maudit != null,
		"fermes_inondees": batiments_maudits,
		"mauvaise_recolte_annoncee": mauvaise_recolte_annoncee,
		"epidemie": epidemie,
		"effondrements": effondrements,
	}


## À la fin du mois : les bâtiments vieillissent, les inondations reculent.
static func vieillir_la_ville(ville: Ville) -> void:
	for c in ville.carte.cases:
		if c.batiment != Case.AUCUN_BATIMENT:
			c.age += 1

		if c.mois_d_inondation > 0:
			c.mois_d_inondation -= 1
