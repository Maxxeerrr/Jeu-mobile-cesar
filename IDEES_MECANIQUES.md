# IDEES_MECANIQUES.md — idées de mécaniques « originales » (en réserve)

> Écrit le 2026-11-05. **Ne rien implémenter de ce fichier** avant que le pivot PC
> (P0 à P6) et la génération des images soient terminés. Décision de Max.
> Quand ce sera le moment : une idée à la fois, en session de défi : Max valide
> d'abord les valeurs dans `REGLES.md`, puis un 🔸 checkpoint pour la jouer à la main.

## Mise à jour du 2026-11-06 : le jeu devient « royaume des morts »
Le monde change (`THEME_MORTS.md`) ; ces idées se retraduisent et **leur ordre de
préférence change**. Toujours en réserve : rien avant la fin de P6.

| Idée | Dans le royaume des morts | Avis de Claude |
|---|---|---|
| 2. Audit | **L'audit du Roi Sans-Tête** : sous-déclarer ses âmes pour payer moins de tribut, au risque d'un contrôle ; corrompre l'inspecteur. | **À faire en premier.** Distinctive, liée à un vrai métier (comptabilité), s'explique en une phrase. |
| 3. Décrets absurdes | **Les décrets du Roi Sans-Tête** : un caprice par an (ex. « plus d'ombres bleues »), liste dans `data/`. | Seconde idée, simple à ajouter après l'audit. |
| 1. Dieux jaloux | **Puissances jalouses** : le fleuve, le passeur, les gardiens ont une faveur à entretenir ; les imprévus deviennent leurs colères. | **Dernière.** *Nova Roma* et *Roman Triumph* ont déjà un système de dieux : ça ne distingue pas le jeu. |

Concurrents à connaître (Steam) : *The HELL: City Builder of the Dead* (enfer, combats de
boss, accès anticipé depuis octobre 2025), *Sintopia* (bureaucratie de l'Enfer),
*Nova Roma*, *Roman Triumph*. Notre angle : **au-delà administratif et satirique, boucle
civique de Caesar III**, sans combat.

## Constat (pourquoi on cherche)
D'après `REGLES.md` : les imprévus (feu, crue, mauvaise récolte, épidémie,
effondrement) sont des malus aléatoires, le tribut est une facture fixe (3 deniers
par habitant) et l'impôt est un curseur à trois crans. La seule vraie décision en
cours de partie est le placement des bâtiments. Pour des parties de 10 minutes, il
manque une décision qui revient. Une bonne mécanique crée **un choix récurrent**,
pas seulement un événement.

## Les trois idées principales

### 1. Les dieux jaloux — préférée
- Chaque temple est dédié à un dieu. Chaque dieu a une **faveur** qui baisse si on
  le néglige ; on l'entretient par des offrandes (deniers) ou des autels.
- Les imprévus existants deviennent des **colères divines** : Vulcain = incendies,
  Neptune = crue, Cérès = mauvaise récolte, Mercure = marché ruiné, etc. Le hasard
  devient lisible (« c'est Vulcain, je l'ai négligé »).
- Pour le côté WTF : bénédictions à double tranchant (ex. Bacchus réduit le
  mécontentement mais ferme les marchés le lendemain).
- Mise en œuvre estimée : faible. Une valeur de faveur par dieu + des règles qui
  déclenchent les imprévus déjà codés.

### 2. L'audit de Rome — la décision qui revient chaque année
- Au mois 12, on peut **sous-déclarer sa population** pour payer moins de tribut.
  Plus l'écart est grand, plus Rome a de chances de lancer un audit (amende +
  mécontentement). On peut aussi graisser la patte de l'inspecteur.
- Dix décisions risque/gain par partie : honnête et fauché, ou malin et risqué.
- Mise en œuvre estimée : faible. Touche la formule du tribut (§10.3) et le
  mécontentement ; facile à tester.

### 3. Les décrets absurdes de l'Empereur
- Chaque année, un caprice de Rome s'impose : « construis une statue de mon
  cheval avant le mois 6 », « interdiction de vendre du blé les mois pairs »…
  Pénalité de tribut si on ignore le décret.
- Donne de la personnalité. La liste vit dans `data/`, facile à étendre.

## Idées en réserve
- **Pain et jeux en spirale :** chaque spectacle réussi relève l'attente de la
  foule ; s'arrêter provoque l'émeute.
- **Fouilles :** construire sur une vieille ville fait remonter trésors ou tombes
  maudites au hasard.
- **Le fleuve change de lit** en cours de partie. Trop lourd pour l'instant.

## Recommandation
Une seule idée à la fois, pour savoir laquelle améliore vraiment la partie.
Idée 1 pour la personnalité, idée 2 pour la tension stratégique ; la 1 et la 2
ensemble pourraient former un second niveau de jeu, mais à tester séparément.
La simulation de 10 ans (`outils/simuler_partie.gd`) dira si l'équilibre tient,
à condition d'apprendre au joueur automatique à utiliser la nouvelle décision.
