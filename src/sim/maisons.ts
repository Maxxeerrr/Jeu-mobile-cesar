import { BATIMENT_ROUTE } from '../data/batiments';
import {
  CONTACT_ROUTE_EN_DIAGONALE,
  HABITANTS_PAR_NIVEAU,
  MOIS_POUR_MONTER_DUN_NIVEAU,
  type NiveauMaison,
  NIVEAU_LE_PLUS_BAS,
  NIVEAUX_MAISON,
  ROUTE_EXIGEE,
  SERVICES_EXIGES,
} from '../data/maisons';
import { type Service } from '../data/services';
import { type EtatMaison, estDansLaCarte, lireCase } from './carte';
import { type Approvisionnement, approvisionnementActuel, servicesQuiCouvrent } from './rayons';
import { type Ville } from './ville';

/** Une habitation et l'endroit où elle se trouve. */
export interface MaisonPlacee {
  readonly x: number;
  readonly y: number;
  readonly etat: EtatMaison;
}

/** Le rang d'un niveau dans l'échelle : parcelle 0, tente 1, maison 2, villa 3. */
function rangDe(niveau: NiveauMaison): number {
  return NIVEAUX_MAISON.indexOf(niveau);
}

/** Les quatre côtés d'une case, et les diagonales si la règle les compte. */
const COTES: ReadonlyArray<readonly [number, number]> = [
  [0, -1],
  [0, 1],
  [-1, 0],
  [1, 0],
];

const DIAGONALES: ReadonlyArray<readonly [number, number]> = [
  [-1, -1],
  [1, -1],
  [-1, 1],
  [1, 1],
];

/** Dit si la case (x, y) touche une route. */
export function toucheUneRoute(ville: Ville, x: number, y: number): boolean {
  const voisins = CONTACT_ROUTE_EN_DIAGONALE ? [...COTES, ...DIAGONALES] : COTES;

  return voisins.some(([dx, dy]) => {
    const vx = x + dx;
    const vy = y + dy;

    return (
      estDansLaCarte(ville.carte, vx, vy) && lireCase(ville.carte, vx, vy).batiment === BATIMENT_ROUTE
    );
  });
}

/**
 * Le plus haut niveau que la case (x, y) peut tenir **en ce moment**.
 *
 * On part du haut de l'échelle et on descend jusqu'à trouver un niveau dont
 * toutes les conditions sont réunies.
 */
export function niveauAtteignable(
  ville: Ville,
  x: number,
  y: number,
  approvisionnement: Approvisionnement = approvisionnementActuel(ville),
): NiveauMaison {
  const couverture = servicesQuiCouvrent(ville, x, y, approvisionnement);
  const route = toucheUneRoute(ville, x, y);

  for (let rang = NIVEAUX_MAISON.length - 1; rang >= 0; rang -= 1) {
    const niveau = NIVEAUX_MAISON[rang]!;

    if (ROUTE_EXIGEE[niveau] && !route) {
      continue;
    }

    if (SERVICES_EXIGES[niveau].every((service: Service) => couverture[service])) {
      return niveau;
    }
  }

  return NIVEAU_LE_PLUS_BAS;
}

/** Toutes les habitations de la ville, avec leur position. */
export function maisonsDeLaVille(ville: Ville): MaisonPlacee[] {
  const { largeur, cases } = ville.carte;
  const trouvees: MaisonPlacee[] = [];

  cases.forEach((c, index) => {
    if (c.maison !== null) {
      trouvees.push({ x: index % largeur, y: Math.floor(index / largeur), etat: c.maison });
    }
  });

  return trouvees;
}

/**
 * Fait passer **un mois** d'évolution à toutes les habitations.
 *
 * - Montée : il faut tenir les conditions 2 mois, et on ne monte que
 *   d'un seul niveau à la fois.
 * - Descente : immédiate, et directement au niveau que la case peut tenir.
 *
 * En session 5 cette fonction s'appelle à la main ; à partir de la session 6
 * elle est appelée par le passage du temps.
 */
export function fairEvoluerLesMaisons(
  ville: Ville,
  approvisionnement: Approvisionnement = approvisionnementActuel(ville),
): void {
  for (const { x, y, etat } of maisonsDeLaVille(ville)) {
    const possible = niveauAtteignable(ville, x, y, approvisionnement);
    const rangPossible = rangDe(possible);
    const rangActuel = rangDe(etat.niveau);

    if (rangPossible < rangActuel) {
      etat.niveau = possible;
      etat.moisDePatience = 0;
      continue;
    }

    if (rangPossible === rangActuel) {
      etat.moisDePatience = 0;
      continue;
    }

    etat.moisDePatience += 1;

    if (etat.moisDePatience >= MOIS_POUR_MONTER_DUN_NIVEAU) {
      etat.niveau = NIVEAUX_MAISON[rangActuel + 1]!;
      etat.moisDePatience = 0;
    }
  }
}

/** Le nombre d'habitants d'une habitation, d'après son niveau. */
export function habitantsDe(etat: EtatMaison): number {
  return HABITANTS_PAR_NIVEAU[etat.niveau];
}

/** La population de toute la ville. */
export function population(ville: Ville): number {
  return maisonsDeLaVille(ville).reduce((total, { etat }) => total + habitantsDe(etat), 0);
}

/** Un besoin du niveau suivant, et s'il est satisfait en ce moment. */
export interface BesoinDeLaMaison {
  readonly service: Service;
  readonly couvert: boolean;
  /**
   * Le service est à portée, mais ne fonctionne pas : un marché ne nourrit
   * personne quand le grenier est vide.
   */
  readonly arreteParLeGrenier: boolean;
}

/**
 * Pourquoi une habitation monte, reste où elle est, ou redescend.
 *
 * C'est de la **lecture** : les règles sont celles de `niveauAtteignable`, on
 * les détaille ici pour que l'affichage puisse les expliquer au joueur sans
 * les connaître.
 */
export interface DiagnosticDeLaMaison {
  readonly niveau: NiveauMaison;
  readonly habitants: number;
  /** `null` quand l'habitation est déjà au niveau maximum. */
  readonly niveauSuivant: NiveauMaison | null;
  /** Le niveau suivant exige-t-il une route ? */
  readonly routeExigee: boolean;
  readonly toucheUneRoute: boolean;
  /** Les services exigés par le niveau suivant, un par un. */
  readonly besoins: readonly BesoinDeLaMaison[];
  /** Tout ce que le niveau suivant exige est réuni. */
  readonly pretePourMonter: boolean;
  /** Mois qu'il faut encore tenir avant de monter (0 si elle ne monte pas). */
  readonly moisAvantMontee: number;
  /** Un service du niveau actuel manque : elle redescendra au prochain mois. */
  readonly vaRedescendre: boolean;
}

/**
 * Le diagnostic de l'habitation en (x, y), ou `null` s'il n'y en a pas.
 */
export function diagnosticDeLaMaison(
  ville: Ville,
  x: number,
  y: number,
): DiagnosticDeLaMaison | null {
  if (!estDansLaCarte(ville.carte, x, y)) {
    return null;
  }

  const etat = lireCase(ville.carte, x, y).maison;

  if (etat === null) {
    return null;
  }

  const couverture = servicesQuiCouvrent(ville, x, y);
  const couvertureSiGrenierGarni = servicesQuiCouvrent(ville, x, y, {
    marchesApprovisionnes: true,
  });
  const route = toucheUneRoute(ville, x, y);
  const rang = rangDe(etat.niveau);
  const niveauSuivant = NIVEAUX_MAISON[rang + 1] ?? null;
  const vaRedescendre = rangDe(niveauAtteignable(ville, x, y)) < rang;

  if (niveauSuivant === null) {
    return {
      niveau: etat.niveau,
      habitants: habitantsDe(etat),
      niveauSuivant,
      routeExigee: false,
      toucheUneRoute: route,
      besoins: [],
      pretePourMonter: false,
      moisAvantMontee: 0,
      vaRedescendre,
    };
  }

  const besoins = SERVICES_EXIGES[niveauSuivant].map((service: Service) => ({
    service,
    couvert: couverture[service],
    arreteParLeGrenier: !couverture[service] && couvertureSiGrenierGarni[service],
  }));
  const routeExigee = ROUTE_EXIGEE[niveauSuivant];
  const pretePourMonter = (!routeExigee || route) && besoins.every((besoin) => besoin.couvert);

  return {
    niveau: etat.niveau,
    habitants: habitantsDe(etat),
    niveauSuivant,
    routeExigee,
    toucheUneRoute: route,
    besoins,
    pretePourMonter,
    moisAvantMontee: pretePourMonter
      ? Math.max(1, MOIS_POUR_MONTER_DUN_NIVEAU - etat.moisDePatience)
      : 0,
    vaRedescendre,
  };
}
