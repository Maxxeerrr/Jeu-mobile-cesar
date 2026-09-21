import {
  BATIMENTS,
  type IdentifiantBatiment,
  PART_REMBOURSEE_A_LA_DEMOLITION,
  TRESOR_DE_DEPART,
} from '../data/batiments';
import { TERRAIN_CONSTRUCTIBLE } from '../data/carte';
import { AN_DE_DEPART, MOIS_DE_DEPART } from '../data/temps';
import { BATIMENT_HABITATION } from '../data/maisons';
import { type Carte, creerCarteDeDepart, estDansLaCarte, lireCase } from './carte';

/** La date du jeu : un an, un mois. */
export interface Date {
  an: number;
  mois: number;
}

/**
 * L'état complet de la ville.
 *
 * La population n'est pas rangée ici : elle se déduit des habitations,
 * donc elle ne peut pas être fausse. Voir `population()` dans maisons.ts.
 */
export interface Ville {
  readonly carte: Carte;
  tresor: number;
  /** Le blé stocké dans les greniers de la ville. */
  ble: number;
  date: Date;
}

/** Pourquoi une action a été refusée. */
export type RaisonDeRefus =
  | 'hors-carte'
  | 'terrain-interdit'
  | 'case-occupee'
  | 'fonds-insuffisants'
  | 'case-vide';

/**
 * Le résultat d'une construction ou d'une démolition.
 * Soit ça a marché, soit on sait pourquoi ça a été refusé.
 */
export type Resultat =
  | { readonly ok: true }
  | { readonly ok: false; readonly raison: RaisonDeRefus; readonly message: string };

const MESSAGES: Record<RaisonDeRefus, string> = {
  'hors-carte': 'Cette case est en dehors de la carte.',
  'terrain-interdit': 'On ne peut construire que sur l’herbe.',
  'case-occupee': 'Il y a déjà un bâtiment sur cette case.',
  'fonds-insuffisants': 'Pas assez de deniers.',
  'case-vide': 'Il n’y a rien à démolir sur cette case.',
};

function refus(raison: RaisonDeRefus): Resultat {
  return { ok: false, raison, message: MESSAGES[raison] };
}

/** Crée une ville neuve : la carte de départ, le trésor de départ, an 1 mois 1. */
export function creerVille(): Ville {
  return {
    carte: creerCarteDeDepart(),
    tresor: TRESOR_DE_DEPART,
    ble: 0,
    date: { an: AN_DE_DEPART, mois: MOIS_DE_DEPART },
  };
}

/** Le coût d'un bâtiment, en deniers. */
export function coutDe(batiment: IdentifiantBatiment): number {
  return BATIMENTS[batiment].cout;
}

/**
 * Dit si on pourrait construire ici, sans rien changer.
 * Utile pour l'aperçu vert / rouge de la session 9.
 */
export function peutConstruire(
  ville: Ville,
  batiment: IdentifiantBatiment,
  x: number,
  y: number,
): Resultat {
  if (!estDansLaCarte(ville.carte, x, y)) {
    return refus('hors-carte');
  }

  const caseVisee = lireCase(ville.carte, x, y);

  if (!TERRAIN_CONSTRUCTIBLE[caseVisee.terrain]) {
    return refus('terrain-interdit');
  }

  if (caseVisee.batiment !== null) {
    return refus('case-occupee');
  }

  if (ville.tresor < coutDe(batiment)) {
    return refus('fonds-insuffisants');
  }

  return { ok: true };
}

/**
 * Construit un bâtiment et débite le trésor.
 * En cas de refus, **rien n'est modifié** : ni la carte, ni l'argent.
 */
export function construire(
  ville: Ville,
  batiment: IdentifiantBatiment,
  x: number,
  y: number,
): Resultat {
  const verdict = peutConstruire(ville, batiment, x, y);

  if (!verdict.ok) {
    return verdict;
  }

  const caseVisee = lireCase(ville.carte, x, y);

  caseVisee.batiment = batiment;
  // Une parcelle d'habitation démarre nue : elle deviendra une tente
  // dès qu'elle touchera une route.
  caseVisee.maison =
    batiment === BATIMENT_HABITATION ? { niveau: 'parcelle', moisDePatience: 0 } : null;
  ville.tresor -= coutDe(batiment);

  return { ok: true };
}

/** Dit si on pourrait démolir ici, sans rien changer. */
export function peutDemolir(ville: Ville, x: number, y: number): Resultat {
  if (!estDansLaCarte(ville.carte, x, y)) {
    return refus('hors-carte');
  }

  if (lireCase(ville.carte, x, y).batiment === null) {
    return refus('case-vide');
  }

  return { ok: true };
}

/**
 * Démolit le bâtiment posé sur la case.
 * Le remboursement est de 0 % en V1 : on ne récupère rien.
 */
export function demolir(ville: Ville, x: number, y: number): Resultat {
  const verdict = peutDemolir(ville, x, y);

  if (!verdict.ok) {
    return verdict;
  }

  const caseVisee = lireCase(ville.carte, x, y);
  const batiment = caseVisee.batiment!;

  caseVisee.batiment = null;
  caseVisee.maison = null;
  ville.tresor += Math.floor(coutDe(batiment) * PART_REMBOURSEE_A_LA_DEMOLITION);

  return { ok: true };
}
