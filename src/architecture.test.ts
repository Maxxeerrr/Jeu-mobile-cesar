import { describe, expect, it } from 'vitest';

/**
 * Ce test ne vérifie pas le jeu : il vérifie que le **rangement** du projet
 * tient, comme décrit dans CLAUDE.md.
 *
 * Il tourne à chaque `npm test`. Si un jour un import part au mauvais endroit,
 * il sonne tout de suite — sans quoi les dossiers finissent mélangés au bout
 * de quelques mois, et plus rien n'est testable sans Phaser.
 */

// Vite nous donne le contenu de chaque fichier du projet sous forme de texte.
const FICHIERS: Record<string, string> = import.meta.glob('./**/*.ts', {
  query: '?raw',
  import: 'default',
  eager: true,
});

/** Le seul fichier de src/sim/ qui n'a pas de tests à lui : il sert aux tests. */
const AIDES_DE_TEST = './sim/aides-de-test.ts';

function fichiersDe(dossier: string): string[] {
  return Object.keys(FICHIERS).filter((chemin) => chemin.startsWith(`./${dossier}/`));
}

function importsDe(fichier: string): string[] {
  return [...FICHIERS[fichier]!.matchAll(/from\s+'([^']+)'/g)].map((m) => m[1]!);
}

describe('rangement du projet (CLAUDE.md)', () => {
  it('trouve bien les fichiers du projet', () => {
    // Garde-fou du garde-fou : si la lecture des fichiers cassait,
    // tous les tests ci-dessous passeraient sans rien vérifier.
    expect(fichiersDe('sim').length).toBeGreaterThan(0);
    expect(fichiersDe('data').length).toBeGreaterThan(0);
    expect(fichiersDe('game').length).toBeGreaterThan(0);
  });

  it('src/sim/ n’importe jamais Phaser', () => {
    for (const fichier of fichiersDe('sim')) {
      expect(importsDe(fichier), `${fichier} importe Phaser`).not.toContain('phaser');
    }
  });

  it('src/data/ n’importe jamais Phaser', () => {
    for (const fichier of fichiersDe('data')) {
      expect(importsDe(fichier), `${fichier} importe Phaser`).not.toContain('phaser');
    }
  });

  it('src/sim/ et src/data/ ne remontent jamais vers src/game/', () => {
    for (const dossier of ['sim', 'data']) {
      for (const fichier of fichiersDe(dossier)) {
        const fautifs = importsDe(fichier).filter((i) => i.includes('game/'));

        expect(fautifs, `${fichier} va chercher dans game/`).toEqual([]);
      }
    }
  });

  it('src/data/ ne dépend de rien d’autre que de src/data/', () => {
    for (const fichier of fichiersDe('data')) {
      const externes = importsDe(fichier).filter((i) => i.startsWith('..'));

      expect(externes, `${fichier} sort du dossier data/`).toEqual([]);
    }
  });

  it('src/sim/ ne nomme jamais un bâtiment, un service ou un niveau en dur', () => {
    // Sans cette règle, ajouter un bâtiment ou un niveau d'habitation
    // obligerait à retoucher la simulation. Tout doit passer par src/data/.
    const interdits =
      /'(eau|nourriture|religion|divertissement|parcelle|tente|villa|route|puits|marche|temple|theatre|ferme|grenier)'/;

    for (const fichier of fichiersDe('sim')) {
      if (fichier.endsWith('.test.ts') || fichier === AIDES_DE_TEST) {
        continue;
      }

      expect(
        FICHIERS[fichier]!.match(interdits)?.[0] ?? null,
        `${fichier} nomme du contenu de jeu en dur`,
      ).toBeNull();
    }
  });

  it('chaque fichier de src/sim/ a son fichier de tests', () => {
    const fichiers = fichiersDe('sim');
    const sources = fichiers.filter((f) => !f.endsWith('.test.ts') && f !== AIDES_DE_TEST);

    for (const source of sources) {
      const attendu = source.replace(/\.ts$/, '.test.ts');

      expect(fichiers, `il manque ${attendu.replace('./', 'src/')}`).toContain(attendu);
    }
  });

  it('les aides de test ne servent qu’aux tests', () => {
    const utilisateurs = Object.keys(FICHIERS).filter(
      (fichier) =>
        fichier !== AIDES_DE_TEST &&
        !fichier.endsWith('.test.ts') &&
        importsDe(fichier).some((i) => i.includes('aides-de-test')),
    );

    expect(utilisateurs, 'du code du jeu importe les aides de test').toEqual([]);
  });
});
