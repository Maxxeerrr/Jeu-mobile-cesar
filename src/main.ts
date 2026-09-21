import Phaser from 'phaser';

import { configurationDuJeu } from './game/config';

/**
 * Point d'entrée : c'est ce fichier que la page `index.html` charge.
 * Il ne fait que démarrer Phaser.
 */
new Phaser.Game(configurationDuJeu);
