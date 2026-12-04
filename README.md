# Asphodèle

*Working title. Solo indie city-builder, built with [Claude Code](https://claude.com/claude-code).*

**English summary** (the rest of this README and the codebase are in French):

Asphodèle is a small city-builder inspired by classics like Caesar III, playable
on PC and as a native Android app. You lay roads and houses, bring water and
food, and watch homes evolve from tents to palaces, while paying upkeep and
tribute, keeping citizens happy, and reacting to fires, floods, failed harvests
and epidemics. The setting started as ancient Rome and is being reworked toward
the realm of the dead.

- **Engine:** Godot 4.7.1 (GDScript), migrated from an earlier TypeScript + Phaser version
- **Architecture:** pure, display-free simulation (`godot/sim/`), all game numbers
  in `godot/data/`, rendering in `godot/game/` — enforced by an automated architecture test
- **Tests:** 225 GUT tests, including a parity check replaying 24 in-game months
  against the old version
- **How it's built:** I'm an accountant, not a professional developer. The game is
  developed session by session with Claude Code, following [`ROADMAP.md`](ROADMAP.md),
  with project rules in [`CLAUDE.md`](CLAUDE.md)
- **Goal:** a public release on Steam

---

## Présentation (français)

Un petit city-builder romain qui se joue **sur téléphone, à l'horizontale**, en
parties courtes : on pose des routes et des maisons, on amène l'eau et la
nourriture, et les habitations montent en niveau, de la tente au palais. Il
faut aussi payer l'entretien et le tribut à Rome, garder la ville contente, et
réagir aux imprévus : incendies, crues, mauvaises récoltes, épidémies.

Projet solo, construit session par session en suivant [`ROADMAP.md`](ROADMAP.md).
Tout est en français : le code, les tests et les règles.

> 🎮 **Le jeu est jouable** sur PC et en appli Android. Il tourne sous
> **Godot 4.7.1** depuis la migration (sessions M0 à M10).

## Avancement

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

## Fabriqué avec

[Godot 4.7.1](https://godotengine.org) · GDScript · [GUT](https://github.com/bitwes/Gut)
pour les tests · images générées avec PixelLab.

Aucun nom, aucune image et aucun son ne provient d'un jeu existant.
