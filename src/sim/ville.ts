import {
  ACTIONS_MEMORISEES,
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
  type EtatMaison,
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
 * Ce qu'il faut retenir d'une action pour pouvoir la défaire.
 *
 * On ne garde **pas** une photo du trésor : sinon, défaire après un
 * changement de mois effacerait aussi les impôts rentrés entre-temps.
 * On note seulement ce que l'action a coûté ou rapporté.
 */
export interface ActionAnnulable {
  readonly x: number;
  readonly y: number;
  readonly batimentAvant: IdentifiantBatiment | null;
  readonly maisonAvant: EtatMaison | null;
  /** Deniers à rendre en défaisant (négatif si l'action avait remboursé). */
  readonly deniersARendre: number;
  /** Blé à remettre, quand l'action en a détruit (grenier démoli). */
  readonly bleARemettre: number | null;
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
  /** Les dernières actions du joueur, de la plus ancienne à la plus récente. */
  historique: ActionAnnulable[];
}

/** Pourquoi une action a été refusée. */
export type RaisonDeRefus =
  | 'hors-carte'
  | 'terrain-interdit'
  | 'case-occupee'
  | 'fonds-insuffisants'
  | 'case-vide'
  | 'rien-a-defaire';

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
  'rien-a-defaire': 'Il n’y a rien à défaire.',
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
    historique: [],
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

  noterLAction(ville, {
    x,
    y,
    batimentAvant: caseVisee.batiment,
    maisonAvant: copierLaMaison(caseVisee.maison),
    deniersARendre: coutDe(batiment),
    bleARemettre: null,
  });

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
  const maisonAvant = copierLaMaison(caseVisee.maison);
  const bleAvant = ville.ble;

  caseVisee.batiment = null;
  caseVisee.maison = null;

  // Le blé disparaît avec son grenier : la ville ne garde que ce que ses
  // greniers restants peuvent contenir (REGLES.md section 5).
  ville.ble = Math.min(ville.ble, capaciteDeStockage(ville.carte));

  const rembourse = Math.floor(coutDe(batiment) * PART_REMBOURSEE_A_LA_DEMOLITION);

  ville.tresor += rembourse;

  noterLAction(ville, {
    x,
    y,
    batimentAvant: batiment,
    maisonAvant,
    deniersARendre: -rembourse,
    bleARemettre: ville.ble === bleAvant ? null : bleAvant,
  });

  return { ok: true };
}

/**
 * On recopie l'habitation : sinon on garderait un lien vers un objet
 * qui va être modifié juste après.
 */
function copierLaMaison(maison: EtatMaison | null): EtatMaison | null {
  return maison === null ? null : { ...maison };
}

/** Range une action dans l'historique, sans le laisser grossir sans fin. */
function noterLAction(ville: Ville, action: ActionAnnulable): void {
  ville.historique.push(action);

  if (ville.historique.length > ACTIONS_MEMORISEES) {
    ville.historique.shift();
  }
}

/** Dit s'il y a quelque chose à défaire. */
export function peutDefaire(ville: Ville): boolean {
  return ville.historique.length > 0;
}

/**
 * Défait la dernière construction ou démolition : la case redevient ce
 * qu'elle était, et l'argent du bâtiment revient dans la caisse.
 */
export function defaireLaDerniereAction(ville: Ville): Resultat {
  const action = ville.historique.pop();

  if (action === undefined) {
    return refus('rien-a-defaire');
  }

  const caseVisee = lireCase(ville.carte, action.x, action.y);

  caseVisee.batiment = action.batimentAvant;
  caseVisee.maison = action.maisonAvant;
  ville.tresor += action.deniersARendre;

  if (action.bleARemettre !== null) {
    ville.ble = Math.min(action.bleARemettre, capaciteDeStockage(ville.carte));
  }

  return { ok: true };
}
