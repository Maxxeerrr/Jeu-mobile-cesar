import { BATIMENTS } from '../data/batiments';
import {
  IMPOT_PAR_HABITANT,
  MOIS_D_AVERTISSEMENT_DU_TRIBUT,
  MOIS_DU_TRIBUT,
  PREMIER_AN_DU_TRIBUT,
  type TauxDImpot,
  TRIBUT_PAR_HABITANT,
} from '../data/economie';
import { MOIS_PAR_AN } from '../data/temps';
import { population } from './maisons';
import { type Date, type Ville } from './ville';

/**
 * Ce que rapportent et coûtent les finances de la ville (REGLES.md, section 10).
 */

/** L'impôt du mois pour un nombre d'habitants, au taux choisi. */
export function impotPour(habitants: number, taux: TauxDImpot): number {
  // Au taux bas (0,5 denier), on arrondit vers le bas pour la ville entière.
  return Math.floor(habitants * IMPOT_PAR_HABITANT[taux]);
}

/** Ce que coûte l'entretien de tous les bâtiments de la ville, ce mois-ci. */
export function entretienDuMois(ville: Ville): number {
  return ville.carte.cases.reduce(
    (total, c) => total + (c.batiment === null ? 0 : BATIMENTS[c.batiment].entretien),
    0,
  );
}

/** Le joueur change le taux d'impôt : il prend effet dès le mois en cours. */
export function changerLeTauxDImpot(ville: Ville, taux: TauxDImpot): void {
  ville.tauxDImpot = taux;
}

/** Le tribut tombe-t-il pendant ce mois-ci ? */
export function estLeMoisDuTribut(date: Date): boolean {
  return date.mois === MOIS_DU_TRIBUT && date.an >= PREMIER_AN_DU_TRIBUT;
}

/** Le tribut que Rome prendrait si l'échéance tombait maintenant. */
export function tributPrevu(ville: Ville): number {
  return population(ville) * TRIBUT_PAR_HABITANT;
}

/**
 * Le nombre de mois à passer avant que le tribut soit prélevé.
 * 0 : il tombe à la fin du mois en cours.
 */
export function moisAvantLeTribut(date: Date): number {
  const anDeLEcheance = Math.max(date.an, PREMIER_AN_DU_TRIBUT);

  return (anDeLEcheance - date.an) * MOIS_PAR_AN + (MOIS_DU_TRIBUT - date.mois);
}

/** Faut-il prévenir le joueur que le tribut approche ? */
export function tributEnApproche(date: Date): boolean {
  return moisAvantLeTribut(date) <= MOIS_D_AVERTISSEMENT_DU_TRIBUT;
}
