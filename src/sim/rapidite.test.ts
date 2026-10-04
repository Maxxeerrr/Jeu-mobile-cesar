import { describe, expect, it } from 'vitest';

import { jamais } from './hasard';
import { population } from './maisons';
import { passerUnMois } from './temps';
import { construire, creerVille } from './ville';

/**
 * Garde-fou de rapidité.
 *
 * La couverture des services est recalculée à la demande, sans rien garder en
 * mémoire : c'est ce qui garantit qu'elle n'est jamais périmée. Ce test vérifie
 * que ce choix reste tenable — mesuré à 6 ms par mois pour une ville deux fois
 * plus grande que l'objectif du scénario (500 habitants).
 *
 * S'il se met à échouer un jour, c'est le signe qu'il faut revoir le calcul
 * des rayons, pas monter le seuil.
 */
describe('rapidité de la simulation', () => {
  it('un mois coûte largement moins qu’un battement d’horloge', () => {
    const ville = creerVille();
    ville.tresor = 1000000;

    let poses = 0;

    for (let y = 12; y < 30 && poses < 200; y += 1) {
      for (let x = 12; x < 30 && poses < 200; x += 1) {
        if (construire(ville, x % 3 === 0 ? 'route' : 'parcelle', x, y).ok) {
          poses += 1;
        }
      }
    }

    construire(ville, 'puits', 20, 11);
    construire(ville, 'marche', 21, 11);
    construire(ville, 'temple', 22, 11);
    construire(ville, 'theatre', 23, 11);
    ville.ble = 100000;

    for (let i = 0; i < 24; i += 1) {
      passerUnMois(ville, jamais);
    }

    const debut = performance.now();

    for (let i = 0; i < 20; i += 1) {
      passerUnMois(ville, jamais);
    }

    const parMois = (performance.now() - debut) / 20;

    console.log(
      `  → ${poses} bâtiments, ${population(ville)} habitants : ${parMois.toFixed(1)} ms par mois`,
    );

    expect(parMois).toBeLessThan(500);
  });
});
