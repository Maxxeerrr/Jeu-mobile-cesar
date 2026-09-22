import { describe, expect, it } from 'vitest';

import { TRESOR_DE_DEPART } from '../data/batiments';
import { SERVICES } from '../data/services';
import { compterBatiments } from './carte';
import { creerVilleDeDemonstration } from './demonstration';
import { habitantsDe, niveauDeLaCase, populationTotale } from './maisons';
import { couverturesDesParcelles } from './rayons';
import { passerDesMois } from './temps';

describe('la ville de démonstration', () => {
  it('se construit entièrement, sans un seul refus', () => {
    expect(() => creerVilleDeDemonstration()).not.toThrow();
  });

  it('contient bien ce que le dessin annonce', () => {
    const { carte } = creerVilleDeDemonstration();

    expect(compterBatiments(carte, 'parcelle')).toBe(14);
    expect(compterBatiments(carte, 'route')).toBe(6);
    expect(compterBatiments(carte, 'puits')).toBe(1);
    expect(compterBatiments(carte, 'ferme')).toBe(2);
    expect(compterBatiments(carte, 'grenier')).toBe(1);
    expect(compterBatiments(carte, 'marche')).toBe(1);
    expect(compterBatiments(carte, 'temple')).toBe(1);
    expect(compterBatiments(carte, 'theatre')).toBe(1);
  });

  it('a payé ses bâtiments', () => {
    const ville = creerVilleDeDemonstration();

    expect(ville.tresor).toBeLessThan(TRESOR_DE_DEPART);
    expect(ville.tresor).toBeGreaterThan(0);
  });

  it('dessert ses quatorze parcelles : route et quatre services', () => {
    const ville = creerVilleDeDemonstration();
    const parcelles = couverturesDesParcelles(ville.carte);

    expect(parcelles).toHaveLength(14);

    for (const parcelle of parcelles) {
      expect(parcelle.toucheUneRoute).toBe(true);

      for (const service of SERVICES) {
        expect(parcelle.couverture[service]).toBe(true);
      }
    }
  });

  it('devient un quartier de villas en 6 mois', () => {
    const ville = creerVilleDeDemonstration();

    passerDesMois(ville, 6);

    for (const { x, y } of couverturesDesParcelles(ville.carte)) {
      expect(niveauDeLaCase(ville.carte, x, y)).toBe('villa');
    }

    expect(populationTotale(ville.carte)).toBe(14 * habitantsDe('villa'));
  });

  it('se nourrit sans famine sur deux ans', () => {
    const ville = creerVilleDeDemonstration();

    for (const rapport of passerDesMois(ville, 24)) {
      expect(rapport.bleManquant).toBe(0);
    }

    expect(ville.ble).toBeGreaterThan(0);
    expect(populationTotale(ville.carte)).toBe(14 * habitantsDe('villa'));
    expect(ville.tresor).toBeGreaterThan(TRESOR_DE_DEPART);
  });
});
