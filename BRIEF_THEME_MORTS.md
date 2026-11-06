# BRIEF_THEME_MORTS — Session T1 : rethème « royaume des morts »

**Une seule tâche : changer les TEXTES affichés du jeu de Rome vers le royaume des
morts, selon `THEME_MORTS.md`.** Aucune règle, aucun chiffre, aucun identifiant interne,
aucune image ne change. À lancer **avant P6** (production des sprites), en présence de Max.

## 0. Message de lancement (à coller dans Claude Code)
```
Session T1 : rethème « royaume des morts ». Lis BRIEF_THEME_MORTS.md, THEME_MORTS.md,
CLAUDE.md et REGLES.md. Fais UNIQUEMENT cette tâche. Montre-moi ton plan avant de coder.
Termine par la checklist de fin de session.
```

## 1. Périmètre — ce qui est permis
Cette session est une **exception à la règle 10** de `CLAUDE.md` (règle 11) : elle ne touche
qu'à des **textes**.
1. `godot/data/` : seulement les **noms affichés** : `nom` dans `donnees_batiments.gd`,
   `NOM_DU_NIVEAU` dans `donnees_maisons.gd`, `NOM_DU_SERVICE` dans `donnees_services.gd`,
   et les libellés de `donnees_economie.gd`, `donnees_imprevus.gd`, `donnees_scenario.gd`,
   `donnees_tuto.gd` s'il y en a.
2. `godot/game/` : seulement les **chaînes de caractères affichées** au joueur (barres,
   infobulles, fiche d'information, Aide, tutoriel, fin de partie, messages de `scene_jeu.gd`).
3. `godot/sim/` : seulement les **textes des messages** renvoyés au joueur (raisons de
   refus, résumés), jamais une condition, un calcul ou un nom de fonction.
4. `REGLES.md` : seulement le **vocabulaire** (voir §3). Aucune valeur.
5. `godot/tests/` : seulement un **mot attendu** qui change parce que le texte affiché change.
6. `README.md` et `REPRISE.md` : mise à jour du texte de présentation si besoin.

## 2. Hors périmètre — interdit
- Changer un **identifiant interne** (`route`, `ferme`, `marche`, `tente`, `domus`…), un nom
  de fichier d'image, une clé de sauvegarde, une constante ou un nom de variable.
- Toucher à un **chiffre**, à une règle, à `sim/` autrement que les textes de messages.
- Générer ou remplacer des images. Changer le titre du jeu ou l'icône (voir `TODO.md`).
- Inventer des mots hors `THEME_MORTS.md`. S'il manque un terme, **pose la question** à Max.
- Corriger un bug repéré en chemin : une ligne dans `TODO.md`, rien d'autre.

## 3. Étapes
1. **Lire** `THEME_MORTS.md` (le vocabulaire fait foi), `REGLES.md`, `CLAUDE.md`.
2. **Inventaire** (sans rien modifier) : chercher dans `godot/game`, `godot/data`, `godot/sim`,
   `godot/tests` et `REGLES.md` les mots à changer : deniers, blé, habitants, famine,
   révolte/émeute, tribut, Rome, Empire/Empereur, romain, rivière, incendie, crue,
   mauvaise récolte, épidémie, effondrement, et les noms de bâtiments et de niveaux.
   Donner à Max un tableau « fichier → nombre de lignes à changer ».
3. **Plan court** présenté à Max (fichiers touchés, ordre). **Attendre sa validation.**
4. **Appliquer**, dans cet ordre : `data/` (noms) → `game/` (textes) → `sim/` (messages)
   → `REGLES.md` (vocabulaire) → tests (mots attendus).
5. **Soigner la langue** : accords (« une âme », « des âmes »), élisions (« l'oubli »,
   « d'offrandes »), pluriels, majuscules, longueur. Le registre (tu/vous) ne change pas.
6. **Vérifier** :
   - tests : `$G --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit` (384 attendus,
     tous verts) ; `$G --headless --quit` sans nouvelle erreur ;
   - si un test échoue **uniquement** parce qu'un mot affiché a changé, corriger le mot
     attendu ; si un test échoue pour une autre raison, **s'arrêter** et prévenir Max ;
   - `grep` final : plus aucun reste des anciens mots dans les textes affichés
     (hors historique des documents et noms de fichiers d'images) ;
   - captures `outils/capture.gd` en 1280×720 et 1920×1080 : repérer tout nom **trop long**
     (bouton, infobulle, barre) et le signaler à Max avec une proposition plus courte,
     **sans** modifier `THEME_MORTS.md` de ta propre initiative.
7. **Journal** : `JOURNAL_THEME.md` (fichiers changés, mots remplacés, tests modifiés,
   noms trop longs, questions restantes).

## 4. Fin de session (checklist de `CLAUDE.md`)
1. Tests GUT et ouverture du projet : tout passe.
2. Expliquer à Max en 3 à 5 étapes comment vérifier lui-même (lancer une partie : la barre
   du haut, le menu de construction, une infobulle, la fiche d'une case, l'Aide, un imprévu).
3. Proposer un message de commit.
4. Cocher T1 dans `ROADMAP.md`.

## 5. Critères d'arrêt
- Un test échoue pour une raison autre qu'un mot affiché.
- Un identifiant interne devrait changer pour que le texte soit correct : s'arrêter et demander.
- Il manque un terme dans `THEME_MORTS.md` : demander à Max, ne pas improviser.
