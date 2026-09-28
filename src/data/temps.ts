/**
 * Le temps qui passe, recopié de REGLES.md (sections 2 et 6).
 */

/** Un tick de simulation vaut un mois. */
export const MOIS_PAR_AN = 12;

export const AN_DE_DEPART = 1;
export const MOIS_DE_DEPART = 1;

/** Durée réelle d'un mois à la vitesse x1, en millisecondes. */
export const DUREE_DUN_MOIS_MS = 5000;

/** Les vitesses de jeu, et le nombre de mois qu'elles font passer par tour d'horloge. */
export const VITESSES = {
  pause: 0,
  x1: 1,
  x2: 2,
} as const;

export type Vitesse = keyof typeof VITESSES;
