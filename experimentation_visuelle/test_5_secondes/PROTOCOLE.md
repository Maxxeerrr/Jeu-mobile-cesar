# Test des 5 secondes : protocole C2, version 3 (prêt pour les trois participants)

**But** : savoir si une personne qui n'a jamais vu le jeu repère, en 5 secondes, ce qui est important, le quartier le plus actif et le quartier délaissé.
**Rien n'a encore été testé avec des humains.** La version 3 corrige les deux défauts relevés à l'essai du propriétaire (question d'ouverture trop vague ; une seule case possible alors que la statue en couvre plusieurs). Le critère de réussite est **inchangé**.

## Ce qui a changé en version 3 (la version 2 est dans `archives/`)
| Point | Version 3 |
|---|---|
| Question d'ouverture | Remplacée par deux questions libres, posées **avant** tout pointage : Q0 « En une phrase : qu'est-ce que c'était, d'après vous ? » (identification) et Q0b « Dites tout ce dont vous vous souvenez… dans l'ordre où cela vous est revenu » (souvenirs et ordre) |
| Q1 | « **Ce qui a attiré votre regard en premier** » remplace « le plus important » (notion vague, qui demandait un jugement) : on mesure ce que l'œil a vraiment saisi |
| Q2, Q3 | « **Parmi les endroits construits**, où y a-t-il le plus de vie ? / lesquels paraissent les plus délaissés, abandonnés ? » : la lande vide n'est plus une réponse naturelle, et le mot « quartier » (que le participant ne connaît pas) disparaît |
| Réponse | **Pointage libre, plusieurs endroits possibles (1 à 4 marques)** : plus de grille visible ni de case unique. L'examinateur clique l'endroit exact montré ; chaque marque est enregistrée en pixels de l'image |
| Notation | Q1 se note **au pixel** (zone de la statue élargie de 40 px, car elle chevauche D2 et E2) ; Q2 et Q3 par case de la grille 8 × 4 (invisible pour le participant). **Juste = au moins la moitié des marques sont justes** : on ne peut pas tout cocher pour gagner |
| Hasard | Simulé (200 000 tirages) : Q1 2,1 %, Q2 8,5 %, Q3 40,3 %, les trois 0,08 % |
| Critère de réussite | **Inchangé** : au moins 2 participants sur 3 obtiennent 3/3, réponses « juste » seulement |

## Matériel et préparation (avant de faire venir quiconque)
1. Ordinateur avec écran **1920 × 1080**, navigateur **Chrome ou Edge**, luminosité à 80 % au moins, pas de filtre de lumière bleue, pièce peu éclairée (l'image est sombre).
2. Ouvrir `test_5_secondes/lancer_le_test.html` (double-clic) puis **F11** (plein écran).
3. Lire la ligne grise de l'écran d'accueil, qui doit dire : **Stockage : navigateur**, **Image : 1920×1061**, **Plein écran : oui**. Si « Stockage : mémoire » apparaît, le test reste possible (fichier téléchargé après chaque participant) ; si l'image est introuvable, ne pas continuer.
4. **Essai à vide** : faire un passage complet avec le code `ESSAI`, cliquer **Exporter**, vérifier qu'un fichier `resultats_test_5s.json` arrive dans Téléchargements. Les codes commençant par `ESSAI` sont **ignorés** par le dépouillement : il n'y a rien à effacer. (Pour repartir d'un stockage vierge, une fenêtre de navigation privée neuve convient : la page passera alors en mode « mémoire » avec téléchargement d'un fichier après chaque participant, ce qui est accepté.)
5. Ne pas ouvrir `cle_de_correction.json` avant la fin des trois passages.
6. Trois personnes qui n'ont **jamais vu** Asphodèle ni ses captures, ne savent pas ce qu'on teste, ne sont pas dans le projet, et ne se parlent pas entre les passages.

## Déroulé exact pour chaque participant (environ 4 minutes)
Le participant s'assoit **après** que l'examinateur a réglé l'écran (l'écran d'accueil est réservé à l'examinateur).

1. **Phrase d'introduction, lue telle quelle** : « Je vais vous montrer une image pendant 5 secondes. Regardez-la, puis je vous poserai quelques questions. Il n'y a pas de bonne ou de mauvaise réponse. »
2. Demander : « Prêt ? » Saisir le code (P1, P2 ou P3), cliquer **Lancer**. L'image apparaît 5 secondes puis disparaît d'elle-même. **Ne rien dire pendant l'image.**
3. **Q0 (libre)** : « En une phrase : qu'est-ce que c'était, d'après vous ? » Recopier **mot pour mot**, cliquer **Noter et continuer**.
4. **Q0b (libre)** : « Dites tout ce dont vous vous souvenez : ce que vous avez remarqué, dans l'ordre où cela vous est revenu. » Recopier mot pour mot, **dans l'ordre** dit.
5. **Q1** : « Montrez-moi ce qui a attiré votre regard en premier. Si c'était à plusieurs endroits, montrez-les tous. »
6. **Q2** : « Parmi les endroits construits, montrez-moi où vous avez l'impression qu'il y a le plus de vie. Vous pouvez montrer plusieurs endroits. »
7. **Q3** : « Parmi les endroits construits, montrez-moi ceux qui vous paraissent les plus délaissés, abandonnés. Vous pouvez montrer plusieurs endroits. »
   Pour Q1 à Q3, l'image réapparaît **floutée, sans grille** : le participant **montre du doigt** (1 à 4 endroits), l'examinateur clique **l'endroit exact** (une marque numérotée apparaît), puis **Valider**. Une erreur de clic : **Annuler la dernière marque** ou **Tout effacer**. Si le doigt est imprécis : « Pouvez-vous montrer plus précisément ? » Si le participant hésite ou ne sait pas : **Ne sait pas** (compte faux).
8. L'examinateur lit sur l'écran final la durée d'image mesurée (doit être « dans la tolérance »). Si elle est hors tolérance, **le noter** (le passage reste enregistré, signalé au dépouillement).
9. Noter à la main (feuille papier) ce que dit spontanément le participant après le test, **avant toute explication**.
10. **Exporter** (bouton) à la fin de chaque participant, pour avoir un fichier par passage en plus du stockage du navigateur.
11. Cliquer **Participant suivant**.

### Règles
- **Aucune explication préalable** : ni le nom du jeu, ni « c'est un jeu » ni « une ville ». Si le participant demande « c'est quoi ? » : « Je vous le dirai à la fin. » Les explications ne viennent qu'après les trois passages.
- L'examinateur ne commente ni ne confirme ni n'infirme, lit les questions mot pour mot, ne reformule pas.
- **Un participant ne repasse jamais** : si un passage est interrompu (page rechargée, fermée, erreur), il est enregistré comme « incomplet », exclu du verdict, et remplacé par **une autre personne** avec un **nouveau code**. Un code déjà utilisé est refusé par la page.
- Ne pas fermer ni recharger la page entre deux participants sans nécessité ; si nécessaire, le faire **entre** deux passages, jamais pendant.

## Dépouillement (objectif, sans interprétation)
1. Après les trois passages : exporter, puis `python outils/depouiller_test5s.py resultats_test_5s.json`.
2. Le script recalcule les sommes de contrôle, exclut les passages incomplets, applique la clé et signale les anomalies (durée hors tolérance, page pas en plein écran, image réduite, code en double).
3. **Réussite (inchangée) : au moins 2 participants sur 3 obtiennent 3/3**, avec les réponses « juste » seulement. Moins de 3 participants complets : « incomplet ». Les réponses « défendable » sont relevées à part et **ne comptent pas** ; les compter serait modifier le critère, ce qui demande ton accord.
4. À donner en plus, sans les mêler au verdict : le score par question (x/3), les réponses libres Q0 classées à la main (église, ville, cimetière, château, statue ou roi, jeu, nuit ou brume, autre), les remarques spontanées, la durée d'image réelle de chaque passage.

## Clé de correction (résumé ; complète dans `cle_de_correction.json`)
Une question est **juste** si au moins la moitié des marques sont justes (1 sur 1, 1 sur 2, 2 sur 3, 2 sur 4 ; **pas** 1 sur 3). Elle est « défendable » (relevée, non comptée) si au moins la moitié des marques sont justes ou défendables. Sinon faux.
| Question | Marque juste | Défendable (non comptée) |
|---|---|---|
| Q1 (premier regard) | dans la zone de la statue (boîte élargie de 40 px, donc D2/E2) | aucune |
| Q2 (le plus de vie) | cases E3, F2, F3 | E2 |
| Q3 (le plus délaissé) | cases B2, B3, C2, C3, D1, D3, D4, E1, E4, G2, G3 | D2 ; les 16 cases de lande presque vide |

Chance de réussir au hasard (simulation) : Q1 2,1 %, Q2 8,5 %, Q3 40,3 % ; les trois à la fois : 0,08 %.

## Limites assumées
- Trois personnes ne donnent pas une statistique, seulement un signal : 3/3 pour tous ou 0/3 pour tous est fiable, 2/3 est ambigu.
- Une seule image, une seule vue large.
- Q3 reste facile au hasard (40 %) car 11 cases sur 32 sont justes : ce sont Q1 et Q2 qui rendent le test sélectif.
- Clé vérifiée (voir `AUDIT_CLE.md`) : recalculée dans les vrais pixels de l'image, elle est identique ; décaler la grille de 20 px ne change aucune case. Q3 est peu sélective (70 à 80 % de réussite au hasard pour quelqu'un qui pointe dans la ville) : la sélection repose sur Q1 et Q2.
- La durée est mesurée à une image d'animation près (environ 17 ms à 60 Hz).
- L'image est sombre : le résultat dépend de l'écran.
