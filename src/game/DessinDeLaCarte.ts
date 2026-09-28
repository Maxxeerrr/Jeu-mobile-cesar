import Phaser from 'phaser';

import { lireCase } from '../sim/carte';
import { type Ville } from '../sim/ville';
import {
  COULEUR_BATIMENT,
  COULEUR_NIVEAU_MAISON,
  COULEUR_TERRAIN,
  COULEUR_TEXTE,
  LETTRE_BATIMENT,
  LETTRE_NIVEAU_MAISON,
  TAILLE_CASE,
} from './affichage';

/**
 * Dessine la carte en carrés de couleur.
 *
 * Il ne décide rien : il regarde l'état de la ville et le recopie à l'écran.
 * Les carrés seront remplacés par de vrais dessins à la session 13.
 */
export class DessinDeLaCarte {
  private readonly carres: Phaser.GameObjects.Graphics;
  private readonly lettres = new Map<string, Phaser.GameObjects.Text>();

  constructor(
    private readonly scene: Phaser.Scene,
    private readonly ville: Ville,
    private readonly calque: Phaser.GameObjects.Layer,
  ) {
    this.carres = scene.add.graphics();
    calque.add(this.carres);
  }

  /** Largeur du dessin en pixels. */
  get largeur(): number {
    return this.ville.carte.largeur * TAILLE_CASE;
  }

  /** Hauteur du dessin en pixels. */
  get hauteur(): number {
    return this.ville.carte.hauteur * TAILLE_CASE;
  }

  /**
   * Redessine tout, d'après l'état actuel de la ville.
   * À appeler après chaque changement : c'est plus simple à suivre qu'un
   * dessin partiel, et largement assez rapide pour 1 024 cases.
   */
  rafraichir(): void {
    const { largeur, hauteur } = this.ville.carte;

    this.carres.clear();

    const lettresAGarder = new Set<string>();

    for (let y = 0; y < hauteur; y += 1) {
      for (let x = 0; x < largeur; x += 1) {
        const caseVisee = lireCase(this.ville.carte, x, y);
        const gauche = x * TAILLE_CASE;
        const haut = y * TAILLE_CASE;

        this.carres.fillStyle(COULEUR_TERRAIN[caseVisee.terrain], 1);
        this.carres.fillRect(gauche, haut, TAILLE_CASE, TAILLE_CASE);

        if (caseVisee.batiment === null) {
          continue;
        }

        const couleur =
          caseVisee.maison !== null
            ? COULEUR_NIVEAU_MAISON[caseVisee.maison.niveau]
            : COULEUR_BATIMENT[caseVisee.batiment];

        // On laisse une marge pour que l'herbe reste visible autour :
        // sans elle, la grille devient illisible.
        this.carres.fillStyle(couleur, 1);
        this.carres.fillRect(gauche + 2, haut + 2, TAILLE_CASE - 4, TAILLE_CASE - 4);

        const texte =
          caseVisee.maison !== null
            ? LETTRE_NIVEAU_MAISON[caseVisee.maison.niveau]
            : LETTRE_BATIMENT[caseVisee.batiment];

        if (texte === '') {
          continue;
        }

        lettresAGarder.add(`${x},${y}`);
        this.placerLaLettre(x, y, texte);
      }
    }

    this.rangerLesLettresInutiles(lettresAGarder);
  }

  /** Enlève tout de l'écran. */
  detruire(): void {
    this.carres.destroy();
    this.lettres.forEach((lettre) => lettre.destroy());
    this.lettres.clear();
  }

  private placerLaLettre(x: number, y: number, texte: string): void {
    const cle = `${x},${y}`;
    const existante = this.lettres.get(cle);

    if (existante !== undefined) {
      existante.setText(texte);

      return;
    }

    const lettre = this.scene.add
      .text(x * TAILLE_CASE + TAILLE_CASE / 2, y * TAILLE_CASE + TAILLE_CASE / 2, texte, {
        fontFamily: 'system-ui, sans-serif',
        fontSize: `${Math.round(TAILLE_CASE * 0.6)}px`,
        color: COULEUR_TEXTE,
      })
      .setOrigin(0.5, 0.5);

    this.calque.add(lettre);
    this.lettres.set(cle, lettre);
  }

  private rangerLesLettresInutiles(aGarder: Set<string>): void {
    for (const [cle, lettre] of this.lettres) {
      if (!aGarder.has(cle)) {
        lettre.destroy();
        this.lettres.delete(cle);
      }
    }
  }
}
