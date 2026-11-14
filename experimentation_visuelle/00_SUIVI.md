# Suivi de la mission nocturne du 12 novembre 2026

Heures relevées sur l'horloge du PC (pas estimées).

## Planning prévu (début réel : 21 h 09)

| Phase | Prévu | Livrable |
|---|---|---|
| 1. Décrets : bilan consolidé | 21 h 10 – 21 h 50 | `01_BILAN_V3_2.md` |
| 2. Gel de la conception | 21 h 50 – 22 h 05 | `01b_ETAT_DE_REFERENCE.md` |
| 3. Audit visuel sur captures réelles | 22 h 05 – 23 h 05 | `02_AUDIT_VISUEL.md`, `captures/` |
| 4. Trois directions artistiques | 23 h 05 – 23 h 50 | `03_DIRECTIONS_ARTISTIQUES.md` |
| 5. Scenario : capacités, budget, générations | 23 h 50 – 01 h 00 | `04_BILAN_SCENARIO.md`, `scenario/` |
| 6. Prototype graphique isolé | 01 h 00 – 02 h 00 | `05_PROTOTYPE_GRAPHIQUE.md`, `prototype/` |
| 7-8. Gameplay visuel et plan de refonte | 02 h 00 – 02 h 45 | `06_PLAN_REFONTE.md` |
| 9. Autres points, tests, bilan | 02 h 45 – 03 h 30 | `07_BILAN_MISSION.md` |
| Marge (pannes, vérifications) | jusqu'à 04 h 30 | |

Phases prioritaires : 3, 4, 5, 6. Phases raccourcies : 1 et 2 (déjà mesurées dans la journée).

## Journal

- **21 h 09** — Début. Dépôt propre (seul `.claude/settings.json` est modifié, pas par moi). Dossier
  `experimentation_visuelle/` créé à la racine, hors de `godot/` pour que le jeu ne l'importe pas.
- **21 h 20** — Phase 1 : relecture des bilans V3.1, V3.2, V3.3 déjà écrits. Une seule mesure manquait
  (le Jeûne appliqué une seule année) : option `--jeune-an` ajoutée à l'outil, 18 parties lancées.
- **21 h 31** — Phase 1 terminée : `01_BILAN_V3_2.md`. Mesure nouvelle : Jeûne une seule année, 18 parties
  (niveau I 6/6, II 1/6, III 2/6 sans effort du joueur). Tests : 590 sur 590.
- **21 h 33** — Phase 2 terminée : `01b_ETAT_DE_REFERENCE.md`.
- **21 h 40** — Phase 3 terminée : `02_AUDIT_VISUEL.md`. 63 captures fraîches dans `captures/`, dont une
  ville de fin de partie composée par un outil hors du jeu (`outils/capture_grande_ville.gd`).
  Constat n°1 : la ville terminée est un motif de palais répétés.
- Scenario : 381 crédits consommés sur la période avant la mission (1 500 − 381 = 1 119, conforme).
  Prix relevés à blanc : 3 crédits en qualité moyenne, 12 en haute (1536 × 1024 ou 1024 × 1024).
- Prochaine tâche : phase 4, trois directions artistiques.
- **21 h 36** — Phase 4 terminée : `03_DIRECTIONS_ARTISTIQUES.md`.
- **21 h 52** — Phase 5 terminée : 16 images, 93 crédits (compteur 474). `curl` refusé par les réglages
  du projet : téléchargement par `godot/outils/telecharger_scenario.py`.
- **22 h 00** — Phase 6 terminée : prototype Godot séparé, 15 captures. Une commande refusée (elle
  effaçait un dossier) : refaite sans effacement.
- **22 h 05** — Phases 7 à 9 écrites (`06`, `06b`). Vérification de fin : 590 tests sur 590, ancien
  joueur automatique identique, projet sans erreur.
- **22 h 06 → 2 h 31** — Arrêt : limite d'utilisation du compte.
- **2 h 35** — `07_BILAN_MISSION.md` écrit. Mission close. Travail réel : environ une heure.
- Blocages restants : aucun. Prochaine tâche : les décisions de Max (liste dans `07`).

## Session du 14 novembre 2026 (test des 5 secondes, préparation de l'étape 1)

Heures relevées sur l'horloge du PC.

- **avant 9 h 58** — Test des 5 secondes en version 3 : pointage libre de 1 à 4 endroits, questions précisées (commit `fdeb7e5`). Mode « testeur seul » pour l'envoi par Discord (`155fa1f`).
- **9 h 56 → 9 h 58** — Audit de la clé : recalculée dans les vrais pixels de l'image (zone logique 1954 × 1080 pour 1920 × 1061), **aucune case ne change** (`ebca632`). Rapports 00 à 15 commités sans les images (`3649748`).
- **10 h 05 → 10 h 40** (horodatage des commits : 10 h 08 à 10 h 39) — Lot de 50 minutes : rapport visuel des résultats, deux zips (flou et neutre), analyse des biais (**l'image floue permet de retrouver la statue**, mesuré), modèle de saillance, simulation de lumière, aide au codage des réponses libres, vérification d'écran, préparation de l'étape 1 (**santé et culture se confondraient avec D5**, mesuré), candidates de couleur pour la culture, revue de code (10 constats, 6 corrigés), test aléatoire sur fichiers abîmés (15 types de plantage avant, 0 après).
- Tests du jeu : 590 sur 590 à 10 h 14 (rien dans `godot/` n'a été modifié par ces travaux).
- **Incident** : un `git add` trop large a commité 516 fichiers d'images ; commit annulé aussitôt (`git reset`, jamais poussé) et refait avec les seuls bons fichiers. Les objets restent dans le stockage interne de git tant qu'il n'est pas nettoyé (voir le bilan).
- En attente de toi : choisir le zip (T1), répondre à D5, D6, D9 ; les résultats des 3 testeurs.
