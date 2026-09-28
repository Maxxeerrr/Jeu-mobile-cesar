import Phaser from 'phaser';

import { MAISONS, NIVEAUX_MAISON } from '../data/maisons';
import { avancerHorloge, creerHorloge, type Horloge } from '../sim/horloge';
import { lireCase } from '../sim/carte';
import { populationTotale } from '../sim/maisons';
import { passerUnMois } from '../sim/temps';
import { type Ville } from '../sim/ville';
import { creerVilleDeTest } from '../sim/ville-de-test';
import {
  APPARENCE_BATIMENT,
  APPARENCE_MAISON,
  COULEUR_LETTRE,
  COULEUR_LETTRE_CLAIRE,
  COULEUR_QUADRILLAGE,
  COULEUR_TERRAIN,
} from './apparence';

/** Police des textes (texte brut, provisoire). */
const POLICE = 'system-ui, sans-serif';

/** Marge autour de la carte et du texte, en pixels. */
const MARGE = 8;

/**
 * La scène principale (session 7) : elle dessine la ville en carrés de
 * couleur et fait passer les mois tout seuls.
 *
 * Elle ne décide rien : c'est `src/sim` qui fait vivre la ville,
 * la scène se contente de lui dire que le temps passe, puis de redessiner.
 */
export class SceneVille extends Phaser.Scene {
  private ville!: Ville;
  private horloge!: Horloge;

  private dessinCarte!: Phaser.GameObjects.Graphics;
  private lettres!: Phaser.GameObjects.Container;
  private infos!: Phaser.GameObjects.Text;
  private legende!: Phaser.GameObjects.Container;

  /** Taille d'une case à l'écran, et position du coin haut-gauche de la carte. */
  private tailleCase = 0;
  private origineX = 0;
  private origineY = 0;

  constructor() {
    super('SceneVille');
  }

  create(): void {
    this.ville = creerVilleDeTest();
    this.horloge = creerHorloge();

    this.dessinCarte = this.add.graphics();
    this.lettres = this.add.container(0, 0);
    this.infos = this.add.text(MARGE, MARGE, '', {
      fontFamily: POLICE,
      fontSize: '16px',
      color: '#e8e0cf',
      lineSpacing: 4,
    });
    this.legende = this.add.container(0, 0);

    this.toutRedessiner();

    // En mode RESIZE, la taille du jeu suit celle de la fenêtre :
    // on redessine tout à chaque changement (rotation du téléphone comprise).
    this.scale.on(Phaser.Scale.Events.RESIZE, this.toutRedessiner, this);
    this.events.once(Phaser.Scenes.Events.SHUTDOWN, () => {
      this.scale.off(Phaser.Scale.Events.RESIZE, this.toutRedessiner, this);
    });
  }

  /** Appelée par Phaser à chaque image, avec le temps écoulé en millisecondes. */
  update(_temps: number, ecoule: number): void {
    const mois = avancerHorloge(this.horloge, ecoule);

    if (mois === 0) {
      return;
    }

    for (let i = 0; i < mois; i += 1) {
      passerUnMois(this.ville);
    }

    // L'état a changé : on met l'affichage à jour.
    this.dessinerLaCarte();
    this.ecrireLesInfos();
  }

  private toutRedessiner(): void {
    this.calculerLaPlace();
    this.dessinerLaCarte();
    this.ecrireLesInfos();
    this.dessinerLaLegende();
  }

  /**
   * La carte tient en entier dans la hauteur (ou la largeur) de l'écran,
   * collée à droite ; le texte occupe la place libre à gauche.
   * Pas de caméra ni de zoom avant la session 8.
   */
  private calculerLaPlace(): void {
    const { largeur, hauteur } = this.ville.carte;
    const largeurEcran = this.scale.width;
    const hauteurEcran = this.scale.height;

    this.tailleCase = Math.max(
      2,
      Math.floor(
        Math.min((largeurEcran - 2 * MARGE) / largeur, (hauteurEcran - 2 * MARGE) / hauteur),
      ),
    );
    this.origineX = largeurEcran - MARGE - largeur * this.tailleCase;
    this.origineY = Math.floor((hauteurEcran - hauteur * this.tailleCase) / 2);
  }

  private dessinerLaCarte(): void {
    const carte = this.ville.carte;
    const taille = this.tailleCase;
    const dessin = this.dessinCarte;

    dessin.clear();
    this.lettres.removeAll(true);

    for (let y = 0; y < carte.hauteur; y += 1) {
      for (let x = 0; x < carte.largeur; x += 1) {
        const caseCourante = lireCase(carte, x, y);
        const px = this.origineX + x * taille;
        const py = this.origineY + y * taille;

        dessin.fillStyle(COULEUR_TERRAIN[caseCourante.terrain], 1);
        dessin.fillRect(px, py, taille, taille);

        if (caseCourante.batiment === null) {
          continue;
        }

        // Une maison prend la teinte de son niveau, les autres bâtiments leur couleur.
        const apparence =
          caseCourante.maison !== null
            ? APPARENCE_MAISON[caseCourante.maison.niveau]
            : APPARENCE_BATIMENT[caseCourante.batiment];

        // Le bâtiment est un carré un peu plus petit que la case,
        // pour qu'on distingue deux bâtiments voisins.
        const retrait = taille >= 8 ? 1 : 0;

        dessin.fillStyle(apparence.couleur, 1);
        dessin.fillRect(px + retrait, py + retrait, taille - 2 * retrait, taille - 2 * retrait);

        if (apparence.lettre !== '' && taille >= 8) {
          this.lettres.add(
            this.add
              .text(px + taille / 2, py + taille / 2, apparence.lettre, {
                fontFamily: POLICE,
                fontSize: `${Math.floor(taille * 0.7)}px`,
                fontStyle: 'bold',
                color: estFoncee(apparence.couleur) ? COULEUR_LETTRE_CLAIRE : COULEUR_LETTRE,
              })
              .setOrigin(0.5, 0.5),
          );
        }
      }
    }

    // Un quadrillage léger pour compter les cases.
    dessin.lineStyle(1, COULEUR_QUADRILLAGE, 0.12);

    for (let x = 0; x <= carte.largeur; x += 1) {
      dessin.lineBetween(
        this.origineX + x * taille,
        this.origineY,
        this.origineX + x * taille,
        this.origineY + carte.hauteur * taille,
      );
    }

    for (let y = 0; y <= carte.hauteur; y += 1) {
      dessin.lineBetween(
        this.origineX,
        this.origineY + y * taille,
        this.origineX + carte.largeur * taille,
        this.origineY + y * taille,
      );
    }
  }

  /** Date, trésor et population, en texte brut dans le coin. */
  private ecrireLesInfos(): void {
    const { date, tresor } = this.ville;

    this.infos.setText([
      `An ${date.annee}, mois ${date.mois}`,
      `Trésor : ${tresor} deniers`,
      `Population : ${populationTotale(this.ville.carte)}`,
    ]);
  }

  /** Un petit rappel des teintes de maison, sous les infos. */
  private dessinerLaLegende(): void {
    this.legende.removeAll(true);

    const cote = 14;
    let y = this.infos.y + this.infos.height + 12;

    for (const niveau of NIVEAUX_MAISON) {
      const apparence = APPARENCE_MAISON[niveau];

      this.legende.add(
        this.add.rectangle(MARGE, y, cote, cote, apparence.couleur).setOrigin(0, 0),
      );
      this.legende.add(
        this.add.text(MARGE + cote + 6, y - 1, `${apparence.lettre}  ${MAISONS[niveau].nom}`, {
          fontFamily: POLICE,
          fontSize: '13px',
          color: '#cfc6b2',
        }),
      );
      y += cote + 4;
    }
  }
}

/** Dit si une couleur est assez foncée pour mériter une lettre claire. */
function estFoncee(couleur: number): boolean {
  const rouge = (couleur >> 16) & 0xff;
  const vert = (couleur >> 8) & 0xff;
  const bleu = couleur & 0xff;

  return 0.299 * rouge + 0.587 * vert + 0.114 * bleu < 140;
}
