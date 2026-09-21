import Phaser from 'phaser';

import { type IdentifiantBatiment } from '../data/batiments';
import { type Resultat } from '../sim/ville';
import { COULEUR_TEXTE, TAILLE_CASE } from './affichage';

const VERT = 0x4caf50;
const ROUGE = 0xd9534f;

/**
 * Le carré vert ou rouge posé sur la case visée, et la raison du refus.
 *
 * Il ne décide rien : on lui donne le verdict calculé par la simulation,
 * il se contente de le montrer.
 */
export class ApercuDeConstruction {
  private readonly carre: Phaser.GameObjects.Rectangle;
  private readonly raison: Phaser.GameObjects.Text;
  private caseVisee: { x: number; y: number } | null = null;
  private dernierVerdict: Resultat | null = null;

  constructor(
    scene: Phaser.Scene,
    calqueMonde: Phaser.GameObjects.Layer,
    calqueInterface: Phaser.GameObjects.Layer,
    private readonly hauteurEcran: () => number,
  ) {
    this.carre = scene.add
      .rectangle(0, 0, TAILLE_CASE, TAILLE_CASE, VERT, 0.55)
      .setOrigin(0, 0)
      .setStrokeStyle(2, VERT)
      .setVisible(false);
    calqueMonde.add(this.carre);

    this.raison = scene.add
      .text(0, 0, '', {
        fontFamily: 'system-ui, sans-serif',
        fontSize: '14px',
        color: COULEUR_TEXTE,
        backgroundColor: '#00000099',
        padding: { x: 6, y: 4 },
      })
      .setOrigin(0.5, 1)
      .setVisible(false);
    calqueInterface.add(this.raison);
  }

  /** La case actuellement visée, ou `null` si aucun aperçu n'est affiché. */
  get case(): { x: number; y: number } | null {
    return this.caseVisee;
  }

  /** L'action visée est-elle possible ? */
  get estPossible(): boolean {
    return this.dernierVerdict?.ok === true;
  }

  /**
   * Montre l'aperçu sur une case.
   * `batiment` vaut `null` en mode démolition.
   */
  montrer(x: number, y: number, verdict: Resultat, batiment: IdentifiantBatiment | null): void {
    this.caseVisee = { x, y };
    this.dernierVerdict = verdict;

    const couleur = verdict.ok ? VERT : ROUGE;

    this.carre.setPosition(x * TAILLE_CASE, y * TAILLE_CASE);
    this.carre.setFillStyle(couleur, 0.55);
    this.carre.setStrokeStyle(2, couleur);
    this.carre.setVisible(true);

    const texte = verdict.ok
      ? batiment === null
        ? 'Démolir ici ?'
        : 'Construire ici ?'
      : verdict.message;

    this.raison.setText(texte);
    this.raison.setVisible(true);
  }

  cacher(): void {
    this.caseVisee = null;
    this.dernierVerdict = null;
    this.carre.setVisible(false);
    this.raison.setVisible(false);
  }

  /** Replace le texte de la raison au-dessus des boutons. */
  placerLeTexte(milieuEcranX: number, hauteurDeLaBarre: number): void {
    this.raison.setPosition(milieuEcranX, this.hauteurEcran() - hauteurDeLaBarre - 8);
  }

  detruire(): void {
    this.carre.destroy();
    this.raison.destroy();
  }
}
