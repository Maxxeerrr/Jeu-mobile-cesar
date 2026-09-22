# Jeu mobile — city-builder romain

Un petit city-builder romain qui se joue **sur téléphone, à l'horizontale**, en
parties courtes : on pose des routes et des maisons, on amène l'eau et la
nourriture, et les habitations montent en niveau. Objectif d'une partie :
500 habitants avant la fin de l'an 10.

Projet solo, construit session par session en suivant [`ROADMAP.md`](ROADMAP.md).
Tout est en français : le code, les tests et les règles.

> 🎮 **Le jeu est jouable depuis la session 9**, en carrés de couleur : on
> déplace la carte au doigt, on zoome en pinçant, on choisit un bâtiment et
> on le pose. Les maisons évoluent toutes seules, un mois toutes les
> 5 secondes.

## Avancement

- [x] **S1** — Installation du projet
- [x] **S2** — Grille et terrain
- [x] **S3** — Construire, détruire, trésor
- [x] **S4** — Rayons d'influence
- [x] **S5** — Évolution des maisons et population
- [x] **S6** — Temps, impôts, blé
- [x] **S7** — Afficher la grille et faire tourner le temps
- [x] **S8** — Caméra (déplacer et zoomer au doigt)
- [x] **S9** — Poser un bâtiment au doigt
- [ ] 🔸 **CHECKPOINT FUN n°1** — 20 minutes de jeu, à toi de trancher ← ici
- [ ] S10 à S12 — Interface, sauvegarde, victoire et défaite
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

> Si l'antivirus demande une autorisation réseau pour Node au premier
> `npm run dev`, c'est normal : c'est ce petit serveur local qui permet
> d'ouvrir le jeu sur le téléphone. Autoriser sur le réseau **privé** suffit.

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
