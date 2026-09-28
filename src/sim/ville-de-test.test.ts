import { describe, expect, it } from 'vitest';

import { BATIMENTS, TRESOR_DE_DEPART } from '../data/batiments';
import { DESSIN_VILLE_DE_TEST, ORIGINE_VILLE_DE_TEST, SYMBOLE_BATIMENT } from '../data/ville-de-test';
import { lireCase } from './carte';
import { niveauDeLaCase, populationTotale } from './maisons';
import { passerDesMois } from './temps';
import { creerVilleDeTest } from './ville-de-test';

/** Le prix total du dessin, bâtiment par bâtiment. */
function coutDuDessin(): number {
  let total = 0;

  for (const ligne of DESSIN_VILLE_DE_TEST) {
    for (const symbole of ligne) {
      const batiment = SYMBOLE_BATIMENT[symbole];

      if (batiment) {
        total += BATIMENTS[batiment].cout;
      }
    }
  }

  return total;
}

/** Coordonnées sur la carte d'une case du dessin. */
function surLaCarte(dx: number, dy: number): { x: number; y: number } {
  return { x: ORIGINE_VILLE_DE_TEST.x + dx, y: ORIGINE_VILLE_DE_TEST.y + dy };
}

describe('la ville de test', () => {
  it('se construit sans aucun refus et paie chaque bâtiment', () => {
    const ville = creerVilleDeTest();

    expect(ville.tresor).toBe(TRESOR_DE_DEPART - coutDuDessin());
    expect(ville.tresor).toBeGreaterThan(0);
  });

  it('pose chaque bâtiment du dessin à sa place', () => {
    const ville = creerVilleDeTest();

    DESSIN_VILLE_DE_TEST.forEach((ligne, dy) => {
      [...ligne].forEach((symbole, dx) => {
        const { x, y } = surLaCarte(dx, dy);

        expect(lireCase(ville.carte, x, y).batiment).toBe(SYMBOLE_BATIMENT[symbole]);
      });
    });
  });

  it('démarre au premier jour, sans habitants', () => {
    const ville = creerVilleDeTest();

    expect(ville.date).toEqual({ annee: 1, mois: 1 });
    expect(populationTotale(ville.carte)).toBe(0);
  });

  it('montre trois niveaux de maison au bout d’un an', () => {
    const ville = creerVilleDeTest();

    passerDesMois(ville, 12);

    const niveauEn = (dx: number, dy: number) => {
      const { x, y } = surLaCarte(dx, dy);

      return niveauDeLaCase(ville.carte, x, y);
    };

    // À gauche, tous les services : villa.
    expect(niveauEn(1, 1)).toBe('villa');
    // Au milieu, eau et nourriture seulement : maison.
    expect(niveauEn(8, 1)).toBe('maison');
    // À droite, rien que la route : tente.
    expect(niveauEn(14, 1)).toBe('tente');
    expect(populationTotale(ville.carte)).toBeGreaterThan(0);
  });

  it('ne manque pas de blé pendant sa première année', () => {
    const ville = creerVilleDeTest();
    const rapports = passerDesMois(ville, 12);

    for (const rapport of rapports) {
      expect(rapport.bleManquant).toBe(0);
    }
  });
});
