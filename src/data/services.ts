/**
 * Les services qu'un bâtiment apporte aux cases autour de lui,
 * recopiés de REGLES.md (sections 3 et 4).
 *
 * Les rayons, eux, restent dans `batiments.ts` (c'est la même valeur
 * que la colonne « Rayon » du tableau des bâtiments).
 */

import { type IdentifiantBatiment } from './batiments';

/** Les quatre services dont une maison a besoin pour évoluer. */
export const SERVICES = ['eau', 'nourriture', 'religion', 'divertissement'] as const;

export type Service = (typeof SERVICES)[number];

/** Quel bâtiment fournit chaque service. */
export const BATIMENT_DU_SERVICE: Record<Service, IdentifiantBatiment> = {
  eau: 'puits',
  nourriture: 'marche',
  religion: 'temple',
  divertissement: 'theatre',
};

/**
 * Distance à laquelle une route « touche » une parcelle (REGLES.md section 4).
 *
 * 1 case, mesurée **en carré** comme tous les rayons du jeu
 * (REGLES.md section 1) : une route posée en diagonale touche donc la parcelle.
 */
export const DISTANCE_POUR_TOUCHER_UNE_ROUTE = 1;
