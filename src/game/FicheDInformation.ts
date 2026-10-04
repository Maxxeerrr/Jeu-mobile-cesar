import Phaser from 'phaser';

import { BATIMENTS, BATIMENT_GRENIER } from '../data/batiments';
import { DUREE_DE_VIE_EN_MOIS } from '../data/imprevus';
import { NOM_DU_NIVEAU } from '../data/maisons';
import { NOM_DU_SERVICE } from '../data/services';
import { type Case, estDansLaCarte, lireCase } from '../sim/carte';
import { estVieux } from '../sim/imprevus';
import { type DiagnosticDeLaMaison, diagnosticDeLaMaison } from '../sim/maisons';
import { capaciteDeStockage, type Ville } from '../sim/ville';
import { COULEUR_FOND_BARRE, COULEUR_TEXTE, TAILLE_CASE } from './affichage';
import { Bouton } from './Bouton';

const LARGEUR = 290;
const MARGE_INTERNE = 10;
const COULEUR_SELECTION = 0xffffff;

/**
 * La fiche d'info : toucher un bâtiment (sans outil en main) l'ouvre.
 *
 * Pour une habitation, elle dit ce qui est présent et ce qui manque pour
 * monter d'un niveau. Elle ne calcule rien : tout vient de la simulation
 * (`diagnosticDeLaMaison`), elle ne fait que mettre en mots.
 */
export class FicheDInformation {
  private readonly contour: Phaser.GameObjects.Rectangle;
  private readonly fond: Phaser.GameObjects.Rectangle;
  private readonly texte: Phaser.GameObjects.Text;
  private readonly boutonFermer: Bouton;
  private caseChoisie: { x: number; y: number } | null = null;
  private haut = 0;

  constructor(
    scene: Phaser.Scene,
    calqueMonde: Phaser.GameObjects.Layer,
    calqueInterface: Phaser.GameObjects.Layer,
    private readonly ville: Ville,
  ) {
    this.contour = scene.add
      .rectangle(0, 0, TAILLE_CASE, TAILLE_CASE)
      .setOrigin(0, 0)
      .setStrokeStyle(2, COULEUR_SELECTION)
      .setVisible(false);
    calqueMonde.add(this.contour);

    // Le fond écoute le doigt : un toucher sur la fiche ne doit pas viser
    // la case cachée dessous.
    this.fond = scene.add
      .rectangle(0, 0, LARGEUR, 10, COULEUR_FOND_BARRE, 0.94)
      .setOrigin(0, 0)
      .setStrokeStyle(1, 0x7a6a3a)
      .setInteractive()
      .setVisible(false);
    calqueInterface.add(this.fond);

    this.texte = scene.add
      .text(0, 0, '', {
        fontFamily: 'system-ui, sans-serif',
        fontSize: '14px',
        color: COULEUR_TEXTE,
        lineSpacing: 3,
        wordWrap: { width: LARGEUR - MARGE_INTERNE * 2 - 36 },
      })
      .setVisible(false);
    calqueInterface.add(this.texte);

    this.boutonFermer = new Bouton(scene, calqueInterface, 0, 0, 36, 36, '✕', () => this.cacher());
    this.boutonFermer.montrer(false);
  }

  get estOuverte(): boolean {
    return this.caseChoisie !== null;
  }

  /**
   * Ouvre la fiche sur une case. S'il n'y a rien à y voir (de l'herbe, de
   * l'eau), elle se ferme : toucher le vide referme la fiche.
   */
  montrer(x: number, y: number): void {
    if (!estDansLaCarte(this.ville.carte, x, y) || lireCase(this.ville.carte, x, y).batiment === null) {
      this.cacher();

      return;
    }

    this.caseChoisie = { x, y };
    this.contour.setPosition(x * TAILLE_CASE, y * TAILLE_CASE).setVisible(true);
    this.rafraichir();
  }

  /** Remet le texte à jour (un mois a passé, une construction a eu lieu…). */
  rafraichir(): void {
    if (this.caseChoisie === null) {
      return;
    }

    const { x, y } = this.caseChoisie;
    const case_ = lireCase(this.ville.carte, x, y);

    // Le bâtiment a pu disparaître (démolition, annulation).
    if (case_.batiment === null) {
      this.cacher();

      return;
    }

    const diagnostic = diagnosticDeLaMaison(this.ville, x, y);

    const description =
      diagnostic !== null
        ? this.decrireUneHabitation(diagnostic)
        : this.decrireUnBatiment(case_.batiment, case_);
    const alerte = case_.enFeu
      ? '\n🔥 EN FEU : posez des vigiles à portée avant le mois prochain !'
      : '';

    this.texte.setText(description + alerte);
    this.fond.setVisible(true);
    this.texte.setVisible(true);
    this.boutonFermer.montrer(true);
    this.dimensionner();
  }

  cacher(): void {
    this.caseChoisie = null;
    this.contour.setVisible(false);
    this.fond.setVisible(false);
    this.texte.setVisible(false);
    this.boutonFermer.montrer(false);
  }

  /** Place la fiche en haut à gauche, juste sous la barre du haut. */
  placer(haut: number): void {
    this.haut = haut;
    this.dimensionner();
  }

  detruire(): void {
    this.contour.destroy();
    this.fond.destroy();
    this.texte.destroy();
    this.boutonFermer.detruire();
  }

  private dimensionner(): void {
    const gauche = 4;
    const haut = this.haut + 4;
    const hauteur = Math.max(this.texte.height + MARGE_INTERNE * 2, 52);

    this.fond.setPosition(gauche, haut);
    this.fond.setSize(LARGEUR, hauteur);
    this.texte.setPosition(gauche + MARGE_INTERNE, haut + MARGE_INTERNE);
    this.boutonFermer.deplacer(gauche + LARGEUR - 40, haut + 4, 36, 36);
  }

  private decrireUneHabitation(d: DiagnosticDeLaMaison): string {
    const habitants = d.habitants <= 1 ? `${d.habitants} habitant` : `${d.habitants} habitants`;
    const lignes = [`${NOM_DU_NIVEAU[d.niveau]} · ${habitants}`];

    if (d.niveauSuivant === null) {
      lignes.push('Niveau maximum atteint.');
    } else {
      lignes.push(`Pour devenir ${NOM_DU_NIVEAU[d.niveauSuivant].toLowerCase()} :`);

      if (d.routeExigee) {
        lignes.push(`${d.toucheUneRoute ? '✓' : '✗'} Route à côté`);
      }

      for (const besoin of d.besoins) {
        const precision = besoin.arreteParLeGrenier ? ' (grenier vide)' : '';

        lignes.push(
          `${besoin.couvert ? '✓' : '✗'} ${capitaliser(NOM_DU_SERVICE[besoin.service])}${precision}`,
        );
      }

      lignes.push(
        d.pretePourMonter
          ? `Elle monte dans ${d.moisAvantMontee} mois.`
          : 'Il manque ce qui est marqué ✗.',
      );
    }

    if (d.vaRedescendre) {
      lignes.push('⚠ Un service du niveau actuel manque : elle va redescendre.');
    }

    return lignes.join('\n');
  }

  private decrireUnBatiment(batiment: keyof typeof BATIMENTS, case_: Case): string {
    const { nom, service, rayon } = BATIMENTS[batiment];
    const lignes = [nom];

    if (service !== null && rayon !== null) {
      lignes.push(`Service : ${NOM_DU_SERVICE[service]}`);
    }

    if (rayon !== null) {
      lignes.push(`Rayon : ${rayon} cases`);
    }

    // Les routes ne vieillissent pas : leur âge n'intéresse personne.
    if (BATIMENTS[batiment].entretien > 0) {
      lignes.push(
        `Âge : ${case_.age} mois` +
          (estVieux(case_) ? ` — vieux (plus de ${DUREE_DE_VIE_EN_MOIS}), il peut s'effondrer` : ''),
      );
    }

    if (case_.moisDInondation > 0) {
      lignes.push(`Inondée : ne produit rien pendant encore ${case_.moisDInondation} mois`);
    }

    if (batiment === BATIMENT_GRENIER) {
      lignes.push(`Blé de la ville : ${this.ville.ble} / ${capaciteDeStockage(this.ville)}`);
    }

    return lignes.join('\n');
  }
}

function capitaliser(texte: string): string {
  return texte.charAt(0).toUpperCase() + texte.slice(1);
}
