import {
  DESSIN_VILLE_DE_DEMONSTRATION,
  ORIGINE_DEMONSTRATION,
  SYMBOLE_BATIMENT,
} from '../data/ville-de-demonstration';
import { construire, creerVille, type Ville } from './ville';

/**
 * Construit la ville de démonstration décrite dans
 * `src/data/ville-de-demonstration.ts`, en payant chaque bâtiment
 * comme le ferait le joueur.
 */
export function creerVilleDeDemonstration(): Ville {
  const ville = creerVille();

  DESSIN_VILLE_DE_DEMONSTRATION.forEach((ligne, decalageY) => {
    [...ligne].forEach((symbole, decalageX) => {
      if (symbole === '.') {
        return;
      }

      const batiment = SYMBOLE_BATIMENT[symbole];

      if (batiment === undefined) {
        throw new Error(`Symbole inconnu « ${symbole} » dans la ville de démonstration.`);
      }

      const x = ORIGINE_DEMONSTRATION.x + decalageX;
      const y = ORIGINE_DEMONSTRATION.y + decalageY;
      const resultat = construire(ville, batiment, x, y);

      if (!resultat.ok) {
        throw new Error(
          `Ville de démonstration : impossible de poser « ${batiment} » en (${x}, ${y}) — ${resultat.message}`,
        );
      }
    });
  });

  return ville;
}
