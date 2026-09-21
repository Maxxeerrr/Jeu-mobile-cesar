import { beforeEach, describe, expect, it } from 'vitest';

import { BATIMENT_QUI_FOURNIT, RAYON_DU_SERVICE, type Service, SERVICES } from '../data/services';
import { CENTRE_ESSAI as CENTRE, COTE_ESSAI as COTE, villeDEssai } from './aides-de-test';
import {
  distanceEnCases,
  estCouvertPar,
  servicesManquants,
  servicesQuiCouvrent,
} from './rayons';
import { construire, demolir, type Ville } from './ville';

let ville: Ville;

beforeEach(() => {
  ville = villeDEssai();
});

describe('distance mesurée en carré', () => {
  it('compte 1 pour une case en diagonale', () => {
    expect(distanceEnCases(0, 0, 1, 1)).toBe(1);
  });

  it('compte le plus grand des deux écarts, pas leur somme', () => {
    // En losange cette distance vaudrait 5 ; en carré elle vaut 3.
    expect(distanceEnCases(0, 0, 3, 2)).toBe(3);
  });

  it('vaut 0 sur place, et ne dépend pas du sens', () => {
    expect(distanceEnCases(4, 9, 4, 9)).toBe(0);
    expect(distanceEnCases(2, 1, 5, 7)).toBe(distanceEnCases(5, 7, 2, 1));
  });
});

describe.each(SERVICES)('service « %s »', (service: Service) => {
  const rayon = RAYON_DU_SERVICE[service];
  const batiment = BATIMENT_QUI_FOURNIT[service];

  beforeEach(() => {
    construire(ville, batiment, CENTRE, CENTRE);
  });

  it(`couvre sa propre case`, () => {
    expect(estCouvertPar(ville, service, CENTRE, CENTRE)).toBe(true);
  });

  it(`couvre une case pile à la limite du rayon (${rayon} cases)`, () => {
    expect(estCouvertPar(ville, service, CENTRE + rayon, CENTRE)).toBe(true);
    expect(estCouvertPar(ville, service, CENTRE - rayon, CENTRE)).toBe(true);
    expect(estCouvertPar(ville, service, CENTRE, CENTRE + rayon)).toBe(true);
    expect(estCouvertPar(ville, service, CENTRE, CENTRE - rayon)).toBe(true);
  });

  it(`ne couvre pas une case à ${rayon + 1} cases`, () => {
    expect(estCouvertPar(ville, service, CENTRE + rayon + 1, CENTRE)).toBe(false);
    expect(estCouvertPar(ville, service, CENTRE, CENTRE + rayon + 1)).toBe(false);
  });

  it(`couvre le coin en diagonale à ${rayon} cases (mesure en carré)`, () => {
    // C'est ici que carré et losange se séparent : en losange, ce coin
    // serait hors de portée.
    expect(estCouvertPar(ville, service, CENTRE + rayon, CENTRE + rayon)).toBe(true);
    expect(estCouvertPar(ville, service, CENTRE - rayon, CENTRE + rayon)).toBe(true);
  });

  it(`ne couvre pas la diagonale à ${rayon + 1} cases`, () => {
    expect(estCouvertPar(ville, service, CENTRE + rayon + 1, CENTRE + rayon + 1)).toBe(false);
  });
});

describe('la couverture suit les constructions et les démolitions', () => {
  it('une case non couverte le devient dès qu’on bâtit le puits', () => {
    expect(estCouvertPar(ville, 'eau', CENTRE, CENTRE)).toBe(false);

    construire(ville, 'puits', CENTRE, CENTRE);

    expect(estCouvertPar(ville, 'eau', CENTRE, CENTRE)).toBe(true);
  });

  it('elle retombe dès qu’on démolit le puits', () => {
    construire(ville, 'puits', CENTRE, CENTRE);
    demolir(ville, CENTRE, CENTRE);

    expect(estCouvertPar(ville, 'eau', CENTRE, CENTRE)).toBe(false);
  });

  it('un deuxième puits garde la case couverte quand le premier tombe', () => {
    construire(ville, 'puits', CENTRE, CENTRE);
    construire(ville, 'puits', CENTRE + 1, CENTRE);

    demolir(ville, CENTRE, CENTRE);

    expect(estCouvertPar(ville, 'eau', CENTRE, CENTRE)).toBe(true);
  });

  it('un bâtiment refusé ne couvre rien', () => {
    ville.tresor = 0;

    expect(construire(ville, 'puits', CENTRE, CENTRE).ok).toBe(false);
    expect(estCouvertPar(ville, 'eau', CENTRE, CENTRE)).toBe(false);
  });
});

describe('plusieurs services à la fois', () => {
  it('additionne les services des bâtiments posés', () => {
    construire(ville, 'puits', CENTRE, CENTRE);
    construire(ville, 'temple', CENTRE + 1, CENTRE);

    expect(servicesQuiCouvrent(ville, CENTRE, CENTRE)).toEqual({
      eau: true,
      nourriture: false,
      religion: true,
      divertissement: false,
    });
  });

  it('dit ce qui manque, ce qui servira à expliquer au joueur', () => {
    construire(ville, 'puits', CENTRE, CENTRE);

    expect(servicesManquants(ville, CENTRE, CENTRE)).toEqual([
      'nourriture',
      'religion',
      'divertissement',
    ]);
  });

  it('ne manque plus rien quand les quatre bâtiments sont là', () => {
    // Une case ne porte qu'un bâtiment : on les aligne à côté de la case visée.
    SERVICES.forEach((service, i) => {
      construire(ville, BATIMENT_QUI_FOURNIT[service], CENTRE + i, CENTRE);
    });

    expect(servicesManquants(ville, CENTRE, CENTRE)).toEqual([]);
  });
});

describe('cas limites', () => {
  it('une case hors de la carte ne reçoit aucun service', () => {
    const RIEN = { eau: false, nourriture: false, religion: false, divertissement: false };

    // Les puits sont posés dans les coins, pour que les cases testées juste
    // en dehors de la carte soient **à portée** : sans le contrôle des
    // limites, elles passeraient pour couvertes.
    construire(ville, 'puits', 0, 0);
    construire(ville, 'puits', COTE - 1, COTE - 1);

    expect(servicesQuiCouvrent(ville, -1, 0)).toEqual(RIEN);
    expect(servicesQuiCouvrent(ville, 0, -1)).toEqual(RIEN);
    expect(servicesQuiCouvrent(ville, COTE, COTE - 1)).toEqual(RIEN);
    expect(servicesQuiCouvrent(ville, COTE - 1, COTE)).toEqual(RIEN);
  });

  it('une case décimale ne reçoit aucun service', () => {
    construire(ville, 'puits', CENTRE, CENTRE);

    expect(servicesQuiCouvrent(ville, CENTRE + 0.5, CENTRE).eau).toBe(false);
  });

  it('les rayons sont bien ceux de REGLES.md', () => {
    expect(RAYON_DU_SERVICE).toEqual({
      eau: 3,
      nourriture: 5,
      religion: 5,
      divertissement: 6,
    });
  });

  it('un marché ne nourrit personne si le grenier est vide (REGLES.md)', () => {
    construire(ville, 'marche', CENTRE, CENTRE);
    expect(estCouvertPar(ville, 'nourriture', CENTRE, CENTRE)).toBe(true);

    ville.ble = 0;

    expect(estCouvertPar(ville, 'nourriture', CENTRE, CENTRE)).toBe(false);
  });

  it('le grenier vide ne coupe que la nourriture, pas les autres services', () => {
    construire(ville, 'puits', CENTRE, CENTRE);
    ville.ble = 0;

    expect(estCouvertPar(ville, 'eau', CENTRE, CENTRE)).toBe(true);
  });

  it('une ville sans aucun bâtiment ne couvre rien', () => {
    expect(servicesManquants(ville, CENTRE, CENTRE)).toEqual([...SERVICES]);
  });
});
