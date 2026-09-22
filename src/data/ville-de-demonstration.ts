/**
 * La petite ville affichée au lancement (session 7).
 *
 * Elle sert à regarder le jeu tourner tout seul : les parcelles sont toutes
 * desservies par les quatre services, elles deviennent donc des villas au
 * bout de 6 mois. Elle disparaîtra à la session 9, quand on construira
 * au doigt.
 *
 * Le dessin se lit comme la carte : une ligne = une rangée de cases.
 *   `.` on ne pose rien
 *   `R` route      `P` parcelle d'habitation   `E` puits
 *   `F` ferme      `G` grenier                 `M` marché
 *   `T` temple     `S` théâtre (spectacle)
 */

import { type IdentifiantBatiment } from './batiments';

/** Le coin haut-gauche du dessin sur la carte 32 × 32. */
export const ORIGINE_DEMONSTRATION = { x: 17, y: 13 };

export const SYMBOLE_BATIMENT: Record<string, IdentifiantBatiment> = {
  R: 'route',
  P: 'parcelle',
  E: 'puits',
  F: 'ferme',
  G: 'grenier',
  M: 'marche',
  T: 'temple',
  S: 'theatre',
};

export const DESSIN_VILLE_DE_DEMONSTRATION = [
  'PPPPPPP...',
  'RRRERRR...',
  'PPPPPPP...',
  '.........F',
  '...M.....F',
  '.T....S..G',
] as const;
