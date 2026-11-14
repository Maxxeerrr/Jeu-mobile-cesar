# 06b — Autres points utiles à la qualité commerciale

Phase 9 de la mission. Rien n'est modifié : ce sont des constats et des pistes, limités à ce qui
est propre à Asphodèle. Sources : les captures de `captures/interface/` et les fichiers du projet.

## 1. Lisibilité et ergonomie

| Constat (vu sur capture) | Piste |
|---|---|
| Le panneau des objectifs met au même niveau « Âmes 1520/5000 » et « Entretien 70 oboles / mois » | Un seul objectif en grand (demain : le Colosse), le reste replié |
| La barre du haut affiche l'obole, les âmes, les offrandes et le taux d'impôt avec le même poids | Deux tailles : ce qui fait perdre (oboles, offrandes) en grand |
| Une flamme errante s'annonce par une ligne de journal en bas à droite, comme « 15 habitations montent en rang » | Trois niveaux de message, et l'alerte doit montrer **où** (un clic y emmène) |
| La fiche d'une habitation liste ce qui manque avec des croix, sans dire quoi bâtir | Ajouter « il manque : un marché à moins de 5 cases » avec le bouton du bâtiment |
| Quand on pose un service, on voit sa zone ; quand on pose une habitation, on ne voit pas ce qu'elle recevra | Montrer les six cachets (servis ou non) sous le curseur avant la pose |
| En fin de partie, rien ne signale qu'un quartier a baissé de rang | La lumière par zones (plan 1.5) le montre sans texte |

## 2. Expérience de jeu

| Moment | Constat | Piste |
|---|---|---|
| Premier lancement | Un tutoriel existe et se réduit bien. Mais la première image de jeu est un losange vide dans le noir | Commencer avec le site du Colosse visible (socle nu, ruines autour) : le but de la partie est à l'écran dès la première seconde |
| Les objectifs | Présentés comme une liste | Les présenter comme la première lettre du Roi |
| Construire | Bonne animation de pose | Aucune récompense quand un **quartier** est complet : y ajouter un court éclat de lumière |
| Étapes importantes | Une montée en rang = une ligne de journal | Les cinq premières fois, montrer l'habitation qui change, puis se taire |
| Victoire | Une fiche avec cinq chiffres | Une vue de la ville, caméra libre, puis la lettre du Roi |
| Défaite | Une fiche et un conseil (bien) | Garder le conseil, ajouter la lettre de renvoi : c'est là que l'humour du Roi a le plus de place |
| Dix ans de partie | Aucun rappel du chemin parcouru | Une image de la ville par an, montrées à la fin (le jeu sait déjà se capturer) |

## 3. Identité sonore (opportunités seulement)

Le jeu a 14 fichiers de sons, dont une musique et une ambiance. Rien n'est à refaire d'urgence.

| Sujet | Opportunité |
|---|---|
| Le Roi | Il n'a pas de tête, donc pas de voix : un **sceau qui frappe**, une plume qui gratte, un raclement de gorge impossible. Trois sons suffiraient à le rendre présent |
| Le courrier | Un bruit de lettre glissée, toujours le même : le joueur doit le reconnaître les yeux fermés |
| Le Colosse | Une cloche grave par étage, de plus en plus riche ; le silence juste avant |
| Les âmes | Un murmure qui monte avec la population, jamais de voix distinctes |
| La brume | Un souffle sourd hors de la ville, qui s'efface quand on zoome sur un quartier éclairé |
| Construction | Pierre contre pierre plutôt que bois : on bâtit des tombeaux |
| Musique | Aujourd'hui une boucle. Trois humeurs, comme celles du Roi (dicte, s'impatiente, délire) |

Scenario sait produire du son (son historique montre 160 crédits déjà dépensés en sons et musiques sur la période). Je n'ai rien généré.

## 4. Performance (risques, rien n'est modifié)

| Risque | Ce que je sais | Prudence |
|---|---|---|
| Flaques de lumière | Dans le prototype : 850 nœuds en plus, 1,9 ms par image sur une carte graphique puissante | Dans le jeu, les cuire avec le sol (le jeu cuit déjà son sol une fois) |
| Brume en plein écran | Un shader qui lit deux textures par pixel | Peu coûteux, mais à mesurer sur une carte intégrée |
| Images en 512 pixels | 45 bâtiments × 4 variantes × 512² dépasse une texture de 4096 × 4096 | Garder 256 pour le gros des variantes, 512 pour les palais et le Colosse ; **non mesuré** |
| Âmes | 90 dans le prototype, chacune avec sa lueur | Plafond, et aucune en vue large |
| Densité | Le jeu dessine tous ses bâtiments en quelques appels (un atlas) | Ne pas casser cet atlas en ajoutant des images à part |
| Étalonnage | Le jeu relit déjà tout l'écran une fois (`etalonnage.gd`) | Ne pas empiler un second passage plein écran pour la brume : la fondre dans le premier si besoin |

Mesure de référence : 3 ms par image dans le jeu actuel (audit du matin, même PC).
Je n'ai fait **aucune mesure sur un PC modeste**.

## 5. Commercialisation

| Sujet | Constat | Piste |
|---|---|---|
| Ce qu'on reconnaît sur une vignette | Aujourd'hui : rien de propre au jeu à 200 pixels de large | **Le Colosse doré sans tête**, sa couronne qui flotte, sur fond de gravure turquoise. Essaie : réduis `prototype/captures/02_vue_moyenne.png` à la taille d'un timbre, on le reconnaît encore |
| Captures attirantes | Le jeu actuel n'en fournit qu'en vue rapprochée | Le prototype en donne trois types : la ville et son Colosse, le quartier dans la brume, les ruines géantes |
| Bande-annonce | Rien ne « monte » à l'écran aujourd'hui | Le Colosse qui s'élève étage par étage est une bande-annonce toute faite : six plans, une cloche par plan |
| Phrase d'accroche | « Cité du royaume des morts » décrit, ne promet rien | Quelque chose qui porte la satire : on bâtit une statue à un roi qui n'a pas de tête. À écrire avec toi |
| Confusion possible | *The HELL: City Builder of the Dead* et *Sintopia* occupent « l'enfer » ; les jeux romains occupent la boucle | Deux écarts à tenir : **gravure** (pas de peinture sombre) et **administration absurde** (pas d'enfer). La direction B effacerait le premier |
| Étiquette « fait avec une IA » | Risque réel sur Steam | La gravure dissimule mieux les défauts d'IA qu'une peinture ; déclarer l'usage dans la fiche du jeu, comme Steam le demande |
| Titre | « Asphodèle » est noté provisoire dans `STYLE.md` | À décider avant toute page publique |

Je n'ai vérifié aucun de ces points auprès de vrais joueurs ni sur la boutique : ce sont des avis.
