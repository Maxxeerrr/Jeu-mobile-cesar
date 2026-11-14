# 01 — Bilan consolidé des décrets du Roi (V3.2, complété par la V3.3)

Écrit le 12 novembre 2026, phase 1 de la mission nocturne.

## En bref

- Les six vérifications demandées ont presque toutes été faites dans la journée (bilans V3.1, V3.2 et V3.3).
  Je ne les ai pas refaites : je reprends leurs chiffres et je dis d'où ils viennent.
- **Une seule mesure manquait** : le Jeûne Royal appliqué une seule année. Je l'ai faite cette nuit
  (18 parties). Elle change la conclusion : les seuils II et III ne sont pas atteints sans effort.
- Six décrets sont validés, trois attendent ta réponse, un (la Grande Veille) reste à refaire.
- Rien n'est intégré au jeu. Les 590 tests passent (590 sur 590, 11 542 vérifications).

Dans tout ce document : **mesuré** = sorti d'une partie jouée par le joueur automatique ;
**calculé** = déduit des règles, sans partie ; **estimé** = ordre de grandeur, à confirmer.

## 1. Le cadre retenu (inchangé, non remis en question)

| Sujet | Décision |
|---|---|
| Nombre de décrets | Dix |
| Courrier | Chaque année dès l'an 2 : 3 lettres, puis 2 (ans 8 et 9), puis 1 (an 10) |
| Niveaux | I « Le Roi dicte » (ans 2 à 4), II « Le Roi s'impatiente » (5 à 7), III « Le Roi délire » (8 à 10) |
| Victoire | Terminer le Colosse, couronne comprise, avant la fin de l'an 10 |
| Étages | 500 / 1 500 / 5 000 / 15 000 / 40 000 oboles, soit 62 000 |
| Sceaux | Un sceau par exigence tenue ; un étage demande son sceau **et** ses oboles |
| Paiement d'avance | Possible, débité tout de suite, jamais remboursé ; l'étage ne compte qu'une fois scellé |
| Blâme | +1 obole par âme sur le sacrifice suivant seulement, sans cumul |
| 5 000 âmes | Objectif secondaire |

Aucun problème concret ne justifie de rouvrir ces points.

## 2. Les six vérifications demandées

### 2.1 Grande Amnistie — cohérente, à une condition d'écriture

Règle : jauge remise à 0 à la signature, +5 par mois, exigence 30 / 20 / 10 au mois 12.

Vérifié dans le code du jeu (`sim/regles_mecontentement.gd`, règle 10.6), **calculé** :
- la jauge du mois = somme des hausses, moins 5 si l'impôt est Bas, moins 3 seulement s'il n'y a
  aucune hausse ;
- le +5 du décret est une hausse. Donc : impôt Bas → +5 − 5 = **0** (la jauge gèle) ; Normal → **+5** ;
  Haut → **+10**. La baisse « ville calme » (−3) ne joue jamais pendant l'Amnistie.

| Exigence | Mois d'impôt Bas nécessaires | Impôt perdu (**mesuré**, part de l'année) | Bilan avec le sacrifice épargné |
|---|---|---|---|
| I : jauge ≤ 30 | 6 | 19 à 25 % | +6 à +14 % |
| II : jauge ≤ 20 | 8 | 28 à 34 % | autour de zéro |
| III : jauge ≤ 10 | 10 | 38 à 42 % | −8 à −15 % |

**Condition pour l'intégration** : le +5 doit être codé comme une cause de hausse, dans la même
somme que les autres. S'il était ajouté à part, un mois d'impôt Bas ferait baisser la jauge de 3
et l'exigence deviendrait gratuite.

Statut : **validé, sujet clos** (ta décision de la V3.2).

### 2.2 Grandeurs — le niveau III à 75 % de palais est bien trop facile

**Mesuré** (V3.1) : une ville terminée a 97 à 100 % de palais ; l'exigence est acquise sans rien faire.

Trois alternatives étudiées (V3.2), une jouée pour de bon (V3.3, 9 parties) :

| Option | Verdict |
|---|---|
| A. 75 % de palais + 10 % d'habitations occupées en plus | Écartée : 38 abris de brume suffisent |
| B. 75 % de palais + un rang gagné pour deux habitations | Solide, mais difficile à lire pour le joueur |
| **C. 75 % de palais + 10 % de palais en plus qu'au mois 1** | **Proposée** |

Option C, quartier réellement bâti au sud (**mesuré**) :

| | Expert, an 8 | Moyen, an 10 | Moyen, an 8 (ville qui grandit) |
|---|---|---|---|
| Palais, début → fin | 371-376 → 424 | 367-376 → 419-424 | 108-155 → 227-356 |
| Objectif atteint | mois 5 | mois 5 | mois 1 ou 2, sans quartier |
| Coût du quartier | 11 965 oboles | 11 965 oboles | — |
| Bâtiments à l'arrêt | 0 | 0 | 0 |

Aucun seuil n'a été inventé : 75 % et 10 % viennent de ces mesures.
Statut : **proposé, attend ta réponse**.

### 2.3 Grande Veille — la portée +2 n'apporte presque rien

**Mesuré** (V3.2, au mois 12) :

| | Début de partie (an 3) | Ville développée (an 6 et après) |
|---|---|---|
| Habitations mieux desservies | 2 à 10 sur 16 à 32 | 0 à 2 sur 401 |
| Habitations qui monteraient en rang | 2 à 8 | 0 à 2 |
| Âmes possibles | +4 à +5 % | 0 % |
| Services qu'on pourrait ne pas bâtir | 3 à 7 sur 19 à 27 | 58 à 60 sur 258 |
| Coût : entretien doublé | 8 % des impôts | 3 à 4 % des impôts |

En début de partie le gain existe mais reste petit ; ensuite il est nul. Le bilan est négatif :
tu as refusé de garder un décret au bilan négatif, je l'ai donc retiré.

Trois remplacements mesurés (V3.3). Un seul tient : **« Les Veilleurs du Roi »** (une âme sur N
travaille au lieu d'une sur deux ; impôt +25 % ; exigence : aucun bâtiment à l'arrêt au mois 12).
Une âme sur 5 ne change rien, une sur 12 est infaisable ; les valeurs 6 et 9 ne sont **pas mesurées**.

Statut : **à refaire**. Piste retenue, sans chiffre.

### 2.4 Jubilé des Flammes — l'incohérence est résolue

L'écart « 131 apparues, 127 éteintes, dont 10 non prises en charge » venait de **ma mesure** : les
10 étaient comptées à l'intérieur des 127, et l'écart de 4 était des flammes encore allumées au
mois 12. L'outil applique maintenant la règle pour de bon.

| Catégorie | Définition | Recouvre une autre ? |
|---|---|---|
| Apparue | Un bâtiment prend feu, par tirage ou par propagation | — |
| Éteinte | Le mois suivant, un poste libre à portée s'en charge | Non |
| Non prise en charge | À portée d'un poste, mais tous sont pris ce mois-ci | Non |
| Sans poste | Aucun poste à portée | Non |
| **Bâtiment brûlé** | Non prise en charge + sans poste | C'est leur somme |
| Propagation | Chaque voisin d'un bâtiment brûlé a 1 chance sur 4 de prendre feu : c'est une **nouvelle** flamme apparue | Comptée une fois, comme apparue |

**Formule** : réglées = éteintes + brûlés, du mois 1 au mois 12. Une flamme encore allumée au mois 12
compte l'année suivante. Aucun événement n'est compté deux fois.
Bâtiments brûlés et propagation sont distincts : la propagation est **mesurée** à 0 à 4 par an.

Seuils (**mesuré**, 252 années simulées) : au niveau I il y a trop peu de flammes (2 à 16 par an) pour
qu'une proportion ait un sens ; aux niveaux II et III on perd 3 à 5 % sans renfort, moins de 2 % avec
des postes doublés.

Statut : **proposé, attend ta réponse** — I : chaque bâtiment à portée d'un poste en marche au mois 12 ;
II : 1/20 ; III : 1/40 ; toujours arrondi vers le haut. La forme du niveau I n'a pas été mesurée telle quelle.

### 2.5 Bonnes Odeurs — démolir ses marchés était trop rentable à 8 cases

**Mesuré**, ville de l'expert, carte pleine :

| | Portée 8 (V3.1) | Portée 6, éclaircie seule | Portée 6, marchés déplacés |
|---|---|---|---|
| Marchés démolis | 22 sur 36 | 19 sur 36 | 36 sur 36 |
| Marchés neufs pendant l'année | 0 | 0 | 20 |
| À rebâtir l'année suivante | 22 (3 960 oboles) | 2 (360 oboles) | 8 |
| Coût total | 3 960 oboles | 360 oboles | 5 040 oboles |
| Habitations sans offrandes pendant l'année | 0 | 0 | 0 |
| Habitations sans offrandes au retour, si on ne rebâtit pas | 96 sur 376 | 8 | — |
| Habitations au bon air | 81 % | 64 % | 94 % |
| Effet sur l'impôt | +16 % | +7 % | +22 % |

- À 8 cases, les trois quarts s'obtiennent en démolissant seulement : le décret est une prime.
- À 6 cases, la moitié s'obtient en éclaircissant, les deux tiers et les trois quarts demandent
  de déplacer des marchés. Les seuils 1/2, 2/3, 3/4 ne changent pas.

Statut : **proposé, attend ta réponse** — portée 6. Réserve : +22 % d'impôts pour 5 040 oboles reste généreux.

### 2.6 Jeûne Royal — mesure nouvelle de cette nuit

**Ce qui est compté** (vérifié dans l'outil) : une offrande vendue est une offrande qui ne tient pas
dans les entrepôts. Sous le décret, la moitié de ce que la ville aurait mangé retourne dans les
entrepôts ; ce qui déborde est vendu au Roi. Rien d'autre n'est compté.

**Problème de la mesure précédente** : l'outil appliquait le Jeûne tous les ans, donc les entrepôts
étaient déjà pleins en janvier. J'avais écrit « retirer environ un mois » : c'était une **estimation**.

**Nouvelle mesure** : option `--jeune-an N` (Jeûne une seule année, entrepôts dans leur état normal).
18 parties : 3 par profil pour les ans 3, 6 et 9. Le joueur automatique joue comme d'habitude, sans
bâtir de jardins en plus pour le décret.

Offrandes vendues, en mois de consommation du mois 12 (c'est l'unité de l'exigence) :

| Année (niveau, seuil) | Expert | Moyen | Réussites |
|---|---|---|---|
| An 3 (I, seuil 5) | 8,3 / 8,4 / 7,2 | 6,7 / 8,4 / 9,6 | **6 sur 6** |
| An 6 (II, seuil 8) | 4,6 / 4,5 / 5,2 | 10,4 / 6,2 / 5,0 | **1 sur 6** |
| An 9 (III, seuil 11) | 7,6 / 14,5 / 13,4 | 6,1 / 6,3 / 8,1 | **2 sur 6** |

Ce que cela montre :
- Le remplissage des entrepôts pèse peu : la capacité vaut 2 à 4 mois de consommation, et le
  niveau I passe partout avec 2 mois de marge.
- Le vrai frein est **la croissance** : l'exigence se compte en consommation du mois 12, alors que
  les ventes s'accumulent pendant que la ville était plus petite. L'expert de l'an 6 (ville qui
  double dans l'année) tombe à 4,5 alors qu'il vend 8 043 offrandes.
- Le socle est d'environ 6 mois (la moitié de ce que la ville mange dans l'année). Le seuil 5 est donc
  presque acquis ; 8 et 11 demandent 2 à 5 mois de récolte en trop.

Statut : **5 / 8 / 11 conservés provisoirement**, comme demandé. Mais II et III ne sont pas atteints
sans effort, et **je n'ai pas mesuré** si des jardins en plus suffisent. Piste à examiner plus tard,
non mesurée proprement : compter en mois de consommation **moyenne de l'année** (ordre de grandeur :
4,6 deviendrait environ 7).

## 3. Les dix décrets, état au 12 novembre au soir

| # | Décret | Avantage | Contrepartie | Exigence (I / II / III) | Statut |
|---|---|---|---|---|---|
| 1 | Grande Veille | — | — | — | **À refaire** (piste : Veilleurs du Roi) |
| 2 | Monopole du Passeur | Jardin de berge à 40 offrandes | Malédiction certaine au mois 4 | Aucune disette ; 1/3, 1/2, 2/3 des jardins sur la berge | Validé |
| 3 | Grandeurs | Montée en rang en 1 mois | Terrain à 50 oboles | Abris : 1 sur 5 / 1 sur 10 ; III : 3/4 en palais **et 10 % de palais en plus** | I-II validés, **III proposé** |
| 4 | Jubilé des Flammes | 1 obole par habitation, par flamme éteinte | Flammes ×2 ; un poste, une flamme par mois | **I : tout bâtiment couvert ; II : brûlés ≤ 1/20 ; III : ≤ 1/40** | **Proposé** |
| 5 | Recensement Perpétuel | Impôt +50 % | 110 % du supplément repris au mois 12 | Tout payé sans dette ; II : « Arrangée » au pire ; III : Honnête | Validé |
| 6 | Bonnes Odeurs | Marchés à **6 cases** ; +25 % au bon air | −25 % pour les autres | Au bon air : 1/2, 2/3, 3/4 | **Proposé** (portée) |
| 7 | Corvée du Colosse | Prochain étage à moitié prix | Impôt −10 % | Étage payé avant le mois 6 / 4 / 2 | Validé |
| 8 | Grande Amnistie | Aucun sacrifice ; jauge à 0 à la signature | +5 de mécontentement par mois | Jauge à 30 / 20 / 10 au plus | Validé, clos |
| 9 | Pierre Neuve | Bâtir −30 % ; démolir rend la moitié | Bâti de l'année vieux à 36 mois | Bâtiments à travailleurs posés : 15 / 40 / 80 | Validé |
| 10 | Jeûne Royal | Consommation ÷ 2 ; 2 oboles par offrande vendue | Montée en rang en 3 mois | Vendues : 5 / 8 / 11 mois de consommation | **Provisoire** |

## 4. Modifications par rapport à la V3.1, et pourquoi

| Changement | Mesure qui le justifie |
|---|---|
| Amnistie : jauge à 0 à la signature | Sans cela, des seuils sont impossibles dès 20 de jauge au départ (calculé) |
| Jubilé : 1/5-1/10-1/20 abandonnés | Niveau I : 0 échec sur 48 années, donc gratuit ; ou pur hasard avec l'arrondi bas |
| Jubilé : 1/10-1/25-1/50 non retenus | Au 1/50, l'expert échoue 9 années sur 18 sans renfort |
| Bonnes Odeurs : portée 8 → 6 | À 8, 81 % au bon air en démolissant seulement, +16 % d'impôts pour 3 960 oboles |
| Grandeurs III : ajout des 10 % de palais | 97 à 100 % de palais dans une ville terminée |
| Grande Veille : portée +2 retirée | 0 à 5 % d'âmes gagnées, 3 à 8 % d'impôts perdus |
| Jeûne : « retirer un mois » retiré du texte | C'était une estimation ; la mesure montre que la croissance pèse bien plus |

## 5. Incertitudes restantes

1. **Jeûne II et III** : faisabilité avec des jardins en plus non mesurée.
2. **Veilleurs du Roi** : seuils 6 et 9 non mesurés ; le « ménage » des services en double est un calcul approché.
3. **Jubilé niveau I** : la règle de couverture est proposée, pas mesurée.
4. **Grandeurs** : un seul emplacement de quartier essayé ; un second décret des Grandeurs en fin de partie n'est pas vérifié.
5. **Bonnes Odeurs** : les marchés sont déplacés par un calcul, pas par un joueur.
6. **Sceaux de fin de partie** : aux ans 8 à 10 l'argent déborde (740 000 oboles à l'an 10) ; les exigences qui se paient en oboles pèsent peu.
7. **Aucun vrai joueur** n'a essayé ces décrets.

## 6. Mesures utilisées et limites des échantillons

Outil : `godot/outils/simuler_partie_prudente.gd` (joueur automatique « prudent », environ 1 minute par partie).

| Sujet | Commande | Échantillon |
|---|---|---|
| Profils | `--gaspillage 0`, `30`, `45` | Expert, moyen, maladroit |
| Jubilé | `--jubile`, `--renfort` | 252 années (6 graines par profil, 4 pour le maladroit) |
| Bonnes Odeurs | `--mesures` | 6 parties |
| Grandeurs | `--grandeurs AN` | 9 parties |
| Veilles | `--mesures` | 6 parties |
| Amnistie, impôts | `--mesures` | 2 parties par profil |
| Jeûne, tous les ans | `--jeune` | 2 parties par profil |
| **Jeûne, une seule année** | `--jeune-an AN` | **18 parties (cette nuit)** |

Limites à garder en tête :
- Le joueur automatique suit un plan fixe avec les six services partout. Un vrai joueur sera moins régulier.
- Sauf pour le Jeûne de cette nuit et les Grandeurs, les décrets sont appliqués **tous les ans** de la partie, pas une seule année.
- Le joueur automatique ne change pas de stratégie pour un décret (il ne bâtit pas de jardins pour le Jeûne, ne déplace pas ses marchés lui-même).
- Les échantillons de 2 à 9 parties donnent des ordres de grandeur, pas des probabilités.

## 7. Fichiers et tests

- Modifié cette nuit : `godot/outils/simuler_partie_prudente.gd` (10 lignes : l'option `--jeune-an` et sa ligne de résultat). **Non enregistré dans git.**
- Aucun fichier du jeu, de `REGLES.md` ou de `THEME_MORTS.md` n'est touché.
- Tests : 590 réussis sur 590 (42 fichiers, 11 542 vérifications), lancés à 21 h 10.
