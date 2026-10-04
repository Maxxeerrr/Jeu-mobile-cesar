import { BATIMENT_ROUTE, BATIMENTS, type IdentifiantBatiment } from '../data/batiments';
import {
  BATIMENTS_DETRUITS_PAR_EMEUTE,
  HABITATIONS_ABANDONNEES_AU_MINIMUM,
  MECONTENTEMENT_APRES_EMEUTE,
  MECONTENTEMENT_CALME,
  MECONTENTEMENT_DU_TAUX,
  MECONTENTEMENT_FAMINE,
  MECONTENTEMENT_MAXIMUM,
  MECONTENTEMENT_MINIMUM,
  MECONTENTEMENT_PAR_HABITATION_SANS_EAU,
  MECONTENTEMENT_SANS_EAU_AU_PLUS,
  MECONTENTEMENT_TRESOR_NEGATIF,
  MECONTENTEMENT_TRIBUT_IMPAYE,
  MOIS_DE_FAMINE_TOLERES,
  PART_DES_HABITATIONS_ABANDONNEES,
  SEUIL_D_EMEUTE,
  SEUIL_DE_REFUS_DE_L_IMPOT,
} from '../data/economie';
import { BATIMENT_HABITATION, NIVEAU_LE_PLUS_BAS } from '../data/maisons';
import { maisonsDeLaVille, type MaisonPlacee } from './maisons';
import { servicesQuiCouvrent } from './rayons';
import { raser, type Ville } from './ville';

/**
 * Famine, mécontentement et révolte (REGLES.md, sections 10.5 à 10.7).
 */

/** Les habitations où vit quelqu'un : de la tente au palais. */
function habitationsOccupees(ville: Ville): MaisonPlacee[] {
  return maisonsDeLaVille(ville).filter(({ etat }) => etat.niveau !== NIVEAU_LE_PLUS_BAS);
}

/**
 * Compte un mois de famine (ou remet le compteur à zéro), et fait abandonner
 * des habitations au-delà des mois tolérés.
 *
 * Les habitations abandonnées sont prises dans l'ordre de lecture de la carte
 * (de haut en bas, de gauche à droite) : aucun hasard.
 *
 * Renvoie le nombre d'habitations abandonnées.
 */
export function compterLaFamine(ville: Ville, famine: boolean): number {
  if (!famine) {
    ville.moisDeFamine = 0;

    return 0;
  }

  ville.moisDeFamine += 1;

  if (ville.moisDeFamine <= MOIS_DE_FAMINE_TOLERES) {
    return 0;
  }

  const occupees = habitationsOccupees(ville);

  if (occupees.length === 0) {
    return 0;
  }

  const nombre = Math.min(
    occupees.length,
    Math.max(
      HABITATIONS_ABANDONNEES_AU_MINIMUM,
      Math.ceil(occupees.length * PART_DES_HABITATIONS_ABANDONNEES),
    ),
  );

  for (const { etat } of occupees.slice(0, nombre)) {
    etat.niveau = NIVEAU_LE_PLUS_BAS;
    etat.moisDePatience = 0;
  }

  return nombre;
}

/** Les habitations occupées qu'aucun bâtiment n'approvisionne en eau. */
export function habitationsSansEau(ville: Ville): number {
  return habitationsOccupees(ville).filter(({ x, y }) => !servicesQuiCouvrent(ville, x, y).eau)
    .length;
}

/** Ce qui s'est passé ce mois-ci et que la ville ne peut pas deviner seule. */
export interface CausesDuMois {
  readonly famine: boolean;
  readonly tributImpaye: boolean;
}

/** Garde la jauge entre 0 et 100. */
function borner(valeur: number): number {
  return Math.min(MECONTENTEMENT_MAXIMUM, Math.max(MECONTENTEMENT_MINIMUM, valeur));
}

/**
 * De combien la jauge bouge ce mois-ci : on additionne toutes les causes.
 * Si aucune cause ne l'a fait monter, la ville se calme un peu.
 */
export function variationDuMecontentement(ville: Ville, causes: CausesDuMois): number {
  const hausses = [
    causes.famine ? MECONTENTEMENT_FAMINE : 0,
    Math.max(0, MECONTENTEMENT_DU_TAUX[ville.tauxDImpot]),
    ville.tresor < 0 ? MECONTENTEMENT_TRESOR_NEGATIF : 0,
    Math.min(
      MECONTENTEMENT_SANS_EAU_AU_PLUS,
      habitationsSansEau(ville) * MECONTENTEMENT_PAR_HABITATION_SANS_EAU,
    ),
    causes.tributImpaye ? MECONTENTEMENT_TRIBUT_IMPAYE : 0,
  ];
  const totalDesHausses = hausses.reduce((total, hausse) => total + hausse, 0);
  const baisseDuTaux = Math.min(0, MECONTENTEMENT_DU_TAUX[ville.tauxDImpot]);

  return totalDesHausses + baisseDuTaux + (totalDesHausses > 0 ? 0 : MECONTENTEMENT_CALME);
}

/** Met la jauge à jour pour le mois écoulé. */
export function mettreAJourLeMecontentement(ville: Ville, causes: CausesDuMois): void {
  ville.mecontentement = borner(ville.mecontentement + variationDuMecontentement(ville, causes));
}

/** À partir de 80, les habitants refusent de payer l'impôt. */
export function refusDeLImpot(ville: Ville): boolean {
  return ville.mecontentement >= SEUIL_DE_REFUS_DE_L_IMPOT;
}

/** Un bâtiment détruit, et où il se trouvait. */
export interface BatimentDetruit {
  readonly x: number;
  readonly y: number;
  readonly batiment: IdentifiantBatiment;
}

/**
 * Les bâtiments que viserait une émeute : les plus chers, hors routes et
 * habitations. À prix égal, le premier dans l'ordre de lecture de la carte.
 */
export function ciblesDeLEmeute(ville: Ville): BatimentDetruit[] {
  const { largeur, cases } = ville.carte;
  const cibles: BatimentDetruit[] = [];

  cases.forEach((c, index) => {
    if (c.batiment !== null && c.batiment !== BATIMENT_ROUTE && c.batiment !== BATIMENT_HABITATION) {
      cibles.push({ x: index % largeur, y: Math.floor(index / largeur), batiment: c.batiment });
    }
  });

  // Le tri garde l'ordre de lecture entre bâtiments de même prix.
  cibles.sort((a, b) => BATIMENTS[b.batiment].cout - BATIMENTS[a.batiment].cout);

  return cibles.slice(0, BATIMENTS_DETRUITS_PAR_EMEUTE);
}

/**
 * Si la jauge est à 100 : émeute. Les bâtiments les plus chers sont rasés et
 * la jauge retombe. Renvoie ce qui a été détruit (rien s'il n'y a pas d'émeute).
 */
export function declencherLEmeute(ville: Ville): BatimentDetruit[] {
  if (ville.mecontentement < SEUIL_D_EMEUTE) {
    return [];
  }

  const cibles = ciblesDeLEmeute(ville);

  for (const { x, y } of cibles) {
    raser(ville, x, y);
  }

  ville.mecontentement = MECONTENTEMENT_APRES_EMEUTE;

  return cibles;
}
