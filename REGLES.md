# REGLES.md — Règles du jeu (V1)

> Les chiffres ci-dessous sont des **exemples de départ** : ajuste-les.
> Remplace chaque « À DÉCIDER » par ton choix.
> **Tout ce qui n'est pas écrit ici n'existe pas dans la V1.**

## 1. Carte
- Taille : 32 × 32 cases
- Terrains : herbe (constructible), eau (non constructible), rochers (non constructible)
- Carte de départ : **fixe** — toujours la même carte 32 × 32, avec une rivière qui traverse et quelques rochers.
- Mesure des rayons : **carré** autour du bâtiment — une case en diagonale compte comme une case de distance.

## 2. Départ
- Trésor de départ : 3 000 deniers
- Date de départ : an 1, mois 1

## 3. Bâtiments
Conseil : **tout en 1 × 1 case pour la V1**, c'est beaucoup plus simple à coder.

| Bâtiment | Catégorie | Coût | Rayon | Effet |
|---|---|---|---|---|
| Route | Base | 5 | — | Relie les bâtiments |
| Parcelle d'habitation | Base | 10 | — | Accueille une tente, qui peut évoluer |
| Ferme de blé | Vivres | 100 | — | Produit du blé chaque mois |
| Grenier | Vivres | 150 | — | Stocke le blé de toute la ville |
| Marché | Vivres | 120 | 5 | Fournit la nourriture si le grenier n'est pas vide |
| Puits | Santé | 40 | 3 | Fournit l'eau |
| Fontaine | Santé | 90 | 5 | Fournit l'eau, plus loin que le puits |
| Thermes | Santé | 180 | 4 | Fournit l'hygiène |
| Temple | Culture | 200 | 5 | Fournit la religion |
| Grand temple | Culture | 450 | 8 | Fournit la religion, plus loin |
| École | Culture | 160 | 4 | Fournit l'éducation |
| Théâtre | Culture | 250 | 6 | Fournit le divertissement |
| Arène | Culture | 500 | 8 | Fournit le divertissement, plus loin |

Plusieurs bâtiments peuvent fournir le même service : c'est leur **propre**
rayon qui compte, pas celui du service.

- Un bâtiment doit-il toucher une route pour fonctionner ? **Non.**
  (Attention : les maisons, elles, ont besoin d'une route pour devenir une tente — voir section 4.)
- Démolir rembourse : **0 %**. On ne récupère rien.
- Entretien annuel des bâtiments : **aucun** en V1.

## 4. Maisons
Les conditions sont **cumulatives** : chaque niveau exige tout ce qu'exigeaient
les précédents, plus ce qui est écrit dans sa ligne.

| Niveau | Habitants max | Ce qu'il faut **en plus** du niveau précédent |
|---|---|---|
| Tente | 5 | Toucher une route |
| Maison | 12 | Eau + nourriture |
| Villa | 25 | Religion + divertissement |
| Domus | 40 | Hygiène |
| Palais | 60 | Éducation |

- Délai avant de monter d'un niveau : 2 mois avec les conditions remplies
- Descente : **immédiate** dès qu'une condition disparaît. Aucun sursis.

## 5. Économie (par mois)
- Impôt : 1 denier par habitant
- Production d'une ferme : 20 unités de blé
- Capacité du grenier : 400 unités
- Consommation : 1 unité de blé pour 10 habitants
- Sans nourriture : les maisons perdent la condition « nourriture » (donc descendent)

## 6. Temps
- 1 tick = 1 mois
- Durée d'un mois en vitesse x1 : 5 secondes
- Vitesses : pause, x1, x2

## 7. Scénario
- Victoire : atteindre 500 habitants avant la fin de l'an 10
- Défaite : trésor négatif pendant 6 mois d'affilée, ou an 10 terminé sans l'objectif

## 8. Services

Une habitation reçoit un service quand un bâtiment qui le fournit la couvre
de son rayon. Les services de la V1 :

| Service | Fourni par |
|---|---|
| Eau | Puits, Fontaine |
| Nourriture | Marché (si le grenier n'est pas vide) |
| Religion | Temple, Grand temple |
| Divertissement | Théâtre, Arène |
| Hygiène | Thermes |
| Éducation | École |

## 9. Décisions en suspens
*(Liste ici tout ce qui reste flou. La session 0 est terminée quand cette section est vide.)*
