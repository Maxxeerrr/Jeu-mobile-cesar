import Phaser from 'phaser';

import { BATIMENTS, IDENTIFIANTS_BATIMENTS, type IdentifiantBatiment } from '../data/batiments';
import { Bouton } from './Bouton';

/** L'outil en main : un bâtiment à poser, la démolition, ou rien. */
export type Outil = IdentifiantBatiment | 'demolir' | null;

export const HAUTEUR_BARRE = 52;
const HAUTEUR_BOUTON_ACTION = 36;
const ECART = 4;

/**
 * Les boutons du bas : un par bâtiment, plus la démolition.
 * Au-dessus, quand une case est visée : Valider et Annuler.
 * En haut à droite : « ↩ Retour », qui défait la dernière action.
 *
 * Les trois noms sont volontairement sans rapport les uns avec les autres.
 * « Défaire » et « Démolir » se ressemblaient trop : on confondait le bouton
 * qui annule la dernière pose avec l'outil qui détruit la case visée.
 *
 * **Provisoire** : le design de l'interface est la session 10.
 */
export class BarreDeConstruction {
  private readonly outils = new Map<IdentifiantBatiment | 'demolir', Bouton>();
  private readonly boutonValider: Bouton;
  private readonly boutonAnnuler: Bouton;
  private readonly boutonDefaire: Bouton;
  private outilChoisi: Outil = null;

  constructor(
    private readonly scene: Phaser.Scene,
    calque: Phaser.GameObjects.Layer,
    private readonly actions: {
      auChangementDOutil: () => void;
      aLaValidation: () => void;
      aLAnnulation: () => void;
      auDefaire: () => void;
    },
  ) {
    for (const batiment of IDENTIFIANTS_BATIMENTS) {
      const { nom, cout } = BATIMENTS[batiment];

      this.outils.set(
        batiment,
        new Bouton(scene, calque, 0, 0, 10, 10, `${nomCourt(nom)}\n${cout}`, () =>
          this.choisir(batiment),
        ),
      );
    }

    this.outils.set(
      'demolir',
      new Bouton(scene, calque, 0, 0, 10, 10, 'Démolir', () => this.choisir('demolir')),
    );

    this.boutonValider = new Bouton(scene, calque, 0, 0, 10, 10, 'Valider', actions.aLaValidation);
    this.boutonAnnuler = new Bouton(scene, calque, 0, 0, 10, 10, 'Annuler', actions.aLAnnulation);
    this.boutonDefaire = new Bouton(scene, calque, 0, 0, 10, 10, '↩ Retour', actions.auDefaire);

    this.montrerLesActions(false);
  }

  get outil(): Outil {
    return this.outilChoisi;
  }

  /** Range les boutons pour la taille d'écran actuelle. */
  placer(): void {
    const { width, height } = this.scene.scale;
    const nombre = this.outils.size;
    const largeur = (width - ECART * (nombre + 1)) / nombre;
    const hautBarre = height - HAUTEUR_BARRE;

    let x = ECART;

    for (const bouton of this.outils.values()) {
      bouton.deplacer(x, hautBarre + ECART, largeur, HAUTEUR_BARRE - ECART * 2);
      x += largeur + ECART;
    }

    const largeurAction = 100;
    const hautActions = hautBarre - HAUTEUR_BOUTON_ACTION - ECART * 2;

    this.boutonAnnuler.deplacer(
      width - largeurAction - ECART,
      hautActions,
      largeurAction,
      HAUTEUR_BOUTON_ACTION,
    );
    this.boutonValider.deplacer(
      width - largeurAction * 2 - ECART * 2,
      hautActions,
      largeurAction,
      HAUTEUR_BOUTON_ACTION,
    );
    this.boutonDefaire.deplacer(width - 104 - ECART, ECART, 104, HAUTEUR_BOUTON_ACTION);
  }

  /** Montre ou cache les boutons Valider et Annuler. */
  montrerLesActions(visible: boolean): void {
    this.boutonValider.montrer(visible);
    this.boutonAnnuler.montrer(visible);
  }

  /** Grise Valider quand l'action visée est impossible. */
  rendreLaValidationDisponible(disponible: boolean): void {
    this.boutonValider.rendreDisponible(disponible);
  }

  /** Grise « ↩ Retour » quand il n'y a rien à défaire. */
  rendreLeDefaireDisponible(disponible: boolean): void {
    this.boutonDefaire.rendreDisponible(disponible);
  }

  detruire(): void {
    this.outils.forEach((bouton) => bouton.detruire());
    this.boutonValider.detruire();
    this.boutonAnnuler.detruire();
    this.boutonDefaire.detruire();
  }

  /** Choisir un outil, ou le reposer si on retouche le même. */
  private choisir(outil: IdentifiantBatiment | 'demolir'): void {
    this.outilChoisi = this.outilChoisi === outil ? null : outil;

    this.outils.forEach((bouton, cle) => bouton.marquerChoisi(cle === this.outilChoisi));
    this.actions.auChangementDOutil();
  }
}

/** Raccourcit les noms trop longs pour tenir dans un bouton. */
function nomCourt(nom: string): string {
  return nom.startsWith('Parcelle') ? 'Maison' : nom.replace('Ferme de blé', 'Ferme');
}
