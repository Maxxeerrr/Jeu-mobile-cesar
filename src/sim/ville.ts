import {
  BATIMENT_GRENIER,
  BATIMENTS,
  type IdentifiantBatiment,
  PART_REMBOURSEE_A_LA_DEMOLITION,
  TRESOR_DE_DEPART,
} from '../data/batiments';
import {
  CAPACITE_DUN_GRENIER,
  MECONTENTEMENT_DE_DEPART,
  TAUX_DE_DEPART,
  type TauxDImpot,
} from '../data/economie';
import { TERRAIN_CONSTRUCTIBLE } from '../data/carte';
import { AN_DE_DEPART, MOIS_DE_DEPART } from '../data/temps';
import { BATIMENT_HABITATION, NIVEAU_LE_PLUS_BAS } from '../data/maisons';
import {
  type Carte,
  type Case,
  creerCarteDeDepart,
  estDansLaCarte,
  lireCase,
  viderLaCase,
} from './carte';

/**
 * Ce qu'il faut retenir pour défaire une action.
 *
 * Pour la case, on garde une copie de son état d'avant : cela remet le niveau
 * d'une habitation démolie, ce qu'un simple « reconstruire » perdrait.
 *
 * Pour l'argent et le blé, on garde au contraire **ce que l'action a changé**,
 * pas leur valeur d'avant. Des mois ont pu passer depuis : remettre l'ancien
 * trésor effacerait tous les impôts gagnés entre-temps.
 */
export interface ActionAnnulable {
  readonly x: number;
  readonly y: number;
  readonly caseAvant: Case;
  /** Ce que l'action a fait gagner (positif) ou coûter (négatif) au trésor. */
  readonly ecartTresor: number;
  /** Le blé que l'action a détruit, en démolissant un grenier. */
  readonly bleDetruit: number;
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
  /** Le taux d'impôt choisi par le joueur. */
  tauxDImpot: TauxDImpot;
  /** La jauge de mécontentement de toute la ville, de 0 à 100. */
  mecontentement: number;
  /** Mois de famine d'affilée. */
  moisDeFamine: number;
  /** Mois d'affilée terminés avec un trésor négatif. */
  moisDeDette: number;
  /** L'année en cours est une mauvaise récolte (REGLES.md, 11.3). */
  mauvaiseRecolte: boolean;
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
    tauxDImpot: TAUX_DE_DEPART,
    mecontentement: MECONTENTEMENT_DE_DEPART,
    moisDeFamine: 0,
    moisDeDette: 0,
    mauvaiseRecolte: false,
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
  const avant = photographier(ville, x, y);

  viderLaCase(caseVisee);
  caseVisee.batiment = batiment;
  // Une parcelle d'habitation démarre nue : elle deviendra une tente
  // dès qu'elle touchera une route.
  caseVisee.maison =
    batiment === BATIMENT_HABITATION ? { niveau: NIVEAU_LE_PLUS_BAS, moisDePatience: 0 } : null;
  ville.tresor -= coutDe(batiment);

  retenir(ville, avant);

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
  const avant = photographier(ville, x, y);

  viderLaCase(caseVisee);
  ville.tresor += Math.floor(coutDe(batiment) * PART_REMBOURSEE_A_LA_DEMOLITION);

  // Le blé meurt avec son grenier : la ville ne garde que ce que ses greniers
  // restants peuvent contenir (REGLES.md, section 5). Démolir autre chose ne
  // touche pas au blé.
  if (batiment === BATIMENT_GRENIER) {
    ville.ble = Math.min(ville.ble, capaciteDeStockage(ville));
  }

  retenir(ville, avant);

  return { ok: true };
}

/**
 * Détruit le bâtiment d'une case **sans que le joueur l'ait voulu** (émeute,
 * incendie, effondrement) :
 * aucun remboursement, et ce n'est pas une action qu'on peut défaire.
 *
 * Les actions passées sur cette case sont oubliées : sinon « ↩ Retour » sur
 * la construction du bâtiment rasé rendrait son prix au joueur.
 */
export function raser(ville: Ville, x: number, y: number): void {
  const caseVisee = lireCase(ville.carte, x, y);
  const batiment = caseVisee.batiment;

  viderLaCase(caseVisee);

  if (batiment === BATIMENT_GRENIER) {
    ville.ble = Math.min(ville.ble, capaciteDeStockage(ville));
  }

  ville.historique = ville.historique.filter((action) => action.x !== x || action.y !== y);
}

/** Copie une case, pour pouvoir la remettre telle quelle plus tard. */
function copierLaCase(caseAcopier: Case): Case {
  return {
    terrain: caseAcopier.terrain,
    batiment: caseAcopier.batiment,
    maison: caseAcopier.maison === null ? null : { ...caseAcopier.maison },
    age: caseAcopier.age,
    enFeu: caseAcopier.enFeu,
    moisDInondation: caseAcopier.moisDInondation,
  };
}

/** Ce qu'il faut savoir d'une case et de la ville juste avant une action. */
interface Photo {
  readonly x: number;
  readonly y: number;
  readonly caseAvant: Case;
  readonly tresorAvant: number;
  readonly bleAvant: number;
}

function photographier(ville: Ville, x: number, y: number): Photo {
  return {
    x,
    y,
    caseAvant: copierLaCase(lireCase(ville.carte, x, y)),
    tresorAvant: ville.tresor,
    bleAvant: ville.ble,
  };
}

/** Range l'action dans l'historique, avec ce qu'elle a changé. */
function retenir(ville: Ville, avant: Photo): void {
  ville.historique.push({
    x: avant.x,
    y: avant.y,
    caseAvant: avant.caseAvant,
    ecartTresor: ville.tresor - avant.tresorAvant,
    bleDetruit: avant.bleAvant - ville.ble,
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
 * Défait la dernière construction ou démolition.
 *
 * La case redevient ce qu'elle était ; l'argent dépensé est rendu (ou l'argent
 * gagné repris) ; le blé détruit avec un grenier revient, dans la limite de ce
 * que les greniers peuvent contenir. Ce qui s'est passé depuis — les impôts
 * des mois écoulés, par exemple — n'est pas touché.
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
  caseVisee.age = action.caseAvant.age;
  caseVisee.enFeu = action.caseAvant.enFeu;
  caseVisee.moisDInondation = action.caseAvant.moisDInondation;
  ville.tresor -= action.ecartTresor;
  ville.ble = Math.min(ville.ble + action.bleDetruit, capaciteDeStockage(ville));

  return true;
}

/** Compte les bâtiments d'un type donné. */
export function compterBatiments(ville: Ville, batiment: IdentifiantBatiment): number {
  return ville.carte.cases.filter((c) => c.batiment === batiment).length;
}

/** Ce que la ville peut stocker en tout, d'après ses greniers. */
export function capaciteDeStockage(ville: Ville): number {
  return compterBatiments(ville, BATIMENT_GRENIER) * CAPACITE_DUN_GRENIER;
}
