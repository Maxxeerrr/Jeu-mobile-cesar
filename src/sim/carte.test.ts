import { describe, expect, it } from 'vitest';

import { HAUTEUR_CARTE, LARGEUR_CARTE, TERRAIN_CONSTRUCTIBLE } from '../data/carte';
import {
  CoordonneesHorsCarte,
  creerCarteDeDepart,
  creerCarteDepuisDessin,
  estDansLaCarte,
  lireCase,
  lireTerrain,
} from './carte';

describe('taille de la carte', () => {
  it('fait 32 × 32 cases, comme dans REGLES.md', () => {
    const carte = creerCarteDeDepart();

    expect(carte.largeur).toBe(LARGEUR_CARTE);
    expect(carte.hauteur).toBe(HAUTEUR_CARTE);
    expect(carte.largeur).toBe(32);
    expect(carte.hauteur).toBe(32);
  });

  it('contient une case par position, soit 1024', () => {
    const carte = creerCarteDeDepart();

    expect(carte.cases).toHaveLength(32 * 32);
  });
});

describe('lecture d’une case', () => {
  // Petite carte de 3 × 2 pour que chaque case soit vérifiable à l'œil :
  //   .~#
  //   #.~
  const petiteCarte = () => creerCarteDepuisDessin(['.~#', '#.~']);

  it('lit le bon terrain à chaque position', () => {
    const carte = petiteCarte();

    expect(lireTerrain(carte, 0, 0)).toBe('herbe');
    expect(lireTerrain(carte, 1, 0)).toBe('eau');
    expect(lireTerrain(carte, 2, 0)).toBe('rocher');
    expect(lireTerrain(carte, 0, 1)).toBe('rocher');
    expect(lireTerrain(carte, 1, 1)).toBe('herbe');
    expect(lireTerrain(carte, 2, 1)).toBe('eau');
  });

  it('ne confond pas x et y', () => {
    // (2, 0) est un rocher, (0, 1) aussi, mais (0, 2) n'existe pas :
    // c'est ce qui trahirait une inversion.
    const carte = petiteCarte();

    expect(lireTerrain(carte, 2, 0)).toBe('rocher');
    expect(() => lireTerrain(carte, 0, 2)).toThrow(CoordonneesHorsCarte);
  });

  it('rend une case sans bâtiment au départ', () => {
    const carte = creerCarteDeDepart();

    expect(lireCase(carte, 0, 0).batiment).toBeNull();
    expect(carte.cases.every((c) => c.batiment === null)).toBe(true);
  });
});

describe('coordonnées hors carte', () => {
  it('accepte les quatre coins', () => {
    const carte = creerCarteDeDepart();

    expect(estDansLaCarte(carte, 0, 0)).toBe(true);
    expect(estDansLaCarte(carte, 31, 0)).toBe(true);
    expect(estDansLaCarte(carte, 0, 31)).toBe(true);
    expect(estDansLaCarte(carte, 31, 31)).toBe(true);
  });

  it('refuse une case juste en dehors de chaque bord', () => {
    const carte = creerCarteDeDepart();

    expect(estDansLaCarte(carte, -1, 0)).toBe(false);
    expect(estDansLaCarte(carte, 0, -1)).toBe(false);
    expect(estDansLaCarte(carte, 32, 0)).toBe(false);
    expect(estDansLaCarte(carte, 0, 32)).toBe(false);
  });

  it('refuse les coordonnées qui ne sont pas des nombres entiers', () => {
    const carte = creerCarteDeDepart();

    expect(estDansLaCarte(carte, 1.5, 0)).toBe(false);
    expect(estDansLaCarte(carte, 0, Number.NaN)).toBe(false);
  });

  it('lireCase lève une erreur claire en dehors de la carte', () => {
    const carte = creerCarteDeDepart();

    expect(() => lireCase(carte, 32, 0)).toThrow(CoordonneesHorsCarte);
    expect(() => lireCase(carte, -1, 5)).toThrow('La case (-1, 5) est en dehors de la carte.');
  });
});

describe('carte de départ', () => {
  it('est toujours la même (elle est fixe)', () => {
    const premiere = creerCarteDeDepart();
    const seconde = creerCarteDeDepart();

    expect(seconde.cases.map((c) => c.terrain)).toEqual(premiere.cases.map((c) => c.terrain));
  });

  it('donne deux cartes indépendantes : modifier l’une ne touche pas l’autre', () => {
    const premiere = creerCarteDeDepart();
    const seconde = creerCarteDeDepart();

    lireCase(premiere, 20, 20).batiment = 'route';

    expect(lireCase(seconde, 20, 20).batiment).toBeNull();
  });

  it('contient les trois terrains, dont une rivière qui traverse de haut en bas', () => {
    const carte = creerCarteDeDepart();
    const terrains = new Set(carte.cases.map((c) => c.terrain));

    expect(terrains).toEqual(new Set(['herbe', 'eau', 'rocher']));

    for (let y = 0; y < carte.hauteur; y += 1) {
      const rangee = Array.from({ length: carte.largeur }, (_, x) => lireTerrain(carte, x, y));

      expect(rangee, `la rangée ${y} n'a pas d'eau : la rivière ne traverse pas`).toContain('eau');
    }
  });

  it('laisse de la place à bâtir des deux côtés de la rivière', () => {
    const carte = creerCarteDeDepart();

    for (let y = 0; y < carte.hauteur; y += 1) {
      const rangee = Array.from({ length: carte.largeur }, (_, x) => lireTerrain(carte, x, y));
      const premiereEau = rangee.indexOf('eau');
      const derniereEau = rangee.lastIndexOf('eau');

      expect(rangee.slice(0, premiereEau), `rangée ${y}, rive gauche`).toContain('herbe');
      expect(rangee.slice(derniereEau + 1), `rangée ${y}, rive droite`).toContain('herbe');
    }
  });
});

describe('dessin de carte', () => {
  it('refuse un dessin vide', () => {
    expect(() => creerCarteDepuisDessin([])).toThrow('vide');
  });

  it('refuse des lignes de longueurs différentes', () => {
    expect(() => creerCarteDepuisDessin(['...', '..'])).toThrow('même longueur');
  });

  it('refuse un symbole inconnu', () => {
    expect(() => creerCarteDepuisDessin(['..X'])).toThrow('Symbole inconnu');
  });
});

describe('terrains', () => {
  it('seule l’herbe est constructible', () => {
    expect(TERRAIN_CONSTRUCTIBLE.herbe).toBe(true);
    expect(TERRAIN_CONSTRUCTIBLE.eau).toBe(false);
    expect(TERRAIN_CONSTRUCTIBLE.rocher).toBe(false);
  });
});
