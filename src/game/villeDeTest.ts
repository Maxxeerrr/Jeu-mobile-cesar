import { construire, creerVille, type Ville } from '../sim/ville';

/**
 * Une petite ville déjà bâtie, pour avoir quelque chose à regarder tant qu'on
 * ne peut pas construire au doigt.
 *
 * **Provisoire** : elle disparaîtra à la session 9, quand la construction
 * tactile arrivera. Elle ne contient aucune règle de jeu : elle ne fait
 * qu'appeler `construire()` comme le ferait un joueur.
 */
export function creerVilleDeTest(): Ville {
  const ville = creerVille();

  // Un quartier sur la rive droite de la rivière, loin des rochers.
  const x0 = 16;
  const y0 = 14;

  // Une rue verticale de 7 cases.
  for (let i = 0; i < 7; i += 1) {
    construire(ville, 'route', x0, y0 + i);
  }

  // Les habitations de part et d'autre de la rue.
  for (let i = 0; i < 7; i += 1) {
    construire(ville, 'parcelle', x0 - 1, y0 + i);
    construire(ville, 'parcelle', x0 + 1, y0 + i);
  }

  // Les services, à portée du quartier.
  construire(ville, 'puits', x0 + 2, y0 + 3);
  construire(ville, 'marche', x0 + 2, y0 + 1);
  construire(ville, 'temple', x0 + 2, y0 + 5);
  construire(ville, 'theatre', x0 - 2, y0 + 3);

  // De quoi manger : deux fermes et un grenier déjà garni.
  construire(ville, 'ferme', x0 + 4, y0);
  construire(ville, 'ferme', x0 + 4, y0 + 1);
  construire(ville, 'grenier', x0 + 4, y0 + 3);
  ville.ble = 60;

  // La ville de départ n'est pas une action du joueur : il ne doit pas
  // pouvoir la défaire.
  ville.historique.length = 0;

  return ville;
}
