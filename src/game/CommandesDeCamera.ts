import Phaser from 'phaser';

import { MARGE, TAILLE_CASE, TAILLE_CASE_CONFORTABLE, ZOOM_MAXIMUM } from './affichage';

/** Au-delà de cette distance, on considère que le doigt a glissé. */
const GLISSEMENT_MINIMAL = 8;

/**
 * Déplacement et zoom de la carte, au doigt et à la souris.
 *
 * Elle ne touche qu'à la caméra : elle ne lit ni ne modifie l'état du jeu.
 *
 * - un doigt (ou le bouton de la souris) qui glisse → on déplace la carte ;
 * - deux doigts qui s'écartent → on zoome, autour du point entre les doigts ;
 * - la molette → on zoome, autour du curseur.
 *
 * La carte ne peut jamais sortir de l'écran : après chaque geste, la vue est
 * ramenée dans les limites de la carte, et la carte est recentrée dans le sens
 * où elle est plus petite que l'écran.
 */
export class CommandesDeCamera {
  private readonly camera: Phaser.Cameras.Scene2D.Camera;
  private zoomMinimal = 0.1;
  private ecartEntreLesDoigts: number | null = null;
  private aGlisse = false;

  constructor(
    private readonly scene: Phaser.Scene,
    private readonly largeurMonde: number,
    private readonly hauteurMonde: number,
  ) {
    this.camera = scene.cameras.main;

    // Phaser suit un seul doigt par défaut : il en faut deux pour le pincement.
    scene.input.addPointer(1);

    scene.input.on(Phaser.Input.Events.POINTER_DOWN, this.auToucher, this);
    scene.input.on(Phaser.Input.Events.POINTER_MOVE, this.auDeplacement, this);
    scene.input.on(Phaser.Input.Events.POINTER_UP, this.auRelachement, this);
    scene.input.on(Phaser.Input.Events.POINTER_WHEEL, this.aLaMolette, this);

    scene.events.once(Phaser.Scenes.Events.SHUTDOWN, () => {
      scene.input.off(Phaser.Input.Events.POINTER_DOWN, this.auToucher, this);
      scene.input.off(Phaser.Input.Events.POINTER_MOVE, this.auDeplacement, this);
      scene.input.off(Phaser.Input.Events.POINTER_UP, this.auRelachement, this);
      scene.input.off(Phaser.Input.Events.POINTER_WHEEL, this.aLaMolette, this);
    });
  }

  /**
   * Le dernier geste était-il un glissement ?
   * Servira à la session 9 : un toucher bref sélectionne, un glissé déplace.
   */
  get leDernierGesteEtaitUnGlissement(): boolean {
    return this.aGlisse;
  }

  /**
   * Vue de départ : assez zoomée pour qu'une case se touche au doigt.
   *
   * On ne part pas sur la carte entière : sur un écran de téléphone en
   * paysage, elle tiendrait avec des cases de 10 pixels, impossibles à viser,
   * et le glissé n'aurait aucun effet puisque tout serait déjà visible.
   */
  cadrerAuDepart(): void {
    this.recalculerLeZoomMinimal();

    const zoomConfortable = TAILLE_CASE_CONFORTABLE / TAILLE_CASE;

    this.camera.setZoom(
      Phaser.Math.Clamp(zoomConfortable, this.zoomMinimal, ZOOM_MAXIMUM),
    );
    this.centrerSurLaCarte();
  }

  /** Cadre la carte entière : ce que fait un dézoom complet. */
  cadrerLaCarteEntiere(): void {
    this.recalculerLeZoomMinimal();
    this.camera.setZoom(this.zoomMinimal);
    this.centrerSurLaCarte();
  }

  /** Place la vue au milieu de la carte. */
  private centrerSurLaCarte(): void {
    this.camera.setScroll(
      this.largeurMonde / 2 - this.camera.width / 2,
      this.hauteurMonde / 2 - this.camera.height / 2,
    );
    this.ramenerLaVueDansLaCarte();
  }

  /**
   * L'écran a changé de taille : on refait le calcul du zoom minimal et on
   * remet la vue dans les clous, sans bousculer le joueur.
   */
  recalculerLesLimites(): void {
    this.recalculerLeZoomMinimal();

    if (this.camera.zoom < this.zoomMinimal) {
      this.camera.setZoom(this.zoomMinimal);
    }

    this.ramenerLaVueDansLaCarte();
  }

  /**
   * Le zoom minimal est celui qui fait tenir la carte entière à l'écran :
   * on ne peut donc jamais dézoomer au point de perdre la carte.
   */
  private recalculerLeZoomMinimal(): void {
    // On lit la taille de la caméra, et non celle de l'écran : la caméra
    // s'arrête au-dessus de la barre de boutons.
    const { width, height } = this.camera;

    this.zoomMinimal = Math.min(
      (width - MARGE * 2) / this.largeurMonde,
      (height - MARGE * 2) / this.hauteurMonde,
    );
  }

  /**
   * Empêche la carte de sortir de l'écran.
   *
   * Dans le sens où la carte est plus petite que la vue, on la centre ;
   * dans l'autre, on retient la vue aux bords de la carte.
   *
   * On fait ce calcul nous-mêmes plutôt qu'avec `camera.setBounds()` :
   * les limites de Phaser collent la carte dans le coin haut-gauche dès
   * qu'elle est plus petite que l'écran, ce qui est laid.
   */
  private ramenerLaVueDansLaCarte(): void {
    const { width, height, zoom } = this.camera;
    const vueLargeur = width / zoom;
    const vueHauteur = height / zoom;

    const milieuX =
      vueLargeur >= this.largeurMonde
        ? this.largeurMonde / 2
        : Phaser.Math.Clamp(
            this.camera.scrollX + width / 2,
            vueLargeur / 2,
            this.largeurMonde - vueLargeur / 2,
          );

    const milieuY =
      vueHauteur >= this.hauteurMonde
        ? this.hauteurMonde / 2
        : Phaser.Math.Clamp(
            this.camera.scrollY + height / 2,
            vueHauteur / 2,
            this.hauteurMonde - vueHauteur / 2,
          );

    this.camera.setScroll(milieuX - width / 2, milieuY - height / 2);
  }

  private auToucher(): void {
    this.aGlisse = false;
    this.ecartEntreLesDoigts = null;
  }

  private auRelachement(): void {
    this.ecartEntreLesDoigts = null;
  }

  private auDeplacement(pointeur: Phaser.Input.Pointer): void {
    const { pointer1, pointer2 } = this.scene.input;

    if (pointer1.isDown && pointer2.isDown) {
      this.pincer(pointer1, pointer2);

      return;
    }

    if (!pointeur.isDown) {
      return;
    }

    const dx = pointeur.x - pointeur.prevPosition.x;
    const dy = pointeur.y - pointeur.prevPosition.y;

    if (!this.aGlisse && pointeur.getDistance() < GLISSEMENT_MINIMAL) {
      return;
    }

    this.aGlisse = true;

    // On divise par le zoom : un doigt qui parcourt 10 pixels d'écran doit
    // parcourir 10 pixels d'écran sur la carte, pas 10 pixels de monde.
    this.camera.setScroll(
      this.camera.scrollX - dx / this.camera.zoom,
      this.camera.scrollY - dy / this.camera.zoom,
    );
    this.ramenerLaVueDansLaCarte();
  }

  private pincer(premier: Phaser.Input.Pointer, second: Phaser.Input.Pointer): void {
    this.aGlisse = true;

    const ecart = Phaser.Math.Distance.Between(premier.x, premier.y, second.x, second.y);

    if (this.ecartEntreLesDoigts === null || this.ecartEntreLesDoigts === 0) {
      this.ecartEntreLesDoigts = ecart;

      return;
    }

    const milieuX = (premier.x + second.x) / 2;
    const milieuY = (premier.y + second.y) / 2;

    this.zoomerAutourDe(this.camera.zoom * (ecart / this.ecartEntreLesDoigts), milieuX, milieuY);

    this.ecartEntreLesDoigts = ecart;
  }

  private aLaMolette(
    pointeur: Phaser.Input.Pointer,
    _survoles: unknown,
    _dx: number,
    dy: number,
  ): void {
    // Molette vers le haut (dy négatif) : on se rapproche.
    this.zoomerAutourDe(this.camera.zoom * (dy > 0 ? 0.85 : 1.18), pointeur.x, pointeur.y);
  }

  /**
   * Change le zoom en gardant sous le doigt le point de la carte qui s'y
   * trouvait déjà : sans cela, la carte fuit dès qu'on zoome.
   */
  private zoomerAutourDe(zoomVoulu: number, ecranX: number, ecranY: number): void {
    const zoom = Phaser.Math.Clamp(zoomVoulu, this.zoomMinimal, ZOOM_MAXIMUM);

    if (zoom === this.camera.zoom) {
      return;
    }

    const avant = this.camera.getWorldPoint(ecranX, ecranY);

    this.camera.setZoom(zoom);

    const apres = this.camera.getWorldPoint(ecranX, ecranY);

    this.camera.setScroll(
      this.camera.scrollX + (avant.x - apres.x),
      this.camera.scrollY + (avant.y - apres.y),
    );
    this.ramenerLaVueDansLaCarte();
  }
}
