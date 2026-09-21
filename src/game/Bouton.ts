import Phaser from 'phaser';

import { COULEUR_TEXTE, COULEUR_TEXTE_DISCRET } from './affichage';

const COULEUR_BOUTON = 0x3a3a34;
const COULEUR_BOUTON_CHOISI = 0x7a6a3a;

/**
 * Un bouton rectangulaire, provisoire.
 *
 * Le design de l'interface est hors périmètre en session 9 : ce n'est qu'un
 * rectangle avec du texte, assez grand pour être touché au doigt.
 */
export class Bouton {
  private readonly fond: Phaser.GameObjects.Rectangle;
  private readonly texte: Phaser.GameObjects.Text;
  private choisi = false;

  constructor(
    scene: Phaser.Scene,
    calque: Phaser.GameObjects.Layer,
    x: number,
    y: number,
    largeur: number,
    hauteur: number,
    libelle: string,
    auClic: () => void,
  ) {
    this.fond = scene.add
      .rectangle(x, y, largeur, hauteur, COULEUR_BOUTON)
      .setOrigin(0, 0)
      .setInteractive({ useHandCursor: true });

    this.texte = scene.add
      .text(x + largeur / 2, y + hauteur / 2, libelle, {
        fontFamily: 'system-ui, sans-serif',
        fontSize: '13px',
        color: COULEUR_TEXTE,
        align: 'center',
      })
      .setOrigin(0.5, 0.5);

    calque.add(this.fond);
    calque.add(this.texte);

    // On agit au relâchement et non à l'appui : le joueur peut ainsi glisser
    // le doigt hors du bouton pour changer d'avis.
    this.fond.on(Phaser.Input.Events.GAMEOBJECT_POINTER_UP, auClic);
  }

  /** Replace et redimensionne le bouton. */
  deplacer(x: number, y: number, largeur: number, hauteur: number): void {
    this.fond.setPosition(x, y);
    this.fond.setSize(largeur, hauteur);
    this.fond.setInteractive({ useHandCursor: true });
    this.texte.setPosition(x + largeur / 2, y + hauteur / 2);
  }

  /** Met le bouton en évidence quand c'est lui qui est choisi. */
  marquerChoisi(choisi: boolean): void {
    if (choisi === this.choisi) {
      return;
    }

    this.choisi = choisi;
    this.fond.setFillStyle(choisi ? COULEUR_BOUTON_CHOISI : COULEUR_BOUTON);
  }

  /** Grise le bouton quand l'action est impossible. */
  rendreDisponible(disponible: boolean): void {
    this.fond.setAlpha(disponible ? 1 : 0.4);
    this.texte.setColor(disponible ? COULEUR_TEXTE : COULEUR_TEXTE_DISCRET);
    this.fond.input!.enabled = disponible;
  }

  montrer(visible: boolean): void {
    this.fond.setVisible(visible);
    this.texte.setVisible(visible);
    this.fond.input!.enabled = visible;
  }

  detruire(): void {
    this.fond.destroy();
    this.texte.destroy();
  }
}
