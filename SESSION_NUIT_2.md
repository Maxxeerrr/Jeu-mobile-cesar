# SESSION_NUIT_2.md — Nuit 2 (7 heures) : rethème, images Scenario, intégration, peaufinage

> Écrit le 2026-11-06 pour une session Claude Code qui travaille **seule pendant 7 heures**
> (lancement prévu vers 23 h). Max dort : personne ne répond aux questions.
> Les noms, le style et le monde viennent de `THEME_MORTS.md`, `STYLE.md`,
> `PROMPTS_IMAGES.md`, `BRIEF_THEME_MORTS.md` et `BRIEF_SCENARIO.md`. Lis-les d'abord.

## 0. Autorisation et règles du mode autonome

Max a validé ce plan à l'avance. **Pour cette session uniquement**, ce document remplace
trois règles de `CLAUDE.md` :
- règle 1 (une seule tâche) → tu enchaînes les phases N0 à N5 ci-dessous, rien d'autre ;
- règle 3 (plan d'abord, attendre la validation) → le plan est celui-ci, tu le suis ;
- règle 11 / `BRIEF_THEME_MORTS.md` : le « plan à valider par Max » est **supprimé**, tu
  l'écris dans le journal et tu continues.

**Toutes les autres règles de `CLAUDE.md` restent en vigueur** : hors périmètre → `TODO.md`,
`REGLES.md` fait foi, aucun nom ni image d'un jeu existant, GDScript typé, explications
en français simple.

### Le temps : tu as 7 heures, utilise-les, mais sans casser
- **Dès le début**, lance `date` et note l'heure dans `JOURNAL_NUIT_2.md` (« Début »).
  Relance `date` avant chaque phase et au moins toutes les 30 minutes.
- **Ne conclus pas avant T+6 h 30**, sauf BLOQUÉ (voir plus bas). Si une phase finit en
  avance, **passe à la suivante, puis à la file de peaufinage (N4)** : elle est faite pour
  absorber tout le temps restant.
- **Les 30 dernières minutes (T+6 h 30 à T+7 h)** : phase N5 uniquement (vérification
  finale, synthèse, push). Rien de nouveau.
- **Peaufiner, ce n'est pas bricoler au hasard.** Une amélioration n'est permise que si
  elle répond à une **mesure ou à un défaut constaté** (capture, test, mesure d'emprise,
  texte qui déborde). Une idée sans défaut mesurable → une ligne dans `TODO.md`, pas de code.
  **Un défaut = un changement = un commit.** Si, après un changement, une mesure
  empire, annule (`git restore` / revert du dernier commit) et note-le.
- Si la file N4 est épuisée avant T+6 h 30, fais les **audits en lecture seule** (N4-i)
  et écris leurs résultats dans le journal. Ne crée pas de fonctionnalité pour « occuper » la nuit.

### Quand personne ne répond
1. **Ne pose aucune question.** Prends l'option la plus prudente et la plus facile à défaire,
   note-la dans `JOURNAL_NUIT_2.md` (« Décisions prises sans Max »).
2. **Trois essais maximum** par problème. Au-delà : annule les changements non commités de la
   phase, écris « BLOQUÉ » et la raison, puis **passe à la phase suivante qui n'en dépend
   pas** (par exemple T1 est indépendant des images). Ne fais jamais « BLOQUÉ → tout arrêter »
   avant T+6 h 30 s'il reste une phase possible.
3. **Un seul fil de travail** : pas de sous-agents en parallèle sur les mêmes fichiers.
4. **Si ton contexte est compacté** : relis ce fichier et `JOURNAL_NUIT_2.md` avant de continuer.
   Le journal fait foi pour savoir où tu en es.

### Garde-fous (interdits)
- Travailler, committer ou pousser sur `main`. `push --force`, `reset --hard`, `clean`, `rm -rf`.
- Modifier `godot/sim/` **autrement que des textes de messages** (T1), `godot/data/` autrement
  que les noms affichés (T1), `REGLES.md` autrement que le vocabulaire (T1), `godot/addons/`.
- Changer un chiffre de jeu, une règle, un identifiant interne, une clé de sauvegarde.
- Modifier `godot/tests/` sauf : (a) un mot affiché attendu (T1), (b) les tests d'images
  qui exigent du 32×32 (N3), (c) de **nouveaux** tests. Jamais pour « faire passer » un test
  qui détecte une vraie régression. Chaque cas est noté dans le journal.
- Ajouter une dépendance, un addon, un module. (Pillow de Python est déjà utilisé par
  `traiter_sprites.py` ; s'il manque, **ne l'installe pas** : saute l'étape qui en dépend et note-le.)
- **Appeler le réseau autrement que par `godot/outils/scenario_generer.py`** (pas de curl,
  pas de wget, pas de requête écrite à la main). **Ne jamais afficher, écrire ou commiter
  une clé** : elles sont dans les variables d'environnement `SCENARIO_API_KEY` et
  `SCENARIO_API_SECRET`, que seul le script lit.
- Toucher à l'export Android existant. Supprimer un fichier, sauf un fichier d'essai créé cette nuit.

### Argent : plafond unique de la nuit
- **70 images et 600 crédits au maximum pour toute la nuit**, tous appels réunis. Passe
  toujours `--plafond-images 70 --plafond-cu 600` au script (le compteur est dans
  `assets_ia/registre_scenario.json`). Le script refuse seul de dépasser.
- **Étape de calibrage obligatoire** : la première image générée donne le coût réel. Si le
  script affiche « coût non fourni par l'API », considère **10 crédits par image** (pire cas)
  et ne dépasse donc pas 60 images. **Si le coût réel dépasse 10 crédits par image : arrête
  les phases d'images (N2, N4-a) et continue avec le reste.**
- **Maximum 3 essais par objet** au total (tour 4 et production réunis, repasses comprises).
- Qualité **low**, 1024×1024, fond transparent : **ne jamais changer** ces réglages.
- À **80 %** du plafond (56 images ou 480 crédits) : plus de nouvelle image, sauf une seule
  repasse pour un objet inutilisable. Note l'état dans le journal.

### Branches
- **T1 (rethème) sur `pc`** : commit(s) puis `git push origin pc`.
- **Tout le reste (images, intégration, sol, peaufinage) sur `pc-gravure`**, créée à partir de
  `pc` **après** le commit de T1 : `git switch -c pc-gravure`, puis `git push -u origin pc-gravure`.
  Max n'a pas encore validé le style : **rien d'image ne va sur `pc`**. Au matin, il juge
  `pc-gravure` et décide de la fusion.

### Avant chaque commit (obligatoire)
1. Tests GUT (depuis `godot/`) : `$G --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`.
   **Tout doit passer** (référence : 384 tests au départ, plus ceux ajoutés).
2. `$G --headless --quit` sans erreur ni avertissement nouveau.
3. Commit en français, une phase (ou un défaut) = un commit au moins ; **push** de la branche courante.
4. Entrée dans `JOURNAL_NUIT_2.md`.
(`$G` = `C:\Godot\Godot_v4.7.1-stable_win64_console.exe`.)

## 1. Décisions déjà prises (ne les rouvre pas)
- Monde : **royaume des morts**, vocabulaire de `THEME_MORTS.md` (provisoire, mais fait foi cette nuit).
- Style : **gravure**, `STYLE.md`. Images : **22 sprites** listés dans `PROMPTS_IMAGES.md`,
  fichier de prompts lisible par machine : `godot/outils/prompts_gravure.json`.
- Le **sol** est dessiné par le code, pas par l'IA.
- Tous les bâtiments occupent **1 case** (règle V1).
- Les images choisies cette nuit sont des **propositions** pour Max ; seul lui valide.
- API Scenario : modèle `model_openai-gpt-image-2-5-flare`, via `scenario_generer.py` seulement.

## 2. Phases et budget de temps

### N0 — Préparation (T+0 h 00 à 0 h 20)
1. `date` → journal. `git fetch`, `git switch pc`, `git pull origin pc`.
2. Lis les documents listés en tête et `JOURNAL_NUIT.md` (nuit 1).
3. Baseline : tests GUT (384 attendus) et `$G --headless --quit`. Note les chiffres.
4. `python godot/outils/scenario_generer.py --verifier-cles` : si « MANQUANTES », note
   « PAS D'API » et **saute N2 et N4-a** (le reste continue).
5. Crée `JOURNAL_NUIT_2.md` avec son modèle (§4).

### N1 — T1, rethème (T+0 h 20 à 1 h 50) — branche `pc`
Suis `BRIEF_THEME_MORTS.md` (étapes 1 à 7), avec ces **ajustements pour la nuit** :
- pas d'attente de validation du plan ;
- terme manquant dans `THEME_MORTS.md` : choisis le plus simple, cohérent avec le vocabulaire,
  et liste-le dans `JOURNAL_THEME.md` rubrique « Termes ajoutés (à relire par Max) » ;
- nom trop long pour son bouton/infobulle : raccourcis-le **dans le texte affiché seulement**,
  et note ancien nom → nouveau nom dans le journal (Max tranchera) ;
- quand c'est fait : `git push origin pc`, puis `git switch -c pc-gravure` et `git push -u origin pc-gravure`.
- Coche T1 dans `ROADMAP.md`.

### N2 — Images (T+1 h 50 à 3 h 30) — branche `pc-gravure`
Seulement si les clés sont présentes **et** le coût ≤ 10 crédits par image.
1. **Calibrage** : `python godot/outils/scenario_generer.py --objet maison --dossier assets_ia/nuit --essais 1 --plafond-images 70 --plafond-cu 600`.
   Note coût et durée. Regarde l'image (Read sur le PNG).
2. **Tour 4** : maison, temple, marché, ferme, **un essai chacun d'abord**, puis jusqu'à
   3 essais par objet pour ceux qui échouent à la mesure.
3. **Mesure** : `python godot/outils/traiter_sprites.py assets_ia/nuit` → emprise, centrage,
   transparence, planches.
4. **Barrière de qualité** (à écrire dans le journal) : le tour 4 est « bon » si **au moins
   3 objets sur 4** ont une largeur de 55 à 75 %, un pied centré (< 5 %), une vraie transparence,
   **et** si tu constates, en regardant l'image, qu'elle respecte `STYLE.md` (gravure, os pâle,
   ardoise claire, turquoise, **aucune** colonne, fronton, terre cuite, crâne, texte, fond).
5. Barrière **non** franchie après les essais permis → **n'insiste pas** : écris le diagnostic
   (ce qui échoue, quel prompt a le mieux marché), saute la production et le N4-a.
6. Barrière franchie → **production des 18 autres sprites** (`--liste` donne les identifiants),
   par lots de 6, **un seul essai d'abord**, puis repasses (max 3 par objet) pour les ratés.
   Toutes les images vont dans `assets_ia/nuit/`.
7. **Choix par objet** : le meilleur candidat selon (emprise dans la cible, pied centré, style
   respecté, lisible à 130 px). Copie-le dans `assets_ia/proposes/<identifiant>.png`.
   Un objet sans candidat acceptable reste **manquant** (note-le : l'ancien sprite sera gardé).
8. Génère la planche de l'ensemble (`traiter_sprites.py assets_ia/proposes`) et commit
   `assets_ia/proposes/` + `JOURNAL_NUIT_2.md`.

### N3 — Intégration dans le jeu (T+3 h 30 à 5 h 30) — branche `pc-gravure`
But : voir le jeu avec le nouveau style. **Tout reste réversible** (branche séparée).
1. **Sol par le code** (même sans images) : remplace, dans `game/dessin_de_la_carte.gd`, les
   textures plaquées par des losanges **plats en aplats avec contour noir épais**, selon
   `STYLE.md` §4 et §6 : terre des morts (gris-vert éteint, léger motif), fleuve d'Oubli
   (bleu-vert sombre + reflets turquoise, ondulation conservée), rocher, chemin d'ombre (os pâle),
   terrain nu. Couleurs en constantes dans `Affichage` (c'est de l'affichage, pas de la règle).
   Note les codes hexadécimaux choisis : ils remplissent « À CONFIRMER » de `STYLE.md` §4.
2. **Sprites** (si N2 a produit des propositions) : réduis chaque proposition de 1024 à
   **256×256** avec Pillow (LANCZOS) dans `godot/assets/sprites/` **sous le même nom** que
   l'ancien fichier ; les sprites manquants gardent l'ancien. Les fichiers `.import` se
   régénèrent à l'ouverture (`$G --headless --import`, depuis `godot/`).
3. **Échelle et pied** : une constante d'affichage (par ex. `Affichage.ECHELLE_SPRITE`) calculée
   pour que la largeur d'un bâtiment (~70 % du cadre) corresponde à celle du losange, pied du
   bâtiment sur la pointe basse du losange. Mesure sur captures, ajuste **une constante**,
   pas dix. Ne touche pas à l'ordre de profondeur ni au clic exact de P5.
4. **Filtre lissé** pour les sprites seulement (par ex. `texture_filter` du nœud qui dessine),
   **sans** changer le rendu des textes ni de l'interface. Vérifie qu'aucun texte n'est flou.
5. **Tests** : `tests/test_images.gd` exige du 32×32 → remplace cette règle par :
   RGBA, carré, ≥ 128 px, transparence réelle aux coins, pour les fichiers de `godot/assets/sprites/`.
   Ajoute un test pour la constante d'échelle (largeur de bâtiment = largeur du losange × facteur).
   Note chaque test modifié dans le journal.
6. **Captures** (`outils/capture.gd`, 1280×720 et 1920×1080) : ville complète, un exemplaire de
   chaque niveau d'habitation et chaque bâtiment, aperçu vert/rouge, incendie, crue, ruines.
   Vérifie à l'œil : bâtiment sur la bonne case, pas de chevauchement choquant, aperçu et
   sélection visibles sur le sol sombre. Commit + push.

### N4 — File de peaufinage (T+5 h 30 à 6 h 30, ou plus tôt si N3 finit avant) — `pc-gravure`
Traite **dans l'ordre**, un défaut mesuré à la fois (voir la règle §0). Saute ce qui ne s'applique pas.
- **a. Repasses d'images** (budget restant, max 3 essais/objet) : regénère les sprites dont
  la mesure ou la lecture est mauvaise (emprise hors cible, pied décalé, élément interdit,
  illisible à 130 px) ; remplace seulement si le nouveau est **mieux** sur ces critères.
- **b. Cohérence de l'ensemble** : planche de tous les sprites à 130 px ; repère les écarts
  de palette ou de trait (couleur moyenne, luminosité) ; liste-les, regénère si budget.
- **c. Alignement en jeu** : pour chaque bâtiment et niveau, vérifie le pied et le débordement
  sur les cases de derrière à 1280×720 et 1920×1080 ; corrige la constante ou un décalage
  **par objet** si nécessaire (table de décalages dans `Affichage`, pas dans `sim/`).
- **d. Détails du sol** : contour, raccords, lisibilité des cases de route entre elles (variantes
  droite / virage / carrefour si le rendu en a besoin), contraste de l'aperçu et de la sélection,
  effets de crue et de feu dans le nouveau style.
- **e. Textes après T1** : captures de chaque écran (titre, barre du haut, menu, infobulles,
  fiche d'une case, Aide, tutoriel, fin de partie) ; repère débordements, coupures, mots de
  Rome oubliés ; corrige les textes affichés, liste les autres.
- **f. Tests** : ajoute des tests utiles pour le code écrit cette nuit (échelle, pied, sol,
  fichiers de sprites) ; supprime tout test trompeur écrit cette nuit.
- **g. Documentation** : `STYLE.md` (champs « À CONFIRMER » remplis avec les valeurs mesurées,
  marquées « mesuré la nuit du 2026-11-06 »), `README.md`, `REPRISE.md`, `ROADMAP.md`,
  `CREDITS.md` (Scenario, modèle, date).
- **h. Nettoyage** : `TODO.md` à jour (rien de corrigé hors périmètre), pas de fichier
  temporaire oublié, `git status` propre.
- **i. Audits en lecture seule** (si du temps reste) : relis ton propre diff de la nuit (`git diff pc..pc-gravure`
  et le commit de T1) à la recherche de bugs ; lance `outils/simuler_partie.gd` (le jeu joue 10 ans :
  le résultat ne doit pas avoir changé par rapport à la nuit 1, car aucun chiffre n'a bougé) ;
  lance `outils/verifier_sauvegarde.gd` ; note tout dans le journal.

### N5 — Fin (T+6 h 30 à 7 h 00)
1. Dernier contrôle : tests GUT, `$G --headless --quit`, `git status` propre, les deux branches poussées.
2. Écris la **synthèse en tête de `JOURNAL_NUIT_2.md`** (§4) : heure de fin (`date`), durée,
   phases, crédits dépensés (images, crédits, solde estimé), images gardées / ratées, tests,
   commits, décisions à relire par Max, **checklist du matin**.
3. Dernier `git push` des deux branches. Stop.

## 3. Si l'API ne marche pas
Si `--verifier-cles` échoue, si le premier appel échoue 3 fois, ou si le coût dépasse 10 crédits
par image : **ne fais aucune génération**. Fais N1, puis N3 partie 1 (sol par le code) sur
`pc-gravure`, puis N4 c-h sur ce qui existe, puis les audits. Note la raison dans le journal.

## 4. Modèle de `JOURNAL_NUIT_2.md`
```
# Journal de la nuit 2 — royaume des morts

## Synthèse (à remplir à la fin)
- Début / fin / durée : 
- Phases terminées : N0, N1, ...   Bloquées : 
- Crédits : images générées X / 70, crédits dépensés Y / 600, coût par image Z, solde estimé
- Images : objets proposés (liste), objets manquants (liste), échecs
- Tests : N passent (384 au départ)
- Branches : pc (commits ...), pc-gravure (commits ...)

## Décisions prises sans Max (à relire)
## Termes ajoutés au vocabulaire (à relire)
## Noms raccourcis (ancien → nouveau)
## Checklist du matin pour Max
1. `git fetch` ; `git switch pc` ; `git pull` : jouer 5 min (textes du royaume des morts).
2. `git switch pc-gravure` : jouer 5 min, regarder le sol, les bâtiments, les captures dans godot/captures_pc/.
3. Regarder `assets_ia/proposes/` : valider ou refuser chaque image.
4. Si tu aimes : fusionner `pc-gravure` dans `pc` (Max seulement).
5. Résilier ou garder l'abonnement Scenario (date de renouvellement).

## Phase N0 ... N5 (une entrée par phase : fait, tests, problèmes)
```
