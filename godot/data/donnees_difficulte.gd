class_name DonneesDifficulte
extends RefCounted
## Les trois difficultés et les réglages d'une partie (REGLES.md, section 21 — session « jouable », 2026-11-26,
## valeurs choisies et mesurées par Claude, à relire par Max).
##
## Une difficulté n'invente aucune règle : elle donne les chiffres de règles qui existent déjà (trésor de départ,
## taxe du Roi, frais, Colosse, imprévus). La simulation les lit par `ReglesDifficulte.valeur(ville, cle)`.

const DOUX: String = "doux"
const NORMAL: String = "normal"
const EXIGEANT: String = "exigeant"
## Dans l'ordre du menu.
const DIFFICULTES: Array[String] = [DOUX, NORMAL, EXIGEANT]
const DIFFICULTE_DE_DEPART: String = NORMAL

const NOMS: Dictionary = {
	DOUX: "Doux",
	NORMAL: "Normal",
	EXIGEANT: "Exigeant",
}
## Une phrase pour le menu (ce que la difficulté change, en mots simples).
const EXPLICATIONS: Dictionary = {
	DOUX: "Plus d'or au départ, taxe du Roi plus légère, moins d'incendies.",
	NORMAL: "La partie prévue.",
	EXIGEANT: "Moins d'or au départ, taxe du Roi plus lourde, plus d'incendies.",
}

## Les clés des réglages :
##   tresor_de_depart        : or au départ (REGLES.md, section 2) ;
##   taxe_par_habitant       : la taxe du Roi (10.3), en or par habitant, selon l'humeur du Roi
##                             (ans 2-4 / 5-7 / 8-10, comme les ordres : DonneesDecrets.DERNIER_AN_DES_NIVEAUX) ;
##   facteur_des_frais       : multiplie les frais de chaque bâtiment (10.1), arrondi vers le haut ;
##   couts_des_etages        : le prix de chaque étage du Colosse (17.3) ;
##   facteur_des_imprevus    : multiplie la chance des incendies, de la malédiction, de la mauvaise récolte
##                             et de la maladie (11) ;
##   graces_du_roi           : combien de fois par règne le Roi efface une taxe qu'on ne peut pas payer (21.3).
const REGLAGES: Dictionary = {
	DOUX: {
		"tresor_de_depart": 2500,
		"taxe_par_habitant": [3.0, 3.0, 3.0],
		"facteur_des_frais": 1.0,
		"couts_des_etages": [500, 2000, 5000, 12000, 25000, 50000],
		"facteur_des_imprevus": 1.0,
		"graces_du_roi": 0,
	},
	NORMAL: {
		"tresor_de_depart": 2500,
		"taxe_par_habitant": [3.0, 3.0, 3.0],
		"facteur_des_frais": 1.0,
		"couts_des_etages": [500, 2000, 5000, 12000, 25000, 50000],
		"facteur_des_imprevus": 1.0,
		"graces_du_roi": 0,
	},
	EXIGEANT: {
		"tresor_de_depart": 2500,
		"taxe_par_habitant": [3.0, 3.0, 3.0],
		"facteur_des_frais": 1.0,
		"couts_des_etages": [500, 2000, 5000, 12000, 25000, 50000],
		"facteur_des_imprevus": 1.0,
		"graces_du_roi": 0,
	},
}
