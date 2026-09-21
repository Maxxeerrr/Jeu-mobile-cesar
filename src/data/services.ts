/**
 * Les services qu'une habitation peut recevoir, recopiés de REGLES.md
 * (section 8).
 *
 * Un service ne connaît pas les bâtiments qui le fournissent : c'est chaque
 * bâtiment qui déclare le sien, dans `batiments.ts`. Plusieurs bâtiments
 * peuvent donc fournir le même service avec des rayons différents.
 */

export const SERVICES = [
  'eau',
  'nourriture',
  'religion',
  'divertissement',
  'hygiene',
  'education',
] as const;

export type Service = (typeof SERVICES)[number];

/** Le nom à montrer au joueur. */
export const NOM_DU_SERVICE: Record<Service, string> = {
  eau: 'eau',
  nourriture: 'nourriture',
  religion: 'religion',
  divertissement: 'divertissement',
  hygiene: 'hygiène',
  education: 'éducation',
};

/**
 * Le service que le grenier alimente : un marché ne nourrit personne si le
 * grenier de la ville est vide (REGLES.md, section 3).
 */
export const SERVICE_NOURRITURE: Service = 'nourriture';
