import Phaser from 'phaser';

import { configurationDuJeu } from './game/config';

/**
 * Point d'entrée : c'est ce fichier que la page `index.html` charge.
 * Il ne fait que démarrer Phaser.
 */
const jeu = new Phaser.Game(configurationDuJeu);

// Provisoire : permet de piloter le jeu depuis un test automatisé.
(globalThis as unknown as { __jeu: Phaser.Game }).__jeu = jeu;
