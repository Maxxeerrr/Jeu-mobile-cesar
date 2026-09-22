import {
  CAPACITE_PAR_GRENIER,
  HABITANTS_PAR_UNITE_DE_BLE,
  IMPOT_PAR_HABITANT,
  PRODUCTION_PAR_FERME,
} from '../data/economie';
import { MOIS_PAR_AN } from '../data/temps';
import { type Carte, compterBatiments } from './carte';
import { fairEvoluerLesMaisons, populationTotale } from './maisons';
import { type DateDuJeu, type Ville } from './ville';

/**
 * Ce qui s'est passé pendant le mois écoulé.
 * La simulation n'affiche rien : elle raconte, et l'affichage lira ce récit.
 */
export interface RapportDuMois {
  /** Le mois qui vient de s'écouler. */
  readonly date: DateDuJeu;
  /** Habitants au début du mois : ils paient l'impôt et mangent. */
  readonly population: number;
  /** Blé récolté par les fermes. */
  readonly recolte: number;
  /** Blé perdu faute de place dans les greniers. */
  readonly blePerdu: number;
  /** Les marchés ont-ils pu distribuer de la nourriture ? */
  readonly nourritureDistribuee: boolean;
  /** Blé qu'il fallait manger. */
  readonly consommation: number;
  /** Blé qui a manqué à table. */
  readonly bleManquant: number;
  /** Deniers rentrés grâce à l'impôt. */
  readonly impots: number;
}

/** La capacité de stockage de la ville : 400 unités par grenier. */
export function capaciteDeStockage(carte: Carte): number {
  return compterBatiments(carte, 'grenier') * CAPACITE_PAR_GRENIER;
}

/** Le blé récolté en un mois par toutes les fermes. */
export function recolteDuMois(carte: Carte): number {
  return compterBatiments(carte, 'ferme') * PRODUCTION_PAR_FERME;
}

/** Le blé qu'il faut pour nourrir la ville pendant un mois. */
export function consommationDuMois(population: number): number {
  return Math.ceil(population / HABITANTS_PAR_UNITE_DE_BLE);
}

/** Les deniers que l'impôt rapporte en un mois. */
export function impotsDuMois(population: number): number {
  return population * IMPOT_PAR_HABITANT;
}

/** La date du mois suivant : après le mois 12 vient l'an d'après. */
export function moisSuivant(date: DateDuJeu): DateDuJeu {
  if (date.mois >= MOIS_PAR_AN) {
    return { annee: date.annee + 1, mois: 1 };
  }

  return { annee: date.annee, mois: date.mois + 1 };
}

/**
 * Fait passer un mois à la ville, dans l'ordre de REGLES.md (section 5) :
 * récolte, stockage, distribution des marchés, consommation, impôts,
 * évolution des maisons, puis changement de date.
 */
export function passerUnMois(ville: Ville): RapportDuMois {
  const date = ville.date;
  const population = populationTotale(ville.carte);

  // 1 et 2. les fermes récoltent, les greniers gardent ce qu'ils peuvent.
  const recolte = recolteDuMois(ville.carte);
  const stockVoulu = ville.ble + recolte;
  const stockGarde = Math.min(stockVoulu, capaciteDeStockage(ville.carte));
  const blePerdu = stockVoulu - stockGarde;

  ville.ble = stockGarde;

  // 3. les marchés distribuent, à condition qu'il reste du blé.
  const nourritureDistribuee = ville.ble > 0;

  // 4. la ville mange ce qu'elle peut.
  const consommation = consommationDuMois(population);
  const bleMange = Math.min(consommation, ville.ble);

  ville.ble -= bleMange;

  // 5. l'impôt rentre.
  const impots = impotsDuMois(population);

  ville.tresor += impots;

  // 6. les maisons évoluent, en sachant si elles ont mangé.
  fairEvoluerLesMaisons(ville.carte, { nourritureDisponible: nourritureDistribuee });

  // 7. on tourne la page du calendrier.
  ville.date = moisSuivant(date);

  return {
    date,
    population,
    recolte,
    blePerdu,
    nourritureDistribuee,
    consommation,
    bleManquant: consommation - bleMange,
    impots,
  };
}

/** Fait passer plusieurs mois d'affilée, et renvoie un rapport par mois. */
export function passerDesMois(ville: Ville, nombre: number): RapportDuMois[] {
  const rapports: RapportDuMois[] = [];

  for (let mois = 0; mois < nombre; mois += 1) {
    rapports.push(passerUnMois(ville));
  }

  return rapports;
}
