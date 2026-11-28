# Journal de la session « jouable »

## Synthèse (mise à jour le 28/11, fin de session ; durée comptée en heures de travail)
- **Début** jeudi 26/11 à 13 h 35 ; reprises le 28/11 (Max : « tu comptes en heures de travail »). Trois coupures par la limite d'utilisation (26/11 14 h 33-15 h 21, 28/11 ~12 h 15-15 h 21, et la nuit) : rien n'a tourné, le décompte du verrou a été recalé pour ne compter que le travail (7 h).
- **Phases** : J0, J1, J2, J3 faites ; J4 faite sauf les images (pose 93 → 28 ms, image médiane 3,7 ms, mois 35 ms ;
  aucune image Scenario) ; J5 faite (5 revues de code, audits, documentation, cartes à numéro mesurées).
- **Fin** : 28/11 à 17 h 15 (T+6 h 30 de travail compté par le verrou) ; J5 faite dans la dernière demi-heure : audits,
  mesures des quatre profils, synthèse, envoi. Rien de nouveau après.
- **Crédits Scenario** : aucun dépensé (aucune génération, voir J4) : solde inchangé.
- **Outils** : Godot (tests, joueurs automatiques, captures, mesures), un agent de relecture pour la revue de code (J5).
- **Tests** : 994 passent (départ : 923, +71). Endurance : aucune erreur. Sauvegarde : identique après relance.
  Export Windows : `builds/jeu.exe` démarre sans erreur. 10 parties expert et 10 lent rejouées en fin de session :
  identiques à la mesure finale.
- **Branche** `jouable`, tags `jouable-J0` à `jouable-J4` (fin de chaque phase) ; chaque règle changée a son commit.

### Grille de jouabilité (mesure finale du 28/11 : 10 parties par profil, Normal, `docs/mesures/fin2_*.txt`)
| # | Critère | Départ | Arrivée | Cible | |
|---|---|---|---|---|---|
| G1 | Expert : 5 000 habitants | an 4 m9 (médiane) | an 4 m9 | an 6 ou plus | **non** (le freiner par l'or affame le lent) |
| G2 | Expert : trésor an 5 / an 10 | 62 279 / 987 096 | **28 367 / 160 061** | < 25 000 / 20 000-150 000 | **presque** (÷ 6 à l'an 10) |
| G3 | Expert : jamais de dette, an 10 atteint | 6 sur 6 | 10 sur 10 | ≥ 5 sur 6 | oui |
| G4 | Lent : moins de 10 000 hab. à l'an 10 ; dette à l'an 10 | 2 sur 6 ; 2 villes en dette | **1 sur 10 ; aucune en dette** | ≤ 1 sur 6 ; > −2 000 | oui |
| G5 | Écart de score expert / lent | +0,4 % | **+57 %** (47 360 / 30 064) | ≥ 20 % | oui |
| G6 | Quartiers illuminés an 8 : expert / lent | — | 22 / 15 | ≥ 3 / ≥ 1 | oui |
| G7 | Médailles joue / ignore ; ordre gratuit | 9 / 6 ; 2 gratuits | 9 / 4 ; « Garder de l'or » 18/18 et « Plus d'habitants » 11/12 encore tenus sans effort | écart ≥ 2 ; aucun > 90 % | **en partie** |
| G8 | Début : vie, quoi faire, objectif proche, ≤ 3 lignes | non | 4 sur 4 (`docs/jouable/apres/01_…`) | 4 sur 4 | oui |
| G9 | Tests | 923 | **994** | tous verts, ≥ +25 | oui |
| G10 | Image médiane ; figeage par pose ; mois | ~3,4 ms (4,08 mesuré le 26/11) ; 93 ms ; 65 ms | **3,6-3,9 ms** au calme (âmes à 30 i/s ; 95ᵉ centile 8-9 ms) ; **27 ms** ; ~35-39 ms | ≤ 4 ms ; ≤ 30 ms | **oui** pour l'image et la pose (mois = la simulation, 35 ms) |
| G11 | Ancienne sauvegarde, `verifier_sauvegarde.gd` | oui | oui | oui | oui |
| G12 | Une bulle simple par terme du haut et du panneau | non | oui (`docs/VOCABULAIRE.md`) | oui | oui |
| G13 | « Est-ce le même jeu ? » | — | voir plus bas | verdict | — |

Joueur moyen : trésor an 10 213 747, score 43 660, Colosse 4. Sans ordres : 4 médailles (2 à 5), score 41 600.
**Doux** (joueur lent, 6 parties) : 6 sur 6 au bout, carte remplie, 5 ou 6 étages (cible : gagner 5 fois sur 6) : oui.
**Exigeant** (expert, 6 parties) : frôle la dette dans les 6 (2 000 à 4 700 or après une taxe de 6 000 à 9 500), 4 étages
(cible : au moins 1 sur 3) : oui. Mois sur carte pleine : 45 → 35 ms (`mesure_sim.gd`), parties identiques.

**G13, verdict honnête** (captures `docs/jouable/avant/` et `apres/`, décrites comme un inconnu) : à l'œil, c'est le même
jeu, même ville, même interface. On voit en plus des colonnes de lumière au-dessus des quartiers réussis (la ville pleine
n'est plus un tapis uniforme), une ligne « Premiers pas » qui dit quoi faire, une carte de début courte, et la difficulté
sur l'écran de fin. La vraie différence est dans la partie : l'or sert jusqu'au bout (Colosse cher, taxe qui grossit),
les ordres coûtent, le joueur lent ne s'effondre plus, et il y a un but d'espace (finir ses quartiers).

### Ce qui reste décevant (honnête)
- L'expert remplit encore la carte vers l'an 4-5 : le milieu de partie a maintenant des buts (quartiers, Colosse cher,
  ordres), mais la ville ne grandit plus après.
- Le joueur automatique sert parfaitement ses quartiers : à l'an 8 il en a 22 sur 22 possibles. Un humain en aura moins,
  mais la mesure ne le prouve pas.
- « Garder de l'or » et « Plus d'habitants » ne coûtent rien à un joueur riche ou rapide.
- Le passage d'un mois fige encore ~35 ms sur une carte pleine (toutes les 15 secondes en ×1) : c'est la simulation ; et
  les rebonds des maisons qui montent coûtent ~20 ms par image pendant 0,45 s (TODO 48).
- Sur les cartes à numéro, le joueur lent s'en sort moins bien qu'en classique en Normal (très bien en Doux) : à vérifier
  à la main (TODO 47).
- Aucun nouveau dessin : la cohérence des bâtiments (7/10 du testeur) et les sons « trop IA » ne sont pas traités.

## Décisions prises sans Max (à relire) — une ligne par règle changée : avant → après → mesure
- **Verrou de durée** : le message de lancement est arrivé *avant* que le kit soit en place, donc le verrou n'a pas pu
  noter l'heure de départ tout seul. Je l'ai notée moi-même (`.claude/jouable_debut.txt`, 13 h 35) pour qu'il marche
  comme prévu. Je n'ai pas touché au script du verrou.
- **`.claude/settings.json`** : remplacé par celui du kit, avec une seule différence : les commandes des verrous
  appellent `"$CLAUDE_PROJECT_DIR/.claude/hooks/…"` au lieu de `.claude/hooks/…` (ta copie locale avait déjà cette
  correction, non commitée : elle évite que le verrou échoue quand le dossier courant change). Rien d'autre.

- **Taxe du Roi 3/4/6 en Normal (28/11)** : l'expert finit avec moins d'or (environ 170 000 au lieu de 209 000), mais le
  joueur lent ne bâtit plus d'étage du Colosse en Normal (score médian 30 064 au lieu de 35 110). Choix gardé parce que
  le plan réserve Doux au joueur lent ; **si tu préfères un Normal plus doux, revenir à 3/4/5 est un seul chiffre**
  (`godot/data/donnees_difficulte.gd`, commit `e2dbad0`).

## Termes ajoutés au vocabulaire (à relire)
Détail et bulles : `docs/VOCABULAIRE.md` (section « Session jouable »).
- **Premiers pas** (les 8 petits objectifs du début) ; **Quartier illuminé**, **Presque illuminé** ; **Grâce du Roi** ;
  **Difficulté : Doux / Normal / Exigeant** ; ordres **« Garder de l'or »** et **« Deuil »**.
- Écartés : « Dîme d'ombre » (trop compliqué), « phare de quartier » (non affiché).

## Checklist du matin pour Max
1. `git fetch` ; `git switch jouable` ; `git pull` ; ouvrir `godot/project.godot` et lancer (F5). Menu principal →
   « Nouvelle partie » : le bouton du haut choisit la difficulté. Jouer 10 minutes en *Normal*, puis 10 en *Doux*.
2. À regarder pendant la partie :
   - au début : les âmes qui attendent, la ligne « Premiers pas » du panneau, le menu qui brille, l'or gagné à chaque pas ;
   - vers l'an 3-4 : un quartier qui s'illumine (« Quartier illuminé ! », rayon de lumière), le conseil « Presque
     illuminé » et son bouton « Voir le quartier » ;
   - les ordres « Garder de l'or » et « Deuil » (avec « Voir ce lieu ») ;
   - le Colosse : 2 000 / 10 000 / 40 000 / 150 000 / 250 000 / 250 000 or (Normal) ;
   - une pose sur une grande ville : elle ne doit plus faire « sauter » l'image.
   - la touche V (vue des services) et l'alerte « Taxe du Roi : il manque N or » si l'impôt reste bas ;
   - une partie sur une carte à numéro (pas la classique) en *Normal* : le joueur automatique lent y souffre plus
     (TODO 47) ; est-ce vrai à la main ?
3. Regarder `docs/jouable/` (avant / après, planche) et la grille de jouabilité ci-dessus.
4. Les valeurs de règles « à relire » : `REGLES.md` §21 (chaque règle est un commit annulable). À décider : TODO 41
   (la grâce du Roi peut se provoquer exprès), TODO 45 (deux ordres encore gratuits pour un joueur riche).
5. Dire ce qui plaît / déplaît : on garde une phase (tags `jouable-J0` à `jouable-J4`) ou on revient en arrière.
6. Si tu aimes : fusionner `jouable` dans `main` (Max seulement), puis renommer le dépôt.

## Phases

### J0 — Constat et plan (début 13 h 35)
- Branche de départ vérifiée : `termes-simples`, commit `38b260f`. Branche `jouable` créée.
- Kit placé : `SESSION_JOUABLE.md`, `.claude/hooks/session_jouable.py`, `.claude/settings.json`. Règle 14 ajoutée à
  `CLAUDE.md`.
- **Outils utilisés** : lecture et recherche de fichiers, Godot en ligne de commande (tests GUT, joueur automatique,
  captures), git. Skills : aucun skill de « brainstorming » ou de « plan » lancé (le plan est `SESSION_JOUABLE.md` et
  personne ne peut répondre aux questions qu'ils posent) ; la revue de code se fera en J5 avec le skill `code-review`.
  Pas de sous-agent pour l'instant : les mesures se lancent en parallèle dans des processus Godot séparés.
- **Remesure de la base** (commit `38b260f`, 6 parties par ligne, fichiers `docs/mesures/base_*.txt`) :
  - Tests : **923 sur 923** (confirmé).
  - **Expert** : 5 000 habitants à an 4 m4 – an 5 m1 (médiane an 4 m9) ; trésor médian **an 5 : 62 279 / an 10 :
    987 096** ; jamais de dette ; 9 médailles sur 9 (médiane), 6 étages ; score médian **40 910**.
  - **Lent** (`--rythme 3 --gaspillage 30`) : **2 effondrements sur 6** (parties 1 et 5 : 8 685 et 1 833 habitants à
    l'an 10) ; trésor médian an 10 : +148 843 (les 4 autres villes remplissent la carte) ; les 2 villes effondrées
    finissent en dette (−12 755 et −10 136) ; score médian **40 745** → écart expert / lent **0,4 %** (cible ≥ 20 %).
  - **Sans décrets** (expert qui ignore les ordres) : 6 médailles (5 à 7) contre 9 → écart 3 (G7 déjà tenu sur ce
    point). Mais **« Maisons bien servies » 17 fois sur 17** et **« Pas de fontaine » 10 fois sur 10** tenus sans rien faire.
  - Le §0.2 est confirmé (chiffres très proches). Correction : le « −12 755 » du lent n'est pas une médiane mais une
    partie effondrée ; la médiane du lent est positive, ce sont ses effondrements qui sont le problème.
- **Pourquoi le lent s'effondre** (lu dans le détail des parties 1 et 5) : vers l'an 7, des habitations perdent l'eau
  (+10 de colère par mois), le joueur passe à l'impôt bas, la taxe du Roi de décembre (30 000 à 43 000 or) le met en
  dette ; en dette il ne peut plus rien bâtir, les vieux bâtiments s'écroulent deux fois plus, la famine ou la révolte
  suivent. **Un seul mois de décembre raté lance la spirale.**

### J1 — L'argent et la difficulté (13 h 50 → en cours)
Méthode : réglages d'essai passés au joueur automatique (`--regle cle=valeur`, `--prix`), 6 parties par ligne, 3 à 4
processus en parallèle. Fichiers : `docs/mesures/` (e*, f*, g*, h*, n*, x*, m*).

**Hypothèses et essais (dans l'ordre)**
| Essai | Ce qui change | Résultat | Décision |
|---|---|---|---|
| e (A/B) | taxe 3/4/5, Colosse 697 500, joueur lent tel quel | lent : 4 villes sur 6 en difficulté (il vidait son trésor dans le Colosse) | bot : Colosse acheté seulement s'il reste de quoi payer la taxe |
| e (D) | une grâce du Roi seule | lent : les 2 mêmes effondrements | la grâce ne suffit pas : chercher la cause |
| cause | partie lente 5 rejouée mois par mois | mauvaise récolte → famine (le bot gardait l'or pour la taxe au lieu de poser des potagers) → colère 48 → impôt bas → 13 maisons sans eau sur 900 gardent +10 de colère par mois | colère de l'eau proportionnelle (21.2) ; bot : nourrir avant d'épargner |
| f1 | colère de l'eau + bot corrigé, économie d'avant | lent : **0 effondrement sur 6** | gardé |
| g3 / g4 | prix des bâtiments ×1,4 | expert : 5 000 habitants à l'an 6 (G1 atteint) ; lent : 2 défaites par la dette, aucune ville au-dessus de 6 300 | **refusé** |
| h | prix ×1,15 / ×1,25 | lent tient (1 ville sous 10 000 à ×1,25) ; expert à peine ralenti | prix inchangés |
| n | Normal = taxe 3/4/5, Colosse 890 000, 1 grâce, quartiers durcis | expert : trésor an 10 de 55 000 à 512 000 (il épargne pour l'étage 6, puis l'or s'accumule) ; lent : 0 effondrement | pas assez |
| x | taxe 3/4/**6**, Colosse **1 302 000** | expert an 10 : 112 000 à 318 000 ; lent : 0 effondrement, trésor positif, score médian 31 667 | **retenu pour Normal** |

**Ce que j'ai compris** : l'expert remplit la carte vers l'an 5 et gagne ensuite ~175 000 or par an. Tout ce qui le
freine par l'argent (prix, taxe très lourde) affame d'abord le joueur lent, qui gaspille 30 % de ses impôts. Le seul
puits d'or qui ne touche pas le joueur lent est **une dépense choisie** : le Colosse. D'où un Colosse très cher, des
points au bout, et une taxe qui monte modérément.

### ⚠ Arrêt à T+0 h 55 (14 h 30) : limite d'utilisation atteinte
La session s'est arrêtée bien avant les 7 heures prévues (limite d'utilisation du compte, pas une décision). État :
- **Fait et commité** : J0 complet ; J1 en grande partie (difficultés, grâce du Roi, colère de l'eau, taxe 3/4/5,
  Colosse 1 302 000 or, conseil de pause) ; J2 en partie (quartiers illuminés : simulation, affichage, phares ;
  ordres « Garder de l'or » et « Deuil » à la place de « Maisons bien servies » et « Pas de fontaine »).
- **Pas mesuré** : les derniers réglages *Normal* (taxe revenue à 3/4/5, Colosse 1,3 M, nouveaux ordres, bot qui ne
  bâtit pas de temple pendant le deuil). La dernière mesure complète (série m) date d'avant ces corrections : le joueur
  lent s'y effondrait 2 fois sur 6. **À remesurer en premier** (expert, lent, moyen, sans décrets, 6 parties chacun).
- **Pas fait** : Doux / Exigeant non mesurés ; J2.3 (vue des services) ; J3 ; J4 ; J5 ; synthèse finale.

- Tentation de conclure à T+0 h 57 : refusée par le verrou, mais la limite d'utilisation du compte est atteinte : je ne peux plus travailler. Je lance la remesure de *Normal* (ronde n° 1) ; ses résultats arrivent dans `docs/mesures/r1_*.txt` sans que je puisse les analyser.
- Tentation de conclure à T+0 h 58 : refusée par le verrou ; arrêt forcé par la limite d'utilisation du compte (aucun travail possible). Max : crée .claude/jouable_stop.txt pour ouvrir le verrou.

### Reprise à 15 h 21 (la limite d'utilisation est levée)
- Remesure r1 (lancée avant l'arrêt) : Normal avec les nouveaux ordres, taxe 3/4/5, Colosse 1 302 000 :
  lent **0 effondrement**, trésor jamais négatif ; expert ~290 000 à l'an 10 mais **jamais le 6e étage** (700 000) ;
  « Garder de l'or » tenu 10 fois sur 10 sans effort par l'expert.
- Corrections, une par commit : 6e étage à 450 000 puis étages 5 et 6 à 300 000 (r2, r3) ; « Garder de l'or » demande
  aussi la moitié du trésor de janvier. Mesure finale de J1 : `REGLES.md` 21.4 (tableau).
- **Porte J1** : G3 oui (expert jamais en dette) ; G4 oui (lent 0 effondrement sur 6, pas de dette) ; G5 oui (+29 %) ;
  G1 non (expert : 5 000 habitants à l'an 4 m9, refusé de l'affamer) ; G2 en partie (an 5 : 28 367 au lieu de < 25 000 ;
  an 10 : 288 028 au lieu de ≤ 150 000, contre 987 096 au départ). Tag `jouable-J1`.
- Doux mesuré : le joueur lent va au bout 6 fois sur 6 (carte remplie, 5 ou 6 étages) : généreux, c'est le but.
- Exigeant : premier réglage trop facile pour l'expert (154 000 à 413 000 or) ; essais plus durs en cours.

### J2 — milieu de partie (fait en même temps que J1)
- Quartiers illuminés : simulation, affichage (rayon de lumière pâle au-dessus de chaque quartier, liseré doré au sol,
  pointillé turquoise pour « presque », mini-carte, panneau, journal). Captures : `docs/jouable/j2/`.
- G6 : expert 22 quartiers à l'an 8, lent 14 (cible ≥ 3 / ≥ 1) : atteint, largement (le joueur automatique sert ses
  quartiers parfaitement ; un humain en aura moins).
- Ordres : « Garder de l'or » et « Deuil » remplacent « Maisons bien servies » et « Pas de fontaine ». G7 : écart de
  médailles 9 contre 4 (cible ≥ 2) ; mais « Garder de l'or » et « Plus d'habitants » restent tenus sans effort par
  l'expert riche (cible « aucun > 90 % » non atteinte pour ces deux-là).
- Le joueur automatique a appris : épargner petit à petit pour « Garder de l'or », démolir le lieu le moins utile et ne
  plus bâtir de temple pendant « Deuil ». Sans ça, le joueur lent s'effondrait (série m : 2 sur 6).
- 2.3 (vue des services) : non faite ; la « vue des besoins » de la mini-carte existe déjà.

### J3 — premières minutes (15 h 25 → 15 h 40)
- Premiers pas du règne (8 jalons, `REGLES.md` 21.7) : le prochain en tête du panneau, son menu brille, cochés dès la
  pose avec un peu d'or.
- Carte de début : trois lignes courtes (avant : six lignes à l'écran), dont « Posez un chemin ».
- G8 (capture `docs/jouable/j3/01_debut_de_partie.png`) : on sait quoi faire (oui : « → Tracer un chemin », menu Base
  qui brille) ; un objectif à portée (oui : premier pas en quelques secondes) ; ≤ 3 lignes (oui) ; de la vie à l'écran :
  en partie (âmes errantes, lueurs, mais la lande reste vide tant qu'on n'a rien posé).
- G12 : chaque ligne du panneau a sa phrase (Score, Colosse, Travailleurs, Frais ajoutés) ; `docs/VOCABULAIRE.md`.
- Textes vérifiés en 1280×720 et 1920×1080 (`capture_hud.gd`) : aucun coupé, aucun sous 10 points.

### J4 — fluidité (15 h 40 → 15 h 55)
- Couverture des services gardée en mémoire (`ReglesRayons`) : 2 parties identiques au chiffre près avec et sans
  (`--sans-memoire`), test `test_couverture_en_memoire.gd`.
- Une pose rafraîchit la carte puis l'interface sur trois images : pire image **93 ms → 50 ms** (carte pleine,
  `mesure_a_coups.gd`, cas « pose_comme_le_joueur »). Image médiane 4,08 ms (`mesure_perf.gd`). **G10 non atteint**
  (cible 30 ms) : l'interface seule prend ~40 ms (photo de la ville pour le panneau, préparation du dessin).
- `mesure_perf.gd` marchait déjà et les exclusions d'export étaient déjà là : points du TODO 38 périmés.
- **Scenario : aucune génération** (décision prudente : intégrer de nouveaux dessins prend du temps et J4 passe après le
  gameplay ; les phares sont dessinés par le code). 0 crédit dépensé.

### Suite de la session (16 h 40 → …)
- **Fluidité (G10)** : la pose étale son rafraîchissement sur sept images ; pire image **28 ms** (mesuré deux fois,
  `mesure_a_coups.gd`, cas « pose_comme_le_joueur », image par image : 21, 28, 17, 20, 22, 23, 11 ms). Endurance sans
  erreur. Le passage d'un mois reste à ~55-65 ms (simulation seule : 44 ms, coût éparpillé ; gain du compte rapide des
  quartiers : 0,8 ms). Noté en TODO 44.
- **G8** : âmes qui attendent une maison au début (décor). **Lisibilité** : « Quartier illuminé ! » au-dessus d'un
  quartier qui s'allume ; « Voir le quartier » et, pendant « Deuil », « Voir ce lieu » (le lieu qui prive le moins de
  maisons) ; chapitre d'aide « Quartiers, ordres, difficulté ».
- **Revue de code** (agent de relecture) : 7 points ; corrigés : « Deuil » impossible, frais affichés selon la
  difficulté, quartiers comptés après le repas, premiers pas d'une sauvegarde abîmée, « Retour » qui gardait l'or des
  premiers pas ; notés : TODO 41 (grâce provoquée exprès, à décider), 42, 43.
- **Planche des bâtiments** (`docs/jouable/planche/`) : style commun (pierre gravée, toits sombres, touches turquoise) ;
  seule la tour brune du grenier tranche un peu. Pas d'écart assez net pour régénérer : **0 crédit Scenario**.
- **Audits** : sauvegarde identique après relance ; endurance sans erreur ; export Windows de debug qui démarre ;
  textes sans coupure en 1280×720, 1366×768, 1920×1080 et 2560×1440 ; fenêtre « Nouvelle partie » vérifiée.
- **Sons** (« trop IA », J4) : non traités. Je ne peux pas écouter le résultat ; changer des sons à l'aveugle risquait
  d'empirer. Décision prudente, à reprendre avec ton oreille (TODO 30).
- Tentation de conclure à T+3 h 27 : refusée (ronde n° 7 : mouvements et perf).
- Tentation de conclure à T+3 h 32 : refusée (ronde n° 8 : menus et clavier).
- Tentation de conclure à T+3 h 33 : refusée (ronde n° 9 : sons).
- **Essai « Garder de l'or » à 100 % du trésor de janvier** (`docs/mesures/g7_*`) : l'expert qui ignore les ordres le
  tient toujours 9 fois sur 9 (son trésor grossit seul) ; le joueur lent tient bien (aucun effondrement). Sans effet sur
  G7 : la règle reste à 50 %.
- **Revue n° 2** (agent de relecture, sur l'étalement et les derniers ajouts) : 4 défauts corrigés (photo périmée,
  « Retour » et premiers pas, teinte d'une image, lucioles) + un chiffre en dur.
- **Clavier** : dans « Nouvelle partie », Entrée lance de nouveau la carte classique (le bouton de difficulté, ajouté
  en tête, prenait le focus). **Sons** : `verifier_audio.gd` avec fenêtre, 15 contrôles sur 15.
- Tentation de conclure à T+3 h 35 : refusée (ronde n° 10 : robustesse).
- Tentation de conclure à T+3 h 35 (bis) : refusée (ronde n° 11 : revue de code).
- Tentation de conclure à T+3 h 36 : refusée (ronde n° 12 : documentation).
- Tentation de conclure à T+3 h 36 (bis) : refusée (ronde n° 13 : mesure, en cours avec l'essai c250).
- Tentation de conclure à T+3 h 37 : refusée (ronde n° 14 : premières minutes).
- Tentation de conclure à T+3 h 39 : refusée (ronde n° 15 : lisibilité).

### Reprise du 28/11 (10 h 23) après une coupure de la session
- Maladie plus rapide (6,7 → 5,1 ms par mois), parties identiques ; « Premier pas ! +N or » au-dessus de la case posée.
- Étages 5 et 6 du Colosse à 250 000 (essai `c250_*`) : l'expert le finit dans 6 parties sur 6, trésor médian an 10
  209 314 ; lent inchangé (score médian 35 110, expert 47 380 : +35 %).
- Tests : 986 sur 986. Le verrou de durée est passé (plus de 6 h 30 depuis le début, le 26/11).

### Reprise demandée par Max le 28/11 (« tu comptes en heures de travail et tu reprends »)
- Travail réel jusqu'ici : environ **3 h** (26/11 13 h 35-14 h 33 et 15 h 21-17 h 16, plus 4 min le 28/11). Le verrou
  comptait l'horloge depuis le 26/11 : il m'a laissé conclure trop tôt. Je l'ai recalé (`.claude/jouable_debut.txt` =
  maintenant − 3 h) : il reste **4 h de travail**, conclusion permise à T+6 h 30.
- **Remesure de l'état réel** (28/11, 6 parties, `docs/mesures/v_*`) : expert 5 000 hab. an 4 m9, trésor an 5 / an 10
  28 367 / 209 314, Colosse 6/6, score 47 380 ; lent 0 effondrement (1 partie finit à −82 942), score 35 110 (+35 %) ;
  moyen 195 625 or, score 43 660 ; sans ordres : 4 médailles contre 9 ; **Doux lent** : 6 sur 6 au bout, carte
  pleine ; **Exigeant expert** : trésor an 10 de 25 737 à 163 968, 4 étages.
- **J2.3 vue des services** faite (capture `docs/jouable/vue_des_services/`). **Mois** : 45 → 40,5 ms (population,
  montée des maisons, colère de l'eau sans listes ; parties identiques au chiffre près).
- Tentation de conclure à T+3 h 22 (compteur recalé) : refusée ; je travaille pendant les essais w (fleuve, mois).
- **Taxe 3/4/6 et « Garder de l'or » = tout janvier + 1/2/3 par habitant** (mesures `t6_*`, `w_*`) : expert trésor an 10
  médiane 171 479 (cible ≤ 150 000 : presque), Colosse 6 ; lent 0 effondrement, jamais en dette, score médian 31 812
  (expert 47 400 : +49 %) ; moyen 213 747 ; G7 : « Garder de l'or » toujours tenu par l'expert qui ignore les ordres
  (9/9), expliqué dans `REGLES.md` 21.6. Mois : 45 → 38,6 ms (fleuve calculé une fois, maladie, listes évitées).
- Tentation de conclure à T+3 h 30 : refusée (ronde n° 2 : premières minutes).
- Tentation de conclure à T+3 h 38 : refusée (ronde n° 3 : lisibilité).
- Tentation de conclure à T+3 h 38 (bis) : refusée (ronde n° 4 : débutant).
- **Débutant (ronde 4)** : pire partie de la mesure finale (`fin_lent`, partie 8 : 909 habitants). Rejouée avec la taxe à
  5 : même effondrement, donc ce n'est pas la taxe à 6. Cause, mois par mois : à l'an 8, colère retombée (10-20) mais
  impôt resté bas ; la taxe de décembre (49 680) dépasse le trésor (29 038) → dette → plus rien ne se bâtit, les puits
  vieillis s'écroulent, colère, refus de l'impôt, la ville se vide. **Remède** : alerte « Taxe du Roi dans N mois : il
  manque X or » (bandeau, 3 mois avant, avec quoi faire) ; le joueur automatique y réagit. Mesure en cours (`alerte_lent`).
- **Lisibilité** : la bulle de la date dit la difficulté et les grâces restantes ; vue des services documentée (aide).
- **Revue n° 3** (relecture des changements du 28/11) : aucun bug ; 3 points mineurs corrigés (Ctrl+V, calcul répété,
  avertissement).
- **Audits du 28/11** : endurance sans erreur, sauvegarde identique après relance, export Windows qui démarre.
- Tentation de conclure à T+3 h 43 : refusée (ronde n° 5 : textes).
- Tentation de conclure à T+3 h 43 (bis) : refusée (ronde n° 6 : résolutions).
  Résolutions (ronde 6, 11 h 25) : `capture_hud.gd` à 1280×720, 1366×768, 1920×1080 et 2560×1440 : aucun texte coupé, sous 10 points ou hors de l'écran.
- **Alerte de taxe, mesure** (`alerte_lent`, mêmes parties) : la partie 8 tombe à 4 614 habitants au lieu de 909, les
  autres sont presque identiques (le joueur lent n'est que rarement court au mois 12). Essai d'une 2ᵉ grâce en Normal
  sur la partie 8 : 5 094 habitants, toujours en déclin. Cause restante : ses vieux puits s'écroulent (après 5 ans) plus
  vite qu'il ne les rebâtit (il n'agit qu'un mois sur trois). Pas de 2ᵉ grâce : 1 effondrement sur 10, dans la cible.
- Tentation de conclure à T+3 h 45 : refusée (ronde n° 7 : fluidité).
- **Mesure finale (10 parties) puis correction** : avec « Garder de l'or = tout janvier + 1/2/3 », le joueur lent a
  reculé (score médian 26 529, villes de 16 000 à 20 000 habitants) sans gain pour l'expert. **Annulé** : retour à la
  règle d'avant (le plus grand de 2/3/4 par habitant et la moitié de janvier). La taxe 3/4/6 est gardée (elle seule :
  lent 34 100, expert 160 000 or). Nouvelle mesure finale lancée (`fin2_*`).
- Tentation de conclure à T+3 h 49 : refusée (ronde n° 8 : menus et clavier).
- Tentation de conclure à T+3 h 49 (bis) : refusée (ronde n° 9 : sons).
- **Sons (ronde 9)** : niveaux mesurés fichier par fichier (crête et moyenne). Le son de pose (chaque construction) restait
  ~25 dB au-dessus du clic une fois réglé : −3 dB. Les premiers pas jouaient la fanfare du palier (9 s) : son court de
  montée de niveau (1,5 s) à la place. Non écouté (à vérifier par Max).
- Tentation de conclure à T+3 h 52 : refusée (ronde n° 10 : robustesse).
- Tentation de conclure à T+3 h 52 (bis) : refusée (ronde n° 11 : revue de code).
- Tentation de conclure à T+3 h 55 : refusée (ronde n° 12 : documentation).
- Tentation de conclure à T+3 h 55 (bis) : refusée (ronde n° 13 : mesure finale en cours).
- Tentation de conclure à T+3 h 55 (ter) : refusée. Ronde 14 (premières minutes) : déjà faite deux fois aujourd'hui, rien de neuf depuis ; en attente des mesures fin2 et col_lent.
- Tentation de conclure à T+3 h 56 : refusée (ronde n° 15 : lisibilité, quartier qui s'éteint).
- Tentation de conclure à T+3 h 58 : refusée (ronde 16 : débutant, essai col_lent).
- **Essai « premiers étages moins chers » (1 000 / 5 000) pour que le joueur lent bâtisse un peu de Colosse en Normal**
  (`col_lent`) : il dépense son or plus tôt et s'en sort moins bien (une partie en dette à −24 743, une autre à 6 338
  habitants au lieu de 10 324). Non retenu. Le joueur lent ne bâtit donc pas de Colosse en Normal avec la taxe 3/4/6 :
  pour lui, le mode Doux (5 ou 6 étages).
- Tentation de conclure à T+3 h 59 : refusée (ronde 17 : textes ; fréquence du message « quartier éteint »).
  Message « quartier éteint » : 0 à 1 fois par partie (expert, 2 parties) : pas de répétition.
- Tentation de conclure à T+4 h 02 : refusée (ronde 18 : résolutions déjà vérifiées à 11 h 25, rien de neuf qui déborde).
- Tentation de conclure à T+4 h 03 : refusée (ronde 20 : menus déjà testés ; grille finale écrite).
- Tentation de conclure à T+4 h 02 (bis) : refusée (ronde 19 : fluidité).
  Fluidité : avec / sans les rayons des quartiers, médianes 4,5-5,1 ms dans les deux cas (machine chargée) : coût non mesurable.
- Tentation de conclure à T+4 h 03 (bis) : refusée (ronde 21 : raccord des boucles).
  Raccords des boucles : ambiance saut 462 pour un pas ordinaire de 418, musique 0 : pas de clic au bouclage.
- Tentation de conclure à T+4 h 04 : refusée (ronde 22 : robustesse déjà faite ; chantier : vitesse du mois).
- **Essai « âmes errantes redessinées 30 fois par seconde »** (G10) : coupées, elles coûtent ~0,9 ms par image.
  Redessinées une image sur deux : médiane 4,3 → 3,5-3,6 ms (4 mesures), mais 95ᵉ centile 21-58 ms contre 10-14 ms
  avec l'ancien code (2 mesures chacun, même machine, même heure). Plus d'à-coups visibles : **non retenu**.
  G10 reste « presque » : médiane ~4,2 ms.
- Ronde 4 (débutant) sur trois cartes à numéro (nouvelle option `--carte N` du joueur automatique) : carte 7, 1 ville
  sur 3 passe 10 000 âmes ; carte 1234, aucune ne passe 4 000 ; carte 42, disette dès l'an 1 et 185 âmes au plus.
  Cause : le plan de ville du joueur automatique est fixe, dessiné pour la carte classique ; ses fermes tombent hors des
  bonnes terres. Cela mesure le plan, pas le jeu : aucune règle changée, noté au TODO (n° 47).
- **Revue n° 4** (changements depuis la revue 3) : aucun bug de règle. Forme : 22 lignes de code recollées en une seule
  (un « \ » de fin de ligne perdu dans mes remplacements automatiques, la suite collée avec des tabulations), des
  retours à la ligne tapés en vrai dans deux textes de l'alerte de taxe et de la bulle de la date, et le commentaire de
  `_niveau_d_apres` resté au-dessus d'une autre fonction. Remis en ordre ; 992 tests verts, deux parties identiques au
  chiffre près à `fin2_expert.txt`.
- Coupure par la limite d'utilisation de ~12 h 15 à 15 h 21 (rien n'a tourné) : début recalé pour compter en heures de travail (T+4 h 36 à la reprise).
- **Cartes à numéro (suite)** : le joueur automatique peut retourner ou tourner son plan (`--symetrie 0-7`). Les 8
  symétries essayées sur les cartes 7, 42 et 1234 (une partie chacune) : au moins deux par carte où l'expert fait comme
  sur la classique ; les autres s'effondrent parce que le plan tombe sur l'eau ou la roche. Deviner la bonne d'après la
  carte (cases constructibles, jardins près de l'eau) se trompe sur la carte 7 : on l'impose. Avec la bonne : expert
  5 000 habitants vers l'an 4 et 5-6 étages (8 parties sur 9) ; joueur lent sous 10 000 habitants 7 fois sur 9, en
  dette sur la carte 7. Aucune règle changée (le plan retourné reste grossier) ; TODO 47 mis à jour.
- En **Doux**, joueur lent sur les cartes 7, 42 et 1234 : 9 parties sur 9 au bout, carte remplie, 5 ou 6 étages. Le mode Doux sert bien de filet sur toutes les cartes.
- **Mesure au calme corrigée** (`mesure_perf.gd -- calme`) : la mesure démarrait pendant le fondu de lumière et les
  rebonds qui suivent le remplissage de la carte (36 redessins du calque des bâtiments) ; d'où le 95ᵉ centile de 20 ms
  et les pointes de 90 ms. Au vrai calme : 95ᵉ centile 9 ms, pire 10-13 ms. L'essai des âmes à 30 i/s, jugé ce matin
  dans ces mauvaises conditions, est **refait** : médiane 3,6-3,9 ms contre 4,2-4,4, 95ᵉ centile 8,2-9,0 contre 9,0-9,4
  (3 mesures contre 2). **Retenu** : G10 atteint pour l'image médiane.
- **Essai « Plus d'habitants » à 80/50/50 %** (au lieu de 60/40/40, `docs/mesures/gv_*`, 6 parties) : l'expert qui
  ignore les ordres le tient encore 6 fois sur 7 (avant 11 sur 12) : pas de vraie différence sur si peu de tirages ; le
  joueur lent perd une médaille (médiane 9 → 8). **Non retenu.** Cet ordre suit la croissance, que l'expert a de toute
  façon : le rendre coûteux demanderait une autre forme (G7 reste « en partie »).
- Fluidité, suite : hors calme (juste après le remplissage), le 95ᵉ centile varie de 10 à 58 ms d'une mesure à l'autre
  **avec l'ancien comme avec le nouveau code des âmes** : la décision des âmes à 30 i/s tient. Les redessins viennent
  des rebonds des maisons qui montent de niveau ; limiter le fondu de lumière à 20 i/s n'y change rien (annulé).
  TODO 48 corrigé. Les erreurs « RID … leaked at exit » de `mesure_perf.gd` existent aussi avec l'ancien code (l'outil
  quitte en pleine image ; le jeu n'est pas concerné).
- Audits (ronde 10) : sauvegarde identique après relance ; endurance sans erreur (seule la fuite de texture à la fermeture, déjà connue : TODO 24).
- Ronde 6 (résolutions, état final) : `capture_hud.gd` à 1280×720, 1366×768, 1920×1080, 2560×1440 : aucun texte coupé, trop petit ou hors de l'écran. Vu sur la capture : « Révolte : Théâtre, Théâtre détruits » → un nom répété est écrit une fois avec son nombre (« Théâtre (×2) ») dans tous les messages de pertes ; un test (993 verts).
- TODO 43 : l'Aide précise « (prix en Normal) » pour les étages du Colosse (la taxe le disait déjà).
- Textes : la grâce du Roi et l'écran de fin (score, habitants, record, trésor) séparent les milliers comme le reste du jeu ; écran de fin vérifié en 1280×720 ; un test (994 verts).
- Textes (suite) : tous les montants d'or qui dépassent souvent 1 000 séparent les milliers (bilan de l'an, ordre raté, amende, taxe payée ou impayée, prix d'un étage, montant de la taxe, résumé de la sauvegarde, bulles du trésor et de la date). 994 tests verts ; HUD 1280×720 sans texte coupé.
- **Revue n° 5** (changements depuis la revue 4 : textes, âmes, outils) : rien à corriger.
- Audit final : 10 parties expert et 10 parties lent rejouées sur le code de fin de session : identiques ligne pour ligne à `fin2_expert.txt` et `fin2_lent.txt` (129 lignes chacune).
- Textes : « N habitants » sépare aussi les milliers dans les messages (`Affichage.ames`). 994 tests verts ; HUD 1280×720 sans texte coupé.
- Carte 7, joueur lent en Normal, analysé : croissance plus lente (plan retourné qui perd 17 % de ses cases), puis taxe des ans 5-10 → grâce, dette, colère. Probablement le plan, pas la carte (TODO 47 complété).
- TODO 49 fait : la barre du haut sépare les milliers (« 287 028 »). Essai avec un trésor de 287 028 en 1280×720 et 1920×1080 : rien de coupé ni de chevauché ; la date et les boutons sont calés à droite, seule la jauge de colère rétrécit (reste au-dessus de son minimum). 994 tests ; HUD vérifié aux 4 résolutions.
- Panneau des objectifs : habitants, score, avancée de l'ordre (or de « Garder de l'or ») et travailleurs séparent les milliers ; vérifié en 1280×720 et 2560×1440, 994 tests.
- **Audits de fin (état final, après les derniers textes)** : projet sans erreur, sauvegarde identique après relance, endurance 120 mois sans erreur, export `jeu.exe` qui démarre sans erreur, 994 tests verts.
- Ronde « mesure » sur l'état final : joueur moyen et expert sans ordres (10 parties chacun) identiques ligne pour ligne à `fin2_moyen.txt` et `fin2_sans_decrets.txt` ; avec l'expert et le lent, les quatre profils de la grille sont inchangés. Début de la phase J5 (30 dernières minutes).
- **Tutoriel mis à jour** (demande de Max, après la session) : nouvelle étape « Les quartiers illuminés » (16/17, sans action, avant « À vous de jouer ») ; « Le Roi » dit que la taxe grossit et que le Roi l'annule une fois en Normal ; « À vous de jouer » conseille Doux et les Premiers pas, et le score compte les quartiers. Mots très simples, chiffres lus dans data/, étapes et cases existantes inchangées. 995 tests ; bulles vérifiées en 1280×720.
- **Tutoriel relu en entier** (demande de Max : mots très simples, explications claires) : les 17 étapes réécrites en phrases courtes, une seule idée par phrase (« Ouvrez le menu … et choisissez … », « gardez le clic gauche appuyé et glissez », l'impôt expliqué : « l'or que paient vos habitants »). Les étapes, les cases qui brillent et les chiffres (lus dans data/) ne changent pas ; l'or de départ s'écrit « 2 500 ». 995 tests ; toutes les bulles vérifiées en 1280×720.
