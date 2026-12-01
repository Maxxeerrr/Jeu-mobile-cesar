# THEME_MORTS.md — le monde du jeu : le royaume des morts

> Décidé par Max le 2026-11-06 : le jeu quitte Rome et devient un city-builder dans
> **le royaume des morts**. Le décor et le vocabulaire changent ; **la boucle de jeu
> reste celle de `REGLES.md`** (services, quartiers qui montent, entretien, tribut,
> imprévus, objectif). Aucun chiffre ne change.
>
> Tout ce qui est marqué **PROVISOIRE** est une proposition de Claude que Max n'a pas
> encore validée ligne à ligne. Max corrige ici, et la session de rethème
> (`BRIEF_THEME_MORTS.md`) applique ce fichier tel quel.

## 1. En une phrase
Tu es **l'intendant d'une province du royaume des morts** : tu accueilles des âmes,
tu leur bâtis des quartiers, tu leur fournis oubli, offrandes, souvenirs et
veillées pour qu'elles montent en rang, et tu offres son sacrifice au souverain.

## 2. Ton (PROVISOIRE)
- **Sombre mais cosy, avec une pointe d'ironie administrative** : on gère des
  dossiers d'âmes, pas des tortures. Ni gore, ni « enfer » à la diable.
- Pas de crânes partout. Les os sont une **matière de construction**, pas une
  décoration macabre.
- Les textes restent courts et clairs. Humour sec permis dans les messages
  d'imprévus et les fins de partie, jamais dans les infobulles.
- Le registre de langue actuel du jeu (tutoiement ou vouvoiement) **ne change pas**.

## 3. Choix de monde (PROVISOIRE)
- **Inspirations grecques, noms à nous.** On reprend l'idée du fleuve de l'oubli,
  du passeur, de la pièce de monnaie dans la bouche des morts, mais on ne cite
  ni Hadès, ni le Styx, ni Charon. Le jeu ne se réclame d'aucune mythologie réelle.
- Aucun nom, image ou son issu de Caesar III ni d'un autre jeu existant (règle 8).
  Concurrents à ne pas copier : *The HELL: City Builder of the Dead*, *Sintopia*,
  *Nova Roma*, *Roman Triumph*. Notre différence : la boucle civique de Caesar III
  dans un au-delà **administratif et satirique**, pas un enfer de combats.
- **Le souverain** : « le Roi Sans-Tête » (remplace l'Empereur et « Rome » ; choisi par Max le 2026-11-09, il remplace « Roi Pâle », trop proche du Pale King de Hollow Knight, et « Roi déchu », qui est le titre français de Viego dans LoL). Un roi qui ne voit rien, n'entend rien, mais réclame son sacrifice : couronne posée sur un col vide, jamais de crâne (règle de `STYLE.md`).
  - **Son nom** : « **Polydegmon, le Roi Sans-Tête** » (choisi par Max le 2026-12-01). C'est un surnom grec
    d'Hadès qui veut dire « celui qui reçoit beaucoup » : il reçoit les âmes et les sacrifices. Ce nom vient de la mythologie, il n'appartient donc à personne.
    *À vérifier : qu'aucun jeu connu ne l'utilise déjà pour un personnage (la recherche en ligne n'a pas pu être faite le 2026-12-01).*
  - **Sa signature** (validée le 2026-12-01) : dessinée à la main par Max (un grand P dont la boucle passe au-dessus du nom,
    deux grands traits soulignés et « R.S.T » en petit), puis redessinée à la plume en calligraphie par Scenario
    (version n°3, `asset_hhnfXaTUQnRfYN5c6vHtGGpu`), à l'encre brune. Fichiers dans `assets_ia/sceau_roi/` :
    `signature_polydegmon.png` (celle qui est retenue) et `signature_main_de_max.png` (l'originale).
  - **Son sceau** (validé le 2026-12-01) : un sceau de cire avec, en relief, une couronne, un visage aux yeux plissés
    et un sourire carnassier plein de dents, barré d'une **croix complète** (un X). Le visage est **le nôtre**,
    il ne copie pas l'emblème de One Piece (règle 8). Cire **rouge sang**, avec le relief plus sombre.
    Image retenue par Max : le sceau n°3, peint par Scenario (`asset_hHWYp7MAodCzpBUVWHXhuvDS`). Dans le jeu
    (`godot/assets/roi/`) : rouge (`sceau_polydegmon.png`), or quand l'ordre est tenu (`_tenu`), fêlé quand il est raté (`_rate`).
- **Le fleuve** : « le fleuve d'Oubli » (remplace la rivière/le Tibre).

## 4. Vocabulaire (PROVISOIRE) — Rome → royaume des morts

> **2026-11-24 : remplacé pour tout ce qui est affiché au joueur par `docs/VOCABULAIRE.md`** (retour des
> testeurs : mots trop compliqués). Les mécaniques et les ressources portent des mots simples (or, habitants,
> nourriture, taxe du Roi, ordre du Roi, médaille, famine, incendie…). Le décor garde le style ci-dessous
> (Roi Sans-Tête, Passeur, fleuve d'Oubli, Colosse). Les tableaux suivants restent pour l'histoire et les
> identifiants internes.

### 4.1 Mots du jeu
| Avant | Après | Note |
|---|---|---|
| deniers | **oboles** | la monnaie ; texte seulement |
| habitants | **âmes** | |
| blé (stock, production, famine) | **offrandes** | « famine » → « disette d'offrandes » |
| tribut à Rome / à l'Empire | **sacrifice au Roi Sans-Tête** | choisi par Max le 2026-11-09 (« tribut » ne fait plus assez royaume des morts). **Texte affiché seulement** : `REGLES.md`, les identifiants du code et les tests gardent « tribut ». |
| Rome, l'Empire, l'Empereur | **le Roi Sans-Tête**, **le royaume** | |
| rivière, eau (terrain) | **fleuve d'Oubli** | |
| révolte, émeute | **troubles des ombres** | |

### 4.2 Niveaux d'habitation (identifiants internes inchangés)
| Identifiant | Avant | Après |
|---|---|---|
| `parcelle` | Parcelle | **Habitation vide** (avant le 2026-11-21 : « Terrain nu ») |
| `tente` | Tente | **Abri de brume** |
| `maison` | Maison | **Tombe-maison** |
| `villa` | Villa | **Caveau** |
| `domus` | Domus | **Mausolée** |
| `palais` | Palais | **Palais d'ossements** |

### 4.3 Services (identifiants internes inchangés)
| Identifiant | Avant | Après |
|---|---|---|
| `eau` | eau | **oubli** (l'eau du fleuve apaise les âmes) |
| `nourriture` | nourriture | **offrandes** |
| `religion` | religion | **souvenir** |
| `divertissement` | divertissement | **veillées** |
| `hygiene` | hygiène | **purification** |
| `education` | éducation | **registres** |

### 4.4 Bâtiments (identifiants internes inchangés)
| Identifiant | Avant | Après |
|---|---|---|
| `route` | Route | **Chemin d'ombre** |
| `parcelle` | Maison | **Habitation** (la case à bâtir ; le niveau s'appelle « Habitation vide ». Avant le 2026-11-21 : « Terrain », que le premier testeur ne reliait pas aux maisons) |
| `ferme` | Ferme | **Jardin d'asphodèles** |
| `grenier` | Grenier | **Entrepôt d'offrandes** |
| `marche` | Marché | **Marché des oboles** |
| `puits` | Puits | **Puits d'oubli** |
| `fontaine` | Fontaine | **Fontaine d'oubli** |
| `bassin` | Bassin public | **Bassin d'oubli** |
| `thermes` | Thermes | **Bains de flamme froide** |
| `bains` | Bains publics | **Grands bains de brume** |
| `temple` | Temple | **Sanctuaire** |
| `grandTemple` | Grand temple | **Grand sanctuaire** |
| `petitAutel` | Petit autel | **Autel du souvenir** |
| `ecole` | École | **Salle des registres** |
| `forum` | Forum | **Tribunal des âmes** |
| `theatre` | Théâtre | **Théâtre d'ombres** |
| `odeon` | Odéon | **Salle des murmures** |
| `arene` | Arène | **Fosse des spectres** |
| `vigiles` | Poste de vigiles | **Poste des gardiens** |

### 4.6 L'audit (validé par Max le 2026-11-12)
**déclaration**, **contrôle**, **amende** ; déclarations **Honnête**, **Arrangée**, **Truquée**.

### 4.5 Imprévus
| Avant | Après |
|---|---|
| Incendie | **Flamme errante** (le feu d'âme qui se propage) |
| Crue | **Malédiction du Passeur** *(avant le 2026-11-11 : Débordement du fleuve)* |
| Mauvaise récolte | **Offrandes gâtées** |
| Épidémie | **Contagion d'oubli** |
| Effondrement | **Éboulement** |

## 5. Ce qui ne change pas
- Les **identifiants internes** (`route`, `ferme`, `marche`, `tente`…), les noms de
  fichiers d'images, les clés de sauvegarde et tous les **chiffres** : on ne touche à rien.
  Seuls les **textes affichés** changent.
- Les règles de `REGLES.md` (sections 2 à 13). Seul le **vocabulaire** de
  `REGLES.md` est mis à jour, jamais une valeur.

## 6. Idées de mécaniques (toujours en réserve)
Voir `IDEES_MECANIQUES.md` : elles s'écrivent très bien dans ce monde (audit du
Roi Sans-Tête, décrets absurdes, jugement des âmes). **Pas avant la fin de P6.**

## La malédiction du Passeur (décision de Max, 2026-11-11)

Le fleuve d'Oubli **ne déborde plus**. À la place, c'est **le Passeur** qui frappe : la silhouette
encapuchonnée dont la barque glisse sur le fleuve, lanterne à la proue. Quand il maudit la ville, les
jardins au bord du fleuve ne donnent plus rien pendant quelques mois.

- Nom affiché : **Malédiction du Passeur** ; un jardin touché est **maudit** (« Maudit par le Passeur »).
- Mise en scène : le Passeur paraît sur le fleuve, un trait de lumière violette tombe sur chaque
  jardin maudit, puis un cercle de runes tourne à son pied, des volutes sombres en montent et une
  flamme froide flotte au-dessus tant que la malédiction dure. Le fleuve se trouble, sans déborder.
- Les chiffres et la règle (REGLES.md 11.2) n'ont pas changé : seuls le nom et l'image ont changé.
  Dans le code, les noms internes restent « crue » et « mois_d_inondation ».
