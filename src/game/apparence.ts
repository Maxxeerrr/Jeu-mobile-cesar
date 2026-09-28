/**
 * L'apparence provisoire du jeu : des carrés de couleur et des lettres
 * (session 7). Tout sera remplacé par de vrais dessins en session 13.
 *
 * Ce ne sont pas des règles du jeu : seulement des choix d'affichage.
 */

import { type IdentifiantBatiment } from '../data/batiments';
import { type Terrain } from '../data/carte';
import { type NiveauMaison } from '../data/maisons';

/** La couleur de fond de chaque terrain. */
export const COULEUR_TERRAIN: Record<Terrain, number> = {
  herbe: 0x6f9a4a,
  eau: 0x3f7fbf,
  rocher: 0x7d7a74,
};

/** Le carré de couleur et la lettre de chaque bâtiment. */
export const APPARENCE_BATIMENT: Record<
  IdentifiantBatiment,
  { readonly couleur: number; readonly lettre: string }
> = {
  route: { couleur: 0x5e554a, lettre: '' },
  parcelle: { couleur: 0xe8dcc0, lettre: 'P' },
  puits: { couleur: 0x2f9fd8, lettre: 'U' },
  ferme: { couleur: 0xd9b43a, lettre: 'F' },
  grenier: { couleur: 0x9a6b3a, lettre: 'G' },
  marche: { couleur: 0xe07b39, lettre: 'M' },
  temple: { couleur: 0xf2f2f2, lettre: 'T' },
  theatre: { couleur: 0xb04a9a, lettre: 'H' },
};

/**
 * Une teinte par niveau de maison, du plus pâle au plus riche,
 * et la lettre qui va avec.
 */
export const APPARENCE_MAISON: Record<
  NiveauMaison,
  { readonly couleur: number; readonly lettre: string }
> = {
  vide: { couleur: 0xe8dcc0, lettre: '·' },
  tente: { couleur: 0xd8b98a, lettre: 't' },
  maison: { couleur: 0xc0703a, lettre: 'm' },
  villa: { couleur: 0x8e2f2f, lettre: 'V' },
};

/** Couleur du quadrillage entre les cases. */
export const COULEUR_QUADRILLAGE = 0x000000;

/** Couleur des lettres posées sur les bâtiments. */
export const COULEUR_LETTRE = '#1b1b1b';

/** Couleur des lettres sur les teintes foncées (maison, villa). */
export const COULEUR_LETTRE_CLAIRE = '#f4ecd8';
