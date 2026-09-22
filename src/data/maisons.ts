/**
 * Les niveaux de maison, recopiés de REGLES.md (section 4).
 *
 * Les conditions se cumulent : chaque niveau liste **tout** ce qu'il lui faut,
 * y compris ce qu'exigeaient déjà les niveaux précédents.
 */

import { type Service } from './services';

/** Du plus bas au plus haut : l'ordre de cette liste fait la hiérarchie. */
export const NIVEAUX_MAISON = ['vide', 'tente', 'maison', 'villa'] as const;

export type NiveauMaison = (typeof NIVEAUX_MAISON)[number];

export interface DefinitionNiveau {
  /** Nom affiché au joueur. */
  readonly nom: string;
  /** Habitants de ce niveau (en V1 la maison est toujours pleine). */
  readonly habitants: number;
  /** Faut-il toucher une route pour tenir ce niveau ? */
  readonly routeObligatoire: boolean;
  /** Services nécessaires pour tenir ce niveau. */
  readonly services: readonly Service[];
}

export const MAISONS: Record<NiveauMaison, DefinitionNiveau> = {
  vide: {
    nom: 'Parcelle vide',
    habitants: 0,
    routeObligatoire: false,
    services: [],
  },
  tente: {
    nom: 'Tente',
    habitants: 5,
    routeObligatoire: true,
    services: [],
  },
  maison: {
    nom: 'Maison',
    habitants: 12,
    routeObligatoire: true,
    services: ['eau', 'nourriture'],
  },
  villa: {
    nom: 'Villa',
    habitants: 25,
    routeObligatoire: true,
    services: ['eau', 'nourriture', 'religion', 'divertissement'],
  },
};

/** Mois de suite avec les conditions remplies avant de monter d'un niveau. */
export const MOIS_AVANT_DE_MONTER = 2;

/**
 * Mois de suite avec une condition manquante avant de descendre.
 * `0` = la descente est immédiate (REGLES.md section 4).
 */
export const MOIS_AVANT_DE_DESCENDRE = 0;
