class_name Ville
extends RefCounted
## L'état complet de la ville.
##
## La population n'est pas rangée ici : elle se déduit des habitations,
## donc elle ne peut pas être fausse.
## Les règles qui la modifient sont dans regles_ville.gd.

var carte: Carte
var tresor: int
## Le blé stocké dans les greniers de la ville.
var ble: int = 0
var date: DateJeu = DateJeu.new()
## Le taux d'impôt choisi par le joueur.
var taux_d_impot: String = DonneesEconomie.TAUX_DE_DEPART
## La déclaration d'âmes pour le prochain sacrifice (REGLES.md, section 14).
var declaration: String = DonneesEconomie.DECLARATION_DE_DEPART
## La jauge de mécontentement de toute la ville, de 0 à 100.
var mecontentement: int = DonneesEconomie.MECONTENTEMENT_DE_DEPART
## Mois de famine d'affilée.
var mois_de_famine: int = 0
## Mois d'affilée terminés avec un trésor négatif.
var mois_de_dette: int = 0
## L'année en cours est une mauvaise récolte (REGLES.md, 11.3).
var mauvaise_recolte: bool = false
## Les dernières actions, de la plus ancienne à la plus récente.
var historique: Array[ActionAnnulable] = []
## Comment la partie s'est terminée (REGLES.md, section 13) : DonneesScenario.FIN_*,
## et pourquoi (RAISON_*, vide en cas de victoire). Une partie terminée n'avance plus.
var fin: String = DonneesScenario.FIN_AUCUNE
var raison_de_la_fin: String = ""
## Le mois de la fin (le dernier mois joué).
var fin_an: int = 0
var fin_mois: int = 0
## Le joueur a choisi « Continuer à jouer » après la victoire : plus d'objectif
## ni de date limite.
var partie_libre: bool = false
## Le plus grand nombre d'habitants jamais atteint (pour « ville vidée » et l'écran de fin).
var population_max: int = 0
## Mois d'affilée où la ville est vidée de ses habitants.
var mois_de_ville_videe: int = 0
## Où en est le tutoriel du début (S12.1) : numéro de l'étape, ou -1 s'il n'y en a pas.
var tuto_etape: int = DonneesTuto.ETAPE_AUCUNE
## Partie d'apprentissage (2026-11-21) : lancée depuis le menu, jamais sauvegardée, sans meilleur score ni bilan.
var est_un_tutoriel: bool = false
## Les décrets du Roi (REGLES.md, section 15) : le caprice en cours ("" = aucun), la photo de la ville au mois 1
## ({ "petitAutel": n, "bassin": n, "ames": n }), le dernier caprice tiré (jamais deux fois de suite) et les sceaux.
var decret: String = DonneesDecrets.AUCUN
var decret_depart: Dictionary = {}
var dernier_decret: String = DonneesDecrets.AUCUN
var sceaux: int = 0
## Les demandes du Roi (REGLES.md, section 22, nuit 5) : la sorte en cours ("" = aucune), ce que la ville était à
## l'annonce (avec la cible), la dernière sorte tirée (jamais deux fois de suite) et combien ont été tenues.
var demande: String = DonneesDemandes.AUCUNE
var demande_depart: Dictionary = {}
var derniere_demande: String = DonneesDemandes.AUCUNE
var demandes_tenues: int = 0
## Nuit 5 : les bâtiments détruits par un imprévu ou une révolte, pas encore rebâtis : { Vector2i: bâtiment }.
var ruines: Dictionary = {}
## Les nouvelles terres achetées (REGLES.md, section 23), dans l'ordre d'achat (DonneesTerres.TERRES).
var terres_achetees: Array[String] = []
## Les décrets déjà jugés, dans l'ordre : [{ "an", "decret", "respecte" }] (mission 2, 2026-11-22 : la frise des
## sceaux du règne). Ne sert qu'à raconter : aucune règle ne le lit.
var jugements: Array[Dictionary] = []
## Les âmes à la fin de chaque année, dans l'ordre (mission 2 : la courbe du règne sur l'écran de fin). Ne sert qu'à
## raconter : aucune règle ne le lit.
var ames_par_an: Array[int] = []
## Le Colosse (section 17.3) : étages bâtis (0 à 6). Le plus haut palier d'âmes jamais atteint (17.2, 0 = aucun).
var etages_du_colosse: int = 0
var palier: int = 0
## Réservé aux tests de parité avec la V1 (jamais utilisé par le jeu) : ni annonce ni jugement de décret, pour que
## ces tests continuent de vérifier les règles d'avant la section 15, sans le tirage de hasard qu'elle ajoute.
var decrets_ignores: bool = false
## Réservé à la ville d'essai des tests (jamais utilisé par le jeu) : tous les
## bâtiments tournent, quelle que soit la population. Ainsi, les tests qui
## portent sur autre chose (le blé, les impôts, les crues…) ne dépendent pas
## de la main-d'œuvre, comme ils ne dépendent pas du trésor de départ.
var main_d_oeuvre_ignoree: bool = false
## Les bâtiments sous cadenas (REGLES.md, section 18) : la plus haute ouverture atteinte (0 = départ).
var cadenas_ouverts: int = 0
## Le numéro de la carte (REGLES.md, section 19) : 0 = la carte classique.
var numero_de_carte: int = 0
## Réservé aux tests et aux outils (jamais utilisé par le jeu) : tous les bâtiments sont ouverts.
var cadenas_ignores: bool = false
## La difficulté de la partie (REGLES.md, section 21) : DonneesDifficulte.DOUX, NORMAL ou EXIGEANT.
var difficulte: String = DonneesDifficulte.DIFFICULTE_DE_DEPART
## Réservé aux outils d'équilibrage (jamais utilisé par le jeu, jamais sauvegardé) : { clé: valeur } qui remplace
## un réglage de la difficulté (voir ReglesDifficulte.valeur).
var reglages_d_essai: Dictionary = {}
## Combien de fois le Roi a déjà effacé une taxe impayable pendant ce règne (21.3).
var graces_utilisees: int = 0
## Les quartiers illuminés (21.5), comptés à la fin de chaque mois : combien, les habitants qui y vivent (leur bonus
## d'impôt est payé le mois suivant) et le plus grand nombre jamais atteint.
var quartiers_illumines: int = 0
var habitants_illumines: int = 0
var quartiers_record: int = 0
## Session « jouable » (G10) : la couverture des services gardée en mémoire et sa clé (ReglesRayons). Jamais
## sauvegardées : ce n'est qu'un raccourci de calcul.
var cle_de_la_couverture: PackedInt32Array = PackedInt32Array()
var couverture_en_memoire: Dictionary = {}
## Les premiers pas du règne déjà faits (21.7) : leurs identifiants (DonneesJalons.JALONS).
var jalons: Array[String] = []


func _init(carte_de_la_ville: Carte, tresor_de_depart: int) -> void:
	carte = carte_de_la_ville
	tresor = tresor_de_depart
