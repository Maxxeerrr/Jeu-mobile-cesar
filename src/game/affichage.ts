/**
 * Couleurs et tailles de l'affichage.
 *
 * Ce sont des choix de **présentation**, pas des règles du jeu : ils n'ont
 * donc rien à faire dans `src/data/`. Tout est provisoire, les carrés seront
 * remplacés par des dessins à la session 13.
 */

import { type IdentifiantBatiment } from '../data/batiments';
import { type Terrain } from '../data/carte';
import { type NiveauMaison } from '../data/maisons';

/** Côté d'une case à l'écran, en pixels, au zoom 1. */
export const TAILLE_CASE = 24;

/** Marge laissée autour de la carte quand on la cadre entière. */
export const MARGE = 12;

/**
 * Zoom maximal : à 2,5 une case fait 60 pixels, soit un bon gros bouton
 * sous le doigt pour construire.
 */
export const ZOOM_MAXIMUM = 2.5;

/**
 * Taille visée d'une case au démarrage, en pixels d'écran.
 *
 * En dessous de 40 pixels environ, un doigt ne vise plus une case avec
 * certitude. C'est ce qui fixe le zoom de départ : la carte entière tiendrait
 * à l'écran, mais chaque case ne ferait alors que 10 pixels de côté, et le
 * glissé n'aurait nulle part où aller.
 */
export const TAILLE_CASE_CONFORTABLE = 44;

export const COULEUR_FOND = 0x1b1b1b;

/** Première ligne de la barre du haut : un bouton de 36 pixels et un peu d'air. */
export const HAUTEUR_LIGNE_BOUTONS = 44;

/** Deuxième ligne : mécontentement, dépenses du mois, tribut. */
export const HAUTEUR_LIGNE_FINANCES = 24;

/** Hauteur totale de la barre du haut. */
export const HAUTEUR_BARRE_HAUT = HAUTEUR_LIGNE_BOUTONS + HAUTEUR_LIGNE_FINANCES;

/** Couleur du texte quand la ville est en danger (révolte, dette, tribut proche). */
export const COULEUR_TEXTE_ALERTE = '#ff8a6a';

/** Fond des barres et de la fiche d'info. */
export const COULEUR_FOND_BARRE = 0x26261f;

export const COULEUR_TERRAIN: Record<Terrain, number> = {
  herbe: 0x5a7a3c,
  eau: 0x2f5d8a,
  rocher: 0x6b6b63,
};

/** Un carré par bâtiment. Les habitations ont leur propre couleur, plus bas. */
export const COULEUR_BATIMENT: Record<IdentifiantBatiment, number> = {
  route: 0x9a8d73,
  parcelle: 0x8a6a44,
  ferme: 0xc7b24a,
  grenier: 0xa8762f,
  marche: 0xd08a3e,
  puits: 0x4aa3c7,
  fontaine: 0x2f7fa8,
  thermes: 0x3fc2c2,
  temple: 0xc9c2b0,
  grandTemple: 0xf0e6c8,
  ecole: 0x7a8fd0,
  theatre: 0xa05ba0,
  arene: 0xd04a7a,
  petitAutel: 0xa89f8a,
  bassin: 0x6fc0d9,
  bains: 0x2a9d8f,
  forum: 0x5c6fb8,
  odeon: 0xc27fc2,
  vigiles: 0xb84a3a,
};

/**
 * Une lettre par bâtiment, pour les reconnaître sans dessin.
 * Les habitations affichent leur niveau en chiffre, voir plus bas.
 */
export const LETTRE_BATIMENT: Record<IdentifiantBatiment, string> = {
  route: '',
  parcelle: '',
  ferme: 'F',
  grenier: 'G',
  marche: 'M',
  puits: 'E',
  fontaine: 'e',
  thermes: 'B',
  temple: 'T',
  grandTemple: 't',
  ecole: 'S',
  theatre: 'D',
  arene: 'A',
  petitAutel: 'a',
  bassin: 'b',
  bains: 'N',
  forum: 'U',
  odeon: 'o',
  vigiles: 'V',
};

/** Le niveau d'une habitation, en chiffre : plus lisible que des initiales. */
export const LETTRE_NIVEAU_MAISON: Record<NiveauMaison, string> = {
  parcelle: '·',
  tente: '1',
  maison: '2',
  villa: '3',
  domus: '4',
  palais: '5',
};

/** Une teinte par niveau d'habitation : plus c'est clair, plus c'est riche. */
export const COULEUR_NIVEAU_MAISON: Record<NiveauMaison, number> = {
  parcelle: 0x6b5236,
  tente: 0x8a6a44,
  maison: 0xb08d5c,
  villa: 0xe0c48a,
  domus: 0xf0d9a8,
  palais: 0xfff0cc,
};

export const COULEUR_TEXTE = '#e8e0cf';

/** Contour d'un bâtiment en feu. */
export const COULEUR_FEU = 0xff7a1a;

/** Contour d'une ferme inondée. */
export const COULEUR_INONDATION = 0x5fb8ff;

/** Contour des cases touchées par un imprévu le mois dernier. */
export const COULEUR_IMPREVU = 0xffe14a;
export const COULEUR_TEXTE_DISCRET = '#9c8f74';
