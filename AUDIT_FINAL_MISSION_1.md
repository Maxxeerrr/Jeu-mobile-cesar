# Audit final de la mission 1 « Amélioration de la première expérience » (22 novembre 2026)

Audit en lecture seule. Seul fichier créé : celui-ci. Aucun fichier du jeu modifié, aucun commit, aucun push, aucune branche changée.

## Verdict

**Mission 1 : validée avec réserve, pas pleinement.** Le code est propre, dans le périmètre, et les tests passent. Mais l'audit visuel a trouvé
**un défaut réel sur l'un des quatre points prioritaires : la bulle d'un bâtiment verrouillé est coupée par le bord de l'écran**, donc l'explication
« comment l'ouvrir » est illisible pour les niveaux élevés. Mon bilan de la mission affirmait que « rien ne sort de son panneau » : **c'était
faux pour cette bulle, que je n'avais pas capturée.** Détail en §5.

## 1. Bilan Git

| Contrôle | Résultat |
|---|---|
| Branche | `audio`, inchangée (`HEAD` = `8998ead`, même commit qu'au début) |
| Commit / push | aucun (`git log` identique, pas de nouveau commit) |
| Stash | 1 entrée, déjà là avant la mission |
| `git diff -- godot/sim godot/data REGLES.md` | **vide** : rien touché |
| Format de sauvegarde | `sim/sauvegarde.gd` non touché |
| Fichiers supprimés | aucun |
| Fichiers modifiés (suivis) | 6 fichiers de mission + 1 préexistant (voir ci-dessous) |
| Fichiers ajoutés | `BILAN_MISSION_EXPERIENCE_1.md` (mission) et ce fichier-ci (audit) |
| Fichiers non suivis | 84 avant la mission, 84 + le bilan = 85 après : **aucun fichier parasite** (les sept `.uid` listés étaient déjà là ; compte identique) |

**Fichiers modifiés par la mission (118 lignes changées au total dans `godot/game`, 155 insertions / 25 suppressions avec le test) :**

| Fichier | Rôle |
|---|---|
| `godot/game/panneau_objectifs.gd` | notes du panneau (palier, score, décret, Colosse, sacrifice), lignes vides masquées |
| `godot/game/barre_de_construction.gd` | `etiquette_du_cadenas` (nouveau), texte des bulles de cadenas |
| `godot/game/scene_jeu.gd` | premier message du règne, annonce « Nouveaux bâtiments » |
| `godot/game/journal.gd` | annonce et jugement du décret |
| `godot/game/aide.gd` | « EN BREF », définition du sceau, chapitre `texte_des_mots` |
| `godot/tests/test_hud.gd` | 2 tests adaptés, 4 ajoutés |

**Modification préexistante, non liée, laissée telle quelle :** `.claude/settings.json` (chemin des hooks, 4 lignes). Elle figurait dans le statut Git du tout début.

Remarque sans conséquence : le fichier de travail `scene_jeu.gd` est en fins de ligne CRLF alors que l'index est en LF (règle `eol=lf`). Il l'était déjà ; Git normalise.

## 2. Contrôle fonctionnel : les formulations sont-elles exactes ?

Chaque texte a été confronté à `REGLES.md` et au code.

| Élément | Formulation | Exacte ? | Vérifié contre |
|---|---|---|---|
| Palier | « Prochain palier : « Hameau des ombres » » / « Fin du règne : an 10 » | Oui | `REGLES.md` 17.1, 17.2 : partie jusqu'à la fin du mois 12 de l'an 10 |
| Score | « = âmes + paliers + étages du Colosse » | Oui | 17.5 (âmes + 1 000 / palier + 2 000 / étage) |
| Décret | « … d'ici le mois 12 » / « Tenu : un étage du Colosse à bâtir · raté : −10 % du trésor » | Oui | 15.1 (jugé au mois 12), 15.3 (sceau, 10 % du trésor) |
| Colosse (an 1) | « un étage à chaque décret du Roi tenu (dès l'an 2) » | Oui, mais l'étage se paie en oboles (500 au moins) : omis dans le panneau, dit dans l'Aide | 15.1, 17.3 |
| Sacrifice | « 0 oboles (3 par âme) » | **Presque** : 3 par âme n'est vrai que pour la déclaration honnête ; en « Arrangée » (75 %) ou « Truquée » (50 %), ou avec le bonus du Colosse (−10 %), le montant affiché ne vaut plus 3 × âmes | `donnees_economie.gd`, `tableau_de_bord.gd` |
| Premier message | « Chaque année, le Roi donne un ordre (un décret) » | **Imprécis** : pas de décret en an 1 (de l'an 2 à l'an 10). Le panneau, lui, dit « dès l'an 2 ». Même formulation dans « EN BREF » et le glossaire | 15.1 |
| Cadenas, puits, bassin… | « s'ouvre dès que vous avez posé une habitation » | Oui | 18 (« 1re habitation posée », même sans chemin) |
| Cadenas, niveaux | « s'ouvre quand une de vos habitations devient « Mausolée » (40 âmes) » | Oui | 18, 4 |
| Cadenas, « Pour cela, il lui faut… » | liste cumulative (chemin, oubli, offrandes, souvenir…) | Oui | `donnees_maisons.gd` (conditions cumulatives) |
| Annonce « Nouveaux bâtiments » | trois noms + « et 14 autres » | Oui, **non testée** (aucun test pour `_annoncer_les_ouvertures`) | `donnees_ouverture.gd` |
| Glossaire : âmes, offrandes, six besoins, niveaux | exact | Oui | data |
| Glossaire : éboulement | « trop vieux ou en dette » | Oui | 11.5 |
| Glossaire : contagion | « quartiers serrés sans purification » | Oui | 11.4 |
| Glossaire : troubles des ombres | « jauge de mécontentement pleine » | Oui | 10.7 (seuil 100 = maximum) |
| Glossaire : flamme errante | « Les gardiens l'éteignent » | Oui, incomplet (l'eau proche aide aussi) | 11.1 |
| Glossaire : Passeur | « un bâtiment près du fleuve s'arrête quelques mois » | Oui | 11.2 (4 mois) |

Aucune explication fausse sur le fond. Deux imprécisions (« chaque année » dès l'an 1, « 3 par âme » selon la déclaration) qui peuvent induire une légère erreur.

## 3. Résultats des tests

| Élément | Valeur |
|---|---|
| Commande (depuis `godot/`) | `C:\Godot\Godot_v4.7.1-stable_win64_console.exe --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit` |
| Scripts | 51 |
| Tests exécutés | **759** |
| Réussis | **759** |
| Échecs | **0** |
| Ignorés / risqués / en attente | **0** (aucune occurrence de « Risky », « Pending » ou « Skipped » dans la sortie ; aucun `pending(` dans `godot/tests`) |
| Assertions | 33 623 |
| Orphelins GUT | 18 (déjà présents avant la mission) |
| Durée | 76,6 s |
| Avant la mission | 755 tests |

**Précision honnête :** le « 759 / 759 » de mon bilan précédent n'était pas issu d'une seule exécution. À l'époque : une passe complète à 758 / 759 (1 échec dû à une faute de frappe dans mon propre test, depuis corrigée), puis `test_hud` seul à 74 / 74. La passe complète unique à **759 / 759 a été faite pendant cet audit**.

**Tests ajoutés (4)**, tous dans `tests/test_hud.gd` :
`test_le_panneau_des_objectifs_ne_montre_pas_de_lignes_vides_au_debut`, `test_le_panneau_des_objectifs_dit_ce_que_rapporte_un_decret`, `test_l_aide_a_un_chapitre_des_mots_du_royaume`, `test_le_message_du_debut_dit_le_but_et_le_decret`.
**Adaptés (2)** : `test_la_barre_grise_les_batiments_sous_cadenas`, `test_un_clic_dans_le_sommaire_ouvre_le_chapitre` (l'index du chapitre « Les habitations » passe de 2 à 3).
**Erreurs corrigées pendant la mission :** un `\u00a0` abîmé par un `sed` dans un test ; des scripts Python qui corrompaient les accents (abandonnés, aucun fichier du jeu abîmé : vérifié par le diff).
**Défaut de la couverture :** aucun test ne vérifie la largeur ni la coupure d'une bulle, donc le défaut du §5 est passé.

Les tests ont tourné avec le dossier utilisateur réel (comme toute exécution GUT du projet) ; les captures ont tourné avec `APPDATA` redirigé vers un dossier temporaire pour ne pas toucher la vraie sauvegarde.

## 4. Captures réelles du jeu (pas des maquettes)

Faites avec le vrai `main.tscn`, partie neuve (dossier utilisateur isolé), à **1920 × 1080** et **1280 × 720**. Non versionnées (dossier temporaire de la session).

| # | Sujet | 1920 × 1080 | 1280 × 720 |
|---|---|---|---|
| 1 | Début d'une nouvelle partie | `%TEMP%\audit_1920\02_1b_debut_de_partie.png` | `%TEMP%\audit_1280b\02_1b_debut_de_partie.png` |
| 2 | HUD en cours de partie (an 2) | `%TEMP%\audit_1920\05_2_hud_et_3_decret_an2.png` | `%TEMP%\audit_1280b\05_2_hud_et_3_decret_an2.png` |
| 3 | Panneau des décrets | même image que 2 (panneau « Objectifs », décret « Gardiens ») | idem |
| 4 | Bâtiments verrouillés (menus Santé et Culture) + bulles | `…\03_4a_cadenas_sante_bulle.png`, `…\04_4b_cadenas_culture_bulle.png` | `%TEMP%\audit_1280b\03_…`, `04_…` |
| 5 | Chapitre « Les mots du royaume » | `…\06_5_mots_du_royaume.png` | `%TEMP%\audit_1280b\06_…` |
| 5 bis | Suite du chapitre (Roi, malheurs) | `%TEMP%\audit_aide\01_5b_mots_suite_roi.png`, `02_5c_…` | — |

(`%TEMP%` = `C:\Users\blooo\AppData\Local\Temp`.) Une première série à 1280 × 720 (`audit_1280`) a rechargé la partie sauvegardée de la série précédente : **écartée**, remplacée par `audit_1280b`.

**Constat visuel, résolution par résolution**

| Élément | 1920 × 1080 | 1280 × 720 |
|---|---|---|
| Panneau des objectifs au début | Lisible, rien de tronqué, tient en hauteur | Idem |
| Panneau avec décret (an 2) | Lisible ; la note du décret s'étale sur 5 lignes mais ne déborde pas ; « −10 % » reste sur une ligne | Idem |
| Cartes de cadenas (« Tombe-maison », « Mausolée », « Caveau », « 1re habitation ») | Entières, alignées | Entières, mais serrées sur la carte étroite (« Tombe-maison » touche le bord) |
| Premier message du journal | Entier, 9 lignes, un peu long | Entier |
| **Bulle d'un bâtiment verrouillé** | **Coupée** : la ligne « Pour cela, il lui faut : … » dépasse largement l'écran. Pour « Grands bains » elle est coupée à gauche ; pour « Salle des registres » coupée à droite (« …souvenir (sanctuaire ou grand sanctu »). | **Coupée à droite** (« …souvenir (sanctuaire ou grand san ») |
| Chapitre « Les mots du royaume » | Lisible, défile correctement (barre de défilement), rien ne se chevauche | Idem, texte plus serré mais lisible |
| Chevauchements | La bulle de bienvenue passe sous la grande bulle de cadenas (normal : superposition, mais la bulle de cadenas masque le texte d'accueil) | Idem |

## 5. Défauts détectés

| # | Gravité | Défaut | Origine |
|---|---|---|---|
| D1 | **Important** | La bulle d'un cadenas est coupée par le bord de l'écran : le texte d'une seule ligne dépasse de 1 000 à plus de 2 000 pixels. L'explication « comment ouvrir » est donc incomplète pour Caveau et Mausolée, exactement ce que la mission devait améliorer. | La classe `Infobulle` (`game/infobulle.gd`) ne replie jamais le texte et prend la largeur de sa plus longue ligne ; la ligne « Pour cela… » énumère jusqu'à six services avec tous leurs bâtiments. Mécanisme préexistant, mais **mon texte l'a allongé** (« Pour cela, »; « (40 âmes) »), et je ne l'ai pas capturé. |
| D2 | Moyen | « Chaque année, le Roi donne un ordre » est faux pour l'an 1 (premier message, EN BREF, glossaire). | Mon texte |
| D3 | Mineur | « (3 par âme) » à côté du montant du sacrifice peut être faux selon la déclaration (75 %, 50 %) ou le bonus du Colosse. | Mon texte |
| D4 | Mineur | Le commentaire de documentation de `texte_des_habitations` (« « Les habitations » : chaque niveau… ») est resté au-dessus de ma nouvelle fonction `texte_des_mots` : commentaire mal placé. | Mon édition (`aide.gd`) |
| D5 | Mineur | Commentaire de test périmé (« Fermé : 1 habitation » alors que l'étiquette est « 1re habitation »). | Mon édition |
| D6 | Mineur | Aucun test pour l'annonce « Nouveaux bâtiments » ; deux tests quasi redondants sur le message de début. | Mon travail |
| D7 | Mineur | Le mot « Fermé » n'apparaît plus sur la carte (retiré faute de place) : le cadenas ne se reconnaît qu'au grisage et à la bulle. | Choix de conception à reconsidérer |
| D8 | Information | Mon bilan de mission annonçait « rien ne sort de son panneau » et ne mentionnait pas les bulles : affirmation excessive. | Mon rapport |

## 6. Évaluation honnête, élément par élément

| Élément | Appréciation |
|---|---|
| Respect des interdits (sim, data, règles, sauvegarde, branche, commit) | **Terminé et vérifié** |
| Objectif général du jeu (premier message, « EN BREF », score) | **Terminé et vérifié** (réserve D2 : « chaque année ») |
| Présentation du prochain palier | **Terminé et vérifié** |
| Explication des décrets (panneau, journal) | **Terminé et vérifié** |
| Compréhension des cadenas : carte et logique des textes | **Terminé mais vérification partielle** |
| Compréhension des cadenas : bulle affichée à l'écran | **À améliorer** (D1 : texte coupé) |
| Vocabulaire du royaume (chapitre d'Aide) | **Terminé et vérifié** (lisible aux deux résolutions, exact) |
| HUD en début de partie (lignes vides retirées, sacrifice expliqué) | **Terminé et vérifié** (réserve D3) |
| Messages du journal | **Terminé mais vérification partielle** (annonce « Nouveaux bâtiments » non testée) |
| Panneau d'aide (EN BREF, sceau défini) | **Terminé et vérifié** |
| Tests | **Terminé et vérifié** (759 / 759 ; couverture visuelle absente) |
| Bilan de mission | **À améliorer** (D8) |

## 7. Recommandations pour la suite

1. **Corriger D1 en premier** : replier la bulle sur une largeur maximale (par exemple la moitié de l'écran) ou couper la liste « il lui faut » en plusieurs lignes ; ajouter un test qui vérifie que la bulle tient dans l'écran à 1280 × 720. C'est un petit changement dans `game/` (aucune règle).
2. Corriger D2 et D3 (deux mots : « chaque année, dès l'an 2 » ; « 3 oboles par âme pour une déclaration honnête »), nettoyer D4 et D5.
3. Faire relire par un vrai nouveau joueur avant tout nouveau gros chantier.
4. Pour la prochaine mission de 4 heures : ne pas la fonder sur un rapport (le mien compris) sans captures de chaque panneau modifié, et ajouter un test de non-débordement des bulles.

## 8. Conclusion

**La mission 1 peut être considérée comme validée pour le fond (textes exacts, périmètre respecté, tests verts) mais pas pour la forme : le défaut D1 empêche de la déclarer complète.** À corriger avant de s'appuyer dessus. Rien n'a été corrigé pendant cet audit.

Je m'arrête ici et j'attends tes instructions pour la prochaine mission.
