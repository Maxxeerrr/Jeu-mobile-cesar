/**
 * Valeurs des bâtiments, recopiées de REGLES.md (sections 2 et 3).
 * En V1, tous les bâtiments occupent 1 case.
 */

export const IDENTIFIANTS_BATIMENTS = [
  'route',
  'parcelle',
  'puits',
  'ferme',
  'grenier',
  'marche',
  'temple',
  'theatre',
] as const;

export type IdentifiantBatiment = (typeof IDENTIFIANTS_BATIMENTS)[number];

export interface DefinitionBatiment {
  /** Nom affiché au joueur. */
  readonly nom: string;
  /** Coût en deniers. */
  readonly cout: number;
  /** Rayon d'influence en cases, ou `null` si le bâtiment n'en a pas. */
  readonly rayon: number | null;
}

export const BATIMENTS: Record<IdentifiantBatiment, DefinitionBatiment> = {
  route: { nom: 'Route', cout: 5, rayon: null },
  parcelle: { nom: "Parcelle d'habitation", cout: 10, rayon: null },
  puits: { nom: 'Puits', cout: 40, rayon: 3 },
  ferme: { nom: 'Ferme de blé', cout: 100, rayon: null },
  grenier: { nom: 'Grenier', cout: 150, rayon: null },
  marche: { nom: 'Marché', cout: 120, rayon: 5 },
  temple: { nom: 'Temple', cout: 200, rayon: 5 },
  theatre: { nom: 'Théâtre', cout: 250, rayon: 6 },
};

/**
 * Les bâtiments auxquels une règle du jeu fait directement appel.
 * Les nommer ici évite de les écrire en dur dans la simulation : ajouter un
 * bâtiment reste alors un simple ajout de valeurs.
 */
export const BATIMENT_ROUTE: IdentifiantBatiment = 'route';
export const BATIMENT_GRENIER: IdentifiantBatiment = 'grenier';
export const BATIMENT_FERME: IdentifiantBatiment = 'ferme';

/** Trésor au début d'une partie (REGLES.md, section 2). */
export const TRESOR_DE_DEPART = 3000;

/** Part du coût rendue quand on démolit : 0 %, on ne récupère rien. */
export const PART_REMBOURSEE_A_LA_DEMOLITION = 0;
