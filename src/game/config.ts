import Phaser from 'phaser';

import { SceneVille } from './SceneVille';

/**
 * Réglages du moteur Phaser.
 *
 * Mobile d'abord : le jeu occupe toute la fenêtre, en paysage,
 * et suit la taille de l'écran (mode RESIZE).
 */
export const configurationDuJeu: Phaser.Types.Core.GameConfig = {
  type: Phaser.AUTO,
  parent: 'jeu',
  backgroundColor: '#2f3a2c',
  scale: {
    mode: Phaser.Scale.RESIZE,
    width: '100%',
    height: '100%',
  },
  // Arrondit la taille du canvas à des pixels entiers : évite les bords flous.
  autoRound: true,
  scene: [SceneVille],
};
