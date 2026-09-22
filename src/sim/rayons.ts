import { BATIMENTS, type IdentifiantBatiment } from '../data/batiments';
import {
  BATIMENT_DU_SERVICE,
  DISTANCE_POUR_TOUCHER_UNE_ROUTE,
  SERVICES,
  type Service,
} from '../data/services';
import { type Carte, estDansLaCarte, lireCase } from './carte';

/**
 * Pour une case : quels services l'atteignent.
 * `true` = un bâtiment de ce service est assez près.
 */
export type Couverture = Readonly<Record<Service, boolean>>;

/** Une parcelle d'habitation, avec tout ce que la carte lui apporte. */
export interface ParcelleCouverte {
  readonly x: number;
  readonly y: number;
  readonly couverture: Couverture;
  readonly toucheUneRoute: boolean;
}

/**
 * Distance « en carré » entre deux cases (REGLES.md section 1) :
 * on garde le plus grand des deux écarts, donc une case en diagonale
 * compte pour **une seule** case de distance.
 */
export function distanceEnCarre(ax: number, ay: number, bx: number, by: number): number {
  return Math.max(Math.abs(ax - bx), Math.abs(ay - by));
}

/**
 * Dit s'il y a au moins un bâtiment de ce type à `distanceMax` cases ou moins
 * de la case (x, y). On regarde le carré autour de la case, en ignorant
 * ce qui tombe en dehors de la carte.
 */
export function batimentAProximite(
  carte: Carte,
  batiment: IdentifiantBatiment,
  x: number,
  y: number,
  distanceMax: number,
): boolean {
  for (let dy = -distanceMax; dy <= distanceMax; dy += 1) {
    for (let dx = -distanceMax; dx <= distanceMax; dx += 1) {
      const vx = x + dx;
      const vy = y + dy;

      if (!estDansLaCarte(carte, vx, vy)) {
        continue;
      }

      if (lireCase(carte, vx, vy).batiment === batiment) {
        return true;
      }
    }
  }

  return false;
}

/** Le rayon d'influence du bâtiment qui fournit ce service. */
export function rayonDuService(service: Service): number {
  const batiment = BATIMENT_DU_SERVICE[service];
  const rayon = BATIMENTS[batiment].rayon;

  if (rayon === null) {
    throw new Error(`Le bâtiment « ${batiment} » n'a pas de rayon dans src/data/batiments.ts.`);
  }

  return rayon;
}

/** Dit si ce service atteint la case (x, y). */
export function serviceCouvreLaCase(
  carte: Carte,
  service: Service,
  x: number,
  y: number,
): boolean {
  return batimentAProximite(carte, BATIMENT_DU_SERVICE[service], x, y, rayonDuService(service));
}

/**
 * Les quatre services de la case (x, y).
 * Lève une erreur si les coordonnées sortent de la carte.
 */
export function couvertureDeLaCase(carte: Carte, x: number, y: number): Couverture {
  lireCase(carte, x, y);

  const couverture: Record<Service, boolean> = {
    eau: false,
    nourriture: false,
    religion: false,
    divertissement: false,
  };

  for (const service of SERVICES) {
    couverture[service] = serviceCouvreLaCase(carte, service, x, y);
  }

  return couverture;
}

/**
 * Dit si la case (x, y) touche une route (REGLES.md section 4 :
 * c'est la condition pour qu'une parcelle devienne une tente).
 */
export function toucheUneRoute(carte: Carte, x: number, y: number): boolean {
  lireCase(carte, x, y);

  return batimentAProximite(carte, 'route', x, y, DISTANCE_POUR_TOUCHER_UNE_ROUTE);
}

/**
 * Passe toute la carte en revue et renvoie, pour chaque parcelle d'habitation,
 * ce dont elle dispose.
 *
 * La fonction relit la carte à chaque appel : il n'y a donc rien à « mettre à
 * jour » après une construction ou une démolition, le prochain calcul tient
 * compte du changement tout seul.
 */
export function couverturesDesParcelles(carte: Carte): ParcelleCouverte[] {
  const parcelles: ParcelleCouverte[] = [];

  for (let y = 0; y < carte.hauteur; y += 1) {
    for (let x = 0; x < carte.largeur; x += 1) {
      if (lireCase(carte, x, y).batiment !== 'parcelle') {
        continue;
      }

      parcelles.push({
        x,
        y,
        couverture: couvertureDeLaCase(carte, x, y),
        toucheUneRoute: toucheUneRoute(carte, x, y),
      });
    }
  }

  return parcelles;
}
