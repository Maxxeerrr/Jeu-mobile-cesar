# Plan : les nouvelles terres (décision de Max, 2026-12-01)

**Validé par Max le 2026-12-01 : version A, chiffres proposés comme point de départ, étape par étape** (branche
`nouvelles-terres`, partie de `nuit-5`).

**Le problème** (mesuré, `docs/NUIT_5_RAPPORT.md`) : la carte de 48 × 48 cases est pleine à 24 060 habitants. Un bon
joueur y arrive dès l'an 5 ou 6, un joueur lent vers l'an 8. Ensuite, la ville ne peut plus grandir et l'or s'entasse.

**L'idée** : des terres fermées au départ, que le joueur achète avec son or en cours de partie. La ville regrandit,
l'or sert, et cela fait un nouveau but pour la deuxième moitié de la partie.

## Deux façons de faire

### A. Agrandir la carte (64 × 64), avec un anneau de terres à acheter (recommandé)
- La partie commence comme aujourd'hui : les 48 × 48 cases du milieu sont ouvertes.
- Autour, 4 terres fermées, cachées sous une brume : Nord, Est, Sud et Ouest, d'environ 440 cases chacune.
- On peut acheter la première **dès l'an 4**, puis une de plus chaque année. Il faut une fenêtre
  « Terres du Roi » (pause, comme les autres) et un bouton dans la barre du haut.
- Avec les 4 terres, la place de la ville grandit de 78 % : environ 42 000 habitants possibles.
- **Avantage** : le début de partie ne change pas, et la ville regrandit vraiment pendant les ans 6 à 10.
- **Ce que ça demande** :
  - redessiner la carte de départ et adapter le fabricant de cartes numérotées (section 19) ;
  - adapter la lumière, la mini-carte et la caméra ;
  - mettre à jour 17 tests qui supposent 48 × 48 ;
  - vérifier la fluidité, car il y a 1,8 fois plus de cases à dessiner.
- C'est un gros chantier, en plusieurs sessions.

### B. Garder 48 × 48, mais fermer une partie au départ
- La partie commence sur les 32 × 32 cases du coin nord-ouest (l'ancienne carte).
- Les 3 autres morceaux (Est, Sud, Sud-Est) sont à acheter.
- **Avantage** : bien plus simple et sans risque pour la fluidité (une session).
- **Inconvénient** : la ville ne dépasse jamais 24 000 habitants. On retarde le moment où la carte est pleine
  (vers l'an 8 ou 9), sans vraiment agrandir la ville. Le début devient plus serré : 44 % de la place, soit
  environ 10 500 habitants au plus avant le premier achat. C'est juste pour l'objectif des 10 000.

## Les étapes (version A)
1. **Simulation** (`sim/`, `data/`, `REGLES.md` section 23, tests) :
   - un état « scellée » par case (sauvegardé) ;
   - les 4 terres, avec leur prix et l'année où elles s'ouvrent ;
   - `ReglesTerres.acheter()` : on ne peut pas construire sur une terre scellée ;
   - les anciennes sauvegardes (48 × 48) restent jouables telles quelles, sans terres nouvelles.
2. **Les cartes** : la carte de départ redessinée en 64 × 64, avec le fleuve qui se prolonge, et les cartes
   numérotées en 64 × 64. Il faut aussi garder la même carte pour le même numéro, et que les garanties de la
   section 19 restent tenues.
3. **L'affichage** : la brume sur les terres scellées (et sur la mini-carte), la fenêtre « Terres du Roi » (prix,
   date d'ouverture, « Acheter »), un message quand une terre peut être achetée, et l'aide.
4. **Les mesures** : les joueurs automatiques (expert et lent) apprennent à acheter. On regarde ensuite quand la
   carte est pleine, l'or de fin de partie, le score, et la fluidité sur une grande ville. On ajuste les prix.

## Chiffres proposés (à valider par toi, rien n'est inventé sans ton accord)
- **Prix des 4 terres** : 15 000, 30 000, 60 000 et 100 000 or, la première achetée étant la moins chère. Les mesures
  montrent qu'un bon joueur a 50 000 à 140 000 or vers les ans 5 à 7.
- **Ouverture** : la 1re dès l'an 4, puis une de plus chaque année (an 5, an 6, an 7).
- **Ce qu'on y trouve** : de la terre, un peu de rocher et le fleuve qui continue. Rien de spécial pour l'instant.
  Plus tard, on pourrait y mettre des ressources (par exemple de meilleurs potagers au bord de l'eau).

## Avancement
- Étape 1 (simulation) : faite le 2026-12-01 (`de57583`).
- Étape 2 (cartes 64 × 64) : faite le 2026-12-01 (`4c03a7c`).
- Étape 3 (brume, fenêtre « Terres du Roi », touche T, Finances, message, aide) : faite le 2026-12-01 (`e9efd88`).
- Étape 4 (joueurs automatiques, mesures, fluidité) : faite le 2026-12-01 ; prix relevés à 15 000 / 40 000 / 100 000 /
  200 000 or (à relire), mesures dans `REGLES.md` 23.5.
