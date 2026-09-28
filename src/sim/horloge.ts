import { DUREE_DU_MOIS_EN_SECONDES } from '../data/temps';

/**
 * L'horloge du jeu : elle transforme le temps réel qui passe en mois de jeu.
 *
 * L'affichage lui dit « 16 millisecondes se sont écoulées » à chaque image ;
 * elle garde le reste de côté et répond combien de mois il faut faire passer.
 */
export interface Horloge {
  /** Temps réel accumulé depuis le dernier mois, en millisecondes. */
  msAccumulees: number;
}

/** La durée d'un mois en millisecondes (REGLES.md section 6). */
export const DUREE_DU_MOIS_EN_MS = DUREE_DU_MOIS_EN_SECONDES * 1000;

/** Une horloge neuve, au tout début d'un mois. */
export function creerHorloge(): Horloge {
  return { msAccumulees: 0 };
}

/**
 * Ajoute du temps réel à l'horloge et renvoie le nombre de mois écoulés
 * (souvent 0, parfois 1, plusieurs si le jeu a été figé longtemps).
 * Un temps négatif ou invalide est ignoré.
 */
export function avancerHorloge(
  horloge: Horloge,
  ms: number,
  dureeDuMoisEnMs: number = DUREE_DU_MOIS_EN_MS,
): number {
  if (!Number.isFinite(ms) || ms <= 0) {
    return 0;
  }

  horloge.msAccumulees += ms;

  const mois = Math.floor(horloge.msAccumulees / dureeDuMoisEnMs);

  horloge.msAccumulees -= mois * dureeDuMoisEnMs;

  return mois;
}
