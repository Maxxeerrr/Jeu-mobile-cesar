import { describe, expect, it } from 'vitest';

import { DUREE_DU_MOIS_EN_SECONDES } from '../data/temps';
import { avancerHorloge, creerHorloge, DUREE_DU_MOIS_EN_MS } from './horloge';

describe("l'horloge", () => {
  it('dure 5 secondes par mois, comme dans REGLES.md', () => {
    expect(DUREE_DU_MOIS_EN_SECONDES).toBe(5);
    expect(DUREE_DU_MOIS_EN_MS).toBe(5000);
  });

  it("ne fait passer aucun mois tant que la durée n'est pas atteinte", () => {
    const horloge = creerHorloge();

    expect(avancerHorloge(horloge, 4999)).toBe(0);
    expect(horloge.msAccumulees).toBe(4999);
  });

  it('fait passer un mois pile à 5 secondes', () => {
    const horloge = creerHorloge();

    expect(avancerHorloge(horloge, 5000)).toBe(1);
    expect(horloge.msAccumulees).toBe(0);
  });

  it('additionne les petits morceaux de temps (une image après l’autre)', () => {
    const horloge = creerHorloge();
    let mois = 0;

    // 60 images par seconde pendant 10 secondes.
    for (let image = 0; image < 600; image += 1) {
      mois += avancerHorloge(horloge, 1000 / 60);
    }

    expect(mois).toBe(2);
  });

  it('garde le reste pour le mois suivant', () => {
    const horloge = creerHorloge();

    expect(avancerHorloge(horloge, 7000)).toBe(1);
    expect(horloge.msAccumulees).toBe(2000);
    expect(avancerHorloge(horloge, 3000)).toBe(1);
    expect(horloge.msAccumulees).toBe(0);
  });

  it('rattrape plusieurs mois d’un coup si le jeu a été figé', () => {
    const horloge = creerHorloge();

    expect(avancerHorloge(horloge, 16000)).toBe(3);
    expect(horloge.msAccumulees).toBe(1000);
  });

  it('ignore un temps négatif ou invalide', () => {
    const horloge = creerHorloge();

    expect(avancerHorloge(horloge, -100)).toBe(0);
    expect(avancerHorloge(horloge, Number.NaN)).toBe(0);
    expect(horloge.msAccumulees).toBe(0);
  });

  it('accepte une autre durée de mois', () => {
    const horloge = creerHorloge();

    expect(avancerHorloge(horloge, 2500, 2500)).toBe(1);
  });
});
