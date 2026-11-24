# Le HUD d'Asphodèle : principes et règles des notifications

Refonte du 2026-11-24 (branche `refonte-hud`). Affichage seul : rien dans `sim/` ni `data/` ne change.

## 1. Ce qu'on retient des autres city-builders

(Recherche web refusée pendant la session : synthèse de mémoire, à vérifier si besoin.)

- **Caesar III, Pharaon, Zeus** : une seule ligne de ressources en haut ; le reste est **à la demande** (conseillers, rapports). Les messages importants arrivent par un courrier qu'on ouvre ; le détail n'encombre jamais la ville.
- **Banished, Anno 1800** : les événements passent par un **journal consultable** ; à l'écran, seulement de petites notifications brèves, **regroupées** par sorte.
- **Cities: Skylines** : les problèmes vivent **sur la carte** (icônes au-dessus des bâtiments) et dans des vues ; le fil de messages est accessoire et facile à ignorer.
- **Frostpunk, Against the Storm** : peu d'alertes, mais **persistantes tant que le danger dure**, triées par gravité, avec un clic qui montre l'endroit ; le survol explique et donne le remède.
- **Tropico** : un compteur de messages non lus plutôt que des fenêtres qui s'ouvrent seules.

On garde : une hiérarchie stricte (toujours visible → au survol → au journal), des alertes qui sont des **états** (pas des annonces), une marque « du nouveau » sur le journal, la fusion des doublons, et très peu d'interruptions.

## 2. Audit de l'existant (avant)

Mesuré par `outils/mesure_notifications.gd` : un règne complet de 10 ans joué par le joueur automatique, vitesse ×2.

**Toujours visible** : barre du haut (oboles, âmes, offrandes et leurs variations, impôt, jauge de mécontentement, date, sacrifice, vitesses, annuler, objectifs, journal, aide, menu) ; panneau des objectifs ouvert (~24 lignes) ; mini-carte ; barre de construction ; bandeau des alertes (3 au plus).

**Ce qui apparaît** :

| Élément | Déclencheur | Fréquence mesurée | Avant | Verdict |
|---|---|---|---|---|
| Pastilles du journal (bas droite) | presque chaque message du mois | 12 (an 1) → **36 par an** (an 7), soit une toutes les 2,5 s | 3 à la fois, 9 s | **superflu en grande partie** |
| Cartes d'annonce (haut centre) | décret, jugement, palier, Colosse, dette | 2 à 5 par an | 1 à la fois, file de 4 | essentiel |
| Bandeau des alertes | dangers en cours | permanent, 0 → 3 | refait à chaque clic | essentiel |
| Chiffres sur la carte (« + rang », sacrifice, palier) | fin de mois | 0 à 5 par mois | 4 « + rang » au plus | utile, diégétique |
| Bulle de survol | souris | — | — | essentiel |
| Sons du mois | fin de mois | 1 à 4 | — | gardé |

Pastilles apparues pendant le règne, par sorte : flamme errante a détruit 52, **disette 48**, **flamme errante (feux) 47**, Passeur 22, troubles 21, éboulement 20, contagion 9, **sacrifice approche 8**, nouveaux bâtiments 3, divers 6.

**Doublons et empilements** :
- La disette est dite **trois fois** : alerte du bandeau, pastille *chaque mois*, et chiffres de la barre du haut.
- Les feux : alerte « N bâtiments en feu » **et** pastille « Flamme errante » chaque mois.
- « Le sacrifice approche » : barre du haut, panneau des objectifs **et** pastille.
- « Le Passeur a maudit… Rien à faire » : une pastille pour dire qu'il n'y a rien à faire.
- À l'écran en même temps : **3 ou 4 éléments qui poppent 61 % du temps**, jusqu'à 4 (3 pastilles + une carte), plus 3 alertes.
- Le panneau des objectifs mêle chiffres et explications (~24 lignes) : on ne voit pas l'essentiel d'un coup d'œil.

## 3. Principes

1. **Trois niveaux d'information.**
   - *Toujours visible* : les chiffres qui font jouer (barre du haut), les dangers **en cours** (bandeau des alertes), les objectifs en une ligne chacun.
   - *Au survol ou au clic* : le détail et le remède (bulles), les explications des objectifs, la fiche d'un bâtiment.
   - *Au journal* : tout ce qui s'est passé, daté et coloré, consultable à tout moment.
2. **Une alerte est un état, pas une annonce.** Ce que le bandeau montre (disette, feux, dette, ville qui se vide, contagion, impôt refusé) ne refait jamais de pastille.
3. **Peu de choses bougent à la fois.** Un plafond d'éléments qui poppent, une file d'attente, un délai entre deux apparitions.
4. **Seul le critique interrompt.** Le reste attend son tour, se regroupe, ou va directement au journal.
5. **Le journal dit qu'il y a du nouveau** (une pastille rouge « ! » sur son bouton) au lieu de le crier.

## 4. Règles des notifications (la file `FileDesNotifications`)

Trois priorités :

| Priorité | Exemples | À l'écran |
|---|---|---|
| **Critique** | troubles des ombres, sacrifice impayé, amende du contrôle, entrée en dette, ville qui se vide (quand aucune carte ne le dit) | tout de suite, sans délai ; si le plafond est atteint, la plus ancienne non critique cède sa place |
| **Importante** | destructions (flamme, éboulement), contagion, bâtiments à l'arrêt, nouveaux bâtiments, offrandes gâtées | une pastille, dans la file : délai minimal entre deux, plafond respecté |
| **Info** | bilan de l'an, rappel du sacrifice, Passeur, feux éteints, montées de rang, et tout ce qu'une alerte ou une carte dit déjà | **jamais de pastille** : journal seul (et pastille « ! » sur son bouton) |

- **Plafond** : au plus `PLAFOND_A_L_ECRAN` éléments qui poppent en même temps, **carte d'annonce comprise**.
- **Délai** : au moins `DELAI_ENTRE_DEUX` secondes entre deux apparitions (sauf critique).
- **Fusion** : un message de même sorte qu'une pastille affichée ou en attente la remplace et la compte (« 2 fois ») au lieu d'en faire une autre.
- **Péremption** : une pastille qui attend plus de `PEREMPTION` secondes n'apparaît plus (elle est au journal).
- **Tout est au journal**, pastille ou pas. La pastille n'est qu'un rappel.

Les cartes d'annonce gardent leur fonctionnement (une à la fois, file de 4, temps de lecture) ; elles occupent une place du plafond.

## 5. Ce qui change à l'écran

- Pastilles : passent par la file ; une sorte, une pastille (« N fois ») ; plus de doublon avec le bandeau.
- Bouton « Journal » : une pastille rouge « ! » tant qu'il y a du nouveau à lire (pas de nombre : choix de Max) ; elle part à l'ouverture.
- Bandeau des alertes : n'est refait que si une alerte change (la bulle ne disparaît plus sous la souris) ; une alerte nouvelle s'éclaire une fois.
- Panneau des objectifs : une ligne par sujet ; les explications passent dans la bulle de la ligne (et un bouton les déplie toutes).

## 6. Résultat mesuré (après)

Même outil, même règne de 10 ans, puis une rafale artificielle (30 messages et 5 cartes dans la même image) :

| | Avant | Après |
|---|---|---|
| Éléments qui poppent en même temps (au plus) | 4 | **2** (rafale comprise) |
| Pastilles apparues par an (pic) | 36 | **15** |
| Doublons disette / feux avec le bandeau | 95 pastilles | **0** |
| Panneau des objectifs | ~24 lignes | **9 lignes** (détails au survol) |

Limite constatée : dans une ville en crise (troubles et feux chaque mois), une pastille regroupée reste affichée
tant que sa sorte revient, d'où 2 éléments à l'écran 67 % du temps. Ce sont alors de vraies pertes.

Textes vérifiés par `outils/capture_hud.gd` à 1280×720, 1366×768 et 2560 de large : aucun sous 10 points, aucun
coupé. Performance (`outils/mesure_perf.gd`, 1280×720) : médiane 2,71 → 2,91 ms par image, dans le bruit de la mesure.

## 7. Réglages faciles (en tête de `godot/game/file_des_notifications.gd`)

- `PLAFOND_A_L_ECRAN` : combien d'éléments peuvent popper ensemble.
- `DELAI_ENTRE_DEUX` : secondes entre deux pastilles.
- `PRIORITE_DES_SORTES` (dans `journal.gd`) : la priorité de chaque sorte de message.
