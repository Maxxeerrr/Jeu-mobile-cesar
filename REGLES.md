# REGLES.md — Règles du jeu (V1)

> Les chiffres ci-dessous sont des **exemples de départ** : ajuste-les.
> Remplace chaque « À DÉCIDER » par ton choix.
> **Tout ce qui n'est pas écrit ici n'existe pas dans la V1.**

> **Vocabulaire du royaume des morts (T1, 2026-11-06, `THEME_MORTS.md`).** Seuls les mots
> ont changé, aucun chiffre. Les services gardent leur nom de code dans les tableaux :
> eau = **oubli**, nourriture = **offrandes**, religion = **souvenir**,
> divertissement = **veillées**, hygiène = **purification**, éducation = **registres**.
> « Maison » au sens général (une case habitée) = **habitation** ; « parcelle » = **terrain**.

## 1. Carte
- Taille : 48 × 48 cases *(agrandie le 2026-11-11, avant : 32 × 32)*
- Terrains : terre des morts (« herbe » dans le code, constructible), fleuve d'Oubli (« eau » dans le code, non constructible), rochers (non constructible)
- Carte de départ : **fixe** — toujours la même carte 48 × 48 : le fleuve d'Oubli qui serpente à l'ouest, un lac à l'est relié au fleuve par un bras, et des massifs de rochers. L'ancienne carte 32 × 32 en est le coin nord-ouest, inchangée.
- Mesure des rayons : **carré** autour du bâtiment — une case en diagonale compte comme une case de distance.

### 1.1 Déblayer un rocher (2026-11-18, demandé par Max après son test ; prix proposé par Claude, à valider)
- L'outil **Démolir** sur une case de rocher la **déblaie** : elle devient de la **terre des morts**, constructible.
- Prix : **30 oboles par case** (`COUT_DU_DEBLAIEMENT`). Sans assez d'oboles, le rocher reste.
- **« Retour »** défait le déblaiement : le rocher revient et les 30 oboles sont rendues.
- Le fleuve d'Oubli, lui, ne se déblaie pas.
- *Pourquoi 30 :* entre un chemin (5) et un puits (60). Un massif moyen (5 cases) coûte 150, le plus gros (11 cases)
  330, soit environ un cinquième du trésor de départ : possible dès le début, mais pas gratuit.

## 2. Départ
- Trésor de départ : **2 500 oboles** *(2026-11-21, choisi par Claude en autonomie après le premier testeur : « trop dur »,
  « on peut vite se retrouver bloqué » ; avant : 1 500, ajusté après checkpoint n°1 ; avant encore : 3 000)*. **À relire par Max.**
  Mesure (joueur automatique lent : 1 mois sur 3, 30 % gaspillé ; 3 parties, décrets joués) :
  avec 1 500, 2 parties sur 3 atteignent 5 000 âmes et **une ville reste bloquée à 3 010 âmes** ;
  avec 2 500, **3 sur 3** (an 5 m12 à an 7 m7), les trois remplissent la carte (environ 24 000 âmes), aucune bloquée.
  Un millier d'oboles en plus au départ laisse au débutant de quoi se tromper sans rester coincé.
- Date de départ : an 1, mois 1
- Offrandes en réserve au départ : 0 *(précisé en S6)*

## 3. Bâtiments
Conseil : **tout en 1 × 1 case pour la V1**, c'est beaucoup plus simple à coder.

| Bâtiment | Catégorie | Coût | Rayon | Effet |
|---|---|---|---|---|
| Chemin d'ombre | Base | 5 | — | Relie les bâtiments |
| Habitation (case à bâtir) | Base | 10 | — | Accueille un abri de brume, qui peut évoluer |
| Jardin d'asphodèles | Vivres | 150 | — | Produit des offrandes chaque mois |
| Entrepôt d'offrandes | Vivres | 220 | — | Stocke les offrandes de toute la ville |
| Marché des oboles | Vivres | 180 | 5 | Fournit les offrandes si l'entrepôt n'est pas vide |
| Puits d'oubli | Santé | 60 | 3 | Fournit l'oubli |
| Fontaine d'oubli | Santé | 130 | 5 | Fournit l'oubli, plus loin que le puits |
| Bains de flamme froide | Santé | 280 | 4 | Fournit la purification |
| Sanctuaire | Culture | 300 | 5 | Fournit le souvenir |
| Grand sanctuaire | Culture | 700 | 8 | Fournit le souvenir, plus loin |
| Salle des registres | Culture | 250 | 4 | Fournit les registres |
| Théâtre d'ombres | Culture | 380 | 6 | Fournit les veillées |
| Fosse des spectres | Culture | 800 | 8 | Fournit les veillées, plus loin |
| Autel du souvenir | Culture | 90 | 3 | Fournit le souvenir, à courte portée |
| Bassin d'oubli | Santé | 70 | 2 | Fournit l'oubli, à très courte portée |
| Grands bains de brume | Santé | 450 | 7 | Fournit la purification, plus loin que les bains de flamme froide |
| Tribunal des âmes | Culture | 650 | 10 | Fournit les registres, très loin |
| Salle des murmures | Culture | 140 | 3 | Fournit les veillées, à courte portée |

*(Coûts resserrés et 5 bâtiments ajoutés lors de la session d'ajustement après le
checkpoint fun n°1 — validé par Max.)*

Plusieurs bâtiments peuvent fournir le même service : c'est leur **propre**
rayon qui compte, pas celui du service.

- Un bâtiment doit-il toucher une route pour fonctionner ? **Non.**
  (Attention : les maisons, elles, ont besoin d'un chemin proche pour devenir un abri de brume — voir section 4.)
- Démolir rembourse : **0 %**. On ne récupère rien.
- « Retour » défait la dernière construction ou démolition **du mois en cours** seulement : dès qu'un mois passe,
  on ne peut plus rien défaire. *(Session J1, 2026-11-16, décidé par Claude en autonomie, à relire par Max ; avant :
  sans limite de temps, on récupérait 100 % du prix d'un bâtiment posé des années plus tôt.)*
- Entretien annuel des bâtiments : **aucun** en V1.
  *(⚠ la section 10 propose de remplacer cette ligne par un entretien mensuel ;
  tant que tu n'as pas validé la section 10, cette ligne reste vraie)*

## 4. Maisons
Les conditions sont **cumulatives** : chaque niveau exige tout ce qu'exigeaient
les précédents, plus ce qui est écrit dans sa ligne.

| Niveau | Âmes max | Ce qu'il faut **en plus** du niveau précédent |
|---|---|---|
| Habitation vide | 0 | — (une habitation sans chemin proche reste vide) |
| Abri de brume | 5 | Un chemin à 3 cases ou moins |
| Tombe-maison | 12 | Eau + nourriture |
| Caveau | 25 | Religion + divertissement |
| Mausolée | 40 | Hygiène |
| Palais d'ossements | 60 | Éducation |

- « Un chemin à 3 cases ou moins » : il suffit d'une case de chemin dans le **carré de 7 × 7** centré sur
  l'habitation (diagonales comprises). *(2026-11-21, décidé par Max après le premier testeur, qui ne comprenait
  pas pourquoi ses maisons ne grandissaient pas ; avant : toucher la route par un des quatre côtés, validé par Max.)*
  Mesure le jour même : le joueur automatique prudent gagne toujours 3 parties sur 3 (`simuler_partie_prudente.gd
  -- --parties 3`). Ses plans collent déjà les maisons aux chemins, donc la règle aide surtout le joueur humain.
- Délai avant de monter d'un niveau : 2 mois avec les conditions remplies.
  On monte **un seul niveau à la fois**. *(validé par Max)*
- Descente : dès qu'une condition disparaît, la maison descend **d'un niveau par mois**, jusqu'au niveau qu'elle
  mérite encore (comme la montée, un seul niveau à la fois). *(Session J3, 2026-11-16, décidé par Claude en autonomie,
  à relire par Max ; avant : « immédiate, aucun sursis », validé par Max. Raison mesurée en section 16.)*
- Âmes : une maison est **pleine dès qu'elle atteint son niveau** — elle
  compte toujours autant d'âmes que son maximum. *(validé par Max)*

## 5. Économie (par mois)
- Impôt : 1 denier par âme
- Production d'un jardin : **30** unités d'offrandes *(nuit 5, voir 22.1 ; avant : 15, et 20 avant le checkpoint n°1)*
- Capacité du entrepôt : 400 unités
- Consommation : 1 unité d'offrandes pour 10 âmes
- Sans nourriture : les maisons perdent la condition « nourriture » (donc descendent)
- Ordre des étapes d'un mois : récolte des jardins → stockage au entrepôt →
  distribution des marchés → consommation → impôts → évolution des maisons.
  *(précisé en S6)*
- Capacité de stockage de la ville : 400 unités **par entrepôt**. Les offrandes récoltées
  au-delà sont perdues, et sans entrepôt toutes les offrandes sont perdues. *(validé par Max)*
- Démolir un entrepôt **détruit aussitôt** les offrandes qu'il gardait : la ville ne
  conserve que ce que ses entrepôts restants peuvent contenir. *(validé par Max)*
- « Le entrepôt n'est pas vide » se juge juste après la récolte du mois, avant la
  consommation : les marchés distribuent donc dès qu'il reste des offrandes.
  *(validé par Max)*
- La consommation est arrondie à l'unité supérieure : 12 âmes mangent
  2 unités. Si le stock ne suffit pas, la ville mange ce qu'elle a et le
  entrepôt tombe à zéro. *(précisé en S6)*

## 6. Temps
- 1 tick = 1 mois
- Durée d'un mois en vitesse x1 : **12 secondes depuis la nuit 5 (22.1)** ; avant : **15 secondes** *(2026-11-21, choisi par Claude en autonomie après le premier testeur :
  « beaucoup trop vite » ; avant : 10 secondes, décidé par Max le 2026-11-16 ; avant encore : 5 secondes)*. Une partie de
  10 ans dure 30 minutes en ×1, 15 minutes en ×2, sans compter les pauses. **À relire par Max.**
- Vitesses : pause, x1, x2
- Une **vraie partie neuve commence le temps arrêté** (comme le tutoriel) : le journal dit le but du règne (section 17) et
  comment lancer le temps *(2026-11-21, même retour du testeur ; aucune règle de simulation ne change)*.

## 7. Scénario
*(Remplacée par la section 13, validée : l'objectif de 500 âmes était trop facile.)*
- ~~Victoire : atteindre 500 âmes avant la fin de l'an 10~~
- Défaite : trésor négatif pendant 6 mois d'affilée, ou an 10 terminé sans l'objectif

## 8. Services

Une habitation reçoit un service quand un bâtiment qui le fournit la couvre
de son rayon. Les services de la V1 :

| Service | Fourni par |
|---|---|
| Eau | Puits d'oubli, Fontaine d'oubli, Bassin d'oubli |
| Nourriture | Marché des oboles (si l'entrepôt n'est pas vide) |
| Religion | Sanctuaire, Grand sanctuaire, Autel du souvenir |
| Divertissement | Théâtre d'ombres, Fosse des spectres, Salle des murmures |
| Hygiène | Bains de flamme froide, Grands bains de brume |
| Éducation | Salle des registres, Tribunal des âmes |

## 9. Décisions en suspens
*(Liste ici tout ce qui reste flou. La session 0 est terminée quand cette section est vide.)*

- Section 10 : validée par Max, prête pour S10.1.
- Section 11 : validée par Max, prête pour S10.2.
- Section 12 : validée par Max, prête pour S10.3.
- Section 13 : validée par Max, prête pour S12.

## 10. Dépenses, disette d'offrandes et troubles des ombres (session S10.1)

> **Section validée par Max** (*validé par Max*, tout le contenu ci-dessous) : entretien,
> dette, tribut, taux d'impôt, disette d'offrandes, mécontentement, troubles des ombres.

### 10.1 Entretien mensuel des bâtiments
Chaque bâtiment coûte une petite somme **chaque mois**, environ 2 % de son prix.
Les routes et les parcelles ne coûtent rien.

| Bâtiment | Entretien par mois |
|---|---|
| Chemin d'ombre, parcelle d'habitation | 0 |
| Jardin d'asphodèles | 2 |
| Entrepôt d'offrandes | 3 |
| Marché des oboles | 2 |
| Puits d'oubli | 1 |
| Fontaine d'oubli | 2 |
| Bains de flamme froide | 4 |
| Sanctuaire | 4 |
| Grand sanctuaire | 9 |
| Salle des registres | 3 |
| Théâtre d'ombres | 5 |
| Fosse des spectres | 10 |
| Autel du souvenir | 2 |
| Bassin d'oubli | 1 |
| Grands bains de brume | 9 |
| Tribunal des âmes | 13 |
| Salle des murmures | 3 |

*(les 5 derniers : environ 2 % du prix, proposés par Claude, acceptés par Max)*

- L'entretien est prélevé à chaque mois, **même si le trésor ne suffit pas** :
  le trésor peut alors passer sous zéro.
- Les habitations (abri de brume, maison, caveau…) ne coûtent rien.
- Ordre du mois : l'entretien se paie juste après les impôts.

### 10.2 Trésor négatif
- Le trésor **peut** descendre sous zéro (dette).
- Construire reste refusé si l'argent manque : la dette ne vient que de
  l'entretien et du tribut.
- Défaite : **6 mois d'affilée** avec un trésor négatif (déjà écrit en section 7).
  Le compteur repart à zéro dès que le trésor est positif ou nul.

### 10.3 Tribut annuel au Roi Sans-Tête
- Échéance : **au mois 12** de chaque année, **à partir de l'an 2** (l'an 1 est
  exempté, le temps de s'installer).
- Montant : **3 oboles par âme**, comptés au moment de l'échéance.
- Le tribut est **prélevé automatiquement** sur le trésor (il peut le faire
  passer sous zéro).
- Un avertissement s'affiche **3 mois avant** l'échéance, avec le montant prévu.
- Pénalité : si le trésor est **insuffisant** au moment du prélèvement, le
  mécontentement augmente de **20** une fois.

### 10.4 Taux d'impôt (réglable par le joueur)
| Taux | Impôt par âme et par mois | Effet sur le mécontentement |
|---|---|---|
| Bas | 0,5 denier (arrondi vers le bas pour la ville entière) | −5 par mois |
| Normal *(valeur actuelle)* | 1 denier | 0 |
| Haut | 2 oboles | +5 par mois |

- Le taux de départ est **Normal**. On peut en changer à tout moment.

### 10.5 Disette d'offrandes
- On parle de disette quand la ville **n'a pas pu manger à sa faim** ce mois-ci
  (les offrandes manquaient, voir `bleManquant`).
- Après **3 mois d'affilée** de disette, chaque mois de disette suivant fait
  **abandonner 10 % des habitations** (arrondi vers le haut, au moins 1) :
  elles redeviennent des **parcelles vides**.
- Le compteur de disette repart à zéro dès qu'un mois se passe sans manque.

### 10.6 Mécontentement
Une jauge pour toute la ville, de **0 à 100**, qui part à **0**.
Chaque mois, on additionne ce qui s'applique :

| Cause | Effet par mois |
|---|---|
| Disette d'offrandes ce mois-ci | +10 |
| Taux d'impôt haut | +5 |
| Taux d'impôt bas | −5 |
| Trésor négatif | +5 |
| Habitations sans eau (abri de brume et plus) | +1 par habitation, **au plus +10** |
| Tribut impayé | +20, une seule fois (voir 10.3) |
| **Aucune cause positive ce mois-ci** | −3 (la ville se calme) |

La jauge reste toujours entre 0 et 100.

### 10.7 Troubles des ombres
- **À partir de 80** : les âmes refusent de payer. **Aucun impôt n'est
  encaissé** ce mois-ci (l'entretien, lui, reste dû).
- **À 100** : troubles des ombres. Chaque mois, **les bâtiments les plus chers** de la
  ville (hors routes et habitations) sont **détruits**, et la jauge retombe à
  **60**. Combien : **3 % des bâtiments de la ville** (routes exceptées, maisons comprises), arrondi
  au-dessus, et **au moins 2** (2026-12-01, décision de Max : « 2 bâtiments quand on a 10 000 âmes, c'est peu » ;
  avant, toujours 2 ; à relire).
- Le choix est **sans hasard** exprès : le hasard n'arrive qu'avec les
  imprévus de la session S10.2.

### 10.8 Ce que le joueur doit voir à l'écran
- Les **dépenses du mois** (entretien, et tribut quand il tombe).
- La **jauge de mécontentement**, avec son niveau d'alerte (avant 80 / à partir de 80).
- Le **taux d'impôt** choisi, avec un bouton pour le changer.
- Le **compte à rebours** du tribut.

### Questions pour toi, Max (tes réponses guident la session)
1. L'entretien à ~2 % te semble-t-il **trop dur** ou **trop doux** pour une
   ville qui démarre avec 3 000 oboles ?
2. Le tribut à **3 oboles par âme** (le quart environ des impôts d'une
   année) : on le garde, ou on le veut plus violent ?
3. Les troubles des ombres détruit les bâtiments **les plus chers** : c'est cruel mais lisible.
   Tu préfères plutôt **les derniers construits** ?

## 11. Imprévus (session S10.2)

> **Section validée par Max** (*validé par Max*, tout le contenu ci-dessous) :
> flammes errantes, poste de gardiens, malédiction du Passeur, offrandes gâtées, contagion d'oubli, éboulement.
> Chiffres proposés par Claude, corrigés puis acceptés par Max.

Rappel : 1 mois = 15 secondes en ×1 (10 secondes avant le 2026-11-21, 5 avant le 2026-11-16), une partie dure au plus 10 ans (120 mois).
Les chances sont données **par mois**, sauf mention contraire.

### 11.1 Flammes errantes
- Chaque mois, chaque bâtiment (habitations occupées comprises, **hors routes
  et parcelles vides**) a **1 %** de chance de prendre feu.
  *(une ville de 50 bâtiments : environ 6 départs de feu par an ; relevé
  depuis 0,5 %, jugé trop rare par Max)*
- **Aucun nouveau départ de feu pendant la 1re année** de la partie (an 1) :
  les gardiens coûtent cher, le joueur a le temps de s'installer. *(décidé par
  Max après son essai : tous ses bâtiments brûlaient dès le début)* Les
  flammes errantes commencent à l'an 2.
- **Protection par l'eau** : ce risque est **divisé par 2** si le bâtiment est
  dans le rayon d'un puits, d'une fontaine ou d'un bassin public, **ou** à
  **2 cases ou moins** d'une case d'eau (le fleuve d'Oubli). Les deux ne se cumulent pas.
- **Un feu dure 1 mois** : le bâtiment en feu est marqué à l'écran. À la fin
  du mois suivant :
  - s'il est dans le rayon d'un **poste de gardiens**, le feu est éteint, le
    bâtiment est sauvé ;
  - sinon il est **détruit** (la case redevient vide, comme une démolition
    sans remboursement), et chacun de ses **4 voisins** (haut, bas, gauche,
    droite) a **25 %** de chance de prendre feu à son tour.
- Le joueur a donc **un mois pour réagir** : poser un poste de gardiens à portée.

**Nouveau bâtiment :**

| Bâtiment | Catégorie | Coût | Rayon | Entretien par mois | Effet |
|---|---|---|---|---|---|
| Poste des gardiens | Sécurité *(nouvelle catégorie du menu, choix de Max)* | 100 | 4 | 2 | Éteint les feux dans son rayon |

### 11.2 Malédiction du Passeur
*(Refaite le 2026-11-18, choix de Max : « près du fleuve », « à l'arrêt 3 mois », « remplacer la grande malédiction
annuelle ». Avant : au mois 4, 20 % de chance que **tous** les jardins au bord de l'eau ne produisent rien pendant 3 mois.)*
- Un jardin **au bord de l'eau** (qui touche une case d'eau par l'un de ses
  4 côtés) produit **20** unités d'offrandes par mois au lieu de 15.
- Le Passeur rôde sur le fleuve. **Chaque mois, à partir de l'an 2**, il a **20 %** de chance de maudire
  **un seul bâtiment**, tiré au sort parmi ceux qui sont **à 2 cases ou moins d'une case d'eau** (carré de
  5 × 5), **hors chemins et habitations**, et qui ne sont pas déjà maudits. S'il n'y en a aucun, rien n'arrive.
- **Il vise d'abord les jardins** *(2026-11-18, choix de Max)* : s'il y a au moins un jardin d'asphodèles parmi ces
  bâtiments, il tire au sort parmi les jardins seulement ; sinon, parmi les autres.
- Le bâtiment maudit est **à l'arrêt pendant 4 mois** : il ne fonctionne plus (un jardin ne produit rien, un
  service ne sert plus personne, un entrepôt ne reçoit plus rien, les gardiens n'éteignent plus rien). Ses
  travailleurs vont ailleurs, comme pour un bâtiment au repos (section 20) ; son entretien reste dû. Il n'est pas
  détruit et repart tout seul. **Il n'y a rien à faire** : c'est un risque, à mettre en balance avec les jardins
  plus riches au bord de l'eau.
- La malédiction est annoncée à l'écran : on voit le Passeur frapper le bâtiment de sa lanterne.
- *Chiffres :* d'abord 8 % et 3 mois (environ une malédiction par an), puis **20 % et 4 mois** le jour même, à la
  demande de Max (« plus mordante ») : 2 à 3 malédictions par an, environ un bâtiment maudit à tout moment.
  Pas de malédiction la 1re année, comme pour les flammes errantes. Mesures au joueur automatique : voir 11.7.

### 11.3 Offrandes gâtées
- Chaque année, au **mois 1**, **15 %** de chance d'offrandes gâtées.
- Pendant **toute l'année**, chaque jardin produit **moitié moins** (arrondi
  vers le bas : 15 → 7, 20 → 10).
- Annoncée dès le mois 1 : le joueur sait qu'il devra puiser dans ses entrepôts.
- Une malédiction du Passeur et des offrandes gâtées peuvent tomber la même année.

### 11.4 Contagion d'oubli
- Une habitation est **dans un quartier dense** quand il y a au moins
  **8 autres habitations occupées** à **2 cases ou moins** d'elle (carré de
  5 × 5 autour d'elle).
- Chaque mois, chaque habitation **dense et sans hygiène** (aucun bains de flamme froide ni
  bains publics à portée) a **2 %** de chance de déclencher une contagion d'oubli.
- Contagion d'oubli : cette habitation et **toutes les habitations occupées sans
  hygiène à 2 cases ou moins** sont **abandonnées** (elles redeviennent des
  parcelles vides, comme pour la disette d'offrandes).
- Une habitation avec l'hygiène n'est jamais touchée.

### 11.5 Éboulement
- Concerne tous les bâtiments **hors routes et habitations**.
- Chaque bâtiment a un **âge** en mois, qui part de 0 à sa construction et
  augmente de 1 chaque mois. *(âge suivi : choix de Max)*
- **Durée de vie : 60 mois** (5 ans), la même pour tous. Au-delà, le bâtiment
  est **vieux** : il a **1 %** de chance par mois de s'ébouler *(nuit 5, 22.1 ; avant : 2 %)*.
- **Mal entretenu** : tant que le **trésor est négatif**, ce risque est
  **doublé** pour les vieux bâtiments (4 %), et les bâtiments **jeunes** ont
  aussi **2 %** de chance par mois de s'ébouler.
- Un bâtiment effondré est **détruit** (case vide, aucun remboursement).
- Pas de réparation en V1 : pour rajeunir un bâtiment, on le démolit et on le
  reconstruit (à plein prix).
- La fiche d'info d'un bâtiment affiche son âge, et « vieux » quand il a
  dépassé sa durée de vie.

### 11.6 Hasard et annonces
- Tout le hasard passe par **une seule petite fonction** ; dans les tests, on
  lui donne des tirages fixés pour que tout soit reproductible.
- Ordre du mois : les imprévus arrivent **au début du mois**, avant la récolte
  (pour qu'une malédiction du Passeur ou des offrandes gâtées compte dès ce mois-ci). Les
  flammes errantes à éteindre ou détruire sont réglés au même moment.
- Ordre des tirages : feux en cours, nouveaux feux, offrandes gâtées, contagion d'oubli, éboulement, puis la
  malédiction du Passeur (2026-11-18 : passée en dernier quand elle est devenue mensuelle).
- Chaque imprévu est **annoncé** à l'écran (message) et ses cases sont **mises
  en évidence** sur la carte.

### 11.7 Mesure de la nouvelle malédiction (2026-11-18)
Joueur automatique prudent (`outils/simuler_partie_prudente.gd -- --parties 6`), même outil, avant puis après :

| | Ancienne (tous les jardins du bord, mois 4, 20 %) | Nouvelle (1 bâtiment, 8 % par mois) |
|---|---|---|
| 5 000 âmes, médiane | an 6 mois 9 | an 5 mois 9 |
| 20 000 âmes, médiane | an 8 mois 6 | an 7 mois 5 |
| Colosse fini, an médian | an 9 | an 8 |
| Score médian | 39 560 | 39 560 |

**La nouvelle malédiction est plus douce** : les villes grandissent environ **un an plus vite** (elle ne coupe plus
toute la récolte du bord de l'eau d'un coup, et le bâtiment maudit libère ses travailleurs). Le score ne bouge pas
(ce joueur atteint déjà tout). Seulement 6 parties : à confirmer. Si Max la veut plus mordante : monter la chance
(12 %), ou la durée (4 mois). À trancher dans une session d'ajustement.

**Ajustement du même jour (« plus mordante », Max)** — même outil, 6 parties par ligne :

| Réglage | 5 000 âmes (médiane) | 20 000 âmes (médiane) | Score médian |
|---|---|---|---|
| Ancienne règle (tous les jardins du bord) | an 6 mois 9 | an 8 mois 6 | 39 560 |
| 8 %, 3 mois, dès l'an 2 | an 5 mois 9 | an 7 mois 5 | 39 560 |
| 12 %, 4 mois, dès l'an 2 | an 5 mois 9 | an 7 mois 9 | 39 320 |
| 12 %, 4 mois, dès l'an 1 | an 5 mois 8 | an 7 mois 3 | 39 560 |
| **20 %, 4 mois, dès l'an 2 (gardé)** | **an 6 mois 1** | **an 7 mois 6** | **39 560** |

Ce que ça dit : **un bâtiment à la fois, ce joueur l'encaisse**, même souvent. L'ancienne règle pesait parce qu'elle
coupait *tous* les jardins du bord d'un coup, d'où une disette. Les chiffres seuls ne rendront pas la nouvelle aussi
dure ; pour cela il faudrait changer sa forme (par exemple viser d'abord les jardins, ou maudire 2 ou 3 bâtiments
voisins d'un coup) : une session de règle, pas d'ajustement. 20 % est gardé parce que c'est le plus lisible : le
Passeur frappe souvent, on le voit.

**Puis « il vise d'abord les jardins » (choix de Max, même jour)** — 20 %, 4 mois, 6 parties : 5 000 âmes à
**an 5 mois 8**, 20 000 à **an 7 mois 4**, score médian 39 540. **Presque rien ne change pour ce joueur
automatique**, et c'est lui qui l'explique : il pose jusqu'à 30 jardins, presque tous au bord du fleuve, et en
rajoute un dès que la récolte baisse. Perdre un jardin sur trente pendant 4 mois, il le compense aussitôt. Un joueur
humain, avec moins de jardins et moins de réflexes, sentira davantage chaque jardin maudit. **À juger en jouant**
(test de Max), pas avec cet outil.

### Réponses de Max (premier tour)
1. Feu à 0,5 % : trop rare → **relevé à 1 %**.
2. Éboulement : **suivre l'âge** → durée de vie de 60 mois ajoutée.
3. Poste des gardiens : nouvelle catégorie **« Sécurité »**.
4. Contagion d'oubli : **on garde** l'abandon des voisines sans hygiène.

Les deux chiffres ajoutés ensuite (**1 %** de feu, **60 mois** de durée de vie)
ont été validés par Max.

## 12. Nuisances et main-d'œuvre (session S10.3)

> **Section validée par Max** (*validé par Max*, tout le contenu ci-dessous) :
> chiffres proposés par Claude, acceptés tels quels (réponses : 1 oui, 2 oui,
> 3 oui, 4 priorité fixe).

Le but : obliger à **réfléchir au placement** (séparer quartiers riches et
quartiers de travail) et empêcher de **construire tous les services d'un coup**
sans âmes pour les faire tourner.

### 12.1 Nuisances
Certains bâtiments gênent les habitations voisines : bruit, odeurs, poussière.

| Bâtiment nuisible | Rayon de nuisance | Niveau maximum d'une habitation gênée |
|---|---|---|
| Jardin d'asphodèles | 2 | Tombe-maison |
| Entrepôt d'offrandes | 2 | Tombe-maison |
| Marché des oboles | 1 | Caveau |

- Une habitation **dans le rayon** (distance mesurée en carré, comme les
  services) ne peut pas monter au-dessus du niveau indiqué.
- Si plusieurs nuisances la touchent, c'est **la plus sévère** qui compte.
- Une habitation déjà plus haute **redescend immédiatement** au niveau permis
  (comme quand un service disparaît).
- Le marché a un petit rayon exprès : il doit rester près des maisons pour les
  nourrir (rayon 5), mais pas collé à un caveau.
- La fiche d'info d'une habitation dit **quel bâtiment la bloque**.

### 12.2 Main-d'œuvre
- **Travailleurs disponibles** = la moitié des âmes de la ville, arrondie
  vers le bas (les autres sont enfants, anciens…).
- Chaque bâtiment a besoin d'un nombre fixe de travailleurs :

| Bâtiment | Travailleurs |
|---|---|
| Chemin d'ombre, parcelle | 0 |
| Puits d'oubli, bassin public, petit autel | 0 *(on se sert soi-même)* |
| Jardin d'asphodèles | 6 |
| Entrepôt d'offrandes | 3 |
| Marché des oboles | 4 |
| Fontaine d'oubli | 2 |
| Bains de flamme froide | 6 |
| Grands bains de brume | 10 |
| Sanctuaire | 4 |
| Grand sanctuaire | 10 |
| Salle des registres | 5 |
| Tribunal des âmes | 12 |
| Théâtre d'ombres | 6 |
| Salle des murmures | 3 |
| Fosse des spectres | 12 |
| Poste des gardiens | 4 |

- Un bâtiment qui n'a **pas tous ses travailleurs est à l'arrêt** (pas de
  demi-mesure) :
  - jardin à l'arrêt → ne produit rien ;
  - entrepôt à l'arrêt → ne reçoit pas la récolte du mois (ses offrandes déjà stockées restent) ;
  - service à l'arrêt (marché, fontaine, sanctuaire…) → ne couvre personne ;
  - gardiens à l'arrêt → n'éteignent pas les feux.
- L'**entretien reste dû**, même à l'arrêt.
- **Qui reçoit les travailleurs en premier** quand il en manque :
  1. Vivres (jardins, entrepôts, marchés) ;
  2. Eau (fontaines) ;
  3. Sécurité (gardiens) ;
  4. Hygiène (bains de flamme froide, bains) ;
  5. Culture (sanctuaires, écoles, théâtres…).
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
- La fiche d'une habitation bloquée dit : « Bloquée au niveau Tombe-maison : jardin trop proche ».

### Réponses de Max
1. Nuisances telles que proposées : **oui** (pas d'autre bâtiment nuisible).
2. Travailleurs = la moitié des âmes : **oui**.
3. Puits d'oubli, bassins et petits autels sans travailleurs : **oui**.
4. Priorité : **fixe**.

## 13. Scénario, victoire et défaite (session S12)

> **Section validée par Max** (*validé par Max*, avec ses réponses en bas) :
> elle remplace la section 7.

### 13.1 Ce que j'ai mesuré (pour choisir l'objectif)
Un « joueur » automatique, appliqué mais imparfait (outil `godot/outils/simuler_partie.gd` ;
il ne pose pas de gardiens, ne gère pas les crises), construit une ville par
quartiers et joue 10 ans.

| Mesure | Résultat |
|---|---|
| 500 âmes | atteints en **moins de 2 ans** |
| 1 000 âmes | vers l'**an 3 ou 4** |
| Pic de population (3 parties) | 6 000 environ, **an 4 à 6** |
| Après le pic | la ville s'éboule (émeutes, disette d'offrandes) : le joueur automatique ne sait pas gérer les crises |
| Défaite par dette | **possible** : vue dans 1 partie sur 3 (an 3-4, à cause du tribut) |

Conclusion : 500 est bien trop facile ; la carte peut loger plusieurs milliers
d'âmes. Un humain moins efficace que ce joueur mettra plus longtemps.

### 13.2 Victoire (valeurs proposées)
| Réglage | Valeur proposée |
|---|---|
| Objectif de population | **5 000 âmes** *(relevé par Max le 2026-11-12, avant : 1 500 ; mesures en 13.7)* |
| Date limite | **fin de l'an 10** (120 mois, inchangé) |
| Quand on vérifie | **à la fin de chaque mois**, juste après que le mois est passé |
| Faut-il tenir l'objectif plusieurs mois ? | **Non** : atteindre le chiffre une fois suffit |
| Après la victoire | l'écran propose **« Continuer à jouer »** (partie libre, sans fin) ou **« Nouvelle partie »** |

### 13.3 Titres selon la rapidité
**Abandonnés** (Max : « pas utile »).

### 13.4 Défaite (valeurs proposées)
1. **Dette** : trésor négatif **6 mois d'affilée** *(inchangé, section 10.2)*.
2. **Temps écoulé** : l'an 10 est terminé sans avoir atteint l'objectif *(inchangé)*.
3. **Ville vidée** *(nouveau)* : après avoir dépassé **100 âmes**, la population
   tombe sous **10 âmes** pendant **6 mois d'affilée**. Sans cela, une ville
   détruite par la disette d'offrandes ou les émeutes continuerait à « jouer » pour rien.

Si deux fins arrivent le même mois (par exemple l'objectif atteint **et** le 6e
mois de dette) : **la victoire passe en premier**.

### 13.5 Écrans de fin
- **Victoire** : « Victoire ! » + le titre (13.3), puis les chiffres de la partie :
  année et mois de la victoire, population, trésor, nombre de bâtiments.
  Boutons : *Continuer à jouer*, *Nouvelle partie*.
- **Défaite** : la raison (dette, temps écoulé, ville vidée), les mêmes chiffres,
  et le **plus gros nombre d'âmes atteint**. Bouton : *Nouvelle partie*.
- Le temps est **en pause** pendant l'écran. Si on jardin le jeu sur cet écran,
  il **réapparaît au relancement** (la fin est sauvegardée).
- En partie libre (après « Continuer »), seule la défaite par dette et la ville
  vidée peuvent encore arriver ; plus de date limite.

### 13.6 À l'écran pendant la partie
- La barre du haut affiche **« Objectif : 5 000 hab. avant l'an 10 »** (population
  actuelle / objectif), et passe en couleur d'alerte pendant les **12 derniers mois**.

### 13.7 Objectif relevé à 5 000 âmes (2026-11-12, validé par Max)
Un joueur automatique prudent (`godot/outils/simuler_partie_prudente.gd` : gardiens,
reconstruction, travailleurs, sacrifice mis de côté) a joué 20 parties de 10 ans.

| Palier d'âmes | Partie la plus rapide | Médiane | Partie la plus lente |
|---|---|---|---|
| 1 500 (ancien objectif) | an 3, mois 11 | an 4, mois 4 | an 5, mois 1 |
| 4 000 | an 4, mois 12 | an 5, mois 4 | an 6, mois 2 |
| **5 000** | an 5, mois 2 | an 5, mois 6 | an 6, mois 5 |
| 7 000 | an 5, mois 8 | an 5, mois 11 | an 7, mois 1 |

1 500 âmes tombaient en moins de la moitié du temps. Max choisit **5 000 âmes** : le
joueur automatique y arrive vers le milieu de la partie, un humain garde de la marge.
La date limite (fin de l'an 10) et les défaites ne changent pas. Le sacrifice ne change
pas non plus : le trésor reste serré les quatre premières années.

### Réponses de Max
1. Objectif de **1 500 âmes** : oui. *(Relevé à **5 000 âmes** le 2026-11-12, voir 13.7.)*
2. Titres : **non** (pas utile).
3. Défaite « ville vidée » (100 / 10 / 6 mois) : **oui, on testera**.
4. « Continuer à jouer » après la victoire : **oui**.
5. La victoire passe en premier en cas d'égalité : **oui**.

## 14. L'audit du Roi Sans-Tête

> **Section validée par Max le 2026-11-12** (*validé par Max* : « Oui, code-le »), chiffres
> proposés par Claude à partir de `IDEES_MECANIQUES.md`. Codée en session C4.

Le but : une décision qui revient chaque année. Le Roi ne voit rien : c'est l'intendant
qui déclare combien d'âmes il administre. Il peut mentir, à ses risques.

### 14.1 La déclaration
- Chaque année où le sacrifice est dû (à partir de l'an 2), le joueur choisit sa
  déclaration dès que l'avertissement du sacrifice s'affiche (**3 mois avant**, donc du mois 9
  au mois 12, voir 10.3). Le temps ne s'arrête pas.
- Sans choix de sa part, la déclaration est **Honnête**. Le choix repart à Honnête chaque année.

| Déclaration | Âmes déclarées | Sacrifice payé | Chance de contrôle |
|---|---|---|---|
| Honnête | 100 % | 3 oboles par âme (inchangé) | 0 % |
| Arrangée | 75 % | les trois quarts | 25 % |
| Truquée | 50 % | la moitié | 50 % |

### 14.2 Le contrôle
- Le tirage se fait au mois 12, au moment du prélèvement, par le hasard du jeu (11.6).
- Si le contrôle tombe : le joueur paie le **sacrifice complet**, plus une **amende égale à
  deux fois la somme cachée**, et le mécontentement monte de **10** (les âmes ont honte).
- L'amende peut faire passer le trésor sous zéro, comme le sacrifice (10.3).
- Calcul : « Arrangée » rapporte en moyenne un huitième du sacrifice ; « Truquée » ne
  rapporte rien en moyenne, c'est un pari.

### 14.3 À l'écran
- Dans le panneau des objectifs, sous « Sacrifice » : un bouton porte la déclaration choisie ;
  un clic passe à la suivante. En dessous : la somme à payer, la chance de contrôle et l'amende risquée.
- Le journal annonce le résultat : pas de contrôle, ou contrôle avec l'amende payée.
- Mots affichés (validés par Max) : « déclaration », « contrôle », « amende »,
  « Honnête / Arrangée / Truquée ».

### 14.4 Laissé de côté pour l'instant
- Corrompre l'inspecteur (une décision de plus : à ajouter seulement si l'audit plaît).

### Réponses de Max
1. Les trois niveaux et leurs chances de contrôle : **oui**.
2. L'amende à deux fois la somme cachée, plus 10 de mécontentement : **oui**.
3. Les mots affichés : **oui**.

### Précisions de la session C4 (tranchées sans demander, à relire)
- Les âmes déclarées sont arrondies vers le bas (75 % de 25 âmes = 18 âmes).
- Le mécontentement du contrôle (+10) s'ajoute à celui du sacrifice impayé (+20) si l'amende vide le trésor.
- Une déclaration honnête ne tire aucun hasard.

## 15. Les décrets du Roi Sans-Tête

> **Section VALIDÉE par Max le 2026-11-15** (valeurs de départ, pénalité, mots), proposée par Claude. Les décisions de principe (un décret par an, sanction en
> tribut, cinq caprices mesurables, victoire inchangée) ont été acceptées par Max (« on part là-dessus ») ; **tous les
> chiffres sont des points de départ à calibrer par simulation**. Rien n'est codé. Les mots affichés (« décret »,
> « sceau ») sont à valider par Max. Idée d'origine : `IDEES_MECANIQUES.md`, idée 3.

Le but : un caprice du Roi, chaque année, qu'on peut satisfaire ou rater. Il vient s'ajouter à l'audit (section 14) sans
le remplacer : au mois 12 le joueur a une déclaration à choisir **et** un décret à tenir.

### 15.1 Le calendrier
- **Un décret par an, de l'an 2 à l'an 10** (l'an 1 est exempté, comme le tribut). Neuf décrets par partie.
- Il est **annoncé au mois 1** de l'année et **jugé au mois 12**, au moment du prélèvement du sacrifice.
- Le caprice de l'année est tiré parmi ceux de 15.2 par le hasard du jeu (11.6) ; **jamais le même deux années de suite**.
- Le décret de l'an 10 est jugé comme les autres (le mois 12 de l'an 10 existe avant la fin de la partie).

### 15.2 Les cinq caprices (première liste)
Chaque caprice est une condition vérifiée **au mois 12** sur la ville. Les valeurs vivent dans `godot/data/`.

| Caprice | Condition au mois 12 | Valeur de départ |
|---|---|---|
| Veillées | autant d'Autels du souvenir de **plus** qu'au mois 1 de l'année | 2 |
| Silence | **aucun** Bassin d'oubli posé pendant l'année (démolir ne compte pas) | 0 |
| Gardiens | Postes des gardiens présents | 3 |
| Ville vivante | part des maisons servies par **2 services ou plus** (les services déjà comptés par la simulation) | 40 % |
| Grande ville | gain d'âmes entre le mois 1 et le mois 12 | 20 % |

- Un bâtiment à l'arrêt (sans travailleurs) ne compte pas, comme pour les services (section 8).
- Si le joueur remplit déjà la condition le jour de l'annonce, le décret est **rempli d'avance** : il ne sera jugé qu'au mois 12
  (pas de récompense anticipée), pour qu'on ne puisse pas l'« oublier » en route.

### 15.3 Réussite et échec
| Au mois 12 | Effet |
|---|---|
| Décret respecté | un **sceau** est apposé (compteur « sceaux », 0 à 9). Aucun gain d'argent. |
| Décret raté | une **pénalité de 10 % du trésor** du mois 12 (mesuré **avant** le prélèvement du sacrifice, voir 15.7) est prélevée, et le mécontentement monte de **5**. *(Validé par Max le 2026-11-15 ; remplace « +25 % du sacrifice ».)* |

- La pénalité ne peut **pas, à elle seule**, faire passer le trésor sous zéro (elle est plafonnée à ce qui reste après le sacrifice et l'amende éventuelle) ; le sacrifice (10.3) et l'amende (14.2) le peuvent toujours. Le plafond ne s'applique pas au mécontentement (+5 reste dû).
- Les sceaux ne font **rien d'autre** pour l'instant : ils sont le futur Colosse (chaque sceau = un étage), qui viendra en
  session à part et ne change pas la règle de victoire.

### 15.4 À l'écran
- Dans le panneau des objectifs, sous « Sacrifice » : une carte du décret avec son nom, la condition, la jauge
  (« 1 / 2 ») et le mois d'échéance. Sans décret (an 1) : elle n'apparaît pas.
- Le journal annonce le décret au mois 1, puis « sceau apposé » ou « décret raté » au mois 12.
- Mots proposés : « décret », « sceau ». (À valider.)

### 15.5 Ce que cette section ne change pas
- La victoire (5 000 âmes avant la fin de l'an 10) et les trois défaites (section 13).
- L'audit (section 14), le tribut (10.3), les imprévus (section 11).

### 15.6 Points à trancher avant de coder (à lire)
1. **La pénalité est trop faible en fin de partie.** D'après `ROADMAP.md` (C9), l'argent déborde : trésor médian 31 000 oboles à
   l'an 6, 740 000 à l'an 10, et le sacrifice « ne pèse rien » face à l'impôt. Un sacrifice de 9 000 oboles + 25 % reste
   anodin. **À partir de l'an 6, ce décret ne coûterait presque rien.** Pistes : une pénalité qui monte avec les années
   (tribut × 25 % en l'an 2, ×1,5 en l'an 10), une part du trésor (par exemple 5 %), ou un coût en mécontentement bien plus
   fort (+15). Je recommande de **mesurer d'abord** (session de calibrage) avant de choisir.
2. « Tiède » vient de l'affichage (`game/carte_de_lumiere.gd`) : la condition « Ville vivante » devra se **recalculer dans
   `godot/sim/`** (nombre de services qui couvrent chaque maison), pas se lire à l'écran.
3. **Sauvegarde** : le décret en cours, le compteur de départ (Autels du mois 1, âmes du mois 1) et les sceaux doivent être
   sauvegardés.
4. **Le joueur automatique** (`outils/simuler_partie*.gd`) doit apprendre à jouer les décrets, sinon la mesure est faussée
   (il les raterait tous).

### 15.9 Mesure de la session D4 (2026-11-15) : le joueur automatique joue les décrets
Outil : `godot/outils/simuler_partie_prudente.gd -- --parties 20` (il joue les décrets : Autels et Postes posés près des
habitations, aucun Bassin pendant « Silence ») et `-- --sans-decrets` (il les ignore). 20 parties de 10 ans chacune.

| | Décrets joués | Décrets ignorés |
|---|---|---|
| Victoires | 20 sur 20 (médiane an 5 mois 7) | 20 sur 20 (médiane an 5 mois 8) |
| Sceaux par partie (sur 9) | 7 à 9, médiane 8 | 4 à 8, médiane 6 |
| Pénalités payées par partie | 0 à 122 664 oboles, médiane 45 119 | 383 à 192 954, médiane 107 004 |
| Trésor médian à l'an 10 | 663 420 oboles | 626 101 oboles (−6 %) |

| Caprice | Joués : tenus / ratés | Ignorés : tenus / ratés | Lecture |
|---|---|---|---|
| Veillées | 37 / 0 | 0 / 47 | le seul qui demande une action ; elle est bon marché |
| Silence | 40 / 0 | 34 / 0 | tenu sans rien faire |
| Gardiens | 34 / 0 | 31 / 0 | tenu sans rien faire (le joueur a 50 à 70 postes ; il en faut 3) |
| Ville vivante | 30 / 0 | 32 / 0 | tenu sans rien faire |
| Grande ville | 22 / 17 | 24 / 12 | **injouable en fin de partie** : la carte est pleine vers l'an 7 (22 560 âmes), +20 % devient impossible |

**Constat.** Les décrets, tels que chiffrés, n'ajoutent presque pas de tension : trois caprices sur cinq sont tenus sans
rien faire, un (Veillées) coûte deux Autels, un (Grande ville) est perdu d'avance après l'an 6. La victoire ne change pas.
La pénalité (10 % du trésor) coûte de l'argent, mais l'argent déborde après l'an 6 (problème C9 de `ROADMAP.md`) : rater
tous les décrets ne coûte que 6 % du trésor final. **Recalibrage à décider par Max (section 15.10, propositions).**

### 15.10 Propositions de recalibrage (à valider, rien n'est changé)
1. **Grande ville** : ne la tirer que de l'an 2 à l'an 6 (avant que la carte soit pleine).
2. **Gardiens, Ville vivante, Silence** : des cibles qui demandent un effort, à **mesurer d'abord** (une session de mesure
   de la valeur atteinte chaque année sans effort particulier, puis une cible un peu au-dessus). Pistes : Gardiens en
   proportion des habitations, Ville vivante à 60 ou 70 %, Silence élargi (aucun service d'eau posé ?).
3. **L'enjeu** : tant que l'argent déborde, une pénalité en argent ne pèse pas. Soit les sceaux comptent pour quelque
   chose (le Colosse, une victoire plus belle, ou une défaite à trop de décrets ratés), soit l'économie de fin de partie
   est resserrée (chantier C9, à part). C'est la décision la plus importante.

### 15.8 Précisions de la session D3 (codée le 2026-11-15, tranchées sans demander, à relire)
- **« Veillées » et « Silence » se comptent en solde** : on compare le nombre d'Autels (ou de Bassins) en marche au
  mois 12 à celui du mois 1. Conséquence pour « Silence » : démolir un Bassin puis en reposer un ne se voit pas
  (le solde est nul). C'est plus simple, et compatible avec le bouton « Retour » (une pose annulée ne laisse aucune trace).
- Un bâtiment à l'arrêt (faute de travailleurs) ne compte ni pour « Veillées », ni pour « Gardiens », ni dans la photo
  du mois 1 ; il ne couvre personne pour « Ville vivante » (comme partout ailleurs, section 8).
- « Ville vivante » : les habitations comptées sont celles qui ont au moins un habitant possible (une parcelle nue
  n'en est pas une) ; aucune habitation = décret raté.
- « Grande ville » : si la ville n'avait aucune âme au mois 1, la base est d'une âme (évite une division par zéro).
- Le tirage du caprice consomme un tirage du hasard du jeu (11.6) au mois 1 : les parties ne sont plus identiques
  tirage pour tirage à celles d'avant la section 15.
- Les tests de parité avec la V1 (`test_parite_typescript.gd`) désactivent les décrets par un interrupteur réservé aux
  tests (`Ville.decrets_ignores`), comme `main_d_oeuvre_ignoree` : ils vérifient les règles d'avant, inchangées.
- Premier effet mesuré, **joueur automatique qui ne joue pas les décrets** (prudent, 3 parties) : 3 victoires sur 3
  (an 5 mois 6 à 9, au lieu de mois 7 à 8) ; trésor final 639 000 à 672 000 oboles au lieu de 704 000 à 767 000 (−10 %
  environ). La vraie mesure, avec un joueur qui joue les décrets, est la session D4.

### 15.7 Calibrage de la pénalité (session D2, 2026-11-15, mesuré)
Mesure : joueur automatique prudent (`outils/simuler_partie_prudente.gd -- --parties 3`, impôt Normal, déclaration Honnête), 3 parties de
10 ans, toutes gagnées (5 000 âmes à l'an 5 mois 7-8). Valeurs de la partie 1 (les deux autres sont proches) ; trésor et sacrifice en oboles.

| An | Trésor avant prélèvement | Sacrifice | A : +25 % du sacrifice | B : 10 % du trésor |
|---|---|---|---|---|
| 2 | 2 700 | 1 920 | 480 (**62 %** du trésor restant) | 270 (35 %) |
| 3 | 3 978 | 2 880 | 720 (66 %) | 398 (36 %) |
| 4 | 9 651 | 7 191 | 1 798 (73 %) | 965 (39 %) |
| 5 | 26 559 | 19 746 | 4 936 (72 %) | 2 656 (39 %) |
| 6 | 80 148 | 48 663 | 12 166 (39 %) | 8 015 (25 %) |
| 7 | 261 952 | 66 855 | 16 714 (**9 %**) | 26 195 (13 %) |
| 8 | 416 337 | 67 680 | 16 920 (5 %) | 41 634 (12 %) |
| 9 | 597 869 | 67 680 | 16 920 (3 %) | 59 787 (11 %) |
| 10 | 767 118 | 63 210 | 15 802 (**2 %**) | 76 712 (11 %) |

Lecture : le point 15.6-1 était à moitié faux. Le sacrifice reste lourd en fin de partie (environ 67 000 oboles par an), mais
le trésor le dépasse de très loin dès l'an 7 (jusqu'à 10 fois). **La pénalité A (+25 % du sacrifice) est l'inverse de ce
qu'on veut** : elle prend près des deux tiers de ce qui reste à un joueur débutant (an 2 à 5, risque de dette puis de
défaite) et presque rien à un joueur installé (2 % à l'an 10). **B (10 % du trésor avant prélèvement)** pèse de façon
régulière (35 à 40 % de ce qui reste au début, environ 11 % à la fin), et se calcule sans autre donnée.

**Proposition (à valider) : pénalité = 10 % du trésor du mois 12, mesuré avant le prélèvement du sacrifice** (remplace « +25 % du
sacrifice » en 15.3 ; mécontentement +5 inchangé). Pour qu'un joueur déjà ruiné ne soit pas achevé par le décret, elle ne peut pas à
elle seule faire passer le trésor sous zéro (le sacrifice et l'amende de l'audit, eux, le peuvent toujours).
Limites de cette mesure : un seul profil de joueur (prudent, 3 parties), aucune partie avec décrets : l'effet sur le taux de
victoire se mesure en session D4, avec un joueur qui joue les décrets.

### Réponses de Max
1. Valeurs de départ des cinq caprices : **oui, telles quelles** (2026-11-15), à recalibrer en D4 · 2. Pénalité (point 15.6-1) : **10 % du trésor avant prélèvement, plafonnée au trésor restant : oui** (2026-11-15) · 3. Mots « décret » / « sceau » : **oui** (2026-11-15)

## 16. Équilibrage de la phase 1 du gameplay (sessions J2 et J3, 2026-11-16)

> Phase menée **en autonomie** par Claude (Max : « je te laisse prendre les décisions tout seul »), **à relire par Max**.
> Outil : `outils/simuler_partie_prudente.gd`. Trois profils de joueur : **rapide** (agit chaque mois, ne gaspille rien),
> **lent** (`--rythme 3 --gaspillage 30` : agit un mois sur trois, perd 30 % de ses impôts, plus proche d'un débutant),
> **très lent** (`--rythme 2 --gaspillage 50`).

### 16.1 L'argent déborde-t-il pendant la partie ? (J2) Non.
Trésor médian à la fin de chaque an (après le sacrifice), en oboles :

| An | Rapide | Lent (rythme 3) | Lent + gaspille 30 % |
|---|---|---|---|
| 2 | 780 | 585 | 459 |
| 4 | 2 231 | 4 385 | 1 755 |
| 5 | 5 742 | 10 523 | 3 511 |
| 6 | 16 664 | 31 303 | 3 909 |
| 7 | 132 919 | 126 756 | 7 106 |
| 8 | 314 779 | 313 619 | 11 073 |
| 10 | 613 637 | 532 546 | 91 990 |

- Tant que la ville se bâtit, **le trésor reste de l'ordre d'une obole par âme** : chaque obole repart en construction.
  L'argent est le frein de la croissance, ce qui est voulu.
- L'argent ne déborde qu'**une fois la carte pleine** (environ 22 500 âmes, an 7 à 8), donc **après la victoire** dans
  tous les profils (victoire médiane : an 5 mois 7 rapide, an 7 mois 4 lent).
- **Décision (J2) : on ne touche ni à l'impôt, ni au sacrifice, ni à l'entretien.** Les monter freinerait les joueurs lents,
  qui gagnent déjà tard (jusqu'à l'an 9) et frôlent parfois l'effondrement (16.2). Le débordement de la partie libre
  (après « Continuer à jouer ») se traitera en donnant de quoi dépenser (le Colosse, session D6), pas en taxant.

### 16.2 Le vrai trou mesuré : l'effondrement d'un coup (J2)
Partie 3 du profil lent : une disette de 2 mois à l'an 3 fait passer la ville de **920 âmes à 80 en un mois** (des palais
d'ossements qui tombent en abris de brume d'un coup, section 4 « descente immédiate »). La ville perd ses travailleurs,
le théâtre s'arrête, les maisons ne peuvent plus remonter : **bloquée 3 ans à 192 âmes** (voir `TODO.md`, point 12).

### 16.3 Remède (J3) : la descente progressive
- Une habitation qui ne remplit plus ses conditions descend **d'un niveau par mois** (`DonneesMaisons.NIVEAUX_PERDUS_PAR_MOIS = 1`),
  jusqu'au niveau qu'elle mérite encore. La montée restait déjà d'un niveau à la fois (après 2 mois).
- Une disette, un sanctuaire brûlé ou un puits démoli restent punis, mais le joueur a le temps de voir la fiche rouge
  et de réparer avant que tout tombe.
- Rien d'autre ne change : abandon des habitations après 3 mois de disette (10.5), mécontentement, troubles.

### 16.4 Mesure avant / après (J3)
| Profil | Avant (descente immédiate) | Après (un niveau par mois) |
|---|---|---|
| Rapide, 20 parties | 20 victoires, médiane an 5 mois 7 (D4) | **20 victoires**, médiane an 5 mois 7 (an 5 m3 à an 6 m8) |
| Lent, 6 parties | 6 victoires, an 6 m11 à **an 9 m7**, médiane an 7 m8 ; une ville bloquée 3 ans | 6 victoires, an 6 m11 à **an 8 m1**, médiane an 7 m4 ; aucun blocage |
| Très lent, 6 parties | 0 victoire ; **1 défaite par la dette**, 2 villes effondrées (920 → 70 et 920 → 192 âmes) | 0 victoire ; **aucun effondrement**, pic médian 1 920 âmes (avant 1 680), toutes à l'an 10 |

Lecture : le bon joueur n'y gagne rien (la victoire ne vient pas plus tôt) ; le joueur lent ne se fait plus achever par
un seul accident. Le joueur très lent (qui gaspille la moitié de ses impôts) perd toujours, mais **par le temps**, avec une
ville qui grandit, au lieu de s'effondrer. C'est la défaite qu'on veut pour un débutant : il comprend qu'il doit aller plus vite.

## 17. Une partie sans « victoire » : paliers, Colosse et score (proposée le 2026-11-16)

> **Direction validée par Max le 2026-11-16** : « la victoire à 5 000 âmes, c'est une bêtise qui va faire que les gens vont
> se lasser » ; un sceau = un étage du Colosse ; des décrets plus durs ; chaque étage rapporte un **petit** bonus.
> **Tous les chiffres ci-dessous sont des propositions de Claude**, à valider par Max puis à mesurer avec le joueur
> automatique. Rien n'est codé. Idée reprise en partie de l'ancienne conception V3.2
> (`experimentation_visuelle/01_BILAN_V3_2.md` : un étage demande son sceau **et** ses oboles).

### 17.1 La fin de partie
- La partie dure **10 ans**. À la fin du mois 12 de l'an 10 : écran de fin avec le **score** (17.5) et le meilleur score.
- **Il n'y a plus de victoire à 5 000 âmes**, ni de défaite « temps écoulé » (13.2 et 13.4-2 seront remplacés).
- On peut toujours perdre avant l'an 10 : **dette** 6 mois d'affilée, **ville vidée** (13.4, inchangés).
- Après l'écran de fin : « Nouvelle partie » ou « Continuer à jouer » (partie libre ; le score est figé).

### 17.2 Les paliers de la ville (objectifs de moyen terme)
| Palier | Âmes | Quand le joueur automatique l'atteint (rapide / lent, mesure J3) |
|---|---|---|
| 1 | 1 500 | an 4 m5 / an 5 m5 |
| 2 | 5 000 | an 5 m7 / an 7 m4 |
| 3 | 10 000 | an 6 m4 / an 8 m8 |
| 4 | 15 000 | an 6 m10 / an 9 m7 |
| 5 | 20 000 | an 7 m2 / an 9 m12 |
- Atteindre un palier : annonce dans le journal, et il compte dans le score. Le palier atteint est le plus haut **jamais**
  atteint (le perdre ensuite ne l'enlève pas).
- Noms (proposés par Claude à la demande de Max, 2026-11-16) : 1 **Hameau des ombres** · 2 **Bourg des âmes** ·
  3 **Cité des brumes** · 4 **Grande nécropole** · 5 **Capitale des morts**.

### 17.3 Le Colosse (objectif de long terme)
- Une statue du Roi Sans-Tête, sur un site fixe de la carte, en **6 étages** : socle, 4 étages, couronne (les 6 images de
  `experimentation_visuelle/scenario/colosse_six_etapes.png`).
- Chaque **sceau** gagné (15.3) donne le droit de bâtir **l'étage suivant**. L'étage se paie en oboles, **quand le joueur
  le décide** (un bouton) : un sceau gagné attend tant que l'étage n'est pas payé.
- Coût proposé : **500 / 2 000 / 5 000 / 12 000 / 25 000 / 50 000** oboles (94 500 en tout), à mesurer. Le Colosse devient
  ainsi la grande dépense de fin de partie (c'est là que l'argent débordait, 16.1).
- 9 décrets, 6 étages : on peut rater 3 décrets et terminer quand même le Colosse. Avec des décrets plus durs (17.6),
  le terminer doit être **un exploit**, pas la norme.

### 17.4 Le petit bonus de chaque étage (permanent, cumulé)
Proposition de départ, à mesurer ; chaque bonus touche une règle qui existe déjà :

| Étage | Bonus | Ordre de grandeur |
|---|---|---|
| 1 — Socle | Flammes errantes **−20 %** (11.1) | moins d'incendies |
| 2 | Jardins : **+2 offrandes** par mois (15 → 17) | +13 % de vivres |
| 3 | Sacrifice : **−10 %** (3 → 2,7 oboles par âme) | quelques centaines d'oboles par an au début |
| 4 | Mécontentement : **−1 par mois** en plus | la ville se calme plus vite |
| 5 | Impôt : **+5 %** | |
| 6 — Couronne | Les décrets ratés ne coûtent plus que **5 %** du trésor (au lieu de 10 %) | le Roi est satisfait |

*Précision (2026-11-22, mission 2) :* le −10 % de l'étage 3 s'applique au sacrifice **réellement payé**, quelle que soit la
déclaration (14) : 2,7 oboles par âme déclarée. Avant cette date, le code ne l'appliquait qu'au sacrifice complet d'un contrôle :
le bonus n'avait donc presque jamais d'effet (bug corrigé, test `test_le_bonus_du_sacrifice_joue_sur_le_sacrifice_paye`).

### 17.5 Le score (objectif d'une partie à l'autre)
Proposition simple, lisible par un joueur :
**score = âmes à la fin de l'an 10 + 1 000 par palier atteint + 2 000 par étage du Colosse bâti.**
Exemple (joueur automatique rapide) : 22 500 âmes + 5 paliers (5 000) + 6 étages (12 000) = 39 500.
Le meilleur score est gardé sur le PC (pas dans la sauvegarde de la partie).

### 17.6 Des décrets plus durs (pour que le Colosse se mérite)
- **Principe :** les cibles **grandissent avec la ville** (en proportion des habitations ou des âmes) et **avec les années**
  (trois niveaux : ans 2-4, 5-7, 8-10, comme le « Roi dicte / s'impatiente / délire » de la V3.2).
- **But mesurable :** un joueur attentif tient **5 à 7 décrets sur 9** ; un joueur qui ne fait rien en tient **2 ou 3**
  (aujourd'hui : 6 sans rien faire, 8 en jouant, 15.9).
- « Grande ville » n'est tirée que de l'an 2 à l'an 6 (avant que la carte soit pleine).
- Les cibles exactes se fixent **en mesurant** (session J4) ; un caprice qui reste gratuit sera remplacé.

### 17.6 bis Les cibles codées en J5 (2026-11-16, choisies par Claude en autonomie, à mesurer puis à relire)
Trois humeurs du Roi : **ans 2 à 4**, **ans 5 à 7**, **ans 8 à 10**.

| Caprice | Avant (D3) | Maintenant (ans 2-4 / 5-7 / 8-10) |
|---|---|---|
| Veillées | 2 Autels du souvenir de plus | **3 / 5 / 8** Autels de plus qu'au mois 1 |
| Silence | aucun Bassin d'oubli posé | aucun **Bassin ni Fontaine** posé de l'année (les Puits restent permis : voir 17.10) |
| Gardiens | 3 Postes présents | un Poste pour **6 / 5 / 4** habitations occupées (au moins 3) |
| Ville vivante | 40 % des habitations servies par 2 services | **70 / 85 / 95 %** |
| Grande ville | +20 % d'âmes | **+80 % (ans 2-4) / +50 % (ans 5-6)**, et plus jamais tiré après l'an 6 (d'abord +100 / +60 : impossible pour le joueur lent, 0 sur 6 ; avec +80 / +50 : 1 sur 6) |

### 17.8 Précisions de la session J5-J7 (tranchées sans demander, à relire)
- La fin de l'an 10 garde le mot interne « victoire » (les sauvegardes restent lisibles) ; l'écran dit « Fin du règne ».
- Si la dette (6 mois) et la fin de l'an 10 tombent le même mois : **la dette l'emporte** (avant : la victoire passait en premier).
- Le score est calculé avec les âmes **du moment** ; une défaite affiche aussi le score, mais **seul un règne mené jusqu'au bout**
  compte pour le meilleur score.
- Le sacrifice réduit (étage 3) est arrondi vers le bas pour la ville entière ; l'impôt augmenté (étage 5) aussi.
- Le joueur automatique bâtit un étage dès qu'un sceau attend et que le trésor reste au-dessus de sa réserve.
- Un message du journal signale les bâtiments à l'arrêt faute de travailleurs (le premier, ce qu'il manque, comment s'en sortir).

### 17.9 Mesure J5-J7 (2026-11-16, joueur automatique, 6 à 10 parties par ligne)
| Profil | Sceaux (sur 9) | Étages du Colosse | Score | Trésor à l'an 10 |
|---|---|---|---|---|
| Décrets de D3, rapide, joue les décrets | médiane 8 (8 à 9) | **6 dans 10 parties sur 10** | médiane 39 540 | ~640 000 |
| Décrets de J5, rapide, joue les décrets | médiane 8 (6 à 9) | 5 à 6 (médiane 6) | 37 560 à 39 560 | ~590 000 |
| Décrets de J5, rapide, **ignore** les décrets | médiane 5 (4 à 5) | 3 à 5 (médiane 4) | 33 180 à 37 560 | ~570 000 |
| Décrets de J5, **lent** (rythme 3, gaspille 30 %), les joue | médiane 6 (4 à 7) | 2 à 4 (médiane 4) | 6 892 à 34 364 (médiane 29 050) | −11 054 (médiane) |

Caprice par caprice (J5, rapide, ignorés) : Veillées 0 tenu sur 14, Silence 4 sur 9, Gardiens 6 sur 14, Ville vivante 11 sur 11,
Grande ville 6 sur 6. Le joueur lent ne tenait **jamais** Grande ville à +100 % (0 sur 6) : ramenée à +80 / +50 % (1 sur 6, 7 sceaux en médiane, 3 étages).

Lecture :
- Le Colosse complet est devenu un **exploit** : seul le joueur rapide qui joue les décrets le termine ; ignorer les décrets coûte
  environ 2 étages et 4 000 points ; le joueur lent s'arrête vers 4 étages.
- Les scores s'étalent (de 7 000 à 39 500) : il y a de quoi comparer entre amis.
- **Ville vivante** reste tenue sans effort par une ville bien bâtie (c'est un décret « soyez un bon bâtisseur ») ; **Grande ville**
  est gratuite pour le joueur rapide et impossible pour le lent. À revoir après le test humain.
- Le joueur lent finit l'an 10 **en dette** (médiane −11 000) : il dépense pour le Colosse puis paie les pénalités. Pas de défaite
  (moins de 6 mois de dette), mais à surveiller en test.

### 17.10 ⚠ Problème mesuré en fin d'heure (2026-11-16) : obéir au Roi nuit au joueur lent
Joueur lent (rythme 3, gaspille 30 %), 6 parties par ligne, décrets de J5 (Grande ville +80 / +50 %) :

| Ce que fait le joueur | Sceaux | Étages | Score médian | Villes effondrées (moins de 10 000 âmes à l'an 10) | Trésor médian an 10 |
|---|---|---|---|---|---|
| Joue les décrets, bâtit le Colosse | 7 | 3 | 26 040 | 3 sur 6 | −11 054 |
| Joue les décrets, mêmes règles **sans les 6 bonus** | 6 | 3 | 20 300 | 4 sur 6 | −4 924 |
| Joue les décrets, **n'achète aucun étage** | 7 | 0 | (âmes seules) | 3 sur 6 | +16 615 |
| **Ignore** les décrets, bâtit le Colosse | 5 | 4 | **34 230** | 1 sur 6 | +64 142 |

Lecture :
- Les **bonus** sont bien « petits » : environ 6 000 points de score d'écart.
- Acheter les étages n'est **pas** la cause principale des effondrements.
- C'est **la façon d'obéir** qui abîme la ville : sans doute « Gardiens » (un Poste pour 6 à 4 habitations, 4 travailleurs chacun :
  les travailleurs manquent ailleurs) et « Silence » (un an sans nouveau point d'oubli : les nouvelles habitations n'ont pas d'eau).
  Pour le joueur rapide, obéir rapporte (39 560 contre 35 560) ; pour le lent, obéir coûte. **Un décret doit coûter un effort,
  pas ruiner la ville.**
- Une partie du problème vient peut-être du joueur automatique (il pose les Postes sans regarder ses travailleurs). À mesurer
  caprice par caprice avant de changer une règle (prochaine session, priorité 1 de `PRET_POUR_LE_TEST.md`).

**Recherche de la cause (même joueur lent, 6 parties par ligne) :**

| Variante | Score médian | Villes effondrées | Trésor médian an 10 |
|---|---|---|---|
| Obéit à tout sauf Gardiens (pas de Postes en plus) | 27 715 | 2 sur 6 (et 4 villes sous 17 000 âmes) | −622 |
| Obéit à tout sauf **Silence** | 30 235 | 1 sur 6 | +23 154 |
| **Correction retenue : Silence permet de nouveau les Puits** (interdit Bassins et Fontaines), obéit à tout | **37 160** | 1 sur 6 | +54 298 |

**Cause : Silence version J5** (aucun Puits pendant un an) empêchait d'amener l'oubli aux nouvelles habitations. Corrigé : les Puits
restent permis. Obéir rapporte maintenant aussi au joueur lent (37 160 contre 34 230 en ignorant les décrets ; 5 étages en médiane).
La ville effondrée restante (partie 5) s'effondre aussi en ignorant les décrets : elle ne vient pas des décrets. Silence redevient
facile pour ce joueur (13 tenus sur 13) : à revoir avec les retours humains.

### 17.7 Les trois difficultés (à redéfinir)
Sans objectif d'âmes, « facile / normal / difficile » ne peut plus être 4 000 / 5 000 / 7 000. Piste : la difficulté
change la dureté des décrets et le trésor de départ. À décider plus tard (phase 3).

### Questions pour Max
1. Payer chaque étage en oboles en plus du sceau : oui ou non ?
2. Les six bonus de 17.4 te plaisent-ils (ou d'autres idées) ?
3. Le score de 17.5 : d'accord pour commencer simple ?
4. Mots : « Colosse », « étage », « palier » ; et des noms pour les 5 paliers (ou juste « Palier 1 à 5 ») ?

### Réponses de Max (2026-11-16)
1. Étages payés en oboles **en plus** du sceau : **oui** · 2. Les six bonus : **oui** · 3. Le score : **oui** ·
4. Des noms pour chaque palier : **oui, proposés par Claude** (17.2).

## 18. Les bâtiments sous cadenas (session J10, 2026-11-16)

> **Conception validée par Max le 2026-11-02** (choix « B » sur maquettes, `docs/superpowers/specs/2026-11-02-ecran-plus-simple-design.md`,
> partie 1). Aucune nouvelle valeur chiffrée : on réutilise les niveaux de la section 4.

Au début d'une partie, seuls le Chemin d'ombre et l'Habitation sont posables. Les autres bâtiments s'ouvrent selon **le plus haut niveau
d'habitation que la ville a atteint** : chaque ouverture donne ce que demande le niveau suivant.

| Quand | Ce qui s'ouvre |
|---|---|
| Départ | Chemin d'ombre, Habitation |
| 1ʳᵉ habitation posée | Puits d'oubli, Bassin d'oubli, Fontaine d'oubli, Jardin d'asphodèles, Entrepôt d'offrandes, Marché des oboles, Poste des gardiens |
| 1ʳᵉ habitation au niveau **Tombe-maison** | Autel du souvenir, Sanctuaire, Salle des murmures, Théâtre d'ombres |
| 1ʳᵉ habitation au niveau **Caveau** | Bains de flamme froide, Grands bains de brume, Grand sanctuaire, Fosse des spectres |
| 1ʳᵉ habitation au niveau **Mausolée** | Salle des registres, Tribunal des âmes |

- **Ouvert = ouvert pour toute la partie**, même si les habitations redescendent ensuite.
- « 1ʳᵉ habitation posée » = une Habitation posée, même sans chemin.
- La règle vaut aussi en partie libre. « Retour » ne referme jamais un cadenas.
- Une ancienne sauvegarde (sans cadenas) recalcule les ouvertures d'après les habitations présentes.

### 18.1 Mesure (session J10, 2026-11-16, joueur automatique, 6 parties par ligne)
| Profil | 5 000 âmes sans cadenas (J5) | avec cadenas | Score médian |
|---|---|---|---|
| Rapide | an 5 mois 9 (médiane) | **an 6 mois 9** (+12 mois) | 39 560 (inchangé : il termine quand même la carte et le Colosse) |
| Lent | an 7 mois 10 | an 8 mois 1 (+3 mois) | 29 792 (avant : 37 160) |

Lecture : on ne peut plus poser un Sanctuaire « d'avance » ; chaque niveau d'habitation attend que ses bâtiments s'ouvrent, puis
leurs 2 mois de patience. Le joueur rapide le sent le plus ; le joueur lent, qui ne bâtissait pas d'avance, beaucoup moins.
La conception fixait « au plus 6 mois plus tard » : **dépassé pour le joueur rapide**. Comme prévu par la conception, aucune valeur
n'est changée. **Décision de Max (2026-11-16) : on garde les cadenas tels quels.**
Correction de l'outil au passage : le joueur automatique rayait de son plan un bâtiment refusé par un cadenas ; il l'attend maintenant.

## 19. Des cartes différentes à chaque partie (session K1, 2026-11-16)

> **Plan validé par Max le 2026-11-16** (« Oui, go ») avec les trois recommandations de Claude : choix de la carte au lancement,
> même carte pour comparer les scores entre amis, meilleur score retenu par carte. Les chiffres ci-dessous sont proposés par Claude,
> calés sur la carte classique (mesurée), et vérifiés sur 500 cartes (session K2).

### 19.1 Le numéro de carte
- Chaque partie a un **numéro de carte** de 1 à 99 999. Le même numéro donne toujours la même carte (sur tout PC).
- Le numéro **0** est la **carte classique** (le dessin fixe de la section 1, inchangé). La règle « carte de départ fixe » de la
  section 1 devient : la carte classique reste disponible ; les autres cartes suivent cette section.
- Le numéro est gardé dans la sauvegarde, affiché en jeu, sur l'écran de fin et dans le bilan de partie.

### 19.2 Ce qu'une carte contient (48 × 48, comme la carte classique)
- **Le fleuve d'Oubli**, 3 cases de large, traverse la carte d'un bord à l'autre (du haut vers le bas, ou de gauche à droite :
  une chance sur deux). Il entre à au moins 8 cases d'un coin et serpente : à chaque case, il dévie d'une case d'un côté ou de
  l'autre (une chance sur quatre chacun), sans jamais s'approcher à moins de 3 cases d'un bord parallèle.
- **Un lac**, toujours : un ovale de 9 à 15 cases de long et 7 à 11 de large, accolé au fleuve. *(K2 : d'abord une fois sur deux
  et plus petit ; mesuré trop pauvre en berges)*
- **Un affluent** une fois sur deux : un bras de 2 cases de large qui part d'un bord et rejoint le fleuve. *(ajouté en K2)*
- **Des rochers** : 12 à 16 massifs de 1 à 11 cases, jamais sur l'eau ni contre elle (les berges restent constructibles).
- Tout le reste est de la terre des morts (constructible).

### 19.3 Les garanties (une carte qui ne les tient pas est retirée en secret, avec le même numéro : même résultat partout)
| Mesure | Garantie | Carte classique |
|---|---|---|
| Terre des morts | au moins **78 %** des cases | 83 % |
| Eau | au plus **18 %** des cases | 13 % |
| Berges constructibles (terre qui touche l'eau) | au moins **140** *(K2 : 150 d'abord)* | 221 |
| Plus grand morceau de terre d'un seul tenant | au moins **40 %** de la terre *(K2 : 70 % d'abord)* | 82 % |

**Mesure K2 (300 cartes, `outils/mesurer_cartes.gd`)** : toutes tiennent les garanties (au plus 21 essais en secret, moins d'une
demi-seconde) ; terre 82 à 87 % (médiane 85 %), eau 9 à 14 %, berges 140 à 194 (médiane 156, la classique en a 221), plus grand
morceau 40 à 78 % (médiane 50 %). Pourquoi 40 % : un fleuve au milieu coupe la carte en deux moitiés, ce qui ne gêne pas le jeu
(un bâtiment n'a pas besoin d'être relié aux autres, seuls ses rayons comptent). Les berges restent moins nombreuses que sur la
carte classique : un peu moins de jardins au bord de l'eau (20 offrandes au lieu de 15).

### 19.4 Ce qui ne change pas
- Toutes les autres règles (sections 2 à 18) valent sur toutes les cartes.
- Le joueur automatique d'équilibrage joue toujours la **carte classique** (son plan de ville est dessiné pour elle) ; les
  mesures d'équilibre restent donc comparables. Le test de parité avec l'ancienne version aussi.

### 19.5 Au lancement d'une nouvelle partie
« Carte classique », « Carte au hasard » (un numéro tiré) ou « Entrer un numéro ». Le **meilleur score est retenu par carte**.

## 20. Mettre un bâtiment au repos (nuit 4, 2026-11-17 — proposée et codée par Claude en autonomie, à relire par Max)

> Pourquoi : le blocage faute de travailleurs (`TODO.md` 12) ; le seul remède était de **démolir**. Proposition A du
> dossier `GAME_DESIGN_NUIT_4.md`. Rien ne change pour un joueur qui ne s'en sert pas : l'équilibre mesuré reste valable.

- Tout bâtiment **qui emploie des travailleurs** (colonne « travailleurs » de la section 3 plus grande que 0) peut être
  **mis au repos** d'un clic dans sa fiche, et **réveillé** d'un autre clic. Gratuit, à tout moment.
- Au repos, le bâtiment :
  - **ne fonctionne plus** : il ne sert aucune maison, ne compte pour aucun décret ni imprévu (comme un bâtiment à l'arrêt,
    section 12.2) ;
  - **ne prend aucun travailleur** : ils vont aux autres bâtiments dès le début du mois suivant (répartition de 12.2) ;
  - ne coûte que **la moitié de son entretien**, arrondie au-dessus (une oboles d'entretien reste une obole).
- Mise au repos et réveil prennent effet **aussitôt** ; les travailleurs, eux, sont répartis de nouveau au début du mois
  suivant (12.2). Un bâtiment réveillé en cours de mois fonctionne donc jusqu'à la fin du mois même si ses travailleurs
  sont partis ailleurs : un petit avantage accepté (un mois dure 15 secondes), à surveiller.
- « Retour » défait une mise au repos ou un réveil, comme une construction (section 3).
- Démolir, raser ou rebâtir la case efface l'état « au repos ».
- Valeur dans `godot/data/donnees_batiments.gd` : `PART_DE_L_ENTRETIEN_AU_REPOS = 0.5`.

## 21. Session « jouable » (2026-11-26) — proposée, mesurée et codée par Claude en autonomie, **à relire par Max**

> Exception décrite dans `SESSION_JOUABLE.md` (règle 14 de `CLAUDE.md`). Chaque changement est un commit séparé,
> annulable. Mesures : joueur automatique `outils/simuler_partie_prudente.gd`, carte classique, 6 parties par ligne ;
> profils **expert** (agit chaque mois), **moyen** (`--rythme 2 --gaspillage 15`), **lent** (`--rythme 3 --gaspillage 30`).
> Fichiers bruts : `docs/mesures/`. Journal détaillé : `JOURNAL_JOUABLE.md`.

### 21.1 Trois difficultés : Doux, Normal, Exigeant
- Choisie dans « Nouvelle partie » (un bouton qui passe de l'une à l'autre, une phrase dit ce qu'elle change).
  Gardée dans la sauvegarde (une ancienne sauvegarde est en *Normal*). Affichée sur l'écran de fin.
- Le meilleur score est gardé **par carte et par difficulté** (*Normal* garde les anciens fichiers de records).
- Une difficulté ne change que des chiffres de règles qui existent déjà (`data/donnees_difficulte.gd`) :

| Réglage | Doux | Normal | Exigeant |
|---|---|---|---|
| Or au départ (section 2) | 4 000 | 2 500 | 2 000 |
| Taxe du Roi par habitant, ans 2-4 / 5-7 / 8-10 (10.3) | 2 / 3 / 3 | **3 / 4 / 6** | 3 / 6 / 10 |
| Frais des bâtiments (10.1) | ×1 | ×1 | ×1,25 |
| Prix des étages du Colosse (17.3) | 1 000 / 4 000 / 15 000 / 50 000 / 120 000 / 250 000 | voir 21.4 | comme Normal |
| Chance des imprévus (11 : incendie, malédiction, mauvaise récolte, maladie) | ×0,7 | ×1 | ×1,5 |
| Grâces du Roi par règne (21.3) | 3 | 1 | 0 |

Mesure finale du 28/11 (6 parties, `docs/mesures/fin2_doux_lent.txt`, `fin2_exigeant_expert.txt`) : **Doux, joueur lent**
6 sur 6 au bout, carte remplie, 5 ou 6 étages, score médian 47 075 ; **Exigeant, expert** : dans les 6 parties, une année où il
ne lui reste après la taxe que 2 000 à 4 700 or (moins de la moitié d'une taxe) ; 4 étages ; trésor an 10 de 25 737 à 163 968.

Mesures d'avant (6 parties, `docs/mesures/d_*`, `e*_exigeant`) :
- **Doux, joueur lent** : 6 parties sur 6 vont au bout, carte remplie, 5 ou 6 étages, trésor an 10 de 67 000 à 307 000
  (cible : gagner 5 fois sur 6). Généreux, voulu pour apprendre.
- **Exigeant, expert** : jamais de défaite, mais **5 parties sur 6 finissent une année avec moins d'un cinquième d'une
  taxe en réserve** (11 à 18 % ; en Normal : 26 à 66 %) ; 4 étages au lieu de 5 ou 6 ; trésor an 10 de 26 000 à
  164 000. Essais refusés : or de départ 1 500 et frais ×2 ou ×3 (l'expert reste bloqué à 200 habitants et perd par la
  dette 4 à 6 fois sur 6 : trop dur dès le début) ; taxe 3/5/7 et imprévus ×1,3 (trop facile).

### 21.2 La colère de l'eau suit la part des habitations sans eau
- **Avant** (10.6) : +1 de colère par habitation sans eau, au plus +10 par mois.
- **Après** : la même chose, mais jamais plus que **+1 par tranche commencée de 2 % des habitations occupées**.
  Une petite ville ne change pas (4 maisons sans eau sur 4 : +4) ; une grande ville ne s'enrage plus au maximum pour
  une poignée de maisons (13 sans eau sur 900 : +1 au lieu de +10).
- **Pourquoi (mesuré)** : les 2 effondrements du joueur lent sur 6 venaient tous les deux d'une spirale : une mauvaise
  récolte → famine → colère → impôt bas → la taxe de décembre met en dette → plus rien ne se bâtit. Une fois la famine
  finie, 13 maisons sans eau sur 900 gardaient la colère à +10 par mois, plus que ce que l'impôt bas fait baisser (−5) :
  la ville ne se calmait **jamais**.
- Mesure (lent, 6 parties ; le joueur automatique nourrit aussi sa ville avant d'épargner pour la taxe, voir le journal) :
  effondrements **2 sur 6 → 0 sur 6**.

### 21.3 La grâce du Roi
- Quand la taxe du Roi (et l'amende d'un contrôle) dépasse le trésor, le Roi prend ce qui reste et **efface le
  reste** : pas de dette, pas de colère de « taxe impayée ». Le journal le dit, avec le nombre de grâces restantes.
- Nombre de grâces par règne : selon la difficulté (21.1). Sauvegardé.

### 21.4 L'or ne déborde plus en fin de partie
- **Taxe du Roi qui grossit avec l'humeur du Roi** (mêmes tranches que les ordres, 17.6) : 3 or par habitant les
  ans 2 à 4, **4** les ans 5 à 7, **6** les ans 8 à 10 (avant : 3 toute la partie ; 5 les ans 8 à 10 jusqu'au 28/11,
  mesure `t6_*` : l'expert finit à 160 000 or au lieu de 209 000, le joueur lent ne finit plus jamais en dette). Le bonus du 3ᵉ étage (−10 %) et la
  déclaration (14) s'appliquent toujours.
- **Le Colosse coûte beaucoup plus** : c'est la grande dépense choisie de la fin de partie. En Normal :
  **2 000 / 10 000 / 40 000 / 150 000 / 250 000 / 250 000** (702 000 en tout ; mesure `c250_*` : l'expert finit son
  Colosse dans 6 parties sur 6 avec un trésor médian de 209 000 à l'an 10, le joueur lent ne change pas ; avant : 500 / 2 000 / 5 000 / 12 000 /
  25 000 / 50 000 = 94 500).

Mesure finale de cette partie (Normal, 6 parties par ligne, `docs/mesures/r2_*` et `r3_*`) :

| Profil | 5 000 habitants (médiane) | Trésor an 5 / an 10 (médiane) | Étages | Score médian | Effondrements |
|---|---|---|---|---|---|
| Expert (départ) | an 4 m9 | 62 279 / 987 096 | 6 | 40 910 | 0 |
| Expert | an 4 m9 | 28 367 / 288 028 | 5 à 6 | 45 480 | 0 |
| Moyen | an 5 m2 | 15 384 / 276 525 | 4 à 5 | 43 660 | 0 |
| Lent (départ) | an 6 m12 | 3 996 / 148 843 | 6 | 40 745 | **2 sur 6** |
| Lent | an 6 m9 | 5 738 / 81 541 | 0 à 3 | 35 380 | **0 sur 6** (aucune dette à l'an 10) |

Lecture : l'or ne déborde plus comme avant (÷ 3,4 à l'an 10), le bon joueur garde l'écart de score (+29 % sur le lent),
le joueur lent ne s'effondre plus. L'expert finit encore avec ~290 000 or (cible du plan : 20 000 à 150 000) : il remplit
la carte vers l'an 5 et gagne ensuite ~175 000 or par an ; tout ce qui le freine davantage par l'argent affame d'abord
le joueur lent (essais refusés : taxe 6 or les ans 8 à 10, prix des bâtiments ×1,4).
- Prix des bâtiments : **inchangés**. Essai mesuré : à ×1,4, l'expert atteint 5 000 habitants à l'an 6 (cible G1) mais
  le joueur lent s'effondre (2 défaites par la dette sur 6, aucune ville au-dessus de 6 300 habitants) ; à ×1,15,
  l'expert n'est presque pas ralenti. Ralentir l'expert par l'argent affame le joueur lent : refusé.

### 21.5 Les quartiers illuminés
- La carte est découpée en **carrés fixes de 5 × 5 cases** (sans recouvrement, à partir du coin nord-ouest ; les bords
  de moins de 5 cases n'en font pas partie : 81 quartiers sur la carte classique).
- Un quartier est **illuminé** quand il compte **au moins 8 habitations habitées**, que **toutes** sont allumées (au moins
  4 services, `SERVICES_POUR_UNE_MAISON_ALLUMEE`) et qu'aucune ne manque de nourriture.
- Compté à la fin de chaque mois. Récompense : **+5 % d'impôt** sur les habitants des quartiers illuminés (payé le mois
  suivant, arrondi vers le bas pour la ville entière) et **+300 points** au score par quartier illuminé à la fin
  (nouvelle formule du score, 17.5 : habitants + 1 000 par rang + 2 000 par étage + **300 par quartier illuminé**).
- L'état « allumée » d'une habitation est maintenant décidé par la simulation (`sim/regles_quartiers.gd`) ; l'affichage
  le lit.
- Mesure du premier réglage (80 % des maisons allumées, 6 habitations, +10 %, 500 points) : le joueur lent en avait 28 à
  l'an 10 (14 000 points, plus d'un tiers du score) : trop facile et trop payé. Réglage retenu : « toutes ses maisons
  allumées », 8 habitations, +5 %, 300 points.
- À l'écran : voile et liseré dorés au sol, un phare de lumière au centre, liseré doré sur la mini-carte, ligne
  « Quartiers illuminés » dans le panneau des objectifs avec le conseil du quartier le plus proche
  (« Presque illuminé : il manque l'eau à 2 habitations »), message du journal au premier et à quelques records.

### 21.6 Des ordres du Roi qui coûtent
- **Ne sont plus tirés** : « Maisons bien servies » (ville_vivante) et « Pas de fontaine » (silence) : l'expert qui
  ignore les ordres les tenait 17 fois sur 17 et 10 fois sur 10. Leurs définitions restent (anciennes sauvegardes).
- **Nouveaux** :
  - **« Garder de l'or »** : au mois 12, avant la taxe, avoir au moins le plus grand de **2 / 3 / 4 or par habitant**
    du mois 1 (selon l'humeur du Roi) et **la moitié de l'or de janvier**. On renonce à bâtir. (Essai du 28/11 « tout
    l'or de janvier, plus 1 / 2 / 3 par habitant » : l'expert le tenait toujours, le joueur lent y perdait ; annulé.)
  - **« Deuil »** : au mois 12, avoir **un temple, un autel ou un théâtre de moins** qu'au mois 1 (tous les bâtiments de
    religion et de loisirs comptent, en marche ou non). On démolit un lieu aimé, et on n'en bâtit pas d'autre de l'année.
- **« Plus d'habitants »** devient jouable pour un joueur lent : **+60 % / +40 %** (avant +80 % / +50 %).
- Mesure (Normal, 6 parties) : en jouant les ordres, 9 médailles sur 9 (expert, lent) ; en les ignorant, 4 (1 à 5).
  « Deuil » : 3 tenus sur 14 en l'ignorant. **« Garder de l'or » reste tenu sans effort par l'expert riche** (10 sur
  10 en l'ignorant, avant même la règle de la moitié de janvier ; essai à **tout** l'or de janvier : encore 9 sur 9, car
  le trésor d'un joueur riche grossit chaque année de lui-même) ; « Plus d'habitants » aussi (5 sur 5) : à revoir. Ces
  deux ordres coûtent au joueur qui grandit ou qui n'a pas de réserve, pas au joueur riche. Avec la règle du 28/11
  (« tout janvier, plus »), l'expert qui ignore les ordres le tient encore 9 fois sur 9 : sans médailles il n'achète
  presque pas d'étages, son or s'accumule de lui-même. Cette règle plus dure a été annulée : elle ne changeait rien
  pour l'expert et faisait reculer le joueur lent (score médian 34 100 → 26 529 avec la taxe à 6).

### 21.7 Les premiers pas du règne
- 8 petits objectifs pour les premières minutes, cochés dès qu'ils sont remplis (à la pose, sans attendre la fin du
  mois), une seule fois chacun, avec un peu d'or : tracer un chemin (0), poser 6 habitations (50), 30 habitants (50), un
  puits (50), potager + grenier + marché (100), une « Petite maison » (100), 200 habitants (150), une maison allumée
  (200). Total : 700 or (moins d'un tiers de l'or de départ).
- Le prochain s'affiche en tête du panneau des objectifs ; le menu où le bâtir brille (comme dans le tutoriel).
- Pas dans la partie d'apprentissage. Une ancienne sauvegarde coche sans or ce que sa ville remplit déjà.
- « Retour » sur la pose qui a fait cocher un premier pas le décoche et reprend son or (il se recochera quand la ville
  le remplira de nouveau). Un pas coché par le passage d'un mois ne se rattache à aucune action.

### 21.8 Ce que le joueur voit en plus (affichage seul, aucune règle nouvelle)
- **Alerte « Taxe du Roi dans N mois : il manque X or »** dans le bandeau, pendant les 3 mois d'avertissement, quand la
  taxe prévue dépasse le trésor (avec quoi faire, et les grâces du Roi restantes). Mesure du 28/11 : la pire ville du
  joueur lent tombait en dette à cause de la taxe de décembre alors qu'il restait à l'impôt bas ; en réagissant à
  l'alerte, elle finit à 4 614 habitants au lieu de 909.
- **Vue des services** : dans la vue des besoins (l'œil), un bouton par service ou la touche V : cases couvertes en
  turquoise, maisons habitées qui ne l'ont pas cerclées de rouge.
- La bulle de la date rappelle la difficulté et les grâces du Roi restantes.
- Pendant « Deuil », le panneau conseille le lieu qui prive le moins de maisons (bouton « Voir ce lieu »).


## 22. Nuit 5 (2026-11-30) — retours de Max après une partie complète (chiffres validés par Max le 2026-12-01)
Proposé, mesuré et codé par Claude en autonomie (Max : « il faut que la partie dure 20-25 minutes et qu'il y ait plus
d'enjeux ou d'événements » ; « trop de potagers » ; ennui à partir de l'an 7-8).

### 22.1 Chiffres changés
- **Un mois dure 12 secondes** en ×1 (avant : 15, section 6). Une partie de 10 ans dure 24 minutes en ×1, 12 en ×2.
- **Un jardin produit 30** offrandes par mois (avant : 15, section 5) ; **40 au bord de l'eau** (avant : 20). Il en faut
  deux fois moins : Max en avait couvert tout le bord du fleuve.
- **Éboulement d'un vieux bâtiment : 1 % par mois** (avant : 2 %, section 11.5). Les ans 7 à 10, les bâtiments des
  premières années vieillissaient tous en même temps et tombaient en série. Le doublement en dette ne change pas.

### 22.2 Les caprices du Roi (nouvelle règle ; « demande » dans le code, nom affiché choisi par Max le 2026-12-01)
- En plus de l'ordre de l'année, **chaque année des ans 3 à 10**, le Roi fait une **demande** quand on entre au
  **mois 6**. Elle est jugée à la **fin du mois 9** (4 mois pour la tenir).
- Cinq sortes, tirées au hasard (jamais la même deux ans de suite) ; le niveau suit l'humeur du Roi (17.6) :
  - **De nouveaux bâtiments** : avoir 2 (ans 3-4), 3 (ans 5-7) ou 4 (ans 8-10) bâtiments de plus d'un service que la
    ville a déjà (Temple, École, Théâtre, Bains, Vigiles, Marché, Fontaine, Petit autel ; tiré parmi ceux qu'elle a) ;
  - **Plus d'habitants** : 10 % d'habitants de plus qu'à l'annonce (au moins 300 de plus) ; **jusqu'à l'an 6
    seulement** (ajouté le 2026-12-01 : ensuite la carte est presque pleine, comme pour « Grande ville ») ;
  - **Des réserves** : au verdict, assez de nourriture en réserve pour 3 mois de repas (comptés à l'annonce) ;
  - **Une ville calme** : au verdict, la colère a baissé de 20 (tirée seulement si la colère est d'au moins 20) ;
  - **Une offrande d'or** (ajoutée le 2026-12-01) : au verdict, le trésor a encore **le quart** de ce qu'il
    avait à l'annonce (arrondi à 500 en dessous) ; **le Roi prend cet or**. Tirée seulement si le trésor a au moins
    **20 000 or**. But : donner un usage à l'or qui s'entasse en fin de partie (voir les mesures 22.4).
- **Tenue : +1 000 au score et −10 de colère. Ratée : rien** (c'est une chance, pas une menace : la ville est déjà
  assez punie par ailleurs).
- Le score (17.5) compte donc aussi **1 000 points par demande tenue**.
- Pas de demande quand les ordres sont coupés (`decrets_ignores`), ni après la fin du règne.

### 22.3 Ce que le joueur voit en plus (affichage seul)
- **Les ordres du Roi, leurs jugements et les demandes arrivent sur un grand parchemin** qui met le jeu en pause jusqu'à
  ce qu'on le ferme (signature et sceau du Roi). Les autres annonces restent de petites cartes.
- **Fenêtre Finances** (bouton en haut, touche F, jeu en pause) : le bilan du mois, l'impôt (bas, normal, haut, avec
  l'or estimé et la colère), la taxe du Roi et sa déclaration, le Colosse (prix, bouton « Bâtir »).
- **Barre du haut refaite** : un bandeau continu en trois groupes (la ville, le temps, les fenêtres) ; la colère est
  toujours visible ; la taxe n'y apparaît que pendant ses 3 mois d'avertissement.
- **Nouvelles alertes** : « Nourriture : plus que N mois de réserve » (avant la famine), « N habitations sans eau »,
  « N bâtiments détruits à reconstruire » avec un bouton **Reconstruire…** qui ouvre la fenêtre
  « Bâtiments détruits » (2026-12-01, demande de Max) : une ligne par sorte (combien, « Voir », « Reconstruire » et son
  prix), puis « Tout reconstruire ». On rebâtit au même endroit, au prix normal ; le plus urgent d'abord : nourriture,
  eau, pompiers. Le temps s'arrête tant qu'elle est ouverte. La ville retient ces ruines (sauvegardées) jusqu'à ce qu'on rebâtisse à leur place. Un son quand un danger nouveau apparaît.
- **Alertes : 2 à l'écran** (2026-12-01) : le bandeau ne montre que les 2 plus graves ; au-delà, un bouton « +N autres
  alertes : tout voir » ouvre la fenêtre « Alertes » (chacune avec son explication, « Voir » et son bouton d'action).
- **Moins de messages en bas à droite** (2026-12-01) : les destructions, éboulements, maladies, bâtiments à l'arrêt et
  avancées d'ordre ne font plus de pastille (une alerte, le panneau ou le parchemin le disent déjà) ; ils restent dans
  le journal.
- **Pause des menus** (2026-12-01, demande de Max) : dès qu'un menu ou une fenêtre est ouvert (menu, options,
  aide, journal, Finances, Objectifs, Bâtiments détruits, parchemin du Roi…), le jeu se met en pause ; à la fermeture,
  il reprend à la vitesse qu'il avait (il reste en pause s'il l'était). Les menus de construction du bas n'arrêtent
  pas le temps (on y choisit un bâtiment à poser).
- **Panneau des objectifs en bref** (2026-12-01, demande de Max : « toutes les infos sont à l'écran ») : à l'écran,
  seulement les habitants, l'ordre et la demande du Roi (et le Colosse quand un étage attend un clic) ; « Tout voir »
  ouvre la fenêtre « Objectifs » avec tout le détail et les explications. Le temps s'arrête tant qu'elle est ouverte.
- **Marques sur la carte** : une goutte bleue sur les habitations sans eau, une croix violette sur
  celles exposées à la maladie, un losange rouge sur les bâtiments détruits. Depuis le 2026-12-01 (Max : « toutes les
  infos sont à l'écran »), elles ne sont plus toujours visibles : seulement celles de l'alerte que l'on survole (3 s)
  ou que l'on clique (« Voir », 10 s).

## 23. Les nouvelles terres (décision de Max, 2026-12-01 ; `docs/PLAN_NOUVELLES_TERRES.md`)
Le problème mesuré : la carte de 48 × 48 est pleine à 24 060 habitants dès l'an 5-6 pour un bon joueur ; ensuite la
ville ne grandit plus et l'or s'entasse.

### 23.1 La carte et les terres
- La carte fait **64 × 64 cases**. Les **48 × 48 du milieu** sont ouvertes dès le début (comme avant).
- Autour, un **anneau de 8 cases** de large est partagé en **4 terres de 448 cases** : Nord, Est, Sud, Ouest (en
  moulinet : chacune prend un côté et un coin).
- Une terre pas encore achetée est **sous la brume** : on n'y construit pas et on n'y déblaie pas de rocher.
- Une ancienne partie (carte de 48 × 48) n'a pas de terres : elle se joue comme avant.

### 23.2 Acheter une terre
- La **1re terre** s'achète **dès l'an 4** ; le Roi en permet **une de plus chaque année** (an 5, an 6, an 7).
- Le joueur choisit laquelle. Le prix dépend de l'**ordre d'achat**, pas de la terre : **15 000**, **40 000**,
  **100 000** puis **200 000 or** (à relire : point de départ validé par Max à 15 000 / 30 000 / 60 000 / 100 000,
  relevé pour les dernières après les mesures de 23.5).
- L'achat est payé tout de suite et ne se défait pas (« Retour » ne le reprend pas).

### 23.3 La carte de départ et les cartes à numéro (étape 2, faite)
- Le **cœur** est le dessin d'avant (la carte classique, ou la carte du numéro, garanties de la section 19 comprises),
  posé au milieu, décalé de 8 cases. Toutes les positions écrites à la main (tutoriel, plan des joueurs
  automatiques) le sont aussi.
- Dans l'anneau, **le fleuve continue tout droit** jusqu'au bord, et **4 à 7 massifs de rochers** (de 1 à 11 cases)
  sont posés, jamais sur l'eau ni contre elle. Le même numéro donne toujours le même anneau.
- Les quartiers illuminés (carrés de 5 × 5 comptés depuis le coin de la carte) ne tombent plus au même endroit qu'avant
  sur le cœur : la carte en compte maintenant 12 × 12.

### 23.4 Ce que le joueur voit (étape 3, faite ; affichage seul)
- Une **brume** froide couvre les terres pas encore achetées, plus épaisse vers le bord de la carte ; on devine le
  fleuve et les rochers dessous. Sur la mini-carte, ces terres sont assombries.
- La fenêtre **« Terres du Roi »** (touche **T**, ou « Voir les terres » dans Finances ; le temps s'arrête) : chaque
  terre, son état (à vous, à vendre, à partir de l'an N), « Voir » et « Acheter » au prix de la prochaine terre.
- Au début de chaque année où le Roi met une terre en vente, un message le dit (journal).
- Une page « Les terres du Roi » dans l'aide.

### 23.5 Mesures (étape 4, 2026-12-01 ; `docs/mesures/terres_*.txt`, 3 parties par ligne, Normal)
Les joueurs automatiques achètent une terre quand le Roi la vend et qu'il leur reste de quoi payer la taxe et les frais
(la même prudence que pour le Colosse), puis y bâtissent le même motif que dans le cœur.

| Joueur | Prix | Ville au plus haut | Achats (ans) | Or en fin de partie | Colosse | Score médian |
|---|---|---|---|---|---|---|
| Expert, sans terres | — | 24 060 | — | 73 000 à 225 000 | 6 | 52 080 |
| Expert | 15 / 30 / 60 / 100 k | 49 000 | 4 terres, ans 5 à 7 | 200 000 à 440 000 | 6 | 84 045 |
| Expert | **15 / 40 / 100 / 200 k** | 49 000 | 4 terres, ans 5 à 9 | 160 000 à 370 000 (médiane 180 000) | 5 à 6 | 83 105 |
| Lent | 15 / 30 / 60 / 100 k | 24 000 à 30 700 | 1 terre, an 8 à 10 | 45 000 à 108 000 | 2 à 3 | 45 440 |

Lecture : la ville d'un bon joueur double et grandit jusqu'à l'an 9 au lieu de s'arrêter à l'an 5-6 ; les achats
donnent un but chaque année des ans 5 à 9. L'or déborde moins, sans disparaître (une ville deux fois plus grande paie
deux fois plus d'impôt). Le joueur lent automatique, très prudent, achète tard : c'est la 1re terre (15 000) qu'il
faudra peut-être baisser si Max trouve aussi qu'elle arrive tard.

Fluidité (`outils/mesure_perf.gd`, 1280 × 720, carte 64 × 64 entièrement bâtie, 3 626 cases) : 5,2 ms par image en
médiane, 14,6 ms au 95e centile (plus de 60 images par seconde) ; 2,8 ms avant sur la carte de 48 × 48.
