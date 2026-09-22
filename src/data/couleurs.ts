/**
 * Couleurs et lettres de l'affichage provisoire (session 7).
 *
 * Ce ne sont pas des règles du jeu, mais des valeurs d'affichage : elles
 * vivent ici pour qu'aucune couleur ne soit écrite « en dur » dans les scènes.
 * Tout ça disparaîtra à la session 13, quand les sprites PixelLab arriveront.
 */

import { type IdentifiantBatiment } from './batiments';
import { type Terrain } from './carte';
import { type NiveauMaison } from './maisons';

/** Une couleur par terrain. */
export const COULEUR_TERRAIN: Record<Terrain, number> = {
  herbe: 0x4a6b3a,
  eau: 0x2f5d7c,
  rocher: 0x6b6b63,
};

/**
 * Une couleur par bâtiment.
 * Les parcelles d'habitation, elles, prennent la couleur de leur niveau.
 */
export const COULEUR_BATIMENT: Record<IdentifiantBatiment, number> = {
  route: 0x8c7f68,
  parcelle: 0x6f6a4f,
  puits: 0x3f8fa6,
  ferme: 0xc2a33a,
  grenier: 0xa8763e,
  marche: 0xc06a3a,
  temple: 0xd9d2c0,
  theatre: 0x9b6bb0,
};

/** Plus une maison monte, plus sa couleur est claire. */
export const COULEUR_NIVEAU_MAISON: Record<NiveauMaison, number> = {
  vide: 0x6f6a4f,
  tente: 0xa8894f,
  maison: 0xc9a35a,
  villa: 0xf0daa0,
};

/** La lettre dessinée sur chaque bâtiment. */
export const LETTRE_BATIMENT: Record<IdentifiantBatiment, string> = {
  route: 'R',
  parcelle: 'P',
  puits: 'E',
  ferme: 'F',
  grenier: 'G',
  marche: 'M',
  temple: 'T',
  theatre: 'S',
};

/** La lettre dessinée sur une parcelle, selon son niveau. */
export const LETTRE_NIVEAU_MAISON: Record<NiveauMaison, string> = {
  vide: '·',
  tente: 't',
  maison: 'm',
  villa: 'V',
};

/** L'aperçu qui suit le doigt avant de construire : vert si c'est possible. */
export const COULEUR_APERCU_POSSIBLE = 0x5ad46a;
export const COULEUR_APERCU_REFUSE = 0xe05a45;

/** Les boutons provisoires (la vraie interface, c'est la session 10). */
export const COULEUR_FOND_BOUTON = '#3a3a34';
export const COULEUR_FOND_BOUTON_CHOISI = '#7a6a2a';
export const COULEUR_TEXTE_BOUTON = '#f0e8d5';

/** Couleurs de l'écran : le fond autour de la carte et les textes. */
export const COULEUR_FOND = 0x1b1b1b;
export const COULEUR_TEXTE = '#f0e8d5';
export const COULEUR_FOND_TEXTE = '#1b1b1b';
export const COULEUR_LETTRE = '#1b1b1b';
