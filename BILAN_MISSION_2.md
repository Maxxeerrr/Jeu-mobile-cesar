# Bilan de la mission 2 (22 novembre 2026)

Branche `audio`, **rien n'est commité ni poussé**, aucune branche changée, aucun fichier supprimé. Aucune image ni
aucun son générés, aucun service payant.

**En bref.** La phase 1 a corrigé les défauts de l'audit de la mission 1 ; elle a aussi révélé et corrigé un vrai bug de
règle (le bonus du Colosse sur le sacrifice ne servait à rien). Le chantier choisi est **« les temps forts du règne »**.
Le début du règne, chaque décret, son jugement, le sacrifice, les paliers et les étages du Colosse ont maintenant une
vraie mise en scène, au lieu d'une ligne de journal qui s'efface en 9 secondes. Sur l'écran :
- une carte d'annonce, sur laquelle tombe le sceau du Roi, au moment où sonne le jugement ;
- la frise des sceaux, qui garde le verdict de chaque année ;
- la statue qui monte, étage par étage ;
- une onde de lumière qui traverse la ville quand elle atteint un palier.

Approfondi ensuite :
- la date « An 3/10 », le score de chaque année, et un décret raté qui dit de combien ;
- les deux défaites annoncées avant qu'il soit trop tard (dette, ville qui se vide) ;
- l'étage bâti d'un clic depuis la carte du jugement ;
- la courbe du règne sur l'écran de fin.

Côté vérifications : la dernière passe complète est à la section 8 (759 tests au départ de la mission). Une vraie
partie a tourné sans erreur à vitesse ×2. Cinq règnes entiers ont été joués dans la vraie scène du jeu : le premier a
révélé un ancien plantage du journal, maintenant corrigé. Rien n'a été testé par un humain.

> ⚠️ **À lire : des fichiers du joueur ont été touchés par mes vérifications, puis restaurés** (section 9).

---

## 0. Le temps de travail

La mission a démarré à **13 h 29** (horloge de la machine). Les heures de fin et la durée effective sont données à la
section 11.

---

## 1. Les corrections de la phase 1

| # (audit) | Défaut | Correction | Vérification |
|---|---|---|---|
| **D1** (important) | La bulle d'un bâtiment fermé sortait de l'écran (coupée à droite ou à gauche). | `game/infobulle.gd` : la bulle a une largeur maximale (280 points, environ 630 pixels) et passe à la ligne entre deux mots. Elle reste toujours entière à l'écran, même si elle est plus large que lui. | 4 tests (`test_infobulles.gd`) : chaque bâtiment fermé, carte tout à gauche puis tout à droite, sur deux tailles d'écran. Les tests échouent sans la correction. Captures 11. |
| **D2** | « Chaque année, le Roi… » était faux pour l'an 1 (premier message, « EN BREF », glossaire). | Partout : « **Dès l'an 2**, le Roi donne chaque année… » (le message du début, l'Aide, le glossaire et le tutoriel). | Un test parcourt ces textes : aucune phrase ne promet un décret « chaque année » sans dire « l'an 2 ». |
| **D3** | « (3 par âme) » à côté du sacrifice était faux avec une déclaration arrangée ou truquée, ou avec le bonus du Colosse. | Le panneau dit le montant, puis comment il se calcule : « 3 oboles par âme », « 3 oboles par âme déclarée (75 % des âmes) », « · −10 % (Colosse) ». L'Aide le dit aussi. | Test `test_le_detail_du_sacrifice_suit_la_declaration_et_le_colosse`. |
| **Bug trouvé en route** | **Le bonus du 3e étage du Colosse (« sacrifice 10 % moins cher ») ne s'appliquait jamais au sacrifice réellement payé** : seulement au sacrifice complet d'un contrôle. | `sim/regles_depenses.gd` : le bonus s'applique au sacrifice payé, quelle que soit la déclaration. Une précision est ajoutée dans `REGLES.md` (17.4). | Test qui échoue sans la correction. Joueur automatique prudent, 3 parties avant et après : mêmes victoires, mêmes décrets, même score ; le trésor de l'an 10 est 4 % plus haut (947 181 → 988 531 oboles). |
| **D4** | Le commentaire de `texte_des_habitations` était mal placé dans `aide.gd`. | Remis au-dessus de sa fonction. | Relecture. |
| **D5** | Un commentaire de test périmé (« Fermé : 1 habitation »). | Réécrit. | Relecture. |
| **D6** | Aucun test sur l'annonce « Nouveaux bâtiments », et deux tests en double sur le message de début. | L'annonce devient une fonction testable (`SceneJeu.texte_des_ouvertures`) ; un test couvre trois cas ; le doublon est supprimé. | Test `test_l_annonce_des_nouveaux_batiments_reste_courte`. |
| **D7** | Le mot « Fermé » avait disparu des cartes : seul le grisage montrait le cadenas. | Un **petit cadenas dessiné** sur la miniature (code seul, aucune image, `game/cadenas_dessine.gd`). La carte garde « Tombe-maison », etc. L'Aide parle des « bâtiments grisés, marqués d'un petit cadenas ». | Test : visible quand c'est fermé, caché à l'ouverture. Captures 11. |
| **D8** | Le bilan de la mission 1 affirmait trop (« rien ne sort de son panneau »). | Ce bilan-ci vérifie chaque affirmation par une capture ou un test. | — |

Autres incohérences corrigées en passant, toutes dans le même périmètre (décrets et sacrifice) :
- le panneau et le journal annonçaient toujours « −10 % du trésor » pour un décret raté, même avec la Couronne du
  Colosse (qui le ramène à 5 %) ;
- un décret qui interdit (« Silence ») s'affichait « 1 / 0 » : il dit maintenant « rompu », ou « 1 posé depuis le
  mois 1, il n'en faut aucun » ; sa condition se lit en français courant : « Ne poser ni « Bassin d'oubli » ni
  « Fontaine d'oubli » ».

---

## 2. Les trois chantiers envisagés

| | **A. Les temps forts du règne** | **B. Les quartiers illuminés** | **C. Des décrets qui coûtent** |
|---|---|---|---|
| **Problème actuel** | Les moments clés (but du règne, décret, jugement, sceau, sacrifice et déclaration, palier, étage du Colosse) ne sont qu'**une ligne de journal qui s'efface en 9 s**. Le premier testeur n'a compris **ni le but ni les décrets**. Le pilier « le Roi » du dossier de game design n'a aucune mise en scène. | Le milieu de partie est plat (an 3 à 6) : on recopie le même quartier ; la lumière de la ville est **jolie mais sans effet de jeu** (`GAME_DESIGN_NUIT_4.md`, idée B). | « Ville vivante » est tenu sans effort (8 sur 8 chez le joueur automatique, `TODO.md` 16) : un décret qui ne coûte rien. |
| **Amélioration envisagée** | Des cartes d'annonce en haut de l'écran, qui ne bloquent rien : un sceau qui tombe, une frise des verdicts, un vol jusqu'au Colosse, la statue qui monte, une onde de lumière au palier. Le suivi du décret en cours d'année, et la déclaration expliquée. | Un bloc d'habitations toutes « allumées » devient un quartier illuminé : bonus d'impôt et points de score. | Remplacer « Ville vivante » par un caprice qui demande un vrai sacrifice (« Dîme d'ombre », etc.). |
| **Fichiers** | `game/` surtout (nouvelle carte, annonces, frise, Colosse, caméra, scène) ; `sim/` à peine (garder les verdicts, avec une sauvegarde compatible). | `sim/` (l'état « allumé » vit aujourd'hui dans `game/`), `data/`, `REGLES.md`, sauvegarde, équilibrage. | `sim/regles_decrets.gd`, `data/donnees_decrets.gd`, `REGLES.md`, l'équilibrage. |
| **Pour le joueur** | Il comprend ce que veut le Roi et ce qu'il risque, il sent l'année passer, il voit sa statue monter. | Un but d'espace : finir un quartier plutôt que s'étaler. | Un choix plus dur chaque année. |
| **Risque technique** | Faible : affichage. Le seul risque est d'encombrer l'écran (à mesurer en 1280 × 720). | Moyen à élevé : règle nouvelle et équilibrage (20 parties de simulation), et **Max n'a pas répondu** à la question B du dossier. | Moyen : il faut des **mots nouveaux** (règle 8 : n'inventer aucun terme) et une décision de Max. |
| **Temps estimé** | 2 h à 2 h 30 | 3 h ou plus | 1 h 30, plus la décision de Max |

## 3. Le chantier choisi, et pourquoi

**A, les temps forts du règne.** C'est le meilleur rapport entre :
- **l'effet sur le joueur** : il répond directement aux deux reproches majeurs du testeur (« but pas compris », « décrets
  pas compris ») et donne enfin une mise en scène au pilier « le Roi » ;
- **la faisabilité** : il ne change aucune règle de jeu, donc aucun risque pour l'équilibrage mesuré ; il n'invente aucun
  mot (Roi Sans-Tête, décret, sceau, Colosse, palier, sacrifice viennent de `THEME_MORTS.md`) ; il n'utilise aucune image
  ni aucun son nouveau (le dessin est fait par le code, les sons existent déjà) ;
- **la qualité atteignable** en une session, testée et vérifiée en jeu.

B est le plus prometteur pour la profondeur, mais il change l'équilibre et attend la réponse de Max. C demande des mots
nouveaux. Ces deux pistes sont recommandées pour la suite (section 10).

---

## 4. Les améliorations réalisées

### 4.1 La carte d'annonce (`game/proclamation.gd`, textes dans `game/annonces_du_regne.gd`)
- **Une carte à la fois**, en haut au centre : sous la barre du haut et les alertes, à gauche du panneau ouvert
  (objectifs, journal ou bulle du tutoriel). Les cartes suivantes attendent leur tour (4 au plus), et la carte le dit
  (« · 1 autre annonce ensuite »).
- Elle **n'arrête jamais le jeu et n'oblige à rien**. Elle s'efface seule après un temps de lecture (de 7 à 16 s, selon
  la longueur du texte), qui ne s'écoule **que si le temps du jeu passe et que la souris n'est pas dessus**. Un clic ou
  Échap la ferme. Une fine jauge en bas montre le temps qui reste.
- Elle apparaît en fondu, avec un léger glissement. Sa couleur dépend de la nouvelle : or pour un sceau, rouge pour un
  décret raté, ambre pour un décret, vert quand le décret est rempli.
- **Le sceau du Roi** : pour un jugement, un sceau de cire tombe sur le médaillon (il grossit, s'écrase, une onde part).
  Il est en or s'il est apposé, rouge et fendu s'il est brisé, avec un tremblement. **Il tombe au moment où sonne le
  bruitage du jugement** (`Sons.retard_du_bruitage`).
- La miniature du bâtiment visé par le décret sert d'emblème. Pour un décret qui **interdit** (« Silence »), elle est
  barrée de rouge, sinon on lirait « bâtissez-en ».

### 4.2 Les cartes, une par temps fort

| Moment | Ce que dit la carte |
|---|---|
| **Début d'une vraie partie** (temps arrêté) | « AN 1 SUR 10 · LE ROI VOUS CONFIE SA VILLE » : 10 ans, le plus gros score (âmes, paliers, étages) ; dès l'an 2, un décret et un sacrifice chaque année ; ▶ ou Espace pour commencer. |
| **Nouveau décret** (mois 1) | « AN 3 SUR 10 · DÉCRET DU ROI » (« PREMIER DÉCRET » en l'an 2) ; la condition, d'ici le mois 12 ; ce que rapporte un décret tenu, ce que coûte un décret raté (5 % avec la Couronne) ; le bilan de l'année finie s'il n'y a pas eu de jugement. |
| **Jugement** (fin du mois 12) | « FIN DE L'AN 2 · JUGEMENT DU ROI » ; tenu : le sceau, l'étage du Colosse à bâtir (prix), un bouton **« Bâtir : 500 oboles »** si l'étage se paie sans risque, sinon **« Voir le Colosse »** ; raté : la pénalité en oboles, +5 de mécontentement, et **de combien** le décret a été manqué. Puis le bilan de l'année (âmes et écart, sacrifice, trésor), **le verdict du contrôle** si la déclaration n'était pas honnête, et **la frise des sceaux** avec l'année jugée qui luit. |
| **Décret rempli, ou plus rempli** (en cours d'année) | « Décret « Veillées » rempli : gardez-le ainsi jusqu'à la fin du mois 12 », ou « Décret « Silence » : plus rempli », avec ce qui manque et le temps qui reste. Une seule fois par sorte et par décret : une condition qui hésite ne répète pas tous les mois. |
| **Premier sacrifice** (an 2, mois 9, une seule fois par partie) | Le montant et quand il tombe, la déclaration expliquée (« Arrangée » : 75 % des âmes, 25 % de contrôle ; « Truquée » : 50 %, 50 %), l'amende si l'on est contrôlé, et où changer sa déclaration. |
| **Entrée en dette** (premier mois) | « Le Roi vous laisse 5 mois » ; le trésor, l'entretien du mois ; impôt plus haut, mise au repos (50 % de l'entretien), démolition. |
| **La ville se vide** (premier mois) | « Le Roi vous laisse 5 mois » ; moins de 10 âmes 6 mois d'affilée et la ville est perdue ; le conseil de l'écran de fin (jardins, entrepôt, purification). |
| **Palier atteint** | « Votre ville devient « Hameau des ombres » » ; +1 000 au score ; le palier suivant. |
| **Étage du Colosse bâti** | « ÉTAGE 1 SUR 6 » ; le bonus pour toute la partie ; +2 000 au score ; « Voir le Colosse ». |
| **Tutoriel, étape « Le Roi Sans-Tête »** | Deux cartes d'**exemple** : le décret (« EXEMPLE · CE QUI VOUS ATTEND DÈS L'AN 2 »), puis son jugement avec le sceau qui tombe. Elles s'en vont à l'étape suivante. Aucune autre carte dans la partie d'apprentissage. |

Le journal garde toutes ces nouvelles. Quand une carte les dit, il ne montre pas de bulle en double.

### 4.3 La frise des sceaux du règne (`game/frise_des_sceaux.gd`)
- Une pastille par année de décret (an 2 à an 10) : **or** si le décret est tenu, **rouge fendu** s'il est raté,
  **anneau turquoise** pour le décret en cours, anneau pâle pour une année à venir.
- On la voit à trois endroits : **dans le panneau des objectifs** (sous le Colosse, dès l'an 2), **sur la carte du
  jugement** (« Sceaux du règne : 3 sur 5 ») et **sur l'écran de fin** (« Décrets du Roi : 6 tenus sur 9 »).
- Au survol, une bulle dit l'année, le décret et le verdict (« An 3 : décret « Gardiens » raté. »), dans le panneau,
  sur la carte du jugement et sur l'écran de fin.
- Pour cela, la simulation garde maintenant le verdict de chaque année (`ville.jugements`, sauvegardé).
  **Une ancienne sauvegarde se lit toujours** : sans historique, ses années passées s'affichent en cercles sombres.

### 4.4 Le Colosse et la caméra
- **« Voir le Colosse »** : la vue glisse en 0,8 s jusqu'à la statue, au zoom qui la montre entière. La molette, un
  glissé ou le clavier arrête le vol.
- **La statue monte** quand un étage est bâti : le nouvel étage sort de bas en haut, dans la poussière, avec des
  étincelles d'or et un trait de lumière sur le front du chantier (2,4 s). La montée se **rejoue à l'arrivée** du vol
  « Voir le Colosse ». Une partie relue ne fait pas monter la statue.

### 4.5 Le palier atteint, sur la carte (`game/onde_du_palier.gd`)
- **Une onde de lumière d'or** part du cœur de la ville et la traverse ; chaque habitation habitée s'allume un instant
  à son passage (160 au plus). Le nom du nouveau palier monte au-dessus de la ville. L'onde passe aussi quand les cartes
  sont coupées.

### 4.6 Le choix du joueur
- **Options → « Annonces » : « Cartes du Roi » ou « Journal seul »**. Ce réglage est rangé avec les autres
  (`user://reglages.cfg`), jamais dans la sauvegarde, et « Rétablir » le remet. Avec « Journal seul », le jeu se
  comporte comme avant : le journal montre ses bulles.

### 4.7 L'Aide
- « L'écran » parle des cartes d'annonce, de la frise et de la façon de les couper. « Le sacrifice et la dette » parle
  du bonus du Colosse. Le tutoriel dit qu'une carte annonce le décret.

### 4.8 Les approfondissements (seconde séance, après la reprise)
- **La progression sur dix ans** :
  - la date de la barre du haut dit « **An 3/10**, mois 1 », et sa bulle dit le temps qui reste (« encore 7 ans et
    2 mois ») ;
  - le bilan de l'année, sur la carte du jugement, donne le **score et ce que l'année lui a rapporté** (« Score : 7 031
    (+2 400 cette année) »).
- **Le Colosse** :
  - « Voir le Colosse » **centre** maintenant la statue : la caméra peut aller jusqu'à son îlot, et pas plus loin
    (`CommandesDeCamera.point_a_atteindre`) ;
  - avant le premier étage, le bouton dit « Voir l'îlot du Colosse » ;
  - le bouton « **Bâtir : 12 000 oboles** » n'est plus coupé, et il **pulse** tant qu'un sceau attend un étage que le
    trésor peut payer, pour qu'un débutant ne laisse pas dormir son sceau.
- **« Gardiens »** dit pourquoi sa cible monte : « Avoir 7 « Poste des gardiens » (1 pour 4 habitations occupées) ».
  À l'annonce, la carte dit aussi où en est la ville (« Vous en avez 1. », « Aujourd'hui : 45 %. »).
- **Les deux défaites sont annoncées** :
  - **l'entrée en dette** : une carte au premier mois, avec le temps qui reste, l'entretien et les trois façons de
    remonter (impôt, mise au repos, démolition) ;
  - **la ville qui se vide** : jusque-là, **rien** ne prévenait de cette défaite avant l'écran de fin. Elle a maintenant
    une alerte en haut (tant que le danger dure) et une carte au premier mois.
  - les deux entrent aussi au **journal** (l'historique) ; avec « Journal seul », ils y font une bulle. Le bilan de
    l'année du journal donne lui aussi le score et ce que l'année a rapporté (ou retiré).
- La frise de la carte du jugement a ses bulles au survol, comme celle du panneau.
- Les grands nombres des cartes s'écrivent à la française (« 617 388 oboles »).
- **Le tutoriel** : à l'étape « Le Roi Sans-Tête », un exemple de décret puis un exemple de jugement (le sceau qui
  tombe) ; les deux s'en vont avec l'étape.
- **Bâtir depuis la carte du jugement** : si l'étage gagné se paie et qu'il reste de quoi payer le prochain sacrifice,
  la carte propose « Bâtir : 500 oboles » ; la carte de l'étage suit, avec « Voir le Colosse ». Sinon, seul le panneau
  (qui prévient du risque) le propose.
- Le vol vers le Colosse s'arrête aussi quand le joueur reprend la caméra au clavier (flèches, ZQSD).
- **Un décret raté dit de combien** : « Au jugement : 3 / 7. » (« 45 % sur 70 % » pour « Ville vivante » et « Grande
  ville »). C'est ce qui aide à faire mieux l'année suivante. Pour cela, la simulation rend l'avancée finale avec le
  jugement.
- **La courbe du règne**, sur l'écran de fin : les âmes à la fin de chaque année, en une ligne d'or (le sommet en plus
  gros), avec « Âmes, an 1 → an 10 : 12 → 5 994 » (les vraies années, même pour une partie reprise d'une ancienne
  sauvegarde). La simulation note les âmes à chaque fin d'année (`ville.ames_par_an`, clé de sauvegarde facultative,
  comme les verdicts).
- **Le panneau des objectifs fermé** : la carte du décret propose « Ouvrir les objectifs » ; et quand un étage attend
  (sceau gagné, trésor suffisant), c'est le bouton des objectifs de la barre du haut qui pulse.
- **Deux défauts de la carte trouvés en relisant le code** : deux cartes pouvaient se superposer si tout était effacé
  pendant qu'une carte s'effaçait ; l'onde du palier se remettait à travailler à chaque image au démarrage. Corrigés,
  avec un test chacun.
- **L'écran de fin** fait luire la pastille du dernier décret, jugé le mois même où le règne finit (sans carte).
- **Un ancien plantage du journal corrigé**, révélé par un règne complet joué dans la vraie scène. Quand le Passeur
  maudissait un bâtiment qui disparaissait le même mois (brûlé, effondré), le journal plantait et perdait les messages
  du mois. Il dit maintenant « un bâtiment » ; un test le couvre.
- **Un trou de sécurité corrigé** : sauvegarde coupée (outils, tests), l'écran de fin écrivait quand même le meilleur
  score et le bilan des parties. C'est fini, et un test le vérifie (voir la section 9).

---

## 5. Les fichiers

**Nouveaux** (tous dans le périmètre `game/`, `tests/`, `outils/`) :

| Fichier | Rôle |
|---|---|
| `godot/game/annonces_du_regne.gd` | Les textes de chaque carte (lus dans data/ et la ville), et le suivi du décret. |
| `godot/game/proclamation.gd` | La carte d'annonce : file d'attente, placement, animations, sceau, jauge, bouton. |
| `godot/game/frise_des_sceaux.gd` | La frise des sceaux du règne, et ses bulles. |
| `godot/game/onde_du_palier.gd` | L'onde de lumière d'un palier. |
| `godot/game/cadenas_dessine.gd` | Le petit cadenas des bâtiments fermés (phase 1). |
| `godot/game/courbe_du_regne.gd` | La courbe des âmes, année par année, sur l'écran de fin. |
| `godot/tests/test_annonces_du_regne.gd` | 56 tests : les textes, la carte, la frise, l'onde, le suivi du décret, la dette, l'écran de fin. |
| `godot/tests/test_temps_forts_en_jeu.gd` | 20 tests qui chargent **le vrai jeu** (`main.tscn`), sauvegarde coupée, et vérifient qu'aucun vrai fichier n'est touché. |
| `godot/outils/capture_temps_forts.gd` | Outil de captures de contrôle (ne sauvegarde rien). |
| `captures/mission_2/` | 30 captures (JPG, 8 Mo). |

**Modifiés pendant la mission 2** :
- `game/` : `scene_jeu.gd`, `infobulle.gd`, `barre_de_construction.gd`, `panneau_objectifs.gd`, `tableau_de_bord.gd`,
  `journal.gd`, `aide.gd`, `tutoriel.gd`, `colosse_sur_la_carte.gd`, `commandes_de_camera.gd`, `dessin_de_la_carte.gd`,
  `fin_de_partie.gd`, `menus.gd`, `reglages.gd`, `sons.gd`, `barre_du_haut.gd`.
- `sim/` : `regles_depenses.gd` (le bug du bonus), `regles_decrets.gd` (verdicts gardés, avancée finale rendue),
  `regles_temps.gd` (les âmes de fin d'année), `ville.gd` et `sauvegarde.gd` (deux clés facultatives : `jugements`,
  `ames_par_an`). Aucune règle de jeu ne change hors du bug du bonus.
- `tests/` : `test_hud.gd`, `test_infobulles.gd`, `test_colosse.gd`, `test_decrets.gd`, `test_sauvegarde.gd`,
  `test_commandes_de_camera.gd`.
- La documentation : `REGLES.md` (une précision en 17.4), `TODO.md` (section « Mission 2 »), `ROADMAP.md` (sessions
  cochées) et ce bilan.

Six de ces fichiers portaient déjà, sans commit, les changements de la mission 1 : `aide.gd`,
`barre_de_construction.gd`, `journal.gd`, `panneau_objectifs.gd`, `scene_jeu.gd` et `test_hud.gd`. Les deux missions sont
donc mêlées dans ces fichiers. **`.claude/settings.json`** (déjà modifié avant les deux missions) n'a pas été touché.
**`data/`** n'a pas été touché : aucune valeur de jeu n'a changé. La sauvegarde garde sa version 2 ; les deux nouvelles
clés (`jugements`, `ames_par_an`) sont facultatives à la lecture.

---

## 6. Ce que le joueur perçoit

1. **Au lancement d'une partie**, une carte dit en trois lignes le but du règne et que le temps attend.
2. **Chaque mois 1**, le Roi « ordonne » sur une carte : quoi faire, d'ici quand, ce qu'on gagne et ce qu'on risque.
3. **En cours d'année**, il est prévenu quand le décret devient rempli, ou quand il ne l'est plus (un bassin posé
   pendant « Silence »).
4. **À la fin de l'année**, le sceau tombe avec le son du jugement, en or ou brisé. Le bilan de l'année, le verdict du
   contrôle et la frise des années passées suivent, avec un bouton pour aller voir la statue.
5. **Bâtir un étage** : une carte, puis la statue qui sort de la poussière sous ses yeux.
6. **Atteindre un palier** : une onde d'or traverse sa ville et allume chaque maison.
7. **À la fin du règne**, la frise résume ses neuf décrets.
8. Les bulles des cadenas tiennent à l'écran, un cadenas se voit sur les bâtiments fermés, et les textes du sacrifice
   et des décrets sont justes.
9. S'il n'aime pas les cartes : Options → Journal seul.
10. La date dit « An 3/10 » ; chaque fin d'année dit le score et ce qu'elle a rapporté ; un décret raté dit de combien.
11. Avant de perdre, il est prévenu : la dette et la ville qui se vide ont chacune leur carte et leur alerte.
12. Il bâtit l'étage gagné directement depuis la carte du jugement ; s'il a fermé le panneau des objectifs, un bouton
    pulse pour le lui rappeler.
13. À la fin, une courbe montre comment sa ville a grandi, année après année.

## 7. Les captures avant / après (`captures/mission_2/`)

Les captures « avant » (préfixe `avant_`) viennent du même jeu, cartes coupées : c'est le comportement d'avant (bulles
du journal), mais les textes portent déjà les corrections de la phase 1, et la frise du panneau est déjà là. Les
captures « avant » de la phase 1 viennent de l'audit de la mission 1.

| Fichier | Ce qu'on y voit |
|---|---|
| `01_avant_` / `01_apres_debut_du_regne.jpg` | Le but du règne : une bulle de journal, puis une carte. |
| `02_avant_` / `02_apres_premier_decret.jpg` (+ `10_apres_premier_decret_1280.jpg`) | Le premier décret. |
| `03_avant_decret_tenu.jpg`, `03_apres_sceau_qui_tombe.jpg`, `03_apres_decret_tenu.jpg` | Le jugement : trois bulles, puis une carte avec le sceau d'or, la frise et « Voir le Colosse ». |
| `04_apres_decret_rate.jpg` (+ `_1280`) | Le sceau brisé, la pénalité. |
| `05_apres_etage_du_colosse.jpg`, `06_apres_colosse_qui_monte.jpg` | L'étage bâti ; la statue qui monte (étincelles sur le front du chantier). |
| `07_apres_decret_plus_rempli.jpg` | « Silence » rompu : miniature barrée, frise dans le panneau. |
| `08_apres_palier_et_onde.jpg`, `08_apres_onde_du_palier.jpg` | La carte du palier et l'onde d'or sur une vraie ville. |
| `09_avant_` / `09_apres_fin_du_regne.jpg` | L'écran de fin, puis le même avec « Décrets du Roi : 6 tenus sur 9 », la frise et la courbe du règne. |
| `11_phase1_avant_bulle_cadenas_coupee*.jpg` / `11_phase1_bulle_cadenas_*.jpg` | La bulle coupée (audit), puis la bulle qui passe à la ligne, aux deux bords et en 1280 × 720. |
| `12_apres_frise_bulle_au_survol.jpg` | La bulle d'une pastille de la frise. |
| `13_apres_premier_sacrifice.jpg` (+ `_1280`) | Le premier sacrifice et la déclaration expliquée. |
| `14_apres_tuto_exemple_de_decret_1280.jpg` | L'exemple de décret à côté de la bulle du tutoriel. |
| `15_apres_entree_en_dette_1280.jpg` | La carte de la dette (et l'alerte au-dessus). |
| `16_apres_decret_panneau_ferme.jpg` | Panneau fermé : « Ouvrir les objectifs » sur la carte, le drapeau des objectifs qui pulse. |
| `17_apres_defaite_regne_complet.jpg` | La défaite d'un vrai règne joué dans la scène : frise, courbe du règne, conseil. |
| `06_apres_colosse_qui_monte_1280.jpg` | La statue centrée sur son îlot, en train de monter. |

Note sur les tailles d'écran : en 1280 × 720, le jeu garde exactement la même disposition qu'en 1920 × 1080 (853 × 480
points d'interface), l'image est seulement réduite. Les deux résolutions ont été capturées. Les tests de placement
vérifient en plus une fenêtre bien plus petite (569 × 320 points), par sécurité.

---

## 8. Les résultats des tests

| Vérification | Résultat |
|---|---|
| **Suite GUT complète** (une seule exécution, `$G --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`) | **854 tests, 854 réussis** (759 au départ de la mission : +95). |
| Ouverture du projet (`$G --headless --quit`) | Aucune erreur de script. |
| Tests qui chargent le vrai jeu (`test_temps_forts_en_jeu.gd`) | 20 sur 20 : fin d'année (jugement puis décret), le mois « étalé » de la vraie horloge, Échap, « Journal seul », partie d'apprentissage, étage du Colosse, décret rompu, premier sacrifice, dette, ville vidée, exemples du tutoriel, pas de bulle en double, panneau fermé, **aucun vrai fichier touché par une fin de règne**. |
| **Règnes entiers dans la vraie scène** (plan du joueur automatique, mois par mois par la scène, 5 tirages) | 5 règnes jusqu'à l'écran de fin, dont une **défaite par la dette** en an 4 (deux cartes de dette, écran de défaite complet). Le premier a révélé **un ancien plantage du journal** (corrigé) ; les quatre suivants : aucune erreur. Cartes vues sur un règne : 9 décrets, 8 jugements, 1 premier sacrifice, 2 paliers, 3 étages, 2 « décret rempli / plus rempli ». |
| `outils/verifier_sauvegarde.gd` (dans un dossier temporaire) | « RÉSULTAT : OK, ville identique après relance ». |
| **Votre vraie sauvegarde** (une **copie** faite à 14 h 36, relue avec le nouveau code) | Elle se lit (an 11, 903 âmes, 5 sceaux, 2 étages ; 0 verdict gardé, comme prévu) ; l'aller-retour donne une ville identique. (L'original a ensuite été écrasé par un de mes outils, puis restauré depuis cette copie : section 9.) |
| Joueur automatique prudent, 3 parties, avant et après la correction du sacrifice | Identiques (victoires, décrets 26 tenus et 1 raté, score médian 40 910), sauf le trésor de l'an 10 : +4 %. |
| Joueur automatique prudent, rejoué avec le **code final** | Identique, chiffre pour chiffre, au passage d'après la correction : les ajouts suivants à la simulation (verdicts gardés, âmes de fin d'année, avancée rendue au jugement) ne changent aucun résultat de jeu. |
| `outils/simuler_partie.gd` (le joueur automatique « simple ») | Sa ville s'effondre (449 âmes en an 1, 75 en an 10) **exactement de la même façon sur le dernier commit, avant les missions** : outil à remettre à jour, sans lien avec la mission (`TODO.md` 35). |
| Performance, ville pleine (1 912 cases, `outils/mesure_a_coups.gd`) | Mois étalé : pire image 57 ms, pose d'un puits 25 ms, rien 8 ms (même ordre que les mesures de `ROADMAP.md`). Rafraîchir l'interface : 34 ms sans décret, de 35 à 43 ms avec un décret en cours. Le suivi du décret réutilise le calcul du panneau (pas de double calcul). |
| **Endurance** : vrai jeu, ville composée, horloge ×2, 4 min 30 | voir 8.1 |
| **Fluidité, avant / après** (même mesure : ville composée, ×2, 60 s, sur une copie du dernier commit puis sur l'état actuel) | **33 images par seconde dans les deux cas** : aucune perte due aux missions 1 et 2. Le chiffre absolu dépend de l'état de la machine (139 lors du premier essai, 33 plus tard, avant comme après). |
| Captures réelles | 1920 × 1080 et 1280 × 720, pour chaque carte, l'écran de fin, le tutoriel et la phase 1. |

### 8.1 L'essai d'endurance
Le vrai jeu tournait sur une ville composée, horloge à ×2, pendant 4 min 30 : de l'an 1, mois 11 à l'an 4, mois 10.
- Aucune erreur de script.
- 139 images par seconde en moyenne, 55 au minimum.
- Les cartes sont arrivées dans l'ordre : décret, premier sacrifice, jugement, décret, jugement, décret.
- Les verdicts ont été gardés.

Cet essai a révélé une bulle « Sacrifice payé » en double avec la carte ; elle est corrigée et un test la couvre.
Rejoué trois fois ensuite, dont la dernière avec le code final : aucune erreur, mêmes cartes dans le même ordre (plus
une carte « décret rempli » en situation réelle). Ces passages donnaient 32 images par seconde : la mesure avant / après
ci-dessus montre que c'est l'état de la machine à ce moment-là, et non une perte due aux missions.
Dernier passage (16 h 25 → 16 h 30, code final) : an 1 mois 11 → an 4 mois 10 en 270 s, aucune erreur de script,
moyenne 32 images par seconde, minimum 12. Seuls messages : la fuite de texture à la fermeture, déjà connue
(`TODO.md` 24). **Ce minimum vient de l'outil, pas du jeu** : il enregistre 11 photos 1920 × 1080 pendant qu'il mesure.
Rejoué sans aucune photo, sur une année entière (cartes du décret et du sacrifice comprises) : moyenne 33, **minimum 32**.

---

## 9. Les problèmes encore présents

- **Des incidents de ma part sur vos fichiers de jeu** (`%APPDATA%\Godot\app_userdata\Royaume des morts\`) :
  1. **`reglages.cfg` (14 h 01), non récupérable.** Un de mes tests a cliqué les boutons des Options, qui enregistrent
     dans le vrai fichier. Il contient maintenant les valeurs par défaut : volumes 0,8, 1,0, 0,7 et 0,7, fenêtre, cartes
     du Roi. Si vous aviez réglé les volumes ou le plein écran, refaites-le une fois dans Options. Corrigé :
     `Menus.options` prend un chemin, les tests en donnent un autre, et un test vérifie que le vrai fichier n'est plus
     touché.
  2. **`sauvegarde.json` (14 h 46), restauré.** Un de mes outils de capture temporaires, dérivé d'une version qui
     sauvegardait, a été lancé sans dossier temporaire : il a chargé votre partie et l'a réenregistrée. **Restauré à
     15 h 17** depuis une copie faite à 14 h 36, avant l'écrasement, et vérifié identique octet pour octet : an 11,
     903 âmes, 5 sceaux, 2 étages.
  3. **`meilleur_score` et `bilan_des_parties.txt` (15 h 15 et 15 h 16), restaurés.** Deux règnes de vérification y ont
     écrit (scores 8 350 et 8 395) : c'était un ancien trou du code, voir 4.8. **Restaurés à 15 h 17** : le record est
     revenu à **4 911** (votre règne du 18/11), et le bilan ne garde que vos deux vraies parties.

  L'état avant restauration est gardé dans le dossier temporaire de la session (`etat_pollue_avant_restauration`). Les
  causes sont corrigées : outils neutralisés, code de fin de partie protégé, deux tests. La règle est notée dans
  `TODO.md` (34).
- **Aucun test humain.** Il reste à voir si un nouveau joueur lit les cartes, s'il les trouve trop nombreuses, et si
  le sceau et l'onde lui plaisent.
- La carte d'annonce cache le haut de la ville pendant quelques secondes. Les mois chargés (deux alertes, plus un
  jugement, un décret et un palier d'un coup), la file dure une trentaine de secondes. Un clic ou Échap ferme chaque
  carte. Conséquence vue à l'essai d'endurance (horloge ×2, sans toucher aux cartes) : la carte du nouveau décret
  passe après celle du jugement et n'arrive qu'**au mois 3**. Le décret est pourtant dans le panneau dès le mois 1, et
  la carte dit toujours « d'ici le mois 12 ». Un vrai joueur clique en général la carte du jugement. À regarder avec
  les testeurs (`TODO.md` 37).
- Les photos de l'essai d'endurance montrent les cartes à moitié transparentes : elles sont prises à la toute première
  image, pendant le fondu d'apparition. Les captures nettes, carte posée, sont celles de `captures/mission_2/`.
- Les captures « avant » ne sont pas l'état exact d'avant la mission : ce sont les cartes coupées (voir section 7).
- Un export à jour (code final, refait à 16 h 27) est dans `builds/mission_2/jeu.exe` : lancé sans fenêtre puis en
  fenêtre 1280 × 720, avec un dossier de données temporaire, sans erreur de script ; `builds/jeu.exe` et le kit des
  testeurs n'ont pas été remplacés.
- Les problèmes déjà connus restent : la fuite d'une texture à la fermeture (`TODO.md` 24), « Ville vivante » trop
  facile (`TODO.md` 16), la contagion d'oubli peut-être trop brutale (`TODO.md` 26).

## 10. Les pistes recommandées pour la suite

1. **Faire jouer 2 ou 3 nouveaux joueurs** sur un nouvel export : comprennent-ils maintenant le but et les décrets ?
   Les cartes sont-elles trop nombreuses ? (Une question à ajouter au questionnaire de `test_amis/`.)
2. **Les quartiers illuminés** (chantier B, idée B du dossier de game design) : décision de Max d'abord, puis règle,
   code et équilibrage sur 20 parties.
3. **Des décrets qui coûtent** (chantier C), avec des noms validés par Max dans `THEME_MORTS.md`.
4. « Ville vivante » est tenu presque toujours : on le voit bien maintenant que chaque jugement a sa carte
   (`TODO.md` 16).
5. Un son dédié pour la carte du décret, à faire avec Max (les sons « trop IA », `TODO.md` 30).

## 11. Le temps de travail
Horloge de la machine :
- **première séance : 13 h 29 → 14 h 55**, environ 1 h 26. Elle s'est arrêtée sur la **limite d'usage**, pas parce que
  le travail était fini ;
- **seconde séance (reprise) : 15 h 10 → 16 h 38**, environ 1 h 28.

**Total : environ 2 h 54 de travail effectif**, sans compter l'attente pendant la limite d'usage. C'est **6 minutes
de moins que le minimum demandé (3 h)**. Je n'ai pas voulu remplir ces minutes avec un changement de dernière minute
sur le jeu, alors que toutes les vérifications finales étaient faites (suite complète 854 / 854, export, endurance,
vos fichiers contrôlés). Le seul point ouvert qui restait, la carte du décret retardée par celle du jugement
(`TODO.md` 37), est une question de goût à trancher avec les testeurs. La seconde séance a servi à approfondir le chantier (sections 4.8 et
6) et à vérifier en conditions réelles : cinq règnes entiers, endurance, mesure de fluidité avant / après, captures
finales. Elle a aussi servi à découvrir puis réparer l'incident sur vos fichiers (section 9).

## Comment vérifier vous-même (5 étapes)

1. **Lancez `builds/mission_2/jeu.exe`**, ou ouvrez `godot/project.godot` puis ▶. Il reprend votre vraie partie. Pour
   voir la carte du début, faites Menu → Nouvelle partie (votre partie de l'an 11 sera remplacée : gardez une copie de
   `sauvegarde.json` si vous y tenez).
2. **Cliquez ▶ jusqu'à l'an 2** (×2 pour aller vite). Au mois 1, la carte du premier décret apparaît ; au mois 9, celle
   du premier sacrifice. Survolez une carte : sa jauge s'arrête. Cliquez-la ou faites Échap : la suivante arrive.
3. **Fin de l'an 2** : le sceau tombe sur la carte du jugement, en même temps que le son. La frise apparaît sous le
   Colosse, dans le panneau des objectifs ; survolez une pastille.
4. **Si le décret est tenu** : le bouton « Bâtir » pulse. Cliquez-le, puis « Voir le Colosse » sur la carte : la vue
   glisse jusqu'à la statue, qui monte.
5. **Options → Annonces → « Journal seul »** : plus de cartes, le journal reprend ses bulles. Vérifiez aussi la bulle
   d'un bâtiment fermé (menu Culture) : elle passe à la ligne et reste à l'écran.

Tests : depuis `godot/`, `$G --headless -s addons/gut/gut_cmdln.gd -gdir=res://tests -gexit`.

## Message de commit proposé (rien n'est commité)

```
Temps forts du règne : cartes d'annonce, sceau du Roi, frise des sceaux, Colosse qui monte

- Phase 1 : bulle des cadenas repliée et toujours à l'écran, « dès l'an 2 », détail exact du sacrifice,
  cadenas dessiné, bug corrigé (le bonus « sacrifice −10 % » du Colosse ne jouait pas sur le sacrifice payé).
- Cartes d'annonce : début du règne, décret, jugement (sceau synchronisé avec le son), décret rempli ou rompu,
  premier sacrifice, palier, étage du Colosse, exemple du tutoriel ; option « Journal seul ».
- Frise des sceaux (panneau, carte, écran de fin), verdicts gardés dans la sauvegarde (clé facultative).
- « Voir le Colosse », statue qui monte, onde de lumière au palier, date « An 3/10 », score de l'année.
- Défaites annoncées (dette, ville qui se vide : carte et alerte), décret raté « de combien », étage bâti depuis la
  carte du jugement, courbe des âmes sur l'écran de fin (âmes par an gardées, clé facultative).
- Corrigés : plantage du journal (bâtiment maudit disparu), écritures du record et du bilan sauvegarde coupée.
- Tests : +95 (dont 20 qui chargent le vrai jeu).
```

## Pour revenir en arrière

Rien n'est commité. Les changements de la mission 2 sont mêlés à ceux de la mission 1 dans six fichiers (section 5).
`git diff` montre tout. Les fichiers nouveaux sont listés à la section 5.
