import { beforeEach, describe, expect, it } from 'vitest';

import { CENTRE_ESSAI as C, villeDEssai } from './aides-de-test';
import { jamais } from './hasard';
import { lireCase } from './carte';
import { population } from './maisons';
import {
  ciblesDeLEmeute,
  compterLaFamine,
  declencherLEmeute,
  habitationsSansEau,
  mettreAJourLeMecontentement,
  refusDeLImpot,
  variationDuMecontentement,
} from './mecontentement';
import { estVaincueParLaDette, passerUnMois } from './temps';
import { annulerLaDerniereAction, construire, type Ville } from './ville';

let ville: Ville;

const CALME = { famine: false, tributImpaye: false };

beforeEach(() => {
  ville = villeDEssai();
});

/** Pose une rangée de tentes déjà occupées, sur la ligne y. */
function poserDesTentes(nombre: number, y: number = C): void {
  for (let i = 0; i < nombre; i += 1) {
    construire(ville, 'parcelle', i, y);
    lireCase(ville.carte, i, y).maison!.niveau = 'tente';
  }
}

describe('famine (REGLES.md, 10.5)', () => {
  it('les 3 premiers mois de famine n’abandonnent rien', () => {
    poserDesTentes(5);

    expect(compterLaFamine(ville, true)).toBe(0);
    expect(compterLaFamine(ville, true)).toBe(0);
    expect(compterLaFamine(ville, true)).toBe(0);
    expect(ville.moisDeFamine).toBe(3);
  });

  it('au 4e mois, 10 % des habitations sont abandonnées, arrondi vers le haut', () => {
    poserDesTentes(15);
    ville.moisDeFamine = 3;

    expect(compterLaFamine(ville, true)).toBe(2);
    expect(population(ville)).toBe(13 * 5);
    // Ordre de lecture : les deux premières de la rangée.
    expect(lireCase(ville.carte, 0, C).maison!.niveau).toBe('parcelle');
    expect(lireCase(ville.carte, 1, C).maison!.niveau).toBe('parcelle');
    expect(lireCase(ville.carte, 2, C).maison!.niveau).toBe('tente');
  });

  it('au moins une habitation, même dans une toute petite ville', () => {
    poserDesTentes(3);
    ville.moisDeFamine = 3;

    expect(compterLaFamine(ville, true)).toBe(1);
  });

  it('chaque mois de famine suivant continue d’abandonner', () => {
    poserDesTentes(10);
    ville.moisDeFamine = 3;

    compterLaFamine(ville, true);
    compterLaFamine(ville, true);

    expect(population(ville)).toBe(8 * 5);
  });

  it('un mois sans manque remet le compteur à zéro', () => {
    ville.moisDeFamine = 5;

    compterLaFamine(ville, false);

    expect(ville.moisDeFamine).toBe(0);
  });

  it('en jeu : 4 mois sans blé font abandonner une habitation', () => {
    poserDesTentes(3);
    // Une route au-dessus, sinon les tentes se vident dès le premier mois.
    for (let x = 0; x < 3; x += 1) {
      construire(ville, 'route', x, C - 1);
    }
    ville.ble = 0;

    for (let i = 0; i < 3; i += 1) {
      expect(passerUnMois(ville, jamais).habitationsAbandonnees).toBe(0);
    }

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.famine).toBe(true);
    expect(rapport.habitationsAbandonnees).toBe(1);
  });
});

describe('mécontentement (REGLES.md, 10.6)', () => {
  it('part de 0', () => {
    expect(ville.mecontentement).toBe(0);
  });

  it('se calme de 3 par mois sans cause, sans descendre sous 0', () => {
    ville.mecontentement = 10;

    expect(variationDuMecontentement(ville, CALME)).toBe(-3);

    ville.mecontentement = 1;
    mettreAJourLeMecontentement(ville, CALME);

    expect(ville.mecontentement).toBe(0);
  });

  it('famine : +10', () => {
    expect(variationDuMecontentement(ville, { famine: true, tributImpaye: false })).toBe(10);
  });

  it('taux haut : +5 ; taux bas : −5, en plus du calme', () => {
    ville.tauxDImpot = 'haut';
    expect(variationDuMecontentement(ville, CALME)).toBe(5);

    ville.tauxDImpot = 'bas';
    expect(variationDuMecontentement(ville, CALME)).toBe(-5 - 3);
  });

  it('trésor négatif : +5', () => {
    ville.tresor = -1;

    expect(variationDuMecontentement(ville, CALME)).toBe(5);
  });

  it('tribut impayé : +20', () => {
    expect(variationDuMecontentement(ville, { famine: false, tributImpaye: true })).toBe(20);
  });

  it('habitations sans eau : +1 chacune, au plus +10', () => {
    poserDesTentes(4);
    expect(habitationsSansEau(ville)).toBe(4);
    expect(variationDuMecontentement(ville, CALME)).toBe(4);

    poserDesTentes(15, C + 5);
    expect(variationDuMecontentement(ville, CALME)).toBe(10);
  });

  it('une parcelle vide ne compte pas, une habitation près d’un puits non plus', () => {
    construire(ville, 'parcelle', C, C);
    poserDesTentes(1, C + 5);
    construire(ville, 'puits', 1, C + 5);

    expect(habitationsSansEau(ville)).toBe(0);
  });

  it('les causes s’additionnent', () => {
    ville.tresor = -10;
    ville.tauxDImpot = 'haut';

    expect(variationDuMecontentement(ville, { famine: true, tributImpaye: true })).toBe(
      10 + 5 + 5 + 20,
    );
  });

  it('ne dépasse jamais 100', () => {
    ville.mecontentement = 95;

    mettreAJourLeMecontentement(ville, { famine: true, tributImpaye: false });

    expect(ville.mecontentement).toBe(100);
  });
});

describe('révolte (REGLES.md, 10.7)', () => {
  it('à partir de 80, l’impôt est refusé, mais l’entretien reste dû', () => {
    poserDesTentes(2);
    construire(ville, 'puits', 0, C + 1);
    ville.mecontentement = 80;
    ville.tresor = 100;

    expect(refusDeLImpot(ville)).toBe(true);

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.impotRefuse).toBe(true);
    expect(rapport.impots).toBe(0);
    expect(ville.tresor).toBe(99);
  });

  it('à 79, l’impôt rentre encore', () => {
    ville.mecontentement = 79;

    expect(refusDeLImpot(ville)).toBe(false);
  });

  it('l’émeute vise les 2 bâtiments les plus chers, hors routes et habitations', () => {
    construire(ville, 'route', 0, 0);
    poserDesTentes(1, 1);
    construire(ville, 'puits', 2, 0);
    construire(ville, 'arene', 3, 0);
    construire(ville, 'temple', 4, 0);
    construire(ville, 'grandTemple', 5, 0);

    expect(ciblesDeLEmeute(ville).map((cible) => cible.batiment)).toEqual(['arene', 'grandTemple']);
  });

  it('à prix égal, le premier dans l’ordre de lecture', () => {
    construire(ville, 'temple', 5, 5);
    construire(ville, 'temple', 1, 2);
    construire(ville, 'temple', 3, 2);

    expect(ciblesDeLEmeute(ville).map(({ x, y }) => [x, y])).toEqual([
      [1, 2],
      [3, 2],
    ]);
  });

  it('à 100 : les bâtiments sont rasés et la jauge retombe à 60', () => {
    construire(ville, 'arene', 3, 0);
    construire(ville, 'temple', 4, 0);
    construire(ville, 'puits', 5, 0);
    ville.mecontentement = 100;

    const detruits = declencherLEmeute(ville);

    expect(detruits).toHaveLength(2);
    expect(lireCase(ville.carte, 3, 0).batiment).toBeNull();
    expect(lireCase(ville.carte, 4, 0).batiment).toBeNull();
    expect(lireCase(ville.carte, 5, 0).batiment).toBe('puits');
    expect(ville.mecontentement).toBe(60);
  });

  it('sous 100, aucune émeute', () => {
    construire(ville, 'arene', 3, 0);
    ville.mecontentement = 99;

    expect(declencherLEmeute(ville)).toEqual([]);
    expect(lireCase(ville.carte, 3, 0).batiment).toBe('arene');
  });

  it('un bâtiment rasé ne peut pas être « défait » pour récupérer son prix', () => {
    construire(ville, 'arene', 3, 0);
    const tresor = ville.tresor;
    ville.mecontentement = 100;

    declencherLEmeute(ville);

    expect(annulerLaDerniereAction(ville)).toBe(false);
    expect(ville.tresor).toBe(tresor);
  });

  it('raser un grenier détruit le blé qu’il gardait', () => {
    construire(ville, 'grenier', 0, 0);
    ville.ble = 300;
    ville.mecontentement = 100;

    declencherLEmeute(ville);

    expect(ville.ble).toBe(0);
  });

  it('en jeu : la jauge monte jusqu’à l’émeute', () => {
    construire(ville, 'arene', 3, 0);
    ville.mecontentement = 95;
    ville.tauxDImpot = 'haut';

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.emeute.map((cible) => cible.batiment)).toEqual(['arene']);
    expect(rapport.mecontentement).toBe(60);
  });
});

describe('dette et défaite (REGLES.md, 10.2)', () => {
  it('6 mois d’affilée sous zéro : défaite', () => {
    construire(ville, 'arene', 3, 0);
    ville.tresor = 0;

    for (let i = 0; i < 5; i += 1) {
      expect(passerUnMois(ville, jamais).defaite).toBe(false);
    }

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.moisDeDette).toBe(6);
    expect(rapport.defaite).toBe(true);
    expect(estVaincueParLaDette(ville)).toBe(true);
  });

  it('le compteur repart à zéro dès que le trésor redevient positif ou nul', () => {
    construire(ville, 'arene', 3, 0);
    ville.tresor = 0;

    passerUnMois(ville, jamais);
    passerUnMois(ville, jamais);
    expect(ville.moisDeDette).toBe(2);

    ville.tresor = 20;
    passerUnMois(ville, jamais);

    expect(ville.tresor).toBe(10);
    expect(ville.moisDeDette).toBe(0);
  });
});
