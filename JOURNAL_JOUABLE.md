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
