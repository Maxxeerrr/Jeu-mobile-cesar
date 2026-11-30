# Nuit 5 — rapport du matin (2026-11-30 → 12-01)

Branche `nuit-5` (partie de `jouable`). Tout ce qui touche une règle est noté « à relire » dans `REGLES.md`, section 22.

## Ce qui a changé, point par point (tes retours)

| Ton retour | Ce que j'ai fait |
|---|---|
| Les ordres du Roi passent inaperçus | Grand **parchemin** au milieu de l'écran (papier brûlé, signature et sceau de cire du Roi). Le jeu **se met en pause** tant que tu ne l'as pas fermé. Ordre de l'année, jugement, et la nouvelle « demande du Roi » passent par lui. |
| Regrouper impôt + déclaration + Colosse | Fenêtre **Finances** (bouton en haut ou touche **F**, jeu en pause) : bilan du mois, impôt (bas/normal/haut avec l'or estimé et la colère), taxe du Roi et déclaration, Colosse (prix et « Bâtir »). |
| HUD brouillon | Barre du haut refaite en **un seul bandeau** à trois groupes : la ville (or, habitants, nourriture, **colère toujours visible**, Finances), le temps (date, vitesses) au centre, les fenêtres à droite. Largeurs fixes : plus rien ne saute. La taxe n'y apparaît que dans ses 3 derniers mois. Panneau des objectifs allégé (taxe et frais partis dans Finances). |
| Bâtiments détruits qu'on ne retrouve pas | Alerte « N bâtiments détruits à reconstruire » + bouton **Reconstruire** (tout rebâtir d'un clic) ; losange rouge sur la carte à chaque endroit. |
| Famine / manque d'eau trop discrets | Nouvelle alerte **« Nourriture : plus que N mois de réserve »** (avant la famine), alerte **« N habitations sans eau »**, son d'alerte quand un danger apparaît. |
| On ne voit pas qui manque d'eau / est malade | **Marques toujours visibles** sur la carte : goutte bleue (sans eau), croix violette (maladie). |
| Aperçu ≠ bâtiment construit | L'aperçu montre maintenant **la même image** que le bâtiment aura une fois posé (variante de la case et taille). |
| Liseré des quartiers illuminés trop voyant | Trait fin et voile très léger. |
| Écran de titre : la fenêtre Options déborde | Les fenêtres s'élargissent à leur contenu. |
| Trop de potagers | Un potager produit **30** (40 au bord de l'eau) au lieu de 15 (20) : deux fois moins de potagers. |
| Fontaine à côté et pourtant des pertes | Ce n'était pas un bug : c'étaient des **éboulements** (bâtiments de plus de 5 ans), que rien n'empêche. Leur chance passe de 2 % à **1 %** par mois, et « Reconstruire » rend la réparation facile. |
| Partie trop longue, fin ennuyeuse | Mois de **12 s** (au lieu de 15) : 24 min en ×1. **Demande du Roi** chaque année (ans 3 à 10) : annoncée au mois 6, jugée au mois 9, +1 000 au score si tenue, rien si ratée. |

## Mesures

(à compléter)

## Comment vérifier toi-même

(à compléter)
