/**
 * Les services qu'une maison peut recevoir, recopiés de REGLES.md
 * (sections 3 et 4).
 */

import { BATIMENTS, type IdentifiantBatiment } from './batiments';

export const SERVICES = ['eau', 'nourriture', 'religion', 'divertissement'] as const;

export type Service = (typeof SERVICES)[number];

/** Quel bâtiment fournit quel service. */
export const BATIMENT_QUI_FOURNIT: Record<Service, IdentifiantBatiment> = {
  eau: 'puits',
  nourriture: 'marche',
  religion: 'temple',
  divertissement: 'theatre',
};

/**
 * Le service que le grenier alimente : un marché ne nourrit personne si le
 * grenier de la ville est vide (REGLES.md, section 3).
 */
export const SERVICE_NOURRITURE: Service = 'nourriture';

/**
 * Le rayon d'action de chaque service, en cases.
 * Il vient du bâtiment qui le fournit : on ne réécrit pas le chiffre ici.
 */
export const RAYON_DU_SERVICE: Record<Service, number> = {
  eau: rayonObligatoire('eau'),
  nourriture: rayonObligatoire('nourriture'),
  religion: rayonObligatoire('religion'),
  divertissement: rayonObligatoire('divertissement'),
};

function rayonObligatoire(service: Service): number {
  const batiment = BATIMENT_QUI_FOURNIT[service];
  const rayon = BATIMENTS[batiment].rayon;

  if (rayon === null) {
    throw new Error(`Le bâtiment « ${batiment} » doit avoir un rayon pour fournir « ${service} ».`);
  }

  return rayon;
}
