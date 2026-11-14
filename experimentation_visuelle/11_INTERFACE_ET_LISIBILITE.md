# 11 — Interface et lisibilité

Écrit le 13 novembre 2026. On ne refait pas l'interface maintenant : ce document dit **quoi garder, quoi
changer en premier, et pourquoi**. Les constats d'ergonomie sont déjà dans `02_AUDIT_VISUEL.md` et
`06b_AUTRES_POINTS.md` : je ne les répète pas, je les relie à la nouvelle direction.

## 1. Diagnostic de cohérence en trois lignes

1. **Le contraste est bon, il n'y a rien à corriger** : texte courant 12,2 : 1, texte discret 5,8 : 1,
   danger 4,8 : 1 (mesures sur la palette de `game/affichage.gd`). La lisibilité du texte n'est pas le problème.
2. **Le problème est l'identité et la hiérarchie** : l'interface est une ardoise turquoise anonyme, sans police
   propre (le jeu utilise la police de secours de Godot : aucun fichier de police dans `godot/assets/`), où tout pèse pareil.
3. **Trois conflits avec la charte** : l'or sert d'ornement et pour les oboles (la charte le réserve au Roi) ;
   le turquoise sert à tout état « actif » ; les panneaux du concept de Scenario sont **clairs**, ce qui contredit « sombre ».

## 2. Les décisions d'interface (à valider, `13` D7 à D8)

| # | Décision proposée | Pourquoi |
|---|---|---|
| I1 | **Deux papiers.** *Papier de nuit* (`#232a28`, texte os `#ece4cf`) pour tout ce qui reste à l'écran : barre, objectifs, construction, fiches. *Papier du Roi* (parchemin clair `#d8cba6`, encre `#1a1410`) pour **ce qui vient du Roi** : lettres, décret signé, fin de partie | L'écran reste sombre ; la lettre du Roi devient **le seul objet clair** : la hiérarchie fait le travail. Contrastes mesurés : os sur nuit 11,6 : 1 ; encre sur parchemin 11,3 : 1 |
| I2 | **L'or de l'interface = le Roi.** Médaillon du Colosse, décret, cachets, lettres. Les oboles passent au **laiton clair** `#d9c58a` (8,6 : 1) avec leur pièce gravée | Garder R5 vrai aussi dans l'interface |
| I3 | **Le turquoise de l'interface = ce que le joueur manipule** (survol, sélection). Il reste discret : filet fin, pas de lueur large. Les lueurs de la carte suivent `10` §1 | Les deux usages sont séparés par l'endroit (interface / carte). À surveiller en test |
| I4 | **Deux polices au plus** : un serif gravé pour titres, lettres et fiches ; **le sans-serif actuel pour les chiffres et libellés courts** du HUD | À 10 pt (15 px à 1280 × 720), un serif fin se brouille. Voir §6 : ajouter une police est une nouvelle dépendance |
| I5 | **Cachets de cire pour les états** (sceau tenu, blâme, étage payé) : rouge, noir, or | Un seul objet graphique réutilisé partout (lettre, HUD, socle du Colosse) |
| I6 | **Icônes gravées en un seul ton** (os sur nuit), jamais colorées | Les couleurs de la carte restent des signaux (`10` §1) |
| I7 | **Le HUD ne dépasse pas 20 % de l'écran** (barre du haut + objectifs + barre du bas). Il en prend moins aujourd'hui (objectifs : 12 % de la largeur) | Une carte qu'on voit est une carte qu'on lit |

## 3. Éléments d'interface : état, problème, recommandation

Priorité : **P1** = avant ou avec les premières étapes graphiques · **P2** = avec le Colosse et les décrets · **P3** = finitions.

| Élément | Aujourd'hui (fichier) | Problème pour la nouvelle direction | Recommandation | Prio |
|---|---|---|---|---|
| **Barre du haut** | `barre_du_haut.gd` : pastilles (oboles, âmes, offrandes, impôt), date, vitesses, boutons | Tout pèse pareil ; l'or sert aux oboles ; rien ne rappelle le Colosse | Deux tailles : **oboles et âmes en grand**, le reste en petit ; **médaillon du Colosse « 3/5 »** à droite (seul or fixe de l'écran) ; oboles en laiton | P2 (médaillon), P3 (reste) |
| **Objectifs** | `panneau_objectifs.gd` : liste de texte repliable, jauges de danger | Objectif principal et entretien au même niveau ; pas de place pour un décret | **Carte du décret en cours** (emblème, nom, jauge, échéance du mois 12) ; objectifs secondaires repliés ; jauges de danger gardées | P2 |
| **Panneau de construction** | `barre_de_construction.gd` : 5 onglets + Démolir, miniatures, coût | Ne dit pas la **taille** d'un bâtiment ni la **zone** qu'il couvrira ; icônes d'onglet en couleur | Pictogramme d'empreinte (1 × 1, 2 × 2, 3 × 3) et de rayon sur chaque case ; onglets en icônes gravées os ; coût en laiton | P1 (après les empreintes) |
| **Aperçu de pose** | Losange vert / rouge, zone de service en hachures | Une empreinte de 2 × 2 ou 3 × 3 doit s'aperçevoir en entier ; la zone doit partir **du bord** | Aperçu en N × M ; zone carrée autour de l'empreinte ; pour une habitation, **six cachets** (servi ou non) sous le curseur (`06b` §1) | P1 |
| **Fiche de bâtiment** | `fiche_d_information.gd` : carte de texte à croix | Pas d'image, ne dit pas quoi bâtir | **Page de registre** : vignette gravée du bâtiment, nom, âmes, **six cachets** de services, ligne « il manque : un marché à moins de 5 cases » avec bouton. Pour un service : âmes servies, travailleurs, zone | P2 |
| **Lettres du Roi** | N'existe pas | À créer | Lettre sur **papier du Roi** ; trois blocs fixes « Je vous accorde / En échange / J'exige » ; trois lettres en éventail ; cachet selon l'humeur (rouge, noire, or qui coule) | P2 |
| **Décrets** | N'existe pas | Dix décrets à reconnaître d'un coup d'œil | **Dix emblèmes** gravés en un ton, lisibles à 48 px ; un seul emblème par décret partout | P2 |
| **Fenêtres d'information** | `fenetre.gd`, `aide.gd`, `fin_de_partie.gd` | Panneaux d'ardoise, filet d'or ; victoire et défaite = fiche de texte | Papier de nuit pour les fenêtres de jeu ; **fin de partie sur papier du Roi**, la ville derrière | P2 / P3 |
| **Journal et alertes** | `journal.gd` : pastilles par gravité | Une alerte ne dit pas où | **Trois niveaux** (rumeur, avis, alerte) ; une alerte emmène à l'endroit au clic (`06b` §1) ; l'incendie en rouge-braise, la malédiction en violet | P2 |
| **Mini-carte** | `mini_carte.gd` | N'affiche pas le Colosse ni la lumière | Le Colosse en **point d'or**, les monuments en points turquoise, les quartiers froids assombris | P3 |
| **Menus et contrôles** | `menus.gd`, `ecran_titre.gd`, `bouton.gd` | Boutons biseautés turquoise : bons, mais anonymes | Garder l'écran titre (fort) ; boutons en plaques de papier de nuit avec filet ; y ajouter le **Colosse à l'horizon** | P3 |
| **Infobulles** | `infobulle.gd` | Bonnes | Seulement les couleurs et la police | P3 |

## 4. Les problèmes de lisibilité à traiter en premier

Dans l'ordre. Les quatre premiers se règlent **avec la lumière et les empreintes**, pas avec l'interface.

| # | Problème | Lié à | Solution |
|---|---|---|---|
| L1 | En vue large, on ne distingue aucun bâtiment | Silhouettes uniformes | Hauteurs et empreintes variées, Colosse (`09`) |
| L2 | La ville entière est éclairée : plus de contraste entre servi et oublié | Lumière | États d'habitation et carte de lumière (`10` §4, §7) |
| L3 | Les services se confondent avec les habitations | Toits | Toit par catégorie, dalle neutre, liseré de service (`10` §3, §5) |
| L4 | L'or, l'ambre et la braise se rapprochent | Palette | Cinq sens + taille + mouvement + icône (`10` §1) |
| L5 | Une alerte (feu) arrive par une ligne de journal | Journal | Alerte + « aller à » + flamme visible (`10` §10) |
| L6 | Rien n'indique **pourquoi** un quartier est froid | Fiche | Six cachets + ligne « il manque » (§3) |
| L7 | Le Roi est absent de l'écran | Colosse, décret | Médaillon + carte de décret (§3) |
| L8 | Un grand bâtiment cache ceux de derrière | Hauteurs | Transparence au survol d'un bâtiment haut (affichage seul) ; mini-carte |

**L8 est un vrai risque nouveau** : avec des tours de 2,6 fois leur largeur et des 3 × 3, un bâtiment peut masquer la
case qu'on veut cliquer. Piste simple : quand la souris est sur une case cachée, le bâtiment du devant devient
translucide (60 %) pendant le survol.

## 5. Mise en page de référence

Le concept de Scenario (`scenario/interface_hud_et_fenetre.png`) sert de **plan de masse** : fiche à gauche,
décret à droite, médaillon du Colosse en haut à droite, construction en bas au centre. On garde ces **places**.
On ne garde pas ses **panneaux clairs** ni ses crânes d'icône (crânes réservés aux cachets, charte §6).

```
┌────────────────────────────────────────────────────────────────┐
│ oboles · âmes           date · vitesses            (Colosse 3/5)│  barre du haut, papier de nuit
│                                                                 │
│ ┌ fiche ┐                                        ┌ décret ───┐ │
│ │registre│            LA CARTE                    │ jauge     │ │
│ └───────┘            (80 % de l'écran)           └───────────┘ │
│ mini-carte      [Base][Vivres][Santé][Culture][Sécurité][Démolir]│
└────────────────────────────────────────────────────────────────┘
        lettre du Roi : papier clair, au centre, le temps s'arrête
```

## 6. Police : une décision de dépendance

Règle 5 de `CLAUDE.md` : tout ajout de fichier de police demande **ton accord**. Ce que je propose d'évaluer, sans rien
installer :

| Rôle | Piste | À vérifier avant choix |
|---|---|---|
| Titres, lettres, fiches | Un serif de gravure à licence libre (famille « IM Fell », ou « Cinzel » pour les capitales) | Licence exacte, présence des accents français et du « œ », rendu à 11 pt |
| Chiffres et libellés courts | Garder la police actuelle | — |

Essai sans engagement : un fichier de police dans le **prototype isolé** (pas dans le jeu), comparé sur trois captures.

## 7. Ce qui est volontairement laissé de côté

- Les écrans de statistiques, de réglages, de crédits : ils suivront la matière une fois fixée.
- Le son de l'interface (déjà noté dans `06b` §3).
- La refonte du tutoriel (dépend de la nouvelle première image).
