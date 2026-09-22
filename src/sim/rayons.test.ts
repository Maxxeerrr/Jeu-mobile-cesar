import { describe, expect, it } from 'vitest';

import { type IdentifiantBatiment } from '../data/batiments';
import { BATIMENT_DU_SERVICE, SERVICES, type Service } from '../data/services';
import { type Carte, CoordonneesHorsCarte, creerCarteDepuisDessin, lireCase } from './carte';
import {
  batimentAProximite,
  couvertureDeLaCase,
  couverturesDesParcelles,
  distanceEnCarre,
  rayonDuService,
  serviceCouvreLaCase,
  toucheUneRoute,
} from './rayons';
import { construire, creerVille, demolir, type Ville } from './ville';

/** Une carte carrée entièrement en herbe, pratique pour des tests courts. */
function carteDHerbe(taille: number): Carte {
  const ligne = '.'.repeat(taille);

  return creerCarteDepuisDessin(Array.from({ length: taille }, () => ligne));
}

/** Pose un bâtiment sans passer par le trésor : on ne teste ici que la géométrie. */
function poser(carte: Carte, batiment: IdentifiantBatiment, x: number, y: number): void {
  lireCase(carte, x, y).batiment = batiment;
}

/**
 * Le plus grand rayon du jeu vaut 6 : une carte de 24 cases avec le centre
 * en (12, 12) laisse toujours de la place pour tester « une case trop loin ».
 */
const TAILLE = 24;
const CENTRE = 12;

describe('distanceEnCarre', () => {
  it('compte une case en diagonale comme une seule case', () => {
    expect(distanceEnCarre(0, 0, 3, 3)).toBe(3);
  });

  it('garde le plus grand des deux écarts', () => {
    expect(distanceEnCarre(10, 10, 14, 11)).toBe(4);
    expect(distanceEnCarre(10, 10, 11, 14)).toBe(4);
  });

  it('vaut 0 sur la case elle-même, et ne dépend pas du sens', () => {
    expect(distanceEnCarre(7, 7, 7, 7)).toBe(0);
    expect(distanceEnCarre(2, 5, 6, 9)).toBe(distanceEnCarre(6, 9, 2, 5));
  });
});

describe.each(SERVICES)('le service « %s »', (service: Service) => {
  const rayon = rayonDuService(service);
  const batiment = BATIMENT_DU_SERVICE[service];

  function carteAvecLeBatiment(): Carte {
    const carte = carteDHerbe(TAILLE);
    poser(carte, batiment, CENTRE, CENTRE);

    return carte;
  }

  it(`couvre une case pile à ${rayon} cases (la limite est comprise)`, () => {
    expect(serviceCouvreLaCase(carteAvecLeBatiment(), service, CENTRE + rayon, CENTRE)).toBe(true);
  });

  it(`ne couvre plus une case à ${rayon + 1} cases`, () => {
    expect(serviceCouvreLaCase(carteAvecLeBatiment(), service, CENTRE + rayon + 1, CENTRE)).toBe(
      false,
    );
  });

  it(`couvre une case en diagonale à ${rayon} cases (mesure en carré)`, () => {
    expect(
      serviceCouvreLaCase(carteAvecLeBatiment(), service, CENTRE + rayon, CENTRE + rayon),
    ).toBe(true);
  });

  it(`ne couvre plus la diagonale à ${rayon + 1} cases`, () => {
    expect(
      serviceCouvreLaCase(carteAvecLeBatiment(), service, CENTRE + rayon + 1, CENTRE + rayon + 1),
    ).toBe(false);
  });

  it('couvre aussi dans les quatre directions', () => {
    const carte = carteAvecLeBatiment();

    expect(serviceCouvreLaCase(carte, service, CENTRE - rayon, CENTRE)).toBe(true);
    expect(serviceCouvreLaCase(carte, service, CENTRE, CENTRE - rayon)).toBe(true);
    expect(serviceCouvreLaCase(carte, service, CENTRE, CENTRE + rayon)).toBe(true);
  });

  it("n'est pas fourni quand le bâtiment n'existe pas sur la carte", () => {
    expect(serviceCouvreLaCase(carteDHerbe(TAILLE), service, CENTRE, CENTRE)).toBe(false);
  });
});

describe('couvertureDeLaCase', () => {
  it('ne donne que le service du bâtiment posé', () => {
    const carte = carteDHerbe(TAILLE);
    poser(carte, 'puits', CENTRE, CENTRE);

    expect(couvertureDeLaCase(carte, CENTRE + 1, CENTRE)).toEqual({
      eau: true,
      nourriture: false,
      religion: false,
      divertissement: false,
    });
  });

  it('cumule les services de plusieurs bâtiments', () => {
    const carte = carteDHerbe(TAILLE);
    poser(carte, 'puits', CENTRE - 1, CENTRE);
    poser(carte, 'marche', CENTRE + 1, CENTRE);
    poser(carte, 'temple', CENTRE, CENTRE - 1);
    poser(carte, 'theatre', CENTRE, CENTRE + 1);

    expect(couvertureDeLaCase(carte, CENTRE, CENTRE)).toEqual({
      eau: true,
      nourriture: true,
      religion: true,
      divertissement: true,
    });
  });

  it("fonctionne au bord de la carte, sans sortir de la carte", () => {
    const carte = carteDHerbe(TAILLE);
    poser(carte, 'puits', 2, 2);

    expect(couvertureDeLaCase(carte, 0, 0).eau).toBe(true);
  });

  it('refuse une case en dehors de la carte', () => {
    const carte = carteDHerbe(TAILLE);

    expect(() => couvertureDeLaCase(carte, -1, 0)).toThrow(CoordonneesHorsCarte);
    expect(() => couvertureDeLaCase(carte, TAILLE, 0)).toThrow(CoordonneesHorsCarte);
  });
});

describe('toucheUneRoute', () => {
  it('voit une route juste à côté', () => {
    const carte = carteDHerbe(TAILLE);
    poser(carte, 'route', CENTRE + 1, CENTRE);

    expect(toucheUneRoute(carte, CENTRE, CENTRE)).toBe(true);
  });

  it('voit une route en diagonale (la mesure est en carré)', () => {
    const carte = carteDHerbe(TAILLE);
    poser(carte, 'route', CENTRE + 1, CENTRE + 1);

    expect(toucheUneRoute(carte, CENTRE, CENTRE)).toBe(true);
  });

  it('ne voit pas une route à deux cases', () => {
    const carte = carteDHerbe(TAILLE);
    poser(carte, 'route', CENTRE + 2, CENTRE);

    expect(toucheUneRoute(carte, CENTRE, CENTRE)).toBe(false);
  });

  it('ne confond pas la route avec un autre bâtiment', () => {
    const carte = carteDHerbe(TAILLE);
    poser(carte, 'marche', CENTRE + 1, CENTRE);

    expect(toucheUneRoute(carte, CENTRE, CENTRE)).toBe(false);
  });
});

describe('batimentAProximite', () => {
  it('trouve un bâtiment posé sur la case elle-même', () => {
    const carte = carteDHerbe(TAILLE);
    poser(carte, 'route', CENTRE, CENTRE);

    expect(batimentAProximite(carte, 'route', CENTRE, CENTRE, 0)).toBe(true);
  });

  it('ne trouve rien sur une carte vide', () => {
    expect(batimentAProximite(carteDHerbe(TAILLE), 'puits', CENTRE, CENTRE, 6)).toBe(false);
  });
});

describe('couverturesDesParcelles', () => {
  it('ne liste que les parcelles d’habitation', () => {
    const carte = carteDHerbe(TAILLE);
    poser(carte, 'parcelle', 3, 3);
    poser(carte, 'parcelle', 5, 5);
    poser(carte, 'temple', 4, 4);
    poser(carte, 'route', 3, 4);

    const parcelles = couverturesDesParcelles(carte);

    expect(parcelles.map(({ x, y }) => `${x},${y}`)).toEqual(['3,3', '5,5']);
  });

  it('donne à chaque parcelle ce qui la concerne', () => {
    const carte = carteDHerbe(TAILLE);
    poser(carte, 'parcelle', 3, 3);
    poser(carte, 'parcelle', 20, 20);
    poser(carte, 'puits', 4, 3);
    poser(carte, 'route', 3, 4);

    const [proche, loin] = couverturesDesParcelles(carte);

    expect(proche!.couverture.eau).toBe(true);
    expect(proche!.toucheUneRoute).toBe(true);
    expect(loin!.couverture.eau).toBe(false);
    expect(loin!.toucheUneRoute).toBe(false);
  });

  it('renvoie une liste vide quand il n’y a aucune parcelle', () => {
    expect(couverturesDesParcelles(carteDHerbe(TAILLE))).toEqual([]);
  });
});

describe('recalcul après une construction ou une démolition', () => {
  /** Cherche deux cases d'herbe côte à côte sur la vraie carte de départ. */
  function deuxCasesHerbeCoteACote(ville: Ville): { x: number; y: number } {
    for (let y = 0; y < ville.carte.hauteur; y += 1) {
      for (let x = 0; x < ville.carte.largeur - 1; x += 1) {
        if (
          lireCase(ville.carte, x, y).terrain === 'herbe' &&
          lireCase(ville.carte, x + 1, y).terrain === 'herbe'
        ) {
          return { x, y };
        }
      }
    }

    throw new Error('Aucune paire de cases d’herbe côte à côte sur la carte de départ.');
  }

  it('un puits construit puis démoli fait apparaître puis disparaître l’eau', () => {
    const ville = creerVille();
    const { x, y } = deuxCasesHerbeCoteACote(ville);

    expect(construire(ville, 'parcelle', x, y).ok).toBe(true);
    expect(couverturesDesParcelles(ville.carte)[0]!.couverture.eau).toBe(false);

    expect(construire(ville, 'puits', x + 1, y).ok).toBe(true);
    expect(couverturesDesParcelles(ville.carte)[0]!.couverture.eau).toBe(true);

    expect(demolir(ville, x + 1, y).ok).toBe(true);
    expect(couverturesDesParcelles(ville.carte)[0]!.couverture.eau).toBe(false);
  });

  it('une route construite puis démolie change « touche une route »', () => {
    const ville = creerVille();
    const { x, y } = deuxCasesHerbeCoteACote(ville);

    construire(ville, 'parcelle', x, y);
    expect(toucheUneRoute(ville.carte, x, y)).toBe(false);

    construire(ville, 'route', x + 1, y);
    expect(toucheUneRoute(ville.carte, x, y)).toBe(true);

    demolir(ville, x + 1, y);
    expect(toucheUneRoute(ville.carte, x, y)).toBe(false);
  });
});
