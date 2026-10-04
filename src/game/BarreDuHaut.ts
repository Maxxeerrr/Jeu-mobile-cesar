import Phaser from 'phaser';

import { type Vitesse } from '../data/temps';
import {
  COULEUR_FOND_BARRE,
  COULEUR_TEXTE,
  COULEUR_TEXTE_ALERTE,
  HAUTEUR_BARRE_HAUT,
  HAUTEUR_LIGNE_BOUTONS,
  HAUTEUR_LIGNE_FINANCES,
} from './affichage';
import { Bouton } from './Bouton';

const ECART = 4;
const HAUTEUR_BOUTON = HAUTEUR_LIGNE_BOUTONS - ECART * 2;
const LARGEUR_VITESSE = 48;
const LARGEUR_RETOUR = 96;
const LARGEUR_IMPOT = 120;

const VITESSES_AFFICHEES: ReadonlyArray<{ vitesse: Vitesse; libelle: string }> = [
  { vitesse: 'pause', libelle: 'Pause' },
  { vitesse: 'x1', libelle: '×1' },
  { vitesse: 'x2', libelle: '×2' },
];

/**
 * La barre du haut, sur deux lignes.
 *
 * - En haut : date, deniers, habitants et blé à gauche ; taux d'impôt, pause,
 *   vitesses et « ↩ Retour » à droite.
 * - En dessous : mécontentement, dépenses du mois et tribut, qui passent en
 *   couleur d'alerte quand la ville est en danger.
 *
 * Elle ne décide rien : on lui donne le texte à écrire, elle prévient quand un
 * bouton est touché.
 *
 * **Provisoire** : le design définitif viendra avec les graphismes (S13).
 */
export class BarreDuHaut {
  private readonly fond: Phaser.GameObjects.Rectangle;
  private readonly texte: Phaser.GameObjects.Text;
  private readonly texteFinances: Phaser.GameObjects.Text;
  private readonly boutonImpot: Bouton;
  private readonly boutonsVitesse = new Map<Vitesse, Bouton>();
  private readonly boutonDefaire: Bouton;

  constructor(
    scene: Phaser.Scene,
    calque: Phaser.GameObjects.Layer,
    actions: {
      auChangementDeVitesse: (vitesse: Vitesse) => void;
      auDefaire: () => void;
      auChangementDImpot: () => void;
    },
  ) {
    // Le fond écoute le doigt : un toucher dans la barre ne doit pas
    // « traverser » vers la carte.
    this.fond = scene.add
      .rectangle(0, 0, 10, HAUTEUR_BARRE_HAUT, COULEUR_FOND_BARRE)
      .setOrigin(0, 0)
      .setInteractive();
    calque.add(this.fond);

    this.texte = scene.add
      .text(ECART * 3, HAUTEUR_LIGNE_BOUTONS / 2, '', {
        fontFamily: 'system-ui, sans-serif',
        fontSize: '15px',
        color: COULEUR_TEXTE,
      })
      .setOrigin(0, 0.5);
    calque.add(this.texte);

    this.texteFinances = scene.add
      .text(ECART * 3, HAUTEUR_LIGNE_BOUTONS + HAUTEUR_LIGNE_FINANCES / 2, '', {
        fontFamily: 'system-ui, sans-serif',
        fontSize: '13px',
        color: COULEUR_TEXTE,
      })
      .setOrigin(0, 0.5);
    calque.add(this.texteFinances);

    this.boutonImpot = new Bouton(scene, calque, 0, 0, 10, 10, '', actions.auChangementDImpot);

    for (const { vitesse, libelle } of VITESSES_AFFICHEES) {
      this.boutonsVitesse.set(
        vitesse,
        new Bouton(scene, calque, 0, 0, 10, 10, libelle, () => actions.auChangementDeVitesse(vitesse)),
      );
    }

    this.boutonDefaire = new Bouton(scene, calque, 0, 0, 10, 10, '↩ Retour', actions.auDefaire);
  }

  /** Range les boutons pour la largeur d'écran actuelle. */
  placer(): void {
    const { width } = this.fond.scene.scale;

    this.fond.setSize(width, HAUTEUR_BARRE_HAUT);

    let droite = width - ECART;

    droite -= LARGEUR_RETOUR;
    this.boutonDefaire.deplacer(droite, ECART, LARGEUR_RETOUR, HAUTEUR_BOUTON);

    // On range de droite à gauche : ×2, ×1, puis pause.
    droite -= ECART * 3;

    for (const { vitesse } of [...VITESSES_AFFICHEES].reverse()) {
      droite -= LARGEUR_VITESSE;
      this.boutonsVitesse.get(vitesse)!.deplacer(droite, ECART, LARGEUR_VITESSE, HAUTEUR_BOUTON);
      droite -= ECART;
    }

    droite -= ECART * 2 + LARGEUR_IMPOT;
    this.boutonImpot.deplacer(droite, ECART, LARGEUR_IMPOT, HAUTEUR_BOUTON);
  }

  ecrire(texte: string): void {
    this.texte.setText(texte);
  }

  /** La deuxième ligne, en couleur d'alerte si la ville est en danger. */
  ecrireLesFinances(texte: string, alerte: boolean): void {
    this.texteFinances.setText(texte);
    this.texteFinances.setColor(alerte ? COULEUR_TEXTE_ALERTE : COULEUR_TEXTE);
  }

  /** Le libellé du bouton d'impôt, par exemple « Impôt : Normal ». */
  ecrireLImpot(libelle: string): void {
    this.boutonImpot.changerLeLibelle(libelle);
  }

  /** Met en évidence la vitesse en cours. */
  marquerLaVitesse(vitesse: Vitesse): void {
    this.boutonsVitesse.forEach((bouton, cle) => bouton.marquerChoisi(cle === vitesse));
  }

  /** Grise « ↩ Retour » quand il n'y a rien à défaire. */
  rendreLeDefaireDisponible(disponible: boolean): void {
    this.boutonDefaire.rendreDisponible(disponible);
  }

  detruire(): void {
    this.fond.destroy();
    this.texte.destroy();
    this.texteFinances.destroy();
    this.boutonImpot.detruire();
    this.boutonsVitesse.forEach((bouton) => bouton.detruire());
    this.boutonDefaire.detruire();
  }
}
