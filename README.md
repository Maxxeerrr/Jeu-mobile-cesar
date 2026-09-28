# Jeu mobile — city-builder romain

Un petit city-builder romain qui se joue **sur téléphone, à l'horizontale**, en
parties courtes : on pose des routes et des maisons, on amène l'eau et la
nourriture, et les habitations montent en niveau. Objectif d'une partie :
500 habitants avant la fin de l'an 10.

Projet solo, construit session par session en suivant [`ROADMAP.md`](ROADMAP.md).
Tout est en français : le code, les tests et les règles.

> 🎮 **Le jeu est jouable.** On construit au doigt, le temps passe tout seul,
> les habitations montent en niveau. Les graphismes sont encore des carrés
> de couleur : c'est volontaire, ils arrivent en session 13.

## Avancement

- [x] **S1** — Installation du projet
- [x] **S2** — Grille et terrain
- [x] **S3** — Construire, détruire, trésor
- [x] **S4** — Rayons d'influence
- [x] **S5** — Évolution des maisons et population
- [x] **S6** — Temps, impôts, blé
- [x] **S7** — Afficher la grille et faire tourner le temps
- [x] **S8** — Caméra
- [x] **S9** — Poser un bâtiment au doigt
- [ ] 🔸 **CHECKPOINT FUN n°1** — à rejouer 20 minutes après l'ajout de contenu
- [ ] S10 — Interface
- [ ] S10.1 à S10.3 — Défi : dépenses et révolte, imprévus (incendies, crues…), nuisances
- [ ] S11 et S12 — Sauvegarde, victoire et défaite
- [ ] S13 à S15 — Graphismes, sons, écran titre
- [ ] S16 — Application Android

Le détail de chaque session est dans [`ROADMAP.md`](ROADMAP.md).

## Démarrer

```bash
npm install      # une seule fois
npm run dev      # lance le jeu
```

Le terminal affiche deux adresses :

- **Local** → à ouvrir sur l'ordinateur ;
- **Network**, par exemple `http://192.168.1.20:5173/` → à taper dans le
  navigateur du téléphone, à condition qu'il soit sur le **même Wi-Fi**.

Le jeu se joue à l'horizontale : tenu à la verticale, un message demande de
tourner le téléphone.

## Les commandes

| Commande | Ce qu'elle fait |
| --- | --- |
| `npm run dev` | lance le jeu, accessible depuis le téléphone |
| `npm test` | lance les tests une fois |
| `npm run test:watch` | relance les tests à chaque modification |
| `npm run build` | vérifie les types puis fabrique la version finale |
| `npm run preview` | ouvre la version finale, comme un vrai site |

## Comment le projet est rangé

```
src/
  sim/    logique pure du jeu — aucun Phaser ici, tout est testé
  data/   les chiffres du jeu, recopiés de REGLES.md
  game/   l'affichage Phaser — il lit sim/ et le dessine, il ne décide rien
```

La règle qui tient tout : **la simulation ne sait pas qu'elle est affichée, et
l'affichage ne décide rien.** Aucun chiffre de jeu n'est écrit en dur ailleurs
que dans `src/data/`.

Ce rangement est **vérifié automatiquement** par `src/architecture.test.ts` à
chaque `npm test` : un import de Phaser qui se glisse dans `src/sim/`, ou un
fichier de simulation sans tests, font échouer la suite.

## Les fichiers à connaître

| Fichier | Contenu |
| --- | --- |
| [`REPRISE.md`](REPRISE.md) | **à lire en premier** : où on en est, et les décisions en attente |
| [`REGLES.md`](REGLES.md) | les règles du jeu — la seule source des chiffres |
| [`ROADMAP.md`](ROADMAP.md) | le plan des sessions, dans l'ordre |
| [`CLAUDE.md`](CLAUDE.md) | les règles de travail du projet |
| [`TODO.md`](TODO.md) | les idées et bugs repérés hors sujet, gardés pour plus tard |

## Fabriqué avec

[Vite](https://vite.dev) · [TypeScript](https://www.typescriptlang.org) ·
[Phaser 4](https://phaser.io) · [Vitest](https://vitest.dev) — et
[Capacitor](https://capacitorjs.com) pour l'application Android, à la session 16.

Aucun nom, aucune image et aucun son ne provient d'un jeu existant.
