# Messages Discord prêts à copier

Règles pour que les réponses soient « vraies » : un message **privé** par testeur, un **code différent** (P1, P2, P3), pas un mot sur le jeu ni sur ce qu'on cherche, personne ne sait qui d'autre participe.

## 1. Avant d'envoyer le zip (écarter ceux qui ont déjà vu le jeu)

> Salut ! Tu aurais 5 minutes pour un petit test visuel sur ordinateur ? Rien à préparer, il n'y a pas de bonne ou de mauvaise réponse. Une seule condition : tu n'as jamais vu d'images de mon projet de jeu (captures, vidéos…). C'est le cas ?

→ S'il répond **non** (il en a vu) : on ne l'envoie pas, il fausserait le test. Le remercier et en prendre un autre.

## 2. L'envoi (joindre **le même zip à tout le monde**, un code par personne)

Quel zip : **`test_visuel_neutre.zip`** (recommandé, voir `test_5_secondes/AUDIT_BIAIS.md` §1) ou `test_visuel.zip` (image floue, version d'origine). **Ne jamais mélanger les deux** entre testeurs : les résultats ne se comparent pas.

> Merci ! Voilà le test (dans le zip) :
> 1. Dézippe **tout** le dossier (clic droit → Extraire tout).
> 2. Double-clique sur `ouvrir_test_testeur.html` (Chrome ou Edge), puis appuie sur **F11**.
> 3. Ton code : **P1**
> 4. Suis les consignes à l'écran. Ça prend 5 minutes, et **une seule fois** : ne recharge pas la page.
> 5. À la fin, un fichier `resultats_P1.json` se télécharge. Renvoie-le-moi **ici, en message privé**.
>
> Et surtout : ne cherche rien à l'avance, et ne parle pas du test aux autres avant qu'on ait tous fini. Je t'expliquerai tout après. Merci beaucoup !

(Remplacer P1 par P2, P3 ; le nom du fichier suit le code.)

## 3. Si le fichier n'arrive pas après 24 h

> Coucou ! Tu as pu faire le petit test ? Si tu bloques sur un truc technique, dis-moi ce qui s'affiche, mais ne le refais pas si tu l'as déjà commencé.

## 4. Quand le fichier arrive

> Reçu, merci ! Je te dis tout à la fin, quand les autres auront fini. Garde ça pour toi d'ici là. 🙏

## 5. Si un testeur dit « ça a planté » ou « j'ai rechargé la page »

- Ne **pas** lui faire refaire le test : il a déjà vu l'image (ou une partie). Lui demander s'il a vu l'image en entier.
- Récupérer le fichier que la page lui propose (bouton « Télécharger mon fichier ») : il sera marqué *incomplet* et exclu du verdict.
- Prendre **un autre testeur**, avec un **nouveau code** (P4…).
- Rappel : le verdict est défini pour **exactement 3 participants complets**.

## 6. Après les trois résultats

Mettre les trois fichiers dans un même dossier, puis :

```bash
python experimentation_visuelle/outils/rapport_test5s.py <le dossier>
```

Le dossier `rapport_test5s/` contient `rapport.md` (verdict, marques de chacun sur l'image, réponses libres) et les images des marques.
