import { type IdentifiantBatiment } from '../data/batiments';
import {
  DESSIN_CARTE_DE_DEPART,
  HAUTEUR_CARTE,
  LARGEUR_CARTE,
  SYMBOLE_TERRAIN,
  type Terrain,
} from '../data/carte';
import { type NiveauMaison } from '../data/maisons';

/**
 * L'état d'habitation d'une parcelle : son niveau, et sa patience.
 * Les deux compteurs servent aux délais de REGLES.md (section 4).
 */
export interface EtatMaison {
  niveau: NiveauMaison;
  /** Mois de suite où le niveau du dessus est mérité. */
  moisPrets: number;
  /** Mois de suite où le niveau actuel n'est plus mérité. */
  moisEnManque: number;
}

/** Une parcelle neuve : encore vide, et sans aucun mois d'attente derrière elle. */
export function etatMaisonNeuve(): EtatMaison {
  return { niveau: 'vide', moisPrets: 0, moisEnManque: 0 };
}

/**
 * Une case de la carte.
 */
export interface Case {
  readonly terrain: Terrain;
  /** Le bâtiment posé sur la case, ou `null` si elle est vide. */
  batiment: IdentifiantBatiment | null;
  /** L'habitation, sur une parcelle d'habitation seulement ; `null` ailleurs. */
  maison: EtatMaison | null;
}

/**
 * La carte : sa taille, et toutes ses cases.
 *
 * Les cases sont rangées dans une seule liste, ligne par ligne.
 * La case (x, y) se trouve à la position `y * largeur + x`.
 */
export interface Carte {
  readonly largeur: number;
  readonly hauteur: number;
  readonly cases: readonly Case[];
}

/**
 * Erreur levée quand on demande une case qui n'existe pas.
 */
export class CoordonneesHorsCarte extends Error {
  constructor(
    readonly x: number,
    readonly y: number,
  ) {
    super(`La case (${x}, ${y}) est en dehors de la carte.`);
    this.name = 'CoordonneesHorsCarte';
  }
}

/** Dit si la case (x, y) existe sur la carte. */
export function estDansLaCarte(carte: Carte, x: number, y: number): boolean {
  return (
    Number.isInteger(x) &&
    Number.isInteger(y) &&
    x >= 0 &&
    y >= 0 &&
    x < carte.largeur &&
    y < carte.hauteur
  );
}

/**
 * Renvoie la case (x, y).
 * Lève une erreur si les coordonnées sortent de la carte.
 */
export function lireCase(carte: Carte, x: number, y: number): Case {
  if (!estDansLaCarte(carte, x, y)) {
    throw new CoordonneesHorsCarte(x, y);
  }

  return carte.cases[y * carte.largeur + x]!;
}

/** Compte les bâtiments de ce type posés sur la carte. */
export function compterBatiments(carte: Carte, batiment: IdentifiantBatiment): number {
  let total = 0;

  for (const caseCourante of carte.cases) {
    if (caseCourante.batiment === batiment) {
      total += 1;
    }
  }

  return total;
}

/** Renvoie le terrain de la case (x, y). */
export function lireTerrain(carte: Carte, x: number, y: number): Terrain {
  return lireCase(carte, x, y).terrain;
}

/**
 * Fabrique une carte à partir d'un dessin (une ligne de texte par rangée).
 * Utilisé par la carte de départ, et pratique pour écrire des tests courts.
 */
export function creerCarteDepuisDessin(dessin: readonly string[]): Carte {
  const hauteur = dessin.length;

  if (hauteur === 0) {
    throw new Error('Le dessin de la carte est vide.');
  }

  const largeur = dessin[0]!.length;
  const cases: Case[] = [];

  dessin.forEach((ligne, y) => {
    if (ligne.length !== largeur) {
      throw new Error(
        `Ligne ${y} du dessin : ${ligne.length} cases au lieu de ${largeur}. Toutes les lignes doivent avoir la même longueur.`,
      );
    }

    for (const symbole of ligne) {
      const terrain = SYMBOLE_TERRAIN[symbole];

      if (terrain === undefined) {
        throw new Error(`Symbole inconnu « ${symbole} » dans le dessin de la carte, ligne ${y}.`);
      }

      cases.push({ terrain, batiment: null, maison: null });
    }
  });

  return { largeur, hauteur, cases };
}

/**
 * Crée la carte de départ décrite dans REGLES.md : toujours la même.
 */
export function creerCarteDeDepart(): Carte {
  const carte = creerCarteDepuisDessin(DESSIN_CARTE_DE_DEPART);

  if (carte.largeur !== LARGEUR_CARTE || carte.hauteur !== HAUTEUR_CARTE) {
    throw new Error(
      `La carte de départ fait ${carte.largeur} × ${carte.hauteur} au lieu de ${LARGEUR_CARTE} × ${HAUTEUR_CARTE}.`,
    );
  }

  return carte;
}
