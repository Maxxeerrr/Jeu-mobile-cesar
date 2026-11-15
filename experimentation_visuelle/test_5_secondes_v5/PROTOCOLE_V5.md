# Test des 5 secondes, version 5 (C2-v5) — protocole, fiche de saisie, critères

Préparé le 15 novembre 2026. **Aucun test lancé, personne contacté.** Lancement : seulement sur accord de Max.

## 1. Ce qui est vérifié (et ce qui ne l'est pas)

| Point | Constat |
|---|---|
| Image v5 = jeu actuel | Générée à 11:09, après le dernier fichier d'image (11:06) et le dernier code d'affichage modifié (11:05) ; `capture_g3.gd` n'a touché aucun fichier du jeu depuis. 1920 × 1061, le jeu tel qu'à la fin de l'étape 3. |
| Clé | `donnees_cle.txt` v4 et v5 identiques (419 lignes) : mêmes maisons, mêmes états, mêmes positions. Cases : statue D2 E2 ; vie E3 F2 F3 ; délaissé D1 E1 B2 C2 C3 D3. Règle de note identique à la v4. |
| Questions | Q0, Q0b, Q1 (un seul clic), Q1b (non notée), Q2, Q3 : mot pour mot la v4. Durée 5 s. **Nouveau (décision de Max, 15/11) : Q4, tout à la fin** (voir §2 bis). |
| v4 intact | `test_5_secondes_v4/` et `envoi_testeurs/test_visuel_v4*` non touchés. **Aucun fichier `resultats_P*` n'existe nulle part** : rien de la v4 à préserver ni à modifier ; la v3 (P1, P2) est dans `test_5_secondes/`, intacte. |
| Réponses v5 séparées | Clés de stockage `test5s_v5_*` : jamais mêlées à la v4. |

**Trois corrections faites (outils, pas le test), à connaître :**
1. `cle_de_correction.json` v5 annonçait encore `"protocole": "C2-v4"` et « étape 2 » : corrigé en `C2-v5` / « étape 3 ». Seules ces métadonnées (version, protocole, origine de l'image) diffèrent de la v4 ; cases et règles identiques (comparé champ par champ).
2. `notation_test5s.py`, `depouiller_test5s.py` et `rapport_test5s.py` traitaient un export `C2-v5` comme une v3 (mauvaise clé, Q1 à plusieurs marques). Ils reconnaissent maintenant la v5 (3 lignes). **Compilent ; non essayés sur un vrai export v5** : faire un passage `ESSAI_V5` avant la séance et lancer le dépouillement dessus.
3. Aucune image, aucun asset, aucun fichier du jeu modifié.

## 2. Ce que la v5 peut et ne peut pas dire (lien avec les réserves G3)

| Objectif | Réserve G3 | Ce que le test mesure |
|---|---|---|
| Quartiers vivants / froids | aucune | **Q2 et Q3 (notées)** : reprise exacte de la v4. |
| Hiérarchie visuelle | monument d'ardoise moins dominant ; services qui masquent | **Q1 (notée)** : la statue attire-t-elle encore l'œil ? **Q1b (non notée)** : où va l'œil ensuite (un monument ? lequel ?). Aucun monument n'est dans la clé : lecture par l'examinateur. |
| Quatre familles reconnaissables | — | **Seulement indirectement** : Q0 et Q0b sont libres, rien ne demande de nommer des styles. |
| Ardoise / roc confondus au dézoom | réserve n° 1 | **Non mesurable avec ces questions** : l'image est une vue large où l'on juge la vie et l'abandon, pas les styles. Une confusion ardoise/roc ne ferait échouer aucune question. |

**Décision à prendre par Max** (je n'ai rien changé) : le test tel quel valide « vie / abandon / statue » avec une architecture nouvelle, pas « les familles se reconnaissent ». Pour tester les familles il faudrait une question de plus (non notée, après Q3, sans nommer de style, par exemple « Les bâtiments étaient-ils tous construits de la même façon ? Décrivez ») ou un autre test (cadre plus rapproché). L'ajouter en gardant Q0 à Q3 intactes ne change pas le critère ; elle ne doit pas être comptée dans le verdict. **Ne pas l'ajouter sans accord** : le protocole reste celui de la v4.

## 2 bis. Q4 : question exploratoire, non notée (ajoutée sur décision de Max)

Texte posé, **après Q3** : « Décrivez les différences de formes ou de silhouettes que vous avez remarquées entre les bâtiments. » (en mode testeur : « Écrivez les différences… »). Réponse libre. Aucun point, aucun effet sur le critère ni sur la clé ; elle n'est pas lue par la notation. Elle ne nomme aucune famille, ne dit aucun nombre, ne cite aucune matière ni la distinction ardoise/roc. Réserve : le mot « bâtiments » dit qu'il y a des bâtiments (Q2 et Q3 disent déjà « endroits construits », mais le participant ne les a pas appelés ainsi) et « différences » suggère qu'il y en a ; c'est inévitable dans la question demandée et elle vient après toutes les questions notées. Le texte a été mis au vouvoiement comme les autres questions (la consigne était au tutoiement) : à corriger si Max préfère le tutoiement.

## 2 ter. Essai ESSAI_V5 (15/11) : résultat

Export **fictif** fabriqué par `outils/fabriquer_essai_v5.py` (scellement vérifié identique à celui de la page : 5 contrôles et 2 sommes globales), dossier `essai_ESSAI_V5/` : `A/` = le seul passage ESSAI_V5, `B/` = ESSAI_V5 + 4 participants **fictifs** (P7, P8 parfaits ; P9 faux en Q2 ; P10 avec 2 marques en Q1). Ce ne sont pas des résultats.

| Contrôle | Résultat |
|---|---|
| Bonne clé | `depouiller_test5s.py` annonce « Protocole C2-v5 ; cle : test_5_secondes_v5 » (A et B). |
| ESSAI ignoré | « ESSAI_V5 : passage d'essai a vide, IGNORE » ; A seul → « INCOMPLET ». |
| Notation | P7, P8, P10 : 3/3 ; P9 : 2/3 (Q2 faux) ; B → REUSSI (3 sur 4, seuil écrit pour 3). Q4 absente des scores. |
| Q1 un seul clic | **La page** refuse un second clic (lu dans le code, `alert` « Un seul endroit : annulez la marque… » ; non rejoué avec un vrai clic : le navigateur intégré n'affiche pas l'image). **L'outil** acceptait sans broncher un export à 2 marques en Q1 (P10 « E2+E2 ok ») : **corrigé** : `depouiller_test5s.py` signale maintenant « Q1 porte 2 marques alors que la page n'en accepte qu'une », **sans changer la note**. |
| Q4 non notée | Affichée à part, « information, NON notee, hors verdict », dans `depouiller` et dans `rapport.md`. |
| Rapport | `rapport_test5s.py` : verdict identique, images Q1/Q2/Q3 avec et sans clé, Q4 listée par participant. `regrouper_exports_test5s.py` : 5 passages regroupés, protocole C2-v5. |
| Non-régression | `repetition_test5s.py` : TOUT EST OK ; `fuzz_test5s.py` : 30 exports abîmés, aucun plantage. Fichiers de la v4 et de la v3 : non touchés. |

## 3. Protocole (examinateur)

**Matériel** : ordinateur 1920 × 1080, Chrome ou Edge, luminosité ≥ 80 %, pas de filtre de lumière bleue, pièce peu éclairée. Ouvrir `lancer_le_test.html` (ou `ouvrir_test_testeur.html` d'un zip v5 à fabriquer comme `envoi_testeurs/test_visuel_v4/`, non fait), puis F11. L'accueil doit dire : *Image : 1920×1061*, *Plein écran : oui*.

**Avant la séance** : l'essai sur export fictif est fait (§2 ter). Reste, avec un vrai navigateur, un passage `ESSAI_V5` sur l'ordinateur qui servira (non fait : le navigateur intégré ne charge pas l'image). Ne pas ouvrir la clé avant la fin des trois passages.

**Participants** : trois personnes **nouvelles**, qui n'ont jamais vu le jeu ni **aucune image d'un test précédent — toute personne qui en a vu une est exclue** (P1 et P2 ont vu l'image v3 ; l'envoi de la v4 n'est pas tracé dans le dépôt : ne pas supposer qu'il n'a pas eu lieu, demander), qui ne connaissent pas l'objet du test et ne se parlent pas entre les passages. **Codes : P7, P8, P9** (P1–P3 et P4–P6 sont réservés, ne jamais les réutiliser). Réponses anonymes : le code seulement, rien d'autre.

**Déroulé (≈ 4 min), identique à la v4** :
1. Phrase lue telle quelle : « Je vais vous montrer une image pendant 5 secondes. Regardez-la, puis je vous poserai quelques questions. Il n'y a pas de bonne ou de mauvaise réponse. »
2. « Prêt ? » Saisir le code, **Lancer**. Image 5 s, puis elle disparaît seule. **Ne rien dire.**
3. Poser mot pour mot, noter mot pour mot : Q0 « En une phrase : qu'est-ce que c'était, d'après vous ? » ; Q0b « Dites tout ce dont vous vous souvenez : ce que vous avez remarqué, dans l'ordre où cela vous est revenu. »
4. Q1 (un seul endroit), Q1b (facultatif, 3 au plus), Q2 (le plus de vie), Q3 (les plus délaissés) : le participant montre, l'examinateur clique l'endroit exact sur l'image floutée sans grille, puis **Valider**. **Puis Q4** (libre, non notée), lue mot pour mot, réponse recopiée mot pour mot.
5. Relever la durée d'image mesurée (tolérance 4,85–5,15 s). Noter à la main les remarques spontanées **avant toute explication**. **Exporter**, puis **Participant suivant**.

**Règles** : aucun indice (ni « jeu », ni « ville », ni « quartier », ni « style », ni « bâtiment » dans les consignes) ; l'examinateur ne confirme ni n'infirme, ne reformule pas ; à « c'est quoi ? » : « Je vous le dirai à la fin. » Explications seulement après les trois passages. Un passage interrompu est « incomplet », exclu, et remplacé par une **autre** personne avec un **nouveau** code (P10…). Ne pas retoucher l'image, la clé ni la règle de note pendant ou après les passages.

**Dépouillement** : `python -I outils/depouiller_test5s.py <dossier d'exports>` puis `outils/rapport_test5s.py`.

## 4. Critère de réussite (inchangé)

**Au moins 2 participants sur 3 obtiennent 3/3** (Q1, Q2, Q3 « juste », « défendable » non compté) ; moins de 3 passages complets : « incomplet ». Une question est juste si au moins la moitié des marques sont justes. Hasard : Q1 4 %, Q2 8 %, Q3 20 %, les trois 0,06 %. Q0, Q0b, Q1b ne comptent pas dans le verdict.

## 5. Fiche de saisie (une par participant, papier ou copie de ce tableau)

Aucune donnée personnelle : ni nom, ni âge, ni métier.

| | P__ |
|---|---|
| Date / heure ; examinateur (initiales) | |
| Écran, navigateur, luminosité ; plein écran ☐ ; « 1920×1061 » lu ☐ | |
| N'a jamais vu le jeu ni aucune image des tests précédents (confirmé avant) ☐ oui ☐ non → passage annulé | |
| Prévenu de ne pas en parler aux suivants ☐ | |
| Passage terminé ☐ oui ☐ interrompu → remplacer, nouveau code | |
| Durée d'image mesurée ____ ms ; ☐ dans la tolérance ☐ hors | |
| **Q0** (mot pour mot) | |
| **Q0b** (mot pour mot, dans l'ordre) | |
| Q1 : un clic (case lue à l'écran) | |
| Q1b : ____ / ____ / ____ ou « Aucun autre endroit » | |
| Q2 : marques / cases | |
| Q3 : marques / cases | |
| **Q4** (non notée, mot pour mot) : différences de formes ou de silhouettes | |
| Remarques spontanées après le test, avant explication | |
| Fichier exporté | |
| Score (après dépouillement seulement) : Q1 ☐ Q2 ☐ Q3 ☐ → 3/3 ☐ | |

**Lecture libre à faire après dépouillement (information, hors verdict)** : dans Q0, Q0b et surtout Q4, relever mot pour mot toute mention de matière ou de forme (dôme, flèche, pierre, os, roc, gothique, clocher, églises…), de variété (« différents », « mélange ») ou de monument autre que la statue ; noter la famille évoquée si on peut la déduire de la formulation, sans jamais la suggérer.

## 6. Prochaine étape

Zip prêt : `../envoi_testeurs/test_visuel_v5.zip` (SHA-256 `a367e20e08b2186724a05be3798f1765bbec27507e427cb6ac47acac34f0fc18`) ; messages : `../envoi_testeurs/MESSAGE_ENVOI_V5.md`. **Rien n'est envoyé.** Attendre le feu vert de Max ; il choisit les trois personnes (P7, P8, P9) et vérifie pour chacune qu'elle n'a vu aucune image d'un test précédent.
