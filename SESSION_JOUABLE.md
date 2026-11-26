# SESSION_JOUABLE.md — 7 heures : le jeu devient jouable et donne envie de jouer

> Écrit le 2026-11-26 pour une session Claude Code qui travaille **seule pendant 7 heures**.
> Max est absent : personne ne répond aux questions. Tout ce qu'il faut décider est décidé ici
> ou à toi de trancher (voir §3). Réponds toujours en français simple (Max est débutant).
> À lire d'abord (dans cet ordre) : ce fichier en entier, `GAME_DESIGN_NUIT_4.md`, `THEME_MORTS.md`,
> `STYLE.md`, `REGLES.md` (sections 4, 5, 10, 14, 15, 17, 18, 20), `TODO.md` (points 12, 16, 26, 35, 38),
> `PRET_POUR_LE_TEST.md`, `docs/HUD.md`.

## 0. Le verdict (à prendre au sérieux)

Max veut que le jeu **change de dimension** : qu'il devienne vraiment **jouable** et **donne envie de jouer**,
dans le gameplay **et** à l'écran. Il n'est pas développeur : il juge ce qu'il ressent. Un audit complet a été fait
le 2026-11-26 (lecture du dépôt, captures, et **trois séries de mesures** avec les joueurs automatiques, voir §0.2).

### 0.1 Ce qui ne va pas (du plus grave au moins grave)
1. **Un bon joueur casse le jeu.** Le joueur automatique « prudent » atteint 5 000 âmes à l'an 4-5, 24 000 âmes à l'an 6
   (la carte est pleine), et finit l'an 10 avec **près d'un million d'oboles** (le Colosse entier coûte 94 500). L'argent
   ne sert plus à rien dès l'an 5 : aucune décision n'a de coût.
2. **Le milieu de partie (an 5 à 10) est plat.** La carte est pleine, il ne reste qu'à attendre le décret de l'année.
   Les 4 premières années sont le vrai jeu ; les 6 suivantes sont du remplissage.
3. **Pas de décision d'espace.** Tous les bâtiments font 1 case : la ville finale est un tapis régulier. Personne ne
   peut « rater » un quartier ni être fier d'en avoir réussi un. (Les grands bâtiments 2×2 sont **hors de cette
   session**, Max l'a décidé : ne les commence pas.)
4. **Le débutant est maltraité.** Le premier testeur a trouvé le jeu trop dur, s'est senti bloqué, et a trouvé les
   termes trop compliqués. Le joueur automatique lent s'effondre dans 1 partie sur 2. Le blocage faute de travailleurs
   (`TODO.md` 12) existe encore. Max, lui, trouve que « on finit le jeu trop facilement » : **les deux sont vrais**,
   il manque une vraie courbe de difficulté, pas un seul réglage.
5. **Les premières minutes sont vides** : une lande sombre, un paragraphe de texte, le temps à l'arrêt. Le premier
   objectif (1 500 âmes) est à 3 ans de jeu : rien d'intermédiaire ne récompense le début.
6. **Des décrets gratuits** : « Ville vivante » est tenu 11 fois sur 11 sans effort ; « Grande ville » est gratuit pour
   un bon joueur et impossible pour un lent (`TODO.md` 16).
7. **Ressenti** : chaque action fige le jeu ~75 ms sur carte pleine (`TODO.md` 38) ; cohérence des bâtiments notée 7/10
   par le testeur ; sons « trop IA » ; vocabulaire jugé compliqué.

### 0.2 Mesures de départ (Godot 4.7.1, 2026-11-26, branche `termes-simples`, commit `38b260f`)
**Tests : 923 sur 923 passent** (58 fichiers, 132 s). Le projet s'ouvre sans erreur.

| Profil du joueur automatique | Résultat mesuré |
|---|---|
| **Expert** (`simuler_partie_prudente.gd`, 1 mois sur 1, 0 % gaspillé, décrets joués) | 2 parties : 5 000 âmes à an 4 m4 et an 5 m1 ; pic 24 060 âmes ; **trésor an 10 : 988 531 et 892 683** |
| Expert, trajectoire détaillée (partie 1) | âmes : an1 640 · an2 1 555 · an3 3 282 · an4 9 013 · an5 21 575 · an6 24 060 ; trésor : an4 8 562 · **an5 63 703** · an6 217 642 · an9 783 107 |
| **Lent** (`--rythme 3 --gaspillage 30`) | 2 parties : (a) pic 18 952 puis **effondrement** : an 10 = 8 685 âmes, trésor −12 755, mécontentement 60 dès l'an 7-8 ; (b) 5 000 âmes à an 7 m7, 24 060 âmes à l'an 10, trésor 84 807 |
| `outils/simuler_partie.gd` (le « simple ») | **cassé** (`TODO.md` 35) : ne t'en sers PAS pour équilibrer |

Cause racine de l'argent qui déborde (relue dans `data/` et `REGLES.md`) : revenu **1 oboles par âme et par mois**
(`DonneesEconomie.IMPOT_PAR_HABITANT`) ; dépenses : entretien ≈ 2 % du prix par bâtiment et par mois (~3 en moyenne),
sacrifice au Roi 3 par âme **par an**, Colosse 94 500 en tout. À 24 000 âmes : ≈ +24 000 par mois de revenu pour ≈ 9 000
de dépenses.

### 0.3 Ce qui est bien et qu'il ne faut PAS casser
La boucle services → montée des habitations → impôt (lisible) ; **la lumière qui montre la santé de la ville** (un
quartier servi brille, un oublié s'éteint : c'est le meilleur atout visuel) ; l'audit du Roi (idée distinctive, colle au
métier de Max : comptable) ; le rythme des imprévus ; la mise au repos (REGLES §20) ; le **tutoriel** (validé : il tient
19 parties sur 20) ; l'architecture (`sim/` pur, tests) ; la fin à l'an 10 avec score et Colosse.

## 1. Autorisation, règles et limites

Max a validé ce plan à l'avance, y compris : **tu choisis toi-même les nouveaux chiffres de règles**, en les mesurant,
et tu les marques « *à relire* » (comme les nuits précédentes). Ses réponses du 2026-11-26 :
- changements de règles : **oui**, par toi, mesurés, annulables ;
- grands bâtiments 2×2 : **non** (plus tard) ;
- images Scenario : **jusqu'à 150 crédits** au total pour la session (§6) ;
- livraison : branche `jouable`, tu ne touches ni `main` ni aucune autre branche.

**Pour cette session uniquement**, ce document remplace :
- règle 1 de `CLAUDE.md` (une seule tâche) → tu enchaînes J0 à J5 ;
- règle 3 (plan d'abord, attendre la validation) → le plan est ce document ;
- règle 4 (n'invente aucune valeur ni mécanique) → tu peux **choisir des valeurs** et créer **les mécaniques listées
  en §4 uniquement**, chacune écrite dans `REGLES.md` (nouvelle section 21) avec sa mesure ;
- règle 10 (session d'ajustement : seulement `REGLES.md` et `data/`) → ici tu touches aussi `sim/`, `game/`, `assets/`,
  `outils/`, la documentation et les tests ;
- **règle 14 (nouvelle)** : ajoute-la à `CLAUDE.md` dès J0, avec ce texte : « *Session « jouable » (2026-11-26) :
  exception décrite dans `SESSION_JOUABLE.md`. Elle peut changer des chiffres et ajouter les mécaniques listées au §4
  de ce fichier, dans `sim/`, `data/`, `game/`, `REGLES.md` (section 21) ; tout changement de règle est mesuré, testé et
  noté « à relire ». Jamais les grands bâtiments 2×2, jamais `main`.* »

**Les autres règles restent en vigueur**, en particulier :
- **Règle n°1 d'architecture** : `sim/` sans affichage, `game/` sans règle de jeu, **aucun chiffre de jeu en dur hors
  `data/`**. `test_architecture.gd` doit rester vert. (Exemple : l'état « allumée » d'une habitation est calculé dans
  `game/carte_de_lumiere.gd` ; pour qu'il serve à une règle, il doit **descendre dans `sim/`** et `game/` le lira.)
- **Règle 5** : aucune dépendance, aucun addon, aucune police téléchargée.
- **Règle 6** : tests GUT pour tout ce qui touche `sim/`.
- **Règle 7** : PC, 16:9, tout au clic, le survol informe seulement. Vérifie aussi 1280×720.
- **Règle 8** : aucun nom, image ou son issu d'un autre jeu. Les mots viennent de `THEME_MORTS.md` ; tout mot nouveau
  est le plus simple possible et noté dans le journal (« Termes ajoutés »).
- Pas de `curl`, `wget`, requête écrite à la main. Aucune clé affichée, écrite ou commitée.
- **Compatibilité des sauvegardes** : une ancienne sauvegarde doit toujours se charger (nouvelle clé = valeur par
  défaut ; ajoute un test). Ne touche JAMAIS à la vraie sauvegarde ni au vrai record du joueur : les outils tournent
  avec `SceneJeu.sauvegarde_active = false` et un dossier `APPDATA` temporaire (`TODO.md` 34).
- Le **tutoriel** est validé : ne change pas ses étapes ni ses cases (`DonneesTuto`). Si une règle nouvelle le casse,
  `test_tuto.gd` te le dira : adapte la règle, pas le tuto.

### Le temps : tu as 7 heures, utilise-les
- **Dès le début**, lance `date` et note l'heure dans `JOURNAL_JOUABLE.md` (« Début »). Relance `date` avant chaque
  phase et au moins toutes les 30 minutes.
- **Ne conclus jamais avant T+6 h 30**, que tout soit fini ou non. Un verrou technique (`.claude/hooks/session_jouable.py`)
  vérifie l'heure quand tu essaies de t'arrêter et te renvoie du travail : ce n'est pas une erreur, c'est l'ordre de
  continuer. Ne le contourne pas, ne le modifie pas.
- Sortie anticipée, seulement après T+5 h 00, avec une ligne `PEAUFINAGE ÉPUISÉ` + preuves dans le journal (la ronde du
  §8 faite deux fois en entier sans rien trouver, grille de jouabilité §5 atteinte, phase J5 terminée). Une impression
  de « j'ai fini » n'est pas une preuve.
- **Les 30 dernières minutes** : phase J5 uniquement. Rien de nouveau.
- **Un changement = un commit.** Si une mesure de la grille (§5) ou les tests empirent, `git revert` et note-le.
  Une idée hors périmètre → `TODO.md`.

## 2. Méthode : mesurer, changer, remesurer

Tu n'as pas d'humain pour jouer. Tes yeux sont : les joueurs automatiques, les captures (`outils/capture_*.gd`,
`capture_test_5s.gd`), les tests et la grille du §5. **Chaque changement de règle suit la boucle** : (1) hypothèse écrite
dans le journal, (2) changement dans `data/` ou `sim/`, (3) mesure avant/après avec le même joueur, (4) tableau dans
`REGLES.md` §21, (5) commit. Lance **3 à 4 simulations en parallèle** (processus séparés, sortie dans des fichiers
`/tmp` ou `docs/mesures/`), pas plus. Une partie du joueur prudent dure ~2-3 minutes. Pour un réglage, 6 parties par
profil suffisent ; 10 pour la mesure finale.

Commandes (depuis `godot/`, `$G` = `C:\Godot\Godot_v4.7.1-stable_win64_console.exe`) :
- Tests : `$G --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`
- Expert : `$G --headless -s outils/simuler_partie_prudente.gd -- --parties 6 --detail`
- Lent : `… -- --parties 6 --detail --rythme 3 --gaspillage 30`
- Sans décrets : `… -- --parties 6 --sans-decrets`
- Sauvegarde : `APPDATA=<dossier-temporaire> $G -s outils/verifier_sauvegarde.gd`

**Le joueur automatique doit apprendre chaque nouvelle mécanique** (quartiers, nouveaux caprices, difficulté), sinon il
la mesure comme un échec. Mets à jour `simuler_partie_prudente.gd` et garde un test qu'il fonctionne.
Si tu veux un 3ᵉ profil (« humain moyen » : rythme 2, gaspillage 15 %), crée-le : il est plus représentatif que les deux
extrêmes.

## 3. Quand personne ne répond
1. **Ne pose aucune question.** Prends l'option la plus prudente et facile à défaire, note-la dans le journal
   (« Décisions prises sans Max (à relire) »).
2. Les valeurs de règles sont à toi (§1) : choisis celles qui atteignent la grille du §5 avec le moins de changement.
3. Si une phase se bloque 30 minutes, note le blocage, passe à la suivante, reviens-y avant la fin.
4. Si un outil casse (Godot, Scenario) : fais tout le reste, note la raison.
5. Ne laisse **jamais** la branche dans un état où les tests échouent : commit seulement sur du vert. Pousse
   `jouable` à la fin de chaque phase (`git push origin jouable`).

## 4. Les phases

Ordre de priorité si le temps manque : **on sacrifie J4 puis J3, jamais J1 ni J2** (le cœur est le gameplay).

### J0 — Constat et plan (T+0 h 00 → 0 h 45)
1. `date`. Vérifie la branche de départ : `git log -1` doit montrer `38b260f` (« Audit du tuto… ») ou plus récent sur
   `termes-simples`. **`main` est l'ancien jeu romain : n'y travaille pas.** `git switch -c jouable`.
2. Ajoute la règle 14 à `CLAUDE.md` (texte au §1). Crée `JOURNAL_JOUABLE.md` (modèle au §9). Premier commit de la
   branche : ces fichiers **plus** `SESSION_JOUABLE.md`, `.claude/settings.json` et `.claude/hooks/session_jouable.py`
   (déposés par Max juste avant le lancement, encore non suivis par git).
3. Inventaire de tous tes skills, agents et outils ; utilise ceux qui servent (planification, revue de code, design
   d'interface) et note lesquels et pourquoi.
4. **Remesure la base** (§0.2) : tests, expert, lent. Confirme ou corrige les chiffres du §0.2 dans le journal.
   Fais les captures de départ (`docs/jouable/avant/`) : écran titre, début de partie vide, ville à 1 500 âmes, ville
   pleine, une alerte, l'écran de fin.
5. Écris `DESIGN_JOUABLE.md` : l'expérience visée en 3 mots, **le moment fort de chaque tranche de la partie** (min 0-5,
   an 1-4, an 5-10) et comment chaque mécanique du §4 le produit. Réfléchis longuement avant de coder, compare des
   options, écris tes raisons. Tag `jouable-J0`.

### J1 — L'argent et la difficulté comptent (T+0 h 45 → 2 h 15) — *priorité n°1*
But : **un joueur qui joue bien est récompensé, jamais écrasé de richesse ; un débutant a un filet de sécurité.**
L'argent doit se **sentir** à chaque tranche de la partie. Cibles chiffrées au §5 (G1 à G5).
- **Leviers autorisés (valeurs de `data/`, mécaniques existantes)** : sacrifice par âme qui **monte avec les années**,
  coût des étages du Colosse, entretien des bâtiments, taux d'impôt (`bas/normal/haut`), pénalités de décret raté,
  prix de bâtiments. **Une seule** nouvelle formule est permise si les chiffres seuls ne suffisent pas (par exemple un
  entretien qui grandit avec la taille de la ville) : écris pourquoi.
- **Filet du débutant** (obligatoire) : le joueur lent ne doit plus s'effondrer 1 fois sur 2. Cherche **pourquoi**
  il s'effondre (journal détaillé de la partie perdue : famine ? contagion d'oubli, `TODO.md` 26 ? dette ? tribut ?),
  traite la cause. Idées : relâcher une pénalité en début de partie, un secours unique (par exemple « le Passeur
  efface une dette, une fois par règne »), une meilleure alerte avant la dette, un décret raté moins coûteux quand la
  ville est fragile. Le blocage faute de travailleurs (`TODO.md` 12) doit être signalé **avec le nom du bâtiment à
  mettre au repos** ; vérifie que le bandeau le dit.
- **Trois difficultés** (idée D de `GAME_DESIGN_NUIT_4.md`, §4) : *Doux / Normal / Exigeant*, choisies au lancement
  d'une nouvelle partie. Chacune = des multiplicateurs lus dans `data/` (trésor de départ, sacrifice, fréquence des
  imprévus). *Normal* = la partie telle que tu l'auras équilibrée ; *Doux* doit faire gagner le joueur lent 5 fois sur
  6 ; *Exigeant* doit faire perdre ou frôler la dette au joueur **expert** au moins 1 fois sur 3. Le meilleur score est
  gardé **par difficulté**. Affichée dans l'écran de fin. Si tu manques de temps, fais seulement *Doux* et *Normal*.
- Mets à jour les tests qui figent d'anciens chiffres (dont `test_parite_typescript.gd` : il compare 24 mois à l'ancienne
  version ; si tes changements le font échouer **volontairement**, remplace-le par un test de non-régression sur les
  nouveaux chiffres et explique-le dans le journal). Mets à jour `REGLES.md` §21 et la section 3 / 10 concernées.
- **Porte J1** : G1 à G5 atteints, ou tableau honnête des cibles manquées avec ce que tu as essayé. Tag `jouable-J1`.

### J2 — Un milieu de partie qui oblige à choisir (T+2 h 15 → 3 h 45)
**2.1 Les quartiers illuminés** (idée B de `GAME_DESIGN_NUIT_4.md`) — *la* mécanique de ce milieu de partie.
- Un **quartier illuminé** = un bloc de cases (proposition : 5×5, à ajuster par mesure) dont au moins ~80 % sont des
  habitations **allumées** (≥ `SERVICES_POUR_UNE_MAISON_ALLUMEE` services en marche) et dont aucune n'est en famine.
  Le calcul vit dans **`sim/`** (descends l'état « allumée » depuis `game/carte_de_lumiere.gd`, qui le lira ensuite),
  est **déterministe** (blocs comptés sans recouvrement, parcours dans l'ordre de lecture de la carte) et testé.
- Récompense (choisis et mesure) : bonus d'impôt sur les habitations du quartier **et** points de score à la fin.
  Le score actuel (`REGLES.md` 17.5) gagne un terme : documente la nouvelle formule ; les anciens records restent lisibles.
- À l'écran : le quartier **s'illumine visiblement** (liseré ou halo doré, mini-carte comprise), compteur « Quartiers
  illuminés » dans le panneau d'objectifs, message du journal au premier, et un petit **monument** (un phare de quartier,
  décor sans règle) en son centre pour **casser le tapis régulier** (§4, J4). Une zone « presque illuminée » doit
  indiquer ce qui lui manque (« 2 habitations sans nourriture »).
- Le joueur automatique apprend à viser des quartiers. **Cible** : l'expert en bâtit ≥ 3 vers l'an 8 ; le lent ≥ 1.

**2.2 Des caprices qui coûtent** (idée C). Remplace « Ville vivante » (gratuit, `TODO.md` 16) et rends « Grande ville »
jouable pour un joueur lent. Écris au moins **deux** nouveaux caprices parmi : **la Dîme d'ombre** (finir l'année avec au
moins N oboles non dépensées, N grandit avec la ville : on doit renoncer à construire), **le Deuil** (démolir un bâtiment
de culture avant le mois 12 : choix douloureux), **la Procession** (un chemin continu du Passeur au pied du Colosse :
contrainte d'espace ; **seulement** si le temps le permet). Noms exacts : les plus simples, dans l'esprit de
`THEME_MORTS.md`, notés « Termes ajoutés ». Cible G7 (§5). Le joueur automatique doit les jouer.

**2.3 (si le temps le permet)** une **vue des services** : une touche et un bouton affichent, pour un service choisi
(oubli, offrandes, souvenir, veillées, purification, registres), les cases couvertes en teinte et les habitations
manquantes marquées. C'est ce qui permet à un débutant de comprendre *pourquoi* une habitation ne monte pas. Lecture
seule de `ReglesRayons.couverture_de_la_ville` : aucune règle dans `game/`.

**Porte J2** : G6 et G7 atteints, tests verts, simulation 10 ans lisible, captures du quartier illuminé. Tag `jouable-J2`.

### J3 — Les cinq premières minutes et la lisibilité (T+3 h 45 → 5 h 00)
But : **à la 60ᵉ seconde de vraie partie, le joueur voit quelque chose de vivant et sait quoi faire ensuite.**
- **Début de vraie partie** (hors tutoriel) : aujourd'hui, une lande vide et un paragraphe. Propose et teste, par le
  « test des 5 secondes » (`outils/capture_test_5s.gd`), une ouverture vivante : par exemple l'arrivée du Passeur et
  des premières âmes, une première habitation offerte qui s'allume, un cadrage de caméra sur la zone de départ. Tu peux
  changer ce que reçoit le joueur au départ (règle autorisée), à condition que ça marche sur **les cartes à numéro** et
  que le tutoriel reste intact.
- **Une échelle de petits objectifs** pour les années 1 à 3 (« Les premiers pas du règne ») : 6 à 8 jalons courts
  (première âme, première habitation allumée, premier marché, 100 âmes, première maison évoluée, premier quartier à moitié
  illuminé…), affichés dans le panneau d'objectifs, chacun avec une **petite récompense** (message, effet visuel,
  éventuellement quelques oboles : mesure pour ne pas casser J1). Le panneau doit toujours montrer **le prochain
  objectif atteignable**, pas seulement « Hameau des ombres : 1 500 ».
- **Vocabulaire** (retour du testeur : « termes trop compliqués ») : fais la liste des termes affichés dans le HUD, le
  panneau d'objectifs, les fiches et les menus ; pour chacun, une infobulle d'une phrase, et remplace les plus opaques par
  des mots plus simples **quand `THEME_MORTS.md` le permet**. Résultat dans `docs/VOCABULAIRE.md` (G12).
- **Premières impressions** : refais le test des 5 secondes sur l'écran titre, le début de partie, une ville à 1 500 âmes
  et une alerte ; décris-les comme quelqu'un qui n'a jamais vu le jeu ; corrige le plus faible. Texte à l'écran : jamais
  plus de 3 lignes d'un coup en début de partie.
- **Porte J3** : G8 et G12 atteints, tutoriel inchangé (`test_tuto.gd` vert). Tag `jouable-J3`.

### J4 — Visuel et fluidité (T+5 h 00 → 6 h 00)
- **Casser le tapis** (sans 2×2) : monuments de quartier (J2), teinte de sol par quartier illuminé, variation des
  silhouettes, petites ruelles décoratives, lanternes qui suivent la lumière. Tout dans `game/` et `assets/` : jamais de
  règle ici.
- **Cohérence des bâtiments** (le testeur : 7/10) : fais une planche de **tous** les bâtiments côte à côte, repère les
  4 à 8 moins cohérents (échelle, éclairage, épaisseur de contour, palette), régénère-les avec Scenario (§6) ou
  retouche-les par le code (`outils/preparer_*.py`), puis refais la planche.
- **Fluidité** (`TODO.md` 38) : chaque action fige ~75 ms sur carte pleine ; la couverture des services
  (`ReglesRayons.couverture_de_la_ville`) est recalculée 7 fois sans mémoire. Mets-la en cache (touche `sim/` : tests,
  **résultats de simulation identiques bit à bit** avant/après), répare `outils/mesure_perf.gd` (attend un calque `_sol`
  disparu), ajoute `addons/godot_ai/*` aux exclusions d'export Windows et Android. **Cible G10.**
- **Sons** (retour « trop IA ») : si Scenario ou une synthèse de code permet des sons plus naturels sans dépendance,
  essaie ; sinon réduis ce qui sonne le plus artificiel et note-le. Ne passe pas plus de 30 minutes dessus.
- **Porte J4** : G10 atteint, planche avant/après, verdict honnête « est-ce le même jeu ? ». Tag `jouable-J4`.

### J5 — Fin (T+6 h 30 → 7 h 00, *le verrou ne s'ouvre qu'à T+6 h 30*)
1. **Revue de code** : lance ton skill ou agent de revue sur `git diff termes-simples..jouable` ; corrige les vrais
   problèmes, le reste dans `TODO.md`.
2. **Audits** : tests (tous verts), `--headless --quit` sans erreur, `verifier_sauvegarde.gd`, `endurance.gd`,
   `mesure_perf.gd`, mesure finale **10 parties par profil** (expert, lent, moyen, sans décrets), export Windows de
   debug testé (`$G --headless --export-debug "Windows Desktop" ../builds/jeu.exe`).
3. **Documentation** : `REGLES.md` §21 (chaque règle changée : avant, après, mesure, « à relire »), `README.md`,
   `REPRISE.md`, `ROADMAP.md`, `CREDITS.md` (images Scenario), `TODO.md`, `docs/VOCABULAIRE.md`.
4. Dernier contrôle : tests, `git status` propre, `jouable` poussée.
5. **Synthèse en tête de `JOURNAL_JOUABLE.md`** (§9) avec la grille avant/après, l'heure de fin (`date`), les crédits,
   les décisions à relire, la checklist du matin. Stop.

## 5. Grille de jouabilité (ce qui décide si la session a réussi)

Mesures avec les joueurs automatiques, **6 parties minimum par ligne** (10 à la fin). « Départ » = §0.2.

| # | Critère | Départ | Cible |
|---|---|---|---|
| G1 | Expert : 5 000 âmes atteintes à | an 4 m4 – an 5 m1 | **an 6 ou plus tard** |
| G2 | Expert : trésor à la fin de l'an 5 / de l'an 10 | 63 703 / ~900 000 | **< 25 000 / entre 20 000 et 150 000** |
| G3 | Expert : jamais de dette, fin de l'an 10 atteinte | oui | **oui dans ≥ 5 parties sur 6** |
| G4 | Lent : effondrements (moins de 10 000 âmes à l'an 10) ; dette médiane à l'an 10 | 1 sur 2 ; −12 755 | **≤ 1 sur 6 ; dette > −2 000** |
| G5 | Écart de score expert / lent | non mesuré | **expert ≥ 20 % au-dessus** |
| G6 | Quartiers illuminés bâtis vers l'an 8 : expert / lent | n'existe pas | **≥ 3 / ≥ 1** |
| G7 | Décrets : écart de sceaux entre « joue les décrets » et « sans décrets » (expert) ; aucun caprice tenu à 100 % sans effort | 8 contre 5 ; « Ville vivante » 11/11 | **écart ≥ 2 ; aucun caprice > 90 % tenu en l'ignorant** |
| G8 | Test des 5 secondes, début de partie : on voit de la vie ; on sait quoi faire ; un objectif à portée ; ≤ 3 lignes de texte | non | **4 oui sur 4**, preuve par capture |
| G9 | Tests | 923 / 923 | **tous verts, ≥ 25 tests de plus** |
| G10 | Perf carte pleine : image médiane ; figeage par action | ~3,4 ms ; ~75 ms | **≤ 4 ms ; ≤ 30 ms**, simulation identique |
| G11 | Ancienne sauvegarde chargeable, `verifier_sauvegarde.gd` vert | oui | **oui** |
| G12 | Chaque terme du HUD a une infobulle simple | non | **oui**, liste dans `docs/VOCABULAIRE.md` |
| G13 | « Est-ce le même jeu ? » (avant/après côte à côte, décrit comme un inconnu) | — | verdict honnête dans le journal |

Si une cible est irréaliste, ne triche pas : écris la mesure réelle et pourquoi.

## 6. Images Scenario (budget : 150 crédits pour la session)

- Utilise le connecteur Scenario **s'il est disponible** dans ta session. Lis d'abord `BRIEF_SCENARIO.md` et
  `experimentation_visuelle/scenario/mission_nuit4/` (modèle, taille, `prompts.py`, `telecharger.py`) : réutilise le même
  modèle et le même gabarit pour rester cohérent (GPT Image 2.5 Flare, 1024², transparent, ~3 crédits l'image).
- **Avant toute génération**, relis le **solde réel** (outil `usage` du connecteur). Le registre de la nuit 4 donnait
  119 crédits dépensés sur 150 autorisés ; le solde actuel n'est pas connu. **Plafond effectif = min(150, solde − 100)** :
  ne descends jamais sous 100 crédits restants. Si le solde est trop bas, **aucune génération** : fais tout par code.
- Compteur après chaque lot dans `JOURNAL_JOUABLE.md` et un `REGISTRE.md` (comme la nuit 4). **Pas de génération en
  boucle sans compteur.** La limite de Scenario est de **2 tâches en parallèle** : attends les réponses et apparie-les
  par identifiant (l'incident de la nuit 4 vient d'un mauvais appariement).
- Priorités : (1) les bâtiments les moins cohérents (J4), (2) 2 ou 3 variantes de **monument de quartier** (J2/J4),
  (3) le décor de l'ouverture (J3) si nécessaire. Rien d'autre.
- Respecte `STYLE.md` (gravure, une seule couleur vive : le turquoise, règle D5). Aucune image qui évoque un autre jeu.

## 7. Garde-fous sur les changements de règles

- Chaque changement de `sim/` ou de `data/` : un commit, un test (ou la mise à jour d'un test), une ligne dans le
  journal et dans `REGLES.md` §21 (avant → après → mesure → « à relire »).
- **Déterminisme** : à graine égale, la simulation reste reproductible (`hasard.gd`). Une optimisation (cache) ne change
  aucun résultat : compare avec un fichier de référence généré **avant** (ex. 24 mois, hash de l'état) et un test.
- Les sauvegardes gardent leur version ; toute nouvelle donnée a une valeur par défaut. Test d'ancienne sauvegarde.
- Les valeurs « à relire » sont **annulables séparément** : un commit par règle, message clair.
- `main` et les autres branches ne bougent pas. Ne fusionne rien. Ne renomme pas le dépôt (Max le fera).

## 8. Ronde des détails (quand une phase finit en avance, et à chaque refus du verrou)

1. **Mesure** : relance expert / lent / moyen / sans décrets ; compare au §0.2 et au §5 ; note l'écart.
2. **Premières minutes** : refais les captures 0-60 s d'une vraie partie ; qu'est-ce qui est vide, flou, trop long ?
3. **Lisibilité** : pour chaque mécanique nouvelle, un joueur qui n'a rien lu comprend-il ce qui se passe ? (texte,
   couleur, son, mouvement).
4. **Débutant** : rejoue le joueur lent sur 3 cartes à numéro différentes ; où s'effondre-t-il ? Pourquoi ?
5. **Textes** : fautes, accords, mots de Rome oubliés, termes absents de `THEME_MORTS.md`, mots trop longs, vocabulaire
   simple (G12).
6. **Résolutions** : 1280×720, 1366×768, 1920×1080, 2560×1440 ; rien ne déborde ni ne se chevauche.
7. **Mouvements et perf** : saccades, pics de temps (`mesure_perf.gd`), carte pleine.
8. **Menus et clavier** : Entrée, Échap, focus visible, avec et sans sauvegarde, choix de difficulté.
9. **Sons** : niveaux relatifs, aucune coupure audible.
10. **Robustesse** : carte pleine, partie vide, sauvegarde absente ou abîmée, clic au bord d'un panneau,
    `endurance.gd`, `verifier_sauvegarde.gd`.
11. **Revue de ton propre diff** avec un œil neuf ; supprime le code mort ; commente en français simple.
12. **Documentation à jour** (`REGLES.md` §21, `REPRISE.md`, `ROADMAP.md`, `TODO.md`, `docs/VOCABULAIRE.md`).
À chaque refus du verrou, écris dans le journal : « Tentation de conclure à T+X : refusée, je fais : … ».

## 9. Modèle de `JOURNAL_JOUABLE.md`
```
# Journal de la session « jouable »

## Synthèse (à remplir à la fin)
- Début / fin / durée :
- Phases terminées : J0, J1, ...   Bloquées :
- Grille de jouabilité : tableau G1..G13, départ → arrivée
- Crédits Scenario : solde au départ / dépensés / solde final
- Skills / agents utilisés et pourquoi :
- Tests : N passent (départ : 923) ; perf ; endurance ; sauvegarde
- Branche : jouable (commits ...), tags jouable-J0 à J4
- Ce qui reste décevant à mon avis (honnête) :

## Décisions prises sans Max (à relire) — une ligne par règle changée : avant → après → mesure
## Termes ajoutés au vocabulaire (à relire)
## Checklist du matin pour Max
1. `git fetch` ; `git switch jouable` ; `git pull` ; ouvrir `godot/project.godot` et jouer 10 minutes en *Normal*,
   puis 10 minutes en *Doux*.
2. Regarder `docs/jouable/` (avant / après) et la grille de jouabilité ci-dessus.
3. Dire ce qui plaît / déplaît : on garde la phase (tag `jouable-J1`…) ou on revient en arrière.
4. Les valeurs de règles « à relire » : `REGLES.md` §21 (chaque ligne est un commit annulable).
5. Si tu aimes : fusionner `jouable` dans `main` (Max seulement), puis renommer le dépôt.

## Phases J0 ... J5 (une entrée par phase : fait, mesures, problèmes)
```
