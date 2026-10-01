import { beforeEach, describe, expect, it } from 'vitest';

import { HABITANTS_PAR_NIVEAU, MOIS_POUR_MONTER_DUN_NIVEAU } from '../data/maisons';
import { CENTRE_ESSAI as C, villeDEssai } from './aides-de-test';
import { lireCase } from './carte';
import {
  diagnosticDeLaMaison,
  fairEvoluerLesMaisons,
  habitantsDe,
  maisonsDeLaVille,
  niveauAtteignable,
  population,
  toucheUneRoute,
} from './maisons';
import { construire, demolir, type Ville } from './ville';

let ville: Ville;

/** Le niveau de l'habitation posée en (x, y). */
function niveau(x: number, y: number): string {
  return lireCase(ville.carte, x, y).maison!.niveau;
}

/** Fait passer plusieurs mois d'évolution d'affilée. */
function passerDesMois(nombre: number): void {
  for (let i = 0; i < nombre; i += 1) {
    fairEvoluerLesMaisons(ville);
  }
}

/** Pose tout ce qu'il faut pour qu'une habitation en (C, C) puisse devenir villa. */
function poserTousLesServices(): void {
  construire(ville, 'route', C, C - 1);
  construire(ville, 'puits', C + 1, C);
  construire(ville, 'marche', C + 2, C);
  construire(ville, 'temple', C + 3, C);
  construire(ville, 'theatre', C + 4, C);
}

beforeEach(() => {
  ville = villeDEssai();
});

describe('toucher une route', () => {
  it('compte les quatre côtés', () => {
    for (const [dx, dy] of [
      [0, -1],
      [0, 1],
      [-1, 0],
      [1, 0],
    ]) {
      ville = villeDEssai();
      construire(ville, 'route', C + dx!, C + dy!);

      expect(toucheUneRoute(ville, C, C)).toBe(true);
    }
  });

  it('ne compte pas une route posée en diagonale', () => {
    construire(ville, 'route', C + 1, C + 1);

    expect(toucheUneRoute(ville, C, C)).toBe(false);
  });

  it('ne compte pas une route à deux cases', () => {
    construire(ville, 'route', C + 2, C);

    expect(toucheUneRoute(ville, C, C)).toBe(false);
  });

  it('ne confond pas la route avec un autre bâtiment', () => {
    construire(ville, 'temple', C, C - 1);

    expect(toucheUneRoute(ville, C, C)).toBe(false);
  });
});

describe('niveau atteignable', () => {
  it('reste une parcelle sans route', () => {
    expect(niveauAtteignable(ville, C, C)).toBe('parcelle');
  });

  it('atteint la tente avec une route seule', () => {
    construire(ville, 'route', C, C - 1);

    expect(niveauAtteignable(ville, C, C)).toBe('tente');
  });

  it('atteint la maison avec route + eau + nourriture', () => {
    construire(ville, 'route', C, C - 1);
    construire(ville, 'puits', C + 1, C);
    construire(ville, 'marche', C + 2, C);

    expect(niveauAtteignable(ville, C, C)).toBe('maison');
  });

  it('atteint la villa avec les quatre services', () => {
    poserTousLesServices();

    expect(niveauAtteignable(ville, C, C)).toBe('villa');
  });

  it('retombe à la tente si la nourriture manque', () => {
    poserTousLesServices();
    demolir(ville, C + 2, C);

    expect(niveauAtteignable(ville, C, C)).toBe('tente');
  });

  it('retombe à la parcelle sans route, même avec tous les services', () => {
    poserTousLesServices();
    demolir(ville, C, C - 1);

    expect(niveauAtteignable(ville, C, C)).toBe('parcelle');
  });
});

describe('montée d’un niveau', () => {
  beforeEach(() => {
    construire(ville, 'parcelle', C, C);
  });

  it('commence en parcelle, sans habitant', () => {
    expect(niveau(C, C)).toBe('parcelle');
    expect(population(ville)).toBe(0);
  });

  it(`met ${MOIS_POUR_MONTER_DUN_NIVEAU} mois à devenir une tente`, () => {
    construire(ville, 'route', C, C - 1);

    passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU - 1);
    expect(niveau(C, C)).toBe('parcelle');

    passerDesMois(1);
    expect(niveau(C, C)).toBe('tente');
  });

  it('ne monte que d’un seul niveau à la fois', () => {
    poserTousLesServices();

    passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU);
    expect(niveau(C, C)).toBe('tente');

    passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU);
    expect(niveau(C, C)).toBe('maison');

    passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU);
    expect(niveau(C, C)).toBe('villa');
  });

  it('ne monte plus une fois au sommet', () => {
    poserTousLesServices();
    passerDesMois(20);

    expect(niveau(C, C)).toBe('villa');
  });

  it('remet le compteur à zéro si les conditions sont perdues en route', () => {
    construire(ville, 'route', C, C - 1);
    passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU - 1);

    demolir(ville, C, C - 1);
    passerDesMois(1);
    expect(niveau(C, C)).toBe('parcelle');

    // On remet la route : il faut de nouveau attendre le délai complet.
    construire(ville, 'route', C, C - 1);
    passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU - 1);
    expect(niveau(C, C)).toBe('parcelle');

    passerDesMois(1);
    expect(niveau(C, C)).toBe('tente');
  });
});

describe('descente', () => {
  beforeEach(() => {
    construire(ville, 'parcelle', C, C);
    poserTousLesServices();
    passerDesMois(3 * MOIS_POUR_MONTER_DUN_NIVEAU);
  });

  it('part bien d’une villa', () => {
    expect(niveau(C, C)).toBe('villa');
  });

  it('descend dès le mois suivant, sans sursis', () => {
    demolir(ville, C + 3, C); // le temple

    passerDesMois(1);

    expect(niveau(C, C)).toBe('maison');
  });

  it('descend de plusieurs niveaux d’un coup si tout disparaît', () => {
    demolir(ville, C + 1, C); // le puits
    demolir(ville, C + 2, C); // le marché

    passerDesMois(1);

    expect(niveau(C, C)).toBe('tente');
  });

  it('retombe en parcelle si la route disparaît', () => {
    demolir(ville, C, C - 1);

    passerDesMois(1);

    expect(niveau(C, C)).toBe('parcelle');
  });

  it('peut remonter ensuite, après le délai', () => {
    demolir(ville, C + 3, C);
    passerDesMois(1);
    expect(niveau(C, C)).toBe('maison');

    construire(ville, 'temple', C + 3, C);
    passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU);

    expect(niveau(C, C)).toBe('villa');
  });
});

describe('population', () => {
  it('vaut zéro sur une ville vide', () => {
    expect(population(ville)).toBe(0);
  });

  it('suit les habitants de chaque niveau (REGLES.md)', () => {
    expect(HABITANTS_PAR_NIVEAU).toEqual({
      parcelle: 0,
      tente: 5,
      maison: 12,
      villa: 25,
      domus: 40,
      palais: 60,
    });
  });

  it('additionne toutes les habitations', () => {
    construire(ville, 'route', C, C - 1);
    construire(ville, 'parcelle', C - 1, C - 1);
    construire(ville, 'parcelle', C + 1, C - 1);
    passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU);

    // Deux tentes de 5 habitants.
    expect(population(ville)).toBe(10);
  });

  it('compte une villa pour 25', () => {
    construire(ville, 'parcelle', C, C);
    poserTousLesServices();
    passerDesMois(3 * MOIS_POUR_MONTER_DUN_NIVEAU);

    expect(population(ville)).toBe(25);
  });

  it('retombe quand une habitation est démolie', () => {
    construire(ville, 'route', C, C - 1);
    construire(ville, 'parcelle', C, C);
    passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU);
    expect(population(ville)).toBe(5);

    demolir(ville, C, C);

    expect(population(ville)).toBe(0);
    expect(maisonsDeLaVille(ville)).toEqual([]);
  });

  it('ne compte pas les bâtiments qui ne sont pas des habitations', () => {
    construire(ville, 'temple', C, C);

    expect(maisonsDeLaVille(ville)).toEqual([]);
    expect(population(ville)).toBe(0);
  });
});

describe('habitants d’une habitation', () => {
  it('donne le nombre du niveau', () => {
    expect(habitantsDe({ niveau: 'tente', moisDePatience: 0 })).toBe(5);
    expect(habitantsDe({ niveau: 'villa', moisDePatience: 0 })).toBe(25);
  });
});

describe('position des habitations', () => {
  it('donne les bonnes coordonnées, sans confondre x et y', () => {
    construire(ville, 'parcelle', 3, 9);

    expect(maisonsDeLaVille(ville).map(({ x, y }) => [x, y])).toEqual([[3, 9]]);
  });
});

describe('les niveaux ajoutés : domus et palais', () => {
  /** Tout ce qu'il faut pour un palais, serré autour de (C, C). */
  function poserToutPourUnPalais(): void {
    construire(ville, 'route', C, C - 1);
    construire(ville, 'puits', C + 1, C);
    construire(ville, 'marche', C + 2, C);
    construire(ville, 'temple', C + 3, C);
    construire(ville, 'theatre', C + 4, C);
    construire(ville, 'thermes', C - 1, C);
    construire(ville, 'ecole', C - 2, C);
  }

  beforeEach(() => {
    construire(ville, 'parcelle', C, C);
  });

  it('s’arrête à la villa sans thermes', () => {
    construire(ville, 'route', C, C - 1);
    construire(ville, 'puits', C + 1, C);
    construire(ville, 'marche', C + 2, C);
    construire(ville, 'temple', C + 3, C);
    construire(ville, 'theatre', C + 4, C);

    passerDesMois(20);

    expect(niveau(C, C)).toBe('villa');
  });

  it('atteint la domus avec les thermes', () => {
    poserToutPourUnPalais();
    demolir(ville, C - 2, C); // on retire l'école

    passerDesMois(20);

    expect(niveau(C, C)).toBe('domus');
  });

  it('atteint le palais avec l’école en plus', () => {
    poserToutPourUnPalais();

    passerDesMois(20);

    expect(niveau(C, C)).toBe('palais');
    expect(population(ville)).toBe(60);
  });

  it('monte un niveau à la fois, jusqu’en haut', () => {
    poserToutPourUnPalais();

    const attendus = ['tente', 'maison', 'villa', 'domus', 'palais'];

    for (const attendu of attendus) {
      passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU);
      expect(niveau(C, C)).toBe(attendu);
    }
  });

  it('un palais privé de thermes retombe en villa, pas en domus', () => {
    poserToutPourUnPalais();
    passerDesMois(20);
    expect(niveau(C, C)).toBe('palais');

    demolir(ville, C - 1, C); // les thermes

    passerDesMois(1);

    // Sans hygiène, ni la domus ni le palais ne tiennent : on redescend
    // directement au plus haut niveau tenable.
    expect(niveau(C, C)).toBe('villa');
  });

  it('une fontaine remplace le puits pour tenir le palais', () => {
    poserToutPourUnPalais();
    passerDesMois(20);

    demolir(ville, C + 1, C); // le puits
    construire(ville, 'fontaine', C + 1, C);

    passerDesMois(2);

    expect(niveau(C, C)).toBe('palais');
  });
});

describe('diagnostic d\'une habitation', () => {
  it('ne répond rien sur une case sans habitation', () => {
    expect(diagnosticDeLaMaison(ville, C, C)).toBeNull();

    construire(ville, 'route', C, C);

    expect(diagnosticDeLaMaison(ville, C, C)).toBeNull();
  });

  it('ne répond rien hors de la carte', () => {
    expect(diagnosticDeLaMaison(ville, -1, 0)).toBeNull();
  });

  it('dit qu\'une parcelle sans route a besoin d\'une route pour devenir tente', () => {
    construire(ville, 'parcelle', C, C);

    const diagnostic = diagnosticDeLaMaison(ville, C, C)!;

    expect(diagnostic.niveau).toBe('parcelle');
    expect(diagnostic.niveauSuivant).toBe('tente');
    expect(diagnostic.routeExigee).toBe(true);
    expect(diagnostic.toucheUneRoute).toBe(false);
    expect(diagnostic.pretePourMonter).toBe(false);
    expect(diagnostic.moisAvantMontee).toBe(0);
  });

  it('compte les mois restants une fois les conditions réunies', () => {
    construire(ville, 'parcelle', C, C);
    construire(ville, 'route', C, C - 1);

    expect(diagnosticDeLaMaison(ville, C, C)!.pretePourMonter).toBe(true);
    expect(diagnosticDeLaMaison(ville, C, C)!.moisAvantMontee).toBe(MOIS_POUR_MONTER_DUN_NIVEAU);

    fairEvoluerLesMaisons(ville);

    expect(diagnosticDeLaMaison(ville, C, C)!.moisAvantMontee).toBe(
      MOIS_POUR_MONTER_DUN_NIVEAU - 1,
    );
  });

  it('liste les services du niveau suivant, présents ou manquants', () => {
    construire(ville, 'parcelle', C, C);
    construire(ville, 'route', C, C - 1);
    passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU);
    construire(ville, 'puits', C + 1, C);

    const diagnostic = diagnosticDeLaMaison(ville, C, C)!;

    expect(diagnostic.niveau).toBe('tente');
    expect(diagnostic.niveauSuivant).toBe('maison');
    expect(diagnostic.besoins).toEqual([
      { service: 'eau', couvert: true, arreteParLeGrenier: false },
      { service: 'nourriture', couvert: false, arreteParLeGrenier: false },
    ]);
    expect(diagnostic.pretePourMonter).toBe(false);
  });

  it('distingue « pas de marché » de « marché arrêté par un grenier vide »', () => {
    construire(ville, 'parcelle', C, C);
    construire(ville, 'route', C, C - 1);
    passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU);
    construire(ville, 'marche', C + 2, C);

    expect(diagnosticDeLaMaison(ville, C, C)!.besoins[1]).toEqual({
      service: 'nourriture',
      couvert: true,
      arreteParLeGrenier: false,
    });

    ville.ble = 0;

    expect(diagnosticDeLaMaison(ville, C, C)!.besoins[1]).toEqual({
      service: 'nourriture',
      couvert: false,
      arreteParLeGrenier: true,
    });
  });

  it('annonce qu\'une habitation va redescendre quand un service disparaît', () => {
    poserTousLesServices();
    construire(ville, 'parcelle', C, C);
    passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU * 3);

    expect(niveau(C, C)).toBe('villa');
    expect(diagnosticDeLaMaison(ville, C, C)!.vaRedescendre).toBe(false);

    demolir(ville, C + 1, C);

    expect(diagnosticDeLaMaison(ville, C, C)!.vaRedescendre).toBe(true);
  });

  it('ne propose plus de niveau suivant au niveau maximum', () => {
    construire(ville, 'parcelle', C, C);
    lireCase(ville.carte, C, C).maison!.niveau = 'palais';

    const diagnostic = diagnosticDeLaMaison(ville, C, C)!;

    expect(diagnostic.niveauSuivant).toBeNull();
    expect(diagnostic.besoins).toEqual([]);
    expect(diagnostic.pretePourMonter).toBe(false);
  });

  it('donne les habitants du niveau actuel', () => {
    construire(ville, 'parcelle', C, C);
    construire(ville, 'route', C, C - 1);
    passerDesMois(MOIS_POUR_MONTER_DUN_NIVEAU);

    expect(diagnosticDeLaMaison(ville, C, C)!.habitants).toBe(HABITANTS_PAR_NIVEAU.tente);
  });
});
