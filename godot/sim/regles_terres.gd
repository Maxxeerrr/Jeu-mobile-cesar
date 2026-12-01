class_name ReglesTerres
extends RefCounted
## Les nouvelles terres (REGLES.md, section 23). Logique pure : aucun nœud, aucun affichage.
##
## Une case est **scellée** quand elle est dans l'anneau d'une carte de 64 × 64 et que sa terre n'a pas été achetée :
## on n'y construit pas, on n'y déblaie pas. Rien n'est écrit case par case : la ville retient seulement la liste des
## terres achetées, et la place de chaque terre se calcule.

const ACHAT_POSSIBLE: String = ""
const TERRE_INCONNUE: String = "terre-inconnue"
const DEJA_ACHETEE: String = "deja-achetee"
const PAS_ENCORE: String = "pas-encore"
const PAS_ASSEZ_D_OR: String = "pas-assez-d-or"
const PAS_DE_TERRES: String = "pas-de-terres"


## Cette carte a-t-elle des terres à acheter ? (Une ancienne partie en 48 × 48 n'en a pas.)
static func a_des_terres(ville: Ville) -> bool:
	return ville.carte.largeur == DonneesTerres.COTE_DE_LA_CARTE and ville.carte.hauteur == DonneesTerres.COTE_DE_LA_CARTE


## La terre d'une case ("" : le cœur de la carte). Le moulinet : le Nord prend le haut sans le coin nord-est, l'Est
## le côté droit sans le coin sud-est, le Sud le bas sans le coin sud-ouest, l'Ouest le côté gauche sans le coin
## nord-ouest ; ainsi les 4 terres ont la même taille.
static func terre_de(x: int, y: int) -> String:
	var cote := DonneesTerres.COTE_DE_LA_CARTE
	var anneau := DonneesTerres.LARGEUR_DE_L_ANNEAU
	if y < anneau and x < cote - anneau:
		return "nord"
	if x >= cote - anneau and y < cote - anneau:
		return "est"
	if y >= cote - anneau and x >= anneau:
		return "sud"
	if x < anneau and y >= anneau:
		return "ouest"
	return ""


## Les cases d'une terre.
static func cases_de(terre: String) -> Array[Vector2i]:
	var cases: Array[Vector2i] = []
	for y in DonneesTerres.COTE_DE_LA_CARTE:
		for x in DonneesTerres.COTE_DE_LA_CARTE:
			if terre_de(x, y) == terre:
				cases.append(Vector2i(x, y))
	return cases


## On ne construit pas sur cette case tant que sa terre n'est pas achetée.
static func est_scellee(ville: Ville, x: int, y: int) -> bool:
	if not a_des_terres(ville):
		return false
	var terre := terre_de(x, y)
	return terre != "" and not ville.terres_achetees.has(terre)


## Combien de terres le Roi laisse acheter à cette date (achetées comprises) : une dès l'an PREMIER_AN, puis une de
## plus chaque année.
static func nombre_permis(ville: Ville) -> int:
	return clampi(ville.date.an - DonneesTerres.PREMIER_AN + 1, 0, DonneesTerres.TERRES.size())


## Le prix de la prochaine terre achetée (-1 : toutes le sont).
static func prix_de_la_prochaine(ville: Ville) -> int:
	var n := ville.terres_achetees.size()
	return DonneesTerres.PRIX_DES_TERRES[n] if n < DonneesTerres.PRIX_DES_TERRES.size() else -1


## Pourquoi on ne peut pas acheter cette terre maintenant (ACHAT_POSSIBLE : on peut).
static func raison_du_refus(ville: Ville, terre: String) -> String:
	if not a_des_terres(ville):
		return PAS_DE_TERRES
	if not DonneesTerres.TERRES.has(terre):
		return TERRE_INCONNUE
	if ville.terres_achetees.has(terre):
		return DEJA_ACHETEE
	if ville.terres_achetees.size() >= nombre_permis(ville):
		return PAS_ENCORE
	if ville.tresor < prix_de_la_prochaine(ville):
		return PAS_ASSEZ_D_OR
	return ACHAT_POSSIBLE


## Achète une terre : le trésor paie le prix de la prochaine terre, et ses cases s'ouvrent. Renvoie la raison du
## refus, ou ACHAT_POSSIBLE quand c'est fait (rien ne change en cas de refus).
static func acheter(ville: Ville, terre: String) -> String:
	var raison := raison_du_refus(ville, terre)
	if raison != ACHAT_POSSIBLE:
		return raison
	ville.tresor -= prix_de_la_prochaine(ville)
	ville.terres_achetees.append(terre)
	return ACHAT_POSSIBLE


## L'an où l'on pourra acheter une terre de plus (-1 : toutes sont achetées ou permises).
static func an_de_la_prochaine_permission(ville: Ville) -> int:
	var n := nombre_permis(ville)
	if n >= DonneesTerres.TERRES.size() or ville.terres_achetees.size() < n:
		return -1
	return DonneesTerres.PREMIER_AN + n
