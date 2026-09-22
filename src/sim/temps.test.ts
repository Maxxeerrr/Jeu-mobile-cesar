import { describe, expect, it } from 'vitest';

import { TRESOR_DE_DEPART } from '../data/batiments';
import { CAPACITE_PAR_GRENIER, PRODUCTION_PAR_FERME } from '../data/economie';
import { carteDHerbe, enlever, poser } from './aide-de-test';
import { type Carte, lireCase } from './carte';
import { habitantsDe, niveauDeLaCase, populationTotale } from './maisons';
import {
  capaciteDeStockage,
  consommationDuMois,
  impotsDuMois,
  moisSuivant,
  passerDesMois,
  passerUnMois,
  recolteDuMois,
} from './temps';
import {
  construire,
  coutDe,
  creerVille,
  creerVilleSurCarte,
  defaireLaDerniereAction,
  demolir,
  peutDefaire,
  type Ville,
} from './ville';

const TAILLE = 24;

/** La parcelle de la petite ville de test, et les cases autour d'elle. */
const PARCELLE = { x: 5, y: 5 };

/**
 * Une petite ville complète : une parcelle desservie en eau et en nourriture,
 * une ferme et un grenier. Son meilleur niveau possible est « maison »
 * (il n'y a ni temple ni théâtre).
 */
function petiteVille(): Ville {
  const carte = carteDHerbe(TAILLE);

  poser(carte, 'parcelle', PARCELLE.x, PARCELLE.y);
  poser(carte, 'route', PARCELLE.x + 1, PARCELLE.y);
  poser(carte, 'puits', PARCELLE.x - 1, PARCELLE.y);
  poser(carte, 'marche', PARCELLE.x, PARCELLE.y - 1);
  poser(carte, 'ferme', 10, 10);
  poser(carte, 'grenier', 11, 10);

  return creerVilleSurCarte(carte);
}

function carteAvec(...batiments: readonly ('ferme' | 'grenier')[]): Carte {
  const carte = carteDHerbe(TAILLE);

  batiments.forEach((batiment, index) => {
    poser(carte, batiment, index, 0);
  });

  return carte;
}

describe('les calculs du mois', () => {
  it('compte 400 unités de place par grenier', () => {
    expect(capaciteDeStockage(carteAvec())).toBe(0);
    expect(capaciteDeStockage(carteAvec('grenier'))).toBe(CAPACITE_PAR_GRENIER);
    expect(capaciteDeStockage(carteAvec('grenier', 'grenier'))).toBe(CAPACITE_PAR_GRENIER * 2);
  });

  it('compte 20 unités de récolte par ferme', () => {
    expect(recolteDuMois(carteAvec())).toBe(0);
    expect(recolteDuMois(carteAvec('ferme', 'ferme'))).toBe(PRODUCTION_PAR_FERME * 2);
  });

  it('nourrit 10 habitants avec une unité, en arrondissant vers le haut', () => {
    expect(consommationDuMois(0)).toBe(0);
    expect(consommationDuMois(5)).toBe(1);
    expect(consommationDuMois(10)).toBe(1);
    expect(consommationDuMois(11)).toBe(2);
    expect(consommationDuMois(12)).toBe(2);
  });

  it('prend 1 denier d’impôt par habitant', () => {
    expect(impotsDuMois(0)).toBe(0);
    expect(impotsDuMois(12)).toBe(12);
  });
});

describe('le calendrier', () => {
  it('passe du mois 12 au mois 1 de l’année suivante', () => {
    expect(moisSuivant({ annee: 1, mois: 1 })).toEqual({ annee: 1, mois: 2 });
    expect(moisSuivant({ annee: 1, mois: 12 })).toEqual({ annee: 2, mois: 1 });
  });

  it('démarre une partie en an 1, mois 1, sans blé', () => {
    const ville = creerVille();

    expect(ville.date).toEqual({ annee: 1, mois: 1 });
    expect(ville.ble).toBe(0);
    expect(ville.tresor).toBe(TRESOR_DE_DEPART);
  });

  it('avance d’un mois à chaque tick', () => {
    const ville = creerVille();

    passerUnMois(ville);
    expect(ville.date).toEqual({ annee: 1, mois: 2 });

    passerDesMois(ville, 11);
    expect(ville.date).toEqual({ annee: 2, mois: 1 });

    passerDesMois(ville, 12);
    expect(ville.date).toEqual({ annee: 3, mois: 1 });
  });

  it('raconte le mois qui vient de s’écouler, pas le suivant', () => {
    const ville = creerVille();
    const rapport = passerUnMois(ville);

    expect(rapport.date).toEqual({ annee: 1, mois: 1 });
    expect(ville.date).toEqual({ annee: 1, mois: 2 });
  });

  it('rend un rapport par mois demandé', () => {
    expect(passerDesMois(creerVille(), 12)).toHaveLength(12);
  });
});

describe('le blé', () => {
  it('est perdu quand il n’y a pas de grenier', () => {
    const ville = creerVilleSurCarte(carteAvec('ferme'));
    const rapport = passerUnMois(ville);

    expect(rapport.recolte).toBe(PRODUCTION_PAR_FERME);
    expect(rapport.blePerdu).toBe(PRODUCTION_PAR_FERME);
    expect(rapport.nourritureDistribuee).toBe(false);
    expect(ville.ble).toBe(0);
  });

  it('s’arrête à la capacité des greniers, le reste est perdu', () => {
    const ville = creerVilleSurCarte(carteAvec('ferme', 'grenier'));
    ville.ble = CAPACITE_PAR_GRENIER - 5;

    const rapport = passerUnMois(ville);

    expect(ville.ble).toBe(CAPACITE_PAR_GRENIER);
    expect(rapport.blePerdu).toBe(PRODUCTION_PAR_FERME - 5);
  });

  it('disparaît quand on démolit le grenier qui le gardait', () => {
    const ville = creerVilleSurCarte(carteAvec('ferme', 'grenier'));
    ville.ble = 100;

    demolir(ville, 1, 0);

    expect(ville.ble).toBe(0);
  });

  it('ne garde que ce que les greniers restants peuvent contenir', () => {
    const ville = creerVilleSurCarte(carteAvec('grenier', 'grenier'));
    ville.ble = CAPACITE_PAR_GRENIER + 100;

    demolir(ville, 1, 0);

    expect(ville.ble).toBe(CAPACITE_PAR_GRENIER);
  });

  it('ne bouge pas quand on démolit autre chose qu’un grenier', () => {
    const ville = creerVilleSurCarte(carteAvec('ferme', 'grenier'));
    ville.ble = 100;

    demolir(ville, 0, 0);

    expect(ville.ble).toBe(100);
  });

  it('se remplit mois après mois quand personne ne mange', () => {
    const ville = creerVilleSurCarte(carteAvec('ferme', 'grenier'));

    passerDesMois(ville, 3);

    expect(ville.ble).toBe(PRODUCTION_PAR_FERME * 3);
  });
});

describe('les 12 premiers mois d’une petite ville', () => {
  it('suit pas à pas la montée de la parcelle', () => {
    const ville = petiteVille();
    const niveau = () => niveauDeLaCase(ville.carte, PARCELLE.x, PARCELLE.y);

    // Mois 1 : personne encore, la parcelle commence à patienter.
    expect(passerUnMois(ville).population).toBe(0);
    expect(niveau()).toBe('vide');

    // Mois 2 : ses 2 mois d'attente sont faits, elle devient une tente.
    expect(passerUnMois(ville).population).toBe(0);
    expect(niveau()).toBe('tente');

    // Mois 3 : 5 habitants, 5 deniers d'impôt, 1 unité de blé mangée.
    const mois3 = passerUnMois(ville);
    expect(mois3.population).toBe(habitantsDe('tente'));
    expect(mois3.impots).toBe(5);
    expect(mois3.consommation).toBe(1);

    // Mois 4 : toujours une tente, elle patiente pour devenir une maison.
    expect(passerUnMois(ville).population).toBe(habitantsDe('tente'));
    expect(niveau()).toBe('maison');

    // Mois 5 : 12 habitants, qui mangent maintenant 2 unités.
    const mois5 = passerUnMois(ville);
    expect(mois5.population).toBe(habitantsDe('maison'));
    expect(mois5.consommation).toBe(2);
    expect(mois5.impots).toBe(12);
  });

  it('arrive à 12 habitants, 222 unités de blé et 3 106 deniers', () => {
    const ville = petiteVille();

    passerDesMois(ville, 12);

    expect(ville.date).toEqual({ annee: 2, mois: 1 });
    expect(populationTotale(ville.carte)).toBe(habitantsDe('maison'));
    // 12 récoltes de 20 unités, moins 18 unités mangées en 12 mois.
    expect(ville.ble).toBe(222);
    // 3 000 deniers de départ + 106 deniers d'impôts.
    expect(ville.tresor).toBe(TRESOR_DE_DEPART + 106);
  });

  it('ne perd jamais de blé : le grenier n’est pas plein', () => {
    const ville = petiteVille();

    for (const rapport of passerDesMois(ville, 12)) {
      expect(rapport.blePerdu).toBe(0);
      expect(rapport.bleManquant).toBe(0);
      expect(rapport.nourritureDistribuee).toBe(true);
    }
  });
});

describe('la famine', () => {
  it('fait redescendre la maison quand le grenier est vide', () => {
    const ville = petiteVille();

    passerDesMois(ville, 4);
    expect(niveauDeLaCase(ville.carte, PARCELLE.x, PARCELLE.y)).toBe('maison');

    // Plus de ferme, plus de réserve : le marché n'a plus rien à distribuer.
    enlever(ville.carte, 10, 10);
    ville.ble = 0;

    const rapport = passerUnMois(ville);

    expect(rapport.nourritureDistribuee).toBe(false);
    expect(rapport.bleManquant).toBe(2);
    expect(niveauDeLaCase(ville.carte, PARCELLE.x, PARCELLE.y)).toBe('tente');
    expect(populationTotale(ville.carte)).toBe(habitantsDe('tente'));
  });

  it('laisse la ville remonter quand la ferme revient', () => {
    const ville = petiteVille();

    passerDesMois(ville, 4);
    enlever(ville.carte, 10, 10);
    ville.ble = 0;
    passerUnMois(ville);
    expect(niveauDeLaCase(ville.carte, PARCELLE.x, PARCELLE.y)).toBe('tente');

    poser(ville.carte, 'ferme', 10, 10);
    passerDesMois(ville, 2);

    expect(niveauDeLaCase(ville.carte, PARCELLE.x, PARCELLE.y)).toBe('maison');
  });
});

describe('l’historique', () => {
  it('survit au changement de mois : on peut encore défaire', () => {
    const ville = petiteVille();

    construire(ville, 'route', 20, 20);
    passerUnMois(ville);

    expect(peutDefaire(ville)).toBe(true);
  });

  it('ne rembobine que le bâtiment, pas les impôts du mois', () => {
    const ville = petiteVille();

    passerDesMois(ville, 4);
    construire(ville, 'route', 20, 20);
    passerUnMois(ville);

    const tresorAvantDeDefaire = ville.tresor;

    expect(defaireLaDerniereAction(ville).ok).toBe(true);

    // On récupère les 5 deniers de la route, et rien d'autre ne bouge.
    expect(ville.tresor).toBe(tresorAvantDeDefaire + coutDe('route'));
    expect(lireCase(ville.carte, 20, 20).batiment).toBeNull();
  });

  it('remet le blé détruit avec un grenier, même un mois plus tard', () => {
    const ville = creerVilleSurCarte(carteAvec('ferme', 'grenier'));

    passerDesMois(ville, 3);
    const bleAvant = ville.ble;

    demolir(ville, 1, 0);
    expect(ville.ble).toBe(0);

    expect(defaireLaDerniereAction(ville).ok).toBe(true);
    expect(ville.ble).toBe(bleAvant);
  });
});
