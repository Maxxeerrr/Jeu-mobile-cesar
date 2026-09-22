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
- Blé en réserve au départ : 0 *(précisé en S6)*

## 3. Bâtiments
Conseil : **tout en 1 × 1 case pour la V1**, c'est beaucoup plus simple à coder.

| Bâtiment | Coût | Rayon | Effet |
|---|---|---|---|
| Route | 5 | — | Relie les bâtiments |
| Parcelle d'habitation | 10 | — | Accueille une tente, qui peut évoluer |
| Puits | 40 | 3 | Fournit l'eau |
| Ferme de blé | 100 | — | Produit du blé chaque mois |
| Grenier | 150 | — | Stocke le blé de toute la ville |
| Marché | 120 | 5 | Fournit la nourriture si le grenier n'est pas vide |
| Temple | 200 | 5 | Fournit la religion |
| Théâtre | 250 | 6 | Fournit le divertissement |

- Un bâtiment doit-il toucher une route pour fonctionner ? **Non.**
  (Attention : les maisons, elles, ont besoin d'une route pour devenir une tente — voir section 4.)
- Démolir rembourse : **0 %**. On ne récupère rien.
- Entretien annuel des bâtiments : **aucun** en V1.

## 4. Maisons
| Niveau | Habitants max | Conditions pour y monter |
|---|---|---|
| Parcelle vide | 0 | — (une parcelle sans route reste vide) |
| Tente | 5 | Toucher une route |
| Maison | 12 | Eau + nourriture |
| Villa | 25 | Eau + nourriture + religion + divertissement |

- Les conditions se **cumulent** : une maison a toujours besoin de sa route,
  une villa a toujours besoin d'eau et de nourriture. *(précisé en S5)*
- « Toucher une route » se mesure comme les rayons, **en carré** : une route
  posée en diagonale touche la parcelle. *(précisé en S5)*
- Délai avant de monter d'un niveau : 2 mois avec les conditions remplies.
  On monte **un seul niveau à la fois**. *(validé par Max)*
- Descente : **immédiate** dès qu'une condition disparaît. La maison retombe
  directement au niveau qu'elle mérite encore. *(décidé en S5)*
- Habitants : une maison est **pleine dès qu'elle atteint son niveau** — elle
  compte toujours autant d'habitants que son maximum. *(validé par Max)*

## 5. Économie (par mois)
- Impôt : 1 denier par habitant
- Production d'une ferme : 20 unités de blé
- Capacité du grenier : 400 unités
- Consommation : 1 unité de blé pour 10 habitants
- Sans nourriture : les maisons perdent la condition « nourriture » (donc descendent)
- Ordre des étapes d'un mois : récolte des fermes → stockage au grenier →
  distribution des marchés → consommation → impôts → évolution des maisons.
  *(précisé en S6)*
- Capacité de stockage de la ville : 400 unités **par grenier**. Le blé récolté
  au-delà est perdu, et sans grenier tout le blé est perdu. *(validé par Max)*
- Démolir un grenier **détruit aussitôt** le blé qu'il gardait : la ville ne
  conserve que ce que ses greniers restants peuvent contenir. *(validé par Max)*
- « Le grenier n'est pas vide » se juge juste après la récolte du mois, avant la
  consommation : les marchés distribuent donc dès qu'il reste du blé.
  *(validé par Max)*
- La consommation est arrondie à l'unité supérieure : 12 habitants mangent
  2 unités. Si le stock ne suffit pas, la ville mange ce qu'elle a et le
  grenier tombe à zéro. *(précisé en S6)*

## 6. Temps
- 1 tick = 1 mois
- Durée d'un mois en vitesse x1 : 5 secondes
- Vitesses : pause, x1, x2

## 7. Scénario
- Victoire : atteindre 500 habitants avant la fin de l'an 10
- Défaite : trésor négatif pendant 6 mois d'affilée, ou an 10 terminé sans l'objectif

## 8. Décisions en suspens
*(Liste ici tout ce qui reste flou. La session 0 est terminée quand cette section est vide.)*
