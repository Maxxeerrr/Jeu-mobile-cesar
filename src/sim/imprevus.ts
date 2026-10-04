import {
  BATIMENT_FERME,
  BATIMENT_ROUTE,
  BATIMENT_VIGILES,
  BATIMENTS,
  type IdentifiantBatiment,
} from '../data/batiments';
import {
  CHANCE_D_EFFONDREMENT_JEUNE_EN_DETTE,
  CHANCE_D_EFFONDREMENT_VIEUX,
  CHANCE_D_EPIDEMIE,
  CHANCE_DE_CRUE,
  CHANCE_DE_FEU,
  CHANCE_DE_MAUVAISE_RECOLTE,
  CHANCE_DE_PROPAGATION,
  DISTANCE_DE_LA_RIVIERE_QUI_PROTEGE,
  DISTANCE_DU_QUARTIER,
  DIVISEUR_DE_FEU_PRES_DE_L_EAU,
  DIVISEUR_DE_MAUVAISE_RECOLTE,
  DUREE_DE_VIE_EN_MOIS,
  MOIS_D_INONDATION,
  MOIS_DE_LA_CRUE,
  MOIS_DE_LA_MAUVAISE_RECOLTE,
  MULTIPLICATEUR_D_EFFONDREMENT_EN_DETTE,
  PRODUCTION_DUNE_FERME_AU_BORD_DE_L_EAU,
  VOISINES_POUR_UN_QUARTIER_DENSE,
} from '../data/imprevus';
import { TERRAIN_EAU } from '../data/carte';
import { PRODUCTION_DUNE_FERME } from '../data/economie';
import { NIVEAU_LE_PLUS_BAS } from '../data/maisons';
import { type Case, estDansLaCarte, lireCase } from './carte';
import { arrive, type Hasard } from './hasard';
import { maisonsDeLaVille, type MaisonPlacee } from './maisons';
import { distanceEnCases, estDansLeRayon, servicesQuiCouvrent } from './rayons';
import { raser, type Ville } from './ville';

/**
 * Les imprévus (REGLES.md, section 11) : incendies, crue, mauvaise récolte,
 * épidémie, effondrement. Ils arrivent **au début du mois**, avant la récolte.
 */

/** Une case de la carte. */
export interface Position {
  readonly x: number;
  readonly y: number;
}

/** Un bâtiment détruit par un imprévu, et où il se trouvait. */
export interface BatimentPerdu extends Position {
  readonly batiment: IdentifiantBatiment;
}

/** Ce que les imprévus ont fait ce mois-ci, pour l'expliquer au joueur. */
export interface ImprevusDuMois {
  /** Feux éteints par un poste de vigiles. */
  readonly feuxEteints: readonly Position[];
  /** Bâtiments détruits par le feu. */
  readonly batimentsBrules: readonly BatimentPerdu[];
  /** Bâtiments qui viennent de prendre feu (propagation comprise). */
  readonly nouveauxFeux: readonly Position[];
  /** Fermes inondées par une crue ce mois-ci (vide s'il n'y a pas de crue). */
  readonly crue: boolean;
  readonly fermesInondees: readonly Position[];
  /** Une mauvaise récolte vient d'être annoncée pour l'année. */
  readonly mauvaiseRecolteAnnoncee: boolean;
  /** Habitations abandonnées à cause d'une épidémie. */
  readonly epidemie: readonly Position[];
  readonly effondrements: readonly BatimentPerdu[];
}

const QUATRE_COTES: ReadonlyArray<readonly [number, number]> = [
  [0, -1],
  [0, 1],
  [-1, 0],
  [1, 0],
];

/** Toutes les cases de la carte, dans l'ordre de lecture (haut-gauche d'abord). */
function toutesLesCases(ville: Ville): Array<Position & { readonly case_: Case }> {
  const { largeur, cases } = ville.carte;

  return cases.map((case_, index) => ({ x: index % largeur, y: Math.floor(index / largeur), case_ }));
}

/* ─── 11.1 Incendies ─── */

/** Peut-il brûler ? Tout bâtiment, sauf les routes et les parcelles vides. */
export function peutBruler(case_: Case): boolean {
  if (case_.batiment === null || case_.batiment === BATIMENT_ROUTE) {
    return false;
  }

  return case_.maison === null || case_.maison.niveau !== NIVEAU_LE_PLUS_BAS;
}

/** La case est-elle à quelques cases d'une case d'eau (la rivière) ? */
export function presDeLaRiviere(ville: Ville, x: number, y: number): boolean {
  const d = DISTANCE_DE_LA_RIVIERE_QUI_PROTEGE;

  for (let vy = y - d; vy <= y + d; vy += 1) {
    for (let vx = x - d; vx <= x + d; vx += 1) {
      if (estDansLaCarte(ville.carte, vx, vy) && lireCase(ville.carte, vx, vy).terrain === TERRAIN_EAU) {
        return true;
      }
    }
  }

  return false;
}

/** Protégé par l'eau : dans le rayon d'un point d'eau, ou près de la rivière. */
export function protegeParLEau(ville: Ville, x: number, y: number): boolean {
  return presDeLaRiviere(ville, x, y) || servicesQuiCouvrent(ville, x, y).eau;
}

/** La chance que ce bâtiment prenne feu ce mois-ci. */
export function chanceDeFeu(ville: Ville, x: number, y: number): number {
  return protegeParLEau(ville, x, y) ? CHANCE_DE_FEU / DIVISEUR_DE_FEU_PRES_DE_L_EAU : CHANCE_DE_FEU;
}

/** Un poste de vigiles couvre-t-il la case de son rayon ? */
export function protegeParLesVigiles(ville: Ville, x: number, y: number): boolean {
  const rayon = BATIMENTS[BATIMENT_VIGILES].rayon ?? 0;

  return toutesLesCases(ville).some(
    (p) => p.case_.batiment === BATIMENT_VIGILES && estDansLeRayon(p.x, p.y, x, y, rayon),
  );
}

/**
 * Les feux du mois dernier : éteints si des vigiles sont à portée, sinon le
 * bâtiment brûle, et le feu peut gagner ses 4 voisins.
 */
function reglerLesFeux(
  ville: Ville,
  hasard: Hasard,
  nouveauxFeux: Position[],
): { feuxEteints: Position[]; batimentsBrules: BatimentPerdu[] } {
  const feuxEteints: Position[] = [];
  const batimentsBrules: BatimentPerdu[] = [];
  const enFeu = toutesLesCases(ville).filter((p) => p.case_.enFeu);

  for (const { x, y, case_ } of enFeu) {
    if (protegeParLesVigiles(ville, x, y)) {
      case_.enFeu = false;
      feuxEteints.push({ x, y });
      continue;
    }

    batimentsBrules.push({ x, y, batiment: case_.batiment! });
    raser(ville, x, y);

    for (const [dx, dy] of QUATRE_COTES) {
      const vx = x + dx;
      const vy = y + dy;

      if (!estDansLaCarte(ville.carte, vx, vy)) {
        continue;
      }

      const voisine = lireCase(ville.carte, vx, vy);

      if (peutBruler(voisine) && !voisine.enFeu && arrive(hasard, CHANCE_DE_PROPAGATION)) {
        voisine.enFeu = true;
        nouveauxFeux.push({ x: vx, y: vy });
      }
    }
  }

  return { feuxEteints, batimentsBrules };
}

/** Les nouveaux départs de feu du mois. */
function allumerDeNouveauxFeux(ville: Ville, hasard: Hasard, nouveauxFeux: Position[]): void {
  for (const { x, y, case_ } of toutesLesCases(ville)) {
    if (peutBruler(case_) && !case_.enFeu && arrive(hasard, chanceDeFeu(ville, x, y))) {
      case_.enFeu = true;
      nouveauxFeux.push({ x, y });
    }
  }
}

/* ─── 11.2 Crue et production des fermes ─── */

/** La ferme touche-t-elle l'eau par l'un de ses 4 côtés ? */
export function auBordDeLEau(ville: Ville, x: number, y: number): boolean {
  return QUATRE_COTES.some(([dx, dy]) => {
    const vx = x + dx;
    const vy = y + dy;

    return estDansLaCarte(ville.carte, vx, vy) && lireCase(ville.carte, vx, vy).terrain === TERRAIN_EAU;
  });
}

/** Ce que produit la ferme en (x, y) ce mois-ci. */
export function productionDeLaFerme(ville: Ville, x: number, y: number): number {
  const ferme = lireCase(ville.carte, x, y);

  if (ferme.moisDInondation > 0) {
    return 0;
  }

  const production = auBordDeLEau(ville, x, y)
    ? PRODUCTION_DUNE_FERME_AU_BORD_DE_L_EAU
    : PRODUCTION_DUNE_FERME;

  return ville.mauvaiseRecolte ? Math.floor(production / DIVISEUR_DE_MAUVAISE_RECOLTE) : production;
}

/** Ce que toutes les fermes de la ville produisent ce mois-ci. */
export function productionDesFermes(ville: Ville): number {
  return toutesLesCases(ville)
    .filter((p) => p.case_.batiment === BATIMENT_FERME)
    .reduce((total, { x, y }) => total + productionDeLaFerme(ville, x, y), 0);
}

function peutEtreLaCrue(ville: Ville, hasard: Hasard): Position[] | null {
  if (ville.date.mois !== MOIS_DE_LA_CRUE || !arrive(hasard, CHANCE_DE_CRUE)) {
    return null;
  }

  const inondees = toutesLesCases(ville).filter(
    (p) => p.case_.batiment === BATIMENT_FERME && auBordDeLEau(ville, p.x, p.y),
  );

  for (const { case_ } of inondees) {
    case_.moisDInondation = MOIS_D_INONDATION;
  }

  return inondees.map(({ x, y }) => ({ x, y }));
}

/* ─── 11.3 Mauvaise récolte ─── */

/** Au début de chaque année, on tire au sort la récolte de l'année. */
function tirerLaRecolteDeLAnnee(ville: Ville, hasard: Hasard): boolean {
  if (ville.date.mois !== MOIS_DE_LA_MAUVAISE_RECOLTE) {
    return false;
  }

  ville.mauvaiseRecolte = arrive(hasard, CHANCE_DE_MAUVAISE_RECOLTE);

  return ville.mauvaiseRecolte;
}

/* ─── 11.4 Épidémie ─── */

function occupees(ville: Ville): MaisonPlacee[] {
  return maisonsDeLaVille(ville).filter(({ etat }) => etat.niveau !== NIVEAU_LE_PLUS_BAS);
}

function sansHygiene(ville: Ville, { x, y }: Position): boolean {
  return !servicesQuiCouvrent(ville, x, y).hygiene;
}

/** Les autres habitations occupées à 2 cases ou moins. */
function voisinesOccupees(ville: Ville, centre: Position): MaisonPlacee[] {
  return occupees(ville).filter(
    (m) =>
      (m.x !== centre.x || m.y !== centre.y) &&
      distanceEnCases(m.x, m.y, centre.x, centre.y) <= DISTANCE_DU_QUARTIER,
  );
}

/** L'habitation est-elle dans un quartier dense ? */
export function estDansUnQuartierDense(ville: Ville, x: number, y: number): boolean {
  return voisinesOccupees(ville, { x, y }).length >= VOISINES_POUR_UN_QUARTIER_DENSE;
}

function propagerLesEpidemies(ville: Ville, hasard: Hasard): Position[] {
  const abandonnees: Position[] = [];

  for (const maison of occupees(ville)) {
    // Déjà vidée par une épidémie plus haut sur la carte, ce mois-ci.
    if (maison.etat.niveau === NIVEAU_LE_PLUS_BAS) {
      continue;
    }

    if (
      !sansHygiene(ville, maison) ||
      !estDansUnQuartierDense(ville, maison.x, maison.y) ||
      !arrive(hasard, CHANCE_D_EPIDEMIE)
    ) {
      continue;
    }

    const touchees = [maison, ...voisinesOccupees(ville, maison)].filter((m) => sansHygiene(ville, m));

    for (const { x, y, etat } of touchees) {
      etat.niveau = NIVEAU_LE_PLUS_BAS;
      etat.moisDePatience = 0;
      abandonnees.push({ x, y });
    }
  }

  return abandonnees;
}

/* ─── 11.5 Effondrement ─── */

/** Routes et habitations ne s'effondrent pas. */
function peutSEffondrer(case_: Case): boolean {
  return case_.batiment !== null && case_.batiment !== BATIMENT_ROUTE && case_.maison === null;
}

/** Le bâtiment a-t-il dépassé sa durée de vie ? */
export function estVieux(case_: Case): boolean {
  return case_.age > DUREE_DE_VIE_EN_MOIS;
}

/** La chance que ce bâtiment s'effondre ce mois-ci. */
export function chanceDEffondrement(ville: Ville, case_: Case): number {
  if (!peutSEffondrer(case_)) {
    return 0;
  }

  const enDette = ville.tresor < 0;

  if (estVieux(case_)) {
    return enDette
      ? CHANCE_D_EFFONDREMENT_VIEUX * MULTIPLICATEUR_D_EFFONDREMENT_EN_DETTE
      : CHANCE_D_EFFONDREMENT_VIEUX;
  }

  return enDette ? CHANCE_D_EFFONDREMENT_JEUNE_EN_DETTE : 0;
}

function effondrerLesBatiments(ville: Ville, hasard: Hasard): BatimentPerdu[] {
  const effondres: BatimentPerdu[] = [];

  for (const { x, y, case_ } of toutesLesCases(ville)) {
    if (arrive(hasard, chanceDEffondrement(ville, case_))) {
      effondres.push({ x, y, batiment: case_.batiment! });
      raser(ville, x, y);
    }
  }

  return effondres;
}

/* ─── Le tout, au début du mois ─── */

/**
 * Fait arriver les imprévus du début de mois, dans l'ordre de REGLES.md
 * (section 11.6) : les feux en cours, les nouveaux feux, la crue, la
 * mauvaise récolte, l'épidémie, puis l'effondrement.
 */
export function subirLesImprevus(ville: Ville, hasard: Hasard): ImprevusDuMois {
  const nouveauxFeux: Position[] = [];
  const { feuxEteints, batimentsBrules } = reglerLesFeux(ville, hasard, nouveauxFeux);

  allumerDeNouveauxFeux(ville, hasard, nouveauxFeux);

  const fermesInondees = peutEtreLaCrue(ville, hasard);
  const mauvaiseRecolteAnnoncee = tirerLaRecolteDeLAnnee(ville, hasard);
  const epidemie = propagerLesEpidemies(ville, hasard);
  const effondrements = effondrerLesBatiments(ville, hasard);

  return {
    feuxEteints,
    batimentsBrules,
    nouveauxFeux,
    crue: fermesInondees !== null,
    fermesInondees: fermesInondees ?? [],
    mauvaiseRecolteAnnoncee,
    epidemie,
    effondrements,
  };
}

/** À la fin du mois : les bâtiments vieillissent, les inondations reculent. */
export function vieillirLaVille(ville: Ville): void {
  for (const case_ of ville.carte.cases) {
    if (case_.batiment !== null) {
      case_.age += 1;
    }

    if (case_.moisDInondation > 0) {
      case_.moisDInondation -= 1;
    }
  }
}
