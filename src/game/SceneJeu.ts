import Phaser from 'phaser';

import { DUREE_DUN_MOIS_MS } from '../data/temps';
import { population } from '../sim/maisons';
import { passerUnMois } from '../sim/temps';
import {
  annulerLaDerniereAction,
  construire,
  creerVille,
  demolir,
  peutAnnuler,
  peutConstruire,
  peutDemolir,
  type Ville,
} from '../sim/ville';
import { COULEUR_TEXTE, COULEUR_TEXTE_DISCRET, MARGE, TAILLE_CASE } from './affichage';
import { ApercuDeConstruction } from './ApercuDeConstruction';
import { BarreDeConstruction } from './BarreDeConstruction';
import { CommandesDeCamera } from './CommandesDeCamera';
import { DessinDeLaCarte } from './DessinDeLaCarte';

/**
 * La scène principale : elle affiche la carte, fait tourner le temps et
 * laisse construire au doigt.
 *
 * Elle ne contient aucune règle de jeu : elle demande à la simulation ce qui
 * est possible, et se contente de montrer sa réponse.
 */
export class SceneJeu extends Phaser.Scene {
  private ville!: Ville;
  private dessin!: DessinDeLaCarte;
  private monde!: Phaser.GameObjects.Layer;
  private interface!: Phaser.GameObjects.Layer;
  private cameraInterface!: Phaser.Cameras.Scene2D.Camera;
  private commandes!: CommandesDeCamera;
  private barre!: BarreDeConstruction;
  private apercu!: ApercuDeConstruction;
  private compteurs!: Phaser.GameObjects.Text;
  private horloge?: Phaser.Time.TimerEvent;

  constructor() {
    super('SceneJeu');
  }

  create(): void {
    this.ville = creerVille();

    this.monde = this.add.layer();
    this.interface = this.add.layer();

    this.dessin = new DessinDeLaCarte(this, this.ville, this.monde);
    this.dessin.rafraichir();

    this.apercu = new ApercuDeConstruction(this, this.monde, this.interface, () => this.scale.height);

    this.compteurs = this.add.text(MARGE, MARGE, '', {
      fontFamily: 'system-ui, sans-serif',
      fontSize: '16px',
      color: COULEUR_TEXTE,
    });
    this.interface.add(this.compteurs);

    const aide = this.add.text(
      MARGE,
      MARGE + 22,
      'Touche une catégorie, puis un bâtiment, puis une case · glisse pour déplacer, pince pour zoomer\n' +
        '« Démolir » détruit la case visée · « ↩ Retour » annule ta dernière action · 1 à 5 = niveau d’une habitation',
      {
        fontFamily: 'system-ui, sans-serif',
        fontSize: '12px',
        color: COULEUR_TEXTE_DISCRET,
        lineSpacing: 2,
      },
    );
    this.interface.add(aide);

    this.barre = new BarreDeConstruction(this, this.interface, {
      auChangementDOutil: () => {
        this.abandonnerLApercu();
        // Ouvrir une catégorie ajoute une rangée de boutons : la carte doit
        // se replier pour ne pas passer dessous.
        this.ranger();
      },
      aLaValidation: () => this.valider(),
      aLAnnulation: () => this.abandonnerLApercu(),
      auDefaire: () => this.defaire(),
    });

    // Deux caméras : l'une montre la carte et peut être déplacée ou zoomée,
    // l'autre garde les textes et les boutons à taille fixe.
    this.cameraInterface = this.cameras.add(0, 0, this.scale.width, this.scale.height);
    this.cameraInterface.ignore(this.monde);
    this.cameras.main.ignore(this.interface);

    this.commandes = new CommandesDeCamera(this, this.dessin.largeur, this.dessin.hauteur);

    this.ranger();
    this.commandes.cadrerAuDepart();
    this.rafraichirLInterface();

    this.input.on(Phaser.Input.Events.POINTER_UP, this.auRelachement, this);

    this.horloge = this.time.addEvent({
      delay: DUREE_DUN_MOIS_MS,
      loop: true,
      callback: this.passerUnMois,
      callbackScope: this,
    });

    this.scale.on(Phaser.Scale.Events.RESIZE, this.auRedimensionnement, this);

    this.events.once(Phaser.Scenes.Events.SHUTDOWN, () => {
      this.scale.off(Phaser.Scale.Events.RESIZE, this.auRedimensionnement, this);
      this.input.off(Phaser.Input.Events.POINTER_UP, this.auRelachement, this);
      this.horloge?.remove();
      this.dessin.detruire();
      this.barre.detruire();
      this.apercu.detruire();
    });
  }

  /**
   * Un doigt se lève : si c'était un toucher bref sur la carte, on vise la
   * case touchée. Si le doigt a glissé, c'était la caméra, on ne fait rien.
   */
  private auRelachement(pointeur: Phaser.Input.Pointer, survoles: unknown[]): void {
    if (this.commandes.leDernierGesteEtaitUnGlissement) {
      return;
    }

    // Le doigt était sur un bouton : c'est le bouton qui a déjà agi.
    if (survoles.length > 0) {
      return;
    }

    // Le doigt était sur la barre du bas, entre deux boutons : pas sur la carte.
    if (pointeur.y > this.cameras.main.height) {
      return;
    }

    if (this.barre.outil === null) {
      this.abandonnerLApercu();

      return;
    }

    const monde = this.cameras.main.getWorldPoint(pointeur.x, pointeur.y);
    const x = Math.floor(monde.x / TAILLE_CASE);
    const y = Math.floor(monde.y / TAILLE_CASE);

    this.viser(x, y);
  }

  /** Montre l'aperçu vert ou rouge sur la case touchée. */
  private viser(x: number, y: number): void {
    const outil = this.barre.outil;

    if (outil === null) {
      return;
    }

    const verdict =
      outil === 'demolir' ? peutDemolir(this.ville, x, y) : peutConstruire(this.ville, outil, x, y);

    this.apercu.montrer(x, y, verdict, outil === 'demolir' ? null : outil);
    this.barre.montrerLesActions(true);
    this.barre.rendreLaValidationDisponible(verdict.ok);
    this.apercu.placerLeTexte(this.scale.width / 2, this.barre.hauteurOccupee + 48);
  }

  /**
   * Le joueur confirme : on construit ou on démolit pour de bon.
   *
   * On redemande à la simulation au lieu de croire l'aperçu : un mois a pu
   * passer entre-temps et changer le trésor ou le blé. Si elle refuse, on
   * montre la nouvelle raison plutôt que de ne rien faire en silence.
   */
  private valider(): void {
    const cible = this.apercu.case;
    const outil = this.barre.outil;

    if (cible === null || outil === null) {
      return;
    }

    const resultat =
      outil === 'demolir'
        ? demolir(this.ville, cible.x, cible.y)
        : construire(this.ville, outil, cible.x, cible.y);

    if (resultat.ok) {
      this.abandonnerLApercu();
    } else {
      this.viser(cible.x, cible.y);
    }

    this.dessin.rafraichir();
    this.rafraichirLInterface();
  }

  private defaire(): void {
    annulerLaDerniereAction(this.ville);
    this.abandonnerLApercu();
    this.dessin.rafraichir();
    this.rafraichirLInterface();
  }

  private abandonnerLApercu(): void {
    this.apercu.cacher();
    this.barre.montrerLesActions(false);
  }

  /** Un mois passe : la simulation avance, l'écran suit. */
  private passerUnMois(): void {
    passerUnMois(this.ville);
    this.dessin.rafraichir();
    this.rafraichirLInterface();

    // Le trésor et le blé ont changé : un aperçu affiché peut être devenu
    // faux, on le recalcule.
    const cible = this.apercu.case;

    if (cible !== null) {
      this.viser(cible.x, cible.y);
    }
  }

  private auRedimensionnement(): void {
    this.ranger();
  }

  /**
   * Range l'interface pour la taille d'écran actuelle.
   *
   * La caméra de la carte s'arrête au-dessus de la barre de boutons : sans
   * cela, les dernières rangées de la carte seraient cachées dessous et on ne
   * pourrait pas y construire. La barre grandit quand une catégorie est
   * ouverte, donc on relit sa hauteur à chaque fois.
   */
  private ranger(): void {
    const { width, height } = this.scale;

    this.barre.placer();

    const hauteurBarre = this.barre.hauteurOccupee;

    this.cameras.main.setSize(width, height - hauteurBarre);
    this.cameraInterface.setSize(width, height);
    this.commandes?.recalculerLesLimites();
    this.apercu.placerLeTexte(width / 2, hauteurBarre + 48);
  }

  private rafraichirLInterface(): void {
    const { an, mois } = this.ville.date;

    this.compteurs.setText(
      `An ${an}, mois ${mois}   ·   ${this.ville.tresor} deniers   ·   ` +
        `${population(this.ville)} habitants   ·   ${this.ville.ble} blé`,
    );
    this.barre.rendreLeDefaireDisponible(peutAnnuler(this.ville));
  }
}
