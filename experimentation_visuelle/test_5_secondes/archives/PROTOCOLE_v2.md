# Test des 5 secondes : protocole C2, version 2 (prêt pour les trois participants)

**But** : savoir si une personne qui n'a jamais vu le jeu repère, en 5 secondes, ce qui est important, le quartier le plus actif et le quartier délaissé.
**Rien n'a encore été testé avec des humains.** Cette version corrige la page, la clé et le dépouillement ; le critère de réussite est **inchangé**.

## Ce qui a changé depuis la version 1
| Point | Version 2 |
|---|---|
| Image | **Configuration Ax** (`image_du_test.png`, 1920 × 1061). L'ancienne est sauvegardée dans `archives/image_du_test_ancienne_config.png` |
| Chronomètre | Part de la **première image réellement affichée** (image préchargée et décodée avant le passage ; deux images d'animation attendues). Durée réelle enregistrée et contrôlée (tolérance 4,85 à 5,15 s, signalée seulement) |
| Sauvegarde | Après **chaque réponse** (brouillon), relecture de contrôle, somme de contrôle par participant. Un passage interrompu est gardé comme **incomplet** et n'est jamais compté |
| Stockage indisponible | La page le détecte et le dit à l'examinateur ; les résultats restent en mémoire, **un fichier est téléchargé après chaque participant** et le JSON s'affiche pour copie |
| Export | JSON avec réponses brutes (texte exact, chaque clic de case avec son heure), conditions (écran, plein écran, échelle de l'image), intégrité vérifiable |
| Données illisibles | Jamais écrasées : copie conservée sous une autre clé et affichée |
| Questions Q2 et Q3 | Reformulées : « où il y a le plus d'activité », « le plus délaissé » (figées par le propriétaire du projet) |
| Clé | Les 32 cases ont un traitement défini pour chaque question (juste / défendable / faux) ; **seules les réponses « juste » comptent** |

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
3. **Q0 (libre)** : « Dites-moi en quelques mots ce que vous avez vu. » Recopier **mot pour mot** dans la page, cliquer **Noter et continuer**.
4. **Q1** : « Montrez-moi ce qui est le plus important dans cette image. »
5. **Q2** : « Montrez-moi le quartier où vous avez l'impression qu'il y a le plus d'activité. »
6. **Q3** : « Montrez-moi le quartier qui vous paraît le plus délaissé. »
   Pour Q1 à Q3, l'image réapparaît **floutée** avec une grille (A1 à H4) : le participant **montre du doigt**, l'examinateur clique la case désignée puis **Valider la case**, sans suggérer, sans commenter. Si le doigt est entre deux cases : « Laquelle des deux ? » Si le participant hésite ou ne sait pas : bouton **Ne sait pas** (compte faux).
7. L'examinateur lit sur l'écran final la durée d'image mesurée (doit être « dans la tolérance »). Si elle est hors tolérance, **le noter** (le passage reste enregistré, signalé au dépouillement).
8. Noter à la main (feuille papier) ce que dit spontanément le participant après le test, **avant toute explication**.
9. **Exporter** (bouton) à la fin de chaque participant, pour avoir un fichier par passage en plus du stockage du navigateur.
10. Cliquer **Participant suivant**.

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
| Question | Juste | Défendable (non comptée) | Faux |
|---|---|---|---|
| Q1 (le plus important) | D2, E2 (Colosse) | aucune | les 30 autres |
| Q2 (le plus d'activité) | E3, F2, F3 | E2 | les 28 autres |
| Q3 (le plus délaissé) | B2, B3, C2, C3, D1, D3, D4, E1, E4, G2, G3 | D2 ; les 16 cases de lande presque vide : A1, A2, A3, A4, B1, B4, C1, C4, F1, F4, G1, G4, H1, H2, H3, H4 | E2, E3, F2, F3 |

Chance de répondre juste au hasard : Q1 6,3 %, Q2 9,4 %, Q3 34,4 % ; les trois à la fois : 0,2 %.

## Limites assumées
- Trois personnes ne donnent pas une statistique, seulement un signal : 3/3 pour tous ou 0/3 pour tous est fiable, 2/3 est ambigu.
- Une seule image, une seule vue large.
- La durée est mesurée à une image d'animation près (environ 17 ms à 60 Hz).
- L'image est sombre : le résultat dépend de l'écran.
