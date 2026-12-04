<div align="center">

# Asphodèle

**A city-builder in the realm of the dead**

*Godot 4.7 · PC (Windows) · solo indie project · built with [Claude Code](https://claude.com/claude-code)*

![Asphodèle title screen](docs/jouable/apres/00_ecran_titre.jpg)

</div>

---

## The game

Asphodèle is a city-builder in the spirit of the classics (Caesar III, Pharaoh), set
in the kingdom of the dead. You build a city for wandering souls on floating
islands along the river of Oblivion, under the rule of **Polydegmon, the Headless
King**.

- **Build and grow**: lay roads and dwellings, bring the water of Oblivion and
  offerings, and watch homes evolve level by level as their needs are met.
- **Keep the King pleased**: pay his yearly tax, which grows over time, follow his
  orders and his whims, and raise the **Colossus** before the reign ends.
- **Survive the unexpected**: wandering flames, river floods, spoiled offerings,
  plagues of oblivion, collapses and revolts.
- **Light up your districts**: fully lit 5 × 5 blocks pay more and shine over the city.
- **Expand**: buy the King's sealed lands around your starting core as your city grows.
- **Three difficulty levels**, a full tutorial, saves, scores and records per map.

![A grown city at night](docs/jouable/apres/04_ville_pleine.jpg)

## Under the hood

| | |
| --- | --- |
| **Engine** | Godot 4.7.1, GDScript, true isometric view, mouse + keyboard, 1920 × 1080 |
| **Architecture** | Pure simulation in `godot/sim/`, with no rendering code at all. Every game number lives in `godot/data/`. The display in `godot/game/` reads the simulation and never decides anything. An automated test enforces this split. |
| **Tests** | 1,000+ GUT unit tests, plus scripted AI players that run full 10-year games to measure balance |
| **Game design** | Every rule and number is written down first in [`REGLES.md`](REGLES.md), then implemented |
| **Art & sound** | Engraving-style buildings, interface and sound effects generated with Scenario. The ground, light, fog, souls and particles are drawn by code. See [`CREDITS.md`](CREDITS.md). |

## How it's made

I'm an accountant, not a professional developer. Asphodèle is built session by
session with **Claude Code** as my engineering partner: I decide the game design
and the rules, and Claude writes the code, the tests and the tools, then reports back
in the session journals (`JOURNAL_*.md`). The project started as a Phaser web
prototype, moved to Godot and Android, then became a PC game with a new world
and art style.

## Run it

1. Install [Godot 4.7.1](https://godotengine.org/download) (standard version, not .NET).
2. Open `godot/project.godot`.
3. Press **F5**.

Test, build and screenshot commands are in the "Commandes" section of [`CLAUDE.md`](CLAUDE.md).

## Project map

```
godot/
  sim/     pure game logic (no display, fully tested)
  data/    every game number, copied from REGLES.md
  game/    display: reads sim/ and draws it
  tests/   GUT tests
  outils/  dev tools: screenshots, automated players, asset pipelines
docs/      screenshots, design notes, reports
```

| File | What's inside |
| --- | --- |
| [`REPRISE.md`](REPRISE.md) | Current state of the project (read first) |
| [`REGLES.md`](REGLES.md) | Game rules, the single source of every number |
| [`ROADMAP.md`](ROADMAP.md) | Development plan, session by session |
| [`THEME_MORTS.md`](THEME_MORTS.md) · [`STYLE.md`](STYLE.md) | The world, its vocabulary and art direction |
| [`CLAUDE.md`](CLAUDE.md) | Working rules for Claude Code on this project |

## Status

Playable from start to finish, currently in playtesting with friends. Target: a
public release on **Steam**.

---

<sub>🇫🇷 Le jeu, le code, les règles et la documentation sont en français. *Asphodèle — cité du
royaume des morts* : un city-builder sur PC, en Godot, développé en solo avec Claude Code. Aucun
nom, aucune image et aucun son ne vient d'un jeu existant.</sub>
