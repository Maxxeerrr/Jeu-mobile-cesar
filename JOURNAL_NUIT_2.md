# Journal de la nuit 2 — royaume des morts

## Synthèse (à remplir à la fin)
- Début / fin / durée : début ven. 6 nov. 2026, 23 h 02
- Phases terminées :    Bloquées :
- Crédits : images générées X / 70, crédits dépensés Y / 600, coût par image Z, solde estimé
- Images : objets proposés (liste), objets manquants (liste), échecs
- Tests : N passent (384 au départ)
- Branches : pc (commits ...), pc-gravure (commits ...)

## Décisions prises sans Max (à relire)
- **Scenario par le connecteur MCP, pas par `scenario_generer.py`** (accord de Max dans le
  chat à 23 h : « en vrai ça change pas grand chose »). Les clés API n'existent pas
  (`--verifier-cles` → MANQUANTES). Mêmes réglages (GPT Image 2.5 Flare, low, 1024×1024,
  transparent), mêmes plafonds (70 images / 600 crédits, 3 essais par objet). Le prompt est
  construit par `scenario_generer.py --dry-run` (pas de réseau). Le compteur est tenu à la
  main ici + lecture de la consommation réelle sur Scenario après chaque lot. Le téléchargement
  d'une image générée se fait avec la fonction `telecharger` du script (adresse fournie par
  le connecteur), seule exception au « pas de réseau hors du script ».

## Termes ajoutés au vocabulaire (à relire)
## Noms raccourcis (ancien → nouveau)
## Checklist du matin pour Max
1. `git fetch` ; `git switch pc` ; `git pull` : jouer 5 min (textes du royaume des morts).
2. `git switch pc-gravure` : jouer 5 min, regarder le sol, les bâtiments, les captures dans godot/captures_pc/.
3. Regarder `assets_ia/proposes/` : valider ou refuser chaque image.
4. Si tu aimes : fusionner `pc-gravure` dans `pc` (Max seulement).
5. Résilier ou garder l'abonnement Scenario (renouvellement le 2026-12-06).

## Compteur Scenario
| Lot | Images | Crédits (réels) | Total images | Total crédits |
|---|---|---|---|---|

## Phase N0 — préparation
- 23 h 02 : `git pull` de `pc` (2 commits de l'après-midi). Conflit sur `.gitignore` avec une
  modification locale de Max (lignes `*.keystore`, `*.jks`) : les deux ajouts gardés, non commités
  (pas à moi de les commiter). `docs/CLE_SIGNATURE.md` (fichier de Max, non suivi) : pas touché.
- Clés API : MANQUANTES → connecteur MCP (voir décisions). Pillow 12.3.0 présent.
- Baseline : **384 tests sur 384**. `--headless --quit` : 2 lignes déjà présentes avant la nuit
  (« 2 ObjectDB instances were leaked », « 1 resources still in use at exit ») → servent de référence.

## Phase N1 — T1, rethème (branche `pc`)
- Détail complet : `JOURNAL_THEME.md`. 18 fichiers, textes seulement, 384 / 384 tests.
- `REGLES.md` : premier essai par remplacement simple annulé (il cassait « doublé » → « dou-offrandes »,
  « cruel » → « débordement… ») ; refait mot par mot, avec vérification que les 343 nombres sont identiques.
- Titre du jeu (« Jeu romain ») non changé : hors périmètre (`TODO.md`).
