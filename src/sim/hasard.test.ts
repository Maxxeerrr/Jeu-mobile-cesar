import { describe, expect, it } from 'vitest';

import { arrive, hasardDuJeu, jamais, tiragesFixes, toujours } from './hasard';

describe('le hasard (REGLES.md, 11.6)', () => {
  it('un tirage sous la chance fait arriver l’évènement', () => {
    expect(arrive(() => 0.009, 0.01)).toBe(true);
    expect(arrive(() => 0.01, 0.01)).toBe(false);
  });

  it('une chance nulle n’arrive jamais, même avec un tirage à 0', () => {
    expect(arrive(toujours, 0)).toBe(false);
  });

  it('« jamais » et « toujours » font ce qu’ils disent', () => {
    expect(arrive(jamais, 0.99)).toBe(false);
    expect(arrive(toujours, 0.001)).toBe(true);
  });

  it('les tirages fixés sont rejoués dans l’ordre, puis plus rien n’arrive', () => {
    const hasard = tiragesFixes([0, 0.5]);

    expect(hasard()).toBe(0);
    expect(hasard()).toBe(0.5);
    expect(arrive(hasard, 0.99)).toBe(false);
  });

  it('le vrai hasard reste entre 0 et 1', () => {
    for (let i = 0; i < 100; i += 1) {
      const tirage = hasardDuJeu();

      expect(tirage).toBeGreaterThanOrEqual(0);
      expect(tirage).toBeLessThan(1);
    }
  });
});
