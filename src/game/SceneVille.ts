import Phaser from 'phaser';

import {
  COULEUR_BATIMENT,
  COULEUR_FOND,
  COULEUR_FOND_TEXTE,
  COULEUR_LETTRE,
  COULEUR_NIVEAU_MAISON,
  COULEUR_TERRAIN,
  COULEUR_TEXTE,
  LETTRE_BATIMENT,
  LETTRE_NIVEAU_MAISON,
} from '../data/couleurs';
import { DUREE_DU_MOIS_EN_SECONDES } from '../data/temps';
import { lireCase } from '../sim/carte';
import { creerVilleDeDemonstration } from '../sim/demonstration';
import { populationTotale } from '../sim/maisons';
import { passerUnMois } from '../sim/temps';
import { type Ville } from '../sim/ville';

/**
 * L'affichage de la ville (session 7).
 *
 * Cette scène ne décide rien : elle lit `src/sim` et le dessine en carrés
 * de couleur. Le temps passe tout seul, un mois toutes les 5 secondes.
 *
 * Pas encore de caméra ni de construction au doigt : c'est pour les
 * sessions 8 et 9. Toute la carte tient donc à l'écran.
 */
export class SceneVille extends Phaser.Scene {
  private ville!: Ville;

  /** Le terrain : dessiné une fois, redessiné quand la fenêtre change. */
  private terrain!: Phaser.GameObjects.Graphics;
  /** Les bâtiments : redessinés à chaque changement de l'état du jeu. */
  private batiments!: Phaser.GameObjects.Graphics;
  /** Les lettres posées sur les bâtiments. */
  private lettres: Phaser.GameObjects.Text[] = [];
  private infos!: Phaser.GameObjects.Text;

  /** Côté d'une case à l'écran, en pixels, et marges pour centrer la carte. */
  private tailleCase = 1;
  private margeX = 0;
  private margeY = 0;

  constructor() {
    super('SceneVille');
  }

  create(): void {
    this.ville = creerVilleDeDemonstration();

    this.cameras.main.setBackgroundColor(COULEUR_FOND);

    this.terrain = this.add.graphics();
    this.batiments = this.add.graphics();
    this.infos = this.add.text(0, 0, '', {
      fontFamily: 'system-ui, sans-serif',
      fontSize: '16px',
      color: COULEUR_TEXTE,
      backgroundColor: COULEUR_FOND_TEXTE,
      padding: { x: 8, y: 6 },
      lineSpacing: 4,
    });

    this.toutRedessiner();

    // Le temps s'écoule tout seul : un mois toutes les 5 secondes
    // (valeur prise dans src/data/temps.ts).
    this.time.addEvent({
      delay: DUREE_DU_MOIS_EN_SECONDES * 1000,
      loop: true,
      callback: this.passerUnMoisEtRedessiner,
      callbackScope: this,
    });

    // La fenêtre peut changer de taille (rotation du téléphone comprise).
    this.scale.on(Phaser.Scale.Events.RESIZE, this.toutRedessiner, this);

    this.events.once(Phaser.Scenes.Events.SHUTDOWN, () => {
      this.scale.off(Phaser.Scale.Events.RESIZE, this.toutRedessiner, this);
    });
  }

  /** Un mois passe dans la simulation, puis on redessine ce qui a changé. */
  private passerUnMoisEtRedessiner(): void {
    passerUnMois(this.ville);
    this.dessinerLesBatiments();
    this.ecrireLesInfos();
  }

  private toutRedessiner(): void {
    this.calculerLaMiseEnPage();
    this.dessinerLeTerrain();
    this.dessinerLesBatiments();
    this.ecrireLesInfos();
  }

  /**
   * La carte entière doit tenir à l'écran : on prend la plus grande taille
   * de case possible, puis on centre la carte.
   */
  private calculerLaMiseEnPage(): void {
    const { largeur, hauteur } = this.ville.carte;

    this.tailleCase = Math.max(
      1,
      Math.floor(Math.min(this.scale.width / largeur, this.scale.height / hauteur)),
    );
    this.margeX = Math.floor((this.scale.width - this.tailleCase * largeur) / 2);
    this.margeY = Math.floor((this.scale.height - this.tailleCase * hauteur) / 2);
  }

  private ecranX(x: number): number {
    return this.margeX + x * this.tailleCase;
  }

  private ecranY(y: number): number {
    return this.margeY + y * this.tailleCase;
  }

  private dessinerLeTerrain(): void {
    const { carte } = this.ville;

    this.terrain.clear();

    for (let y = 0; y < carte.hauteur; y += 1) {
      for (let x = 0; x < carte.largeur; x += 1) {
        this.terrain.fillStyle(COULEUR_TERRAIN[lireCase(carte, x, y).terrain], 1);
        this.terrain.fillRect(this.ecranX(x), this.ecranY(y), this.tailleCase, this.tailleCase);
      }
    }
  }

  /**
   * Les bâtiments, avec leur lettre. Une parcelle d'habitation prend la
   * couleur et la lettre de son niveau : plus c'est clair, plus c'est habité.
   *
   * On refait les lettres à chaque fois : il y en a peu, et c'est bien plus
   * simple à suivre qu'un jeu de textes à mettre à jour un par un.
   */
  private dessinerLesBatiments(): void {
    const { carte } = this.ville;
    const taille = Math.max(1, this.tailleCase - 2);
    const tailleDuTexte = Math.max(8, Math.floor(this.tailleCase * 0.7));

    this.batiments.clear();
    this.lettres.forEach((lettre) => lettre.destroy());
    this.lettres = [];

    for (let y = 0; y < carte.hauteur; y += 1) {
      for (let x = 0; x < carte.largeur; x += 1) {
        const caseCourante = lireCase(carte, x, y);
        const batiment = caseCourante.batiment;

        if (batiment === null) {
          continue;
        }

        const maison = caseCourante.maison;
        const couleur = maison === null ? COULEUR_BATIMENT[batiment] : COULEUR_NIVEAU_MAISON[maison.niveau];
        const lettre = maison === null ? LETTRE_BATIMENT[batiment] : LETTRE_NIVEAU_MAISON[maison.niveau];

        this.batiments.fillStyle(couleur, 1);
        this.batiments.fillRect(this.ecranX(x) + 1, this.ecranY(y) + 1, taille, taille);

        this.lettres.push(
          this.add
            .text(
              this.ecranX(x) + this.tailleCase / 2,
              this.ecranY(y) + this.tailleCase / 2,
              lettre,
              {
                fontFamily: 'system-ui, sans-serif',
                fontSize: `${tailleDuTexte}px`,
                color: COULEUR_LETTRE,
              },
            )
            .setOrigin(0.5, 0.5),
        );
      }
    }
  }

  private ecrireLesInfos(): void {
    const { annee, mois } = this.ville.date;
    const habitants = populationTotale(this.ville.carte);

    this.infos.setText([
      `An ${annee}, mois ${mois}   ·   ${this.enFrancais(this.ville.tresor)} deniers   ·   ${habitants} habitant${habitants === 1 ? '' : 's'}   ·   ${this.enFrancais(this.ville.ble)} blé`,
      `Un mois passe toutes les ${DUREE_DU_MOIS_EN_SECONDES} secondes.`,
    ]);
    this.infos.setPosition(12, 12);
  }

  /** 1870 → « 1 870 ». */
  private enFrancais(nombre: number): string {
    return nombre.toLocaleString('fr-FR');
  }
}
