/**
 * La ville de test affichée au lancement (session 7), en attendant qu'on
 * puisse construire au doigt (session 9).
 *
 * Ce n'est pas une règle du jeu : c'est juste un exemple de ville, bâti avec
 * les vraies règles (vrai coût, vraie carte). Il est placé à la main pour
 * qu'on voie plusieurs niveaux de maison :
 *   - à gauche, tous les services → les maisons montent jusqu'à la villa ;
 *   - au milieu, eau + nourriture seulement → elles s'arrêtent à « maison » ;
 *   - à droite, rien que la route → elles restent des tentes.
 */

import { type IdentifiantBatiment } from './batiments';

/** Le symbole utilisé pour chaque bâtiment dans le dessin ci-dessous. */
export const SYMBOLE_BATIMENT: Record<string, IdentifiantBatiment | null> = {
  '.': null,
  R: 'route',
  P: 'parcelle',
  U: 'puits',
  F: 'ferme',
  G: 'grenier',
  M: 'marche',
  T: 'temple',
  H: 'theatre',
};

/** La case de la carte où se trouve le coin haut-gauche du dessin. */
export const ORIGINE_VILLE_DE_TEST = { x: 13, y: 6 } as const;

/**
 * Le plan de la ville de test, une ligne par rangée de cases :
 *   `R` route   `P` parcelle   `U` puits    `F` ferme   `G` grenier
 *   `M` marché  `T` temple     `H` théâtre  `.` rien
 */
export const DESSIN_VILLE_DE_TEST = [
  'THUMG..........',
  '.PPPPPP.PPPPPPP',
  'RRRRRRRRRRRRRRR',
  '.PPPPPP.PPPPPPP',
  'FFF.....U......',
] as const;
