import Phaser from 'phaser';

import {
  BATIMENTS,
  batimentsDeLaCategorie,
  CATEGORIES,
  type CategorieBatiment,
  type IdentifiantBatiment,
  NOM_DE_LA_CATEGORIE,
} from '../data/batiments';
import { Bouton } from './Bouton';

/** L'outil en main : un bâtiment à poser, la démolition, ou rien. */
export type Outil = IdentifiantBatiment | 'demolir' | null;

export const HAUTEUR_BARRE = 52;
const HAUTEUR_BOUTON_ACTION = 36;
const ECART = 4;

/**
 * Le menu de construction, rangé par catégories.
 *
 * En bas : une rangée de catégories (Base, Vivres, Santé, Culture) et le
 * bouton Démolir. Toucher une catégorie ouvre ses bâtiments juste au-dessus.
 *
 * Ce rangement n'est pas décoratif : avec treize bâtiments, une seule rangée
 * donnerait des boutons de 60 pixels, trop serrés pour un doigt.
 *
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
  private readonly boutonsCategorie = new Map<CategorieBatiment, Bouton>();
  private readonly boutonsBatiment = new Map<IdentifiantBatiment, Bouton>();
  private readonly boutonDemolir: Bouton;
  private readonly boutonValider: Bouton;
  private readonly boutonAnnuler: Bouton;
  private readonly boutonDefaire: Bouton;
  private categorieOuverte: CategorieBatiment | null = null;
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
    for (const categorie of CATEGORIES) {
      this.boutonsCategorie.set(
        categorie,
        new Bouton(scene, calque, 0, 0, 10, 10, NOM_DE_LA_CATEGORIE[categorie], () =>
          this.ouvrirLaCategorie(categorie),
        ),
      );

      for (const batiment of batimentsDeLaCategorie(categorie)) {
        const { nom, cout } = BATIMENTS[batiment];

        this.boutonsBatiment.set(
          batiment,
          new Bouton(scene, calque, 0, 0, 10, 10, `${nom}\n${cout}`, () => this.choisir(batiment)),
        );
      }
    }

    this.boutonDemolir = new Bouton(scene, calque, 0, 0, 10, 10, 'Démolir', () =>
      this.choisir('demolir'),
    );

    this.boutonValider = new Bouton(scene, calque, 0, 0, 10, 10, 'Valider', actions.aLaValidation);
    this.boutonAnnuler = new Bouton(scene, calque, 0, 0, 10, 10, 'Annuler', actions.aLAnnulation);
    this.boutonDefaire = new Bouton(scene, calque, 0, 0, 10, 10, '↩ Retour', actions.auDefaire);

    this.montrerLesActions(false);
    this.montrerLesBatiments();
  }

  get outil(): Outil {
    return this.outilChoisi;
  }

  /** Hauteur occupée en bas de l'écran : une rangée, ou deux si une catégorie est ouverte. */
  get hauteurOccupee(): number {
    return this.categorieOuverte === null ? HAUTEUR_BARRE : HAUTEUR_BARRE * 2;
  }

  /** Range les boutons pour la taille d'écran actuelle. */
  placer(): void {
    const { width, height } = this.scene.scale;

    this.placerUneRangee(
      [...this.boutonsCategorie.values(), this.boutonDemolir],
      width,
      height - HAUTEUR_BARRE,
    );

    if (this.categorieOuverte !== null) {
      const batiments = batimentsDeLaCategorie(this.categorieOuverte).map(
        (id) => this.boutonsBatiment.get(id)!,
      );

      this.placerUneRangee(batiments, width, height - HAUTEUR_BARRE * 2);
    }

    const largeurAction = 100;
    const hautActions = height - this.hauteurOccupee - HAUTEUR_BOUTON_ACTION - ECART * 2;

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
    this.boutonsCategorie.forEach((bouton) => bouton.detruire());
    this.boutonsBatiment.forEach((bouton) => bouton.detruire());
    this.boutonDemolir.detruire();
    this.boutonValider.detruire();
    this.boutonAnnuler.detruire();
    this.boutonDefaire.detruire();
  }

  private placerUneRangee(boutons: Bouton[], largeurEcran: number, haut: number): void {
    const largeur = (largeurEcran - ECART * (boutons.length + 1)) / boutons.length;

    boutons.forEach((bouton, i) => {
      bouton.deplacer(
        ECART + i * (largeur + ECART),
        haut + ECART,
        largeur,
        HAUTEUR_BARRE - ECART * 2,
      );
    });
  }

  /** Ouvre une catégorie, ou la referme si on retouche la même. */
  private ouvrirLaCategorie(categorie: CategorieBatiment): void {
    this.categorieOuverte = this.categorieOuverte === categorie ? null : categorie;

    // Changer ou refermer une catégorie repose le bâtiment en main : sinon on
    // le garderait sans voir son bouton, et on poserait un temple en croyant
    // poser un puits.
    if (this.outilChoisi !== 'demolir') {
      this.outilChoisi = null;
      this.boutonsBatiment.forEach((bouton) => bouton.marquerChoisi(false));
    }

    this.boutonsCategorie.forEach((bouton, cle) =>
      bouton.marquerChoisi(cle === this.categorieOuverte),
    );
    this.montrerLesBatiments();
    this.placer();
    this.actions.auChangementDOutil();
  }

  /** Choisir un bâtiment, ou le reposer si on retouche le même. */
  private choisir(outil: IdentifiantBatiment | 'demolir'): void {
    this.outilChoisi = this.outilChoisi === outil ? null : outil;

    if (this.outilChoisi === 'demolir') {
      this.categorieOuverte = null;
      this.boutonsCategorie.forEach((bouton) => bouton.marquerChoisi(false));
      this.montrerLesBatiments();
      this.placer();
    }

    this.boutonDemolir.marquerChoisi(this.outilChoisi === 'demolir');
    this.boutonsBatiment.forEach((bouton, cle) => bouton.marquerChoisi(cle === this.outilChoisi));
    this.actions.auChangementDOutil();
  }

  /** N'affiche que les bâtiments de la catégorie ouverte. */
  private montrerLesBatiments(): void {
    const visibles =
      this.categorieOuverte === null ? [] : batimentsDeLaCategorie(this.categorieOuverte);

    this.boutonsBatiment.forEach((bouton, cle) => bouton.montrer(visibles.includes(cle)));
  }
}
