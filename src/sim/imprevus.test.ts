import { beforeEach, describe, expect, it } from 'vitest';

import { CENTRE_ESSAI as C, villeDEssai } from './aides-de-test';
import { creerCarteDepuisDessin, lireCase } from './carte';
import { jamais, tiragesFixes, toujours } from './hasard';
import {
  auBordDeLEau,
  chanceDEffondrement,
  chanceDeFeu,
  estDansUnQuartierDense,
  estVieux,
  peutBruler,
  productionDeLaFerme,
  subirLesImprevus,
  vieillirLaVille,
} from './imprevus';
import { population } from './maisons';
import { passerUnMois } from './temps';
import { annulerLaDerniereAction, construire, demolir, type Ville } from './ville';

let ville: Ville;

beforeEach(() => {
  ville = villeDEssai();
  // Le mois 2 : ni tirage de crue (mois 4) ni de récolte (mois 1).
  ville.date = { an: 1, mois: 2 };
});

/** Une ville d'essai avec une rivière verticale en x = 0. */
function villeAvecRiviere(): Ville {
  return {
    ...villeDEssai(),
    date: { an: 1, mois: 2 },
    carte: creerCarteDepuisDessin(Array.from({ length: 12 }, () => '~' + '.'.repeat(11))),
  };
}

function poserUneTente(x: number, y: number): void {
  construire(ville, 'parcelle', x, y);
  lireCase(ville.carte, x, y).maison!.niveau = 'tente';
}

describe('ce qui peut brûler (REGLES.md, 11.1)', () => {
  it('tout bâtiment et toute habitation occupée, mais ni route ni parcelle vide', () => {
    construire(ville, 'route', 0, 0);
    construire(ville, 'parcelle', 1, 0);
    construire(ville, 'temple', 2, 0);
    poserUneTente(3, 0);

    expect(peutBruler(lireCase(ville.carte, 0, 0))).toBe(false);
    expect(peutBruler(lireCase(ville.carte, 1, 0))).toBe(false);
    expect(peutBruler(lireCase(ville.carte, 2, 0))).toBe(true);
    expect(peutBruler(lireCase(ville.carte, 3, 0))).toBe(true);
  });
});

describe('risque de feu (REGLES.md, 11.1)', () => {
  it('1 % par mois, loin de toute eau', () => {
    construire(ville, 'temple', C, C);

    expect(chanceDeFeu(ville, C, C)).toBe(0.01);
  });

  it('divisé par 2 dans le rayon d’un puits', () => {
    construire(ville, 'temple', C, C);
    construire(ville, 'puits', C + 3, C);

    expect(chanceDeFeu(ville, C, C)).toBe(0.005);
  });

  it('divisé par 2 à 2 cases de la rivière, pas à 3', () => {
    ville = villeAvecRiviere();

    expect(chanceDeFeu(ville, 2, 5)).toBe(0.005);
    expect(chanceDeFeu(ville, 3, 5)).toBe(0.01);
  });

  it('le puits et la rivière ne se cumulent pas', () => {
    ville = villeAvecRiviere();
    construire(ville, 'puits', 3, 5);

    expect(chanceDeFeu(ville, 2, 5)).toBe(0.005);
  });
});

describe('incendies', () => {
  it('un tirage réussi met le feu au bâtiment', () => {
    construire(ville, 'temple', C, C);

    const imprevus = subirLesImprevus(ville, toujours);

    expect(imprevus.nouveauxFeux).toEqual([{ x: C, y: C }]);
    expect(lireCase(ville.carte, C, C).enFeu).toBe(true);
  });

  it('sans tirage réussi, rien ne brûle', () => {
    construire(ville, 'temple', C, C);

    expect(subirLesImprevus(ville, jamais).nouveauxFeux).toEqual([]);
  });

  it('un feu sans vigiles détruit le bâtiment le mois suivant', () => {
    construire(ville, 'temple', C, C);
    lireCase(ville.carte, C, C).enFeu = true;

    const imprevus = subirLesImprevus(ville, jamais);

    expect(imprevus.batimentsBrules).toEqual([{ x: C, y: C, batiment: 'temple' }]);
    expect(lireCase(ville.carte, C, C).batiment).toBeNull();
    expect(lireCase(ville.carte, C, C).enFeu).toBe(false);
  });

  it('un poste de vigiles à portée éteint le feu : le bâtiment est sauvé', () => {
    construire(ville, 'temple', C, C);
    construire(ville, 'vigiles', C + 4, C);
    lireCase(ville.carte, C, C).enFeu = true;

    const imprevus = subirLesImprevus(ville, jamais);

    expect(imprevus.feuxEteints).toEqual([{ x: C, y: C }]);
    expect(lireCase(ville.carte, C, C).batiment).toBe('temple');
    expect(lireCase(ville.carte, C, C).enFeu).toBe(false);
  });

  it('des vigiles trop loin (5 cases) ne sauvent rien', () => {
    construire(ville, 'temple', C, C);
    construire(ville, 'vigiles', C + 5, C);
    lireCase(ville.carte, C, C).enFeu = true;

    subirLesImprevus(ville, jamais);

    expect(lireCase(ville.carte, C, C).batiment).toBeNull();
  });

  it('le feu peut gagner les 4 voisins du bâtiment brûlé (25 % chacun)', () => {
    construire(ville, 'temple', C, C);
    construire(ville, 'ecole', C, C - 1); // en haut
    construire(ville, 'ecole', C + 1, C); // à droite
    construire(ville, 'ecole', C + 1, C + 1); // en diagonale : jamais touché
    lireCase(ville.carte, C, C).enFeu = true;

    // Tirages de propagation : le haut (réussi), puis la droite (raté).
    const imprevus = subirLesImprevus(ville, tiragesFixes([0.24, 0.25]));

    expect(imprevus.nouveauxFeux).toEqual([{ x: C, y: C - 1 }]);
    expect(lireCase(ville.carte, C, C - 1).enFeu).toBe(true);
    expect(lireCase(ville.carte, C + 1, C).enFeu).toBe(false);
    expect(lireCase(ville.carte, C + 1, C + 1).enFeu).toBe(false);
  });

  it('en jeu : on a un mois pour poser des vigiles', () => {
    construire(ville, 'temple', C, C);

    passerUnMois(ville, toujours);
    expect(lireCase(ville.carte, C, C).enFeu).toBe(true);

    construire(ville, 'vigiles', C + 1, C);
    const rapport = passerUnMois(ville, jamais);

    expect(rapport.imprevus.feuxEteints).toEqual([{ x: C, y: C }]);
    expect(lireCase(ville.carte, C, C).batiment).toBe('temple');
  });

  it('« ↩ Retour » après une démolition rend aussi le feu', () => {
    construire(ville, 'temple', C, C);
    lireCase(ville.carte, C, C).enFeu = true;

    demolir(ville, C, C);
    annulerLaDerniereAction(ville);

    expect(lireCase(ville.carte, C, C).enFeu).toBe(true);
  });
});

describe('crue et fermes au bord de l’eau (REGLES.md, 11.2)', () => {
  beforeEach(() => {
    ville = villeAvecRiviere();
  });

  it('une ferme qui touche l’eau par un côté produit 20, les autres 15', () => {
    construire(ville, 'ferme', 1, 5);
    construire(ville, 'ferme', 2, 5);

    expect(auBordDeLEau(ville, 1, 5)).toBe(true);
    expect(productionDeLaFerme(ville, 1, 5)).toBe(20);
    expect(productionDeLaFerme(ville, 2, 5)).toBe(15);
  });

  it('la crue n’arrive qu’au mois 4', () => {
    construire(ville, 'ferme', 1, 5);

    // Un seul bâtiment : un tirage de feu (raté), puis aucun autre tirage.
    expect(subirLesImprevus(ville, tiragesFixes([0.99, 0])).crue).toBe(false);
  });

  it('au mois 4, une crue (20 %) inonde les fermes au bord de l’eau seulement', () => {
    construire(ville, 'ferme', 1, 5);
    construire(ville, 'ferme', 3, 5);
    ville.date = { an: 1, mois: 4 };

    // Deux tirages de feu (ratés), puis la crue (réussie : 0,19 < 0,2).
    const imprevus = subirLesImprevus(ville, tiragesFixes([0.99, 0.99, 0.19]));

    expect(imprevus.crue).toBe(true);
    expect(imprevus.fermesInondees).toEqual([{ x: 1, y: 5 }]);
    expect(productionDeLaFerme(ville, 1, 5)).toBe(0);
    expect(productionDeLaFerme(ville, 3, 5)).toBe(15);
  });

  it('une ferme inondée ne produit rien pendant 3 mois, puis repart', () => {
    construire(ville, 'ferme', 1, 5);
    construire(ville, 'grenier', 5, 5);
    ville.ble = 0;
    lireCase(ville.carte, 1, 5).moisDInondation = 3;

    const productions = [1, 2, 3, 4].map(() => passerUnMois(ville, jamais).bleProduit);

    expect(productions).toEqual([0, 0, 0, 20]);
  });
});

describe('mauvaise récolte (REGLES.md, 11.3)', () => {
  it('se tire au mois 1, avec 15 % de chance', () => {
    ville.date = { an: 2, mois: 1 };

    expect(subirLesImprevus(ville, tiragesFixes([0.14])).mauvaiseRecolteAnnoncee).toBe(true);
    expect(ville.mauvaiseRecolte).toBe(true);
  });

  it('une bonne année efface la mauvaise récolte de l’année d’avant', () => {
    ville.date = { an: 2, mois: 1 };
    ville.mauvaiseRecolte = true;

    subirLesImprevus(ville, tiragesFixes([0.15]));

    expect(ville.mauvaiseRecolte).toBe(false);
  });

  it('dure toute l’année : pas de nouveau tirage les autres mois', () => {
    ville.mauvaiseRecolte = true;

    subirLesImprevus(ville, jamais);

    expect(ville.mauvaiseRecolte).toBe(true);
  });

  it('divise la production par 2, arrondi vers le bas', () => {
    ville = villeAvecRiviere();
    construire(ville, 'ferme', 1, 5);
    construire(ville, 'ferme', 3, 5);
    ville.mauvaiseRecolte = true;

    expect(productionDeLaFerme(ville, 3, 5)).toBe(7);
    expect(productionDeLaFerme(ville, 1, 5)).toBe(10);
  });
});

describe('épidémie (REGLES.md, 11.4)', () => {
  /** Un carré de 3 × 3 tentes : chacune a 8 voisines à 2 cases ou moins. */
  function poserUnQuartier(x0: number, y0: number): void {
    for (let y = y0; y < y0 + 3; y += 1) {
      for (let x = x0; x < x0 + 3; x += 1) {
        poserUneTente(x, y);
      }
    }
  }

  it('un quartier est dense à partir de 8 voisines', () => {
    poserUnQuartier(0, 0);

    expect(estDansUnQuartierDense(ville, 0, 0)).toBe(true);

    lireCase(ville.carte, 2, 2).maison!.niveau = 'parcelle';

    expect(estDansUnQuartierDense(ville, 0, 0)).toBe(false);
  });

  it('une épidémie vide l’habitation et ses voisines sans hygiène', () => {
    poserUnQuartier(0, 0);
    // Une tente à 2 cases du quartier, mais hors du rayon de l'épidémie
    // de la première tente touchée (0, 0) : elle est à 4 cases.
    poserUneTente(4, 0);

    // 10 tirages de feu (ratés), puis l'épidémie sur la tente (0, 0).
    const imprevus = subirLesImprevus(ville, tiragesFixes([...Array(10).fill(0.99), 0.01]));

    expect(imprevus.epidemie).toHaveLength(9);
    expect(lireCase(ville.carte, 4, 0).maison!.niveau).toBe('tente');
    expect(population(ville)).toBe(5);
  });

  it('l’hygiène protège : pas d’épidémie près de thermes', () => {
    poserUnQuartier(0, 0);
    construire(ville, 'thermes', 3, 3);

    expect(subirLesImprevus(ville, toujours).epidemie).toEqual([]);
  });
});

describe('effondrement (REGLES.md, 11.5)', () => {
  it('un bâtiment est vieux au-delà de 60 mois', () => {
    construire(ville, 'temple', C, C);
    const temple = lireCase(ville.carte, C, C);

    temple.age = 60;
    expect(estVieux(temple)).toBe(false);

    temple.age = 61;
    expect(estVieux(temple)).toBe(true);
  });

  it('jeune et sans dette : aucun risque ; vieux : 2 %', () => {
    construire(ville, 'temple', C, C);
    const temple = lireCase(ville.carte, C, C);

    expect(chanceDEffondrement(ville, temple)).toBe(0);

    temple.age = 61;
    expect(chanceDEffondrement(ville, temple)).toBe(0.02);
  });

  it('en dette : 2 % pour un jeune, 4 % pour un vieux', () => {
    construire(ville, 'temple', C, C);
    const temple = lireCase(ville.carte, C, C);
    ville.tresor = -1;

    expect(chanceDEffondrement(ville, temple)).toBe(0.02);

    temple.age = 61;
    expect(chanceDEffondrement(ville, temple)).toBe(0.04);
  });

  it('les routes et les habitations ne s’effondrent jamais', () => {
    construire(ville, 'route', 0, 0);
    poserUneTente(1, 0);
    ville.tresor = -1;
    lireCase(ville.carte, 0, 0).age = 100;
    lireCase(ville.carte, 1, 0).age = 100;

    expect(chanceDEffondrement(ville, lireCase(ville.carte, 0, 0))).toBe(0);
    expect(chanceDEffondrement(ville, lireCase(ville.carte, 1, 0))).toBe(0);
  });

  it('un effondrement détruit le bâtiment', () => {
    construire(ville, 'temple', C, C);
    lireCase(ville.carte, C, C).age = 61;

    // Le tirage de feu (raté), puis l'effondrement (réussi).
    const imprevus = subirLesImprevus(ville, tiragesFixes([0.99, 0.01]));

    expect(imprevus.effondrements).toEqual([{ x: C, y: C, batiment: 'temple' }]);
    expect(lireCase(ville.carte, C, C).batiment).toBeNull();
  });
});

describe('vieillissement', () => {
  it('chaque mois, les bâtiments prennent 1 mois et les inondations reculent', () => {
    construire(ville, 'ferme', C, C);
    lireCase(ville.carte, C, C).moisDInondation = 2;

    vieillirLaVille(ville);

    expect(lireCase(ville.carte, C, C).age).toBe(1);
    expect(lireCase(ville.carte, C, C).moisDInondation).toBe(1);
  });

  it('un bâtiment neuf a 0 mois, et vieillit avec le temps', () => {
    construire(ville, 'temple', C, C);
    expect(lireCase(ville.carte, C, C).age).toBe(0);

    for (let i = 0; i < 12; i += 1) {
      passerUnMois(ville, jamais);
    }

    expect(lireCase(ville.carte, C, C).age).toBe(12);
  });

  it('reconstruire remet l’âge à 0', () => {
    construire(ville, 'temple', C, C);
    lireCase(ville.carte, C, C).age = 70;

    demolir(ville, C, C);
    construire(ville, 'temple', C, C);

    expect(lireCase(ville.carte, C, C).age).toBe(0);
  });
});
