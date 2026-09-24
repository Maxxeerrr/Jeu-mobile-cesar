import { BATIMENTS } from '../data/batiments';
import { SERVICE_NOURRITURE, type Service, SERVICES } from '../data/services';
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
 * Les marchés peuvent-ils distribuer ? Un marché ne nourrit personne si le
 * grenier de la ville est vide (REGLES.md, section 3).
 *
 * C'est un paramètre, et non une lecture directe du stock, parce que le
 * moment compte : pendant un mois, REGLES.md juge le grenier **juste après la
 * récolte**, avant que la ville mange. `passerUnMois` fournit donc sa propre
 * réponse ; partout ailleurs, on regarde le stock du moment.
 */
export interface Approvisionnement {
  readonly marchesApprovisionnes: boolean;
}

/** L'approvisionnement d'après le stock actuel du grenier. */
export function approvisionnementActuel(ville: Ville): Approvisionnement {
  return { marchesApprovisionnes: ville.ble > 0 };
}

function leServiceEstApprovisionne(service: Service, approvisionnement: Approvisionnement): boolean {
  return service !== SERVICE_NOURRITURE || approvisionnement.marchesApprovisionnes;
}

/** Une couverture où rien n'est fourni. */
function aucunService(): Couverture {
  const couverture = {} as Couverture;

  for (const service of SERVICES) {
    couverture[service] = false;
  }

  return couverture;
}

/**
 * Les services qui couvrent la case (x, y), calculés à l'instant où on
 * les demande.
 *
 * C'est volontaire : rien n'est mis en mémoire, donc le résultat est
 * toujours à jour après une construction comme après une démolition.
 * Il n'y a aucun recalcul à déclencher, donc aucun oubli possible.
 *
 * On parcourt toute la carte une fois et on regarde chaque bâtiment : c'est
 * **son** rayon qui compte, pas celui du service. Deux bâtiments peuvent donc
 * fournir la même chose de plus ou moins loin, comme le puits et la fontaine.
 */
export function servicesQuiCouvrent(
  ville: Ville,
  x: number,
  y: number,
  approvisionnement: Approvisionnement = approvisionnementActuel(ville),
): Couverture {
  const couverture = aucunService();

  if (!estDansLaCarte(ville.carte, x, y)) {
    return couverture;
  }

  const { largeur, hauteur } = ville.carte;

  for (let yB = 0; yB < hauteur; yB += 1) {
    for (let xB = 0; xB < largeur; xB += 1) {
      const batiment = lireCase(ville.carte, xB, yB).batiment;

      if (batiment === null) {
        continue;
      }

      const { service, rayon } = BATIMENTS[batiment];

      if (service === null || rayon === null || couverture[service]) {
        continue;
      }

      if (estDansLeRayon(xB, yB, x, y, rayon) && leServiceEstApprovisionne(service, approvisionnement)) {
        couverture[service] = true;
      }
    }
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
