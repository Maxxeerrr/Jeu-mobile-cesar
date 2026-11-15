# Messages d'envoi du test v5 (à copier) — NON ENVOYÉS, en attente du feu vert de Max

Un message **privé** par testeur, un **code différent** (**P7, P8, P9**), le même zip pour tous : `test_visuel_v5.zip`
(SHA-256 `a367e20e08b2186724a05be3798f1765bbec27507e427cb6ac47acac34f0fc18`, 4 fichiers). Ne rien dire du jeu, de ce qu'on
cherche ni de ce qu'on attend. Ne jamais mélanger avec les zips v3 / v4 : les résultats ne se comparent pas.

## 0. À exclure absolument

**Toute personne qui a déjà vu une image d'un test précédent** (v1 à v4 : captures, zips `test_visuel*.zip`, image de la
statue, vidéos du projet) est **exclue**, même si elle n'a pas fini le test. **L'envoi de la v4 n'est pas tracé dans le
dépôt** (aucun fichier `resultats_P*`, aucun suivi d'envoi) : ne pas supposer qu'elle n'a pas eu lieu ; demander à chaque
personne, et en cas de doute, ne pas l'envoyer. P1 et P2 ont vu l'image v3 : exclus. Les codes P1 à P6 ne sont jamais réutilisés.

## 1. Avant d'envoyer le zip

> Salut ! Tu aurais 5 minutes pour un petit test visuel sur ordinateur ? Rien à préparer, il n'y a pas de bonne ou de mauvaise réponse. Une seule condition : tu n'as jamais vu d'images de mon projet de jeu ni participé à un test précédent de ma part (captures, vidéos, un petit test visuel…). C'est le cas ?

→ Si la réponse est **non**, ou **« je ne sais plus »** : ne pas l'envoyer, remercier, en prendre une autre.

## 2. L'envoi (zip joint ; remplacer P7 par P8, P9)

> Merci ! Voilà le test (dans le zip) :
> 1. Dézippe **tout** le dossier (clic droit → Extraire tout).
> 2. Double-clique sur `ouvrir_test_testeur.html` (Chrome ou Edge, sur ordinateur), puis appuie sur **F11**.
> 3. Ton code : **P7**
> 4. Suis les consignes à l'écran. Ça prend 5 minutes, et **une seule fois** : ne recharge pas la page.
> 5. À la fin, un fichier `resultats_P7.json` se télécharge. Renvoie-le-moi **ici, en message privé**.
>
> Et surtout : ne cherche rien à l'avance, et ne parle pas du test aux autres avant qu'on ait tous fini. Je t'expliquerai tout après. Merci beaucoup !

## 3. Relance après 24 h sans fichier

> Coucou ! Tu as pu faire le petit test ? Si tu bloques sur un truc technique, dis-moi ce qui s'affiche, mais ne le refais pas si tu l'as déjà commencé.

## 4. À la réception

Mettre chaque fichier dans un dossier à part (jamais celui de la v3 ni de la v4), puis :
`python -I experimentation_visuelle/outils/depouiller_test5s.py <dossier>` et `rapport_test5s.py <dossier> <sortie>`.
Ne pas ouvrir la clé avant les trois passages. Expliquer le sujet aux testeurs seulement après.
