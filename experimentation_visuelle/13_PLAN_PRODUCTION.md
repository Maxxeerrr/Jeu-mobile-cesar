# 13 — Plan de production de la refonte

Écrit le 13 novembre 2026. Il remplace l'ordre du `06_PLAN_REFONTE.md` en y intégrant les empreintes
multi-cases et la charte (`08` à `12`). **Aucun crédit Scenario n'est dépensé, rien n'est intégré.**
Une « session » = une tâche, des tests à la fin, comme dans `CLAUDE.md`.

> **État au 13 novembre 2026 : l'étape 0 est réalisée (9 crédits dépensés sur 9 autorisés). Résultats et problèmes dans `14_RESULTATS_ETAPE_0.md`. La porte G0 attend ta décision.**
>
> **État au 15 novembre 2026 (fin de journée) :** étapes 1 et 2 faites (`STYLE.md` §16-17). **Étape 3 : production
> terminée** (`STYLE.md` §18-19) : quatre familles de quartier (46 maisons), quatre palais signatures, images lointaines
> (atlas en trois pages réduites), 8 ruines (deux par famille) ; 192 crédits sur 300 (156 + 36). **Porte G3 : validée
> sous réserves** (15/11, ville dense de 9 quartiers, servie puis froide : `captures/validation_G3/LISEZ_MOI.md`) :
> ardoise et roc froids se confondent au dézoom maximal ; le monument d'ardoise domine moins que les trois autres ;
> les services (étape 5) masquent souvent les monuments. Test des 5 secondes v5 prêt, non lancé (`test_5_secondes_v5/`).
> L'étape 4 n'est pas commencée ; elle attend ta décision.

## 1. Résumé

| | |
|---|---|
| Étapes | 10 (de 0 à 9), chacune **réversible** et terminée par une porte « go / no-go » |
| Sessions | **45 à 61** (*estimé*, à partir du rythme des nuits précédentes) |
| Crédits Scenario | **270 à 350**, **360 à 450** avec 30 % de reprises, sur 1 026 restants (*estimé*, base 3 crédits par bâtiment, relevé en `04`) |
| Première action | L'**étape 0** : valider la direction dans le prototype isolé, **0 à 9 crédits**, sans toucher au jeu |
| Ce qui change l'image dès le début | Étapes 1 à 3 : une douzaine de sessions, environ 50 crédits, **aucune règle modifiée** |
| Ce qui est risqué | L'étape 4 (empreintes multi-cases) : c'est la seule qui change `sim/` |

## 2. Les décisions qui te reviennent

Pour chacune : ma recommandation, ce qu'elle débloque, et quand elle devient nécessaire.

| # | Question | Ma recommandation | Débloque | Nécessaire avant |
|---|---|---|---|---|
| **D1** | Les empreintes de `09` §2 (1 × 1, 2 × 2, 3 × 3, Colosse ; 1 × 2 et 2 × 3 plus tard) ? | Oui, **pilote d'abord** : Sanctuaire 2 × 2 et Grand sanctuaire 3 × 3 | Étapes 4 et 5 | Étape 4 |
| **D2** | Jardin d'asphodèles : 2 × 2 ou 1 × 1 ? | **1 × 1 au début**, décider après la remesure d'équilibre | Vague A | Étape 5 |
| **D3** | Zone de service mesurée **depuis le bord** de l'empreinte ? | Oui (la zone dessinée reste un carré net) | Étape 4 | Étape 4 |
| **D4** | Rectangles (1 × 2, 2 × 3) avec rotation ? | **Pas maintenant**, décider après la vague A | Vague B | Étape 5 |
| **D5** | Les cinq sens de couleur et les trois ajustements (culture, brume haute, saisons) ? (`10` §1) | Oui | Étapes 1 et 2 | Étape 1 |
| **D6** | Les chemins ne sont éclairés **que là où l'on vit** ? (`10` §5) | Oui | Étape 2 | Étape 2 |
| **D7** | Interface : deux papiers (nuit / Roi), or = Roi (oboles en laiton), turquoise = main du joueur ? (`11` §2) | Oui | Étape 7 | Étape 7 |
| **D8** | Police : un **essai** dans le prototype isolé ? (nouvelle dépendance, règle 5) | Oui pour l'essai ; l'ajout au jeu se décide après | Étape 7 | Étape 7 |
| **D9** | Cadre : une branche de travail, une **nouvelle règle de session** dans `CLAUDE.md` / `ROADMAP.md` pour les empreintes (elles touchent `sim/`, ce que les règles 10 à 12 interdisent), `STYLE.md` mis à jour après la porte G0 | Oui | Étape 1 (branche, `STYLE.md`), étape 4 (règle) | Étape 1 |
| **D10** | Crédits du kit de validation : **9 crédits** (3 images), réserve de reprise de 9 non touchée sans ton accord ; ou **0** (option sans crédit, §4) | 9 | Étape 0 complète | Étape 0 |

Les décisions de gameplay (décrets, Colosse, Jeûne…) restent celles de `07_BILAN_MISSION.md` : ce plan ne les rouvre pas.

## 3. L'ordre de la refonte

Légende : **G** graphique seulement (`game/`, `assets/`) · **M** touche les règles (`sim/`, `REGLES.md`).

| Étape | Contenu | Nature | Sessions | Crédits | Porte de sortie |
|---|---|---|---|---|---|
| **0. Valider** | Prototype v2 isolé : les essais du §4. **Aucun changement du jeu** | G | 2 à 3 | 0 à 9 | **G0** : les cinq critères du §4 sont tenus. Sinon, on corrige la charte, pas le jeu |
| **1. Palette et sol** | `STYLE.md` mis à jour ; étalonnage froid des sprites ; routes pavées et lampes des chemins habités ; socles neutres ; culture en turquoise blanchi ; brume haute recolorée ; saisons à ±10 % | G | 2 à 3 | 0 | **G1** : budget d'ambiance mesuré sur une vraie partie (`outils/mesurer_ambiance.py`) |
| **2. Lumière et brume** | Carte de lumière (`carte_de_lumiere.gd`) ; quatre états d'habitation ; flaques cuites avec le sol ; brume en hachures qui recule ; fond du monde et ruines hors carte | G | 4 à 5 | 0 à 3 | **G2** : ambiance tenue, **mesure de performance** (PC le plus faible disponible), un quartier froid se lit en vue moyenne |
| **3. Silhouettes 1 × 1** | Sprites non carrés ; atlas en deux pages et images lointaines ; variantes **par quartier** ; 5 rangs refaits (≈ 12 images) ; 6 à 8 palais | G | 5 à 6 | 36 à 50 | **G3** : test des silhouettes (§4) sur une ville pleine ; le motif répété a disparu (capture de ville finie) |
| **4. Moteur d'empreintes (pilote)** | Session de règles (`REGLES.md`, validée par toi) ; `sim/` : ancre et cases réservées ; tri d'affichage ; aperçu N × M ; sauvegarde v3 ; joueur automatique recalé. Pilote : **Sanctuaire 2 × 2** et **Grand sanctuaire 3 × 3** | **M** | 4 à 6 | 6 à 12 | **G4** : tous les tests passent, 6 parties prudentes remesurées (aucune régression sur les 1 × 1), test du cas d'école du tri |
| **5. Services au nouveau gabarit** | Vague A : Fontaine, Bains de flamme froide, Jardin (selon D2), Fosse des spectres, Tribunal. Vague B (selon D4) : rotation, Entrepôt, Marché, Registres, Théâtre, Grands bains. Remesure de l'équilibre **après chaque vague** | G + M (data) | 6 à 9 | 60 à 75 | **G5** par vague : parties prudentes remesurées |
| **6. Colosse** | Statue révélée par étages, échafaudage, cérémonie, halo, point d'or sur la mini-carte. **Branchement aux règles quand les décrets sont codés** (chantier de gameplay à part) | G (image) | 3 à 4 | ≈ 6 | **G6** : lisible à 220 px et sur la mini-carte |
| **7. Interface** | Police, papier de nuit, barre du haut, carte du décret, fiche en registre, journal à trois niveaux, mini-carte (`11` §3) | G | 7 à 9 | ≈ 10 | **G7** : contraste mesuré (≥ 4,5 : 1), HUD ≤ 20 % de l'écran |
| **8. Le Roi à l'écran** | Lettres, trois humeurs, cachets, fin de partie sur papier du Roi | G | 6 à 8 | ≈ 30 | **G8** : une lettre se comprend en une lecture (test avec quelqu'un d'autre) |
| **9. Finitions** | Âmes en files, grands palais par regroupement **visuel** (4 palais voisins dessinés comme un seul), décor de quartier, titre accordé, 4ᵉ variantes, réglage PC modeste | G | 6 à 8 | ≈ 150 | Selon l'envie et le temps |

**Pourquoi cet ordre**

1. Les étapes 0 à 3 se voient tout de suite et **ne touchent aucune règle** : on peut s'arrêter après n'importe laquelle.
2. L'étape 4 est la seule à risque ; elle n'arrive qu'une fois l'image validée, avec **deux** bâtiments seulement.
3. L'interface vient après la matière et les empreintes (elle montre des tailles et des zones) ; la refaire deux fois coûterait cher.
4. Le Colosse est préparé tôt (image) mais branché tard (règles).

Les étapes 6 à 8 **dépendent du chantier de gameplay** (décrets et Colosse dans `REGLES.md` et `sim/`), hors de ce plan.

## 4. Le petit ensemble qui valide la direction (étape 0)

C'est la réponse à « quelles ressources valident définitivement la direction ? ». Un **prototype v2**, isolé
(dans `experimentation_visuelle/prototype/`, jamais dans le jeu), avec **les 16 images déjà produites** et **trois images nouvelles**.

### 4.1 Ressources

| Ressource | Source | Crédits |
|---|---|---|
| 4 palais (`columbarium`, `fleches`, `reliquaire`, `degres`) | Existent | 0 |
| 3 rangs (`tombe_maison`, `caveau`, `mausolee`) | Existent | 0 |
| Bains (rotonde), jardin clos | Existent ; le jardin sert de **2 × 2 provisoire** | 0 |
| Statue du Colosse, lampe, cyprès, 2 âmes, obélisque, banc, 4 ruines | Existent | 0 |
| Image de référence d'humeur | `A_ville_estampe_royale.png` | 0 |
| **Abri de brume** (rang 1) | **À générer** : 1 image 1024² transparente | 3 |
| **Sanctuaire 2 × 2** | **À générer** : 1 image 1536 × 1024 transparente | 3 |
| **Grand sanctuaire 3 × 3** | **À générer** : 1 image 1536 × 1024 transparente | 3 |
| Routes pavées, lumière, brume, interface | Code (prototype) | 0 |
| **Total demandé** | | **9** (+ 9 de réserve, non dépensés sans ton accord) |

**Option sans crédit** : remplacer le Sanctuaire par les Bains agrandis, le Grand sanctuaire par rien, l'abri par la tente actuelle.
On valide alors tout **sauf** le 3 × 3 et l'échelle du rang 1. C'est moins complet, pas inutile.

### 4.2 Les sept essais (tous sans crédit supplémentaire)

| # | Essai | Ce qu'il tranche |
|---|---|---|
| E1 | **Étalonnage froid** des 9 sprites chauds (`10` §2) | Peut-on les garder sans les regénérer ? |
| E2 | Un quartier à **quatre états de lumière** + brume qui recule | Se lit-on sans interface ? |
| E3 | Les **cinq rangs côte à côte**, en silhouette noire à 220 px | La progression se lit-elle à la forme ? |
| E4 | Un quartier en **routes pavées** avec 2 × 2 et 3 × 3 dans le plan | Les empreintes cassent-elles le papier peint ? Le tri tient-il ? |
| E5 | **Colosse révélé par étages** (découpe de la statue finale) + échafaudage | L'échelle reste-t-elle constante ? |
| E6 | **Réduction à vue large** d'un sprite 768 px (sans mipmaps) | Faut-il des images lointaines ? (`12` T4) |
| E7 | Interface : **papier de nuit** contre **papier du Roi**, maquette fixe, avec 2 polices candidates | La hiérarchie « une seule chose claire » fonctionne-t-elle ? |

### 4.3 Les cinq critères de la porte G0

| # | Critère | Mesure |
|---|---|---|
| C1 | **Ambiance** | Vue moyenne : luminosité 55 à 70, pixels très sombres 38 à 50 %, pierre beige ≤ 8 %, très clairs ≤ 8 % (`mesurer_ambiance.py`) |
| C2 | **Test des 5 secondes** | Trois personnes qui n'ont pas vu le jeu, devant une capture en vue large, montrent : où est le Roi, où la ville vit, où elle est mal servie. 3 bonnes réponses sur 3 pour au moins 2 personnes |
| C3 | **Silhouettes** | À 220 px, en noir : on distingue les 5 rangs et les 4 catégories de service |
| C4 | **Lisibilité des états** | Les 4 états d'habitation se distinguent en vue moyenne, avec la brume ; et en niveaux de gris, la différence reste visible |
| C5 | **Performance** | ≤ 4 ms par image sur ton PC, carte pleine ; chiffre noté pour un PC plus faible si tu en as un |

**Si C1 à C5 sont tenus, la direction est validée définitivement** et la charte devient la référence (`STYLE.md` mis à jour à l'étape 1).
Si un critère échoue, on corrige **la charte** (une valeur, une règle) et on refait **cet essai seulement**.

## 5. Règles de génération Scenario (pour toute image de la refonte)

À coller en tête de chaque demande. Elles viennent de la charte ; les images de la nuit les respectent déjà, sauf la couleur de pierre et le nombre de fenêtres.

| Sujet | Règle |
|---|---|
| Modèle et prix | Flare, transparent, qualité moyenne : **3 crédits** par image (relevé en `04`). Pas de haute qualité pour un bâtiment |
| Taille source | 1024² pour un 1 × 1 ; **1536 × 1024** pour un 2 × 2 ou plus (même prix) |
| Style | Gravure sur linoléum, contour noir épais, aplats, hachures croisées, grain d'imprimerie |
| Vue | Isométrique 2:1, façade principale à droite-avant, lumière douce du haut-gauche, **aucune ombre portée** |
| Pierre | **Gris-vert froid, désaturé** (cibles `#545d4e`, `#889275`), pas de beige, pas de kaki ; os crème **en liserés seulement** |
| Toit | Selon la catégorie (`10` §3) |
| Ouvertures | **1 à 3 allumées** (ambre) pour un 1 × 1 ; 4 à 8 pour un 2 × 2 ou plus ; les autres noires |
| Signe | Un seul détail propre (os de faîte, numéro, cachet) |
| Interdits | Colonnes, frontons, créneaux, crânes sur les murs, torches de bois, runes, visage |
| Fond et cadrage | Fond transparent, pied sur le bord bas, bâtiment à 65 % de la largeur (75 % au plus) |
| Variantes | Même texte, détail changé (un seul élément à la fois) ; **une image d'essai avant tout lot** |
| Contrôle | Chaque image est posée dans un quartier test, puis la capture est mesurée avec `outils/mesurer_ambiance.py`, avant d'être gardée |

**Aucune génération avant l'étape 0 terminée**, sauf les 3 images du kit si tu autorises D10.

## 6. Budget estimé des images (étapes 3 à 8)

| Lot | Images | Crédits (×3) |
|---|---|---|
| Habitations : abri ×2, tombe ×2, caveau ×2, mausolée ×2, palais ×2 à 4 | 10 à 12 | 30 à 36 |
| Services 2 × 2 (8 images, dont 2 déjà possibles : bains, jardin) | 6 | 18 |
| Monuments 3 × 3 (grand sanctuaire dans le kit) | 2 à 3 | 6 à 9 |
| Services 1 × 2 et 2 × 3 (si D4) | 6 à 8 | 18 à 24 |
| Mobilier 1 × 1 (variantes manquantes) | 8 à 10 | 24 à 30 |
| Colosse : échafaudage, cérémonie | 2 | 6 |
| Interface : papier, 10 emblèmes (2 planches), mains, cachets | ≈ 10 | ≈ 40 |
| **Sous-total** | **≈ 50 à 60** | **≈ 150 à 180** |
| Finitions (étape 9) | ≈ 40 | ≈ 120 à 150 |
| Reprises (30 %) | | ≈ 90 à 100 |
| **Total avec reprises** | | **≈ 360 à 430** (sur 1 026 restants) |

## 7. Cadre de travail (D9)

- Une **branche** par étape, des étiquettes `estampe-E1`… (comme `refonte-R1` à `R4` en nuit 3).
- Chaque session suit la **checklist de fin de session** de `CLAUDE.md` (tests, 3 à 5 étapes de vérification, message de commit, `ROADMAP.md`).
- Les étapes G (1 à 3, 5 en partie, 6 à 9) relèvent de l'**exception de la règle 12** (`game/`, `assets/`, `outils/`, documentation, jamais `sim/`).
  Elle est à renouveler pour la nouvelle série.
- L'étape 4 demande une **règle nouvelle** : « session d'emprise », qui autorise `sim/`, `REGLES.md` et `data/` pour les empreintes seulement.
  Tu la décides ; je ne la crée pas.
- Mesures de référence avant chaque étape : tests (590 aujourd'hui), joueur automatique, `mesurer_ambiance.py`, temps d'image.

## 8. Plan de repli : si tu refuses les empreintes (D1)

Les étapes 0 à 3 et 6 à 9 ne changent pas. Les étapes 4 et 5 sont remplacées par :

| Remplacement | Effet |
|---|---|
| **Services toujours 1 × 1**, mais dessinés plus hauts et plus riches (sprites en portrait) | Les monuments gardent un poids visuel par la hauteur |
| **Regroupement visuel** (étape 9 avancée) : quatre palais voisins au rang 5 se dessinent comme un grand édifice | Casse le motif répété **sans toucher une règle** |
| Colosse seul à plusieurs cases (site fixe) | Garde la signature du jeu |

On perd la variété de **taille** des services, pas l'identité. C'est le plan le moins cher et le moins risqué.

## 9. Ce qu'il faut de toi pour commencer

1. Les décisions **D5, D6, D9, D10** (ou le « 0 crédit »). Les autres peuvent attendre leur étape.
2. Un feu vert pour une session de prototype v2 : **uniquement** dans `experimentation_visuelle/`.
3. Dire si tu veux que je montre les captures du prototype v2 à d'autres personnes avant la porte G0 (critère C2).

Rien d'autre ne bouge tant que tu n'as pas validé.
