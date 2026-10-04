import { BATIMENT_FERME } from '../data/batiments';
import {
  HABITANTS_NOURRIS_PAR_UNITE,
  MOIS_DE_DETTE_AVANT_DEFAITE,
  PRODUCTION_DUNE_FERME,
} from '../data/economie';
import { MOIS_PAR_AN } from '../data/temps';
import { entretienDuMois, estLeMoisDuTribut, impotPour, tributPrevu } from './depenses';
import { fairEvoluerLesMaisons, population } from './maisons';
import {
  type BatimentDetruit,
  compterLaFamine,
  declencherLEmeute,
  mettreAJourLeMecontentement,
  refusDeLImpot,
} from './mecontentement';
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
  /** Le mécontentement a fait refuser l'impôt ce mois-ci. */
  readonly impotRefuse: boolean;
  readonly entretien: number;
  /** Le tribut prélevé ce mois-ci (0 hors échéance). */
  readonly tribut: number;
  /** Le trésor ne suffisait pas à payer le tribut. */
  readonly tributImpaye: boolean;
  /** La ville n'a pas pu manger à sa faim ce mois-ci. */
  readonly famine: boolean;
  readonly habitationsAbandonnees: number;
  /** La jauge, une fois le mois passé. */
  readonly mecontentement: number;
  /** Ce que l'émeute a détruit (vide s'il n'y en a pas eu). */
  readonly emeute: readonly BatimentDetruit[];
  /** Mois d'affilée terminés avec un trésor négatif. */
  readonly moisDeDette: number;
  /** La ville a perdu : trop longtemps endettée. */
  readonly defaite: boolean;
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
 * Fait passer **un mois** à la ville, dans l'ordre de REGLES.md (sections 5 et 10) :
 *
 * 1. les fermes récoltent, et le blé entre au grenier (le surplus est perdu) ;
 * 2. les marchés distribuent s'il reste du blé — jugé **maintenant**, juste
 *    après la récolte ;
 * 3. les habitants mangent ; s'il en manque, c'est un mois de famine, et une
 *    famine trop longue fait abandonner des habitations ;
 * 4. l'impôt rentre, au taux choisi — sauf si le mécontentement était déjà
 *    au seuil de refus en début de mois ;
 * 5. l'entretien des bâtiments se paie, puis le tribut s'il tombe ce mois-ci
 *    (le trésor peut passer sous zéro) ;
 * 6. le mécontentement bouge ; à 100, c'est l'émeute ;
 * 7. les habitations évoluent, en sachant si les marchés ont distribué ;
 * 8. la date avance, et on compte les mois de dette.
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

  const bleManquant = voulu - bleConsomme;
  const famine = bleManquant > 0;
  const habitationsAbandonnees = compterLaFamine(ville, famine);

  const impotRefuse = refusDeLImpot(ville);
  const impots = impotRefuse ? 0 : impotPour(habitants, ville.tauxDImpot);

  ville.tresor += impots;

  const entretien = entretienDuMois(ville);

  ville.tresor -= entretien;

  // Le tribut compte les habitants au moment de l'échéance, donc après les
  // abandons de la famine.
  const tribut = estLeMoisDuTribut(ville.date) ? tributPrevu(ville) : 0;
  const tributImpaye = tribut > 0 && ville.tresor < tribut;

  ville.tresor -= tribut;

  mettreAJourLeMecontentement(ville, { famine, tributImpaye });

  const emeute = declencherLEmeute(ville);

  fairEvoluerLesMaisons(ville, { marchesApprovisionnes: nourritureDistribuee });
  avancerLaDate(ville);

  ville.moisDeDette = ville.tresor < 0 ? ville.moisDeDette + 1 : 0;

  return {
    population: habitants,
    bleProduit,
    bleStocke,
    blePerdu: bleProduit - bleStocke,
    nourritureDistribuee,
    bleConsomme,
    bleManquant,
    impots,
    impotRefuse,
    entretien,
    tribut,
    tributImpaye,
    famine,
    habitationsAbandonnees,
    mecontentement: ville.mecontentement,
    emeute,
    moisDeDette: ville.moisDeDette,
    defaite: estVaincueParLaDette(ville),
  };
}

/** Trop de mois d'affilée avec un trésor négatif : la partie est perdue. */
export function estVaincueParLaDette(ville: Ville): boolean {
  return ville.moisDeDette >= MOIS_DE_DETTE_AVANT_DEFAITE;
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
