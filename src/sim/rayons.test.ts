import { beforeEach, describe, expect, it } from 'vitest';

import { BATIMENTS, IDENTIFIANTS_BATIMENTS, type IdentifiantBatiment } from '../data/batiments';
import { type Service, SERVICES } from '../data/services';
import { CENTRE_ESSAI as CENTRE, COTE_ESSAI as COTE, villeDEssai } from './aides-de-test';
import { distanceEnCases, estCouvertPar, servicesManquants, servicesQuiCouvrent } from './rayons';
import { construire, demolir, type Ville } from './ville';

let ville: Ville;

beforeEach(() => {
  ville = villeDEssai();
});

/** Les bâtiments qui fournissent un service, avec leur propre rayon. */
const FOURNISSEURS: Array<[IdentifiantBatiment, Service, number]> = IDENTIFIANTS_BATIMENTS.flatMap(
  (id) => {
    const { service, rayon } = BATIMENTS[id];

    return service !== null && rayon !== null
      ? [[id, service, rayon] as [IdentifiantBatiment, Service, number]]
      : [];
  },
);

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

describe.each(FOURNISSEURS)('%s (fournit « %s », rayon %i)', (batiment, service, rayon) => {
  beforeEach(() => {
    construire(ville, batiment, CENTRE, CENTRE);
  });

  it('couvre sa propre case', () => {
    expect(estCouvertPar(ville, service, CENTRE, CENTRE)).toBe(true);
  });

  it('couvre une case pile à la limite de son rayon', () => {
    expect(estCouvertPar(ville, service, CENTRE + rayon, CENTRE)).toBe(true);
    expect(estCouvertPar(ville, service, CENTRE - rayon, CENTRE)).toBe(true);
    expect(estCouvertPar(ville, service, CENTRE, CENTRE + rayon)).toBe(true);
  });

  it('ne couvre pas une case une de plus', () => {
    expect(estCouvertPar(ville, service, CENTRE + rayon + 1, CENTRE)).toBe(false);
    expect(estCouvertPar(ville, service, CENTRE, CENTRE + rayon + 1)).toBe(false);
  });

  it('couvre le coin en diagonale à son rayon (mesure en carré)', () => {
    // C'est ici que carré et losange se séparent : en losange, ce coin
    // serait hors de portée.
    expect(estCouvertPar(ville, service, CENTRE + rayon, CENTRE + rayon)).toBe(true);
  });

  it('ne fournit que son propre service', () => {
    const couverture = servicesQuiCouvrent(ville, CENTRE, CENTRE);
    const autres = SERVICES.filter((s) => s !== service && couverture[s]);

    expect(autres).toEqual([]);
  });
});

describe('deux bâtiments pour le même service', () => {
  it('la fontaine porte plus loin que le puits', () => {
    expect(BATIMENTS.fontaine.service).toBe('eau');
    expect(BATIMENTS.puits.service).toBe('eau');
    expect(BATIMENTS.fontaine.rayon!).toBeGreaterThan(BATIMENTS.puits.rayon!);
  });

  it('chaque bâtiment est jugé sur SON rayon, pas sur celui du service', () => {
    const rayonPuits = BATIMENTS.puits.rayon!;

    construire(ville, 'puits', CENTRE, CENTRE);
    expect(estCouvertPar(ville, 'eau', CENTRE + rayonPuits + 1, CENTRE)).toBe(false);

    // Une fontaine au même endroit porte plus loin.
    demolir(ville, CENTRE, CENTRE);
    construire(ville, 'fontaine', CENTRE, CENTRE);
    expect(estCouvertPar(ville, 'eau', CENTRE + rayonPuits + 1, CENTRE)).toBe(true);
  });

  it('l’arène porte plus loin que le théâtre, le grand temple plus loin que le temple', () => {
    expect(BATIMENTS.arene.rayon!).toBeGreaterThan(BATIMENTS.theatre.rayon!);
    expect(BATIMENTS.grandTemple.rayon!).toBeGreaterThan(BATIMENTS.temple.rayon!);
    expect(BATIMENTS.arene.service).toBe(BATIMENTS.theatre.service);
    expect(BATIMENTS.grandTemple.service).toBe(BATIMENTS.temple.service);
  });

  it('un seul des deux suffit', () => {
    construire(ville, 'theatre', CENTRE, CENTRE);
    expect(estCouvertPar(ville, 'divertissement', CENTRE, CENTRE)).toBe(true);

    demolir(ville, CENTRE, CENTRE);
    expect(estCouvertPar(ville, 'divertissement', CENTRE, CENTRE)).toBe(false);

    construire(ville, 'arene', CENTRE, CENTRE);
    expect(estCouvertPar(ville, 'divertissement', CENTRE, CENTRE)).toBe(true);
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
      hygiene: false,
      education: false,
    });
  });

  it('dit ce qui manque, ce qui servira à expliquer au joueur', () => {
    construire(ville, 'puits', CENTRE, CENTRE);

    expect(servicesManquants(ville, CENTRE, CENTRE)).toEqual([
      'nourriture',
      'religion',
      'divertissement',
      'hygiene',
      'education',
    ]);
  });

  it('ne manque plus rien quand tous les services sont fournis', () => {
    // Un bâtiment par service, serrés autour de la case visée : à une case,
    // ils sont tous à portée, même le plus court rayon du jeu.
    const autour: ReadonlyArray<readonly [number, number]> = [
      [1, 0],
      [-1, 0],
      [0, 1],
      [0, -1],
      [1, 1],
      [-1, -1],
    ];

    SERVICES.forEach((service, i) => {
      const [batiment] = FOURNISSEURS.find(([, s]) => s === service)!;
      const [dx, dy] = autour[i]!;

      expect(construire(ville, batiment, CENTRE + dx, CENTRE + dy).ok).toBe(true);
    });

    expect(servicesManquants(ville, CENTRE, CENTRE)).toEqual([]);
  });
});

describe('cas limites', () => {
  it('une case hors de la carte ne reçoit aucun service', () => {
    const RIEN = Object.fromEntries(SERVICES.map((s) => [s, false]));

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
    expect(BATIMENTS.puits.rayon).toBe(3);
    expect(BATIMENTS.fontaine.rayon).toBe(5);
    expect(BATIMENTS.marche.rayon).toBe(5);
    expect(BATIMENTS.temple.rayon).toBe(5);
    expect(BATIMENTS.grandTemple.rayon).toBe(8);
    expect(BATIMENTS.theatre.rayon).toBe(6);
    expect(BATIMENTS.arene.rayon).toBe(8);
    expect(BATIMENTS.thermes.rayon).toBe(4);
    expect(BATIMENTS.ecole.rayon).toBe(4);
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
