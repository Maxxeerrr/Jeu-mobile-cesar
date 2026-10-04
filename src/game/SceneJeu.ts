import Phaser from 'phaser';

import { BATIMENTS } from '../data/batiments';
import { NOM_DU_TAUX, TAUX_D_IMPOT } from '../data/economie';
import { DUREE_DUN_MOIS_MS, type Vitesse, VITESSES } from '../data/temps';
import { estDansLaCarte } from '../sim/carte';
import {
  changerLeTauxDImpot,
  entretienDuMois,
  moisAvantLeTribut,
  tributEnApproche,
  tributPrevu,
} from '../sim/depenses';
import { population } from '../sim/maisons';
import { refusDeLImpot } from '../sim/mecontentement';
import { hasardDuJeu } from '../sim/hasard';
import { estVaincueParLaDette, passerUnMois, type RapportDuMois } from '../sim/temps';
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
import { HAUTEUR_BARRE_HAUT, TAILLE_CASE } from './affichage';
import { ApercuDeConstruction } from './ApercuDeConstruction';
import { BarreDeConstruction } from './BarreDeConstruction';
import { BarreDuHaut } from './BarreDuHaut';
import { CommandesDeCamera } from './CommandesDeCamera';
import { DessinDeLaCarte } from './DessinDeLaCarte';
import { FicheDInformation } from './FicheDInformation';

/**
 * La scène principale : elle affiche la carte, fait tourner le temps,
 * laisse construire au doigt et explique ce qu'on touche.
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
  private barreHaut!: BarreDuHaut;
  private fiche!: FicheDInformation;
  private horloge?: Phaser.Time.TimerEvent;
  private vitesse: Vitesse = 'x1';
  /** Ce qui s'est passé le mois dernier, pour l'expliquer au joueur. */
  private dernierRapport: RapportDuMois | null = null;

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

    this.fiche = new FicheDInformation(this, this.monde, this.interface, this.ville);

    this.barreHaut = new BarreDuHaut(this, this.interface, {
      auChangementDeVitesse: (vitesse) => this.changerLaVitesse(vitesse),
      auDefaire: () => this.defaire(),
      auChangementDImpot: () => this.changerLImpot(),
    });

    this.barre = new BarreDeConstruction(this, this.interface, {
      auChangementDOutil: () => {
        this.abandonnerLApercu();
        this.fiche.cacher();
        // Ouvrir une catégorie ajoute une rangée de boutons : la carte doit
        // se replier pour ne pas passer dessous.
        this.ranger();
      },
      aLaValidation: () => this.valider(),
      aLAnnulation: () => this.abandonnerLApercu(),
    });

    // Deux caméras : l'une montre la carte et peut être déplacée ou zoomée,
    // l'autre garde les textes et les boutons à taille fixe.
    this.cameraInterface = this.cameras.add(0, 0, this.scale.width, this.scale.height);
    this.cameraInterface.ignore(this.monde);
    this.cameras.main.ignore(this.interface);

    this.commandes = new CommandesDeCamera(this, this.dessin.largeur, this.dessin.hauteur);

    this.ranger();
    this.commandes.cadrerAuDepart();
    this.barreHaut.marquerLaVitesse(this.vitesse);
    this.rafraichirLInterface();

    this.input.on(Phaser.Input.Events.POINTER_UP, this.auRelachement, this);

    this.horloge = this.time.addEvent({
      delay: DUREE_DUN_MOIS_MS,
      loop: true,
      callback: this.auTopDHorloge,
      callbackScope: this,
    });

    this.scale.on(Phaser.Scale.Events.RESIZE, this.auRedimensionnement, this);

    this.events.once(Phaser.Scenes.Events.SHUTDOWN, () => {
      this.scale.off(Phaser.Scale.Events.RESIZE, this.auRedimensionnement, this);
      this.input.off(Phaser.Input.Events.POINTER_UP, this.auRelachement, this);
      this.horloge?.remove();
      this.dessin.detruire();
      this.barre.detruire();
      this.barreHaut.detruire();
      this.fiche.detruire();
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

    // Le doigt était sur une barre, entre deux boutons : pas sur la carte.
    const camera = this.cameras.main;

    if (pointeur.y < camera.y || pointeur.y > camera.y + camera.height) {
      return;
    }

    const monde = camera.getWorldPoint(pointeur.x, pointeur.y);
    const x = Math.floor(monde.x / TAILLE_CASE);
    const y = Math.floor(monde.y / TAILLE_CASE);

    // Sans outil en main, toucher la carte ouvre la fiche d'info.
    if (this.barre.outil === null) {
      this.abandonnerLApercu();
      this.fiche.montrer(x, y);

      return;
    }

    if (!estDansLaCarte(this.ville.carte, x, y)) {
      return;
    }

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

  private changerLaVitesse(vitesse: Vitesse): void {
    this.vitesse = vitesse;
    this.barreHaut.marquerLaVitesse(vitesse);

    if (this.horloge !== undefined) {
      this.horloge.paused = vitesse === 'pause';
    }
  }

  /** Le bouton d'impôt fait tourner les taux : bas, normal, haut, bas… */
  private changerLImpot(): void {
    const rang = TAUX_D_IMPOT.indexOf(this.ville.tauxDImpot);

    changerLeTauxDImpot(this.ville, TAUX_D_IMPOT[(rang + 1) % TAUX_D_IMPOT.length]!);
    this.rafraichirLInterface();
  }

  /** Un tour d'horloge : à ×2, deux mois passent d'un coup. */
  private auTopDHorloge(): void {
    for (let i = 0; i < VITESSES[this.vitesse]; i += 1) {
      this.passerUnMois();
    }
  }

  /** Un mois passe : la simulation avance, l'écran suit. */
  private passerUnMois(): void {
    // La partie est perdue : le temps s'arrête (l'écran de défaite viendra en S12).
    if (estVaincueParLaDette(this.ville)) {
      this.changerLaVitesse('pause');

      return;
    }

    this.dernierRapport = passerUnMois(this.ville, hasardDuJeu);

    const { imprevus } = this.dernierRapport;

    this.dessin.montrerLesCases([
      ...imprevus.batimentsBrules,
      ...imprevus.feuxEteints,
      ...imprevus.fermesInondees,
      ...imprevus.epidemie,
      ...imprevus.effondrements,
    ]);

    if (this.dernierRapport.defaite) {
      this.changerLaVitesse('pause');
    }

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

    this.barreHaut.placer();
    this.fiche.placer(HAUTEUR_BARRE_HAUT);
    this.barre.placer();

    const hauteurBarre = this.barre.hauteurOccupee;

    // La carte occupe l'espace entre les deux barres.
    this.cameras.main.setPosition(0, HAUTEUR_BARRE_HAUT);
    this.cameras.main.setSize(width, height - HAUTEUR_BARRE_HAUT - hauteurBarre);
    this.cameraInterface.setSize(width, height);
    this.commandes?.recalculerLesLimites();
    this.apercu.placerLeTexte(width / 2, hauteurBarre + 48);
  }

  /**
   * La deuxième ligne de la barre du haut : mécontentement, dépenses, tribut,
   * dette, et ce qui a frappé la ville le mois dernier.
   */
  private ecrireLesFinances(): void {
    const ville = this.ville;
    const rapport = this.dernierRapport;
    const morceaux: string[] = [];
    const revolte = refusDeLImpot(ville);
    const tributProche = tributEnApproche(ville.date);

    morceaux.push(
      `Mécontentement ${ville.mecontentement}/100` + (revolte ? ' — RÉVOLTE : impôt refusé' : ''),
    );

    let depenses = `Entretien ${entretienDuMois(ville)}/mois`;

    if (rapport !== null && rapport.tribut > 0) {
      depenses += ` · Tribut payé : ${rapport.tribut}` + (rapport.tributImpaye ? ' (impayé !)' : '');
    }

    morceaux.push(depenses);

    const mois = moisAvantLeTribut(ville.date);

    morceaux.push(
      tributProche
        ? `⚠ Tribut à Rome ${mois === 0 ? 'ce mois-ci' : `dans ${mois} mois`} : ${tributPrevu(ville)}`
        : `Tribut dans ${mois} mois`,
    );

    if (ville.moisDeDette > 0) {
      morceaux.push(`Dette depuis ${ville.moisDeDette} mois`);
    }

    if (rapport !== null) {
      if (rapport.famine) {
        morceaux.push(
          `Famine (${ville.moisDeFamine} mois)` +
            (rapport.habitationsAbandonnees > 0
              ? ` : ${rapport.habitationsAbandonnees} habitation(s) abandonnée(s)`
              : ''),
        );
      }

      morceaux.push(...this.decrireLesImprevus(rapport));

      if (rapport.emeute.length > 0) {
        morceaux.push(
          `ÉMEUTE : ${rapport.emeute.map(({ batiment }) => BATIMENTS[batiment].nom).join(', ')} détruit(s)`,
        );
      }
    }

    if (estVaincueParLaDette(ville)) {
      morceaux.unshift('DÉFAITE : trésor négatif trop longtemps');
    }

    this.barreHaut.ecrireLesFinances(
      morceaux.join('  ·  '),
      revolte ||
        tributProche ||
        ville.moisDeDette > 0 ||
        (rapport !== null &&
          (rapport.famine || rapport.emeute.length > 0 || this.decrireLesImprevus(rapport).length > 0)),
    );
  }

  /** Les imprévus du mois, en quelques mots chacun. */
  private decrireLesImprevus(rapport: RapportDuMois): string[] {
    const imprevus = rapport.imprevus;
    const enFeu = this.ville.carte.cases.filter((c) => c.enFeu).length;
    const messages: string[] = [];
    const noms = (perdus: ReadonlyArray<{ batiment: keyof typeof BATIMENTS }>): string =>
      perdus.map(({ batiment }) => BATIMENTS[batiment].nom).join(', ');

    if (enFeu > 0) {
      messages.push(`🔥 ${enFeu} bâtiment(s) en feu : vigiles !`);
    }

    if (imprevus.batimentsBrules.length > 0) {
      messages.push(`Incendie : ${noms(imprevus.batimentsBrules)} détruit(s)`);
    }

    if (imprevus.feuxEteints.length > 0) {
      messages.push(`${imprevus.feuxEteints.length} feu(x) éteint(s) par les vigiles`);
    }

    if (imprevus.crue) {
      messages.push(`CRUE : ${imprevus.fermesInondees.length} ferme(s) inondée(s)`);
    }

    if (this.ville.mauvaiseRecolte) {
      messages.push(imprevus.mauvaiseRecolteAnnoncee ? 'MAUVAISE RÉCOLTE cette année !' : 'Mauvaise récolte');
    }

    if (imprevus.epidemie.length > 0) {
      messages.push(`ÉPIDÉMIE : ${imprevus.epidemie.length} habitation(s) abandonnée(s)`);
    }

    if (imprevus.effondrements.length > 0) {
      messages.push(`Effondrement : ${noms(imprevus.effondrements)}`);
    }

    return messages;
  }

  private rafraichirLInterface(): void {
    const { an, mois } = this.ville.date;

    this.barreHaut.ecrire(
      `An ${an}, mois ${mois}  ·  ${this.ville.tresor} deniers  ·  ` +
        `${population(this.ville)} hab.  ·  ${this.ville.ble} blé`,
    );
    this.barreHaut.ecrireLImpot(`Impôt : ${NOM_DU_TAUX[this.ville.tauxDImpot]}`);
    this.ecrireLesFinances();
    this.barreHaut.rendreLeDefaireDisponible(peutAnnuler(this.ville));
    this.fiche.rafraichir();
  }
}
