/**
 * Réglages du doigt (session 9).
 *
 * Un toucher bref choisit une case ; dès qu'on bouge un peu, c'est la
 * caméra qui prend la main. Ces deux valeurs font la différence entre
 * « j'ai touché » et « j'ai glissé ».
 */

/** Au-delà de cet écart, en pixels, ce n'est plus un toucher mais un glissé. */
export const GLISSE_MAXIMUM_POUR_UN_TOUCHER = 12;

/** Au-delà de cette durée, en millisecondes, ce n'est plus un toucher bref. */
export const DUREE_MAXIMUM_DUN_TOUCHER = 500;
