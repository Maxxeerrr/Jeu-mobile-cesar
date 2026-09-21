import Phaser from 'phaser';

/**
 * Scène de mise en route (session 1).
 *
 * Elle ne fait rien d'autre qu'afficher un fond uni et un texte,
 * pour vérifier que Phaser tourne bien sur PC et sur le téléphone.
 * Elle sera remplacée par l'affichage de la carte à la session 7.
 */
export class SceneTest extends Phaser.Scene {
  private titre!: Phaser.GameObjects.Text;
  private sousTitre!: Phaser.GameObjects.Text;

  constructor() {
    super('SceneTest');
  }

  create(): void {
    this.titre = this.add
      .text(0, 0, 'Le projet tourne', {
        fontFamily: 'system-ui, sans-serif',
        fontSize: '40px',
        color: '#e8e0cf',
      })
      .setOrigin(0.5, 0.5);

    this.sousTitre = this.add
      .text(0, 0, 'Session 1 — installation terminée', {
        fontFamily: 'system-ui, sans-serif',
        fontSize: '20px',
        color: '#9c8f74',
      })
      .setOrigin(0.5, 0.5);

    this.replacerLesTextes();

    // En mode RESIZE, la taille du jeu suit celle de la fenêtre :
    // on recentre les textes à chaque changement (rotation du téléphone comprise).
    this.scale.on(Phaser.Scale.Events.RESIZE, this.replacerLesTextes, this);

    // On enlève l'écoute quand la scène s'arrête, sinon elle resterait
    // branchée dans le vide.
    this.events.once(Phaser.Scenes.Events.SHUTDOWN, () => {
      this.scale.off(Phaser.Scale.Events.RESIZE, this.replacerLesTextes, this);
    });
  }

  private replacerLesTextes(): void {
    const milieuX = this.scale.width / 2;
    const milieuY = this.scale.height / 2;

    this.titre.setPosition(milieuX, milieuY - 24);
    this.sousTitre.setPosition(milieuX, milieuY + 24);
  }
}
