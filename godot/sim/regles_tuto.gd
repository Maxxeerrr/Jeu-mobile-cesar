class_name ReglesTuto
extends RefCounted
## Le tutoriel du début (session S12.1) : à quelle étape en est le joueur, et
## est-ce qu'il a fait ce qu'on lui demande ? (étapes : data/donnees_tuto.gd)
##
## L'étape est rangée dans la ville (`ville.tuto_etape`) : elle est donc
## sauvegardée avec la partie. -1 veut dire « pas de tutoriel ».


## Une partie d'apprentissage neuve (2026-11-21) : la carte du tutoriel, le tutoriel à la première étape.
## Elle est à part de la vraie partie : la scène ne la sauvegarde pas, et on peut la relancer autant qu'on veut.
static func creer_partie_de_tuto() -> Ville:
	var ville := ReglesVille.creer_ville(DonneesTuto.CARTE_DU_TUTO)
	ville.tuto_etape = 0
	ville.est_un_tutoriel = true
	return ville


## L'étape en cours, ou {} s'il n'y a pas de tutoriel.
static func etape_actuelle(ville: Ville) -> Dictionary:
	if ville.tuto_etape < 0 or ville.tuto_etape >= DonneesTuto.ETAPES.size():
		return {}
	return DonneesTuto.ETAPES[ville.tuto_etape]


## Le tutoriel est-il en cours ?
static func est_actif(ville: Ville) -> bool:
	return not etape_actuelle(ville).is_empty()


## « Étape 3 sur 10 » : [3, 10]. [0, 0] s'il n'y a pas de tutoriel.
static func progression(ville: Ville) -> Vector2i:
	if not est_actif(ville):
		return Vector2i.ZERO
	return Vector2i(ville.tuto_etape + 1, DonneesTuto.ETAPES.size())


## Combien de bâtiments d'un type la ville a-t-elle ?
static func _compter(ville: Ville, batiment: String) -> int:
	return ReglesVille.compter_batiments(ville, batiment)


## Y a-t-il un bâtiment de ce type qui tourne depuis au moins un mois ?
## (La répartition des travailleurs se fait au début du mois : un bâtiment
## tout neuf n'a encore été jugé par personne, il faut un mois de recul.)
static func _un_batiment_tourne(ville: Ville, batiment: String) -> bool:
	for c in ville.carte.cases:
		if c.batiment == batiment and c.age >= 1 and not c.est_a_l_arret():
			return true
	return false


## Combien a-t-on déjà fait pour cette étape, sur combien ? (Vector2i.ZERO
## quand l'étape ne compte rien.) Sert à afficher « Posées : 4 / 6 ».
static func avancement(ville: Ville, etape: Dictionary) -> Vector2i:
	match etape.get("id", ""):
		"route":
			return Vector2i(mini(_compter(ville, DonneesBatiments.BATIMENT_ROUTE), etape["nombre"]), etape["nombre"])
		"maisons":
			return Vector2i(mini(_compter(ville, DonneesMaisons.BATIMENT_HABITATION), etape["nombre"]), etape["nombre"])
	return Vector2i.ZERO


## Le joueur a-t-il fait ce qu'on lui demande dans cette étape ?
static func est_faite(ville: Ville, etape: Dictionary) -> bool:
	match etape.get("id", ""):
		"route":
			return _compter(ville, DonneesBatiments.BATIMENT_ROUTE) >= etape["nombre"]
		"maisons":
			return _compter(ville, DonneesMaisons.BATIMENT_HABITATION) >= etape["nombre"]
		"eau":
			for c in ville.carte.cases:
				if c.batiment != Case.AUCUN_BATIMENT and DonneesBatiments.BATIMENTS[c.batiment]["service"] == "eau":
					return true
			return false
		"ble":
			return _compter(ville, DonneesBatiments.BATIMENT_FERME) >= 1 \
					and _compter(ville, DonneesBatiments.BATIMENT_GRENIER) >= 1
		"patience":
			return _un_batiment_tourne(ville, DonneesBatiments.BATIMENT_FERME) \
					and _un_batiment_tourne(ville, DonneesBatiments.BATIMENT_GRENIER)
		"marche":
			return _compter(ville, "marche") >= 1
		"vigiles":
			return _compter(ville, DonneesBatiments.BATIMENT_VIGILES) >= 1
		"arrivee":
			for placee in ReglesMaisons.maisons_de_la_ville(ville):
				if ReglesMaisons.rang_de((placee["etat"] as EtatMaison).niveau) >= ReglesMaisons.rang_de("tente"):
					return true
			return false
		"evoluer":
			var rang_voulu := ReglesMaisons.rang_de(etape["niveau"])
			for placee in ReglesMaisons.maisons_de_la_ville(ville):
				if ReglesMaisons.rang_de((placee["etat"] as EtatMaison).niveau) >= rang_voulu:
					return true
			return false
	return false


## Passe aux étapes suivantes tant que le joueur a déjà fait ce qu'elles
## demandent (les étapes « manuelles » attendent qu'il touche « Suivant »).
## À appeler après chaque action et chaque mois. Renvoie true si l'étape a changé.
static func mettre_a_jour(ville: Ville) -> bool:
	var a_change := false
	while est_actif(ville):
		var etape := etape_actuelle(ville)
		if etape.get("manuelle", false) or not est_faite(ville, etape):
			break
		suivant(ville)
		a_change = true
	return a_change


## Étape suivante (« Suivant », ou « Passer l'étape »). Après la dernière, le
## tutoriel est terminé.
static func suivant(ville: Ville) -> void:
	if not est_actif(ville):
		return
	ville.tuto_etape += 1
	if ville.tuto_etape >= DonneesTuto.ETAPES.size():
		ville.tuto_etape = DonneesTuto.ETAPE_AUCUNE


## Le joueur quitte le tutoriel.
static func quitter(ville: Ville) -> void:
	ville.tuto_etape = DonneesTuto.ETAPE_AUCUNE


## Relance le tutoriel depuis le début (puis saute ce qui est déjà fait).
static func relancer(ville: Ville) -> void:
	ville.tuto_etape = 0
	mettre_a_jour(ville)
