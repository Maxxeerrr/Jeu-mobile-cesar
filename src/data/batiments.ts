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
] as const;

export type IdentifiantBatiment = (typeof IDENTIFIANTS_BATIMENTS)[number];

/** Les familles de bâtiments, pour ranger le menu de construction. */
export const CATEGORIES = ['base', 'vivres', 'sante', 'culture'] as const;

export type CategorieBatiment = (typeof CATEGORIES)[number];

export const NOM_DE_LA_CATEGORIE: Record<CategorieBatiment, string> = {
  base: 'Base',
  vivres: 'Vivres',
  sante: 'Santé',
  culture: 'Culture',
};

export interface DefinitionBatiment {
  /** Nom affiché au joueur. */
  readonly nom: string;
  readonly categorie: CategorieBatiment;
  /** Coût en deniers. */
  readonly cout: number;
  /** Rayon d'influence en cases, ou `null` si le bâtiment n'en a pas. */
  readonly rayon: number | null;
  /** Le service que ce bâtiment fournit aux habitations à portée. */
  readonly service: Service | null;
}

export const BATIMENTS: Record<IdentifiantBatiment, DefinitionBatiment> = {
  route: { nom: 'Route', categorie: 'base', cout: 5, rayon: null, service: null },
  parcelle: { nom: 'Maison', categorie: 'base', cout: 10, rayon: null, service: null },

  ferme: { nom: 'Ferme', categorie: 'vivres', cout: 100, rayon: null, service: null },
  grenier: { nom: 'Grenier', categorie: 'vivres', cout: 150, rayon: null, service: null },
  marche: { nom: 'Marché', categorie: 'vivres', cout: 120, rayon: 5, service: 'nourriture' },

  puits: { nom: 'Puits', categorie: 'sante', cout: 40, rayon: 3, service: 'eau' },
  fontaine: { nom: 'Fontaine', categorie: 'sante', cout: 90, rayon: 5, service: 'eau' },
  thermes: { nom: 'Thermes', categorie: 'sante', cout: 180, rayon: 4, service: 'hygiene' },

  temple: { nom: 'Temple', categorie: 'culture', cout: 200, rayon: 5, service: 'religion' },
  grandTemple: {
    nom: 'Grand temple',
    categorie: 'culture',
    cout: 450,
    rayon: 8,
    service: 'religion',
  },
  ecole: { nom: 'École', categorie: 'culture', cout: 160, rayon: 4, service: 'education' },
  theatre: {
    nom: 'Théâtre',
    categorie: 'culture',
    cout: 250,
    rayon: 6,
    service: 'divertissement',
  },
  arene: { nom: 'Arène', categorie: 'culture', cout: 500, rayon: 8, service: 'divertissement' },
};

/**
 * Les bâtiments auxquels une règle du jeu fait directement appel.
 * Les nommer ici évite de les écrire en dur dans la simulation : ajouter un
 * bâtiment reste alors un simple ajout de valeurs.
 */
export const BATIMENT_ROUTE: IdentifiantBatiment = 'route';
export const BATIMENT_GRENIER: IdentifiantBatiment = 'grenier';
export const BATIMENT_FERME: IdentifiantBatiment = 'ferme';

/** Les bâtiments d'une catégorie, dans l'ordre du catalogue. */
export function batimentsDeLaCategorie(categorie: CategorieBatiment): IdentifiantBatiment[] {
  return IDENTIFIANTS_BATIMENTS.filter((id) => BATIMENTS[id].categorie === categorie);
}

/** Trésor au début d'une partie (REGLES.md, section 2). */
export const TRESOR_DE_DEPART = 3000;

/** Part du coût rendue quand on démolit : 0 %, on ne récupère rien. */
export const PART_REMBOURSEE_A_LA_DEMOLITION = 0;
