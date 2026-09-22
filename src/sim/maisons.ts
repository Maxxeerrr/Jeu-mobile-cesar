import {
  MAISONS,
  MOIS_AVANT_DE_DESCENDRE,
  MOIS_AVANT_DE_MONTER,
  NIVEAUX_MAISON,
  type NiveauMaison,
} from '../data/maisons';
import { type Carte, type EtatMaison, etatMaisonNeuve, lireCase } from './carte';
import { type Couverture, couverturesDesParcelles } from './rayons';

/**
 * Ce qui, en dehors de la carte, peut manquer à une maison.
 * En V1 il n'y a qu'un cas : le blé. Un marché voisin ne sert à rien
 * quand les greniers sont vides (REGLES.md section 5).
 */
export interface ContexteEvolution {
  readonly nourritureDisponible: boolean;
}

/** Par défaut on suppose qu'il y a du blé : la session 6 dira la vérité. */
export const CONTEXTE_PAR_DEFAUT: ContexteEvolution = { nourritureDisponible: true };

/** La place du niveau dans la hiérarchie : 0 pour « vide », 3 pour « villa ». */
export function rangDuNiveau(niveau: NiveauMaison): number {
  return NIVEAUX_MAISON.indexOf(niveau);
}

/** Le niveau juste au-dessus, ou `null` si on est déjà au sommet. */
export function niveauSuivant(niveau: NiveauMaison): NiveauMaison | null {
  return NIVEAUX_MAISON[rangDuNiveau(niveau) + 1] ?? null;
}

/** Nombre d'habitants d'un niveau. */
export function habitantsDe(niveau: NiveauMaison): number {
  return MAISONS[niveau].habitants;
}

/**
 * Applique le contexte à la couverture de la carte : sans blé, la nourriture
 * n'arrive pas, même avec un marché à côté.
 */
export function couvertureEffective(
  couverture: Couverture,
  contexte: ContexteEvolution,
): Couverture {
  return {
    ...couverture,
    nourriture: couverture.nourriture && contexte.nourritureDisponible,
  };
}

/** Dit si une parcelle remplit toutes les conditions de ce niveau. */
export function conditionsRemplies(
  niveau: NiveauMaison,
  couverture: Couverture,
  toucheUneRoute: boolean,
): boolean {
  const definition = MAISONS[niveau];

  if (definition.routeObligatoire && !toucheUneRoute) {
    return false;
  }

  return definition.services.every((service) => couverture[service]);
}

/**
 * Le meilleur niveau que la parcelle mérite en ce moment.
 * On part du plus haut et on descend jusqu'à trouver un niveau tenable
 * (« vide » n'a aucune condition : on finit toujours par l'atteindre).
 */
export function niveauMerite(couverture: Couverture, toucheUneRoute: boolean): NiveauMaison {
  for (let rang = NIVEAUX_MAISON.length - 1; rang >= 0; rang -= 1) {
    const niveau = NIVEAUX_MAISON[rang]!;

    if (conditionsRemplies(niveau, couverture, toucheUneRoute)) {
      return niveau;
    }
  }

  return 'vide';
}

/**
 * Fait évoluer **une** maison d'un mois. Modifie l'état reçu.
 *
 * - le niveau du dessus est mérité → on patiente `MOIS_AVANT_DE_MONTER` mois,
 *   puis on monte d'un seul cran ;
 * - le niveau actuel n'est plus mérité → on retombe directement au niveau
 *   mérité, après `MOIS_AVANT_DE_DESCENDRE` mois (0 = tout de suite) ;
 * - pile au bon niveau → les compteurs repartent de zéro.
 */
export function fairEvoluerUneMaison(
  etat: EtatMaison,
  couverture: Couverture,
  toucheUneRoute: boolean,
): void {
  const merite = niveauMerite(couverture, toucheUneRoute);
  const rangMerite = rangDuNiveau(merite);
  const rangActuel = rangDuNiveau(etat.niveau);

  if (rangMerite > rangActuel) {
    etat.moisEnManque = 0;
    etat.moisPrets += 1;

    if (etat.moisPrets >= MOIS_AVANT_DE_MONTER) {
      etat.niveau = niveauSuivant(etat.niveau) ?? etat.niveau;
      etat.moisPrets = 0;
    }

    return;
  }

  if (rangMerite < rangActuel) {
    etat.moisPrets = 0;
    etat.moisEnManque += 1;

    if (etat.moisEnManque >= MOIS_AVANT_DE_DESCENDRE) {
      etat.niveau = merite;
      etat.moisEnManque = 0;
    }

    return;
  }

  etat.moisPrets = 0;
  etat.moisEnManque = 0;
}

/**
 * Fait passer un mois à toutes les maisons de la carte.
 * Appelée à la main pour l'instant ; la session 6 l'appellera à chaque mois.
 */
export function fairEvoluerLesMaisons(
  carte: Carte,
  contexte: ContexteEvolution = CONTEXTE_PAR_DEFAUT,
): void {
  for (const parcelle of couverturesDesParcelles(carte)) {
    const caseParcelle = lireCase(carte, parcelle.x, parcelle.y);

    if (caseParcelle.maison === null) {
      caseParcelle.maison = etatMaisonNeuve();
    }

    fairEvoluerUneMaison(
      caseParcelle.maison,
      couvertureEffective(parcelle.couverture, contexte),
      parcelle.toucheUneRoute,
    );
  }
}

/** Le niveau de la maison posée sur la case, ou `null` s'il n'y a pas de maison. */
export function niveauDeLaCase(carte: Carte, x: number, y: number): NiveauMaison | null {
  return lireCase(carte, x, y).maison?.niveau ?? null;
}

/** Tous les habitants de la ville. */
export function populationTotale(carte: Carte): number {
  let total = 0;

  for (const caseCourante of carte.cases) {
    if (caseCourante.maison !== null) {
      total += habitantsDe(caseCourante.maison.niveau);
    }
  }

  return total;
}
