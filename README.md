# Jeu mobile — city-builder romain

Un city-builder romain pour téléphone (Android d'abord), en parties courtes.
Projet solo, développé session par session en suivant `ROADMAP.md`.

## Démarrer

```bash
npm install      # une seule fois
npm run dev      # lance le jeu
```

Le terminal affiche deux adresses :

- **Local** → à ouvrir sur l'ordinateur ;
- **Network** (par exemple `http://192.168.1.20:5173/`) → à taper dans le
  navigateur du téléphone, à condition qu'il soit sur le **même Wi-Fi**.

Le jeu se joue **à l'horizontale** : en portrait, un message demande de tourner
le téléphone.

## Les autres commandes

| Commande        | Ce qu'elle fait                                         |
| --------------- | ------------------------------------------------------- |
| `npm test`      | lance les tests une fois                                 |
| `npm run test:watch` | relance les tests à chaque modification             |
| `npm run build` | vérifie les types puis fabrique la version finale        |
| `npm run preview` | ouvre la version finale, comme un vrai site            |

## Les fichiers importants

| Fichier / dossier | Contenu                                                  |
| ----------------- | -------------------------------------------------------- |
| `REGLES.md`       | les règles du jeu : la seule source des chiffres          |
| `ROADMAP.md`      | le plan des sessions, dans l'ordre                        |
| `CLAUDE.md`       | les règles de travail du projet                           |
| `TODO.md`         | les idées et bugs repérés hors sujet, à traiter plus tard |
| `src/sim/`        | la logique du jeu (sans Phaser, testée)                   |
| `src/data/`       | les valeurs recopiées de `REGLES.md`                      |
| `src/game/`       | l'affichage Phaser                                        |
