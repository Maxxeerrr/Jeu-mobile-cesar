# Bilan de la mission « Expérience 1 » (22 novembre 2026)

Branche `audio`, **rien n'est commité ni poussé**. Aucun fichier de `godot/sim/`, `godot/data/`, `REGLES.md` ni de
sauvegarde n'a été touché. Aucune image, aucun son, aucun crédit.

## 1. Les 5 problèmes de compréhension retenus

Diagnostic fait sur le code (tutoriel, panneau des objectifs, journal, aide, cartes du menu) **et sur des captures du vrai jeu**
(début de partie, an 2, aide).

| # | Problème constaté | Preuve |
|---|---|---|
| 1 | **Le but n'est pas visible.** Le panneau affichait « Âmes 0 / 1500 », qui se lit comme un objectif de victoire, alors que c'est un palier. Rien ne disait de quoi le score est fait. Le premier message du journal est une bulle qui s'efface. | capture début de partie, `panneau_objectifs.gd` |
| 2 | **Le décret est un charabia.** Une note de 5 lignes : « jugé au mois 12 », « un sceau (un étage du Colosse) ». Le mot « sceau » n'est jamais expliqué à cet endroit. | capture an 2 |
| 3 | **Les cadenas disent « Fermé » sans dire pourquoi.** La bulle parlait du « niveau Habitation vide » (incompréhensible) et de « atteint le niveau ». | `barre_de_construction.gd` |
| 4 | **Bruit au début de partie.** « Sacrifice : 0 oboles » sans explication, « Travailleurs 0 / 0 », « Entretien 0 / mois », et l'annonce « Nouveau : » qui listait 17 bâtiments d'un coup (5 lignes d'écran). | captures |
| 5 | **Vocabulaire sans traduction.** Le testeur trouve les termes « trop compliqués » : aucun endroit ne dit en une phrase ce que sont un sceau, un palier, la contagion d'oubli, le souvenir, les veillées… | retour du testeur (`TODO.md` 31) |

## 2. Modifications faites

| Problème | Changement |
|---|---|
| 1 | Le panneau dit « **Prochain palier : « Hameau des ombres »** » puis « **Fin du règne : an 10** ». Sous le score, tant que la ville a moins de 1 500 âmes : « = âmes + paliers + étages du Colosse ». Sous le Colosse (avant l'an 2) : « un étage à chaque décret du Roi tenu (dès l'an 2) ». Le premier message du journal est réécrit en trois phrases : règne de 10 ans, plus gros score ; le Roi donne un ordre chaque année (un décret) qui permet de bâtir un étage du Colosse ; éviter la dette ; cliquer ▶ ou Espace. Le chapitre « Le but du jeu » de l'Aide commence par un « EN BREF » de trois phrases. |
| 2 | Panneau : condition, « d'ici le mois 12 », puis « **Tenu : un étage du Colosse à bâtir · raté : −10 % du trésor** » (sans le mot « sceau »). Journal : annonce « Le Roi ordonne pour l'année (décret « Gardiens ») : … d'ici le mois 12. Tenu : vous pouvez bâtir un étage de son Colosse. Raté : il prend 10 % du trésor. » Jugement : « Décret « … » tenu ! ». L'Aide dit ce qu'est un sceau (« un jeton qui vaut un étage du Colosse »). |
| 3 | La carte grisée d'un bâtiment fermé affiche à la place du prix **ce qui l'ouvre** : « 1re habitation », « Tombe-maison », « Caveau », « Mausolée ». La bulle dit : « s'ouvre quand **une de vos habitations devient « Tombe-maison » (12 âmes)**. Pour cela, il lui faut : un chemin à 3 cases ou moins, oubli (…), offrandes (…) » ; ou « dès que vous avez posé une habitation ». |
| 4 | Le sacrifice dit « 0 oboles (3 par âme) ». Les lignes Travailleurs et Entretien n'apparaissent que quand quelque chose est bâti. L'annonce « Nouveau : » cite trois noms puis « et 14 autres (menus du bas) ». |
| 5 | **Nouveau chapitre d'Aide « Les mots du royaume »** : obole, âme, offrandes ; les six besoins d'une habitation avec le mot courant entre parenthèses et les bâtiments qui les apportent ; les niveaux dans l'ordre ; sacrifice, décret, sceau, Colosse, palier ; les malheurs (flamme errante = incendie, contagion d'oubli = épidémie, disette = famine…). **Aucun mot nouveau** : chaque terme vient de `THEME_MORTS.md`. Les chiffres sont lus dans `data/`. |

Le tutoriel n'a pas été touché : ses 15 étapes sont déjà courtes et il n'ajoute aucune fenêtre obligatoire.

## 3. Fichiers modifiés

| Fichier | Nature |
|---|---|
| `godot/game/panneau_objectifs.gd` | notes du panneau, lignes masquées au début |
| `godot/game/barre_de_construction.gd` | `etiquette_du_cadenas` (nouveau), texte des bulles |
| `godot/game/scene_jeu.gd` | message de début de règne, annonce « Nouveaux bâtiments » |
| `godot/game/journal.gd` | annonce et jugement du décret |
| `godot/game/aide.gd` | « EN BREF », sceau défini, chapitre `texte_des_mots` |
| `godot/tests/test_hud.gd` | 2 tests adaptés, 4 nouveaux tests |

Pas touchés : `godot/sim/`, `godot/data/`, `REGLES.md`, la sauvegarde. (`.claude/settings.json` était déjà modifié avant : laissé tel quel.)

## 4. Ce que voit le joueur

- Dès l'ouverture du panneau : un palier à viser, la date de fin, de quoi le score est fait, et le Colosse expliqué en une ligne.
- Un décret se lit en trois lignes : quoi faire, ce qu'on gagne, ce qu'on risque.
- Une carte de bâtiment fermé dit à quoi elle attend (« Tombe-maison ») et la bulle explique comment y arriver.
- Moins de lignes inutiles au début, une annonce de cadenas qui tient en trois lignes.
- Un chapitre « Les mots du royaume » qui traduit tout le vocabulaire en mots courants.

## 5. Résultats des tests

| Vérification | Résultat |
|---|---|
| Suite GUT complète | **759 tests, 759 réussis** (755 avant : +4 nouveaux tests). Une première passe a montré 1 échec, dû à une faute de frappe dans mon propre test ; corrigé, `test_hud` rejoué : 74 sur 74. |
| `test_architecture` (la règle n°1) | réussi |
| Projet (`--headless --quit`) | sans erreur de script |
| Captures du vrai jeu (1920 × 1080) | début de partie, an 2, Aide (« Les mots du royaume » et « Le but du jeu ») : rien ne sort de son panneau ni ne se chevauche ; le panneau grandit en hauteur mais tient. Captures dans le dossier temporaire de la session, non versionnées. |

## 6. Limites et problèmes non résolus

- **Pas de test humain** : le résultat reste à confirmer avec un vrai nouveau joueur.
- Le cadenas n'affiche plus « Fermé » sur la carte (le mot ne tenait pas dans la largeur). Le grisage et la bulle disent qu'il est fermé ; un petit cadenas dessiné serait plus clair (demande une icône : hors périmètre).
- Le premier message du journal reste une bulle qui s'efface : aucun encart permanent « But du jeu » n'a été ajouté (il aurait fallu un nouveau panneau).
- **Termes du jeu inchangés** (sceau, palier, sacrifice, souvenir, veillées, purification…) : on les explique, on ne les remplace pas. Les remplacer demande l'accord de Max (`THEME_MORTS.md`).
- Les bulles de la barre du haut (oboles, âmes, offrandes) et l'écran titre n'ont pas été retravaillés.
- Le tutoriel (étape « Le Roi Sans-Tête ») emploie encore le mot « sceau » sans le définir : il renvoie à l'Aide.
- Non traités faute de pouvoir être faits sans toucher aux règles : la contagion d'oubli « trop brutale » (`TODO.md` 26), « Ville vivante » trop facile.

## 7. Pistes pour une deuxième mission

1. **Essayer avec 2 ou 3 nouveaux joueurs** (questionnaire de `test_amis/`) pour mesurer si le but et les décrets sont enfin compris.
2. **Un rappel permanent du but** : une ligne fixe sous la date (« An 2 / 10 · score ») ou un encart replié dans le panneau.
3. **Un cadenas dessiné** sur les cartes fermées (icône, une demande de ressource).
4. **Les infobulles de la barre du haut** : une phrase par pastille (oboles, âmes, offrandes, mécontentement, sacrifice).
5. **La Fiche d'un bâtiment** : dire pourquoi il est « à l'arrêt » ou « froid » (déjà noté `TODO.md` 8a).
6. **Le tutoriel** : une étape sur le sceau et le Colosse avec la vraie mise en scène, sans fenêtre obligatoire.
7. **Décision de Max** : remplacer « sceau » par un mot plus parlant (par exemple « jeton du Roi »), ou garder.

## 8. Pour revenir en arrière

Les six fichiers du jeu et le test sont les seules modifications : `git checkout -- godot/game godot/tests/test_hud.gd` les annule (sans toucher à `.claude/settings.json`).
