/**
 * Valeurs de l'économie, recopiées de REGLES.md (sections 2 et 5).
 * Tout se compte par mois.
 */

/** Deniers rentrés chaque mois pour chaque habitant. */
export const IMPOT_PAR_HABITANT = 1;

/** Blé récolté chaque mois par une ferme. */
export const PRODUCTION_PAR_FERME = 20;

/** Blé que peut garder **un** grenier. Sans grenier, la récolte est perdue. */
export const CAPACITE_PAR_GRENIER = 400;

/** Une unité de blé nourrit 10 habitants (arrondi à l'unité supérieure). */
export const HABITANTS_PAR_UNITE_DE_BLE = 10;

/** Blé en réserve au début d'une partie. */
export const BLE_DE_DEPART = 0;
