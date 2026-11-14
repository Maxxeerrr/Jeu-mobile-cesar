# Comment lire les résultats (et quoi en conclure)

À ouvrir **après** avoir reçu les trois fichiers. Le verdict officiel reste celui de `outils/depouiller_test5s.py` (au moins 2 participants sur 3 à 3/3). Ce guide sert à comprendre **pourquoi**, et quoi faire ensuite.

## 1. Les trois commandes

```bash
python experimentation_visuelle/outils/rapport_test5s.py <dossier contenant resultats_P1.json, resultats_P2.json, resultats_P3.json>
```
Ouvre ensuite `rapport_test5s/rapport.md` : verdict, marques de chacun **sur l'image** (avec et sans la clé), réponses libres, conditions de passage.

## 2. Dans l'ordre : ce qu'on regarde

1. **Les avertissements** (verdict, en haut du rapport) : passage incomplet, durée hors de 4,85 à 5,15 s, écran peu lumineux, image réduite, fichier modifié. Un testeur touché par un avertissement sérieux se lit avec prudence.
2. **Les réponses libres, avant les scores.** Dans `Q0b`, ce que le testeur cite **en premier** est ce qui l'a le plus marqué. Le rapport donne le rang de la statue (1 = citée en premier). Coder à la main : église / ville / cimetière / château / statue ou roi / jeu / nuit ou brume / autre.
3. **Les marques sur l'image** (`q1_avec_cle.png`, `q2_avec_cle.png`, `q3_avec_cle.png`) : un testeur qui a cliqué n'importe où se voit tout de suite (marques éparpillées, très vite).
4. **Les scores par question**, puis le verdict.

## 3. Lire les combinaisons

| Ce qu'on observe | Ce que ça veut dire | À faire |
|---|---|---|
| **Q1 réussie par tous, statue citée en 1er dans Q0b** | Le Colosse s'impose au premier regard : le premier pilier de la vision (« le Roi se voit ») est tenu | Rien à changer |
| Q1 réussie, mais **statue jamais citée** dans Q0b | Il l'a retrouvée en cherchant sur l'image de pointage, pas à l'œil (c'est le biais de l'image floue, `AUDIT_BIAIS.md` §1) | Ne pas compter Q1 comme acquise ; si le zip « flou » a été utilisé, refaire avec le zip « neutre » |
| **Q1 ratée** | La statue n'attire pas l'œil : trop petite, trop sombre ou noyée | Étape 6 (Colosse) : halo d'or, échelle, place dégagée (`14` §10.4 : 99 % visible) ; vérifier d'abord l'écran du testeur |
| **Q2 réussie** | Le quartier servi se lit comme « vivant » | Rien à changer |
| **Q2 sur la case de la statue (E2 ou D2)** | Il a pris la statue et sa place pour « le plus de vie » : réponse défendable, non comptée | Pas un échec du jeu : la statue attire. Si **tous** font ça, le quartier servi manque de présence |
| **Q2 ratée ailleurs** | Le contraste entre quartier servi et quartier froid est trop faible | Étape 2 : le levier chiffré est d'**assombrir les quartiers froids** (rapport 1,4 → 2,4), pas d'ajouter de la lumière (`AUDIT_BIAIS.md` §2) |
| **Q3 sur la lande vide** (cases presque vides) | Il a lu « délaissé » comme « vide » | Défendable, non comptée. Dire dans le rapport final que la question reste ambiguë |
| **Q3 réussie mais Q2 ratée** | Normal : Q3 est facile au hasard (≈ 40 %). Ne rien en conclure | Se fier à Q1 et Q2 |
| **Tous à 0/3** | Soit l'image est illisible, soit l'écran était trop sombre | Regarder `Vérif. écran` et `Image affichée à` dans le rapport avant de conclure |
| **Verdict INCOMPLET** | Moins de 3 testeurs valides | En chercher un autre, nouveau code (P4), même zip |

## 3 bis. Le verdict n'est pas un chiffre magique

- 3 testeurs : **3/3 pour tous ou 0/3 pour tous est fiable ; 2/3 est ambigu** (une seule personne de plus peut inverser le résultat).
- Les testeurs sont des amis qui savent que tu testes quelque chose : ils veulent bien faire. Les réponses libres sont plus sincères que le pointage.
- Un résultat « réussi » valide **cette image** pour **ces gens**, pas la direction artistique pour toujours. Une seconde image est l'étape suivante si le test est concluant.

## 4. Après la lecture

1. Remplir `SUIVI_PARTICIPANTS.md` (score, remarques spontanées).
2. Noter le verdict dans `14_RESULTATS_ETAPE_0.md` §0 (critère C2).
3. Si **réussi** : G0 est complète, répondre à D5, D6, D9 (`15_DECISIONS_A_PRENDRE.md`) pour lancer l'étape 1.
4. Si **échoué** : corriger **la charte** (une valeur, une règle), puis refaire **cet essai seulement** : pas toute l'étape.
