import { type IdentifiantBatiment } from '../data/batiments';
import { type NiveauMaison } from '../data/maisons';
import {
  DESSIN_CARTE_DE_DEPART,
  HAUTEUR_CARTE,
  LARGEUR_CARTE,
  SYMBOLE_TERRAIN,
  type Terrain,
} from '../data/carte';

/**
 * L'état d'une habitation posée sur une case.
 */
export interface EtatMaison {
  niveau: NiveauMaison;
  /** Mois d'affilée où les conditions du niveau suivant sont réunies. */
  moisDePatience: number;
}

/**
 * Une case de la carte.
 */
export interface Case {
  readonly terrain: Terrain;
  /** Le bâtiment posé sur la case, ou `null` si elle est vide. */
  batiment: IdentifiantBatiment | null;
  /**
   * L'habitation portée par la case, ou `null`.
   * Seules les parcelles d'habitation en ont une.
   */
  maison: EtatMaison | null;
  /** L'âge du bâtiment en mois, depuis sa construction (REGLES.md, 11.5). */
  age: number;
  /** Le bâtiment brûle : il sera sauvé ou détruit au début du mois prochain. */
  enFeu: boolean;
  /** Mois pendant lesquels la ferme, inondée, ne produit plus rien. */
  moisDInondation: number;
}

/**
 * Remet une case à vide : plus de bâtiment, plus d'habitation, plus de feu.
 * Le terrain, lui, ne change jamais.
 */
export function viderLaCase(caseAVider: Case): void {
  caseAVider.batiment = null;
  caseAVider.maison = null;
  caseAVider.age = 0;
  caseAVider.enFeu = false;
  caseAVider.moisDInondation = 0;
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

      cases.push({ terrain, batiment: null, maison: null, age: 0, enFeu: false, moisDInondation: 0 });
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
