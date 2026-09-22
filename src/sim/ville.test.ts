import { beforeEach, describe, expect, it } from 'vitest';

import { BATIMENTS, type IdentifiantBatiment, TRESOR_DE_DEPART } from '../data/batiments';
import { type Terrain } from '../data/carte';
import { lireCase, lireTerrain } from './carte';
import {
  construire,
  coutDe,
  creerVille,
  defaireLaDerniereAction,
  demolir,
  peutConstruire,
  peutDefaire,
  peutDemolir,
  type Ville,
} from './ville';

/**
 * Cherche la première case d'un terrain donné.
 * On ne code aucune coordonnée en dur : comme ça, ces tests restent valables
 * même si le dessin de la carte est modifié.
 */
function premiereCase(ville: Ville, terrain: Terrain): { x: number; y: number } {
  for (let y = 0; y < ville.carte.hauteur; y += 1) {
    for (let x = 0; x < ville.carte.largeur; x += 1) {
      if (lireTerrain(ville.carte, x, y) === terrain) {
        return { x, y };
      }
    }
  }

  throw new Error(`Aucune case « ${terrain} » sur la carte.`);
}

let ville: Ville;
let herbe: { x: number; y: number };

beforeEach(() => {
  ville = creerVille();
  herbe = premiereCase(ville, 'herbe');
});

describe('nouvelle ville', () => {
  it('commence avec 3 000 deniers, comme dans REGLES.md', () => {
    expect(ville.tresor).toBe(TRESOR_DE_DEPART);
    expect(ville.tresor).toBe(3000);
  });

  it('commence sans aucun bâtiment', () => {
    expect(ville.carte.cases.every((c) => c.batiment === null)).toBe(true);
  });
});

describe('coût des bâtiments', () => {
  // Recopié de REGLES.md, section 3. Si ce tableau et REGLES.md divergent,
  // c'est le test qui doit sonner.
  const couts: Array<[IdentifiantBatiment, number]> = [
    ['route', 5],
    ['parcelle', 10],
    ['puits', 40],
    ['ferme', 100],
    ['grenier', 150],
    ['marche', 120],
    ['temple', 200],
    ['theatre', 250],
  ];

  it.each(couts)('%s coûte %i deniers', (batiment, cout) => {
    expect(coutDe(batiment)).toBe(cout);
  });

  it('couvre les huit bâtiments de REGLES.md', () => {
    expect(Object.keys(BATIMENTS)).toHaveLength(8);
  });
});

describe('construire', () => {
  it('pose le bâtiment sur la case', () => {
    const resultat = construire(ville, 'puits', herbe.x, herbe.y);

    expect(resultat.ok).toBe(true);
    expect(lireCase(ville.carte, herbe.x, herbe.y).batiment).toBe('puits');
  });

  it('débite le trésor du coût exact', () => {
    construire(ville, 'puits', herbe.x, herbe.y);

    expect(ville.tresor).toBe(3000 - 40);
  });

  it('débite à chaque construction', () => {
    const cases = ville.carte.cases
      .map((c, i) => ({ c, x: i % ville.carte.largeur, y: Math.floor(i / ville.carte.largeur) }))
      .filter(({ c }) => c.terrain === 'herbe')
      .slice(0, 3);

    construire(ville, 'route', cases[0]!.x, cases[0]!.y);
    construire(ville, 'temple', cases[1]!.x, cases[1]!.y);
    construire(ville, 'ferme', cases[2]!.x, cases[2]!.y);

    expect(ville.tresor).toBe(3000 - 5 - 200 - 100);
  });

  it('accepte quand le trésor vaut exactement le coût', () => {
    ville.tresor = 5;

    expect(construire(ville, 'route', herbe.x, herbe.y).ok).toBe(true);
    expect(ville.tresor).toBe(0);
  });
});

describe('refus de construire', () => {
  it('refuse en dehors de la carte, sur les quatre bords', () => {
    for (const [x, y] of [
      [-1, 0],
      [0, -1],
      [32, 0],
      [0, 32],
    ]) {
      const resultat = construire(ville, 'route', x!, y!);

      expect(resultat.ok).toBe(false);
      expect(resultat.ok === false && resultat.raison).toBe('hors-carte');
    }

    expect(ville.tresor).toBe(3000);
  });

  it('refuse sur l’eau', () => {
    const eau = premiereCase(ville, 'eau');
    const resultat = construire(ville, 'route', eau.x, eau.y);

    expect(resultat.ok === false && resultat.raison).toBe('terrain-interdit');
    expect(lireCase(ville.carte, eau.x, eau.y).batiment).toBeNull();
    expect(ville.tresor).toBe(3000);
  });

  it('refuse sur un rocher', () => {
    const rocher = premiereCase(ville, 'rocher');
    const resultat = construire(ville, 'route', rocher.x, rocher.y);

    expect(resultat.ok === false && resultat.raison).toBe('terrain-interdit');
    expect(ville.tresor).toBe(3000);
  });

  it('refuse sur une case déjà occupée, et ne remplace pas le bâtiment', () => {
    construire(ville, 'puits', herbe.x, herbe.y);
    const tresorApresLePuits = ville.tresor;

    const resultat = construire(ville, 'temple', herbe.x, herbe.y);

    expect(resultat.ok === false && resultat.raison).toBe('case-occupee');
    expect(lireCase(ville.carte, herbe.x, herbe.y).batiment).toBe('puits');
    expect(ville.tresor).toBe(tresorApresLePuits);
  });

  it('refuse s’il manque un seul denier', () => {
    ville.tresor = 4;

    const resultat = construire(ville, 'route', herbe.x, herbe.y);

    expect(resultat.ok === false && resultat.raison).toBe('fonds-insuffisants');
    expect(lireCase(ville.carte, herbe.x, herbe.y).batiment).toBeNull();
    expect(ville.tresor).toBe(4);
  });

  it('donne un message lisible avec chaque refus', () => {
    const resultat = construire(ville, 'route', -1, -1);

    expect(resultat.ok === false && resultat.message.length).toBeGreaterThan(0);
  });
});

describe('démolir', () => {
  it('enlève le bâtiment de la case', () => {
    construire(ville, 'temple', herbe.x, herbe.y);

    const resultat = demolir(ville, herbe.x, herbe.y);

    expect(resultat.ok).toBe(true);
    expect(lireCase(ville.carte, herbe.x, herbe.y).batiment).toBeNull();
  });

  it('ne rembourse rien : 0 % (REGLES.md)', () => {
    construire(ville, 'theatre', herbe.x, herbe.y);
    const tresorApresConstruction = ville.tresor;

    demolir(ville, herbe.x, herbe.y);

    expect(ville.tresor).toBe(tresorApresConstruction);
    expect(ville.tresor).toBe(3000 - 250);
  });

  it('libère la case : on peut reconstruire dessus', () => {
    construire(ville, 'temple', herbe.x, herbe.y);
    demolir(ville, herbe.x, herbe.y);

    expect(construire(ville, 'puits', herbe.x, herbe.y).ok).toBe(true);
  });

  it('refuse sur une case vide', () => {
    const resultat = demolir(ville, herbe.x, herbe.y);

    expect(resultat.ok === false && resultat.raison).toBe('case-vide');
    expect(ville.tresor).toBe(3000);
  });

  it('refuse en dehors de la carte', () => {
    const resultat = demolir(ville, 99, 99);

    expect(resultat.ok === false && resultat.raison).toBe('hors-carte');
  });
});

describe('peutConstruire et peutDemolir ne changent rien', () => {
  it('peutConstruire laisse la ville intacte', () => {
    const verdict = peutConstruire(ville, 'puits', herbe.x, herbe.y);

    expect(verdict.ok).toBe(true);
    expect(ville.tresor).toBe(3000);
    expect(lireCase(ville.carte, herbe.x, herbe.y).batiment).toBeNull();
  });

  it('peutDemolir laisse la ville intacte', () => {
    construire(ville, 'puits', herbe.x, herbe.y);

    const verdict = peutDemolir(ville, herbe.x, herbe.y);

    expect(verdict.ok).toBe(true);
    expect(lireCase(ville.carte, herbe.x, herbe.y).batiment).toBe('puits');
  });
});

describe('défaire la dernière action', () => {
  it('refuse quand il n’y a rien à défaire', () => {
    expect(peutDefaire(ville)).toBe(false);

    const resultat = defaireLaDerniereAction(ville);

    expect(resultat.ok).toBe(false);
    expect(resultat.ok === false && resultat.raison).toBe('rien-a-defaire');
  });

  it('annule une construction et rend l’argent', () => {
    construire(ville, 'temple', herbe.x, herbe.y);
    expect(ville.tresor).toBe(TRESOR_DE_DEPART - coutDe('temple'));

    expect(defaireLaDerniereAction(ville).ok).toBe(true);

    expect(lireCase(ville.carte, herbe.x, herbe.y).batiment).toBeNull();
    expect(ville.tresor).toBe(TRESOR_DE_DEPART);
    expect(peutDefaire(ville)).toBe(false);
  });

  it('annule une démolition et remet le bâtiment', () => {
    construire(ville, 'puits', herbe.x, herbe.y);
    const tresorApresConstruction = ville.tresor;

    demolir(ville, herbe.x, herbe.y);
    expect(defaireLaDerniereAction(ville).ok).toBe(true);

    expect(lireCase(ville.carte, herbe.x, herbe.y).batiment).toBe('puits');
    expect(ville.tresor).toBe(tresorApresConstruction);
  });

  it('remet l’habitation comme elle était', () => {
    construire(ville, 'parcelle', herbe.x, herbe.y);
    const maison = lireCase(ville.carte, herbe.x, herbe.y).maison!;
    maison.niveau = 'villa';

    demolir(ville, herbe.x, herbe.y);
    expect(defaireLaDerniereAction(ville).ok).toBe(true);

    expect(lireCase(ville.carte, herbe.x, herbe.y).maison?.niveau).toBe('villa');
  });

  it('ne garde pas de lien vers l’habitation d’origine', () => {
    construire(ville, 'parcelle', herbe.x, herbe.y);
    lireCase(ville.carte, herbe.x, herbe.y).maison!.niveau = 'tente';

    demolir(ville, herbe.x, herbe.y);
    defaireLaDerniereAction(ville);
    lireCase(ville.carte, herbe.x, herbe.y).maison!.niveau = 'villa';

    // Défaire à nouveau doit revenir à la case vide, pas à un état bricolé.
    expect(defaireLaDerniereAction(ville).ok).toBe(true);
    expect(lireCase(ville.carte, herbe.x, herbe.y).batiment).toBeNull();
  });

  it('se défait action par action, en remontant le temps', () => {
    construire(ville, 'route', herbe.x, herbe.y);
    construire(ville, 'puits', herbe.x + 1, herbe.y);

    expect(defaireLaDerniereAction(ville).ok).toBe(true);
    expect(lireCase(ville.carte, herbe.x + 1, herbe.y).batiment).toBeNull();
    expect(lireCase(ville.carte, herbe.x, herbe.y).batiment).toBe('route');

    expect(defaireLaDerniereAction(ville).ok).toBe(true);
    expect(lireCase(ville.carte, herbe.x, herbe.y).batiment).toBeNull();
    expect(ville.tresor).toBe(TRESOR_DE_DEPART);
  });

  it('ne retient rien quand l’action a été refusée', () => {
    expect(construire(ville, 'temple', -1, 0).ok).toBe(false);

    expect(peutDefaire(ville)).toBe(false);
  });
});
