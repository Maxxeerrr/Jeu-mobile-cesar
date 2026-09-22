import Phaser from 'phaser';

import { BATIMENTS, IDENTIFIANTS_BATIMENTS, type IdentifiantBatiment } from '../data/batiments';
import { PAS_DE_ZOOM_MOLETTE, TAILLE_CASE_EN_PIXELS, ZOOM_MAXIMUM } from '../data/camera';
import {
  COULEUR_APERCU_POSSIBLE,
  COULEUR_APERCU_REFUSE,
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
import { DUREE_MAXIMUM_DUN_TOUCHER, GLISSE_MAXIMUM_POUR_UN_TOUCHER } from '../data/tactile';
import { DUREE_DU_MOIS_EN_SECONDES } from '../data/temps';
import { lireCase } from '../sim/carte';
import { creerVilleDeDemonstration } from '../sim/demonstration';
import { populationTotale } from '../sim/maisons';
import { passerUnMois } from '../sim/temps';
import {
  construire,
  defaireLaDerniereAction,
  demolir,
  peutConstruire,
  peutDefaire,
  peutDemolir,
  type Resultat,
  type Ville,
} from '../sim/ville';
import { creerBouton, marquerLeBoutonChoisi } from './bouton';

/** Ce que le joueur a choisi de faire au prochain toucher. */
type Outil = IdentifiantBatiment | 'demolition';

const MARGE = 8;

/**
 * L'affichage de la ville (sessions 7, 8 et 9).
 *
 * Cette scène ne décide rien : elle lit `src/sim`, le dessine, et lui
 * transmet ce que le joueur demande. Toutes les règles restent dans la
 * simulation.
 *
 * - le temps passe tout seul, un mois toutes les 5 secondes ;
 * - la caméra se déplace au doigt et zoome au pincement ;
 * - un toucher bref choisit une case, un glissé déplace la carte.
 */
export class SceneVille extends Phaser.Scene {
  private ville!: Ville;

  /** Tout ce qui appartient à la carte : la caméra de jeu ne bouge que ça. */
  private carte!: Phaser.GameObjects.Container;
  /** Tout ce qui appartient à l'interface : elle, ne bouge jamais. */
  private interface!: Phaser.GameObjects.Container;
  /** Une deuxième caméra, fixe, qui ne dessine que l'interface. */
  private cameraInterface!: Phaser.Cameras.Scene2D.Camera;

  private terrain!: Phaser.GameObjects.Graphics;
  private batiments!: Phaser.GameObjects.Graphics;
  private apercu!: Phaser.GameObjects.Graphics;
  private lettres: Phaser.GameObjects.Text[] = [];

  private infos!: Phaser.GameObjects.Text;
  private message!: Phaser.GameObjects.Text;
  private boutonsDOutil = new Map<Outil, Phaser.GameObjects.Text>();
  private boutonDefaire!: Phaser.GameObjects.Text;
  private boutonValider!: Phaser.GameObjects.Text;
  private boutonAnnuler!: Phaser.GameObjects.Text;

  /** En dessous de ce zoom, la carte serait plus petite que l'écran. */
  private zoomMinimum = 1;
  /** Où était le doigt (ou la souris) au dernier mouvement. */
  private dernierDoigt: { x: number; y: number } | null = null;
  /** Écart entre les deux doigts au dernier mouvement, pour le pincement. */
  private ecartEntreLesDoigts = 0;
  /** Où et quand le doigt s'est posé, pour reconnaître un toucher bref. */
  private debutDuToucher: { x: number; y: number; temps: number } | null = null;
  /** Vrai quand le doigt vient de toucher un bouton : la carte l'ignore. */
  private boutonTouche = false;

  private outil: Outil | null = null;
  /** La case visée, en attente de Valider ou d'Annuler. */
  private caseVisee: { x: number; y: number } | null = null;
  private verdict: Resultat | null = null;

  constructor() {
    super('SceneVille');
  }

  create(): void {
    this.ville = creerVilleDeDemonstration();

    this.cameras.main.setBackgroundColor(COULEUR_FOND);

    this.carte = this.add.container(0, 0);
    this.terrain = this.add.graphics();
    this.batiments = this.add.graphics();
    this.apercu = this.add.graphics();
    this.carte.add([this.terrain, this.batiments, this.apercu]);

    this.interface = this.add.container(0, 0);
    this.construireLInterface();

    // Deux caméras : celle du jeu déplace et zoome la carte, celle de
    // l'interface reste fixe. Chacune ignore ce qui ne la regarde pas.
    this.cameraInterface = this.cameras.add(0, 0, this.scale.width, this.scale.height);
    this.cameraInterface.ignore(this.carte);
    this.cameras.main.ignore(this.interface);

    this.dessinerLeTerrain();
    this.dessinerLesBatiments();
    this.ecrireLesInfos();
    this.placerLInterface();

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

  private quandLaFenetreChange(): void {
    this.cameraInterface.setSize(this.scale.width, this.scale.height);
    this.calculerLeZoomMinimum();
    this.zoomer(this.cameras.main.zoom);
    this.placerLInterface();
  }

  // ---------------------------------------------------------------- les gestes

  private preparerLesGestes(): void {
    // Par défaut Phaser ne suit qu'un doigt : il en faut deux pour pincer.
    this.input.addPointer(1);

    this.input.on(Phaser.Input.Events.POINTER_DOWN, (pointeur: Phaser.Input.Pointer) => {
      this.boutonTouche = false;
      this.dernierDoigt = { x: pointeur.x, y: pointeur.y };
      this.debutDuToucher = { x: pointeur.x, y: pointeur.y, temps: this.time.now };
    });

    this.input.on(Phaser.Input.Events.POINTER_MOVE, (pointeur: Phaser.Input.Pointer) => {
      this.deplacerLaCarte(pointeur);
    });

    this.input.on(Phaser.Input.Events.POINTER_UP, (pointeur: Phaser.Input.Pointer) => {
      this.quandLeDoigtSeLeve(pointeur);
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

  /** Un toucher bref et sans glissé vise une case ; sinon c'était la caméra. */
  private quandLeDoigtSeLeve(pointeur: Phaser.Input.Pointer): void {
    const debut = this.debutDuToucher;

    this.dernierDoigt = null;
    this.debutDuToucher = null;

    if (this.boutonTouche || debut === null) {
      this.boutonTouche = false;

      return;
    }

    const glisse = Phaser.Math.Distance.Between(debut.x, debut.y, pointeur.x, pointeur.y);
    const duree = this.time.now - debut.temps;

    if (glisse <= GLISSE_MAXIMUM_POUR_UN_TOUCHER && duree <= DUREE_MAXIMUM_DUN_TOUCHER) {
      this.viserUneCase(pointeur);
    }
  }

  // ------------------------------------------------------- construire au doigt

  private viserUneCase(pointeur: Phaser.Input.Pointer): void {
    if (this.outil === null) {
      this.dire('Choisis d’abord un bâtiment, ou « Démolir ».');

      return;
    }

    const point = this.cameras.main.getWorldPoint(pointeur.x, pointeur.y);
    const x = Math.floor(point.x / TAILLE_CASE_EN_PIXELS);
    const y = Math.floor(point.y / TAILLE_CASE_EN_PIXELS);

    this.caseVisee = { x, y };
    this.verdict =
      this.outil === 'demolition'
        ? peutDemolir(this.ville, x, y)
        : peutConstruire(this.ville, this.outil, x, y);

    this.dire(this.verdict.ok ? this.phraseDeLAction() : this.verdict.message);
    this.dessinerLApercu();
    this.placerLInterface();
  }

  private phraseDeLAction(): string {
    if (this.outil === null || this.outil === 'demolition') {
      return 'Démolir ce bâtiment ? On ne récupère rien.';
    }

    const batiment = BATIMENTS[this.outil];

    return `Poser ${batiment.nom} pour ${batiment.cout} deniers ?`;
  }

  private valider(): void {
    if (this.caseVisee === null || this.outil === null || this.verdict?.ok !== true) {
      return;
    }

    const { x, y } = this.caseVisee;
    const resultat =
      this.outil === 'demolition'
        ? demolir(this.ville, x, y)
        : construire(this.ville, this.outil, x, y);

    this.dire(resultat.ok ? 'C’est fait.' : resultat.message);
    this.oublierLaCaseVisee();
    this.dessinerLesBatiments();
    this.ecrireLesInfos();
    this.placerLInterface();
  }

  private annuler(): void {
    this.oublierLaCaseVisee();
    this.dire('Annulé.');
    this.placerLInterface();
  }

  private defaire(): void {
    const resultat = defaireLaDerniereAction(this.ville);

    this.dire(resultat.ok ? 'Dernière action défaite.' : resultat.message);
    this.oublierLaCaseVisee();
    this.dessinerLesBatiments();
    this.ecrireLesInfos();
    this.placerLInterface();
  }

  private oublierLaCaseVisee(): void {
    this.caseVisee = null;
    this.verdict = null;
    this.apercu.clear();
  }

  private choisirLOutil(outil: Outil): void {
    // Toucher deux fois le même bouton le repose.
    this.outil = this.outil === outil ? null : outil;

    this.boutonsDOutil.forEach((bouton, sien) => {
      marquerLeBoutonChoisi(bouton, sien === this.outil);
    });

    this.oublierLaCaseVisee();
    this.dire(
      this.outil === null ? 'Aucun bâtiment choisi.' : 'Touche une case pour voir si c’est possible.',
    );
    this.placerLInterface();
  }

  // -------------------------------------------------------------- l'interface

  /** Enveloppe un bouton : la carte doit ignorer le toucher qui l'a visé. */
  private bouton(etiquette: string, action: () => void): Phaser.GameObjects.Text {
    const bouton = creerBouton(this, etiquette, () => {
      this.boutonTouche = true;
      action();
    });

    this.interface.add(bouton);

    return bouton;
  }

  private construireLInterface(): void {
    this.infos = this.add.text(MARGE, MARGE, '', {
      fontFamily: 'system-ui, sans-serif',
      fontSize: '16px',
      color: COULEUR_TEXTE,
      backgroundColor: COULEUR_FOND_TEXTE,
      padding: { x: 8, y: 6 },
      lineSpacing: 4,
    });

    this.message = this.add.text(MARGE, 0, 'Choisis un bâtiment, puis touche une case.', {
      fontFamily: 'system-ui, sans-serif',
      fontSize: '15px',
      color: COULEUR_TEXTE,
      backgroundColor: COULEUR_FOND_TEXTE,
      padding: { x: 8, y: 6 },
    });

    this.interface.add([this.infos, this.message]);

    for (const identifiant of IDENTIFIANTS_BATIMENTS) {
      const batiment = BATIMENTS[identifiant];

      this.boutonsDOutil.set(
        identifiant,
        this.bouton(`${batiment.nomCourt} ${batiment.cout}`, () => this.choisirLOutil(identifiant)),
      );
    }

    this.boutonsDOutil.set(
      'demolition',
      this.bouton('Démolir', () => this.choisirLOutil('demolition')),
    );

    this.boutonDefaire = this.bouton('Défaire', () => this.defaire());
    this.boutonValider = this.bouton('Valider', () => this.valider());
    this.boutonAnnuler = this.bouton('Annuler', () => this.annuler());
  }

  /**
   * Range l'interface en partant du bas de l'écran : les boutons de
   * bâtiments d'abord, puis Valider / Annuler, puis le message.
   * Tout est recalculé quand l'écran change de taille.
   */
  private placerLInterface(): void {
    const enAttente = this.caseVisee !== null;

    this.boutonValider.setVisible(enAttente && this.verdict?.ok === true);
    this.boutonAnnuler.setVisible(enAttente);
    this.boutonDefaire.setAlpha(peutDefaire(this.ville) ? 1 : 0.4);

    const lignes = this.repartirEnLignes([...this.boutonsDOutil.values(), this.boutonDefaire]);
    let bas = this.scale.height - MARGE;

    for (const ligne of lignes.reverse()) {
      const hauteur = Math.max(...ligne.map((bouton) => bouton.height));
      let x = MARGE;

      bas -= hauteur;

      for (const bouton of ligne) {
        bouton.setPosition(x, bas);
        x += bouton.width + MARGE;
      }

      bas -= MARGE;
    }

    if (enAttente) {
      bas -= this.boutonAnnuler.height;
      this.boutonValider.setPosition(MARGE, bas);
      this.boutonAnnuler.setPosition(
        MARGE + (this.boutonValider.visible ? this.boutonValider.width + MARGE : 0),
        bas,
      );
      bas -= MARGE;
    }

    bas -= this.message.height;
    this.message.setPosition(MARGE, bas);
  }

  /** Coupe la rangée de boutons en autant de lignes que l'écran l'exige. */
  private repartirEnLignes(
    boutons: readonly Phaser.GameObjects.Text[],
  ): Phaser.GameObjects.Text[][] {
    const largeurMaximum = this.scale.width - MARGE;
    const lignes: Phaser.GameObjects.Text[][] = [[]];
    let x = MARGE;

    for (const bouton of boutons) {
      const ligne = lignes[lignes.length - 1]!;

      if (ligne.length > 0 && x + bouton.width > largeurMaximum) {
        lignes.push([bouton]);
        x = MARGE + bouton.width + MARGE;
        continue;
      }

      ligne.push(bouton);
      x += bouton.width + MARGE;
    }

    return lignes;
  }

  private dire(phrase: string): void {
    this.message.setText(phrase);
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
        // Les lettres naissent après la mise en place des caméras : il faut
        // redire à celle de l'interface qu'elles ne la regardent pas.
        this.cameraInterface.ignore(texte);
        this.lettres.push(texte);
      }
    }
  }

  /** Le cadre vert ou rouge sur la case visée. */
  private dessinerLApercu(): void {
    this.apercu.clear();

    if (this.caseVisee === null || this.verdict === null) {
      return;
    }

    const { x, y } = this.caseVisee;
    const { carte } = this.ville;

    if (x < 0 || y < 0 || x >= carte.largeur || y >= carte.hauteur) {
      return;
    }

    const couleur = this.verdict.ok ? COULEUR_APERCU_POSSIBLE : COULEUR_APERCU_REFUSE;

    this.apercu.fillStyle(couleur, 0.35);
    this.apercu.fillRect(
      x * TAILLE_CASE_EN_PIXELS,
      y * TAILLE_CASE_EN_PIXELS,
      TAILLE_CASE_EN_PIXELS,
      TAILLE_CASE_EN_PIXELS,
    );
    this.apercu.lineStyle(2, couleur, 1);
    this.apercu.strokeRect(
      x * TAILLE_CASE_EN_PIXELS + 1,
      y * TAILLE_CASE_EN_PIXELS + 1,
      TAILLE_CASE_EN_PIXELS - 2,
      TAILLE_CASE_EN_PIXELS - 2,
    );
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
