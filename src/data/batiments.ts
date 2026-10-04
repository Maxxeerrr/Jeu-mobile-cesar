/**
 * Valeurs des bâtiments, recopiées de REGLES.md (sections 2 et 3).
 * En V1, tous les bâtiments occupent 1 case.
 */

import { type Service } from './services';

export const IDENTIFIANTS_BATIMENTS = [
  'route',
  'parcelle',
  'ferme',
  'grenier',
  'marche',
  'puits',
  'fontaine',
  'thermes',
  'temple',
  'grandTemple',
  'ecole',
  'theatre',
  'arene',
  'petitAutel',
  'bassin',
  'bains',
  'forum',
  'odeon',
  'vigiles',
] as const;

export type IdentifiantBatiment = (typeof IDENTIFIANTS_BATIMENTS)[number];

/** Les familles de bâtiments, pour ranger le menu de construction. */
export const CATEGORIES = ['base', 'vivres', 'sante', 'culture', 'securite'] as const;

export type CategorieBatiment = (typeof CATEGORIES)[number];

export const NOM_DE_LA_CATEGORIE: Record<CategorieBatiment, string> = {
  base: 'Base',
  vivres: 'Vivres',
  sante: 'Santé',
  culture: 'Culture',
  securite: 'Sécurité',
};

export interface DefinitionBatiment {
  /** Nom affiché au joueur. */
  readonly nom: string;
  readonly categorie: CategorieBatiment;
  /** Coût en deniers. */
  readonly cout: number;
  /** Ce qu'il coûte chaque mois, en deniers (REGLES.md, section 10.1). */
  readonly entretien: number;
  /** Rayon d'influence en cases, ou `null` si le bâtiment n'en a pas. */
  readonly rayon: number | null;
  /**
   * Le service que ce bâtiment fournit aux habitations à portée. Le poste de
   * vigiles n'en fournit aucun : son rayon sert à éteindre les feux.
   */
  readonly service: Service | null;
}

export const BATIMENTS: Record<IdentifiantBatiment, DefinitionBatiment> = {
  route: { nom: 'Route', categorie: 'base', cout: 5, entretien: 0, rayon: null, service: null },
  parcelle: { nom: 'Maison', categorie: 'base', cout: 10, entretien: 0, rayon: null, service: null },

  ferme: { nom: 'Ferme', categorie: 'vivres', cout: 150, entretien: 2, rayon: null, service: null },
  grenier: { nom: 'Grenier', categorie: 'vivres', cout: 220, entretien: 3, rayon: null, service: null },
  marche: { nom: 'Marché', categorie: 'vivres', cout: 180, entretien: 2, rayon: 5, service: 'nourriture' },

  puits: { nom: 'Puits', categorie: 'sante', cout: 60, entretien: 1, rayon: 3, service: 'eau' },
  fontaine: { nom: 'Fontaine', categorie: 'sante', cout: 130, entretien: 2, rayon: 5, service: 'eau' },
  thermes: { nom: 'Thermes', categorie: 'sante', cout: 280, entretien: 4, rayon: 4, service: 'hygiene' },

  temple: { nom: 'Temple', categorie: 'culture', cout: 300, entretien: 4, rayon: 5, service: 'religion' },
  grandTemple: {
    nom: 'Grand temple',
    categorie: 'culture',
    cout: 700,
    entretien: 9,
    rayon: 8,
    service: 'religion',
  },
  ecole: { nom: 'École', categorie: 'culture', cout: 250, entretien: 3, rayon: 4, service: 'education' },
  theatre: {
    nom: 'Théâtre',
    categorie: 'culture',
    cout: 380,
    entretien: 5,
    rayon: 6,
    service: 'divertissement',
  },
  arene: { nom: 'Arène', categorie: 'culture', cout: 800, entretien: 10, rayon: 8, service: 'divertissement' },
  petitAutel: { nom: 'Petit autel', categorie: 'culture', cout: 90, entretien: 2, rayon: 3, service: 'religion' },
  bassin: { nom: 'Bassin public', categorie: 'sante', cout: 70, entretien: 1, rayon: 2, service: 'eau' },
  bains: { nom: 'Bains publics', categorie: 'sante', cout: 450, entretien: 9, rayon: 7, service: 'hygiene' },
  forum: { nom: 'Forum', categorie: 'culture', cout: 650, entretien: 13, rayon: 10, service: 'education' },
  odeon: { nom: 'Odéon', categorie: 'culture', cout: 140, entretien: 3, rayon: 3, service: 'divertissement' },

  vigiles: {
    nom: 'Poste de vigiles',
    categorie: 'securite',
    cout: 100,
    entretien: 2,
    rayon: 4,
    service: null,
  },
};

/**
 * Les bâtiments auxquels une règle du jeu fait directement appel.
 * Les nommer ici évite de les écrire en dur dans la simulation : ajouter un
 * bâtiment reste alors un simple ajout de valeurs.
 */
export const BATIMENT_ROUTE: IdentifiantBatiment = 'route';
export const BATIMENT_GRENIER: IdentifiantBatiment = 'grenier';
export const BATIMENT_FERME: IdentifiantBatiment = 'ferme';
/** Éteint les feux dans son rayon (REGLES.md, section 11.1). */
export const BATIMENT_VIGILES: IdentifiantBatiment = 'vigiles';

/** Les bâtiments d'une catégorie, dans l'ordre du catalogue. */
export function batimentsDeLaCategorie(categorie: CategorieBatiment): IdentifiantBatiment[] {
  return IDENTIFIANTS_BATIMENTS.filter((id) => BATIMENTS[id].categorie === categorie);
}

/** Trésor au début d'une partie (REGLES.md, section 2). */
export const TRESOR_DE_DEPART = 1500;

/** Part du coût rendue quand on démolit : 0 %, on ne récupère rien. */
export const PART_REMBOURSEE_A_LA_DEMOLITION = 0;
