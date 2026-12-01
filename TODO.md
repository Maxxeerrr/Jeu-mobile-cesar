# TODO — idées et bugs à traiter plus tard

> Règle : pendant une session, on ne corrige jamais ce qui est hors périmètre.
> On note la ligne ici, et on y revient à un autre moment.

- ~~Le fichier JavaScript final pèse environ 1,4 Mo (c'est Phaser en entier).~~
  → sans objet depuis le passage à Godot (M10).
- ~~Idée : des évènements aléatoires en cours de partie.~~ → **Ajoutée à la
  ROADMAP** en session S10.2 « Imprévus » (décidé par Max après S9).
- ~~L'objectif de victoire (500 habitants avant l'an 10) est devenu beaucoup plus
  facile depuis que le palais loge 60 habitants.~~ → **réglé en S12** : objectif
  de 1 500 habitants (REGLES.md, section 13).
- À surveiller au checkpoint n°2 : la défaite « ville vidée » (100 / 10 / 6 mois),
  validée par Max « on testera ».
- Les lettres des bâtiments à l'écran sont devenues nombreuses (13 bâtiments).
  La fiche d'information au toucher, prévue en session 10, remplacera
  avantageusement la légende écrite.
- Il reste dans `REGLES.md` trois petits détails marqués *(précisé en S6)*,
  tranchés sans te demander : consommation arrondie vers le haut, ordre des
  étapes du mois, blé de départ à 0. À relire au checkpoint fun n°1. Tout le
  reste porte la mention *(validé par Max)*.
- **Bug de règle : la défaite par l'argent est impossible.** `REGLES.md` dit
  « trésor négatif pendant 6 mois d'affilée ». Or la construction est refusée
  quand l'argent manque, et rien d'autre ne coûte (pas d'entretien) : le trésor
  ne descend jamais sous zéro. Il faut une dépense régulière (entretien…) pour
  que cette défaite existe. À trancher avant la session 12. (repéré après S9)
  → **Corrigé en S10.1** : l'entretien et le tribut peuvent rendre le trésor
  négatif, et la défaite après 6 mois de dette existe (le jeu se met en pause ;
  l'écran de défaite viendra en S12).
- `REGLES.md` section 3 dit encore « Entretien annuel des bâtiments : aucun »,
  alors que la section 10 (validée) a mis un entretien mensuel. À corriger lors
  d'une session d'ajustement. Idem : les « Questions pour toi, Max » en bas de la
  section 10 sont déjà tranchées et peuvent être retirées. (repéré en S10.1)
- Détails tranchés en S10.1 sans te demander (REGLES.md ne les précisait pas) :
  ordre exact du mois (famine → impôt → entretien → tribut → mécontentement →
  émeute → évolution) ; les habitations abandonnées par la famine sont prises
  dans l'ordre de lecture de la carte (haut-gauche d'abord) ; à prix égal,
  l'émeute vise aussi le premier bâtiment dans l'ordre de lecture ; le
  mécontentement « −3 si aucune cause » s'ajoute au −5 du taux bas. À relire.
  (noté en S10.1)
- Un bâtiment rasé par une émeute disparaît de l'historique « ↩ Retour » (sinon
  on récupérerait son prix). (noté en S10.1)
- Détails tranchés en S10.2 sans te demander (REGLES.md ne les précisait pas) :
  « au-delà de 60 mois » = à partir de 61 mois ; une habitation qui brûle ou
  s'effondre laisse une case **vide** (la parcelle disparaît, comme une
  démolition) ; le poste de vigiles peut lui-même brûler ; les tirages se font
  dans l'ordre de lecture de la carte ; la fiche n'affiche pas l'âge des routes
  et des habitations. À relire. (noté en S10.2)
- « Terminé quand » de S10.2 demande aussi qu'**en jouant**, tu aies dû réagir
  au moins une fois à un incendie ou une crue : à vérifier par toi (les tests
  automatiques, eux, passent). (noté en S10.2)
- Le tableau des bâtiments de `REGLES.md` section 3 ne liste pas le poste de
  vigiles (il est décrit en section 11.1). À ajouter lors d'une session
  d'ajustement, pour n'avoir qu'un seul tableau. (repéré en S10.2)

## Idées pour donner du défi → déplacées dans la ROADMAP

Toutes les idées notées après S9 (dépenses, tribut, taux d'impôt, famine,
révolte, incendies, crues, mauvaises récoltes, épidémies, effondrements,
nuisances, main-d'œuvre) sont maintenant dans `ROADMAP.md`, sessions
**S10.1**, **S10.2** et **S10.3**. Avant chacune, Max doit écrire les valeurs
dans `REGLES.md`.

- Images préparées pour la S13 dans `public/sprites/` (32 × 32, générées avec
  PixelLab) : herbe, route, parcelle, tente, maison, villa, domus, palais,
  ferme, grenier, marché. Elles ne sont pas encore utilisées par le jeu.
  Retouches déjà faites : bords transparents remplis (herbe, route), couleurs
  adoucies (parcelle), fond blanc rendu transparent (grenier). Reste à faire :
  puits, fontaine, thermes, temple, grand temple, école, théâtre, arène, eau,
  rocher. Vérifier la licence PixelLab pour `CREDITS.md`.
  (noté avant S10, hors session)

- Le navigateur cherche une icône d'onglet (`favicon.ico`) qui n'existe pas :
  une erreur 404 sans gravité dans la console. (repéré en S10)
- ~~La fiche d'une maison qui va redescendre dit seulement~~ (**corrigé en C9, 2026-11-12** : elle nomme ce qui manque) « un service du niveau
  actuel manque », sans dire lequel. À voir après le checkpoint fun n°1 si les
  joueurs s'y perdent. (repéré en S10)
- Le bouton « Pause » est écrit en toutes lettres faute de savoir si le symbole
  ⏸ s'affiche sur tous les téléphones ; à remplacer par une icône en S13.
  (repéré en S10)
- S10 a été lancée **avant** que la ligne « Décision » du checkpoint fun n°1
  soit remplie, à la demande de Max. Le checkpoint reste à jouer. (noté en S10)

## Retours du test du checkpoint fun n°1 (Max, 20 minutes de jeu)

- **Argent en pièces d'or** : afficher le trésor avec une icône de pièce d'or
  au lieu d'un simple nombre. (affichage → plutôt S13)
- **Blé : mieux informer le joueur.** Afficher la quantité de blé consommée par
  mois pour nourrir toute la population, et la place restante dans les greniers
  (exemple vu : 150 blé sur 1500 places). (interface → à voir avec S10.1 / famine)
- **Pas assez de difficulté** : on construit tout sans problème et on « finit le
  jeu » trop facilement. Piste : plus de bâtiments, des coûts plus serrés
  (→ session d'ajustement `REGLES.md` / `src/data/` si décidé au checkpoint).
- **Les aléas doivent vraiment embêter** : aujourd'hui aucune raison de lancer
  la partie. À garder en tête pour S10.1 et S10.2 : des évènements assez
  gênants pour forcer à réagir.
- **Tracer les routes en glissant le doigt** pour en poser plusieurs d'un coup,
  au lieu d'une case à la fois. (contrôles, hors S10 → session à créer)

## Nouvelles idées de Max (après le test du checkpoint n°1)

- **Cartes différentes à chaque partie** : générateur de carte à « graine »
  (même graine = même carte, pour tester et sauvegarder). À faire **après S12**,
  une fois les aléas équilibrés sur la carte actuelle. Garder une carte fixe
  pour le checkpoint fun n°2 (comparer les 5 testeurs).
- **Poisson et accès à la rivière** : version simple sans walkers = bâtiment
  « pêcherie » posé sur la berge, qui produit du poisson ; le marché n'est à
  100 % d'efficacité que s'il distribue blé **et** poisson. Max doit écrire les
  valeurs dans `REGLES.md` (coût, production, rayon, effet sur le marché) avant
  la session. Place possible : autour de S10.3.
- **Constat chiffré du test** : an 18, 48 919 deniers pour 300 habitants — sans
  dépenses ni aléas, l'argent ne sert plus à rien. Confirme le besoin de S10.1.

## DÉCISION DE MAX : passage à Godot (noté le 2026-10-06)

- Max décide de passer le jeu sur **Godot** (au lieu de Phaser + Capacitor) pour
  de vraies animations (feu, eau, effondrement, maisons qui se salissent,
  beaucoup d'habitants qui marchent) et une appli Android native.
- **Rien n'est encore modifié** : `CLAUDE.md` (stack, architecture, commandes),
  `ROADMAP.md` (S7 à S10, S16) et le code TypeScript restent tels quels.
- Ce qui se garde : `REGLES.md`, les valeurs de `src/data/`, les sprites de
  `public/sprites/`, la liste des idées de ce fichier.
- Ce qui est à refaire : `src/sim/` et ses tests, puis tout `src/game/`
  (estimation : 9 à 11 sessions).
- À faire avant de coder : une session de **plan de migration** (langage GDScript
  ou C#, outil de test, structure des dossiers, nouvelle ROADMAP, mise à jour de
  `CLAUDE.md`). Le checkpoint fun n°1 et la session d'ajustement des règles
  restent à faire : elles ne dépendent pas du moteur.

## À décider par Max (relevé en S12.1, 2026-10-07)

- **Les incendies sont très durs au début.** Un débutant qui suit le bon ordre mais
  sans vigiles voit sa ville ruinée en 3 ans dans **14 parties sur 20** ; avec des
  vigiles bien placés, 3 sur 20 seulement. Cause : 1 % par mois et par bâtiment,
  le feu gagne les 4 voisins (25 % chacun) et rien ne l'éteint sans vigiles.
  **Décidé par Max (2026-10-07) : pas d'incendie la 1re année** (fait, REGLES.md 11.1,
  `DERNIERE_ANNEE_SANS_INCENDIE`). À revoir seulement si l'an 2 reste trop dur en test.
- **Surbrillance des boutons du menu** pendant le tutoriel (« Base », « Vivres »…) :
  utile pour un nouveau joueur, hors périmètre de S12.1.

## Remarques de la migration Godot (2026-10-06)

- ~~**Images à fond blanc**~~ → **corrigé** : le blanc relié au bord des 8 images
  (arène, école, fontaine, grand temple, puits, temple, théâtre, thermes) a été
  rendu transparent, à la demande de Max.
- **Six bâtiments sans image** : petit autel, bassin, bains, forum, odéon, poste
  de vigiles (carré de couleur + lettre pour l'instant). S13.
- **Barre du haut à l'étroit sur un écran 16:9** (PC) : la première ligne est
  coupée par « … ». Sur un téléphone 20:9 elle tient. À revoir avec le design
  de l'interface.
- **Icône de l'appli** : Godot signale qu'aucune icône n'est définie (S16).


- **Tracé : défilement automatique au bord** (S12.4) : quand on trace près du bord de l'écran, la carte ne suit pas encore le doigt ; il faut dézoomer d'abord. À voir après les essais sur téléphone.

## Relecture complète du code (2026-11-02, hors session)

Tests : 364 / 364 passent. Le projet s'ouvre. Rien n'a été corrigé, comme le
veut la règle : tout est noté ici, du plus important au moins important.

- **« Retour » sans limite de temps (règle à trancher par Max).** On peut défaire
  une construction des mois, voire des années plus tard, et récupérer **100 %**
  de son prix, alors qu'une démolition ne rend rien. Ça permet aussi d'« annuler »
  un bâtiment **en feu** pour éviter que l'incendie se propage, et d'être
  remboursé. C'est voulu par le code (`test_retour_rend_le_prix_sans_effacer_les_impots_gagnes_depuis`),
  mais ça casse le coût des bâtiments. Piste : Retour seulement pendant le mois
  en cours. (`sim/regles_ville.gd`, `annuler_la_derniere_action`)
- ~~**À ×2, les messages d'un mois sur deux ne se lisent jamais.**~~ → **réglé par le journal de la nuit 3** (chaque mois y écrit ses messages ; vérifié le 2026-11-12).
  Ancien texte : Chaque tour
  d'horloge fait passer deux mois. Les messages du 1er (incendie, crue, famine,
  émeute) sont remplacés dans la même image par ceux du 2e. Les sons et les
  effets du 1er mois, eux, se jouent. (`game/scene_jeu.gd`, `_au_top_d_horloge`)
- ~~**Sauvegarde abîmée = partie perdue sans prévenir.**~~ → **corrigé en C3 (2026-11-12)** : copie gardée (`sauvegarde_abimee.json`) et message au joueur.
  Ancien texte : Si le fichier est
  illisible, une nouvelle partie démarre en silence et l'écrase au premier mois.
  Piste : garder une copie du fichier abîmé et le dire au joueur.
  (`game/stockage.gd`, `game/scene_jeu.gd` `_ready`)
- ~~**Écriture de la sauvegarde :**~~ → **corrigé en C3** (l'ancienne sauvegarde est écartée puis remise si le remplacement échoue). Ancien texte : si le renommage du fichier temporaire échoue
  deux fois, l'ancienne sauvegarde a déjà été effacée. (`game/stockage.gd`, `ecrire`)
- **Travailleurs faux jusqu'au mois suivant.** Un bâtiment posé entre deux mois
  compte comme « utilisé » et paraît en marche avant la répartition. La barre
  peut donc afficher « Travailleurs 14/10 ». (`sim/regles_main_d_oeuvre.gd`, `bilan`)
  À garder en tête pour les pré-alertes de S18.
- **Pose en série :** si un mois passe et vide le trésor avant « Valider »,
  rien n'est posé et aucun message ne le dit. (`game/scene_jeu.gd`, `valider`)
- ~~**Deux lignes de code abîmées**~~ → **réparées en C8 (2026-11-12)**, avec cinq autres. Ancien texte : (un retour à la ligne perdu, remplacé par des
  tabulations) : `sim/regles_maisons.gd:208` et `game/scene_jeu.gd:456`. Elles
  marchent, mais se lisent mal.
- **Godot à la fermeture** affiche « 2 ObjectDB instances leaked » et « 1
  resources still in use ». C'est sans gravité. À regarder avec `--verbose` un jour.

- Idées de mécaniques originales (dieux jaloux, audit de Rome, décrets absurdes…) : voir `IDEES_MECANIQUES.md`. **En réserve** jusqu’à la fin du pivot PC et de la génération des images (P6). Ne pas les implémenter avant.

- **Titre du jeu et icône** (décision à prendre par Max, après T1) : le titre actuel et l'icône (tirée du temple) parlent encore de Rome. Titre provisoire du README : « Royaume des morts ».
- **Relire `THEME_MORTS.md`** : tout le vocabulaire est **provisoire** (proposé par Claude). Max corrige avant la session T1.

- **Outils de développement** (`godot/outils/verifier_sauvegarde.gd`, `simuler_partie.gd`) : leurs messages parlent encore de « deniers » et « habitants » (vu la nuit 2). Pas affiché au joueur ; à mettre aux mots du royaume des morts si on y tient.
- **Sprites de la gravure** : `grandTemple` (44 % de large) est hors cible ; `odeon`, `thermes` à 54–55 % ; `puits` à 47 % ; `temple` et `ecole` à 94 % de haut. Voir `JOURNAL_NUIT_2.md`. À regénérer si Max le veut (3 essais épuisés pour `grandTemple`).
- **Chemins d'ombre** : cases à plat sans variante droite / virage / carrefour (jugé inutile à l'écran la nuit 2, à revoir si Max préfère une route qui se raccorde).
- **Rochers** : dessinés par le code, un contour noir en losange autour ; à ajuster si Max les trouve trop « tampon ».
- **Fichiers du sol 32 × 32** (`herbe`, `eau`, `rocher`, `route`, `parcelle`) : plus affichés, restent dans `godot/assets/sprites/` (aucune suppression la nuit). Test d'images : ils ne sont pas dans `IMAGES_DE_BATIMENTS`.

- **Sons** : tous synthétisés (S14) et **non retravaillés** la nuit du 6 au 7 nov. (je ne peux pas les écouter). Un glow up sonore (ambiance du royaume, pas de musique « romaine ») reste à faire avec Max.
- **Sprites des services** : un seul dessin par service ; des variantes comme pour les habitations (`Affichage.VARIANTES`) sont possibles si les doublons se voient trop (ex. beaucoup de puits).
- **Cuisson du sol** : la texture du sol fait ×4 la taille du monde (≈ 4 400 × 2 400 px) ; sur une carte graphique ancienne, baisser `DessinDeLaCarte.FACTEUR_DE_LA_TEXTURE_DU_SOL`.
- **Fiche d'information** : les coches `[oui]` / `[non]` sont du texte brut ; des pastilles colorées seraient plus lisibles.
- **Barre du haut** : le texte rétrécit (jusqu'à 7 pt) quand il est trop long ; au-delà, il est coupé net sans « … ». Corrigé en partie la nuit 2.
- **Titre du jeu** : `Affichage.NOM_DU_JEU` et `project.godot` disent « Royaume des morts » (provisoire) ; `export_presets.cfg` dit encore « Jeu romain ». À harmoniser quand Max choisit.

- **Fonctions Steam avec l'App ID de test 480 (« Spacewar »)** *(demandé par Max le 2026-11-09, après la refonte)* :
  ajouter GodotSteam (nouvelle dépendance, accord de Max donné ; **vérifier la compatibilité avec Godot 4.7.1** avant),
  `steam_appid.txt` contenant `480` à côté de l'exe, succès et sauvegardes dans le nuage à tester. **Max télécharge
  lui-même le module** (Claude Code n'a pas le réseau) et le pose dans `godot/addons/`. Avant cela : ajouter l'export
  comme « jeu non-Steam » pour juger le jeu dans Steam (sans module).

## G1 « moins de cubes » — petits points laissés par la relecture (2026-11-07)
- La tache de terre au pied des bâtiments a la couleur de la terre retournée des parcelles ; une teinte « gravats » distincte serait plus lisible.
- Chaque montée de niveau d'une maison recuit toute la texture du sol (un pic par mois, pas mesuré).
- `game/ames_du_fleuve.gd` : redessine à chaque image même sans âme visible.
- `game/dessin_de_la_carte.gd` : un commentaire parle encore d'eau « bleu-vert » ; `_image_au_sol` n'a plus d'appelant.
- La stèle n'a pas de fondu à la pose de la parcelle.
- Chemins (sable) et terre ont presque la même luminosité : seuls la teinte et le grain les séparent (à juger par Max).

## Idée de Max (2026-11-07, après G1)
- Agrandir la carte (« on verra plus tard »). À traiter dans un chantier à part : ça touche `data/` (taille de la carte, donc une règle) et l'équilibrage.

## G2 « aléas » — petits points laissés par la relecture (2026-11-07)
- Le halo des cases touchées est sous les bâtiments : un bâtiment encore debout (feu éteint, jardin inondé) le cache en partie.
- Les effondrements et les maisons qui s'effacent sont dessinés par-dessus tous les bâtiments (un bâtiment devant ne les cache pas).
- Ctrl+Z qui rétablit un bâtiment en feu : le feu repart de sa plus petite taille.
- La flamme-repère n'a pas tout à fait la même taille à l'écran aux zooms extrêmes.
- Effondrements et effacements rechargent leur image à chaque image (en cache, mais à mémoriser).
- La conception de G2 dit que la révolte « garde poussière et fumée » : elle laisse maintenant un effondrement et des gravats.
- `_fumee()` règle deux fois sa vitesse de départ.
- (Vient d'avant G2) À ×2, un feu né au premier des deux mois est réglé au second : le joueur ne le voit jamais.

## G4 « ambiances » — petits points laissés par la relecture (2026-11-07)
- Ctrl+Z après une démolition fait descendre des âmes du ciel (la maison revient avec ses habitants).
- Passeur : le départ est la case d'eau au bord la plus proche du coin ; une mare isolée au bord l'empêcherait de passer (sans risque avec la carte actuelle). Il ignore la crue.
- Cascade : une longue chute n'a qu'un petit nuage de brume en son milieu ; la fusion des arêtes suppose qu'elles arrivent dans l'ordre.
- La lumière teinte aussi les repères de jeu dessinés sur la carte (aperçus vert/rouge, halos d'imprévu) : léger (≤ 16 %), à surveiller.
- Passer de ×1 à ×2 au milieu d'un mois fait avancer la lumière d'un petit cran.
- À vérifier un jour : les particules tirent-elles dans le hasard global de Godot (sans effet en jeu, `randomize()`) ?

## Nuit 3 « refonte » — points laissés (2026-11-10)
- Les images de référence de Max montrent des choses que le jeu n'a pas (eau, électricité, zones, bonheur en %,
  budget) : **rien n'a été inventé**. Si Max veut une « vue » de plus (couverture d'un service sur toute la carte),
  il faut décider laquelle ; la seule vue faite est celle des besoins des maisons (tirée du diagnostic de la simulation).
- La barre du haut n'a plus le « survol de la date » qui ouvrait la ligne des détails : les détails sont dans les
  bulles des pastilles et dans le panneau des objectifs.
- Le panneau des objectifs est caché tant que la bulle du tutoriel est ouverte (même place, à droite).
- Mot « Asphodèle » : à vérifier en marque avant toute sortie publique (déjà noté par Max).
- Image d'accroche de réserve (`assets_ia/proposes_v2/accroche/accroche_2.png`) : à choisir par Max.
- Performance : médiane mesurée entre 6,6 et 9,9 ms selon les passages (carte pleine). Peu de marge sous 10 ms : mesurer avant d'ajouter des animations.
- **Variantes des bâtiments** (V5) : les variantes `_2` sont le même dessin retourné, faute de crédits ; de vraies variantes demanderaient environ 34 crédits Scenario.

## À décider par Max (relevé le 2026-11-12, session « contenu »)
Rien de ce qui suit n'est codé : chaque point attend un oui, un non ou un chiffre.

1. **« Retour » rembourse tout, sans limite de temps** (déjà noté le 2026-11-02). On peut défaire un bâtiment des
   années plus tard, ou un bâtiment en feu, et récupérer 100 % de son prix. Proposition : « Retour » ne défait que
   les constructions **du mois en cours** ; dès qu'un mois passe, l'historique se vide. Une ligne à ajouter dans
   `REGLES.md` section 3, un changement court dans `sim/regles_ville.gd`.
2. **Une seule partie possible.** Trois pistes, de la moins chère à la plus chère :
   a. *Niveaux de difficulté* (objectif 4 000 / 5 000 / 7 000 âmes, mesurés en C2) : quelques lignes de `data/`.
   b. *Décrets du Roi Sans-Tête* (`IDEES_MECANIQUES.md`, idée 3) : un caprice tiré chaque année, liste dans `data/`.
   c. *Carte à graine* (idée de Max, checkpoint n°1) : fleuve et rochers différents à chaque partie. Le plus gros
      chantier ; il faudra réapprendre le plan de ville au joueur automatique.
3. **Sons.** La musique est une boucle de 32 secondes et tous les sons sont synthétisés ; Claude ne peut pas les
   écouter. Il faut une séance avec Max à l'écoute (ou des fichiers audio choisis par Max).
   Mesure faite le 2026-11-12 (niveau moyen de chaque fichier) : le son de pose (`pose.wav`, 1,2 s, −16 dB) est
   aussi fort que l'alerte (−14,5 dB) et la défaite (−15 dB), alors qu'on l'entend à chaque bâtiment posé ; le clic
   (−39 dB) et la démolition (−34 dB) sont très discrets. À vérifier à l'oreille : la pose est peut-être fatigante.
4. **Variantes des bâtiments** : les `_2` sont le même dessin retourné. De vraies variantes coûtent environ
   34 crédits Scenario (dépense à autoriser).
5. **L'argent déborde en fin de partie** (mesuré en C9) : 195 000 oboles à l'an 7, 740 000 à l'an 10. Pistes :
   un sacrifice qui monte avec les années, un entretien plus lourd pour les grands bâtiments, ou de quoi dépenser
   (monuments). C'est un chiffre ou une règle : à choisir par Max.
6. **Audit, suites possibles** : corrompre l'inspecteur (`REGLES.md` 14.4) ; une étape du tutoriel.
7. **Refonte visuelle, palette (relevé le 2026-11-14, rien modifié) :** si D5 passe la culture du violet au turquoise blanchi (`#8fe0d6`), la culture et la santé (`#3fcfc0`, `game/affichage.gd:132-133`) deviennent presque la même couleur sur la carte, les lampes et la mini-carte. Mesuré (`experimentation_visuelle/outils/mesurer_couleurs_d5.py`) : écart de couleur santé / culture 88 → 16 en vision normale et 42 → 7 à 9 en daltonisme ; en niveaux de gris, écart de clarté 17 → 8. Voir `experimentation_visuelle/16_PREPARATION_ETAPE_1.md` §2.
8. **Refonte visuelle, étape 2 (relevé le 2026-11-14, hors périmètre, rien modifié) :**
   a. La charte (`10_PALETTE_ET_ECLAIRAGE.md` §4) veut que « la fiche d'un bâtiment dise toujours **pourquoi** il est
      froid ». La fiche dit déjà ce qui manque, mais pas l'état de lumière ; les mots « froide / tiède / allumée »
      ne sont pas dans `THEME_MORTS.md` (règle 8) : à décider avec Max (étape 7, interface).
   b. Le Colosse (premier pilier de la vision) n'existe pas encore dans le jeu : la lisibilité du Colosse dans la
      brume n'a pu être vérifiée que dans le prototype.
   c. ~~Lucioles sur toute la carte~~ : fait pendant l'étape 2 (elles naissent sur les cases éclairées).
      Reste : les âmes errantes des chemins pâlissent dans le froid mais circulent encore partout.
   d. Les fumées existantes (vivres, encens, vapeur) sont presque invisibles en vue moyenne : volutes trop petites
      (mesuré : même noires et opaques, elles ne font que de petites taches). Agrandies pendant l'étape 2 (foyer ×2,2,
      autres ×1,7 à 1,8) : à peine plus visibles. Il faudrait sans doute une autre forme de volute (étape 3 ou 8).
   e. (Mission de nuit : ramené à ≈ 45 ms.) Le rafraîchissement complet de la carte (à chaque construction et chaque mois) passe de ≈ 36 à ≈ 53 ms sur une
      carte pleine (mesuré, `outils/mesure_detail.gd -- etapes`) : un petit à-coup possible sur un PC lent. Pistes :
      ne recalculer que la zone touchée, ou étaler le calcul sur deux images.
9. **Étape 3, suites (mission de nuit, 15/11) :**
   a. Les services gardent leurs anciens dessins (pierre crème) : à refaire au gabarit de l'étape 5, dans les familles.
   b. ~~Pas de ruines pour la famille « roc »~~ : faites le 15/11 (mission « palais signatures », `STYLE.md` §19).
   c. ~~Atlas en deux pages, images lointaines, palais signature~~ : faits le 15/11 (`STYLE.md` §19 ; l'atlas a trois
      pages de la même disposition plutôt que deux pages séparées).
   d. La partie du joueur automatique ne se rejoue pas à l'identique avec la fenêtre (le hasard du jeu n'est pas
      seulement celui de `seed(7)`) : les captures « partie jouée » varient d'un passage à l'autre.
10. **Fin de l'étape 3 (mission « palais signatures », 15/11) :**
   a. Le palais signature n'apparaît que si un quartier a un palais de sa famille (le monument se gagne tard).
      Combien de palais une partie normale atteint n'a pas été mesuré pendant cette mission : à regarder au test G3.
   b. Construire les trois pages de l'atlas coûte 0,34 s une fois, au lancement (Lanczos sur 135 images). Si le
      démarrage devient long : réduire la page 2 depuis la page 1 au lieu de l'original.
   c. Les ruines « roc » reprennent souvent la même image (`ruine_roc_1`, trois fois dans le lieu photographié), comme les autres familles :
      une 3ᵉ ruine par famille enrichirait les quartiers oubliés (≈ 12 crédits pour les quatre familles).
   d. Test des 5 secondes v5 (`experimentation_visuelle/test_5_secondes_v5/`) prêt mais non envoyé ; dans son
      quartier servi, le vert-de-gris est rare (7 maisons « vie » sur 119) : tirage de la carte, pas un choix.
   e. Les outils de capture affichent à la fermeture « 1 RID allocations … leaked » : bruit de fermeture d'une fenêtre
      Godot pendant une capture, sans effet sur le jeu ; non examiné.
11. **Réserves de la porte G3 (15/11, `experimentation_visuelle/captures/validation_G3/LISEZ_MOI.md`) :**
   a. Au dézoom maximal, ardoise et roc froids se confondent (couleur moyenne presque égale : écart 2,6 sur 255).
      À revoir si le test des 5 secondes v5 ou un joueur s'en plaint ; piste : nuancer la pierre du roc (sans crédit).
   b. Le monument d'ardoise est le moins dominant (flèche fine, souvent masquée). Correction minimale à décider :
      son échelle seule (1,4 → 1,6) ou une image à flèche plus massive (≈ 6 crédits, accord requis).
   d. **Retour du test v5 (P2, P3 ; test arrêté à 2, verdict « incomplet », 0 sur 2 à 3/3)** : P3 a pris les quartiers
      froids, d'un bleu saturé (0,285 contre 0,24 pour le quartier chaud), pour la zone vivante ; les puits turquoise des
      quartiers délaissés brillaient autant qu'en ville vivante (remarque de Max). **Corrigé dans le jeu (affichage seul)** :
      (1) les maisons froides sont désaturées de moitié après la teinte (`DESATURATION_DU_FROID`, shader des fenêtres ;
      saturation du froid 0,285 → 0,236) ; (2) la lueur d'un service s'éteint en braise dans un quartier froid
      (`force_d_une_lampe_du_decor`, comme les lanternes) ; (3) son dessin perd jusqu'à un tiers de sa clarté
      (`ASSOMBRI_DANS_LE_FROID` = 0,68). Quartier chaud inchangé. **Pas encore revalidé par des personnes** : la v5 reste
      l'ancienne image ; il faudrait une v6 (nouvelle image, même clé) et de nouveaux testeurs (P11 à P13 ; P2 et P3
      ont vu l'image). Captures : `captures/retour_test_v5/avant_apres_froid.jpg`. Performance : refresh 52 à 56 ms et image médiane 4,1 ms
      mesurés après, mais identiques (52 à 53 ms) avec ces trois changements neutralisés : la machine était plus lente
      qu'à la mesure précédente (45 ms), pas de régression imputable. Q4 : aucun des deux n'a vu de
      différences de formes entre familles : réserve G3 sur la lisibilité des familles toujours ouverte.
   e. **Ardoise / roc (réserve G3 n° 1) : traité le 15/11** par la teinte (`preparer_familles.py`, `TEINTE_DE_LA_FAMILLE`) :
      l'ardoise vire au bleu-gris, le roc à l'olive et un peu plus clair. Écart de couleur moyenne ardoise/roc : 4,8 → 24,3
      (servi), 2,6 → 12,5 (froid). Les plus proches sont maintenant cuivre/roc (10,6 / 5,4). Les 46 maisons, les 4 palais
      signatures et le roc sont regénérés depuis les images brutes locales (`scenario/mission_*/brut/`, non versionnées) ;
      l'état d'avant est dans le commit `0b80a70`. Captures : `captures/validation_G3/comparaison_teinte_*`. Les formes
      restent peu discriminantes (recouvrement des silhouettes 0,81–0,89 contre 0,71–0,81 entre familles).
   f. **Étape 5, essai (15/11, 15 crédits)** : 5 petits services 1 × 1 bas et en pierre neutre intégrés
      (`experimentation_visuelle/scenario/mission_services/REGISTRE.md`). Le puits n'a plus que le dessin bas. Reste : les
      services plus grands (fontaine, bains, marché, théâtre…, 1 × 2 ou 2 × 2) et les monuments, qui dépendent de l'étape 4
      (empreintes multi-cases, `sim/`). Les autres petits services gardent leurs anciens dessins en variantes (2 sur 3 pour
      le bassin, l'autel et le poste des gardiens) : on peut aussi ne garder que les nouveaux. Captures :
      `captures/validation_G3/comparaison_services_*`. Budget Scenario : 93 crédits restants.
   c. Aucun quartier « allumé » dans la ville de validation (cinq services ne suffisent pas) : vérifier les monuments
      dans un quartier allumé lors d'une prochaine capture.

## Phase 1 du gameplay (J2-J3, 2026-11-16) — vu en passant, non corrigé
12. **Blocage faute de travailleurs après un effondrement** (mesuré, joueur automatique lent, partie 3) : après une disette,
    la ville tombe à 16 tombe-maisons (192 âmes, 96 travailleurs). Les vivres, l'eau, les gardiens, l'hygiène, l'école et le
    sanctuaire prennent tous les travailleurs ; le théâtre (culture, servi en dernier) reste à l'arrêt, donc les maisons ne
    peuvent pas devenir caveaux, donc la ville ne regagne jamais de travailleurs. Elle reste bloquée **3 ans** avec 3 000 oboles.
    Un humain s'en sort en démolissant un bâtiment, s'il comprend. Pistes (à décider) : pouvoir « fermer » un bâtiment pour
    libérer ses travailleurs ; une alerte « le théâtre est à l'arrêt : il manque 6 travailleurs » ; ou servir d'abord ce qui
    fait monter les maisons. La descente progressive (J3) rend ce cas plus rare sans l'empêcher.
13. **Le joueur automatique ne sort pas de ce blocage** (il attend des travailleurs qui ne viendront pas) : limite de l'outil.

## Heure d'autonomie du 2026-11-16 (J5-J8) — vu en passant, à décider par Max
14. **Durée d'une partie** (réglé le 2026-11-16 par Max : 10 secondes par mois, soit 20 minutes) : un mois dure 5 s en ×1, donc les 10 ans défilent en **10 minutes** sans pause. Avec la fin à l'an 10,
    c'est peut-être trop court ou trop pressé : à juger en jouant (allonger le mois ?).
15. ~~**Le Colosse n'est pas dessiné sur la carte**~~ (fait le 2026-11-16 : style B à la hache, îlot au bord de la carte) : seule image existante, `experimentation_visuelle/scenario/colosse_six_etapes.png`,
    dans l'ancien style gravure (fond sombre, or). Choix de style à faire avant de l'intégrer (ou nouvelle image Scenario).
16. **Ville vivante** reste tenue sans effort par une ville bien bâtie (11 sur 11 en l'ignorant) : la remplacer par un caprice qui coûte
    quelque chose (comme Silence ou Veillées) après le test humain.
17. **Joueur lent en dette à l'an 10** (médiane −11 000, `REGLES.md` 17.9) : il achète des étages puis paie pénalités et sacrifice.
    Le panneau prévient maintenant ; à surveiller chez les testeurs.
18. **Plan de S17 (cadenas)** écrit pour le mobile en 2026-11-02 : il veut une « section 14 » de `REGLES.md` déjà prise par l'audit,
    et parle de « doigt ». À remettre à jour avant de le coder (J10).
19. **Cadenas (J10) : le joueur rapide grandit 12 mois plus lentement** (5 000 âmes à l'an 6 mois 9 au lieu de l'an 5 mois 9 ;
    joueur lent : +3 mois). La conception fixait 6 mois au plus. **Décidé par Max le 2026-11-16 : on garde.**
20. **`outils/capture.gd`, étape 08** : le clic « maison posée d'un clic » ne pose rien (déjà vrai avant les cadenas, 1 500 oboles
    intactes). Outil seul, à regarder.

## Nuit 4 (2026-11-17) — vu en passant, non corrigé
21. **`outils/capture_colosse.gd`** : ses vues 01 à 04 ne cadrent plus le Colosse (il a été déplacé sur son îlot, `POSITION` 0,045 ; 0,30) ; seule la vue large le montre.
22. ~~**Bougies du décor** : flamme violette~~ (corrigé la même nuit : redessinées, flamme blanc glacé, 3 crédits).
23. **Mise au repos (REGLES §20)** : réveillé en cours de mois, un bâtiment fonctionne jusqu'à la fin du mois sans ses travailleurs (petit avantage accepté, à surveiller).

## Mission audio (2026-11-17) — vu en passant, non corrigé
24. **Fuite d'une texture à la fermeture** (« 1 RID allocations of type GLES3 Texture were leaked at exit », puis « RenderingServer::get_singleton() is null » dans `~ImageTexture`) : déjà présente dans le `jeu.exe` d'avant la mission (vérifié), donc sans lien avec le son. Une `ImageTexture` gardée dans une variable statique, sans doute.
25. **Fichiers sons inutilisés** : `assets/sons/musique.wav` (S14) et `assets/sons/ambiance.wav` (nuit 3, gardé pour comparer dans la scène d'écoute) ; à supprimer quand Max aura validé la nouvelle ambiance. Depuis les morceaux Lyria : `musique/lit_*.wav` et `musique/phrase_*.wav` (synthèse, 13 fichiers) ne sont plus joués non plus (seulement dans la scène d'écoute pour comparer).

## Retour du test de Max (2026-11-18) — vu en passant, non corrigé
26. **Contagion d'oubli peut-être trop brutale** (REGLES §11.4) : un seul tirage vide l'habitation et **toutes** ses voisines sans hygiène dans un carré de 5 × 5 (jusqu'à 25 d'un coup), et presque toute ville en grille est « dense ». Le bandeau prévient maintenant, mais l'équilibrage reste à discuter avec Max (session d'ajustement).
27. **Les « + rang » flottants** s'empilent en haut de l'écran quand la ville est en haut de la vue et passent sous le bandeau des alertes (affichage seul).
28. ~~**Fiche d'aide** : rochers et bandeau des alertes~~ (fait le 2026-11-18 : Aide et étape « Les quartiers serrés » du tuto).

## Questionnaire du premier testeur (2026-11-21) — non traité
29. **Bâtiments peu cohérents entre eux** (« 7/10, incohérences sur les visuels des bâtiments ») : à reprendre dans la refonte visuelle.
30. **Sons « trop IA »** : les bruitages sont seulement plus discrets et plus rares ; il faudrait en refaire (avec l'accord de Max).
31. **« Termes trop compliqués »** : le vocabulaire vient de THEME_MORTS.md ; à revoir avec Max (des mots plus simples, ou une bulle d'explication sur chaque terme).

## Mission 2 (2026-11-22) — vu en passant, non corrigé
32. ~~**« Voir le Colosse » montre la statue au bord gauche de l'écran**~~ (corrigé pendant la mission 2 : la caméra peut
    aller jusqu'à l'îlot, `CommandesDeCamera.point_a_atteindre`).
33. **Les tests du HUD écrivaient-ils dans les vrais réglages ?** Non avant la mission 2 ; un test de la mission 2 l'a fait une
    fois (corrigé : `Menus.options` prend un chemin, les tests en donnent un autre). Règle à garder : un test ne touche jamais
    `user://reglages.cfg` ni la sauvegarde.
34. **Fichiers du joueur touchés par des outils de la mission 2, puis restaurés** : la sauvegarde (un outil temporaire
    lancé sans dossier temporaire), le meilleur score et le bilan des parties (deux règnes de vérification). Restaurés
    le 2026-11-22 à 15 h 17 (la sauvegarde depuis une copie faite avant ; record remis à 4 911). Corrigé dans le code :
    sauvegarde coupée = ni record ni bilan des parties (`SceneJeu._montrer_la_fin`), avec un test. Règle : un outil ou un
    test met `SceneJeu.sauvegarde_active = false`, jamais `true`, même avec un dossier temporaire.
35. **`outils/simuler_partie.gd` (le joueur automatique « simple ») voit sa ville s'effondrer** : 449 âmes en an 1,
    75 en an 10, trésor négatif, « plan construit à 32 % ». Constaté le 2026-11-22 ; **identique sur le dernier commit,
    avant les missions 1 et 2** (vérifié sur une copie de travail) : son plan ne suit plus les règles récentes
    (cadenas, trésor de départ, contagion…). Le joueur « prudent » (`simuler_partie_prudente.gd`) gagne 3 parties sur 3.
    À remettre à jour avant de s'en servir pour équilibrer.
36. **Relecture des textes (mission 2)** : « 0 oboles » est au pluriel partout dans le jeu (en français, « 0 obole »),
    laissé tel quel. (La condition de « Silence », qui se lisait mal, est corrigée : « Ne poser ni « Bassin d'oubli »
    ni « Fontaine d'oubli » ».)
37. **Cartes du Roi en file à vitesse ×2 (mission 2)** : à l'essai d'endurance, sans toucher aux cartes, la carte du
    nouveau décret passe après celle du jugement et n'arrive qu'au mois 3 (la carte du jugement lit jusqu'à 16 s ; un
    mois dure 15 s en ×1, 7,5 s en ×2 : décret vers le mois 2 en ×1, le mois 3 en ×2). Le décret est dans le panneau dès le
    mois 1. Pistes, si les testeurs s'en plaignent : raccourcir la carte du jugement quand une autre attend, ou
    réunir jugement et nouveau décret sur une même carte.
38. **Audit des outils (2026-11-24, détail : `AUDIT_OUTILS.md`)** — à trier par Max :
    - **[Important] Fluidité carte pleine** : 1 912 cases bâties → chaque action fige ≈ 75 ms, le mois étalé donne
      3 images de 52 à 61 ms. Piste n°1 : la couverture des services (`ReglesRayons.couverture_de_la_ville`) est
      recalculée 7 fois sans mémoire (touche `sim/`, à décider).
    - **[Important] Outils de mesure cassés** : `outils/mesure_perf.gd:121` attend le calque `_sol`, disparu avec le
      sol en carreaux ; `mesure_a_coups`, `mesure_detail`, `mesure_detail_des_coups`, `mesure_sim` en héritent.
    - **[Important] Export** : ajouter `addons/godot_ai/*` aux exclusions des préréglages Windows et Android.
    - [Moyen] Métadonnées de l'exe « Jeu romain » / « City-builder romain », icône Godot (`modify_resources=false`),
      pas de numéro de version.
    - [Moyen] « Mécontentement » coupé en « Mécontenteme » à 1280 × 720 (barre du haut).
    - [Moyen] Garde-fou non testé : pénalité de décret sur trésor négatif (`sim/regles_decrets.gd:133`).
    - [Mineur] Seuil « 2 services » écrit deux fois (affichage et données du décret) ; `test_architecture` ne
      vérifie pas l'absence de règle dans `game/` ; `couleur_profonde` inutilisé (fleuve) ; lucioles redémarrées
      quand la lumière change ; deux tweens sur la même carte d'annonce ; « deniers » dans `verifier_sauvegarde`.
39. **Retour écrit d'un testeur (2026-11-24)** — traité le même jour : décor figé en pause, vent −14 dB, musique
    +3 dB ; tuto à plan imposé (cases qui brillent, rien d'autre ne se pose, plus de « Passer l'étape », liste « ce qui
    manque » en direct, chemin expliqué) ; anciens mots retirés de l'aide et du message « Pas assez d'or ». Reste à
    faire tester ; le dosage du son n'a pas été écouté.

## Session « jouable » (2026-11-26) — relevé par la revue de code, non corrigé
40. ~~**« Retour » garde l'or des premiers pas**~~ (corrigé le jour même : « Retour » décoche le pas et reprend son or) (`REGLES.md` 21.7) : poser potager, grenier et marché (+100 or), puis
    « Retour » : la pose est remboursée, l'or du premier pas reste (200 or au plus, une fois par partie). Piste : compter
    l'or du premier pas dans l'action à défaire.
41. **La grâce du Roi peut se provoquer exprès** (21.3) : vider le trésor en décembre (un étage du Colosse) juste avant la
    taxe la fait effacer en entier. À décider par Max ; piste : ne gracier que ce qui dépasse le trésor du mois précédent.
42. **Mémoire de la couverture** (`ReglesRayons`, G10) : la copie rendue partage ses tableaux de cases avec la mémoire.
    Aucun appel ne les modifie aujourd'hui ; ne jamais modifier en place un tableau rendu par `couverture_de_la_ville`.
43. ~~**L'Aide montre les chiffres de « Normal »**~~ (28/11 : elle le dit maintenant, pour la taxe et pour les prix du
    Colosse ; montrer ceux de la partie en cours demanderait de passer la difficulté à l'Aide).
44. **Fluidité (G10)** : la pose est réglée (28 ms, étalée sur sept images). Reste **le passage d'un mois** : ~47 ms
    sur carte pleine, presque tout dans la simulation (`mesure_sim.gd` : imprévus 13 ms dont maladie 6, évolution des
    maisons 7,5, colère, quartiers…). Toute optimisation doit garder des parties identiques (comparer avec
    `--sans-memoire` ou deux runs du joueur automatique).
45. **« Garder de l'or » et « Plus d'habitants » restent tenus sans effort par l'expert riche** (G7) : à revoir avec les
    retours humains.
46. **Premières minutes (session « jouable », 28/11)** : un chemin tout neuf se voit mal sur la lande sombre, surtout en
    vue large et en 1280 × 720 (traits fins presque noirs ; capture `docs/jouable/premieres_minutes_2/`). Piste :
    éclaircir le dessin du chemin dans le shader du sol (`shader_du_sol.gd`, couleurs du sable et des joints). Essai
    du 28/11 : donner de la lumière à un chemin vide (`LUMIERE_D_UN_CHEMIN_VIDE` 0 → 0,6) ne change rien à l'écran ;
    c'est le pavé lui-même qui est sombre la nuit. Annulé.
47. **Cartes à numéro : le joueur lent y souffre plus (session « jouable », 28/11)**. Le joueur automatique suit un plan
    de ville dessiné pour la carte classique ; `--carte N --symetrie S` le retourne ou le tourne (8 façons) pour suivre
    la rivière (deviner la bonne d'après la carte se trompe : il faut l'essayer). Avec la bonne symétrie, l'expert joue
    les cartes 7, 42 et 1234 comme la classique (5 000 habitants vers l'an 4, 5 à 6 étages). Le joueur lent, lui, reste
    sous 10 000 habitants 7 fois sur 9 et finit en dette sur la carte 7 (−29 000 à −37 000) ; sur la classique : 1 fois
    sur 10, jamais en dette (`docs/mesures/carte*_*.txt`). À vérifier en jouant à la main une carte à numéro en Normal :
    si c'est vrai, conseiller la carte classique ou le mode Doux au débutant. En **Doux**, le joueur lent réussit ces
    trois cartes 9 fois sur 9 (carte remplie, 5 ou 6 étages ; `carte*_lent_doux.txt`) : le filet tient.
    Analyse (carte 7) : la ville du joueur lent grandit moins vite (5 470 habitants à l'an 6 contre ~10 000 sur la
    classique) ; la taxe des ans 5 à 10 vide alors le trésor (grâce à l'an 7, dette à l'an 8, puis colère et refus de
    l'impôt). Cause probable : le plan retourné perd 17 % de ses cases sur l'eau et la roche (1 028 sur 1 230), donc
    moins de maisons pour les mêmes services. Indice : plus le plan garde de cases, mieux le joueur lent s'en sort
    (carte 1234 : 92 %, 3 villes sur 3 passent 5 000 ; carte 42 : 86 %, 2 sur 3 ; carte 7 : 84 %, dette). Ce serait le
    plan, pas la carte : à confirmer en jouant à la main.
48. **Rebonds des maisons coûteux (session « jouable », 28/11)** : quand des maisons montent de niveau (après un mois,
    une pose), elles rebondissent et le calque des bâtiments est redessiné à chaque image tant qu'un rebond dure
    (`effets_de_la_carte.gd`, `a_des_batiments_animes`) : sur une carte pleine, ces images prennent ~20 à 60 ms au lieu
    de 4 (`mesure_perf.gd` sans « calme » : 34 redessins en 240 images). Essai du 28/11 : limiter le fondu de lumière à
    20 dessins par seconde ne change rien (ce n'est pas lui). Piste : dessiner les maisons qui rebondissent dans un
    petit calque à part, au-dessus, et ne redessiner que lui.
49. ~~**Milliers dans la barre du haut**~~ (fait le 28/11 : « 287 028 » ; la date et les boutons sont calés à droite, seule
    la jauge de colère rétrécit, ~112 → ~72 px dans le pire cas en 1280 × 720, minimum 60 : elle reste visible).
50. **Capture à 1920 × 1080 : la moitié droite de l'écran est bleue** (vu la nuit 5 avec `outils/capture_hud.gd`, pas
    à 1280 × 720 ni dans les captures de Max). Sans doute un calque de l'outil ou un dessin hors écran ; à vérifier.
51. ~~**Les ruines à reconstruire (nuit 5) ne sont pas sauvegardées**~~ (fait la nuit 5 : ille.ruines, sauvegardées, testées) : elles vivent dans l'affichage (`scene_jeu.gd`,
    `_ruines`). Après un rechargement, l'alerte « à reconstruire » et les losanges rouges disparaissent. Si Max aime
    la mécanique : les garder dans la ville (`sim/`), avec un test de sauvegarde.
52. ~~**Le bouton « Reconstruire » rebâtit tout ou rien~~ (fait la nuit 5 : le plus urgent d'abord) de ce qui est abordable, dans l'ordre de la liste** : avec peu
    d'or, il peut reconstruire un théâtre avant un potager. Piste : nourriture et eau d'abord.
53. ~~**Décidé le 2026-12-01 : nouvelles terres**~~ (fait le 2026-12-01, branche `nouvelles-terres`, `REGLES.md` 23). Fin de partie : la carte est pleine (24 060 habitants) dès l'an 5-6 pour un bon joueur ; l'or s'entasse. Choix à faire par Max : nouvelles terres, niveau de maison en plus, ou partie plus courte (docs/NUIT_5_RAPPORT.md).
54. ~~Les grands nombres~~ (fait le 2026-12-01) (« 93 910 ») peuvent être coupés en fin de ligne (parchemin) : Aide._milliers met une espace normale. Piste : espace insécable, et mettre à jour les tests qui comparent ces textes.
55. **À surveiller (2026-12-01)** : sur une capture automatique en 1280 × 720, un grand triangle rouge a couvert la moitié droite de l'écran pendant un instant (colère à 97, révolte) ; pas reproduit à la capture suivante. Sur l'ancienne branche, une capture a montré un écran tout blanc : un éclair de l'orage (`meteo.gd`, `horizon.gd`) pris au mauvais moment. Si Max voit un flash rouge en jouant, chercher du côté des effets de révolte ou d'incendie.
56. Nouvelles terres : la caprice « Plus d'habitants » et l'ordre « Grande ville » s'arrêtent à l'an 6 parce que la carte était pleine ; avec les terres achetées, on pourrait les prolonger (à décider après une partie).
57. Nouvelles terres : le joueur automatique lent achète sa 1re terre tard (an 8 à 10) car il garde son or pour la taxe du Roi ; si Max trouve aussi la 1re terre trop chère, la baisser (15 000 → 10 000).
58. Sceau de Polydegmon (2026-12-01) : seul le grand parchemin utilise les nouvelles images. La petite carte d'annonce (`proclamation.gd`) et la frise des médailles (`frise_des_sceaux.gd`) dessinent encore l'ancien petit sceau à couronne ; le nom « Polydegmon » n'apparaît nulle part dans les textes (aide, tutoriel). À décider : les reprendre ou non.
59. Sceau de Polydegmon : l'image vient de l'aperçu 1024 px de Scenario (le téléchargement de l'original a été bloqué). Si on veut plus de netteté, Max télécharge l'original (`asset_hHWYp7MAodCzpBUVWHXhuvDS`) et on refait les trois variantes (`godot/assets/roi/`). Même chose pour la signature (`asset_hhnfXaTUQnRfYN5c6vHtGGpu`).
