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
- Trésor de départ : 1 500 deniers *(ajusté après checkpoint n°1, avant : 3 000)*
- Date de départ : an 1, mois 1
- Blé en réserve au départ : 0 *(précisé en S6)*

## 3. Bâtiments
Conseil : **tout en 1 × 1 case pour la V1**, c'est beaucoup plus simple à coder.

| Bâtiment | Catégorie | Coût | Rayon | Effet |
|---|---|---|---|---|
| Route | Base | 5 | — | Relie les bâtiments |
| Parcelle d'habitation | Base | 10 | — | Accueille une tente, qui peut évoluer |
| Ferme de blé | Vivres | 150 | — | Produit du blé chaque mois |
| Grenier | Vivres | 220 | — | Stocke le blé de toute la ville |
| Marché | Vivres | 180 | 5 | Fournit la nourriture si le grenier n'est pas vide |
| Puits | Santé | 60 | 3 | Fournit l'eau |
| Fontaine | Santé | 130 | 5 | Fournit l'eau, plus loin que le puits |
| Thermes | Santé | 280 | 4 | Fournit l'hygiène |
| Temple | Culture | 300 | 5 | Fournit la religion |
| Grand temple | Culture | 700 | 8 | Fournit la religion, plus loin |
| École | Culture | 250 | 4 | Fournit l'éducation |
| Théâtre | Culture | 380 | 6 | Fournit le divertissement |
| Arène | Culture | 800 | 8 | Fournit le divertissement, plus loin |
| Petit autel | Culture | 90 | 3 | Fournit la religion, à courte portée |
| Bassin public | Santé | 70 | 2 | Fournit l'eau, à très courte portée |
| Bains publics | Santé | 450 | 7 | Fournit l'hygiène, plus loin que les thermes |
| Forum | Culture | 650 | 10 | Fournit l'éducation, très loin |
| Odéon | Culture | 140 | 3 | Fournit le divertissement, à courte portée |

*(Coûts resserrés et 5 bâtiments ajoutés lors de la session d'ajustement après le
checkpoint fun n°1 — validé par Max.)*

Plusieurs bâtiments peuvent fournir le même service : c'est leur **propre**
rayon qui compte, pas celui du service.

- Un bâtiment doit-il toucher une route pour fonctionner ? **Non.**
  (Attention : les maisons, elles, ont besoin d'une route pour devenir une tente — voir section 4.)
- Démolir rembourse : **0 %**. On ne récupère rien.
- Entretien annuel des bâtiments : **aucun** en V1.
  *(⚠ la section 10 propose de remplacer cette ligne par un entretien mensuel ;
  tant que tu n'as pas validé la section 10, cette ligne reste vraie)*

## 4. Maisons
Les conditions sont **cumulatives** : chaque niveau exige tout ce qu'exigeaient
les précédents, plus ce qui est écrit dans sa ligne.

| Niveau | Habitants max | Ce qu'il faut **en plus** du niveau précédent |
|---|---|---|
| Parcelle vide | 0 | — (une parcelle sans route reste vide) |
| Tente | 5 | Toucher une route |
| Maison | 12 | Eau + nourriture |
| Villa | 25 | Religion + divertissement |
| Domus | 40 | Hygiène |
| Palais | 60 | Éducation |

- « Toucher une route » : seuls les **quatre côtés** comptent (haut, bas,
  gauche, droite). Une route posée en diagonale ne touche pas la parcelle.
  *(validé par Max)*
- Délai avant de monter d'un niveau : 2 mois avec les conditions remplies.
  On monte **un seul niveau à la fois**. *(validé par Max)*
- Descente : **immédiate** dès qu'une condition disparaît. La maison retombe
  directement au niveau qu'elle mérite encore. Aucun sursis. *(validé par Max)*
- Habitants : une maison est **pleine dès qu'elle atteint son niveau** — elle
  compte toujours autant d'habitants que son maximum. *(validé par Max)*

## 5. Économie (par mois)
- Impôt : 1 denier par habitant
- Production d'une ferme : 15 unités de blé *(ajusté après checkpoint n°1, avant : 20)*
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

## 8. Services

Une habitation reçoit un service quand un bâtiment qui le fournit la couvre
de son rayon. Les services de la V1 :

| Service | Fourni par |
|---|---|
| Eau | Puits, Fontaine, Bassin public |
| Nourriture | Marché (si le grenier n'est pas vide) |
| Religion | Temple, Grand temple, Petit autel |
| Divertissement | Théâtre, Arène, Odéon |
| Hygiène | Thermes, Bains publics |
| Éducation | École, Forum |

## 9. Décisions en suspens
*(Liste ici tout ce qui reste flou. La session 0 est terminée quand cette section est vide.)*

- **Section 10 (dépenses, famine, révolte) : brouillon de Claude, à valider ou
  corriger par Max avant la session S10.1.**

## 10. Dépenses, famine et révolte (session S10.1)

> ⚠ **BROUILLON DE CLAUDE — rien ici n'est validé.**
> Chaque valeur est une **proposition** calée sur l'économie actuelle
> (1 denier par habitant et par mois, objectif de 500 habitants).
> Corrige ce que tu veux. Une ligne n'est valable que quand elle porte
> *(validé par Max)*. Aucun chiffre de cette section ne sera codé avant.

### 10.1 Entretien mensuel des bâtiments
Chaque bâtiment coûte une petite somme **chaque mois**, environ 2 % de son prix.
Les routes et les parcelles ne coûtent rien.

| Bâtiment | Entretien par mois |
|---|---|
| Route, parcelle d'habitation | 0 |
| Ferme | 2 |
| Grenier | 3 |
| Marché | 2 |
| Puits | 1 |
| Fontaine | 2 |
| Thermes | 4 |
| Temple | 4 |
| Grand temple | 9 |
| École | 3 |
| Théâtre | 5 |
| Arène | 10 |

- L'entretien est prélevé à chaque mois, **même si le trésor ne suffit pas** :
  le trésor peut alors passer sous zéro.
- Les habitations (tente, maison, villa…) ne coûtent rien.
- Ordre du mois : l'entretien se paie juste après les impôts.

### 10.2 Trésor négatif
- Le trésor **peut** descendre sous zéro (dette).
- Construire reste refusé si l'argent manque : la dette ne vient que de
  l'entretien et du tribut.
- Défaite : **6 mois d'affilée** avec un trésor négatif (déjà écrit en section 7).
  Le compteur repart à zéro dès que le trésor est positif ou nul.

### 10.3 Tribut annuel à Rome
- Échéance : **au mois 12** de chaque année, **à partir de l'an 2** (l'an 1 est
  exempté, le temps de s'installer).
- Montant : **3 deniers par habitant**, comptés au moment de l'échéance.
- Le tribut est **prélevé automatiquement** sur le trésor (il peut le faire
  passer sous zéro).
- Un avertissement s'affiche **3 mois avant** l'échéance, avec le montant prévu.
- Pénalité : si le trésor est **insuffisant** au moment du prélèvement, le
  mécontentement augmente de **20** une fois.

### 10.4 Taux d'impôt (réglable par le joueur)
| Taux | Impôt par habitant et par mois | Effet sur le mécontentement |
|---|---|---|
| Bas | 0,5 denier (arrondi vers le bas pour la ville entière) | −5 par mois |
| Normal *(valeur actuelle)* | 1 denier | 0 |
| Haut | 2 deniers | +5 par mois |

- Le taux de départ est **Normal**. On peut en changer à tout moment.

### 10.5 Famine
- On parle de famine quand la ville **n'a pas pu manger à sa faim** ce mois-ci
  (le blé manquait, voir `bleManquant`).
- Après **3 mois d'affilée** de famine, chaque mois de famine suivant fait
  **abandonner 10 % des habitations** (arrondi vers le haut, au moins 1) :
  elles redeviennent des **parcelles vides**.
- Le compteur de famine repart à zéro dès qu'un mois se passe sans manque.

### 10.6 Mécontentement
Une jauge pour toute la ville, de **0 à 100**, qui part à **0**.
Chaque mois, on additionne ce qui s'applique :

| Cause | Effet par mois |
|---|---|
| Famine ce mois-ci | +10 |
| Taux d'impôt haut | +5 |
| Taux d'impôt bas | −5 |
| Trésor négatif | +5 |
| Habitations sans eau (tente et plus) | +1 par habitation, **au plus +10** |
| Tribut impayé | +20, une seule fois (voir 10.3) |
| **Aucune cause positive ce mois-ci** | −3 (la ville se calme) |

La jauge reste toujours entre 0 et 100.

### 10.7 Révolte
- **À partir de 80** : les habitants refusent de payer. **Aucun impôt n'est
  encaissé** ce mois-ci (l'entretien, lui, reste dû).
- **À 100** : émeute. Chaque mois, **les 2 bâtiments les plus chers** de la
  ville (hors routes et habitations) sont **détruits**, et la jauge retombe à
  **60**.
- Le choix est **sans hasard** exprès : le hasard n'arrive qu'avec les
  imprévus de la session S10.2.

### 10.8 Ce que le joueur doit voir à l'écran
- Les **dépenses du mois** (entretien, et tribut quand il tombe).
- La **jauge de mécontentement**, avec son niveau d'alerte (avant 80 / à partir de 80).
- Le **taux d'impôt** choisi, avec un bouton pour le changer.
- Le **compte à rebours** du tribut.

### Questions pour toi, Max (tes réponses guident la session)
1. L'entretien à ~2 % te semble-t-il **trop dur** ou **trop doux** pour une
   ville qui démarre avec 3 000 deniers ?
2. Le tribut à **3 deniers par habitant** (le quart environ des impôts d'une
   année) : on le garde, ou on le veut plus violent ?
3. L'émeute détruit les bâtiments **les plus chers** : c'est cruel mais lisible.
   Tu préfères plutôt **les derniers construits** ?
