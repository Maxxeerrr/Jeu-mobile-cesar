# Test des 5 secondes : protocole (critère C2 de la porte G0)

**But** : savoir si une personne qui n'a jamais vu le jeu repère, en 5 secondes, ce qui est important, ce qui vit et ce qui va mal.
**Rien n'a été testé** : ce dossier est un protocole prêt à l'emploi. Les résultats viendront de toi et de tes trois participants.

## Matériel
- `lancer_le_test.html` (à ouvrir dans un navigateur, plein écran, F11) et `image_du_test.png` (même dossier). Un écran 1080 p, luminosité normale.
- `cle_de_correction.json` : **ne pas l'ouvrir devant les participants, ne pas la consulter avant la fin des trois passages.**
- Trois personnes qui n'ont **jamais vu** Asphodèle ni ses captures, ne savent pas qu'on le teste, ne sont pas dans le projet.

## Règles
1. **Passage individuel**, dans une pièce calme ; les participants ne se parlent pas entre les passages et ne voient pas les réponses des autres.
2. **Aucune explication préalable** : ni le nom du jeu, ni « c'est un jeu », ni « une ville », ni ce qu'on cherche. Texte à lire **tel quel** : « Je vais vous montrer une image pendant 5 secondes. Regardez-la, puis je vous poserai quelques questions. Il n'y a pas de bonne ou de mauvaise réponse. »
3. L'examinateur **ne commente pas**, ne réagit pas, ne confirme ni n'infirme. Il lit les questions mot pour mot (la page les affiche).
4. Si le participant demande « c'est quoi ? », répondre : « Je vous le dirai à la fin. » Après les trois passages seulement, tu peux expliquer.
5. Aucune réponse n'est corrigée ni reformulée. Les réponses libres sont recopiées **mot pour mot**.

## Déroulé (la page fait tout, ~3 minutes)
1. Saisir le code (P1, P2, P3), cliquer **Lancer** : l'image s'affiche 5 secondes puis disparaît (la durée réelle est enregistrée).
2. **Q0 (libre)** : « Dites-moi en quelques mots ce que vous avez vu. » : recopier.
3. **Q1** : « Montrez-moi ce qui est le plus important dans cette image. »
4. **Q2** : « Montrez-moi l'endroit qui vous paraît le plus vivant, le plus animé. »
5. **Q3** : « Montrez-moi l'endroit qui vous paraît le plus abandonné ou le plus menacé. »
   Pour Q1 à Q3, l'image réapparaît **floutée** avec une grille (A1 à H4) : le participant montre du doigt, l'examinateur clique la case désignée. Le flou évite qu'il réanalyse les détails : il situe seulement ce qu'il a retenu.
6. En fin de passage, noter librement sur la feuille papier ce qu'il dit spontanément (surprises, hésitations, « une église ? », « un jeu ? »).

## Dépouillement (objectif, sans interprétation)
- Exporter (bouton **Exporter**), puis : `python outils/depouiller_test5s.py resultats_test_5s.json`.
- Une réponse est **juste** si la case désignée est dans la zone de la clé : **Q1** : case du Colosse ; **Q2** : case « vie » (au moins 60 % des habitations tièdes ou allumées) ; **Q3** : case « mal » (au moins 60 % froides ou éteintes). Les zones sont calculées par le prototype à partir de l'état de chaque habitation, pas choisies à l'œil.
- **Verdict C2 : réussi** si **au moins 2 participants sur 3** obtiennent 3/3. Sinon **échoué**. Moins de 3 participants : **incomplet**.
- À donner aussi, sans les mêler au verdict : le score par question (x/3), les réponses libres Q0 classées à la main en une catégorie (église, ville, cimetière, jeu, autre), la durée réelle des 5 s.

## Limites assumées
- Trois personnes ne donnent pas une statistique, seulement un signal. Un 3/3 ou un 0/3 est fiable, un 2/3 est ambigu : dans ce cas, en ajouter trois.
- Le flou de la phase de pointage joue sur la précision, pas sur la reconnaissance. La grille 8 × 4 est grossière à dessein.
- Une seule image : le résultat ne vaut que pour cette vue large.
