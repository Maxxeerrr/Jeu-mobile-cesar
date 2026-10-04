import { beforeEach, describe, expect, it } from 'vitest';

import { BATIMENTS, type IdentifiantBatiment, TRESOR_DE_DEPART } from '../data/batiments';
import { type Terrain } from '../data/carte';
import { lireCase, lireTerrain } from './carte';
import {
  ACTIONS_ANNULABLES_GARDEES,
  annulerLaDerniereAction,
  construire,
  coutDe,
  creerVille,
  demolir,
  peutAnnuler,
  peutConstruire,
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
  it('commence avec 1 500 deniers, comme dans REGLES.md', () => {
    expect(ville.tresor).toBe(TRESOR_DE_DEPART);
    expect(ville.tresor).toBe(1500);
  });

  it('commence sans aucun bâtiment', () => {
    expect(ville.carte.cases.every((c) => c.batiment === null)).toBe(true);
  });
});

describe('coût des bâtiments', () => {
  // Recopié de REGLES.md, sections 3 et 11. Si ce tableau et REGLES.md divergent,
  // c'est le test qui doit sonner.
  const couts: Array<[IdentifiantBatiment, number]> = [
    ['route', 5],
    ['parcelle', 10],
    ['ferme', 150],
    ['grenier', 220],
    ['marche', 180],
    ['puits', 60],
    ['fontaine', 130],
    ['thermes', 280],
    ['temple', 300],
    ['grandTemple', 700],
    ['ecole', 250],
    ['theatre', 380],
    ['arene', 800],
    ['petitAutel', 90],
    ['bassin', 70],
    ['bains', 450],
    ['forum', 650],
    ['odeon', 140],
    ['vigiles', 100],
  ];

  it.each(couts)('%s coûte %i deniers', (batiment, cout) => {
    expect(coutDe(batiment)).toBe(cout);
  });

  it('couvre les dix-neuf bâtiments de REGLES.md', () => {
    expect(Object.keys(BATIMENTS)).toHaveLength(19);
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

    expect(ville.tresor).toBe(1500 - 60);
  });

  it('débite à chaque construction', () => {
    const cases = ville.carte.cases
      .map((c, i) => ({ c, x: i % ville.carte.largeur, y: Math.floor(i / ville.carte.largeur) }))
      .filter(({ c }) => c.terrain === 'herbe')
      .slice(0, 3);

    construire(ville, 'route', cases[0]!.x, cases[0]!.y);
    construire(ville, 'temple', cases[1]!.x, cases[1]!.y);
    construire(ville, 'ferme', cases[2]!.x, cases[2]!.y);

    expect(ville.tresor).toBe(1500 - 5 - 300 - 150);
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

    expect(ville.tresor).toBe(1500);
  });

  it('refuse sur l’eau', () => {
    const eau = premiereCase(ville, 'eau');
    const resultat = construire(ville, 'route', eau.x, eau.y);

    expect(resultat.ok === false && resultat.raison).toBe('terrain-interdit');
    expect(lireCase(ville.carte, eau.x, eau.y).batiment).toBeNull();
    expect(ville.tresor).toBe(1500);
  });

  it('refuse sur un rocher', () => {
    const rocher = premiereCase(ville, 'rocher');
    const resultat = construire(ville, 'route', rocher.x, rocher.y);

    expect(resultat.ok === false && resultat.raison).toBe('terrain-interdit');
    expect(ville.tresor).toBe(1500);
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
    expect(ville.tresor).toBe(1500 - 380);
  });

  it('libère la case : on peut reconstruire dessus', () => {
    construire(ville, 'temple', herbe.x, herbe.y);
    demolir(ville, herbe.x, herbe.y);

    expect(construire(ville, 'puits', herbe.x, herbe.y).ok).toBe(true);
  });

  it('refuse sur une case vide', () => {
    const resultat = demolir(ville, herbe.x, herbe.y);

    expect(resultat.ok === false && resultat.raison).toBe('case-vide');
    expect(ville.tresor).toBe(1500);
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
    expect(ville.tresor).toBe(1500);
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
  it('ne défait rien sur une ville neuve', () => {
    expect(peutAnnuler(ville)).toBe(false);
    expect(annulerLaDerniereAction(ville)).toBe(false);
  });

  it('enlève le bâtiment et rend l’argent', () => {
    construire(ville, 'temple', herbe.x, herbe.y);
    expect(ville.tresor).toBe(1500 - 300);

    expect(annulerLaDerniereAction(ville)).toBe(true);

    expect(lireCase(ville.carte, herbe.x, herbe.y).batiment).toBeNull();
    expect(ville.tresor).toBe(1500);
  });

  it('remet le bâtiment démoli et reprend l’argent', () => {
    construire(ville, 'temple', herbe.x, herbe.y);
    demolir(ville, herbe.x, herbe.y);
    const tresorApresDemolition = ville.tresor;

    annulerLaDerniereAction(ville);

    expect(lireCase(ville.carte, herbe.x, herbe.y).batiment).toBe('temple');
    expect(ville.tresor).toBe(tresorApresDemolition);
  });

  it('remet une habitation démolie à son niveau, pas à zéro', () => {
    construire(ville, 'parcelle', herbe.x, herbe.y);
    lireCase(ville.carte, herbe.x, herbe.y).maison!.niveau = 'villa';
    lireCase(ville.carte, herbe.x, herbe.y).maison!.moisDePatience = 1;

    demolir(ville, herbe.x, herbe.y);
    annulerLaDerniereAction(ville);

    expect(lireCase(ville.carte, herbe.x, herbe.y).maison).toEqual({
      niveau: 'villa',
      moisDePatience: 1,
    });
  });

  it('défait plusieurs actions, de la plus récente à la plus ancienne', () => {
    const a = premiereCase(ville, 'herbe');
    const autres = ville.carte.cases
      .map((c, i) => ({ c, x: i % ville.carte.largeur, y: Math.floor(i / ville.carte.largeur) }))
      .filter(({ c }) => c.terrain === 'herbe')
      .slice(1, 3);

    construire(ville, 'route', a.x, a.y);
    construire(ville, 'puits', autres[0]!.x, autres[0]!.y);
    construire(ville, 'temple', autres[1]!.x, autres[1]!.y);

    annulerLaDerniereAction(ville);
    expect(lireCase(ville.carte, autres[1]!.x, autres[1]!.y).batiment).toBeNull();
    expect(lireCase(ville.carte, autres[0]!.x, autres[0]!.y).batiment).toBe('puits');

    annulerLaDerniereAction(ville);
    annulerLaDerniereAction(ville);

    expect(ville.tresor).toBe(1500);
    expect(peutAnnuler(ville)).toBe(false);
  });

  it('ne retient pas une action refusée', () => {
    const eau = premiereCase(ville, 'eau');

    construire(ville, 'route', eau.x, eau.y);

    expect(peutAnnuler(ville)).toBe(false);
  });

  it('ne garde que les 50 dernières actions', () => {
    const cases = ville.carte.cases
      .map((c, i) => ({ c, x: i % ville.carte.largeur, y: Math.floor(i / ville.carte.largeur) }))
      .filter(({ c }) => c.terrain === 'herbe')
      .slice(0, ACTIONS_ANNULABLES_GARDEES + 10);

    for (const { x, y } of cases) {
      construire(ville, 'route', x, y);
    }

    expect(ville.historique).toHaveLength(ACTIONS_ANNULABLES_GARDEES);
  });

  it('la copie gardée est indépendante : modifier la case ne la change pas', () => {
    construire(ville, 'parcelle', herbe.x, herbe.y);
    construire(ville, 'route', herbe.x + 1, herbe.y);

    lireCase(ville.carte, herbe.x, herbe.y).maison!.niveau = 'villa';
    annulerLaDerniereAction(ville); // défait la route

    expect(lireCase(ville.carte, herbe.x, herbe.y).maison!.niveau).toBe('villa');
  });
});

describe('le blé meurt avec son grenier (REGLES.md, section 5)', () => {
  /** Des cases d'herbe libres, dans l'ordre de la carte. */
  function casesDHerbe(nombre: number): Array<{ x: number; y: number }> {
    return ville.carte.cases
      .map((c, i) => ({ c, x: i % ville.carte.largeur, y: Math.floor(i / ville.carte.largeur) }))
      .filter(({ c }) => c.terrain === 'herbe' && c.batiment === null)
      .slice(0, nombre);
  }

  it('démolir le seul grenier détruit tout le blé', () => {
    const [g] = casesDHerbe(1);

    construire(ville, 'grenier', g!.x, g!.y);
    ville.ble = 300;

    demolir(ville, g!.x, g!.y);

    expect(ville.ble).toBe(0);
  });

  it('avec deux greniers, on ne garde que ce que le dernier peut contenir', () => {
    const [g1, g2] = casesDHerbe(2);

    construire(ville, 'grenier', g1!.x, g1!.y);
    construire(ville, 'grenier', g2!.x, g2!.y);
    ville.ble = 700;

    demolir(ville, g1!.x, g1!.y);

    expect(ville.ble).toBe(400);
  });

  it('si le blé tient dans les greniers restants, rien n’est perdu', () => {
    const [g1, g2] = casesDHerbe(2);

    construire(ville, 'grenier', g1!.x, g1!.y);
    construire(ville, 'grenier', g2!.x, g2!.y);
    ville.ble = 250;

    demolir(ville, g1!.x, g1!.y);

    expect(ville.ble).toBe(250);
  });

  it('démolir autre chose qu’un grenier ne touche pas au blé', () => {
    const [g, t] = casesDHerbe(2);

    construire(ville, 'grenier', g!.x, g!.y);
    construire(ville, 'temple', t!.x, t!.y);
    ville.ble = 300;

    demolir(ville, t!.x, t!.y);

    expect(ville.ble).toBe(300);
  });

  it('↩ Retour rend le grenier ET le blé qu’il gardait', () => {
    const [g] = casesDHerbe(1);

    construire(ville, 'grenier', g!.x, g!.y);
    ville.ble = 300;
    demolir(ville, g!.x, g!.y);
    expect(ville.ble).toBe(0);

    annulerLaDerniereAction(ville);

    expect(lireCase(ville.carte, g!.x, g!.y).batiment).toBe('grenier');
    expect(ville.ble).toBe(300);
  });
});

describe('↩ Retour après que des mois ont passé', () => {
  it('rend le prix du bâtiment sans effacer les impôts gagnés depuis', () => {
    // Défaut trouvé en fusionnant main : le trésor était remis à sa valeur
    // d'avant l'action, ce qui effaçait tous les revenus des mois écoulés.
    construire(ville, 'route', herbe.x, herbe.y);
    const apresRoute = ville.tresor;

    // Des mois passent et rapportent 120 deniers.
    ville.tresor += 120;

    annulerLaDerniereAction(ville);

    expect(ville.tresor).toBe(apresRoute + 120 + 5);
  });

  it('défaire une démolition ne reprend rien : démolir n’avait rien rendu', () => {
    construire(ville, 'temple', herbe.x, herbe.y);
    demolir(ville, herbe.x, herbe.y);
    ville.tresor += 50;
    const avantRetour = ville.tresor;

    annulerLaDerniereAction(ville);

    expect(ville.tresor).toBe(avantRetour);
  });
});
