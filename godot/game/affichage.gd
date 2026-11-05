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

## La plus petite fenêtre permise sur PC, en pixels.
const TAILLE_FENETRE_MINIMALE := Vector2i(1280, 720)

## Le nom du jeu, sur l'écran titre (provisoire : à choisir par Max).
const NOM_DU_JEU: String = "Jeu romain"

## Largeur d'une case dans le monde : celle des images (32 × 32).
const TAILLE_CASE: float = 32.0

## Vue en plongée (« fausse 3/4 ») : le sol est aplati, comme vu par une
## caméra inclinée, mais les bâtiments restent debout à leur taille. Ils
## dépassent donc sur la rangée de derrière, ce qui donne l'impression de
## hauteur. Mettre 1.0 ici redonne la vue de dessus.
const APLATISSEMENT_DU_SOL: float = 0.75
const HAUTEUR_CASE: float = TAILLE_CASE * APLATISSEMENT_DU_SOL

## Les bâtiments posés à plat sur le sol (pas de hauteur, pas d'ombre).
const POSES_A_PLAT: Array[String] = ["route", "parcelle"]

## Marge laissée autour de la carte quand on la cadre entière.
const MARGE: float = 12.0

## Taille maximale d'une case à l'écran : un bon gros bouton sous le doigt.
const TAILLE_CASE_MAXIMALE: float = 60.0
const ZOOM_MAXIMUM: float = TAILLE_CASE_MAXIMALE / TAILLE_CASE

## Taille visée d'une case au démarrage, en points d'écran.
##
## En dessous de 40 points environ, un doigt ne vise plus une case avec
## certitude. C'est ce qui fixe le zoom de départ.
const TAILLE_CASE_CONFORTABLE: float = 44.0

## Au-delà de cette distance (points d'écran), un clic devient un glissé.
const GLISSEMENT_MINIMAL: float = 8.0

## Un cran de molette (ou un appui sur +) multiplie le zoom par ce nombre.
const ZOOM_PAR_CRAN: float = 1.18

## Vitesse de la carte avec les flèches ou ZQSD, en points d'écran par seconde.
const VITESSE_CLAVIER: float = 300.0

## Barre du haut : une seule ligne (date, deniers, boutons) qui prend la place
## de la carte. La ligne des détails (mécontentement, dépenses, tribut) se pose
## par-dessus la carte, seulement en cas d'alerte ou si le joueur la demande.
const HAUTEUR_LIGNE_BOUTONS: float = 26.0
const HAUTEUR_LIGNE_FINANCES: float = 16.0
const HAUTEUR_BARRE_HAUT: float = HAUTEUR_LIGNE_BOUTONS

## Hauteur de la rangée des catégories (en bas) et de celle des bâtiments
## (au-dessus, deux lignes de texte : nom et coût).
const HAUTEUR_BARRE_BAS: float = 30.0
const HAUTEUR_RANGEE_BATIMENTS: float = 36.0

const TAILLE_TEXTE: int = 12
const TAILLE_TEXTE_PETIT: int = 10

const COULEUR_FOND := Color("1b1b1b")
const COULEUR_FOND_BARRE := Color("26261f")
const COULEUR_TEXTE := Color("e8e0cf")
const COULEUR_TEXTE_DISCRET := Color("9c8f74")
## Couleur du texte quand la ville est en danger (révolte, dette, tribut proche).
const COULEUR_TEXTE_ALERTE := Color("ff8a6a")
const COULEUR_BOUTON := Color("3a3a34")
const COULEUR_BOUTON_CHOISI := Color("7a6a3a")
const COULEUR_BORD_FICHE := Color("7a6a3a")

## Contour d'un bâtiment en feu.
const COULEUR_FEU := Color("ff7a1a")
## Contour d'une ferme inondée.
const COULEUR_INONDATION := Color("5fb8ff")
## Contour des cases touchées par un imprévu le mois dernier.
const COULEUR_IMPREVU := Color("ffe14a")
## Contour de la case dont la fiche d'info est ouverte.
const COULEUR_SELECTION := Color.WHITE

const COULEUR_APERCU_POSSIBLE := Color("4caf50")
const COULEUR_APERCU_REFUSE := Color("d9534f")

## Les images : terrains, bâtiments et niveaux d'habitation.
## Toutes existent depuis S13 ; s'il en manquait une, le bâtiment serait
## dessiné en carré gris avec un « ? » (voir dessin_de_la_carte.gd).
const DOSSIER_IMAGES: String = "res://assets/sprites/"
const IMAGES: Array[String] = [
	"herbe", "eau", "rocher",
	"route", "ferme", "grenier", "marche", "puits", "fontaine", "thermes",
	"temple", "grandTemple", "ecole", "theatre", "arene",
	"petitAutel", "bassin", "bains", "forum", "odeon", "vigiles",
	"parcelle", "tente", "maison", "villa", "domus", "palais",
]

## Un bâtiment sans image : couleur et lettre de secours (vides depuis S13).
const COULEUR_BATIMENT: Dictionary = {}
const LETTRE_BATIMENT: Dictionary = {}


## Le rectangle de sol de la case (x, y), dans le monde.
static func rect_sol(x: int, y: int) -> Rect2:
	return Rect2(x * TAILLE_CASE, y * HAUTEUR_CASE, TAILLE_CASE, HAUTEUR_CASE)


## Le rectangle d'un bâtiment debout sur la case (x, y) : il garde sa taille
## d'image et pose sa base sur le bas de la case.
static func rect_debout(x: int, y: int) -> Rect2:
	return Rect2(x * TAILLE_CASE, (y + 1) * HAUTEUR_CASE - TAILLE_CASE, TAILLE_CASE, TAILLE_CASE)


## Le milieu du sol de la case (x, y).
static func centre_sol(x: int, y: int) -> Vector2:
	return rect_sol(x, y).get_center()


## La case qui se trouve sous ce point du monde.
static func case_sous(point_monde: Vector2) -> Vector2i:
	return Vector2i(floori(point_monde.x / TAILLE_CASE), floori(point_monde.y / HAUTEUR_CASE))


## Charge une image du dossier des sprites, ou null si elle n'existe pas.
static func image(nom: String) -> Texture2D:
	var chemin := DOSSIER_IMAGES + nom + ".png"
	return load(chemin) if ResourceLoader.exists(chemin) else null


## Une boîte de style unie, pour les fonds et les boutons.
static func boite(couleur: Color, bord: Color = Color.TRANSPARENT, epaisseur: int = 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = couleur
	style.border_color = bord
	style.set_border_width_all(epaisseur)
	style.set_content_margin_all(4)
	return style


## Un texte simple, à la taille et la couleur voulues.
static func texte(taille: int = TAILLE_TEXTE, couleur: Color = COULEUR_TEXTE) -> Label:
	var etiquette := Label.new()
	etiquette.add_theme_font_size_override("font_size", taille)
	etiquette.add_theme_color_override("font_color", couleur)
	etiquette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return etiquette
