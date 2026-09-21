import { describe, expect, it } from 'vitest';

import { lireCase } from '../sim/carte';
import { maisonsDeLaVille, population } from '../sim/maisons';
import { compterBatiments, passerUnMois } from '../sim/temps';
import { creerVilleDeTest } from './villeDeTest';

/**
 * La ville de test est écrite avec des coordonnées en dur. Si le dessin de la
 * carte change dans `src/data/carte.ts`, un bâtiment peut tomber dans la
 * rivière ou sur un rocher — et la construction serait refusée en silence.
 * Ces tests le font remarquer tout de suite.
 */
describe('ville de test', () => {
  it('a posé tous ses bâtiments : aucun refus silencieux', () => {
    const ville = creerVilleDeTest();

    expect(compterBatiments(ville, 'route')).toBe(7);
    expect(compterBatiments(ville, 'parcelle')).toBe(14);
    expect(compterBatiments(ville, 'puits')).toBe(1);
    expect(compterBatiments(ville, 'marche')).toBe(1);
    expect(compterBatiments(ville, 'temple')).toBe(1);
    expect(compterBatiments(ville, 'theatre')).toBe(1);
    expect(compterBatiments(ville, 'ferme')).toBe(2);
    expect(compterBatiments(ville, 'grenier')).toBe(1);
  });

  it('démarre avec 14 habitations, toutes encore nues', () => {
    const ville = creerVilleDeTest();

    expect(maisonsDeLaVille(ville)).toHaveLength(14);
    expect(population(ville)).toBe(0);
  });

  it('ne laisse rien à défaire : la ville de départ n’est pas une action du joueur', () => {
    expect(creerVilleDeTest().historique).toEqual([]);
  });

  it('a encore de l’argent pour jouer', () => {
    expect(creerVilleDeTest().tresor).toBeGreaterThan(1000);
  });

  it('voit ses habitations évoluer au fil des mois : il y a quelque chose à regarder', () => {
    const ville = creerVilleDeTest();

    for (let i = 0; i < 2; i += 1) {
      passerUnMois(ville);
    }

    expect(population(ville)).toBeGreaterThan(0);

    for (let i = 0; i < 10; i += 1) {
      passerUnMois(ville);
    }

    // Au bout d'un an, au moins une habitation doit avoir dépassé la tente.
    const niveaux = maisonsDeLaVille(ville).map(({ etat }) => etat.niveau);

    expect(niveaux).toContain('villa');
  });

  it('garde la rivière et les rochers intacts sous la ville', () => {
    const ville = creerVilleDeTest();

    // Aucun bâtiment ne doit se trouver ailleurs que sur de l'herbe.
    const mauvaises = ville.carte.cases.filter((c) => c.batiment !== null && c.terrain !== 'herbe');

    expect(mauvaises).toEqual([]);
    expect(lireCase(ville.carte, 4, 16).terrain).toBe('eau');
  });
});
