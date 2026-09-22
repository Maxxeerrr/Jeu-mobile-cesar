import { describe, expect, it } from 'vitest';

import { MOIS_AVANT_DE_MONTER } from '../data/maisons';
import { type Service } from '../data/services';
import { carteDHerbe, enlever, poser } from './aide-de-test';
import { type Carte, type EtatMaison, lireCase } from './carte';
import {
  type ContexteEvolution,
  conditionsRemplies,
  fairEvoluerLesMaisons,
  habitantsDe,
  niveauDeLaCase,
  niveauMerite,
  niveauSuivant,
  populationTotale,
  rangDuNiveau,
} from './maisons';
import { type Couverture } from './rayons';
import { construire, creerVille, demolir } from './ville';

const TAILLE = 24;
const CENTRE = 12;

const AVEC_BLE: ContexteEvolution = { nourritureDisponible: true };
const SANS_BLE: ContexteEvolution = { nourritureDisponible: false };

/** Une couverture où seuls les services cités sont présents. */
function couvertureAvec(...services: readonly Service[]): Couverture {
  const couverture: Record<Service, boolean> = {
    eau: false,
    nourriture: false,
    religion: false,
    divertissement: false,
  };

  for (const service of services) {
    couverture[service] = true;
  }

  return couverture;
}

/** Une parcelle au centre, et tout autour ce qu'on veut lui donner. */
function carteAvecUneParcelle(): Carte {
  const carte = carteDHerbe(TAILLE);
  poser(carte, 'parcelle', CENTRE, CENTRE);

  return carte;
}

function toutFournir(carte: Carte): void {
  poser(carte, 'route', CENTRE + 1, CENTRE);
  poser(carte, 'puits', CENTRE - 1, CENTRE);
  poser(carte, 'marche', CENTRE, CENTRE - 1);
  poser(carte, 'temple', CENTRE, CENTRE + 1);
  poser(carte, 'theatre', CENTRE + 1, CENTRE + 1);
}

function maisonDuCentre(carte: Carte): EtatMaison {
  const maison = lireCase(carte, CENTRE, CENTRE).maison;

  if (maison === null) {
    throw new Error('La case du centre n’a pas de maison.');
  }

  return maison;
}

function passerDesMois(carte: Carte, nombre: number, contexte: ContexteEvolution = AVEC_BLE): void {
  for (let mois = 0; mois < nombre; mois += 1) {
    fairEvoluerLesMaisons(carte, contexte);
  }
}

describe('la hiérarchie des niveaux', () => {
  it('va de la parcelle vide à la villa', () => {
    expect(rangDuNiveau('vide')).toBe(0);
    expect(rangDuNiveau('tente')).toBeLessThan(rangDuNiveau('maison'));
    expect(rangDuNiveau('maison')).toBeLessThan(rangDuNiveau('villa'));
  });

  it("s'arrête à la villa", () => {
    expect(niveauSuivant('tente')).toBe('maison');
    expect(niveauSuivant('villa')).toBeNull();
  });

  it('donne les habitants de REGLES.md', () => {
    expect(habitantsDe('vide')).toBe(0);
    expect(habitantsDe('tente')).toBe(5);
    expect(habitantsDe('maison')).toBe(12);
    expect(habitantsDe('villa')).toBe(25);
  });
});

describe('conditionsRemplies', () => {
  it('demande une route pour la tente', () => {
    expect(conditionsRemplies('tente', couvertureAvec(), true)).toBe(true);
    expect(conditionsRemplies('tente', couvertureAvec(), false)).toBe(false);
  });

  it('demande eau + nourriture pour la maison', () => {
    expect(conditionsRemplies('maison', couvertureAvec('eau', 'nourriture'), true)).toBe(true);
    expect(conditionsRemplies('maison', couvertureAvec('eau'), true)).toBe(false);
  });

  it('cumule les conditions : une villa a encore besoin de sa route', () => {
    const tout = couvertureAvec('eau', 'nourriture', 'religion', 'divertissement');

    expect(conditionsRemplies('villa', tout, true)).toBe(true);
    expect(conditionsRemplies('villa', tout, false)).toBe(false);
  });
});

describe('niveauMerite', () => {
  it('reste vide sans rien', () => {
    expect(niveauMerite(couvertureAvec(), false)).toBe('vide');
  });

  it('reste vide avec tous les services mais sans route', () => {
    const tout = couvertureAvec('eau', 'nourriture', 'religion', 'divertissement');

    expect(niveauMerite(tout, false)).toBe('vide');
  });

  it('donne une tente avec la route seule', () => {
    expect(niveauMerite(couvertureAvec(), true)).toBe('tente');
    expect(niveauMerite(couvertureAvec('eau'), true)).toBe('tente');
  });

  it('donne une maison avec eau + nourriture', () => {
    expect(niveauMerite(couvertureAvec('eau', 'nourriture'), true)).toBe('maison');
    expect(niveauMerite(couvertureAvec('eau', 'nourriture', 'religion'), true)).toBe('maison');
  });

  it('donne une villa avec les quatre services', () => {
    const tout = couvertureAvec('eau', 'nourriture', 'religion', 'divertissement');

    expect(niveauMerite(tout, true)).toBe('villa');
  });
});

describe('la montée des maisons', () => {
  it('démarre sur une parcelle vide', () => {
    const carte = carteAvecUneParcelle();

    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('vide');
  });

  it(`demande ${MOIS_AVANT_DE_MONTER} mois de route pour devenir une tente`, () => {
    const carte = carteAvecUneParcelle();
    poser(carte, 'route', CENTRE + 1, CENTRE);

    passerDesMois(carte, MOIS_AVANT_DE_MONTER - 1);
    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('vide');

    passerDesMois(carte, 1);
    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('tente');
  });

  it('monte un seul niveau à la fois, même si tout est déjà là', () => {
    const carte = carteAvecUneParcelle();
    toutFournir(carte);

    passerDesMois(carte, 2);
    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('tente');

    passerDesMois(carte, 2);
    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('maison');

    passerDesMois(carte, 2);
    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('villa');
  });

  it('ne monte pas plus haut que la villa', () => {
    const carte = carteAvecUneParcelle();
    toutFournir(carte);

    passerDesMois(carte, 20);
    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('villa');
  });

  it('ne monte pas si le niveau du dessus n’est pas mérité', () => {
    const carte = carteAvecUneParcelle();
    poser(carte, 'route', CENTRE + 1, CENTRE);

    passerDesMois(carte, 12);
    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('tente');
    expect(maisonDuCentre(carte).moisPrets).toBe(0);
  });

  it('remet le compteur à zéro si la condition disparaît en route', () => {
    const carte = carteAvecUneParcelle();
    poser(carte, 'route', CENTRE + 1, CENTRE);

    passerDesMois(carte, 1);
    expect(maisonDuCentre(carte).moisPrets).toBe(1);

    enlever(carte, CENTRE + 1, CENTRE);
    passerDesMois(carte, 1);
    expect(maisonDuCentre(carte).moisPrets).toBe(0);
    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('vide');
  });
});

describe('la descente des maisons (immédiate)', () => {
  function villaPrete(): Carte {
    const carte = carteAvecUneParcelle();
    toutFournir(carte);
    passerDesMois(carte, 6);

    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('villa');

    return carte;
  }

  it('fait retomber la villa dès le mois où le puits disparaît', () => {
    const carte = villaPrete();

    enlever(carte, CENTRE - 1, CENTRE);
    passerDesMois(carte, 1);

    // Sans eau, ni la villa ni la maison ne tiennent : il reste la tente.
    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('tente');
  });

  it('ne fait descendre que d’un cran si un seul service de villa manque', () => {
    const carte = villaPrete();

    enlever(carte, CENTRE + 1, CENTRE + 1);
    passerDesMois(carte, 1);

    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('maison');
  });

  it('vide la parcelle quand la route disparaît', () => {
    const carte = villaPrete();

    enlever(carte, CENTRE + 1, CENTRE);
    passerDesMois(carte, 1);

    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('vide');
  });

  it('fait descendre quand il n’y a plus de blé, marché ou pas', () => {
    const carte = villaPrete();

    passerDesMois(carte, 1, SANS_BLE);

    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('tente');
  });

  it('laisse remonter une fois le service revenu', () => {
    const carte = villaPrete();

    enlever(carte, CENTRE - 1, CENTRE);
    passerDesMois(carte, 1);
    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('tente');

    poser(carte, 'puits', CENTRE - 1, CENTRE);
    passerDesMois(carte, 2);
    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('maison');
  });
});

describe('populationTotale', () => {
  it('vaut 0 sur une carte sans parcelle', () => {
    expect(populationTotale(carteDHerbe(TAILLE))).toBe(0);
  });

  it('ne compte rien pour une parcelle vide', () => {
    expect(populationTotale(carteAvecUneParcelle())).toBe(0);
  });

  it('additionne les habitants de chaque niveau', () => {
    const carte = carteDHerbe(TAILLE);

    // Une tente : une parcelle collée à une route, rien d'autre.
    poser(carte, 'parcelle', 2, 2);
    poser(carte, 'route', 3, 2);

    // Une future maison : route, eau et nourriture.
    poser(carte, 'parcelle', 16, 16);
    poser(carte, 'route', 17, 16);
    poser(carte, 'puits', 15, 16);
    poser(carte, 'marche', 16, 15);

    passerDesMois(carte, 2);
    expect(populationTotale(carte)).toBe(habitantsDe('tente') * 2);

    passerDesMois(carte, 2);
    expect(populationTotale(carte)).toBe(habitantsDe('tente') + habitantsDe('maison'));
  });
});

describe('avec construire et demolir', () => {
  /** Cherche deux cases d'herbe côte à côte sur la vraie carte de départ. */
  function deuxCasesHerbeCoteACote(carte: Carte): { x: number; y: number } {
    for (let y = 0; y < carte.hauteur; y += 1) {
      for (let x = 0; x < carte.largeur - 1; x += 1) {
        if (
          lireCase(carte, x, y).terrain === 'herbe' &&
          lireCase(carte, x + 1, y).terrain === 'herbe'
        ) {
          return { x, y };
        }
      }
    }

    throw new Error('Aucune paire de cases d’herbe côte à côte sur la carte de départ.');
  }

  it('une parcelle construite devient une tente une fois la route posée', () => {
    const ville = creerVille();
    const { x, y } = deuxCasesHerbeCoteACote(ville.carte);

    construire(ville, 'parcelle', x, y);
    expect(niveauDeLaCase(ville.carte, x, y)).toBe('vide');

    construire(ville, 'route', x + 1, y);
    passerDesMois(ville.carte, 2);

    expect(niveauDeLaCase(ville.carte, x, y)).toBe('tente');
    expect(populationTotale(ville.carte)).toBe(habitantsDe('tente'));
  });

  it('démolir la parcelle fait disparaître ses habitants', () => {
    const ville = creerVille();
    const { x, y } = deuxCasesHerbeCoteACote(ville.carte);

    construire(ville, 'parcelle', x, y);
    construire(ville, 'route', x + 1, y);
    passerDesMois(ville.carte, 2);

    demolir(ville, x, y);

    expect(niveauDeLaCase(ville.carte, x, y)).toBeNull();
    expect(populationTotale(ville.carte)).toBe(0);
  });

  it('remplit tout seul l’habitation d’une parcelle qui n’en avait pas', () => {
    const carte = carteAvecUneParcelle();
    lireCase(carte, CENTRE, CENTRE).maison = null;

    fairEvoluerLesMaisons(carte);

    expect(niveauDeLaCase(carte, CENTRE, CENTRE)).toBe('vide');
  });
});
