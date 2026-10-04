import { beforeEach, describe, expect, it } from 'vitest';

import { CAPACITE_DUN_GRENIER, PRODUCTION_DUNE_FERME } from '../data/economie';
import { AN_DE_DEPART, MOIS_DE_DEPART, MOIS_PAR_AN } from '../data/temps';
import { CENTRE_ESSAI as C, villeDEssai } from './aides-de-test';
import { jamais } from './hasard';
import { lireCase } from './carte';
import { population } from './maisons';
import {
  avancerLaDate,
  consommationDuMois,
  consommationPour,
  moisEcoules,
  passerUnMois,
  productionDuMois,
} from './temps';
import { capaciteDeStockage, compterBatiments, construire, demolir, type Ville } from './ville';

let ville: Ville;

beforeEach(() => {
  ville = villeDEssai();
  ville.ble = 0;
});

function passerDesMois(nombre: number): void {
  for (let i = 0; i < nombre; i += 1) {
    passerUnMois(ville, jamais);
  }
}

describe('production des fermes', () => {
  it('ne produit rien sans ferme', () => {
    expect(productionDuMois(ville)).toBe(0);
  });

  it('produit 15 unités par ferme (REGLES.md)', () => {
    expect(PRODUCTION_DUNE_FERME).toBe(15);

    construire(ville, 'ferme', C, C);
    expect(productionDuMois(ville)).toBe(15);

    construire(ville, 'ferme', C + 1, C);
    construire(ville, 'ferme', C + 2, C);
    expect(productionDuMois(ville)).toBe(45);
  });
});

describe('stockage au grenier', () => {
  it('sans grenier, tout le blé produit est perdu', () => {
    construire(ville, 'ferme', C, C);

    const rapport = passerUnMois(ville, jamais);

    expect(capaciteDeStockage(ville)).toBe(0);
    expect(rapport.bleProduit).toBe(15);
    expect(rapport.bleStocke).toBe(0);
    expect(rapport.blePerdu).toBe(15);
    expect(ville.ble).toBe(0);
  });

  it('un grenier stocke 400 unités (REGLES.md)', () => {
    expect(CAPACITE_DUN_GRENIER).toBe(400);

    construire(ville, 'grenier', C, C);
    expect(capaciteDeStockage(ville)).toBe(400);

    construire(ville, 'grenier', C + 1, C);
    expect(capaciteDeStockage(ville)).toBe(800);
  });

  it('jette le surplus quand le grenier est plein', () => {
    construire(ville, 'grenier', C, C);
    construire(ville, 'ferme', C + 1, C);
    ville.ble = 395;

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.bleStocke).toBe(5);
    expect(rapport.blePerdu).toBe(10);
    expect(ville.ble).toBe(400);
  });
});

describe('consommation', () => {
  it('ne mange rien sans habitant', () => {
    expect(consommationDuMois(ville)).toBe(0);
  });

  it('arrondit au supérieur : 25 habitants mangent 3 unités, pas 2,5', () => {
    // On fabrique la villa à la main pour ne dépendre que du calcul.
    construire(ville, 'parcelle', C, C);
    lireCase(ville.carte, C, C).maison!.niveau = 'villa';

    expect(population(ville)).toBe(25);
    expect(consommationDuMois(ville)).toBe(3);
  });

  it('mange 1 unité pour 10 habitants', () => {
    construire(ville, 'parcelle', C, C);
    lireCase(ville.carte, C, C).maison!.niveau = 'maison';
    construire(ville, 'parcelle', C + 2, C);
    lireCase(ville.carte, C + 2, C).maison!.niveau = 'maison';

    expect(population(ville)).toBe(24);
    expect(consommationDuMois(ville)).toBe(3);
  });

  it('vide le grenier sans descendre sous zéro, et signale ce qui manque', () => {
    construire(ville, 'parcelle', C, C);
    lireCase(ville.carte, C, C).maison!.niveau = 'villa';
    ville.ble = 1;

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.bleConsomme).toBe(1);
    expect(rapport.bleManquant).toBe(2);
    expect(ville.ble).toBe(0);
  });
});

describe('impôts', () => {
  it('rapportent 1 denier par habitant au taux normal (REGLES.md)', () => {
    construire(ville, 'parcelle', C, C);
    lireCase(ville.carte, C, C).maison!.niveau = 'villa';
    ville.tresor = 0;

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.impots).toBe(25);
    expect(ville.tresor).toBe(25);
  });

  it('ne rapportent rien sans habitant', () => {
    ville.tresor = 0;

    passerUnMois(ville, jamais);

    expect(ville.tresor).toBe(0);
  });
});

describe('la date', () => {
  it('commence en an 1, mois 1', () => {
    expect(ville.date).toEqual({ an: AN_DE_DEPART, mois: MOIS_DE_DEPART });
    expect(ville.date).toEqual({ an: 1, mois: 1 });
  });

  it('avance d’un mois à chaque tick', () => {
    passerUnMois(ville, jamais);

    expect(ville.date).toEqual({ an: 1, mois: 2 });
  });

  it('change d’année après le douzième mois', () => {
    ville.date = { an: 1, mois: MOIS_PAR_AN };

    avancerLaDate(ville);

    expect(ville.date).toEqual({ an: 2, mois: 1 });
  });

  it('compte les mois écoulés depuis le départ', () => {
    passerDesMois(14);

    expect(ville.date).toEqual({ an: 2, mois: 3 });
    expect(moisEcoules(ville, { an: 1, mois: 1 })).toBe(14);
  });
});

describe('la famine fait redescendre les maisons', () => {
  it('une maison retombe en tente quand le blé s’épuise', () => {
    construire(ville, 'route', C, C - 1);
    construire(ville, 'parcelle', C, C);
    construire(ville, 'puits', C + 1, C);
    construire(ville, 'marche', C + 2, C);
    // Un petit stock, et aucune ferme pour le renouveler.
    ville.ble = 10;

    // Deux mois pour la tente, deux de plus pour la maison.
    passerDesMois(4);
    expect(lireCase(ville.carte, C, C).maison!.niveau).toBe('maison');
    expect(ville.ble).toBe(8);

    // Les 12 habitants mangent 2 unités par mois : au bout de 4 mois, ils
    // viennent de manger les 2 dernières unités.
    passerDesMois(4);

    expect(ville.ble).toBe(0);
    // Mais ce mois-là, les marchés ont distribué juste après la récolte, avant
    // le repas (REGLES.md, section 5) : la maison a été nourrie et tient.
    expect(lireCase(ville.carte, C, C).maison!.niveau).toBe('maison');

    // Le mois suivant, le grenier est vide dès la récolte : c'est la famine.
    const rapport = passerUnMois(ville, jamais);

    expect(rapport.nourritureDistribuee).toBe(false);
    expect(lireCase(ville.carte, C, C).maison!.niveau).toBe('tente');
  });
});

describe('douze mois sur une petite ville', () => {
  /**
   * La ville : une route, une parcelle, un puits, un marché, une ferme et un
   * grenier, tous alignés. Pas de temple ni de théâtre : l'habitation peut
   * donc monter jusqu'à « maison », pas jusqu'à « villa ».
   */
  beforeEach(() => {
    ville.tresor = 1500;
    ville.ble = 0;

    construire(ville, 'route', C, C - 1);
    construire(ville, 'parcelle', C, C);
    construire(ville, 'puits', C + 1, C);
    construire(ville, 'marche', C + 2, C);
    construire(ville, 'ferme', C + 3, C);
    construire(ville, 'grenier', C + 4, C);
  });

  it('a bien payé ses six bâtiments au départ', () => {
    // 5 + 10 + 60 + 180 + 150 + 220 = 625
    expect(ville.tresor).toBe(1500 - 625);
    expect(population(ville)).toBe(0);
  });

  it('monte en tente au 2e mois, puis en maison au 4e', () => {
    passerDesMois(2);
    expect(lireCase(ville.carte, C, C).maison!.niveau).toBe('tente');
    expect(population(ville)).toBe(5);

    passerDesMois(2);
    expect(lireCase(ville.carte, C, C).maison!.niveau).toBe('maison');
    expect(population(ville)).toBe(12);
  });

  it('arrive à l’an 2 mois 1 avec les bons compteurs', () => {
    passerDesMois(12);

    expect(ville.date).toEqual({ an: 2, mois: 1 });
    expect(population(ville)).toBe(12);
    // 8 mois d'impôts à 12 habitants, 2 mois à 5 : 875 + 96 + 10,
    // moins 12 mois d'entretien (puits 1 + marché 2 + ferme 2 + grenier 3 = 8)
    expect(ville.tresor).toBe(981 - 12 * 8);
    // 12 × 15 produits, moins ce qui a été mangé
    expect(ville.ble).toBe(162);
  });

  it('ne perd rien : le grenier n’est jamais plein en 12 mois', () => {
    let perdu = 0;

    for (let i = 0; i < 12; i += 1) {
      perdu += passerUnMois(ville, jamais).blePerdu;
    }

    expect(perdu).toBe(0);
  });
});

describe('compter les bâtiments', () => {
  it('compte ce qui est posé, et rien d’autre', () => {
    expect(compterBatiments(ville, 'ferme')).toBe(0);

    construire(ville, 'ferme', C, C);
    construire(ville, 'ferme', C + 1, C);
    construire(ville, 'grenier', C + 2, C);

    expect(compterBatiments(ville, 'ferme')).toBe(2);
    expect(compterBatiments(ville, 'grenier')).toBe(1);

    demolir(ville, C, C);

    expect(compterBatiments(ville, 'ferme')).toBe(1);
  });
});

describe('cohérence du rapport du mois', () => {
  it('l’impôt et la consommation comptent les mêmes habitants', () => {
    construire(ville, 'parcelle', C, C);
    lireCase(ville.carte, C, C).maison!.niveau = 'villa';
    construire(ville, 'parcelle', C + 2, C);
    lireCase(ville.carte, C + 2, C).maison!.niveau = 'tente';
    ville.ble = 100;

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.population).toBe(30);
    expect(rapport.impots).toBe(30);
    expect(rapport.bleConsomme).toBe(consommationPour(30));
    expect(rapport.bleConsomme).toBe(3);
  });

  it('consommationPour arrondit toujours au supérieur', () => {
    expect(consommationPour(0)).toBe(0);
    expect(consommationPour(1)).toBe(1);
    expect(consommationPour(10)).toBe(1);
    expect(consommationPour(11)).toBe(2);
    expect(consommationPour(120)).toBe(12);
  });

  it('le blé perdu plus le blé stocké font le blé produit', () => {
    construire(ville, 'ferme', C, C);
    construire(ville, 'grenier', C + 1, C);
    ville.ble = 395;

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.bleStocke + rapport.blePerdu).toBe(rapport.bleProduit);
  });
});

describe('les marchés distribuent juste après la récolte (REGLES.md, section 5)', () => {
  beforeEach(() => {
    construire(ville, 'route', C, C - 1);
    construire(ville, 'parcelle', C, C);
    construire(ville, 'puits', C + 1, C);
    construire(ville, 'marche', C + 2, C);
    lireCase(ville.carte, C, C).maison!.niveau = 'maison';
  });

  it('la récolte du mois suffit à nourrir, même si le grenier était vide avant', () => {
    construire(ville, 'ferme', C + 3, C);
    construire(ville, 'grenier', C + 4, C);
    ville.ble = 0;

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.nourritureDistribuee).toBe(true);
    expect(lireCase(ville.carte, C, C).maison!.niveau).toBe('maison');
  });

  it('le mois où l’on mange la dernière unité, la maison tient encore', () => {
    ville.ble = 2; // pile ce que mangent 12 habitants

    const rapport = passerUnMois(ville, jamais);

    expect(ville.ble).toBe(0);
    expect(rapport.nourritureDistribuee).toBe(true);
    expect(lireCase(ville.carte, C, C).maison!.niveau).toBe('maison');
  });

  it('grenier vide dès la récolte : pas de distribution, la maison redescend', () => {
    ville.ble = 0;

    const rapport = passerUnMois(ville, jamais);

    expect(rapport.nourritureDistribuee).toBe(false);
    expect(lireCase(ville.carte, C, C).maison!.niveau).toBe('tente');
  });
});
