class_name Affichage
extends RefCounted
## Couleurs, tailles et images de l'affichage (traduction de src/game/affichage.ts).
##
## Ce sont des choix de **présentation**, pas des règles du jeu : ils n'ont
## donc rien à faire dans data/.
##
## Les tailles sont en « points d'interface ». L'écran de base du projet fait
## 1920 × 1080, mais tout (interface **et** carte) est agrandi par
## ECHELLE_INTERFACE : avec 3,0, un point d'interface vaut 3 pixels de base,
## et l'écran utile fait 640 × 360 points, exactement comme sur le téléphone.
## Changer cette seule valeur agrandit ou rétrécit tout l'écran (P3).

## L'agrandissement de tout l'écran (voir plus haut). 3,0 = mise en page du
## téléphone ; une valeur plus petite laisse plus de place à la carte.
const ECHELLE_INTERFACE: float = 2.25
## Audit PC (2026-12-01) : 2,25 était la mise en page du téléphone (853 × 480 points en 1920 × 1080). Sur PC, le
## joueur choisit la taille de l'interface dans les Options ; « grande » est l'ancienne taille.
const ECHELLES_DE_L_INTERFACE: Dictionary = {"petite": 1.5, "moyenne": 1.75, "grande": 2.25}
const TAILLE_D_INTERFACE_PAR_DEFAUT: String = "moyenne"
## Un point d'interface ne fait jamais moins de ce nombre de pixels réels : un texte de 10 points reste ainsi à
## 15 pixels au moins (le minimum lisible), même dans une petite fenêtre.
const PIXELS_PAR_POINT_MINIMUM: float = 1.5


## L'agrandissement à donner à la fenêtre pour cette taille d'interface et cette hauteur de fenêtre (pixels).
## L'écran de base fait 1080 pixels de haut : une fenêtre plus petite rétrécit tout, d'où le plancher.
static func echelle_pour(taille: String, hauteur_de_la_fenetre: float) -> float:
	var voulue := float(ECHELLES_DE_L_INTERFACE.get(taille, ECHELLES_DE_L_INTERFACE[TAILLE_D_INTERFACE_PAR_DEFAUT]))
	var reduction := clampf(hauteur_de_la_fenetre / 1080.0, 0.1, 10.0)
	return maxf(voulue, PIXELS_PAR_POINT_MINIMUM / reduction)

## La plus petite fenêtre permise sur PC, en pixels.
const TAILLE_FENETRE_MINIMALE := Vector2i(1280, 720)

## Le nom du jeu, sur l'écran titre. Choisi par Max le 2026-11-09 : « Asphodèle » (provisoire, à vérifier en marque avant toute sortie publique).
const NOM_DU_JEU: String = "Asphodèle"

## Vue isométrique (P5) : chaque case est un losange deux fois plus large que
## haut. Les bâtiments restent debout à leur taille d'image et dépassent sur
## les cases de derrière, ce qui donne l'impression de hauteur.

## Largeur du losange d'une case dans le monde. (Les sprites des bâtiments sont
## plus grands : voir COTE_DU_SPRITE ci-dessous.)
const TAILLE_CASE: float = 32.0
## Hauteur du losange : la moitié de sa largeur (isométrie 2:1).
const HAUTEUR_CASE: float = TAILLE_CASE / 2.0
## Les sprites des bâtiments (gravure, nuit du 2026-11-06) : des images carrées
## de 256 px. Le bâtiment occupe en moyenne 65 % de la largeur de l'image (le
## milieu de la cible 55 à 75 % de STYLE.md) et son pied touche le bas de l'image.
const LARGEUR_BATIMENT_DANS_L_IMAGE: float = 0.65
## Largeur d'un bâtiment par rapport à celle du losange de sa case (1,0 = pile).
## C'est LA constante à ajuster si les bâtiments paraissent trop petits ou trop grands.
## 0,85 (choisi par Max le 2026-11-11) : à 1,0 les toits se touchaient et cachaient le sol ;
## un peu plus petits, les bâtiments laissent voir leur socle et les rues.
const FACTEUR_DE_LARGEUR_DU_BATIMENT: float = 0.85
## Le côté du carré dans lequel un sprite est dessiné, dans le monde.
const COTE_DU_SPRITE: float = TAILLE_CASE * FACTEUR_DE_LARGEUR_DU_BATIMENT / LARGEUR_BATIMENT_DANS_L_IMAGE
## Place laissée au-dessus de la carte pour les bâtiments de la case du fond.
const MARGE_DU_HAUT: float = maxf(TAILLE_CASE, COTE_DU_SPRITE - HAUTEUR_CASE)
## Place laissée à gauche et à droite : un sprite est plus large que son losange.
const MARGE_LATERALE: float = maxf(0.0, (COTE_DU_SPRITE - TAILLE_CASE) / 2.0)
## Décalage vers la droite : sans lui, la moitié gauche de la carte serait à
## des positions négatives. La pointe gauche de la carte touche ainsi le bord.
const ORIGINE_X: float = DonneesCarte.HAUTEUR_CARTE * TAILLE_CASE / 2.0 + MARGE_LATERALE

## Les bâtiments posés à plat sur le sol (pas de hauteur, pas d'ombre).
const POSES_A_PLAT: Array[String] = ["route", "parcelle"]

## Marge laissée autour de la carte quand on la cadre entière.
const MARGE: float = 12.0

## Taille maximale d'une case à l'écran : le zoom le plus proche (les bâtiments étant dessinés
## à 85 % de leur case, on peut s'approcher un peu plus qu'avant).
const TAILLE_CASE_MAXIMALE: float = 72.0
const ZOOM_MAXIMUM: float = TAILLE_CASE_MAXIMALE / TAILLE_CASE

## Taille visée d'une case au démarrage, en points d'écran.
##
## Au départ du projet (téléphone), en dessous de 40 points un doigt ne visait plus une case :
## c'est ce qui fixait le zoom de départ.
## (52 depuis que les bâtiments sont dessinés plus petits dans leur case : ils gardent ainsi
## la même taille à l'écran au démarrage.)
## Audit PC (2026-12-01) : à la souris, on vise bien plus petit qu'au doigt ; on démarre un peu plus loin (46),
## pour voir plus de ville d'un coup.
const TAILLE_CASE_CONFORTABLE: float = 46.0

## Au-delà de cette distance (points d'écran), un clic devient un glissé.
const GLISSEMENT_MINIMAL: float = 8.0

## Un cran de molette (ou un appui sur +) multiplie le zoom par ce nombre.
const ZOOM_PAR_CRAN: float = 1.18

## Vitesse de la carte avec les flèches ou ZQSD, en points d'écran par seconde.
const VITESSE_CLAVIER: float = 300.0

const TAILLE_TEXTE: int = 12

## Les couleurs d'avant la nuit 3 encore utilisées (fond de l'écran, texte des étiquettes simples,
## turquoise de la sélection sur la carte). L'interface, elle, prend la palette v2 plus bas.
const COULEUR_FOND := Color("101314")
const COULEUR_TEXTE := Color("e9e4d4")
## Le turquoise : sélection, survol, bordures importantes.
const COULEUR_ACCENT := Color("3fcfc0")
## Couleur du texte quand la ville est en danger (révolte, dette, tribut proche).
const COULEUR_TEXTE_ALERTE := Color("ff8a6a")

## G2 : la flamme errante est un feu d'âme, violet pâle (le turquoise est déjà la couleur des
## âmes et de l'interface) ; ses cendres sont grises.
const COULEUR_FLAMME_D_AME := Color("c9b3ff")
const COULEUR_FLAMME_D_AME_SOMBRE := Color("7b52d6")
const COULEUR_CENDRE := Color("8a8a8f")
## La brume grise de la contagion d'oubli.
const COULEUR_BRUME_D_OUBLI := Color("b8bcbc")

# ─── Palette v2 (nuit 3, DESIGN_REFONTE.md §4) ───
## Interface : ardoise bleu-vert, métal patiné, os pâle, turquoise pour l'actif, or pour les oboles.
const HUD_ENCRE := Color("1a262b")
const HUD_ENCRE_PROFONDE := Color("0f171a")
const HUD_PLAQUE := Color("22323a")
const HUD_PLAQUE_SURVOL := Color("2b4148")
const HUD_PLAQUE_APPUI := Color("163238")
const HUD_METAL := Color("6f6a58")
const HUD_OS := Color("c9bd98")
const HUD_LISERE := Color("2c6f6a")
const HUD_TEXTE := Color("ece4cf")
const HUD_TEXTE_DISCRET := Color("93a19b")
const HUD_TITRE := Color("a8ece1")
const HUD_ACTIF := Color("3fcfc0")
const HUD_FOND_ACTIF := Color("1d5a5c")
const HUD_OR := Color("e6b85c")
const HUD_OR_SOMBRE := Color("8a6a2c")
## Le noir bleuté des creux (rainures, fonds de pastille, cœur des coins d'os).
const HUD_CREUX := Color("0a1012")
## Le titre du jeu, d'un blanc d'os lumineux (menu principal).
const HUD_TITRE_LUMINEUX := Color("e9f6ee")
const ETAT_BON := Color("7fd48a")
const ETAT_ATTENTION := Color("e8b04a")
## Contraste texte / fond 4,8 (lisible) ; avant e0564a (4,1).
const ETAT_DANGER := Color("eb6455")
## Opacité des panneaux posés sur la ville (on devine la ville au travers, à peine).
const HUD_OPACITE: float = 0.94

## La ville : une couleur par catégorie (socles, lampes, halos). La couleur vient de la lumière.
const COULEUR_DE_CATEGORIE: Dictionary = {
	"base": Color("cbbf9f"),
	"habitation": Color("f0d49a"),
	"vivres": Color("e89a3c"),
	"sante": Color("3fcfc0"),
	# Étape 1 (D5) : la culture quitte le violet (réservé à la malédiction). Blanc glacé plutôt que
	# turquoise blanchi : il se sépare de la santé par la clarté, même pour un joueur daltonien.
	"culture": Color("e6fafa"),
	"securite": Color("d65a3a"),
}

## Tailles de texte de l'interface refaite (en points ; 10 pt = 15 px à 1280×720, le minimum lisible).
const TEXTE_HUD_MIN: int = 10
const TEXTE_HUD: int = 11
const TEXTE_HUD_TITRE: int = 15

## Nuit 3 : l'aperçu de pose prend les couleurs d'état de la palette v2 (avant : 4caf50 / d9534f, trop vifs).
const COULEUR_APERCU_POSSIBLE := ETAT_BON
const COULEUR_APERCU_REFUSE := ETAT_DANGER

## Le sol « gravé » est dessiné par le code (STYLE.md §6), pas par des images :
## aplats de couleur avec un contour noir. Couleurs relevées la nuit du 2026-11-06
## (rendu mesuré sur captures, voir STYLE.md §4).
## Nuit 3 : le sol passe plus sombre et plus froid (bleu-vert) : il est calme, les bâtiments et
## leurs lampes ressortent dessus (DESIGN_REFONTE.md §4). Avant : 5e6659 / 4d5548.
## Étape 1, S2 : la lande est relevée de 35413f à 3e4d4a (mesure : sans cela la vue large dépassait 75 %
## de zones très sombres) ; son motif suit (avant 2c3734).
const COULEUR_TERRE_DES_MORTS := Color("3e4d4a")
const COULEUR_TERRE_MOTIF := Color("313d3a")
## G1 : le fleuve d'Oubli est fait d'âmes perdues : une eau laiteuse gris-turquoise pâle,
## désaturée, un peu plus sombre que les âmes errantes pour qu'elles se détachent dessus.
const COULEUR_FLEUVE := Color("7a9995")
const COULEUR_FLEUVE_PROFOND := Color("5a7774")
## Nuit 4 : le milieu d'un large bras du fleuve (shader du fleuve, lecture floue du masque).
const COULEUR_FLEUVE_ABYSSE := Color("29474a")
## Nuit 4 : les taches de la lande (shader du sol).
const COULEUR_MOUSSE := Color("2b4036")
const COULEUR_CENDRE_DU_SOL := Color("5c696b")
## Les volutes à la surface et la frange de brume le long de la berge.
const COULEUR_FLEUVE_REFLET := Color("cfe9e4")
const COULEUR_ROCHER := Color("8d9190")
const COULEUR_ROCHER_OMBRE := Color("5b5f5f")
## G1 « moins de cubes » : le chemin d'ombre est un sable des âmes, sombre et granuleux ;
## une parcelle (et l'abri de brume) est posée sur de la terre fraîchement retournée, avec une
## stèle vierge. Bords fondus par le shader du sol (game/shader_du_sol.gd), sans contour.
## Étape 1 : les chemins sont des routes pavées sombres (pierre bleu-vert), plus du sable beige.
## COULEUR_SABLE = le pavé clair, COULEUR_SABLE_GRAIN = le pavé foncé, puis les joints et la bordure.
## Mesuré sur capture : avec 3a4a46 / 2f3b38 seuls, la route se confondait avec la lande (35413f) ;
## le pavé clair est donc relevé, le pavé foncé reprend la valeur de la charte.
const COULEUR_SABLE := Color("4d5f59")
const COULEUR_SABLE_GRAIN := Color("445650")  # S2 : relevé (avant 3a4a46, plus sombre que la lande relevée)
const COULEUR_JOINT := Color("1c2a28")
const COULEUR_BORDURE_DE_ROUTE := Color("545d4e")
## Le socle d'un bâtiment : une dalle neutre ; seuls les services y ajoutent un liseré de couleur.
const COULEUR_SOCLE := Color("1c2a28")
const CATEGORIES_A_LISERE: Array[String] = ["sante", "culture", "securite"]
const COULEUR_TERRE_RETOURNEE := Color("2f2a24")
const COULEUR_SILLON := Color("4b4237")
const COULEUR_STELE := Color("bdb9aa")
const COULEUR_STELE_OMBRE := Color("8a877b")
const COULEUR_BRIN := Color("5f6d66")
## Nuit 3 : les fleurs et les os du sol sont plus discrets (le sol doit rester calme). Avant : ece8d6.
const COULEUR_ASPHODELE := Color("b9b8a8")
const COULEUR_OS_DU_SOL := Color("8f8c7e")
const COULEUR_FALAISE_GAUCHE := Color("343a37")
const COULEUR_FALAISE_DROITE := Color("252a28")
const COULEUR_FALAISE_STRIES := Color("181b1a")
## L'épaisseur de terre sous la carte, vue de côté sur ses deux bords du bas.
## Nuit 4 : 9 → 64, l'île a enfin une épaisseur (strates, pointes, racines : DecorDuSol.falaise).
const HAUTEUR_FALAISE: float = 64.0
const COULEUR_CONTOUR_SOL := Color("111111")
## Épaisseur (dans le monde) du contour du bord de la carte (le seul qui reste, G1).
const EPAISSEUR_CONTOUR_SOL: float = 0.9

## Les images : terrains, bâtiments et niveaux d'habitation.
## Les 22 sprites des bâtiments et des niveaux d'habitation sont les gravures
## de la nuit 2 (256 × 256). Les images de l'herbe, de l'eau, du rocher, de la
## route et de la parcelle sont d'anciennes images 32 × 32 : le jeu ne les dessine
## plus (le sol est dessiné par le code), elles restent seulement dans le dossier.
## S'il en manquait une, le bâtiment serait dessiné en carré gris avec un « ? ».
const DOSSIER_IMAGES: String = "res://assets/sprites/"
const IMAGES: Array[String] = [
	"herbe", "eau", "rocher",
	"route", "ferme", "grenier", "marche", "puits", "fontaine", "thermes",
	"temple", "grandTemple", "ecole", "theatre", "arene",
	"petitAutel", "bassin", "bains", "forum", "odeon", "vigiles",
	"parcelle", "tente", "maison", "villa", "domus", "palais",
]

## L'identifiant du terrain « rocher » (un des DonneesCarte.TERRAINS, vérifié par un test).
const TERRAIN_ROCHER: String = "rocher"

## Les sprites des bâtiments debout (gravure) : tout ce qui n'est pas du sol.
const IMAGES_DE_BATIMENTS: Array[String] = [
	"ferme", "grenier", "marche", "puits", "fontaine", "thermes",
	"temple", "grandTemple", "ecole", "theatre", "arene",
	"petitAutel", "bassin", "bains", "forum", "odeon", "vigiles",
	"tente", "maison", "villa", "domus", "palais",
]

## Les habitations et les services les plus répétés ont plusieurs dessins (`tente`, `tente_2`…) : un quartier
## n'est plus une suite de copies. Valeur = nombre de dessins (le premier porte le nom du niveau).
const VARIANTES: Dictionary = {"tente": 2, "maison": 2, "villa": 3, "domus": 2, "palais": 2, "puits": 3, "marche": 2, "ferme": 2, "grenier": 2, "vigiles": 3, "fontaine": 2, "bassin": 3, "petitAutel": 3, "temple": 2, "thermes": 2, "ecole": 2, "theatre": 2, "odeon": 2}

## Étape 5 (essai, 15/11) : le puits d'oubli n'a plus qu'UN dessin à l'écran, le puits bas (`puits_3`). Ses anciens dessins
## (`puits`, `puits_2`, à grande arche d'os) masquaient le pied des monuments ; ils restent dans les fichiers et dans
## l'atlas (barre de construction, retour arrière : retirer cette ligne).
const DESSIN_UNIQUE: Dictionary = {
	"grandTemple": "grandTemple_n4", "arene": "arene_n4", "bains": "bains_n4", "forum": "forum_n4"}

## Nuit 4 : les six services les plus posés ont deux dessins neufs, choisis case par case (stable) : une rangée de
## services n'est plus une suite de copies. Le premier sert aussi de miniature dans le menu.
const DESSINS_ALTERNES: Dictionary = {
	"temple": ["temple_n4", "temple_n4b"], "ecole": ["ecole_n4", "ecole_n4b"], "thermes": ["thermes_n4", "thermes_n4b"],
	"fontaine": ["fontaine_n4", "fontaine_n4b"], "theatre": ["theatre_n4", "theatre_n4b"], "marche": ["marche_n4", "marche_n4b"],
	"ferme": ["ferme_n4", "ferme_n4b"], "grenier": ["grenier_n4", "grenier_n4b"],
	# Les cinq petits services de l'étape 5 : leur dessin bas du 15/11 et un second dessin neuf ; les anciens (hautes
	# arches d'os) ne sont plus montrés.
	"puits": ["puits_3", "puits_n4b"], "bassin": ["bassin_3", "bassin_n4b"], "petitAutel": ["petitAutel_3", "petitAutel_n4b"],
	"odeon": ["odeon_2", "odeon_n4b"], "vigiles": ["vigiles_3", "vigiles_n4b"],
}

## Nuit 4 (16-17/11/2026) : les 12 services encore à l'ancien dessin sont refaits au gabarit de l'étape 5 (bas, pierre
## neutre, lueurs turquoise ; `outils/preparer_services_nuit4.py`). Chacun n'a plus qu'un dessin à l'écran (DESSIN_UNIQUE).
## Retour arrière : retirer leurs lignes de DESSIN_UNIQUE (les anciens fichiers sont toujours là).
const DESSINS_DE_LA_NUIT_4: Array[String] = ["ferme_n4", "grenier_n4", "marche_n4", "fontaine_n4", "thermes_n4",
	"temple_n4", "ecole_n4", "theatre_n4", "grandTemple_n4", "arene_n4", "bains_n4", "forum_n4",
	"temple_n4b", "ecole_n4b", "thermes_n4b", "fontaine_n4b", "theatre_n4b", "marche_n4b", "ferme_n4b", "grenier_n4b",
	"puits_n4b", "bassin_n4b", "petitAutel_n4b", "odeon_n4b", "vigiles_n4b"]

## Un bâtiment sans image : couleur et lettre de secours (vides depuis S13).
const COULEUR_BATIMENT: Dictionary = {}
const LETTRE_BATIMENT: Dictionary = {}


# ─── L'isométrie : passer d'une case de la grille à un point du monde ───
#
# La case (x, y) est un losange. Faire +1 en x descend vers la droite,
# +1 en y descend vers la gauche. La case (0, 0) est donc tout en haut de la
# carte, qui forme elle-même un grand losange.

## Le milieu du losange de la case (x, y), dans le monde.
static func centre_sol(x: int, y: int) -> Vector2:
	return Vector2(ORIGINE_X + (x - y) * TAILLE_CASE / 2.0,
			MARGE_DU_HAUT + (x + y + 1) * HAUTEUR_CASE / 2.0)


## Les quatre coins du losange de la case (x, y) : haut, droite, bas, gauche.
static func losange(x: int, y: int) -> PackedVector2Array:
	var c := centre_sol(x, y)
	var l := TAILLE_CASE / 2.0
	var h := HAUTEUR_CASE / 2.0
	return PackedVector2Array([c + Vector2(0, -h), c + Vector2(l, 0), c + Vector2(0, h), c + Vector2(-l, 0)])


## Le losange de la case (x, y), rétréci de cette marge (pour un contour ou
## une ruine qui ne déborde pas sur les cases voisines).
static func losange_retreci(x: int, y: int, marge: float) -> PackedVector2Array:
	var c := centre_sol(x, y)
	var l := TAILLE_CASE / 2.0 - marge
	var h := HAUTEUR_CASE / 2.0 - marge / 2.0
	return PackedVector2Array([c + Vector2(0, -h), c + Vector2(l, 0), c + Vector2(0, h), c + Vector2(-l, 0)])


## Le rectangle d'un bâtiment debout sur la case (x, y) : un carré de COTE_DU_SPRITE
## dont le bas (le pied du bâtiment) est posé sur la pointe du bas de son losange.
## Avec une échelle plus petite que 1 (maison pauvre), le carré rétrécit et son pied
## rentre vers le milieu de la case : il reste du sol tout autour.
static func rect_debout(x: int, y: int, echelle: float = 1.0) -> Rect2:
	var c := centre_sol(x, y)
	var cote := COTE_DU_SPRITE * echelle
	var pied := c.y + HAUTEUR_CASE / 2.0 * echelle
	return Rect2(c.x - cote / 2.0, pied - cote, cote, cote)


## G1 « moins de cubes » : la taille du dessin d'une maison suit son niveau (présentation,
## pas une règle). Un quartier pauvre est aéré, un quartier riche dense. Absent = 1,0.
const ECHELLE_DU_DESSIN: Dictionary = {"tente": 0.60, "maison": 0.72, "villa": 0.84, "domus": 0.95, "palais": 1.0}


## Le quadrillage n'apparaît que pendant la pose, autour de la case visée, sur ce nombre de cases.
const RAYON_DU_QUADRILLAGE: int = 4


## Une tache de terre aux bords irréguliers sous le pied d'un bâtiment : il sort du sol au lieu
## d'être une boîte posée dessus. Toujours la même pour une graine donnée ; aplatie (isométrie).
static func tache_d_ancrage(centre: Vector2, rayon: float, graine: int) -> PackedVector2Array:
	var points := PackedVector2Array()
	for k in 10:
		var angle := TAU * k / 10.0
		var r := rayon * (0.8 + 0.3 * float(absi(hash(Vector2i(graine, k))) % 100) / 100.0)
		points.append(centre + Vector2(cos(angle) * r, sin(angle) * r * 0.5))
	return points


static func echelle_du_dessin(nom: String) -> float:
	return float(ECHELLE_DU_DESSIN.get(nom, 1.0))


## L'échelle du dessin d'une case : le niveau de sa maison, sinon son bâtiment. Avec sa place, un palais
## signature (fin de l'étape 3) est dessiné plus grand : le monument domine son quartier.
static func echelle_de_la_case(c: Case, p: Vector2i = Vector2i(-1, -1)) -> float:
	if c.maison != null and c.maison.niveau == NIVEAU_DU_PALAIS and _palais_signatures.has(p):
		return ECHELLE_DU_PALAIS_SIGNATURE
	return echelle_du_dessin(c.maison.niveau if c.maison != null else c.batiment)


## La case dont le losange contient ce point du monde (elle peut être hors de
## la carte : à vérifier ensuite).
static func case_sous(point_monde: Vector2) -> Vector2i:
	var px := point_monde.x - ORIGINE_X
	var py := point_monde.y - MARGE_DU_HAUT
	return Vector2i(floori(py / HAUTEUR_CASE + px / TAILLE_CASE), floori(py / HAUTEUR_CASE - px / TAILLE_CASE))


## La taille du monde pour une carte de cette taille (le rectangle qui entoure
## le grand losange, plus la marge du haut).
static func taille_du_monde(largeur_carte: int, hauteur_carte: int) -> Vector2:
	return Vector2((largeur_carte + hauteur_carte) * TAILLE_CASE / 2.0 + 2.0 * MARGE_LATERALE,
			MARGE_DU_HAUT + (largeur_carte + hauteur_carte) * HAUTEUR_CASE / 2.0 + HAUTEUR_FALAISE)


## L'ordre dans lequel dessiner les cases : du fond de la carte vers l'avant,
## diagonale par diagonale. Un bâtiment est ainsi dessiné après ceux qui sont
## derrière lui, et peut cacher leur pied.
static func ordre_de_dessin(largeur_carte: int, hauteur_carte: int) -> Array[Vector2i]:
	var ordre: Array[Vector2i] = []
	for diagonale in largeur_carte + hauteur_carte - 1:
		for x in range(maxi(0, diagonale - hauteur_carte + 1), mini(largeur_carte - 1, diagonale) + 1):
			ordre.append(Vector2i(x, diagonale - x))
	return ordre


## Tous les noms d'images des variantes (`tente_2`, `villa_3`…), sans les noms de base.
static func noms_des_variantes() -> Array[String]:
	var noms: Array[String] = []
	for nom in VARIANTES:
		for numero in range(2, int(VARIANTES[nom]) + 1):
			noms.append("%s_%d" % [nom, numero])
	return noms


## Le dessin à montrer pour ce nom sur cette case : toujours le même pour une case donnée,
## mais variable d'une case à l'autre. Les bâtiments sans variantes gardent leur nom.
static func variante(nom: String, x: int, y: int) -> String:
	if DESSIN_UNIQUE.has(nom):
		return DESSIN_UNIQUE[nom]
	if DESSINS_ALTERNES.has(nom):
		var dessins: Array = DESSINS_ALTERNES[nom]
		return dessins[absi(hash(Vector3i(x, y, 5))) % dessins.size()]
	if not VARIANTES.has(nom):
		return nom
	var choix := absi(hash(Vector3i(x, y, 5))) % int(VARIANTES[nom])
	return nom if choix == 0 else "%s_%d" % [nom, choix + 1]


## ─── Étape 3 de la refonte (mission de nuit du 2026-11-14) : l'architecture par quartier ───
##
## Les habitations sont dessinées dans l'une des trois familles de quartier (images Scenario,
## `assets/sprites/familles/`, préparées par `outils/preparer_familles.py`) :
##   os      : l'ossuaire (pierre pâle, voûtes et côtes d'os) ;
##   ardoise : ardoise et fer (pignons gothiques pointus, ferronnerie) ;
##   cuivre  : vert-de-gris (dômes et toits arrondis de cuivre, oculus) ;
##   roc     : taillé dans le roc (blocs monolithes, portes trapézoïdales, sommets en gradins).
## Un quartier (un bloc de COTE_D_UN_QUARTIER cases) a sa famille ; quelques maisons venues d'ailleurs
## s'y glissent (PART_D_ETRANGERES sur 100) : une ville bâtie, rebâtie, transformée au fil du temps.
## Toujours le même dessin pour une case donnée. Pur affichage : aucune règle ne change.
const DOSSIER_DES_FAMILLES: String = "familles/"
const FAMILLES: Array[String] = ["os", "ardoise", "cuivre", "roc"]
## Le niveau d'une habitation → son rang dans les familles.
const RANG_DE_L_HABITATION: Dictionary = {"tente": "abri", "maison": "tombe", "villa": "caveau", "domus": "mausolee", "palais": "palais"}
## Le nombre de dessins de chaque famille, par rang.
const DESSINS_PAR_FAMILLE: Dictionary = {
	"os": {"abri": 2, "tombe": 3, "caveau": 3, "mausolee": 2, "palais": 2},
	"ardoise": {"abri": 2, "tombe": 3, "caveau": 3, "mausolee": 2, "palais": 2},
	"cuivre": {"abri": 2, "tombe": 3, "caveau": 3, "mausolee": 2, "palais": 2},
	"roc": {"abri": 2, "tombe": 2, "caveau": 2, "mausolee": 2, "palais": 2},
}
const COTE_D_UN_QUARTIER: int = 6
const PART_D_ETRANGERES: int = 12


## La famille du quartier de cette case.
static func famille_du_quartier(x: int, y: int) -> String:
	var bloc := Vector2i(floori(x / float(COTE_D_UN_QUARTIER)), floori(y / float(COTE_D_UN_QUARTIER)))
	return FAMILLES[absi(hash(Vector3i(bloc.x, bloc.y, 31))) % FAMILLES.size()]


## La famille dans laquelle est dessinée la maison de cette case (celle du quartier, ou une étrangère).
static func famille_de_la_case(x: int, y: int) -> String:
	var h := absi(hash(Vector3i(x, y, 47)))
	if h % 100 < PART_D_ETRANGERES:
		return FAMILLES[(h / 100) % FAMILLES.size()]
	return famille_du_quartier(x, y)


## Le dessin à montrer pour ce nom sur cette case : une habitation prend un dessin de la famille de son
## quartier ; tout autre bâtiment garde ses variantes (voir `variante`).
## Les noms déjà calculés pour les habitations ({ Vector3i(x, y, rang) : nom }) : le dessin d'une case ne
## change jamais, et la carte est redessinée souvent (mesuré : le calcul coûtait ≈ 2,8 ms par rafraîchissement).
static var _dessins_des_habitations: Dictionary = {}
const RANGS_DES_FAMILLES: Array[String] = ["abri", "tombe", "caveau", "mausolee", "palais"]


static func dessin(nom: String, x: int, y: int) -> String:
	if not RANG_DE_L_HABITATION.has(nom):
		return variante(nom, x, y)
	if nom == NIVEAU_DU_PALAIS and _palais_signatures.has(Vector2i(x, y)):
		return _palais_signatures[Vector2i(x, y)]
	var cle := Vector3i(x, y, RANGS_DES_FAMILLES.find(RANG_DE_L_HABITATION[nom]))
	var deja: Variant = _dessins_des_habitations.get(cle)
	if deja != null:
		return deja
	var calcule := _dessin_d_une_habitation(nom, x, y)
	_dessins_des_habitations[cle] = calcule
	return calcule


static func _dessin_d_une_habitation(nom: String, x: int, y: int) -> String:
	var famille := famille_de_la_case(x, y)
	var rang: String = RANG_DE_L_HABITATION[nom]
	var nombre := int(DESSINS_PAR_FAMILLE[famille][rang])
	var numero := 1 + absi(hash(Vector3i(x, y, 59))) % nombre
	return "%s%s_%s_%d" % [DOSSIER_DES_FAMILLES, famille, rang, numero]


## Tous les noms d'images des familles (pour l'atlas).
static func noms_des_familles() -> Array[String]:
	var noms: Array[String] = []
	for famille: String in DESSINS_PAR_FAMILLE:
		for rang: String in DESSINS_PAR_FAMILLE[famille]:
			for numero in range(1, int(DESSINS_PAR_FAMILLE[famille][rang]) + 1):
				noms.append("%s%s_%s_%d" % [DOSSIER_DES_FAMILLES, famille, rang, numero])
	return noms


## ─── Fin de l'étape 3 (2026-11-15) : les palais signatures ───
##
## Chaque famille a un palais monumental, son emblème (ossuaire : grande halle voûtée de côtes d'os et dôme ;
## ardoise et fer : couronne de flèches gothiques ; vert-de-gris : grappe de dômes de cuivre ; roc : montagne
## taillée à deux aiguilles). Il n'est pas une règle : c'est le dessin d'UN palais par quartier, celui de la
## famille du quartier (pas une maison venue d'ailleurs) le plus proche du centre du quartier. Les autres palais
## gardent leurs dessins de tour. Image plus large que les autres (80 % de l'image au lieu de 65 %) : le
## monument remplit sa case. Désignés par `designer_les_palais_signatures` quand la ville change.
const NIVEAU_DU_PALAIS: String = "palais"
## Un palais signature est dessiné à cette échelle (un palais ordinaire : 1,0). Avec son image plus large, il
## couvre environ 1,5 case à l'écran et dépasse les toits : il déborde sur ses voisins, comme un monument.
const ECHELLE_DU_PALAIS_SIGNATURE: float = 1.4
const PALAIS_SIGNATURE: String = "familles/%s_palais_signature"
## { Vector2i : nom de l'image } des palais dessinés en monument.
static var _palais_signatures: Dictionary = {}


static func nom_du_palais_signature(famille: String) -> String:
	return PALAIS_SIGNATURE % famille


## Les images des quatre palais signatures (pour l'atlas).
static func noms_des_palais_signatures() -> Array[String]:
	var noms: Array[String] = []
	for famille in FAMILLES:
		noms.append(nom_du_palais_signature(famille))
	return noms


## Choisit, dans chaque quartier, le palais dessiné en monument (voir plus haut). Rend vrai si le choix a changé.
static func designer_les_palais_signatures(carte: Carte) -> bool:
	var meilleurs := {}
	for y in carte.hauteur:
		for x in carte.largeur:
			var c := carte.cases[y * carte.largeur + x]
			if c.maison == null or c.maison.niveau != NIVEAU_DU_PALAIS:
				continue
			var famille := famille_du_quartier(x, y)
			if famille_de_la_case(x, y) != famille or not _a_un_palais_signature(famille):
				continue
			var bloc := Vector2i(floori(x / float(COTE_D_UN_QUARTIER)), floori(y / float(COTE_D_UN_QUARTIER)))
			var centre := (Vector2(bloc) + Vector2(0.5, 0.5)) * COTE_D_UN_QUARTIER - Vector2(0.5, 0.5)
			# Le plus proche du centre ; à égalité, toujours le même (la plus petite case dans l'ordre de lecture).
			var rang := Vector2(x, y).distance_squared_to(centre) * 10000.0 + float(y * carte.largeur + x)
			if not meilleurs.has(bloc) or rang < float(meilleurs[bloc][0]):
				meilleurs[bloc] = [rang, Vector2i(x, y), famille]
	var choisis := {}
	for bloc in meilleurs:
		choisis[meilleurs[bloc][1]] = nom_du_palais_signature(meilleurs[bloc][2])
	if choisis == _palais_signatures:
		return false
	_palais_signatures = choisis
	return true


## Une famille dont l'image du palais signature manque garde ses palais ordinaires (jamais de bloc vide).
static var _signatures_presentes: Dictionary = {}


static func _a_un_palais_signature(famille: String) -> bool:
	if not _signatures_presentes.has(famille):
		_signatures_presentes[famille] = ResourceLoader.exists(DOSSIER_IMAGES + nom_du_palais_signature(famille) + ".png")
	return _signatures_presentes[famille]


## Les cases des palais dessinés en monument (pour les tests et les captures).
static func palais_signatures() -> Dictionary:
	return _palais_signatures.duplicate()


## La part de la hauteur de l'image (0 = le haut) où commence la partie visible d'un
## sprite, pour placer flammes et fumée sur le bâtiment et pas dans le vide. On la
## mesure une fois par sprite. Sans image (ruine, case vide) : le milieu.
static var _haut_visible: Dictionary = {}


static func haut_visible_du_sprite(nom: String) -> float:
	if _haut_visible.has(nom):
		return _haut_visible[nom]
	var fraction := 0.5
	var texture := image(nom)
	if texture != null:
		var vue := texture.get_image()
		fraction = float(vue.get_used_rect().position.y) / float(vue.get_height())
	_haut_visible[nom] = fraction
	return fraction


## Un disque flou (blanc au centre, transparent au bord) : pour les lueurs et les particules.
## Fabriqué une fois par taille.
static var _disques: Dictionary = {}


static func disque_flou(cote: int) -> Texture2D:
	if _disques.has(cote):
		return _disques[cote]
	var degrade := Gradient.new()
	degrade.set_color(0, Color(1, 1, 1, 1))
	degrade.set_color(1, Color(1, 1, 1, 0))
	degrade.add_point(0.45, Color(1, 1, 1, 0.45))
	var texture := GradientTexture2D.new()
	texture.gradient = degrade
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.width = cote
	texture.height = cote
	_disques[cote] = texture
	return texture


## Un matériau qui AJOUTE la lumière à ce qu'il y a dessous (lueurs, flammes, lucioles).
static func materiau_additif() -> CanvasItemMaterial:
	var materiau := CanvasItemMaterial.new()
	materiau.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return materiau


## Les couleurs des ressources dans la barre du haut.
const COULEUR_OBOLES := "f3d36b"
const COULEUR_AMES := "8ff0e0"
const COULEUR_OFFRANDES := "c9d98a"
## Un « oui » (service présent) et un « non » (manquant, alerte) dans les fiches.
const COULEUR_OUI := "7fe3b0"
const COULEUR_NON := "ff8a6a"


## Le texte en couleur (BBCode, pour la barre du haut).
static func coloree(texte: String, couleur_hex: String) -> String:
	return "[color=#%s]%s[/color]" % [couleur_hex, texte]


## Le même texte sans ses balises de couleur.
static func sans_couleur(texte: String) -> String:
	var expression := RegEx.new()
	expression.compile("\\[/?color[^\\]]*\\]")
	return expression.sub(texte, "", true)


## « 1 âme », « 75 âmes » : le pluriel qui convient.
static func ames(nombre: int) -> String:
	# Session « jouable » : les milliers séparés (« 24 556 habitants »), comme les montants d'or.
	return "%s habitant%s" % [Aide._milliers(nombre), "" if nombre <= 1 else "s"]


## La miniature d'un bâtiment du menu : son sprite, ou pour le chemin et le terrain (posés à plat,
## sans sprite) un losange de sable des âmes ou de terre retournée (avec sa stèle), dessiné ici.
## Null si on n'a rien à montrer.
static var _icones_plates: Dictionary = {}


static func miniature_du_menu(id: String) -> Texture2D:
	if IMAGES_DE_BATIMENTS.has(id):
		return image(DESSINS_ALTERNES[id][0] if DESSINS_ALTERNES.has(id) else DESSIN_UNIQUE.get(id, id))
	if not POSES_A_PLAT.has(id):
		return null
	if _icones_plates.has(id):
		return _icones_plates[id]
	var chemin := id == DonneesBatiments.BATIMENT_ROUTE
	var cote := 96
	var vue := Image.create(cote, cote, false, Image.FORMAT_RGBA8)
	var milieu := cote / 2.0
	for y in cote:
		for x in cote:
			# Un losange deux fois plus large que haut, centré, aux bords fondus (pas de contour).
			var distance := absf(x + 0.5 - milieu) / (cote * 0.46) + absf(y + 0.5 - milieu) / (cote * 0.23)
			if distance > 1.0:
				continue
			var grain := absi(hash(Vector2i(x, y))) % 100
			var couleur: Color
			if chemin:
				couleur = COULEUR_SABLE if grain > 30 else COULEUR_SABLE_GRAIN
			else:
				couleur = COULEUR_SILLON if (x + y * 2) % 9 < 2 else COULEUR_TERRE_RETOURNEE
			couleur.a = clampf((1.0 - distance) * 8.0, 0.0, 1.0)
			vue.set_pixel(x, y, couleur)
	if not chemin:
		# La stèle vierge, plantée au fond du lot.
		for y in range(26, 50):
			for x in range(42, 54):
				var arrondi := y < 30 and absf(x - 47.5) > 3.5 + (y - 26)
				if arrondi:
					continue
				var bord := x == 42 or x == 53 or y == 49 or (y < 31 and absf(x - 47.5) > 2.5 + (y - 26))
				vue.set_pixel(x, y, COULEUR_CONTOUR_SOL if bord else (COULEUR_STELE_OMBRE if x > 49 else COULEUR_STELE))
	var texture := ImageTexture.create_from_image(vue)
	_icones_plates[id] = texture
	return texture


## Charge une image du dossier des sprites, ou null si elle n'existe pas.
static func image(nom: String) -> Texture2D:
	var chemin := DOSSIER_IMAGES + nom + ".png"
	return load(chemin) if ResourceLoader.exists(chemin) else null


## Une boîte de style unie, pour les fonds et les boutons.
static func boite(couleur: Color, bord: Color = Color.TRANSPARENT, epaisseur: int = 0, rayon: int = 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = couleur
	style.border_color = bord
	style.set_border_width_all(epaisseur)
	style.set_corner_radius_all(rayon)
	style.set_content_margin_all(4)
	return style


## Un texte simple, à la taille et la couleur voulues.
static func texte(taille: int = TAILLE_TEXTE, couleur: Color = COULEUR_TEXTE) -> Label:
	var etiquette := Label.new()
	etiquette.add_theme_font_size_override("font_size", taille)
	etiquette.add_theme_color_override("font_color", couleur)
	etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return etiquette
