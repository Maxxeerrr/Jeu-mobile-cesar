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
  /** Nom court, pour les boutons d'un écran de téléphone. */
  readonly nomCourt: string;
  /** Coût en deniers. */
  readonly cout: number;
  /** Rayon d'influence en cases, ou `null` si le bâtiment n'en a pas. */
  readonly rayon: number | null;
}

export const BATIMENTS: Record<IdentifiantBatiment, DefinitionBatiment> = {
  route: { nom: 'Route', nomCourt: 'Route', cout: 5, rayon: null },
  parcelle: { nom: "Parcelle d'habitation", nomCourt: 'Parcelle', cout: 10, rayon: null },
  puits: { nom: 'Puits', nomCourt: 'Puits', cout: 40, rayon: 3 },
  ferme: { nom: 'Ferme de blé', nomCourt: 'Ferme', cout: 100, rayon: null },
  grenier: { nom: 'Grenier', nomCourt: 'Grenier', cout: 150, rayon: null },
  marche: { nom: 'Marché', nomCourt: 'Marché', cout: 120, rayon: 5 },
  temple: { nom: 'Temple', nomCourt: 'Temple', cout: 200, rayon: 5 },
  theatre: { nom: 'Théâtre', nomCourt: 'Théâtre', cout: 250, rayon: 6 },
};

/** Trésor au début d'une partie (REGLES.md, section 2). */
export const TRESOR_DE_DEPART = 3000;

/** Part du coût rendue quand on démolit : 0 %, on ne récupère rien. */
export const PART_REMBOURSEE_A_LA_DEMOLITION = 0;

/** Nombre d'actions qu'on peut défaire d'affilée avec le bouton « Défaire ». */
export const ACTIONS_MEMORISEES = 50;
