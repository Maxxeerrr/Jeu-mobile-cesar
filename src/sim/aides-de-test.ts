/**
 * Outils **réservés aux tests**.
 *
 * Ce fichier n'a pas de tests à lui, et aucun fichier du jeu n'a le droit de
 * l'importer : `architecture.test.ts` vérifie les deux.
 */

import { creerCarteDepuisDessin } from './carte';
import { type Ville } from './ville';

/** Côté de la carte d'essai : assez grand pour le plus long rayon (théâtre, 6). */
export const COTE_ESSAI = 15;

/** Le centre de la carte d'essai. */
export const CENTRE_ESSAI = 7;

/**
 * Une ville d'essai : carte carrée toute en herbe, et un trésor confortable
 * pour que l'argent ne vienne pas perturber le test.
 */
export function villeDEssai(cote: number = COTE_ESSAI): Ville {
  return {
    carte: creerCarteDepuisDessin(Array.from({ length: cote }, () => '.'.repeat(cote))),
    tresor: 100000,
  };
}
