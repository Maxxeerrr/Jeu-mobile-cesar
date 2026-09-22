import Phaser from 'phaser';

import {
  COULEUR_FOND_BOUTON,
  COULEUR_FOND_BOUTON_CHOISI,
  COULEUR_TEXTE_BOUTON,
} from '../data/couleurs';

/**
 * Un bouton provisoire : juste du texte sur un fond, qu'on peut toucher.
 * La vraie interface arrive à la session 10.
 */
export function creerBouton(
  scene: Phaser.Scene,
  etiquette: string,
  quandOnTouche: () => void,
): Phaser.GameObjects.Text {
  const bouton = scene.add
    .text(0, 0, etiquette, {
      fontFamily: 'system-ui, sans-serif',
      fontSize: '15px',
      color: COULEUR_TEXTE_BOUTON,
      backgroundColor: COULEUR_FOND_BOUTON,
      // De quoi viser confortablement au doigt.
      padding: { x: 10, y: 8 },
    })
    .setInteractive({ useHandCursor: true });

  bouton.on(Phaser.Input.Events.GAMEOBJECT_POINTER_UP, quandOnTouche);

  return bouton;
}

/** Allume ou éteint un bouton, pour montrer ce qui est choisi. */
export function marquerLeBoutonChoisi(
  bouton: Phaser.GameObjects.Text,
  choisi: boolean,
): void {
  bouton.setBackgroundColor(choisi ? COULEUR_FOND_BOUTON_CHOISI : COULEUR_FOND_BOUTON);
}
