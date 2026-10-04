/**
 * Outils **réservés aux tests**.
 *
 * Ce fichier n'a pas de tests à lui, et aucun fichier du jeu n'a le droit de
 * l'importer : `architecture.test.ts` vérifie les deux.
 */

import { MECONTENTEMENT_DE_DEPART, TAUX_DE_DEPART } from '../data/economie';
import { AN_DE_DEPART, MOIS_DE_DEPART } from '../data/temps';
import { creerCarteDepuisDessin } from './carte';
import { type Ville } from './ville';

/**
 * Côté de la carte d'essai.
 *
 * Assez grand pour que le plus long rayon du jeu (l'arène et le grand temple,
 * 8 cases) tienne entièrement de part et d'autre du centre.
 */
export const COTE_ESSAI = 21;

/** Le centre de la carte d'essai. */
export const CENTRE_ESSAI = 10;

/**
 * Une ville d'essai : carte carrée toute en herbe, un trésor confortable, et
 * un grenier garni — sinon les marchés ne nourrissent personne et la plupart
 * des tests parleraient d'autre chose que de ce qu'ils vérifient.
 *
 * Les tests qui portent sur le blé lui-même règlent `ble` eux-mêmes.
 */
export function villeDEssai(cote: number = COTE_ESSAI): Ville {
  return {
    carte: creerCarteDepuisDessin(Array.from({ length: cote }, () => '.'.repeat(cote))),
    tresor: 100000,
    ble: 1000,
    date: { an: AN_DE_DEPART, mois: MOIS_DE_DEPART },
    tauxDImpot: TAUX_DE_DEPART,
    mecontentement: MECONTENTEMENT_DE_DEPART,
    moisDeFamine: 0,
    moisDeDette: 0,
    mauvaiseRecolte: false,
    historique: [],
  };
}
