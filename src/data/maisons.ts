/**
 * Niveaux d'habitation, recopiés de REGLES.md (section 4).
 */

import { type IdentifiantBatiment } from './batiments';
import { type Service } from './services';

/** Du plus bas au plus haut. L'ordre compte : il sert à monter et à descendre. */
export const NIVEAUX_MAISON = ['parcelle', 'tente', 'maison', 'villa', 'domus', 'palais'] as const;

export type NiveauMaison = (typeof NIVEAUX_MAISON)[number];

/** Le niveau le plus bas : celui d'une habitation qui vient d'être posée. */
export const NIVEAU_LE_PLUS_BAS: NiveauMaison = NIVEAUX_MAISON[0];

/** Le bâtiment qui porte une habitation. */
export const BATIMENT_HABITATION: IdentifiantBatiment = 'parcelle';

/**
 * Habitants par niveau.
 * Une parcelle nue n'abrite personne : elle attend une route pour devenir tente.
 */
export const HABITANTS_PAR_NIVEAU: Record<NiveauMaison, number> = {
  parcelle: 0,
  tente: 5,
  maison: 12,
  villa: 25,
  domus: 40,
  palais: 60,
};

/** Le nom à montrer au joueur. */
export const NOM_DU_NIVEAU: Record<NiveauMaison, string> = {
  parcelle: 'Parcelle',
  tente: 'Tente',
  maison: 'Maison',
  villa: 'Villa',
  domus: 'Domus',
  palais: 'Palais',
};

/** Il faut tenir les conditions ce nombre de mois avant de monter d'un niveau. */
export const MOIS_POUR_MONTER_DUN_NIVEAU = 2;

/**
 * Les services exigés par chaque niveau.
 *
 * Les conditions sont **cumulatives** : une villa doit toujours avoir l'eau et
 * la nourriture, en plus de la religion et du divertissement.
 */
export const SERVICES_EXIGES: Record<NiveauMaison, readonly Service[]> = {
  parcelle: [],
  tente: [],
  maison: ['eau', 'nourriture'],
  villa: ['eau', 'nourriture', 'religion', 'divertissement'],
  domus: ['eau', 'nourriture', 'religion', 'divertissement', 'hygiene'],
  palais: ['eau', 'nourriture', 'religion', 'divertissement', 'hygiene', 'education'],
};

/**
 * À partir de la tente, l'habitation doit toucher une route.
 * Là encore c'est cumulatif : une villa sans route redescend.
 */
export const ROUTE_EXIGEE: Record<NiveauMaison, boolean> = {
  parcelle: false,
  tente: true,
  maison: true,
  villa: true,
  domus: true,
  palais: true,
};

/**
 * Une route posée en diagonale ne compte pas comme « touchée » :
 * seuls les quatre côtés comptent (haut, bas, gauche, droite).
 */
export const CONTACT_ROUTE_EN_DIAGONALE = false;
