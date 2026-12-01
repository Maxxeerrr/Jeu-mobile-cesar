class_name DonneesEconomie
extends RefCounted
## Économie mensuelle, recopiée de REGLES.md (section 5).

## Ce que produit une ferme chaque mois, en unités de blé.
## Nuit 5 (2026-11-30, à relire) : 30 (avant : 15). Max devait couvrir le bord du fleuve de jardins.
const PRODUCTION_DUNE_FERME: int = 30

## Ce que peut stocker **un** grenier. Sans grenier, le blé produit est perdu.
const CAPACITE_DUN_GRENIER: int = 400

## Une unité de blé nourrit ce nombre d'habitants pendant un mois.
const HABITANTS_NOURRIS_PAR_UNITE: int = 10

# ─── Dépenses, famine et révolte — REGLES.md, section 10 ───
# (l'entretien de chaque bâtiment est rangé avec lui, dans donnees_batiments.gd)

## Les taux d'impôt que le joueur peut choisir (section 10.4).
const TAUX_D_IMPOT: Array[String] = ["bas", "normal", "haut"]

const TAUX_DE_DEPART: String = "normal"

## Ce que rapporte un habitant chaque mois, en deniers, selon le taux.
## Attention : 0.5 est un nombre à virgule ; le total est arrondi vers le bas.
const IMPOT_PAR_HABITANT: Dictionary = {
	"bas": 0.5,
	"normal": 1.0,
	"haut": 2.0,
}

## Ce que le taux ajoute au mécontentement chaque mois.
const MECONTENTEMENT_DU_TAUX: Dictionary = {
	"bas": -5,
	"normal": 0,
	"haut": 5,
}

const NOM_DU_TAUX: Dictionary = {
	"bas": "Bas",
	"normal": "Normal",
	"haut": "Haut",
}

## Tribut à Rome (section 10.3) : au mois 12, à partir de l'an 2.
const MOIS_DU_TRIBUT: int = 12
const PREMIER_AN_DU_TRIBUT: int = 2
const TRIBUT_PAR_HABITANT: int = 3
## L'avertissement s'affiche ce nombre de mois avant l'échéance.
const MOIS_D_AVERTISSEMENT_DU_TRIBUT: int = 3
## Mécontentement ajouté, une fois, si le trésor ne suffit pas à payer.
const MECONTENTEMENT_TRIBUT_IMPAYE: int = 20

## L'audit du Roi Sans-Tête (section 14) : chaque année, le joueur déclare ses
## âmes. `part` : le pourcentage d'âmes déclarées ; `controle` : la chance
## d'être contrôlé (entre 0 et 1).
const DECLARATIONS: Array[String] = ["honnete", "arrangee", "truquee"]
const DECLARATION_DE_DEPART: String = "honnete"
const DECLARATION: Dictionary = {
	"honnete": {"nom": "Honnête", "part": 100, "controle": 0.0},
	"arrangee": {"nom": "Un peu fausse", "part": 75, "controle": 0.25},
	"truquee": {"nom": "Très fausse", "part": 50, "controle": 0.5},
}
## En cas de contrôle : l'amende vaut ce nombre de fois la somme cachée.
const AMENDE_PAR_OBOLE_CACHEE: int = 2
## Mécontentement ajouté, une fois, quand un contrôle tombe.
const MECONTENTEMENT_DU_CONTROLE: int = 10

## Défaite après ce nombre de mois d'affilée avec un trésor négatif (10.2).
const MOIS_DE_DETTE_AVANT_DEFAITE: int = 6

## Famine (section 10.5).
const MOIS_DE_FAMINE_TOLERES: int = 3
## Part des habitations abandonnées par mois de famine, au-delà des mois tolérés.
const PART_DES_HABITATIONS_ABANDONNEES: float = 0.1
const HABITATIONS_ABANDONNEES_AU_MINIMUM: int = 1

## Mécontentement (section 10.6).
const MECONTENTEMENT_MINIMUM: int = 0
const MECONTENTEMENT_MAXIMUM: int = 100
const MECONTENTEMENT_DE_DEPART: int = 0
const MECONTENTEMENT_FAMINE: int = 10
const MECONTENTEMENT_TRESOR_NEGATIF: int = 5
const MECONTENTEMENT_PAR_HABITATION_SANS_EAU: int = 1
const MECONTENTEMENT_SANS_EAU_AU_PLUS: int = 10
## Session « jouable » (REGLES.md, 21.2, à relire) : dans une grande ville, la colère de l'eau suit la **part** des
## habitations sans eau : +1 par tranche commencée de ce pourcentage, jamais plus que +1 par habitation (règle d'avant).
const POURCENT_SANS_EAU_PAR_POINT: int = 2
## Quand aucune cause n'a fait monter la jauge ce mois-ci, la ville se calme.
const MECONTENTEMENT_CALME: int = -3

## Révolte (section 10.7).
const SEUIL_DE_REFUS_DE_L_IMPOT: int = 80
const SEUIL_D_EMEUTE: int = 100
const MECONTENTEMENT_APRES_EMEUTE: int = 60
## Au moins ce nombre de bâtiments détruits par une révolte…
const BATIMENTS_DETRUITS_PAR_EMEUTE: int = 2
## … et, dans une grande ville, cette part de ses bâtiments (routes exceptées, maisons comprises), arrondie au-dessus
## (2026-12-01, décision de Max : « 2 bâtiments quand on a 10 000 âmes, c'est peu » ; à relire, REGLES.md 10.7).
const PART_DETRUITE_PAR_EMEUTE: float = 0.03

## Main-d'œuvre (section 12.2) : la part des habitants qui travaille,
## arrondie vers le bas pour la ville entière.
const PART_DES_HABITANTS_QUI_TRAVAILLENT: float = 0.5
