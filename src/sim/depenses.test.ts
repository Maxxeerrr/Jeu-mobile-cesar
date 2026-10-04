import { beforeEach, describe, expect, it } from 'vitest';

import { BATIMENTS, IDENTIFIANTS_BATIMENTS } from '../data/batiments';
import { CENTRE_ESSAI as C, villeDEssai } from './aides-de-test';
import { jamais } from './hasard';
import { lireCase } from './carte';
import {
  changerLeTauxDImpot,
  entretienDuMois,
  estLeMoisDuTribut,
  impotPour,
  moisAvantLeTribut,
  tributEnApproche,
  tributPrevu,
} from './depenses';
import { passerUnMois } from './temps';
import { construire, type Ville } from './ville';

let ville: Ville;

beforeEach(() => {
  ville = villeDEssai();
});

/** Pose une habitation déjà montée au niveau voulu, sans attendre. */
function poserUneVilla(x: number, y: number): void {
  construire(ville, 'parcelle', x, y);
  lireCase(ville.carte, x, y).maison!.niveau = 'villa';
}

describe('entretien mensuel (REGLES.md, 10.1)', () => {
  it('reprend la table de REGLES.md', () => {
    expect(
      Object.fromEntries(IDENTIFIANTS_BATIMENTS.map((id) => [id, BATIMENTS[id].entretien])),
    ).toEqual({
      route: 0,
      parcelle: 0,
      ferme: 2,
      grenier: 3,
      marche: 2,
      puits: 1,
      fontaine: 2,
      thermes: 4,
      temple: 4,
      grandTemple: 9,
      ecole: 3,
      theatre: 5,
      arene: 10,
      petitAutel: 2,
      bassin: 1,
      bains: 9,
      forum: 13,
      odeon: 3,
      vigiles: 2,
    });
  });

  it('additionne l’entretien de tous les bâtiments', () => {
    construire(ville, 'route', C, C);
    construire(ville, 'parcelle', C + 1, C);
    construire(ville, 'temple', C + 2, C);
    construire(ville, 'forum', C + 3, C);

    expect(entretienDuMois(ville)).toBe(4 + 13);
  });

  it('est prélevé chaque mois, même s’il fait passer le trésor sous zéro', () => {
    construire(ville, 'arene', C, C);
    ville.tresor = 3;

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.entretien).toBe(10);
    expect(ville.tresor).toBe(-7);
  });
});

describe('taux d’impôt (REGLES.md, 10.4)', () => {
  it('part du taux normal', () => {
    expect(ville.tauxDImpot).toBe('normal');
  });

  it('bas : 0,5 denier, arrondi vers le bas pour la ville entière', () => {
    expect(impotPour(25, 'bas')).toBe(12);
    expect(impotPour(30, 'bas')).toBe(15);
  });

  it('normal : 1 denier ; haut : 2 deniers', () => {
    expect(impotPour(25, 'normal')).toBe(25);
    expect(impotPour(25, 'haut')).toBe(50);
  });

  it('le changement de taux compte dès le mois suivant', () => {
    poserUneVilla(C, C);
    ville.tresor = 0;
    changerLeTauxDImpot(ville, 'haut');

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.impots).toBe(50);
    expect(ville.tresor).toBe(50);
  });
});

describe('tribut à Rome (REGLES.md, 10.3)', () => {
  it('tombe au mois 12, à partir de l’an 2 seulement', () => {
    expect(estLeMoisDuTribut({ an: 1, mois: 12 })).toBe(false);
    expect(estLeMoisDuTribut({ an: 2, mois: 11 })).toBe(false);
    expect(estLeMoisDuTribut({ an: 2, mois: 12 })).toBe(true);
    expect(estLeMoisDuTribut({ an: 5, mois: 12 })).toBe(true);
  });

  it('vaut 3 deniers par habitant', () => {
    poserUneVilla(C, C);

    expect(tributPrevu(ville)).toBe(75);
  });

  it('compte les mois restants avant l’échéance', () => {
    expect(moisAvantLeTribut({ an: 1, mois: 1 })).toBe(23);
    expect(moisAvantLeTribut({ an: 1, mois: 12 })).toBe(12);
    expect(moisAvantLeTribut({ an: 2, mois: 9 })).toBe(3);
    expect(moisAvantLeTribut({ an: 2, mois: 12 })).toBe(0);
    expect(moisAvantLeTribut({ an: 3, mois: 1 })).toBe(11);
  });

  it('prévient 3 mois avant, pas plus tôt', () => {
    expect(tributEnApproche({ an: 2, mois: 8 })).toBe(false);
    expect(tributEnApproche({ an: 2, mois: 9 })).toBe(true);
    expect(tributEnApproche({ an: 2, mois: 12 })).toBe(true);
    expect(tributEnApproche({ an: 1, mois: 12 })).toBe(false);
  });

  it('est prélevé à l’échéance, sans pénalité si le trésor suffit', () => {
    poserUneVilla(C, C);
    ville.date = { an: 2, mois: 12 };
    ville.tresor = 1000;

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.tribut).toBe(75);
    expect(rapport.tributImpaye).toBe(false);
    // + 25 d'impôt, − 75 de tribut
    expect(ville.tresor).toBe(950);
  });

  it('n’est pas prélevé en an 1', () => {
    poserUneVilla(C, C);
    ville.date = { an: 1, mois: 12 };

    expect(passerUnMois(ville, jamais).tribut).toBe(0);
  });

  it('trésor insuffisant : prélevé quand même, et +20 de mécontentement', () => {
    poserUneVilla(C, C);
    construire(ville, 'puits', C + 1, C);
    ville.date = { an: 2, mois: 12 };
    ville.tresor = 0;

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.tributImpaye).toBe(true);
    // + 25 d'impôt, − 1 d'entretien, − 75 de tribut
    expect(ville.tresor).toBe(-51);
    // +20 pour le tribut, +5 pour le trésor négatif
    expect(ville.mecontentement).toBe(25);
  });
});
