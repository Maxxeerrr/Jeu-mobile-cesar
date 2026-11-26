class_name DonneesQuartiers
extends RefCounted
## Les quartiers illuminés (REGLES.md, section 21.5 — session « jouable », 2026-11-26 ; valeurs choisies et mesurées
## par Claude, à relire par Max). Idée B de GAME_DESIGN_NUIT_4.md : la lumière de la ville devient une règle.

## La carte est découpée en carrés fixes de ce côté (sans recouvrement, à partir du coin nord-ouest). Les bords qui
## ne forment pas un carré entier ne sont pas des quartiers.
const COTE: int = 5
## Un quartier est illuminé quand il compte au moins HABITATIONS_MINIMUM habitations où vivent des habitants, que
## PART_ALLUMEE_MINIMUM % d'entre elles (ou plus) sont allumées, et qu'aucune ne manque de nourriture.
## Mesure du 2026-11-26 (REGLES.md 21.5) : à 80 % et 6 habitations, le joueur lent en illuminait 28 à l'an 10 ; à
## 100 % et 8 habitations, la règle se dit en une phrase (« toutes ses maisons sont allumées »).
const HABITATIONS_MINIMUM: int = 8
const PART_ALLUMEE_MINIMUM: int = 100
## La récompense : l'impôt des habitants d'un quartier illuminé est augmenté de cette part (arrondi vers le bas pour
## la ville entière), et chaque quartier illuminé à la fin du règne rapporte ces points au score (17.5).
const BONUS_D_IMPOT: float = 0.05
const POINTS_PAR_QUARTIER: int = 300
## « Presque illuminé » : il manque au plus ce nombre de maisons allumées (pour le conseil affiché au joueur).
const MAISONS_MANQUANTES_POUR_PRESQUE: int = 2
