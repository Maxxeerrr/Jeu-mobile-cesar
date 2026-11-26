# DESIGN_JOUABLE.md — ce que la session « jouable » veut faire ressentir

> Écrit le 2026-11-26 par Claude (session autonome, `SESSION_JOUABLE.md`), à relire par Max.
> Les chiffres choisis et leurs mesures sont dans `REGLES.md` section 21 et dans `JOURNAL_JOUABLE.md`.

## L'expérience visée en 3 mots

**Allumer, choisir, tenir.**
- *Allumer* : la lande noire s'éclaire maison par maison, puis quartier par quartier. C'est ce qu'on regarde.
- *Choisir* : chaque or compte, à chaque moment de la partie. Bâtir ici ou finir ce quartier-là ; obéir au Roi ou
  garder son or ; payer un étage du Colosse ou une rangée de maisons.
- *Tenir* : le Roi devient plus gourmand avec les années, mais un débutant n'est jamais achevé par un seul accident.

## Le moment fort de chaque tranche de la partie

| Tranche | Le moment fort | Ce qui le produit |
|---|---|---|
| **Minutes 0 à 5** | « Ma première maison s'allume » : en moins d'une minute, une habitation reçoit de l'eau, une cabane apparaît, un premier petit objectif est coché. | J3 : une ouverture qui montre où commencer (caméra sur la zone de départ, une seule phrase), une **échelle de petits objectifs** (« Les premiers pas du règne ») toujours visible, dont le premier se coche en quelques clics. |
| **Ans 1 à 4** | « Je débloque, je monte, l'or manque » : chaque niveau de maison ouvre des bâtiments ; l'or est le frein ; le premier ordre du Roi arrive. | Existant (cadenas, niveaux, ordres) + J1 : l'argent reste serré tant que la ville grandit ; la **grâce du Roi** évite qu'une seule taxe impayée achève un débutant. |
| **Ans 5 à 10** | « Je finis mes quartiers, le Roi me coûte » : la carte se remplit ; on cherche à **illuminer des quartiers** entiers ; les ordres demandent un vrai renoncement ; la taxe du Roi grossit ; le Colosse est la grande dépense de prestige. | J1 : **taxe du Roi qui monte avec l'humeur du Roi** et **Colosse plus cher**, pour que l'or ne déborde plus. J2 : **quartiers illuminés** (bonus d'impôt + score) et **ordres qui coûtent** (garder de l'or, démolir un bâtiment aimé). |

## Les options comparées (et pourquoi ces choix)

### L'or qui déborde (J1)
Mesure de départ : l'expert gagne ~200 000 or par an quand sa carte est pleine (an 6), et finit à ~900 000.

| Option | Pour | Contre | Choix |
|---|---|---|---|
| Taxe du Roi par habitant qui monte avec les années | lisible (« le Roi devient gourmand »), touche surtout la fin de partie | touche aussi le joueur lent, s'il a une grande ville sans or | **oui, modérée** |
| Colosse beaucoup plus cher | dépense **choisie** par le joueur, et qui donne du score : le bon joueur transforme son or en fierté | un joueur qui ne bâtit pas le Colosse garde son or | **oui** |
| Impôt sur la fortune (une part du trésor au mois 12) | ne touche jamais celui qui dépense tout | punit l'épargne, se sent comme un vol, rend l'or inutile à garder | non |
| Frais qui grandissent avec la taille de la ville (nouvelle formule) | vise les grandes villes | touche le joueur lent autant que l'expert ; formule de plus à expliquer | gardé en réserve |
| Baisser l'impôt | simple | freine tout le monde dès le début, le débutant le premier | non |

### Le débutant qui s'effondre (J1)
Mesure de départ (partie lente 1) : la colère monte (habitations sans eau), il passe à l'impôt bas, la taxe du Roi de
l'an 7 (43 000 or) le met en dette, il ne peut plus rien bâtir, la famine suit, la ville tombe de 16 700 à 8 700
habitants. **Un seul mauvais mois de décembre déclenche la spirale.** D'où la grâce du Roi (une fois par règne en
*Normal*) : le Roi prend ce qu'il y a dans le trésor et efface le reste ; la colère monte quand même. Elle casse la
spirale sans rendre la partie gratuite.

### Les trois difficultés (J1)
Des **réglages lisibles** d'un même jeu (or de départ, taxe du Roi, imprévus, grâces), pas des règles cachées :
*Doux* pour apprendre, *Normal* pour la partie mesurée, *Exigeant* pour l'expert. Le meilleur score est gardé par carte
**et** par difficulté.

### Le milieu de partie (J2)
- **Quartiers illuminés** : la lumière, déjà le meilleur atout visuel, devient un but. Un bloc fixe de la carte
  (5 × 5 cases, sans recouvrement, dans l'ordre de lecture) s'illumine quand presque toutes ses habitations sont
  allumées et qu'aucune n'a faim. Il rapporte un peu d'impôt et des points de score. C'est une **décision d'espace**
  sans grands bâtiments : finir un quartier plutôt que s'étaler.
- **Ordres qui coûtent** : « Maisons bien servies » (tenu 11 fois sur 11 sans effort) est remplacé par des ordres qui
  demandent un renoncement visible. Choisis : garder de l'or au lieu de bâtir, et démolir un bâtiment de loisirs.

### Les premières minutes (J3)
Le premier objectif (1 500 habitants) est à 3 ans de jeu. Une échelle de 6 à 8 petits objectifs (première cabane,
première maison allumée, 100 habitants…) donne une victoire toutes les une à deux minutes au début, et le panneau
montre toujours **le prochain objectif atteignable**.

## Ce qu'on ne touche pas
La boucle services → niveaux → impôt ; la lumière ; l'audit ; le rythme des imprévus ; la mise en pause ; le tutoriel
(ses étapes et ses cases) ; l'architecture (`sim/` pur) ; la fin à l'an 10 avec score et Colosse ; pas de bâtiments 2×2.
