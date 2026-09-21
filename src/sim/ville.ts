import {
  BATIMENTS,
  type IdentifiantBatiment,
  PART_REMBOURSEE_A_LA_DEMOLITION,
  TRESOR_DE_DEPART,
} from '../data/batiments';
import { TERRAIN_CONSTRUCTIBLE } from '../data/carte';
import { AN_DE_DEPART, MOIS_DE_DEPART } from '../data/temps';
import { BATIMENT_HABITATION, NIVEAU_LE_PLUS_BAS } from '../data/maisons';
import { type Carte, type Case, creerCarteDeDepart, estDansLaCarte, lireCase } from './carte';

/**
 * Ce qu'il faut retenir pour défaire une action : l'état de la case et le
 * trésor **avant** qu'elle ait lieu.
 *
 * On garde une copie plutôt que l'inverse de l'action : c'est plus court, et
 * surtout ça remet le niveau d'une habitation démolie, ce qu'un simple
 * « reconstruire » perdrait.
 */
export interface ActionAnnulable {
  readonly x: number;
  readonly y: number;
  readonly caseAvant: Case;
  readonly tresorAvant: number;
}

/** Nombre d'actions qu'on peut défaire d'affilée. */
export const ACTIONS_ANNULABLES_GARDEES = 50;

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
  /** Les dernières actions, de la plus ancienne à la plus récente. */
  historique: ActionAnnulable[];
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
    historique: [],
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

  noterLAction(ville, x, y);
  caseVisee.batiment = batiment;
  // Une parcelle d'habitation démarre nue : elle deviendra une tente
  // dès qu'elle touchera une route.
  caseVisee.maison =
    batiment === BATIMENT_HABITATION ? { niveau: NIVEAU_LE_PLUS_BAS, moisDePatience: 0 } : null;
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

  noterLAction(ville, x, y);
  caseVisee.batiment = null;
  caseVisee.maison = null;
  ville.tresor += Math.floor(coutDe(batiment) * PART_REMBOURSEE_A_LA_DEMOLITION);

  return { ok: true };
}

/** Copie une case, pour pouvoir la remettre telle quelle plus tard. */
function copierLaCase(caseAcopier: Case): Case {
  return {
    terrain: caseAcopier.terrain,
    batiment: caseAcopier.batiment,
    maison: caseAcopier.maison === null ? null : { ...caseAcopier.maison },
  };
}

/** Retient l'état d'une case avant de la modifier. */
function noterLAction(ville: Ville, x: number, y: number): void {
  ville.historique.push({
    x,
    y,
    caseAvant: copierLaCase(lireCase(ville.carte, x, y)),
    tresorAvant: ville.tresor,
  });

  if (ville.historique.length > ACTIONS_ANNULABLES_GARDEES) {
    ville.historique.shift();
  }
}

/** Y a-t-il quelque chose à défaire ? */
export function peutAnnuler(ville: Ville): boolean {
  return ville.historique.length > 0;
}

/**
 * Défait la dernière construction ou démolition : la case et le trésor
 * redeviennent ce qu'ils étaient juste avant.
 *
 * Renvoie `false` s'il n'y avait rien à défaire.
 */
export function annulerLaDerniereAction(ville: Ville): boolean {
  const action = ville.historique.pop();

  if (action === undefined) {
    return false;
  }

  const caseVisee = lireCase(ville.carte, action.x, action.y);

  caseVisee.batiment = action.caseAvant.batiment;
  caseVisee.maison = action.caseAvant.maison === null ? null : { ...action.caseAvant.maison };
  ville.tresor = action.tresorAvant;

  return true;
}
