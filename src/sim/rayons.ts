import { type IdentifiantBatiment } from '../data/batiments';
import {
  BATIMENT_QUI_FOURNIT,
  RAYON_DU_SERVICE,
  SERVICE_NOURRITURE,
  type Service,
  SERVICES,
} from '../data/services';
import { estDansLaCarte, lireCase } from './carte';
import { type Ville } from './ville';

/**
 * Ce que reçoit une case : pour chaque service, oui ou non.
 */
export type Couverture = Record<Service, boolean>;

/**
 * Distance entre deux cases, **mesurée en carré** (REGLES.md, section 1) :
 * une case en diagonale compte pour une seule case.
 *
 * Exemple : de (0, 0) à (2, 2), la distance vaut 2, pas 4.
 */
export function distanceEnCases(x1: number, y1: number, x2: number, y2: number): number {
  return Math.max(Math.abs(x1 - x2), Math.abs(y1 - y2));
}

/** Dit si la case (x, y) tombe dans le rayon d'un bâtiment posé en (xB, yB). */
export function estDansLeRayon(
  xB: number,
  yB: number,
  x: number,
  y: number,
  rayon: number,
): boolean {
  return distanceEnCases(xB, yB, x, y) <= rayon;
}

/**
 * Dit si un bâtiment de ce type couvre la case (x, y).
 *
 * On parcourt toute la carte : elle fait 1 024 cases, c'est instantané,
 * et surtout le résultat ne peut jamais être périmé.
 */
function unBatimentCouvre(
  ville: Ville,
  batiment: IdentifiantBatiment,
  rayon: number,
  x: number,
  y: number,
): boolean {
  const { largeur, hauteur } = ville.carte;

  for (let yB = 0; yB < hauteur; yB += 1) {
    for (let xB = 0; xB < largeur; xB += 1) {
      if (lireCase(ville.carte, xB, yB).batiment !== batiment) {
        continue;
      }

      if (estDansLeRayon(xB, yB, x, y, rayon)) {
        return true;
      }
    }
  }

  return false;
}

/**
 * Un marché ne nourrit personne si le grenier de la ville est vide
 * (REGLES.md, section 3). Les autres services n'ont pas de condition de ce type.
 */
function leServiceEstApprovisionne(ville: Ville, service: Service): boolean {
  return service !== SERVICE_NOURRITURE || ville.ble > 0;
}

/**
 * Les services qui couvrent la case (x, y), calculés à l'instant où on
 * les demande.
 *
 * C'est volontaire : rien n'est mis en mémoire, donc le résultat est
 * toujours à jour après une construction comme après une démolition.
 * Il n'y a aucun recalcul à déclencher, donc aucun oubli possible.
 */
export function servicesQuiCouvrent(ville: Ville, x: number, y: number): Couverture {
  const couverture = {} as Couverture;

  for (const service of SERVICES) {
    couverture[service] =
      estDansLaCarte(ville.carte, x, y) &&
      leServiceEstApprovisionne(ville, service) &&
      unBatimentCouvre(ville, BATIMENT_QUI_FOURNIT[service], RAYON_DU_SERVICE[service], x, y);
  }

  return couverture;
}

/** Dit si la case (x, y) reçoit ce service. */
export function estCouvertPar(ville: Ville, service: Service, x: number, y: number): boolean {
  return servicesQuiCouvrent(ville, x, y)[service];
}

/** La liste des services qui manquent à la case (x, y). */
export function servicesManquants(ville: Ville, x: number, y: number): Service[] {
  const couverture = servicesQuiCouvrent(ville, x, y);

  return SERVICES.filter((service) => !couverture[service]);
}
