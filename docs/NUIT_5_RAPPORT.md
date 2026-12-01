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

Joueur automatique (`outils/simuler_partie_prudente.gd`, Normal, 4 parties de 10 ans par ligne). « Avant » = mesure
finale de la session jouable (`REGLES.md` 21.4).

| Profil | 5 000 habitants (médiane) | Étages du Colosse | Score médian | Effondrements |
|---|---|---|---|---|
| Expert, avant | an 4 m9 | 5 à 6 | 45 480 | 0 |
| Expert, nuit 5 | an 4 m4 | 6 | 50 340 | 0 |
| Lent, avant | an 6 m9 | 0 à 3 | 35 380 | 0 sur 6 |
| Lent, nuit 5 | an 5 m8 | 1 à 3 | 42 364 | 0 sur 4 |

Lecture : la nourriture moins pénible accélère un peu tout le monde, surtout le joueur lent (un an de gagné) ; personne
ne s'effondre. Le score monte d'environ 5 000 points surtout grâce aux demandes du Roi (estimation d'après l'écart de score : environ 5 tenues sur 8 ; pas compté directement).
L'or déborde toujours chez l'expert en fin de partie (TODO : ce n'est pas réglé cette nuit).

Tests : tous passent (1 000 et plus), le projet s'ouvre sans erreur.

## Comment vérifier toi-même

1. Ouvre `godot/project.godot` dans Godot (branche `nuit-5`), lance (F5), « Nouvelle partie ».
2. Regarde la barre du haut : or, habitants, nourriture, **colère** toujours là, bouton **Finances** (ou touche **F**) :
   le jeu s'arrête, change l'impôt, regarde la taxe et le Colosse.
3. Joue jusqu'au mois 1 de l'an 2 : le **parchemin** de l'ordre du Roi s'ouvre et le temps s'arrête ; « J'obéis » le
   relance. Au mois 6 de l'an 3, une **demande du Roi** arrive de la même façon (elle est ensuite dans les objectifs).
4. Laisse quelques maisons sans eau : une **goutte bleue** apparaît sur elles, et l'alerte « habitations sans eau » ;
   un clic sur l'alerte t'y emmène. Quand un bâtiment est détruit, l'alerte « à reconstruire » propose **Reconstruire**.
5. Prends un bâtiment (par exemple la Fontaine) : l'aperçu sous la souris est le même dessin que le bâtiment posé.

## À relire / à décider

- Tous les chiffres de `REGLES.md` section 22 (mois de 12 s, potagers ×2, éboulements 1 %, demandes du Roi).
- Le nom « demande du Roi » est nouveau (mots simples, pas dans `THEME_MORTS.md`) : à valider.
- La décision du checkpoint de `jouable` (fusion) est toujours vide dans `ROADMAP.md` ; j'ai ajouté celle de `nuit-5`.
- Crédits Scenario utilisés : **0** (parchemin, signature et sceau dessinés par le code).

## Suite du matin (2026-12-01, 1 h)

- **Nouvelle demande du Roi : « Une offrande d'or »** (à relire, `REGLES.md` 22.2). Tirée seulement si le trésor a au
  moins 20 000 or. Au verdict (fin du mois 9), si le trésor a encore le quart de ce qu'il avait à l'annonce, le Roi
  prend cet or : +1 000 au score, −10 de colère. Elle donne un usage à l'or qui s'entasse en fin de partie.
- **Alerte « à reconstruire »** : elle passe juste après les dangers, au lieu d'être coupée quand il y a déjà 4 alertes.
- **Alertes courtes** : « 3 bâtiments en feu › » ne passe plus sur deux lignes.
- **Ruines sur la carte** : cadre rouge plus léger (la marque « ! » reste bien visible).
- **« Plus d'habitants »** n'est plus demandé après l'an 6 (la carte est presque pleine), comme l'ordre « Grande ville ».
- **Les grands nombres ne sont plus coupés** en fin de ligne (« 93 910 ») : espace insécable partout.
- **Le parchemin du Colosse** dit maintenant que le bouton est aussi dans Finances.
- **Panneau des objectifs** : la demande tient sur une ligne (« 1 142 / 1 442 habitants »), le conseil du quartier
  presque illuminé est plus court.

### Ce que montrent les mesures du matin (le vrai problème de la fin de partie)

`docs/mesures/n5b_lent.txt` et `n5b_expert.txt` (offrande comprise) :
- **La carte est pleine.** Toutes les parties s'arrêtent à **24 060 habitants**, le maximum de la carte. L'expert y
  arrive dès l'**an 5 ou 6**, le joueur lent vers l'**an 8**. Après, il n'y a plus rien à faire grandir : c'est
  l'ennui que tu as ressenti vers l'an 7-8.
- **L'or s'entasse à cause de ça** : l'expert finit avec 60 000 à 317 000 or. L'offrande en prend un peu chaque
  année, mais **elle ne suffit pas**. Les demandes du Roi rendent les dernières années moins vides, mais ne règlent
  pas le fond.

Expert avec l'offrande (`n5c_expert.txt`, 3 parties) : score médian **51 340** (50 340 avant), 6 étages du Colosse, mais
encore **60 000 à 287 000 or** à la fin. L'offrande fait gagner environ une demande, sans vider le trésor.

**À toi de choisir** (je n'ai rien fait de tout ça, c'est trop gros pour être décidé sans toi) :
1. **Ouvrir de nouvelles terres vers l'an 5** (un nouveau quartier à acheter avec l'or) : la ville regrandit,
   l'or sert, et ça fait un nouveau but. C'est ce que je conseille.
2. **Un niveau de maison de plus** (plus d'habitants par case, demandant des services rares).
3. **Une partie plus courte** (8 ans au lieu de 10) : plus simple, mais la fin reste vide pour un bon joueur.

## Matinée du 2026-12-01 : ranger l'écran (« toutes les infos sont à l'écran »)

Ta remarque : le jeu est brouillon parce que tout est affiché en même temps ; il faut plus de fenêtres, comme le
parchemin du Roi. Ce qui a changé :

| Avant | Maintenant |
|---|---|
| « Reconstruire » rebâtissait tout d'un coup | **« Reconstruire… »** ouvre la fenêtre **Bâtiments détruits** : une ligne par sorte (combien, « Voir », « Reconstruire : prix »), puis « Tout reconstruire » |
| Panneau des objectifs de 10 à 12 lignes | **5 lignes au plus** (habitants, ordre et demande du Roi, Colosse quand un étage attend) ; **« Tout voir »** ouvre la fenêtre **Objectifs** avec tout le détail |
| Jusqu'à 4 alertes empilées | **2 alertes** ; au-delà, « **+N autres alertes : tout voir** » ouvre la fenêtre **Alertes** (explication, « Voir », bouton d'action) |
| Gouttes, croix et « ! » partout sur la carte | Seulement les marques de l'alerte **survolée (3 s)** ou **cliquée / « Voir » (10 s)** |
| Beaucoup de messages en bas à droite | Destructions, éboulements, maladie, arrêts, avancées d'ordre : **journal seul** (déjà dits ailleurs) |
| Certains menus arrêtaient le temps, d'autres non | **Chaque menu ou fenêtre ouvert met le jeu en pause** ; à la fermeture il reprend à la vitesse d'avant (ou reste en pause s'il l'était). Les menus de construction du bas n'arrêtent pas le temps. |

Tests : 1 022, tous passent ; le projet s'ouvre sans erreur. Nouveau fichier de tests : `tests/test_fenetres_de_rangement.gd`.

### Pour vérifier toi-même
1. Lance une partie : à droite, le panneau « Objectifs » ne fait plus que quelques lignes ; clique « Tout voir ».
2. Ouvre n'importe quel menu (Finances, journal, aide, Échap) en vitesse ×2 : le temps s'arrête ; ferme : il repart en ×2.
3. Quand plus de 2 dangers sont là, clique « +N autres alertes » ; essaie « Voir » : les marques apparaissent 10 s.
4. Après un incendie, « Reconstruire… » : la liste par sorte.
