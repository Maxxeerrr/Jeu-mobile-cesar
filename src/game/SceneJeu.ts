import Phaser from 'phaser';

import { DUREE_DUN_MOIS_MS } from '../data/temps';
import { population } from '../sim/maisons';
import { passerUnMois } from '../sim/temps';
import { type Ville } from '../sim/ville';
import { COULEUR_TEXTE, COULEUR_TEXTE_DISCRET } from './couleurs';
import { DessinDeLaCarte } from './DessinDeLaCarte';
import { creerVilleDeTest } from './villeDeTest';

/** Marge laissée autour de la carte à l'écran, en pixels. */
const MARGE = 12;

/**
 * La scène principale : elle affiche la carte et fait tourner le temps.
 *
 * Elle ne contient aucune règle de jeu. Elle appelle `passerUnMois()` et
 * redessine ce que la simulation a décidé.
 */
export class SceneJeu extends Phaser.Scene {
  private ville!: Ville;
  private dessin!: DessinDeLaCarte;
  private monde!: Phaser.GameObjects.Layer;
  private interface!: Phaser.GameObjects.Layer;
  private cameraInterface!: Phaser.Cameras.Scene2D.Camera;
  private compteurs!: Phaser.GameObjects.Text;
  private horloge?: Phaser.Time.TimerEvent;

  constructor() {
    super('SceneJeu');
  }

  create(): void {
    this.ville = creerVilleDeTest();

    this.monde = this.add.layer();
    this.interface = this.add.layer();

    this.dessin = new DessinDeLaCarte(this, this.ville, this.monde);
    this.dessin.rafraichir();

    this.compteurs = this.add.text(MARGE, MARGE, '', {
      fontFamily: 'system-ui, sans-serif',
      fontSize: '16px',
      color: COULEUR_TEXTE,
    });
    this.interface.add(this.compteurs);

    const aide = this.add.text(MARGE, MARGE + 22, 'E eau · M marché · T temple · D théâtre · F ferme · G grenier · 1·2·3 niveau', {
      fontFamily: 'system-ui, sans-serif',
      fontSize: '12px',
      color: COULEUR_TEXTE_DISCRET,
    });
    this.interface.add(aide);

    // Deux caméras : l'une montre la carte et peut être déplacée ou zoomée,
    // l'autre garde le texte à taille fixe dans le coin.
    this.cameraInterface = this.cameras.add(0, 0, this.scale.width, this.scale.height);
    this.cameraInterface.ignore(this.monde);
    this.cameras.main.ignore(this.interface);

    this.cadrerLaCarte();
    this.afficherLesCompteurs();

    this.horloge = this.time.addEvent({
      delay: DUREE_DUN_MOIS_MS,
      loop: true,
      callback: this.passerUnMois,
      callbackScope: this,
    });

    this.scale.on(Phaser.Scale.Events.RESIZE, this.cadrerLaCarte, this);

    this.events.once(Phaser.Scenes.Events.SHUTDOWN, () => {
      this.scale.off(Phaser.Scale.Events.RESIZE, this.cadrerLaCarte, this);
      this.horloge?.remove();
      this.dessin.detruire();
    });
  }

  /** Un mois passe : la simulation avance, l'écran suit. */
  private passerUnMois(): void {
    passerUnMois(this.ville);
    this.dessin.rafraichir();
    this.afficherLesCompteurs();
  }

  /** Montre la carte entière, centrée, quelle que soit la taille de l'écran. */
  private cadrerLaCarte(): void {
    const { width, height } = this.scale;
    const camera = this.cameras.main;

    const zoom = Math.min(
      (width - MARGE * 2) / this.dessin.largeur,
      (height - MARGE * 2) / this.dessin.hauteur,
    );

    camera.setZoom(zoom);
    camera.centerOn(this.dessin.largeur / 2, this.dessin.hauteur / 2);

    this.cameraInterface?.setSize(width, height);
  }

  private afficherLesCompteurs(): void {
    const { an, mois } = this.ville.date;

    this.compteurs.setText(
      `An ${an}, mois ${mois}   ·   ${this.ville.tresor} deniers   ·   ` +
        `${population(this.ville)} habitants   ·   ${this.ville.ble} blé`,
    );
  }
}
