import { BATIMENT_FERME } from '../data/batiments';
import {
  HABITANTS_NOURRIS_PAR_UNITE,
  IMPOT_PAR_HABITANT,
  PRODUCTION_DUNE_FERME,
} from '../data/economie';
import { MOIS_PAR_AN } from '../data/temps';
import { fairEvoluerLesMaisons, population } from './maisons';
import { capaciteDeStockage, compterBatiments, type Ville } from './ville';

/**
 * Ce qui s'est passé pendant le mois écoulé.
 * Sert aux tests, et servira à l'affichage pour expliquer au joueur.
 */
export interface RapportDuMois {
  readonly population: number;
  readonly bleProduit: number;
  readonly bleStocke: number;
  /** Blé produit mais jeté faute de place dans les greniers. */
  readonly blePerdu: number;
  /** Les marchés ont-ils pu distribuer ce mois-ci ? */
  readonly nourritureDistribuee: boolean;
  readonly bleConsomme: number;
  /** Ce qu'il aurait fallu en plus pour nourrir tout le monde. */
  readonly bleManquant: number;
  readonly impots: number;
}

/** Ce que les fermes produisent en un mois. */
export function productionDuMois(ville: Ville): number {
  return compterBatiments(ville, BATIMENT_FERME) * PRODUCTION_DUNE_FERME;
}

/** Ce que mangent en un mois un nombre donné d'habitants. */
export function consommationPour(habitants: number): number {
  // 1 unité pour 10 habitants : 25 habitants mangent 3 unités, pas 2,5.
  return Math.ceil(habitants / HABITANTS_NOURRIS_PAR_UNITE);
}

/** Ce que la ville mange en un mois, d'après sa population. */
export function consommationDuMois(ville: Ville): number {
  return consommationPour(population(ville));
}

/**
 * Fait passer **un mois** à la ville, dans l'ordre de REGLES.md (section 5) :
 *
 * 1. les fermes récoltent, et le blé entre au grenier (le surplus est perdu) ;
 * 2. les marchés distribuent s'il reste du blé — jugé **maintenant**, juste
 *    après la récolte ;
 * 3. les habitants mangent ;
 * 4. l'impôt rentre ;
 * 5. les habitations évoluent, en sachant si les marchés ont distribué ;
 * 6. la date avance.
 *
 * Conséquence voulue : la ville qui mange ses dernières unités ce mois-ci a
 * quand même été nourrie ce mois-ci. La famine ne frappe que le mois suivant.
 */
export function passerUnMois(ville: Ville): RapportDuMois {
  const habitants = population(ville);

  const bleProduit = productionDuMois(ville);
  const place = Math.max(0, capaciteDeStockage(ville) - ville.ble);
  const bleStocke = Math.min(bleProduit, place);

  ville.ble += bleStocke;

  const nourritureDistribuee = ville.ble > 0;

  // On repart du même nombre d'habitants que l'impôt : le rapport du mois
  // serait incohérent si les deux comptaient la ville à deux moments.
  const voulu = consommationPour(habitants);
  const bleConsomme = Math.min(voulu, ville.ble);

  ville.ble -= bleConsomme;

  const impots = habitants * IMPOT_PAR_HABITANT;

  ville.tresor += impots;

  fairEvoluerLesMaisons(ville, { marchesApprovisionnes: nourritureDistribuee });
  avancerLaDate(ville);

  return {
    population: habitants,
    bleProduit,
    bleStocke,
    blePerdu: bleProduit - bleStocke,
    nourritureDistribuee,
    bleConsomme,
    bleManquant: voulu - bleConsomme,
    impots,
  };
}

/** Avance la date d'un mois, en changeant d'année après le douzième. */
export function avancerLaDate(ville: Ville): void {
  if (ville.date.mois < MOIS_PAR_AN) {
    ville.date.mois += 1;

    return;
  }

  ville.date.mois = 1;
  ville.date.an += 1;
}

/** Le nombre de mois écoulés depuis le début de la partie. */
export function moisEcoules(ville: Ville, depuis: { an: number; mois: number }): number {
  return (ville.date.an - depuis.an) * MOIS_PAR_AN + (ville.date.mois - depuis.mois);
}
