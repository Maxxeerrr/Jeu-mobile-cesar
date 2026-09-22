/**
 * Petits outils utilisés **uniquement** par les fichiers `*.test.ts`.
 * Rien ici ne fait partie du jeu.
 */

import { type IdentifiantBatiment } from '../data/batiments';
import { type Carte, creerCarteDepuisDessin, etatMaisonNeuve, lireCase } from './carte';

/** Une carte carrée entièrement en herbe, pratique pour des tests courts. */
export function carteDHerbe(taille: number): Carte {
  const ligne = '.'.repeat(taille);

  return creerCarteDepuisDessin(Array.from({ length: taille }, () => ligne));
}

/**
 * Pose un bâtiment sans passer par le trésor : les tests de géométrie et
 * d'évolution n'ont pas besoin d'argent.
 */
export function poser(
  carte: Carte,
  batiment: IdentifiantBatiment,
  x: number,
  y: number,
): void {
  const caseVisee = lireCase(carte, x, y);

  caseVisee.batiment = batiment;
  caseVisee.maison = batiment === 'parcelle' ? etatMaisonNeuve() : null;
}

/** Enlève ce qui est posé sur la case. */
export function enlever(carte: Carte, x: number, y: number): void {
  const caseVisee = lireCase(carte, x, y);

  caseVisee.batiment = null;
  caseVisee.maison = null;
}
