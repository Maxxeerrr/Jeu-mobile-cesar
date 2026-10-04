/**
 * Économie mensuelle, recopiée de REGLES.md (section 5).
 */

/** Ce que produit une ferme chaque mois, en unités de blé. */
export const PRODUCTION_DUNE_FERME = 15;

/** Ce que peut stocker **un** grenier. Sans grenier, le blé produit est perdu. */
export const CAPACITE_DUN_GRENIER = 400;

/** Une unité de blé nourrit ce nombre d'habitants pendant un mois. */
export const HABITANTS_NOURRIS_PAR_UNITE = 10;

/*
 * ─── Dépenses, famine et révolte — REGLES.md, section 10 ───
 * (l'entretien de chaque bâtiment est rangé avec lui, dans batiments.ts)
 */

/** Les taux d'impôt que le joueur peut choisir (section 10.4). */
export const TAUX_D_IMPOT = ['bas', 'normal', 'haut'] as const;

export type TauxDImpot = (typeof TAUX_D_IMPOT)[number];

export const TAUX_DE_DEPART: TauxDImpot = 'normal';

/** Ce que rapporte un habitant chaque mois, en deniers, selon le taux. */
export const IMPOT_PAR_HABITANT: Record<TauxDImpot, number> = {
  bas: 0.5,
  normal: 1,
  haut: 2,
};

/** Ce que le taux ajoute au mécontentement chaque mois. */
export const MECONTENTEMENT_DU_TAUX: Record<TauxDImpot, number> = {
  bas: -5,
  normal: 0,
  haut: 5,
};

export const NOM_DU_TAUX: Record<TauxDImpot, string> = {
  bas: 'Bas',
  normal: 'Normal',
  haut: 'Haut',
};

/** Tribut à Rome (section 10.3) : au mois 12, à partir de l'an 2. */
export const MOIS_DU_TRIBUT = 12;
export const PREMIER_AN_DU_TRIBUT = 2;
export const TRIBUT_PAR_HABITANT = 3;
/** L'avertissement s'affiche ce nombre de mois avant l'échéance. */
export const MOIS_D_AVERTISSEMENT_DU_TRIBUT = 3;
/** Mécontentement ajouté, une fois, si le trésor ne suffit pas à payer. */
export const MECONTENTEMENT_TRIBUT_IMPAYE = 20;

/** Défaite après ce nombre de mois d'affilée avec un trésor négatif (10.2). */
export const MOIS_DE_DETTE_AVANT_DEFAITE = 6;

/** Famine (section 10.5). */
export const MOIS_DE_FAMINE_TOLERES = 3;
/** Part des habitations abandonnées par mois de famine, au-delà des mois tolérés. */
export const PART_DES_HABITATIONS_ABANDONNEES = 0.1;
export const HABITATIONS_ABANDONNEES_AU_MINIMUM = 1;

/** Mécontentement (section 10.6). */
export const MECONTENTEMENT_MINIMUM = 0;
export const MECONTENTEMENT_MAXIMUM = 100;
export const MECONTENTEMENT_DE_DEPART = 0;
export const MECONTENTEMENT_FAMINE = 10;
export const MECONTENTEMENT_TRESOR_NEGATIF = 5;
export const MECONTENTEMENT_PAR_HABITATION_SANS_EAU = 1;
export const MECONTENTEMENT_SANS_EAU_AU_PLUS = 10;
/** Quand aucune cause n'a fait monter la jauge ce mois-ci, la ville se calme. */
export const MECONTENTEMENT_CALME = -3;

/** Révolte (section 10.7). */
export const SEUIL_DE_REFUS_DE_L_IMPOT = 80;
export const SEUIL_D_EMEUTE = 100;
export const MECONTENTEMENT_APRES_EMEUTE = 60;
export const BATIMENTS_DETRUITS_PAR_EMEUTE = 2;
