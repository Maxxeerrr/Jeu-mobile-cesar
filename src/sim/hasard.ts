/**
 * Le hasard du jeu (REGLES.md, section 11.6).
 *
 * **Tout** tirage au sort passe par une fonction de ce type : elle renvoie un
 * nombre entre 0 (compris) et 1 (non compris). Le jeu lui donne
 * `hasardDuJeu` ; les tests lui donnent des tirages fixés à l'avance, pour
 * que chaque imprévu soit reproductible.
 */
export type Hasard = () => number;

/** Le vrai hasard, celui de la partie. */
export const hasardDuJeu: Hasard = () => Math.random();

/** Un tirage : l'évènement arrive-t-il, avec cette chance (entre 0 et 1) ? */
export function arrive(hasard: Hasard, chance: number): boolean {
  if (chance <= 0) {
    return false;
  }

  return hasard() < chance;
}

/** Un hasard qui ne fait jamais rien arriver : pratique pour les tests. */
export const jamais: Hasard = () => 0.999999;

/** Un hasard qui fait tout arriver : pratique pour les tests. */
export const toujours: Hasard = () => 0;

/**
 * Un hasard qui rejoue des tirages fixés, dans l'ordre, puis ne fait plus
 * rien arriver une fois la liste épuisée.
 */
export function tiragesFixes(tirages: readonly number[]): Hasard {
  let rang = 0;

  return () => {
    const tirage = tirages[rang] ?? 0.999999;

    rang += 1;

    return tirage;
  };
}
