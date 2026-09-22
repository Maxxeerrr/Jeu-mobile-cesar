import {
  BATIMENTS,
  type IdentifiantBatiment,
  PART_REMBOURSEE_A_LA_DEMOLITION,
  TRESOR_DE_DEPART,
} from '../data/batiments';
import { TERRAIN_CONSTRUCTIBLE } from '../data/carte';
import { BLE_DE_DEPART } from '../data/economie';
import { ANNEE_DE_DEPART, MOIS_DE_DEPART } from '../data/temps';
import {
  type Carte,
  creerCarteDeDepart,
  estDansLaCarte,
  etatMaisonNeuve,
  lireCase,
} from './carte';
import { capaciteDeStockage } from './temps';

/** La date du jeu : un mois de 1 à 12, dans une année. */
export interface DateDuJeu {
  annee: number;
  mois: number;
}

/**
 * L'état de la ville : sa carte, son argent, son blé et sa date.
 * Les habitants ne sont pas rangés ici : ils se comptent à partir des
 * maisons de la carte (voir `populationTotale` dans maisons.ts).
 */
export interface Ville {
  readonly carte: Carte;
  tresor: number;
  /** Blé en réserve dans les greniers de la ville. */
  ble: number;
  date: DateDuJeu;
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

/**
 * Crée une ville neuve sur la carte donnée.
 * Pratique pour les tests et, plus tard, pour la ville de démonstration.
 */
export function creerVilleSurCarte(carte: Carte): Ville {
  return {
    carte,
    tresor: TRESOR_DE_DEPART,
    ble: BLE_DE_DEPART,
    date: { annee: ANNEE_DE_DEPART, mois: MOIS_DE_DEPART },
  };
}

/** Crée une ville neuve : la carte de départ et les valeurs de départ. */
export function creerVille(): Ville {
  return creerVilleSurCarte(creerCarteDeDepart());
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
  // Une parcelle d'habitation démarre vide : elle deviendra une tente
  // dès qu'elle touchera une route (voir src/sim/maisons.ts).
  caseVisee.maison = batiment === 'parcelle' ? etatMaisonNeuve() : null;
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

  // Le blé disparaît avec son grenier : la ville ne garde que ce que ses
  // greniers restants peuvent contenir (REGLES.md section 5).
  ville.ble = Math.min(ville.ble, capaciteDeStockage(ville.carte));

  ville.tresor += Math.floor(coutDe(batiment) * PART_REMBOURSEE_A_LA_DEMOLITION);

  return { ok: true };
}
