/**
 * Valeurs de la caméra (session 8).
 * Ce sont des valeurs d'affichage, pas des règles du jeu.
 */

/** Côté d'une case à l'écran, en pixels, quand le zoom vaut 1. */
export const TAILLE_CASE_EN_PIXELS = 24;

/** On ne grossit pas au-delà de 3 fois : sinon on ne voit plus rien autour. */
export const ZOOM_MAXIMUM = 3;

/**
 * Le zoom minimum n'est pas écrit ici : il se calcule à l'écran, pour que la
 * carte entière tienne toujours dedans. On ne peut donc jamais la perdre.
 */

/** De combien la molette grossit ou rapetisse à chaque cran. */
export const PAS_DE_ZOOM_MOLETTE = 1.15;
