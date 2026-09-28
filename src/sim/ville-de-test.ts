import {
  DESSIN_VILLE_DE_TEST,
  ORIGINE_VILLE_DE_TEST,
  SYMBOLE_BATIMENT,
} from '../data/ville-de-test';
import { construire, creerVille, type Ville } from './ville';

/**
 * Crée la ville de test : la carte de départ, puis chaque bâtiment du dessin
 * de `src/data/ville-de-test.ts`, posé avec la vraie fonction `construire`
 * (le trésor paie donc chaque bâtiment).
 *
 * Lève une erreur si une construction est refusée : ça voudrait dire que le
 * dessin tombe sur l'eau, sur un rocher, ou coûte trop cher.
 */
export function creerVilleDeTest(): Ville {
  const ville = creerVille();

  DESSIN_VILLE_DE_TEST.forEach((ligne, dy) => {
    [...ligne].forEach((symbole, dx) => {
      if (!(symbole in SYMBOLE_BATIMENT)) {
        throw new Error(`Symbole inconnu « ${symbole} » dans la ville de test, ligne ${dy}.`);
      }

      const batiment = SYMBOLE_BATIMENT[symbole];

      if (batiment === null || batiment === undefined) {
        return;
      }

      const x = ORIGINE_VILLE_DE_TEST.x + dx;
      const y = ORIGINE_VILLE_DE_TEST.y + dy;
      const resultat = construire(ville, batiment, x, y);

      if (!resultat.ok) {
        throw new Error(`Ville de test : impossible de poser ${batiment} en (${x}, ${y}). ${resultat.message}`);
      }
    });
  });

  return ville;
}
