# Journal de la session « jouable »

## Synthèse (à remplir à la fin)
- Début / fin / durée : début jeudi 26/11/2026 à 13 h 35 (heure du PC) ; fin : … ; durée : …
- Phases terminées : …   Bloquées : …
- Grille de jouabilité : tableau G1..G13, départ → arrivée (voir plus bas)
- Crédits Scenario : solde au départ / dépensés / solde final
- Skills / agents utilisés et pourquoi :
- Tests : N passent (départ : 923) ; perf ; endurance ; sauvegarde
- Branche : jouable (commits ...), tags jouable-J0 à J4
- Ce qui reste décevant à mon avis (honnête) :

## Décisions prises sans Max (à relire) — une ligne par règle changée : avant → après → mesure
- **Verrou de durée** : le message de lancement est arrivé *avant* que le kit soit en place, donc le verrou n'a pas pu
  noter l'heure de départ tout seul. Je l'ai notée moi-même (`.claude/jouable_debut.txt`, 13 h 35) pour qu'il marche
  comme prévu. Je n'ai pas touché au script du verrou.
- **`.claude/settings.json`** : remplacé par celui du kit, avec une seule différence : les commandes des verrous
  appellent `"$CLAUDE_PROJECT_DIR/.claude/hooks/…"` au lieu de `.claude/hooks/…` (ta copie locale avait déjà cette
  correction, non commitée : elle évite que le verrou échoue quand le dossier courant change). Rien d'autre.

## Termes ajoutés au vocabulaire (à relire)

## Checklist du matin pour Max
1. `git fetch` ; `git switch jouable` ; `git pull` ; ouvrir `godot/project.godot` et jouer 10 minutes en *Normal*,
   puis 10 minutes en *Doux*.
2. Regarder `docs/jouable/` (avant / après) et la grille de jouabilité ci-dessus.
3. Dire ce qui plaît / déplaît : on garde la phase (tag `jouable-J1`…) ou on revient en arrière.
4. Les valeurs de règles « à relire » : `REGLES.md` §21 (chaque ligne est un commit annulable).
5. Si tu aimes : fusionner `jouable` dans `main` (Max seulement), puis renommer le dépôt.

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
