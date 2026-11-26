# Asphodèle — city-builder du royaume des morts (titre provisoire)

> Le titre affiché est « Asphodèle » (choisi par Max le 2026-11-09). Le nom du projet Godot reste « Royaume des
> morts » : il fixe le dossier de sauvegarde. Refonte visuelle de la nuit 3 : `DESIGN_REFONTE.md`, `docs/refonte/`.

> **Pivot PC en cours (branche `pc`, depuis le 2026-11-05) :** le jeu passe de
> « téléphone » à « PC Windows » (souris + clavier, 1920×1080), en vraie isométrie,
> et dans un nouveau monde : **le royaume des morts**, en style gravure (décidé le
> 2026-11-06, voir [`THEME_MORTS.md`](THEME_MORTS.md) et [`STYLE.md`](STYLE.md)). L'état mobile reste disponible sous
> l'étiquette git `mobile-final`. Plan : section « Pivot PC » de [`ROADMAP.md`](ROADMAP.md).

Un petit city-builder **sur PC**, en parties courtes : on pose des routes et des
logements, on amène l'eau d'oubli et les offrandes, et les habitations montent en
niveau. Il faut aussi payer l'entretien et le tribut au souverain, garder la ville
contente, et réagir aux imprévus (flammes errantes, débordement du fleuve, offrandes
gâtées, contagion d'oubli).

> **Sur `pc` :** les textes du royaume des morts (session T1, nuit du 2026-11-06).
> **Sur `pc-gravure` :** en plus, les images en gravure, le sol dessiné par le code et un gros
> « glow up » visuel (voir [`JOURNAL_NUIT_2.md`](JOURNAL_NUIT_2.md)). Quelques images du résultat :
> [`docs/apercu/`](docs/apercu/).

![Une ville du royaume des morts](docs/apercu/02_ville_moyenne.png)

Projet solo, construit session par session en suivant [`ROADMAP.md`](ROADMAP.md).
Tout est en français : le code, les tests et les règles.

> 🎮 **Le jeu est jouable** sur PC et en appli Android. Il tourne sous
> **Godot 4.7.1** depuis la migration (sessions M0 à M10).

## Avancement

> **2026-11-26** : la branche `jouable` ajoute trois difficultés, les quartiers illuminés, des ordres du Roi qui
> coûtent, les premiers pas du règne et une économie où l'or compte jusqu'à la fin (`REGLES.md` section 21,
> `JOURNAL_JOUABLE.md`). La liste ci-dessous date de l'époque mobile ; l'état à jour est dans `REPRISE.md`.

- [x] **S1 à S10.2** — carte, construction, évolution des maisons, temps,
  caméra tactile, interface, dépenses et révolte, imprévus
- [x] **M0 à M10** — passage de Phaser à Godot, appli Android native
- [ ] S10.3 — Nuisances et main-d'œuvre
- [ ] S11 et S12 — Sauvegarde, victoire et défaite
- [ ] S13 à S15 — Graphismes, sons, écran titre
- [ ] S16 — Appli Android finale

Le détail de chaque session est dans [`ROADMAP.md`](ROADMAP.md).

## Démarrer

- **Sur PC :** ouvrir `godot/project.godot` dans Godot 4.7.1 (version standard,
  pas .NET), puis appuyer sur ▶ (F5).
- **Sur le téléphone :** fabriquer l'APK (commande dans [`CLAUDE.md`](CLAUDE.md)),
  la copier sur le téléphone et l'installer.

Les commandes exactes (tests, APK, captures d'écran de contrôle) sont dans
la section « Commandes » de [`CLAUDE.md`](CLAUDE.md).

## Comment le projet est rangé

```
godot/
  sim/    logique pure du jeu — aucun affichage ici, tout est testé
  data/   les chiffres du jeu, recopiés de REGLES.md
  game/   l'affichage — il lit sim/ et le dessine, il ne décide rien
  tests/  les tests GUT
  outils/ outils de contrôle (captures d'écran avec gestes simulés)
```

La règle qui tient tout : **la simulation ne sait pas qu'elle est affichée, et
l'affichage ne décide rien.** Aucun chiffre de jeu n'est écrit en dur ailleurs
que dans `godot/data/`. Ce rangement est vérifié automatiquement par
`godot/tests/test_architecture.gd`.

## Les fichiers à connaître

| Fichier | Contenu |
| --- | --- |
| [`REPRISE.md`](REPRISE.md) | **à lire en premier** : où on en est |
| [`REGLES.md`](REGLES.md) | les règles du jeu — la seule source des chiffres |
| [`ROADMAP.md`](ROADMAP.md) | le plan des sessions, dans l'ordre |
| [`CLAUDE.md`](CLAUDE.md) | les règles de travail du projet |
| [`TODO.md`](TODO.md) | les idées et bugs repérés hors sujet, gardés pour plus tard |
| [`THEME_MORTS.md`](THEME_MORTS.md) | le monde du jeu et son vocabulaire |
| [`STYLE.md`](STYLE.md) | le style des images (gravure du royaume des morts) |
| [`IDEES_MECANIQUES.md`](IDEES_MECANIQUES.md) | idées de mécaniques originales, en réserve |

## Fabriqué avec

[Godot 4.7.1](https://godotengine.org) · GDScript · [GUT](https://github.com/bitwes/Gut)
pour les tests · images générées avec Scenario (pixel art PixelLab pour l'ancien style).

Aucun nom, aucune image et aucun son ne provient d'un jeu existant.
