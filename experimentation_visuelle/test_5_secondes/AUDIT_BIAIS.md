# Analyse des biais du test des 5 secondes (v3)

Écrit le 14 novembre 2026, avant les résultats. Objectif : que les réponses des testeurs mesurent **ce que l'image fait comprendre en 5 secondes**, et rien d'autre. Chaque point est classé : **mesuré** (chiffres, outil joint), **raisonné** (pas de mesure possible sans humains), ou **corrigé**.

## 1. Biais n°1 (mesuré) : l'image floue permet de retrouver la statue sans l'avoir vue

Pour pointer (Q1 à Q3), la page réaffiche l'image **floutée** (14 px, luminosité ×1,5). Un participant qui n'a pas remarqué la statue pendant les 5 secondes peut quand même la désigner à Q1 en cherchant la tache dorée de l'image floue. Alors Q1 mesurerait « la statue est la tache la plus voyante de l'image floue », pas « l'œil l'a saisie en premier ».

`outils/mesurer_biais_flou_test5s.py` rejoue le filtre de la page :

| Réglage de l'image de pointage | Point le plus clair | Or de la statue (rouge − bleu) dedans / ailleurs |
|---|---|---|
| Image nette | statue | 156 / 150 |
| **Page actuelle : flou 14 px** | **statue** | **86 / 27** : la seule tache dorée |
| Flou 30 px | ailleurs | 46 / 14 |
| Flou 30 px en gris | ailleurs | 0 / 0 |

**Conclusion** : avec le réglage actuel, la statue est repérable **sans mémoire**. Q1 est donc **biaisée vers la réussite**. Q2 et Q3 le sont aussi, en partie : le quartier éclairé reste le plus clair de l'image floue.

### Correction proposée, **disponible mais non activée** : le repère neutre
`test_5_secondes/repere_neutre.png` (fabriqué par `outils/fabriquer_repere_neutre.py`) ne montre que **l'emplacement de la ville** : un losange de luminosité uniforme, sans lumière, sans statue, **sans la place vide de la statue** (le premier essai la laissait voir : corrigé en prenant l'enveloppe convexe).
Pour l'utiliser : **envoyer `envoi_testeurs/test_visuel_neutre.zip`** au lieu de `test_visuel.zip` (les deux sont fabriqués par `python outils/fabriquer_zip_testeurs.py`, qui règle la constante `REPERE` de la page dans chacun). Le fichier exporté indique le repère utilisé (`conditions.repere`) et le rapport l'affiche.

| | Repère « flou » (actuel) | Repère « neutre » |
|---|---|---|
| Réponse trouvée sans mémoire | **oui** (statue, quartier clair) | **non** |
| Précision du pointage | bonne | plus faible (on pointe de mémoire sur un losange) |
| Risque | faux positifs | plus de réponses « faux » ou « ne sait pas » : test plus dur, mais **honnête** |
| Comparabilité | — | **les deux ne se comparent pas** : à choisir **avant** le premier passage |

**Ma recommandation** : si personne n'a encore reçu le zip, passer au **repère neutre**. Si le zip est déjà parti, **ne rien changer en cours de route** et lire Q1 avec cette réserve (un 3/3 sur Q1 est moins probant). Choix à faire par toi : je n'ai rien activé.

## 2. Ce que l'image met en avant, avant tout humain (mesuré : deux modèles)

Deux mesures, à deux échelles (`outils/mesurer_saillance_test5s.py` et `outils/simuler_lumiere_test5s.py`). Ce sont des **prédictions**, pas des résultats.

**Échelle des détails (contraste local de luminosité et de couleur, type Itti-Koch simplifié)**
- **La statue est ce qui ressort le plus** : point le plus saillant de l'image dans sa zone ; 36 % des 3 % de pixels les plus saillants y sont, pour 2,8 % de la surface. Les cases D2 et E2 sont n°1 et n°2.
- Le quartier servi (F2, F3) ne ressort pas à cette échelle (rangs 15 et 16 sur 32) : un quartier entier éclairé n'est pas un « bord », donc ce modèle ne le voit pas.

**Échelle du coup d'œil (luminosité moyenne par case, celle où l'on juge « où ça vit » en 5 secondes)**
- Le quartier servi est **déjà parmi les cases les plus claires** : E3, F2, F3 sont aux rangs 1, 3 et 4 sur 32 (luminosité moyenne 64 contre 45 pour les quartiers froids, soit un rapport de 1,4).

**Ce que ça annonce** : Q1 sera très probablement réussie (et elle l'aurait été aussi avec le repère flou, voir §1). Pour Q2, le quartier servi devrait se trouver à la luminosité ; **le risque est que le participant désigne la statue et sa place** (E2 est à 80 % d'habitations éclairées : case « défendable », comptée ni juste ni fausse). C'est exactement ce qu'a fait l'essai du propriétaire.

**Simulation « et si » (pour l'étape 2, lumière)** : on a renforcé l'image du test sur le papier, sans rien dessiner.

| Variante | Luminosité quartier servi / froid | Rangs des 3 cases « vie » |
|---|---|---|
| Image du test | 64 / 45 (rapport 1,4) | 1, 3, 4 |
| Fenêtres des quartiers servis ×2, flaque ambre forte | 69 / 45 (1,5) | 1, 3, 4 |
| **Quartiers froids assombris ×0,6** | 64 / **27 (2,4)** | 1, 3, 4 |
| Fenêtres ×2 + flaque + froids ×0,6 | 69 / 27 (2,6) | 1, 3, 4 |

→ Ajouter de la lumière au quartier servi change peu : il est déjà en tête. **Le levier qui creuse l'écart est de rendre les quartiers froids plus sombres** (rapport de 1,4 à 2,4). À garder en tête pour les quatre états d'habitation de l'étape 2 : l'état « éteinte » doit vraiment disparaître, sans devenir un trou noir (réserve déjà notée en `14` §10.2).

## 3. Autres biais (raisonnés)

| Biais | Effet possible | Traitement |
|---|---|---|
| **Amis du développeur** | Ils veulent bien faire, devinent qu'on teste quelque chose | Message neutre (`envoi_testeurs/MESSAGE_DISCORD.md`), rien dit sur le jeu ni sur la cible. **Non éliminable** |
| **Connaissance préalable** | Un testeur qui a vu des captures reconnaît la statue | Question d'écartement dans le message ; la page n'a aucun moyen de le vérifier |
| **Écran sombre** | L'image est très sombre (luminosité moyenne 48, 67 % de pixels très sombres) ; sur un écran réglé bas, on ne voit rien | Consignes (80 % de luminosité, pièce sombre), taille d'écran et plein écran enregistrés ; **vérification d'écran ajoutée au mode testeur** : 6 carrés de gris très sombres (8 à 60 sur 255), le testeur dit combien il en distingue ; le nombre est enregistré, et le dépouillement avertit sous 4 carrés sur 6 (le passage n'est pas exclu) |
| **Ordre des questions** | Q1 oriente Q2 et Q3 (la statue vue en Q1 devient une référence) | Ordre fixe pour tous : comparable entre testeurs, mais pas neutre |
| **Mots des questions** | « Parmi les endroits construits » apprend au testeur que l'image contient des constructions | Accepté : il les voit de toute façon, et la lande vide ne doit plus répondre à « délaissé » |
| **Durée d'image à distance** | Alt-tab pendant l'image : l'image reste plus de 5 s | Durée mesurée par la page ; le dépouillement signale tout passage hors de 4,85 à 5,15 s. **À décider** : exclure ou non un passage hors tolérance (aujourd'hui : signalé seulement) |
| **Réponses libres** | Le codage (église, ville, château…) dépend de celui qui lit | Coder les réponses **avant** d'ouvrir les scores, sans regarder le verdict. `outils/codage_libre_test5s.py` (intégré au rapport) repère les mots-clés par catégorie et leur ordre : **la statue citée en premier dans Q0b** est une mesure directe du premier regard, **sans le biais de l'image floue** |
| **Trois personnes** | Un signal, pas une statistique (déjà dans le protocole) | 3/3 ou 0/3 pour tous est fiable ; 2/3 est ambigu |
| **Pointage à distance** | Le testeur clique lui-même : peut cliquer au hasard pour finir vite | Durées de réponse et clics enregistrés ; le rapport affiche les marques sur l'image : un testeur qui clique n'importe où se voit |

## 4. Idées non réalisées (à décider)

1. ~~Vérification de l'écran~~ : **faite** (voir §3).
2. **Une seconde image** (une autre ville, un autre cadrage) : elle séparerait ce qui tient à cette image de ce qui tient à la direction artistique. À faire seulement si le premier test est concluant.
3. **Passer Q1 en premier, avant même Q0b** : réduirait l'influence des souvenirs écrits sur le pointage. Contre : Q0 et Q0b servent justement à capter la réaction spontanée sans pointage.
