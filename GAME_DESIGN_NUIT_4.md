# Game design — dossier de la nuit 4 (16-17 novembre 2026)

Écrit par Claude pendant la nuit, à relire par Max. **Mise à jour en fin de nuit : la proposition A a été codée**
(`REGLES.md` §20, sans effet sur l'équilibre si on ne s'en sert pas, vérifié). Aucune autre règle n'a été changée : le jeu est à deux étapes du test des amis (J13 : tu joues deux parties ; J14 : le kit),
et chaque règle actuelle est mesurée. Changer l'équilibre sans que tu aies joué aurait fait perdre ces mesures.
Ce dossier dit **où va le jeu**, **ce qui manque pour qu'il soit amusant longtemps**, et **dans quel ordre le faire**.

---

## 1. Le jeu en une phrase

> Tu bâtis la cité des morts pour un Roi sans tête : chaque année il exige un caprice, chaque caprice tenu lui élève
> un étage de son Colosse, et au bout de dix ans on mesure ta ville, tes paliers et sa statue.

Ce que le joueur **ressent** quand ça marche : la lande noire qui s'allume quartier par quartier (ambre = la vie servie),
la pression d'un maître absurde, et la fierté de voir la statue monter au bord de l'île.

## 2. Les trois piliers (ce qui rend ce jeu différent d'un city-builder romain)

| Pilier | Ce qu'il apporte | État |
|---|---|---|
| **Le Roi** | Une pression extérieure qui change chaque année (décrets, audit, sacrifice) ; un objectif de long terme (Colosse) | **Fait** : décrets (§15, §17.6), audit (§14), Colosse en 6 étages (§17.3) |
| **La lumière** | La santé de la ville se lit sans interface : un quartier servi brille, un quartier oublié s'éteint | **Fait à l'écran** (étape 2) ; **aucun effet de jeu** : c'est le prochain levier (§4, idée B) |
| **Les mandats** | Chaque partie est différente : cartes à numéro, décrets tirés, bâtiments sous cadenas | **Fait** : cartes (§19), cadenas (§18) ; il manque des **départs** différents (§4, idée D) |

## 3. Diagnostic : ce qui peut lasser (par ordre de risque)

1. **Le milieu de partie est plat** (an 3 à 6). Une fois le plan de quartier trouvé, on le recopie : le décret de l'année
   est la seule surprise. Mesuré : un plan fixe répété tient toute la partie (audit du 12/11).
2. **Aucune décision d'espace forte.** Tout fait une case, aucun bâtiment n'oblige à réserver de la place ni à choisir
   *où* : la ville finale est un tapis régulier (constat n°1 de l'audit visuel).
3. **L'argent n'a qu'une sortie** (le Colosse). Avant J7 il débordait ; le Colosse l'absorbe, mais c'est un bouton,
   pas un choix.
4. **Le blocage des travailleurs** (`TODO.md` 12) : prévenu par le journal, toujours possible. Un débutant peut rester
   coincé trois ans.
5. **Les caprices sans coût** : « Ville vivante » est tenue sans effort par toute ville bien bâtie (`TODO.md` 16).

Ce qui marche déjà et qu'il ne faut **pas** casser : la boucle services → montée des maisons → impôt, très lisible ;
le rythme des imprévus ; l'audit (tricher un peu paie, beaucoup est un pari) ; la fin à l'an 10 avec un score.

## 4. Les propositions (chacune : effet, coût, risque)

### A. « Mettre au repos » un bâtiment *(**fait cette nuit**, `REGLES.md` §20 — à relire)*
- **Quoi** : un clic sur un service le met « au repos » : il ne sert plus, ne coûte que la moitié de son entretien et
  **rend ses travailleurs**. Un autre clic le rouvre.
- **Pourquoi** : sort du blocage des travailleurs sans démolir (TODO 12) ; donne au joueur un vrai geste de gestion quand
  un décret (Gardiens) ou un imprévu tire sur la main-d'œuvre.
- **Coût** : `sim/` (un drapeau par case, sauvegarde), un bouton dans la fiche, 6 à 8 tests. Une session Opus / moyen.
- **Risque** : faible (le joueur choisit ; rien ne change si on ne s'en sert pas).

### B. La lumière devient une règle : les **quartiers illuminés** *(pilier lumière — priorité 2)*
- **Quoi** : un bloc de 6 × 6 où **toutes** les maisons sont « allumées » (état déjà calculé par `CarteDeLumiere`)
  devient un **quartier illuminé** : +10 % d'impôt sur ses maisons, et il compte pour le score (+500 par quartier à l'an 10).
- **Pourquoi** : relie ce qu'on voit à ce qu'on gagne ; donne un **but d'espace** (finir un quartier plutôt qu'étaler) ;
  récompense la belle ville. C'est le meilleur remède au milieu de partie plat (problème 1) sans nouvelle image.
- **Coût** : l'état « allumé » vit aujourd'hui dans `game/` (affichage) : il faut le **descendre dans `sim/`** (règle n°1
  de l'architecture). Une session de règles + une session de code. Opus / élevé.
- **Risque** : moyen (l'impôt monte : à mesurer avec le joueur automatique sur 20 parties).

### C. Des caprices qui coûtent *(décrets — priorité 3, après les retours des amis)*
Remplacer « Ville vivante » (gratuit) par un caprice qui demande un **sacrifice visible** :
- **La Dîme d'ombre** : finir l'année avec au moins N oboles **non dépensées** (N grandit avec la ville) — oblige à
  renoncer à construire.
- **Le Deuil** : démolir un bâtiment de culture de son choix avant le mois 12 — un choix douloureux et rapide.
- **La Procession** : un chemin continu de la barque du Passeur au pied du Colosse — une contrainte d'espace.
Chaque idée garde le vocabulaire de `THEME_MORTS.md` ; les noms exacts sont à valider avec toi.

### D. Des départs différents *(mandats — priorité 4)*
Au lancement, en plus du numéro de carte : **un vœu du Roi pour toute la partie**, tiré parmi trois, par exemple
« Pas de Fosse des spectres » / « Le Colosse coûte 20 % de plus mais chaque étage double son bonus » /
« Trésor de départ divisé par deux, sacrifice −20 % ». C'est aussi la bonne forme pour les **trois difficultés** (J9) :
au lieu de chiffres cachés, des vœux lisibles, cumulables pour « difficile ».

### E. Les grands bâtiments *(étape 4 de la refonte — plus tard, gros chantier)*
Le Grand sanctuaire 2 × 2, puis la Fosse et le Tribunal 3 × 3 (`experimentation_visuelle/13_PLAN_PRODUCTION.md`).
Ils créent les décisions d'espace qui manquent (problème 2) et cassent le tapis régulier. Coût élevé (`sim/`,
sauvegarde v3, tri d'affichage) ; **cette nuit, les nouveaux dessins de ces quatre grands services ont été faits plus
larges (80 % de la case) pour préparer ce passage**, sans toucher aux règles.

## 5. L'ordre recommandé

| Quand | Quoi | Pourquoi dans cet ordre |
|---|---|---|
| Maintenant | **J13** : tu joues deux parties (avec le glow-up de cette nuit) | Personne n'a encore joué une partie entière de 20 minutes |
| Puis | J11 (barre du haut), J14 (kit), **test des amis** | Les retours décident des priorités suivantes |
| Après le test | **A** (fermer un bâtiment) | Petit, sûr, corrige un vrai blocage |
| Ensuite | **B** (quartiers illuminés) puis **C** (caprices qui coûtent) | Le cœur du « milieu de partie » |
| Plus tard | **D** (vœux / difficultés), puis **E** (grands bâtiments) | D est simple ; E est le plus gros chantier |

## 6. Questions pour toi (réponses courtes suffisent)

1. **A** « mettre au repos » (codé cette nuit) : on le garde ?
2. **B** quartiers illuminés : l'idée te plaît-elle (bonus d'impôt **et** points de score) ?
3. **C** : laquelle des trois idées de caprice préfères-tu (Dîme d'ombre, Deuil, Procession) ?
4. **D** : les difficultés sous forme de « vœux du Roi » visibles, plutôt que des chiffres cachés ?
