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
*(Remplacée par la section 13, validée : l'objectif de 500 habitants était trop facile.)*
- ~~Victoire : atteindre 500 habitants avant la fin de l'an 10~~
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

- Section 10 : validée par Max, prête pour S10.1.
- Section 11 : validée par Max, prête pour S10.2.
- Section 12 : validée par Max, prête pour S10.3.
- Section 13 : validée par Max, prête pour S12.

## 10. Dépenses, famine et révolte (session S10.1)

> **Section validée par Max** (*validé par Max*, tout le contenu ci-dessous) : entretien,
> dette, tribut, taux d'impôt, famine, mécontentement, révolte.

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
| Petit autel | 2 |
| Bassin public | 1 |
| Bains publics | 9 |
| Forum | 13 |
| Odéon | 3 |

*(les 5 derniers : environ 2 % du prix, proposés par Claude, acceptés par Max)*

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

## 11. Imprévus (session S10.2)

> **Section validée par Max** (*validé par Max*, tout le contenu ci-dessous) :
> incendies, poste de vigiles, crue, mauvaise récolte, épidémie, effondrement.
> Chiffres proposés par Claude, corrigés puis acceptés par Max.

Rappel : 1 mois = 5 secondes en ×1, une partie dure au plus 10 ans (120 mois).
Les chances sont données **par mois**, sauf mention contraire.

### 11.1 Incendies
- Chaque mois, chaque bâtiment (habitations occupées comprises, **hors routes
  et parcelles vides**) a **1 %** de chance de prendre feu.
  *(une ville de 50 bâtiments : environ 6 départs de feu par an ; relevé
  depuis 0,5 %, jugé trop rare par Max)*
- **Aucun nouveau départ de feu pendant la 1re année** de la partie (an 1) :
  les vigiles coûtent cher, le joueur a le temps de s'installer. *(décidé par
  Max après son essai : tous ses bâtiments brûlaient dès le début)* Les
  incendies commencent à l'an 2.
- **Protection par l'eau** : ce risque est **divisé par 2** si le bâtiment est
  dans le rayon d'un puits, d'une fontaine ou d'un bassin public, **ou** à
  **2 cases ou moins** d'une case d'eau (la rivière). Les deux ne se cumulent pas.
- **Un feu dure 1 mois** : le bâtiment en feu est marqué à l'écran. À la fin
  du mois suivant :
  - s'il est dans le rayon d'un **poste de vigiles**, le feu est éteint, le
    bâtiment est sauvé ;
  - sinon il est **détruit** (la case redevient vide, comme une démolition
    sans remboursement), et chacun de ses **4 voisins** (haut, bas, gauche,
    droite) a **25 %** de chance de prendre feu à son tour.
- Le joueur a donc **un mois pour réagir** : poser un poste de vigiles à portée.

**Nouveau bâtiment :**

| Bâtiment | Catégorie | Coût | Rayon | Entretien par mois | Effet |
|---|---|---|---|---|---|
| Poste de vigiles | Sécurité *(nouvelle catégorie du menu, choix de Max)* | 100 | 4 | 2 | Éteint les feux dans son rayon |

### 11.2 Crue de la rivière
- Une ferme **au bord de l'eau** (qui touche une case d'eau par l'un de ses
  4 côtés) produit **20** unités de blé par mois au lieu de 15.
- Chaque année, au **mois 4**, **20 %** de chance de crue.
- Pendant une crue, chaque ferme au bord de l'eau est **inondée** : elle ne
  produit **rien pendant 3 mois**. Elle n'est pas détruite.
- La crue est annoncée à l'écran, avec les fermes inondées mises en évidence.

### 11.3 Mauvaise récolte
- Chaque année, au **mois 1**, **15 %** de chance de mauvaise récolte.
- Pendant **toute l'année**, chaque ferme produit **moitié moins** (arrondi
  vers le bas : 15 → 7, 20 → 10).
- Annoncée dès le mois 1 : le joueur sait qu'il devra puiser dans ses greniers.
- Une crue et une mauvaise récolte peuvent tomber la même année.

### 11.4 Épidémie
- Une habitation est **dans un quartier dense** quand il y a au moins
  **8 autres habitations occupées** à **2 cases ou moins** d'elle (carré de
  5 × 5 autour d'elle).
- Chaque mois, chaque habitation **dense et sans hygiène** (aucun thermes ni
  bains publics à portée) a **2 %** de chance de déclencher une épidémie.
- Épidémie : cette habitation et **toutes les habitations occupées sans
  hygiène à 2 cases ou moins** sont **abandonnées** (elles redeviennent des
  parcelles vides, comme pour la famine).
- Une habitation avec l'hygiène n'est jamais touchée.

### 11.5 Effondrement
- Concerne tous les bâtiments **hors routes et habitations**.
- Chaque bâtiment a un **âge** en mois, qui part de 0 à sa construction et
  augmente de 1 chaque mois. *(âge suivi : choix de Max)*
- **Durée de vie : 60 mois** (5 ans), la même pour tous. Au-delà, le bâtiment
  est **vieux** : il a **2 %** de chance par mois de s'effondrer.
- **Mal entretenu** : tant que le **trésor est négatif**, ce risque est
  **doublé** pour les vieux bâtiments (4 %), et les bâtiments **jeunes** ont
  aussi **2 %** de chance par mois de s'effondrer.
- Un bâtiment effondré est **détruit** (case vide, aucun remboursement).
- Pas de réparation en V1 : pour rajeunir un bâtiment, on le démolit et on le
  reconstruit (à plein prix).
- La fiche d'info d'un bâtiment affiche son âge, et « vieux » quand il a
  dépassé sa durée de vie.

### 11.6 Hasard et annonces
- Tout le hasard passe par **une seule petite fonction** ; dans les tests, on
  lui donne des tirages fixés pour que tout soit reproductible.
- Ordre du mois : les imprévus arrivent **au début du mois**, avant la récolte
  (pour qu'une crue ou une mauvaise récolte compte dès ce mois-ci). Les
  incendies à éteindre ou détruire sont réglés au même moment.
- Chaque imprévu est **annoncé** à l'écran (message) et ses cases sont **mises
  en évidence** sur la carte.

### Réponses de Max (premier tour)
1. Feu à 0,5 % : trop rare → **relevé à 1 %**.
2. Effondrement : **suivre l'âge** → durée de vie de 60 mois ajoutée.
3. Poste de vigiles : nouvelle catégorie **« Sécurité »**.
4. Épidémie : **on garde** l'abandon des voisines sans hygiène.

Les deux chiffres ajoutés ensuite (**1 %** de feu, **60 mois** de durée de vie)
ont été validés par Max.

## 12. Nuisances et main-d'œuvre (session S10.3)

> **Section validée par Max** (*validé par Max*, tout le contenu ci-dessous) :
> chiffres proposés par Claude, acceptés tels quels (réponses : 1 oui, 2 oui,
> 3 oui, 4 priorité fixe).

Le but : obliger à **réfléchir au placement** (séparer quartiers riches et
quartiers de travail) et empêcher de **construire tous les services d'un coup**
sans habitants pour les faire tourner.

### 12.1 Nuisances
Certains bâtiments gênent les habitations voisines : bruit, odeurs, poussière.

| Bâtiment nuisible | Rayon de nuisance | Niveau maximum d'une habitation gênée |
|---|---|---|
| Ferme | 2 | Maison |
| Grenier | 2 | Maison |
| Marché | 1 | Villa |

- Une habitation **dans le rayon** (distance mesurée en carré, comme les
  services) ne peut pas monter au-dessus du niveau indiqué.
- Si plusieurs nuisances la touchent, c'est **la plus sévère** qui compte.
- Une habitation déjà plus haute **redescend immédiatement** au niveau permis
  (comme quand un service disparaît).
- Le marché a un petit rayon exprès : il doit rester près des maisons pour les
  nourrir (rayon 5), mais pas collé à une villa.
- La fiche d'info d'une habitation dit **quel bâtiment la bloque**.

### 12.2 Main-d'œuvre
- **Travailleurs disponibles** = la moitié des habitants de la ville, arrondie
  vers le bas (les autres sont enfants, anciens…).
- Chaque bâtiment a besoin d'un nombre fixe de travailleurs :

| Bâtiment | Travailleurs |
|---|---|
| Route, parcelle | 0 |
| Puits, bassin public, petit autel | 0 *(on se sert soi-même)* |
| Ferme | 6 |
| Grenier | 3 |
| Marché | 4 |
| Fontaine | 2 |
| Thermes | 6 |
| Bains publics | 10 |
| Temple | 4 |
| Grand temple | 10 |
| École | 5 |
| Forum | 12 |
| Théâtre | 6 |
| Odéon | 3 |
| Arène | 12 |
| Poste de vigiles | 4 |

- Un bâtiment qui n'a **pas tous ses travailleurs est à l'arrêt** (pas de
  demi-mesure) :
  - ferme à l'arrêt → ne produit rien ;
  - grenier à l'arrêt → ne reçoit pas la récolte du mois (son blé déjà stocké reste) ;
  - service à l'arrêt (marché, fontaine, temple…) → ne couvre personne ;
  - vigiles à l'arrêt → n'éteignent pas les feux.
- L'**entretien reste dû**, même à l'arrêt.
- **Qui reçoit les travailleurs en premier** quand il en manque :
  1. Vivres (fermes, greniers, marchés) ;
  2. Eau (fontaines) ;
  3. Sécurité (vigiles) ;
  4. Hygiène (thermes, bains) ;
  5. Culture (temples, écoles, théâtres…).
  À priorité égale : dans l'ordre de lecture de la carte (haut-gauche d'abord),
  sans hasard. Chaque bâtiment, dans cet ordre, prend ses travailleurs s'il en
  reste assez ; sinon il est à l'arrêt, et on passe au suivant (un petit
  bâtiment plus loin dans la liste peut donc encore tourner).
- Le calcul se fait **au début de chaque mois**, après les imprévus.

### 12.3 Ce que le joueur doit voir à l'écran
- Dans la barre du haut : **Travailleurs : utilisés / disponibles**, en
  couleur d'alerte s'il en manque.
- Un bâtiment à l'arrêt est **grisé** sur la carte.
- Sa fiche d'info dit : « À l'arrêt : il manque N travailleurs ».
- La fiche d'une habitation bloquée dit : « Bloquée au niveau Maison : ferme trop proche ».

### Réponses de Max
1. Nuisances telles que proposées : **oui** (pas d'autre bâtiment nuisible).
2. Travailleurs = la moitié des habitants : **oui**.
3. Puits, bassins et petits autels sans travailleurs : **oui**.
4. Priorité : **fixe**.

## 13. Scénario, victoire et défaite (session S12)

> **Section validée par Max** (*validé par Max*, avec ses réponses en bas) :
> elle remplace la section 7.

### 13.1 Ce que j'ai mesuré (pour choisir l'objectif)
Un « joueur » automatique, appliqué mais imparfait (outil `godot/outils/simuler_partie.gd` ;
il ne pose pas de vigiles, ne gère pas les crises), construit une ville par
quartiers et joue 10 ans.

| Mesure | Résultat |
|---|---|
| 500 habitants | atteints en **moins de 2 ans** |
| 1 000 habitants | vers l'**an 3 ou 4** |
| Pic de population (3 parties) | 6 000 environ, **an 4 à 6** |
| Après le pic | la ville s'effondre (émeutes, famine) : le joueur automatique ne sait pas gérer les crises |
| Défaite par dette | **possible** : vue dans 1 partie sur 3 (an 3-4, à cause du tribut) |

Conclusion : 500 est bien trop facile ; la carte peut loger plusieurs milliers
d'habitants. Un humain moins efficace que ce joueur mettra plus longtemps.

### 13.2 Victoire (valeurs proposées)
| Réglage | Valeur proposée |
|---|---|
| Objectif de population | **1 500 habitants** *(alternatives : 1 000 plus facile, 2 500 plus dur)* |
| Date limite | **fin de l'an 10** (120 mois, inchangé) |
| Quand on vérifie | **à la fin de chaque mois**, juste après que le mois est passé |
| Faut-il tenir l'objectif plusieurs mois ? | **Non** : atteindre le chiffre une fois suffit |
| Après la victoire | l'écran propose **« Continuer à jouer »** (partie libre, sans fin) ou **« Nouvelle partie »** |

### 13.3 Titres selon la rapidité
**Abandonnés** (Max : « pas utile »).

### 13.4 Défaite (valeurs proposées)
1. **Dette** : trésor négatif **6 mois d'affilée** *(inchangé, section 10.2)*.
2. **Temps écoulé** : l'an 10 est terminé sans avoir atteint l'objectif *(inchangé)*.
3. **Ville vidée** *(nouveau)* : après avoir dépassé **100 habitants**, la population
   tombe sous **10 habitants** pendant **6 mois d'affilée**. Sans cela, une ville
   détruite par la famine ou les émeutes continuerait à « jouer » pour rien.

Si deux fins arrivent le même mois (par exemple l'objectif atteint **et** le 6e
mois de dette) : **la victoire passe en premier**.

### 13.5 Écrans de fin
- **Victoire** : « Victoire ! » + le titre (13.3), puis les chiffres de la partie :
  année et mois de la victoire, population, trésor, nombre de bâtiments.
  Boutons : *Continuer à jouer*, *Nouvelle partie*.
- **Défaite** : la raison (dette, temps écoulé, ville vidée), les mêmes chiffres,
  et le **plus gros nombre d'habitants atteint**. Bouton : *Nouvelle partie*.
- Le temps est **en pause** pendant l'écran. Si on ferme le jeu sur cet écran,
  il **réapparaît au relancement** (la fin est sauvegardée).
- En partie libre (après « Continuer »), seule la défaite par dette et la ville
  vidée peuvent encore arriver ; plus de date limite.

### 13.6 À l'écran pendant la partie
- La barre du haut affiche **« Objectif : 1 500 hab. avant l'an 10 »** (population
  actuelle / objectif), et passe en couleur d'alerte pendant les **12 derniers mois**.

### Réponses de Max
1. Objectif de **1 500 habitants** : oui.
2. Titres : **non** (pas utile).
3. Défaite « ville vidée » (100 / 10 / 6 mois) : **oui, on testera**.
4. « Continuer à jouer » après la victoire : **oui**.
5. La victoire passe en premier en cas d'égalité : **oui**.

