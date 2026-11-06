# Journal du thème — T1 « royaume des morts » (nuit du 2026-11-06)

Fait en autonomie pendant la nuit 2 (`SESSION_NUIT_2.md`), sans validation du plan par Max.
Seuls des **textes affichés** ont changé : aucun chiffre, aucun identifiant interne,
aucune clé de sauvegarde, aucun nom de fichier d'image.

## Fichiers changés
| Fichier | Ce qui change |
|---|---|
| `godot/data/donnees_batiments.gd` | 19 noms de bâtiments (`nom`) |
| `godot/data/donnees_maisons.gd` | 6 noms de niveaux |
| `godot/data/donnees_services.gd` | 6 noms de services |
| `godot/data/donnees_carte.gd` | **nouveau** `NOM_DU_TERRAIN` (avant, la case affichait l'identifiant : « Herbe », « Eau ») |
| `godot/game/aide.gd` | toutes les rubriques « Que faire quand… », barres, construire |
| `godot/game/tutoriel.gd` | titres et textes des 10 étapes |
| `godot/game/scene_jeu.gd` | barre du haut, alertes, imprévus, jauge « Disette », nom du terrain survolé |
| `godot/game/fiche_d_information.gd`, `fin_de_partie.gd`, `barre_de_construction.gd`, `ecran_titre.gd` | textes |
| `godot/sim/resultat.gd` | 2 messages de refus (« terre des morts », « oboles ») |
| `godot/tests/test_infobulles.gd`, `test_tuto.gd` | 6 mots attendus (deniers → oboles, blé → offrandes, habitants → âmes) |
| `REGLES.md` | vocabulaire (mots seulement ; un script a vérifié que les 343 nombres sont identiques) + encadré « Vocabulaire » en tête |

## Termes ajoutés (absents de `THEME_MORTS.md`, à relire par Max)
- **Terre des morts** : le terrain constructible (ex-herbe), pris dans `STYLE.md` §6.
- **Rocher** : inchangé.
- **Disette** : nom court de la jauge (ex-« Famine »), d'après « disette d'offrandes ».
- **Troubles** : nom court de l'alerte de refus de l'impôt (ex-« RÉVOLTE »).
- **Habitation** : mot général pour une case habitée (ex-« maison » au sens général),
  pour ne pas confondre avec le niveau « Tombe-maison ».
- **Point d'oubli** (ex-« point d'eau ») ; **chemin** (ex-« route ») dans les phrases.
- Sous-titre de l'écran titre : « Bâtissez votre province des morts. » (la 1re version, plus longue, débordait du cadre : corrigé la nuit 2)

## Noms raccourcis (ancien → nouveau)
- Aucun : tous les noms tiennent dans leurs boutons à 1280×720 et 1920×1080
  (captures `godot/captures_pc/t1_*`).

## Pas changé (hors périmètre)
- Le **titre du jeu** (« Jeu romain », `Affichage.NOM_DU_JEU`) et l'icône : décision de Max (`TODO.md`).
- « Ville », « impôt », « trésor », « mécontentement » : absents de `THEME_MORTS.md`, gardés.
- Les commentaires du code et les noms des tests (pas affichés).
- Message technique de `sauvegarde.gd` (« parcelle sans habitation… ») : erreur de développeur, jamais montrée au joueur.

## Vérifications
- Tests GUT : 384 / 384. `--headless --quit` : mêmes 2 lignes d'avertissement qu'au départ (fuite à la fermeture, déjà là avant).
- Captures 1280×720 et 1920×1080 : barre du haut, menu Culture (8 noms), infobulle, fiche d'un abri de brume : rien ne déborde.
