# REPRISE — où on en est, et ce que j'attends de toi

> Fichier à lire en premier quand on reprend le projet.
> Dernière mise à jour : fin de la session 9, après relecture du code.

## 🔸 On est arrivés au CHECKPOINT FUN n°1 — c'est à toi de jouer

**Je me suis arrêté là exprès.** Ta ROADMAP dit que ce checkpoint n'est pas une
session de code : c'est toi qui joues et qui tranches, et la ligne « Décision »
doit être remplie **avant** qu'on lance la session 10.

Ce qu'il faut faire :

1. `npm install` puis `npm run dev`, et ouvre l'adresse **Network** sur ton téléphone.
2. **20 minutes chrono**, sans toucher au code.
3. Réponds par écrit, oui ou non :
   1. Quand le chrono a sonné, j'avais envie de continuer.
   2. J'ai fait de vrais choix, pas juste rempli des cases.
   3. J'ai ressenti un petit plaisir quand une maison est montée d'un niveau.
   4. J'ai eu au moins un moment de tension (argent qui manque, blé qui s'épuise).
4. **3 ou 4 oui → on passe à la S10.** **2 oui → session d'ajustement**
   (`REGLES.md` et `src/data/` uniquement). **0 ou 1 oui → on s'arrête et on
   revoit le concept.**

Écris ta réponse dans `ROADMAP.md`, à la ligne « Décision ».

✅ Le jeu démarre bien sur une **carte vide**, 3 000 deniers, an 1 mois 1 :
c'est une vraie nouvelle partie. J'ai retiré la ville de test préremplie de
la session 7, qui aurait faussé la mesure.

Pour t'en sortir sans aide : commence par une **route**, pose des **maisons**
qui la touchent, puis un **puits** ; ajoute une **ferme**, un **grenier** et un
**marché** pour la nourriture. Le temple et le théâtre servent aux villas.
Attention : sans grenier, le blé récolté est perdu.

---

## Où on en est

| Session | État |
| --- | --- |
| S0 — Règles du jeu | ✅ terminée |
| S1 — Installation | ✅ |
| S2 — Grille et terrain | ✅ |
| S3 — Construire, détruire, trésor | ✅ |
| S4 — Rayons d'influence | ✅ |
| S5 — Évolution des maisons | ✅ |
| S6 — Temps, impôts, blé | ✅ |
| S7 — Affichage et temps qui passe | ✅ |
| S8 — Caméra | ✅ |
| S9 — Construction au doigt | ✅ |
| 🔸 **CHECKPOINT FUN n°1** | ⏸️ **bloqué : en attente de ta décision** |
| S10 — Interface | ✅ faite (lancée avant la décision du checkpoint, à la demande de Max) |

151 tests passent. Le jeu tourne sur PC, téléphone et tablette.

---

## Décisions prises en autonomie — **toutes validées par Max**

Relues et acceptées telles quelles. Elles font désormais foi.
Une seule mérite d'être regardée pendant la partie : **toute la ville mange**,
même les maisons hors de portée d'un marché.

### Règles du jeu (écrites dans `REGLES.md`)

| Décision | Ce que j'ai choisi | Pourquoi |
| --- | --- | --- |
| Conditions entre niveaux | **Cumulatives** : une villa doit garder l'eau, la nourriture **et** la route | Sinon une villa survivrait sans eau, ce qui n'a pas de sens |
| Contact avec une route | **Les 4 côtés seulement**, pas la diagonale | Un coin qui se touche n'est pas une rue |
| Population d'une maison | **Égale à sa capacité** (tente 5, maison 12, villa 25) | `REGLES.md` ne décrit aucune arrivée progressive d'habitants |
| Montée de niveau | **Un seul niveau à la fois**, 2 mois par palier | `REGLES.md` dit « monter d'un niveau » |
| Descente | **Directement au niveau tenable**, même de plusieurs crans | Cohérent avec « descente immédiate » |
| Consommation de blé | **Arrondie au supérieur** (25 habitants → 3 unités) | On ne coupe pas une unité en deux |
| Qui mange | **Toute la ville**, pas seulement les maisons desservies | `REGLES.md` donne un chiffre global |
| Capacité de stockage | **400 par grenier construit** ; sans grenier, le blé produit est perdu | Donne un vrai rôle au grenier |
| Ordre d'un mois | production → repas → impôts → évolution → date | Le blé d'après le repas décide si les marchés nourrissent |

### Choix d'interface et de code

| Décision | Ce que j'ai choisi |
| --- | --- |
| Défaire | Les **50 dernières actions**, en remontant. La ville de départ n'est pas défaisable |
| Zoom | Minimum = carte entière visible ; maximum = 2,5 (case de 60 px) |
| Limites de carte | Calculées à la main : Phaser collait la carte dans un coin |
| Lettres sur les carrés | E eau · M marché · T temple · D théâtre · F ferme · G grenier · 1·2·3 niveau d'habitation |
| Barre de boutons | La caméra s'arrête au-dessus : la carte ne passe jamais sous les boutons |

### Fusion avec la session parallèle (PR #3)

Une autre session avait codé S4 à S6 de son côté, et elle a été fusionnée
dans `main`. Les deux versions ont été réconciliées : le code de cette branche
est gardé (tout S7 à S9 repose dessus), et **tes décisions validées là-bas ont
été reprises** :

- **Le blé meurt avec son grenier** : démolir un grenier détruit le blé qu'il
  gardait ; la ville ne garde que ce que ses greniers restants contiennent.
- **Les marchés distribuent juste après la récolte**, avant le repas : la
  ville qui mange sa dernière unité ce mois-ci a quand même été nourrie ;
  la famine ne frappe que le mois suivant.
- Les graphismes de la session 13 seront **générés avec PixelLab**.

Un seul point se contredisait : l'autre session comptait une route posée **en
diagonale** comme touchant la parcelle ; ici, tu as validé **les quatre côtés
seulement**. C'est ta validation qui a été gardée — dis-le si c'est l'inverse.

En fusionnant, j'ai trouvé et corrigé un défaut de « ↩ Retour » : défaire une
action après plusieurs mois remettait le trésor à son ancienne valeur, ce qui
**effaçait tous les impôts gagnés entre-temps**. Il rend maintenant seulement
le prix du bâtiment.

### Questions encore ouvertes

1. **Les évènements aléatoires.** Rangés dans `TODO.md`, hors V1. À rediscuter
   maintenant, justement, si le checkpoint te donne envie de plus de tension.
2. **Phaser 4 ou 3 ?** On est en 4. Sans effet sur `src/sim/`.
3. **Un outil de mise en forme du code ?** Il n'y a ni ESLint ni Prettier. Ce
   sont deux dépendances npm en plus, je ne les ai donc pas ajoutées sans ton
   accord. Utile quand le projet grossit ; pas indispensable aujourd'hui.

### Défauts que j'ai trouvés en relisant mon propre code, et corrigés

- Un toucher sur un bouton grisé traversait le bouton et allait viser une case
  cachée derrière lui.
- « Valider » se fiait au verdict calculé à l'affichage de l'aperçu, qu'un mois
  écoulé pouvait avoir rendu faux.
- Replacer un bouton lors d'un changement de taille d'écran le réactivait, même
  caché.
- Les limites de caméra de Phaser collaient la carte dans le coin haut-gauche.
- La barre de boutons cachait les dernières rangées de la carte, qu'on ne
  pouvait donc pas bâtir.

---

## Ce qui garde l'architecture propre

`src/architecture.test.ts` tourne à chaque `npm test` et fait échouer la suite si :

- un fichier de `src/sim/` ou `src/data/` importe Phaser ;
- `src/sim/` ou `src/data/` va chercher quelque chose dans `src/game/` ;
- `src/data/` dépend d'autre chose que de lui-même ;
- un fichier de `src/sim/` n'a pas son fichier de tests ;
- du code du jeu importe les aides de test.

En plus, chaque règle importante a été éprouvée en **cassant volontairement le
code** pour vérifier que les tests sonnent : inversion de x et y, oubli du
débit du trésor, mesure en losange, délai de montée ignoré, descente
supprimée, grenier sans limite, année qui ne change pas.
