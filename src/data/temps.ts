/**
 * Valeurs du temps, recopiées de REGLES.md (sections 2 et 6).
 */

/** Un tick = un mois. */
export const MOIS_PAR_AN = 12;

/** Date de départ : an 1, mois 1. */
export const ANNEE_DE_DEPART = 1;
export const MOIS_DE_DEPART = 1;

/**
 * Durée d'un mois en vitesse x1, en secondes.
 * Servira à l'affichage à partir de la session 7 ; la simulation, elle,
 * ne connaît que les mois.
 */
export const DUREE_DU_MOIS_EN_SECONDES = 5;

/** Les vitesses de jeu : pause, x1, x2. */
export const VITESSES = [0, 1, 2] as const;

export type Vitesse = (typeof VITESSES)[number];
