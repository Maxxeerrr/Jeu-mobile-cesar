import Phaser from 'phaser';

import { PAS_DE_ZOOM_MOLETTE, TAILLE_CASE_EN_PIXELS, ZOOM_MAXIMUM } from '../data/camera';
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
 * L'affichage de la ville (sessions 7 et 8).
 *
 * Cette scène ne décide rien : elle lit `src/sim` et le dessine en carrés
 * de couleur. Le temps passe tout seul, un mois toutes les 5 secondes.
 *
 * La carte est dessinée une fois pour toutes, à taille fixe. C'est la
 * **caméra** qui se déplace et qui zoome par-dessus — c'est beaucoup plus
 * fluide que de tout redessiner à chaque geste.
 *
 * Pas encore de construction au doigt : c'est la session 9.
 */
export class SceneVille extends Phaser.Scene {
  private ville!: Ville;

  /** Tout ce qui appartient à la carte : la caméra de jeu ne bouge que ça. */
  private carte!: Phaser.GameObjects.Container;
  /** Une deuxième caméra, fixe, qui ne dessine que le bandeau d'informations. */
  private cameraInterface!: Phaser.Cameras.Scene2D.Camera;

  /** Le terrain : dessiné une seule fois, il ne change jamais. */
  private terrain!: Phaser.GameObjects.Graphics;
  /** Les bâtiments : redessinés quand l'état du jeu change. */
  private batiments!: Phaser.GameObjects.Graphics;
  /** Les lettres posées sur les bâtiments. */
  private lettres: Phaser.GameObjects.Text[] = [];
  /** Le bandeau d'informations, collé à l'écran : la caméra ne l'emporte pas. */
  private infos!: Phaser.GameObjects.Text;

  /** En dessous de ce zoom, la carte serait plus petite que l'écran. */
  private zoomMinimum = 1;
  /** Où était le doigt (ou la souris) au dernier mouvement. */
  private dernierDoigt: { x: number; y: number } | null = null;
  /** Écart entre les deux doigts au dernier mouvement, pour le pincement. */
  private ecartEntreLesDoigts = 0;

  constructor() {
    super('SceneVille');
  }

  create(): void {
    this.ville = creerVilleDeDemonstration();

    this.cameras.main.setBackgroundColor(COULEUR_FOND);

    this.carte = this.add.container(0, 0);
    this.terrain = this.add.graphics();
    this.batiments = this.add.graphics();
    this.carte.add([this.terrain, this.batiments]);

    this.infos = this.add.text(12, 12, '', {
      fontFamily: 'system-ui, sans-serif',
      fontSize: '16px',
      color: COULEUR_TEXTE,
      backgroundColor: COULEUR_FOND_TEXTE,
      padding: { x: 8, y: 6 },
      lineSpacing: 4,
    });

    // Deux caméras : celle du jeu déplace et zoome la carte, celle de
    // l'interface reste fixe. Chacune ignore ce qui ne la regarde pas.
    this.cameraInterface = this.cameras.add(0, 0, this.scale.width, this.scale.height);
    this.cameraInterface.ignore(this.carte);
    this.cameras.main.ignore(this.infos);

    this.dessinerLeTerrain();
    this.dessinerLesBatiments();
    this.ecrireLesInfos();

    this.preparerLaCamera();
    this.preparerLesGestes();

    // Le temps s'écoule tout seul : un mois toutes les 5 secondes
    // (valeur prise dans src/data/temps.ts).
    this.time.addEvent({
      delay: DUREE_DU_MOIS_EN_SECONDES * 1000,
      loop: true,
      callback: this.passerUnMoisEtRedessiner,
      callbackScope: this,
    });

    // La fenêtre peut changer de taille (rotation du téléphone comprise).
    this.scale.on(Phaser.Scale.Events.RESIZE, this.quandLaFenetreChange, this);

    this.events.once(Phaser.Scenes.Events.SHUTDOWN, () => {
      this.scale.off(Phaser.Scale.Events.RESIZE, this.quandLaFenetreChange, this);
    });
  }

  /** Le pincement a besoin de suivre deux doigts d'un mouvement à l'autre. */
  update(): void {
    const premier = this.input.pointer1;
    const second = this.input.pointer2;

    if (!premier.isDown || !second.isDown) {
      this.ecartEntreLesDoigts = 0;

      return;
    }

    const ecart = Phaser.Math.Distance.Between(premier.x, premier.y, second.x, second.y);

    if (this.ecartEntreLesDoigts > 0) {
      this.zoomer(this.cameras.main.zoom * (ecart / this.ecartEntreLesDoigts));
    }

    this.ecartEntreLesDoigts = ecart;
  }

  // ---------------------------------------------------------------- la caméra

  private largeurDuMonde(): number {
    return this.ville.carte.largeur * TAILLE_CASE_EN_PIXELS;
  }

  private hauteurDuMonde(): number {
    return this.ville.carte.hauteur * TAILLE_CASE_EN_PIXELS;
  }

  private preparerLaCamera(): void {
    this.calculerLeZoomMinimum();
    this.cameras.main.setZoom(this.zoomMinimum);
    this.cameras.main.centerOn(this.largeurDuMonde() / 2, this.hauteurDuMonde() / 2);
  }

  /**
   * Garde la carte en vue après chaque geste :
   * - si elle tient entièrement à l'écran, on la centre ;
   * - sinon, on empêche la caméra de dépasser ses bords.
   */
  private garderLaCarteEnVue(): void {
    const camera = this.cameras.main;

    // Le point de la carte qui se trouve au centre de l'écran.
    const centreX = camera.scrollX + this.scale.width / 2;
    const centreY = camera.scrollY + this.scale.height / 2;

    // La moitié de ce que l'écran montre, mesurée sur la carte.
    const demiVueX = this.scale.width / 2 / camera.zoom;
    const demiVueY = this.scale.height / 2 / camera.zoom;

    camera.centerOn(
      this.centrerOuBorner(centreX, demiVueX, this.largeurDuMonde()),
      this.centrerOuBorner(centreY, demiVueY, this.hauteurDuMonde()),
    );
  }

  private centrerOuBorner(centre: number, demiVue: number, taille: number): number {
    if (demiVue * 2 >= taille) {
      return taille / 2;
    }

    return Phaser.Math.Clamp(centre, demiVue, taille - demiVue);
  }

  /** Au zoom minimum, la carte entière tient à l'écran : on ne peut pas la perdre. */
  private calculerLeZoomMinimum(): void {
    this.zoomMinimum = Math.min(
      this.scale.width / this.largeurDuMonde(),
      this.scale.height / this.hauteurDuMonde(),
    );
  }

  private zoomer(valeur: number): void {
    this.cameras.main.setZoom(Phaser.Math.Clamp(valeur, this.zoomMinimum, ZOOM_MAXIMUM));
    this.garderLaCarteEnVue();
  }

  private quandLaFenetreChange(): void {
    this.cameraInterface.setSize(this.scale.width, this.scale.height);
    this.calculerLeZoomMinimum();
    this.zoomer(this.cameras.main.zoom);
  }

  // ---------------------------------------------------------------- les gestes

  private preparerLesGestes(): void {
    // Par défaut Phaser ne suit qu'un doigt : il en faut deux pour pincer.
    this.input.addPointer(1);

    this.input.on(Phaser.Input.Events.POINTER_DOWN, (pointeur: Phaser.Input.Pointer) => {
      this.dernierDoigt = { x: pointeur.x, y: pointeur.y };
    });

    this.input.on(Phaser.Input.Events.POINTER_UP, () => {
      this.dernierDoigt = null;
    });

    this.input.on(Phaser.Input.Events.POINTER_MOVE, (pointeur: Phaser.Input.Pointer) => {
      this.deplacerLaCarte(pointeur);
    });

    this.input.on(
      Phaser.Input.Events.POINTER_WHEEL,
      (_pointeur: Phaser.Input.Pointer, _objets: unknown, _dx: number, dy: number) => {
        this.zoomer(
          dy > 0
            ? this.cameras.main.zoom / PAS_DE_ZOOM_MOLETTE
            : this.cameras.main.zoom * PAS_DE_ZOOM_MOLETTE,
        );
      },
    );
  }

  /**
   * Le doigt tire la carte. Quand deux doigts sont posés, on ne déplace pas :
   * c'est le pincement qui commande.
   */
  private deplacerLaCarte(pointeur: Phaser.Input.Pointer): void {
    if (!pointeur.isDown || this.dernierDoigt === null) {
      return;
    }

    if (this.input.pointer1.isDown && this.input.pointer2.isDown) {
      return;
    }

    const camera = this.cameras.main;

    camera.scrollX -= (pointeur.x - this.dernierDoigt.x) / camera.zoom;
    camera.scrollY -= (pointeur.y - this.dernierDoigt.y) / camera.zoom;

    this.dernierDoigt = { x: pointeur.x, y: pointeur.y };
    this.garderLaCarteEnVue();
  }

  // -------------------------------------------------------------- le dessin

  private passerUnMoisEtRedessiner(): void {
    passerUnMois(this.ville);
    this.dessinerLesBatiments();
    this.ecrireLesInfos();
  }

  private dessinerLeTerrain(): void {
    const { carte } = this.ville;

    this.terrain.clear();

    for (let y = 0; y < carte.hauteur; y += 1) {
      for (let x = 0; x < carte.largeur; x += 1) {
        this.terrain.fillStyle(COULEUR_TERRAIN[lireCase(carte, x, y).terrain], 1);
        this.terrain.fillRect(
          x * TAILLE_CASE_EN_PIXELS,
          y * TAILLE_CASE_EN_PIXELS,
          TAILLE_CASE_EN_PIXELS,
          TAILLE_CASE_EN_PIXELS,
        );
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
    const cote = TAILLE_CASE_EN_PIXELS - 2;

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
        const couleur =
          maison === null ? COULEUR_BATIMENT[batiment] : COULEUR_NIVEAU_MAISON[maison.niveau];
        const lettre =
          maison === null ? LETTRE_BATIMENT[batiment] : LETTRE_NIVEAU_MAISON[maison.niveau];

        this.batiments.fillStyle(couleur, 1);
        this.batiments.fillRect(
          x * TAILLE_CASE_EN_PIXELS + 1,
          y * TAILLE_CASE_EN_PIXELS + 1,
          cote,
          cote,
        );

        const texte = this.add
          .text(
            x * TAILLE_CASE_EN_PIXELS + TAILLE_CASE_EN_PIXELS / 2,
            y * TAILLE_CASE_EN_PIXELS + TAILLE_CASE_EN_PIXELS / 2,
            lettre,
            {
              fontFamily: 'system-ui, sans-serif',
              fontSize: `${Math.floor(TAILLE_CASE_EN_PIXELS * 0.7)}px`,
              color: COULEUR_LETTRE,
            },
          )
          .setOrigin(0.5, 0.5);

        this.carte.add(texte);
        this.lettres.push(texte);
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
  }

  /** 1870 → « 1 870 ». */
  private enFrancais(nombre: number): string {
    return nombre.toLocaleString('fr-FR');
  }
}
