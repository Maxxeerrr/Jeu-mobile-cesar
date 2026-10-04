/**
 * Valeurs de la carte, recopiées de REGLES.md (section 1).
 */

/** Les trois terrains de la V1. */
export const TERRAINS = ['herbe', 'eau', 'rocher'] as const;

export type Terrain = (typeof TERRAINS)[number];

/** La rivière : elle protège du feu et nourrit les fermes au bord (section 11). */
export const TERRAIN_EAU: Terrain = 'eau';

/** Taille de la carte : 32 × 32 cases. */
export const LARGEUR_CARTE = 32;
export const HAUTEUR_CARTE = 32;

/** Seule l'herbe est constructible (REGLES.md, section 1). */
export const TERRAIN_CONSTRUCTIBLE: Record<Terrain, boolean> = {
  herbe: true,
  eau: false,
  rocher: false,
};

/** Le symbole utilisé pour dessiner chaque terrain dans la carte ci-dessous. */
export const SYMBOLE_TERRAIN: Record<string, Terrain> = {
  '.': 'herbe',
  '~': 'eau',
  '#': 'rocher',
};

/**
 * La carte de départ, **fixe** : c'est toujours la même partie qui commence.
 *
 * Elle est écrite comme un dessin pour rester lisible et modifiable à la main :
 *   `.` herbe   `~` eau (rivière)   `#` rocher
 *
 * Une ligne = une rangée de cases (y = 0 en haut).
 */
export const DESSIN_CARTE_DE_DEPART = [
  '......~~~.......................',
  '.......~~~......................',
  '........~~~.....................',
  '........~~~.....................',
  '.........~~~...........##.......',
  '.........~~~............#.......',
  '.........~~~....................',
  '.........~~~....................',
  '........~~~.....................',
  '.......~~~......................',
  '......~~~.......................',
  '......~~~........##.............',
  '.....~~~........................',
  '....~~~.........................',
  '...~~~.....................##...',
  '...~~~.....................##...',
  '...~~~..........................',
  '...~~~..........................',
  '....~~~.........................',
  '....~~~.........................',
  '.....~~~........................',
  '......~~~.....##................',
  '.......~~~.....#................',
  '........~~~.....................',
  '........~~~.....................',
  '.........~~~.............##.....',
  '.........~~~..............#.....',
  '.........~~~....................',
  '.........~~~....................',
  '........~~~.........#...........',
  '.......~~~......................',
  '......~~~.......................',
] as const;
