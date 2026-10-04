/**
 * Les imprévus, recopiés de REGLES.md (section 11).
 * Les chances sont des probabilités entre 0 et 1, **par mois** sauf mention.
 */

/* ─── 11.1 Incendies ─── */

/** Chance qu'un bâtiment prenne feu, chaque mois. */
export const CHANCE_DE_FEU = 0.01;

/** Près de l'eau, le risque de feu est divisé par ce nombre. */
export const DIVISEUR_DE_FEU_PRES_DE_L_EAU = 2;

/** Un bâtiment à cette distance (ou moins) d'une case d'eau est protégé. */
export const DISTANCE_DE_LA_RIVIERE_QUI_PROTEGE = 2;

/** Chance que chacun des 4 voisins d'un bâtiment brûlé prenne feu à son tour. */
export const CHANCE_DE_PROPAGATION = 0.25;

/* ─── 11.2 Crue ─── */

/** Production d'une ferme qui touche l'eau par l'un de ses 4 côtés. */
export const PRODUCTION_DUNE_FERME_AU_BORD_DE_L_EAU = 20;

/** La crue ne peut arriver qu'à ce mois-là de chaque année. */
export const MOIS_DE_LA_CRUE = 4;

/** Chance de crue, une fois par an. */
export const CHANCE_DE_CRUE = 0.2;

/** Une ferme inondée ne produit rien pendant ce nombre de mois. */
export const MOIS_D_INONDATION = 3;

/* ─── 11.3 Mauvaise récolte ─── */

/** Le tirage a lieu à ce mois-là de chaque année. */
export const MOIS_DE_LA_MAUVAISE_RECOLTE = 1;

/** Chance de mauvaise récolte, une fois par an. */
export const CHANCE_DE_MAUVAISE_RECOLTE = 0.15;

/** Pendant une mauvaise récolte, la production est divisée par ce nombre (arrondi vers le bas). */
export const DIVISEUR_DE_MAUVAISE_RECOLTE = 2;

/* ─── 11.4 Épidémie ─── */

/** Un quartier est dense à partir de ce nombre d'autres habitations occupées autour. */
export const VOISINES_POUR_UN_QUARTIER_DENSE = 8;

/** Distance (en carré) à laquelle on compte les voisines, et que l'épidémie atteint. */
export const DISTANCE_DU_QUARTIER = 2;

/** Chance qu'une habitation dense et sans hygiène déclenche une épidémie. */
export const CHANCE_D_EPIDEMIE = 0.02;

/* ─── 11.5 Effondrement ─── */

/** Au-delà de cet âge, en mois, un bâtiment est vieux. */
export const DUREE_DE_VIE_EN_MOIS = 60;

/** Chance qu'un vieux bâtiment s'effondre. */
export const CHANCE_D_EFFONDREMENT_VIEUX = 0.02;

/** Avec un trésor négatif, le risque des vieux bâtiments est multiplié par ce nombre. */
export const MULTIPLICATEUR_D_EFFONDREMENT_EN_DETTE = 2;

/** Avec un trésor négatif, même un bâtiment jeune risque de s'effondrer. */
export const CHANCE_D_EFFONDREMENT_JEUNE_EN_DETTE = 0.02;
