import Phaser from 'phaser';

import { configurationDuJeu } from './game/config';

/**
 * Point d'entrée : c'est ce fichier que la page `index.html` charge.
 * Il ne fait que démarrer Phaser.
 */
const jeu = new Phaser.Game(configurationDuJeu);

// Pendant le développement seulement : permet de piloter le jeu depuis un test
// automatisé. Cette ligne disparaît de la version finale.
if (import.meta.env.DEV) {
  (globalThis as unknown as { __jeu: Phaser.Game }).__jeu = jeu;
}
