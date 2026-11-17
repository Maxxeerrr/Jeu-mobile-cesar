# Audit audio d'Asphodèle (17 novembre 2026)

Branche de travail : `audio` (partie de `nuit-4-glow-up`, qui contient déjà `pc-refonte`). Rien n'est poussé.

## 1. État actuel

| Élément | Où | État |
|---|---|---|
| Lecteur de sons | `godot/game/sons.gd` (classe `Sons`, nœud créé par `scene_jeu.gd`, accessible par `Sons.instance`) | 4 voix tournantes pour les bruitages, 1 lecteur d'ambiance. Tout passe par le bus **Master** : il n'y a **pas de bus** par catégorie. |
| Bruitages | `godot/assets/sons/*.wav` (12) | `pose`, `demolition`, `evolution`, `feu`, `alerte`, `clic`, `victoire`, `defaite`, `eboulement`, `contagion`, `debordement`, `feu_eteint`. **Générés avec Scenario (Mirelo SFX) et choisis à l'écoute par Max en G5** : on les garde tels quels. |
| Ambiance | `assets/sons/ambiance.wav` (40 s, mono, 22 kHz) | Synthèse de la nuit 3 (bourdon, vent, souffles, clochettes) : une seule boucle, tout en même temps, toujours au même volume. |
| Musique | `assets/sons/musique.wav` (S14, octobre) | **Retirée à la demande de Max** le 7/11, le fichier n'est plus lu. Il n'y a **aucune musique** en jeu, ni sur l'écran titre. |
| Réglages | `godot/game/reglages.gd` (`user://reglages.cfg`, à part de la sauvegarde) + menu Options (`menus.gd`) | Curseurs « Volume général », « Effets », « Ambiance ». Le général règle le bus Master. Bouton « Son coupé / Son » dans l'Aide (`user://son_coupe`). |
| Outil de fabrication | `godot/outils/creer_sons.py` (Python standard) | Synthèse simple (sinus, bruit) ; a fabriqué la musique S14 et l'ambiance. |
| Tests | `godot/tests/test_sons.gd` (5 tests) | Vérifient la présence des bruitages et `Sons.bruitages_du_mois()` (fonction pure). |
| Documentation | `CREDITS.md` | **Pas à jour** : dit que tous les sons sont faits par synthèse, alors que 12 bruitages viennent de Scenario (G5). |

## 2. Événements du jeu qui méritent un son

Repérés dans `scene_jeu.gd`, `journal.gd`, `menus.gd`, `fenetre.gd`, `bouton.gd` et le rapport du mois de `sim/regles_temps.gd` (lu, jamais modifié).

| Événement | Sonne aujourd'hui ? | Où l'accrocher |
|---|---|---|
| Pose d'un bâtiment / d'une série | oui (`pose`) | `scene_jeu.gd` (inchangé) |
| Démolition | oui (`demolition`) | inchangé |
| Une maison monte de rang | oui (`evolution`) | inchangé |
| Feu, éboulement, crue, contagion, feu éteint, émeute, famine | oui | `Sons.bruitages_du_mois` |
| Victoire / défaite | oui | idem |
| Clic de bouton, menus | oui (`clic`) | `bouton.gd`, `menus.gd` |
| **Sélection d'une case (fiche ouverte)** | non | `scene_jeu.gd` → `fiche.montrer` |
| **Ouverture / fermeture d'une fenêtre** (aide, menu, options, crédits) | non | `fenetre.gd` (`ouvrir`, `fermer`) |
| **Curseur de volume** | non (on n'entend pas le résultat) | `menus.gd` (aperçu sonore limité dans le temps) |
| **Nouvelle année** (le mois 12 passe) | non | rapport du mois (`date.mois == 1`) |
| **Décret du Roi annoncé** (le caprice) | non | `rapport["decret_annonce"]` |
| **Décret tenu / raté** | non | `rapport["decret"]["respecte"]` |
| **Sacrifice payé** (tribut) | non | `rapport["tribut"] > 0` |
| **Contrôle (audit) du Roi** | non | `rapport["controle"]` |
| **Palier atteint** | non | `rapport["palier_atteint"]` |
| **Étage du Colosse bâti** | réutilise `evolution` | `batir_l_etage_du_colosse` |
| **Mise au repos / réveil** | non | `_basculer_le_repos` |
| Écran titre → la ville | non (silence) | `ecran_titre.gd` / `_fermer_l_ecran_titre` |

Les services (puits, autels, etc.) n'ont pas d'interaction propre en dehors de la pose et de la fiche : un son par service n'apporterait rien et ferait du bruit. La fiche d'un service jouera une petite variante de la sélection.

## 3. Direction sonore proposée

**« Une cité qui respire sous une cloche de verre. »** Peu de sons, longs, lointains, avec beaucoup d'air autour. La vie de la ville se dit par de petites touches (cloches, cordes, piano), jamais par du rythme.

- **Tonalité** : ré, mode éolien (mineur naturel), avec le demi-ton mi bémol en couleur pour le Roi (mode phrygien) : sombre sans être menaçant.
- **Musique générative** plutôt que de longues pistes en boucle : un **lit** continu (bourdon de cordes graves, souffle) qui boucle sans couture, et des **phrases** (piano espacé, cordes, cloches, chœur très doux) jouées au hasard avec de longs silences. On n'entend jamais deux fois la même suite, et les fichiers restent légers.
- **Deux motifs reconnaissables** :
  - **le Roi** : ré, fa, mi, mi bémol, ré (descente plaintive par demi-tons) ; on l'entend sur l'écran titre et à l'annonce d'un décret ;
  - **le Colosse** : quintes graves qui montent (ré, la, ré, mi) aux cloches et au chœur ; on l'entend quand un étage est bâti.
- **Ambiance** en couches qui ne jouent pas toutes en même temps : un vent de lande toujours présent mais bas ; le fleuve, discret ; et de **rares événements** (craquement de pierre, grondement lointain, souffle du royaume, écho de cloche) tirés au hasard toutes les 20 à 50 secondes.
- **Bruitages d'interface** courts et « en pierre » : frottement de dalle pour la sélection, souffle qui s'ouvre et se referme pour les fenêtres, petit tintement de verre pour les curseurs. Pas de « pop » ni de « ding » de jeu mobile.
- **À éviter** (la demande) : percussions, montées épiques, accords majeurs triomphants, boucles courtes.

## 4. Ressources à créer

| Groupe | Fichiers | Remarque |
|---|---|---|
| Musique, écran titre | 1 lit (≈ 48 s, boucle) + motif du Roi | chœur et bourdon, plus sombre |
| Musique, ville | 1 lit (≈ 48 s, boucle) + 10 à 12 phrases (piano, cordes, cloches, chœur) | les phrases sont partagées avec l'écran titre |
| Ambiance | vent (boucle), fleuve (boucle), 5 ou 6 événements rares | remplace `ambiance.wav` (gardé sur le disque pour revenir en arrière) |
| Bruitages nouveaux | sélection, fenêtre ouverte et fermée, curseur, nouvelle année, décret annoncé, décret tenu, décret raté, sacrifice, contrôle, palier, étage du Colosse, repos et réveil | les 12 bruitages de G5 ne bougent pas |

## 5. Outils disponibles pour produire le son

| Solution | Disponible ? | Coût | Choix |
|---|---|---|---|
| **Synthèse par le code** (Python + numpy 2.5, déjà installés) | oui | gratuit, appartient au projet, aucune licence | **retenue pour cette mission** |
| Scenario : musique (MiniMax Music 3.0, ElevenLabs Music, Meta MusicGen) et bruitages (Mirelo SFX) | oui | **crédits payants** | **non utilisé sans ton accord** : à proposer après écoute de la synthèse |
| Banques libres (Freesound CC0, etc.) | pas d'accès web dans cette session | gratuit | non utilisé |
| ffmpeg, scipy, encodeur Ogg | absents | — | pas d'ajout (règle 5) : les fichiers restent en WAV, compressés par Godot à l'export |

## 6. Contraintes techniques

- **Aucun changement** dans `sim/`, `data/`, la sauvegarde ni l'équilibrage. Le son lit seulement le rapport du mois, déjà calculé.
- **Bus** : Musique, Ambiance, Effets, sous Master, créés par `Sons` au démarrage (rien d'autre dans le projet ne touche aux bus). Un limiteur sur Master évite la saturation.
- **Réglages** : un curseur « Musique » en plus dans les Options. Les réglages sont dans `reglages.cfg`, à part de la sauvegarde ; les anciens fichiers de réglages se lisent toujours (valeur par défaut).
- **Taille** : WAV 16 bits, 24 kHz (assez pour des sons graves et lointains). Godot les compresse en QOA à l'import ; les fichiers sources font en tout une trentaine de Mo.
- **Sans écran** (tests, outils en ligne de commande) : pas de musique ni d'ambiance, comme aujourd'hui (le moteur garderait les flux à la fermeture).
- **Performance** : au plus 3 lecteurs longs (lit, ambiance, fleuve) + quelques voix courtes. Négligeable.

## 7. Estimation

| Étape | Effort |
|---|---|
| Fabrication des sons (un script `outils/creer_audio.py`) | le plus gros morceau |
| `Sons` : bus, musique générative avec fondus, couches d'ambiance, anti-répétition, variations de hauteur | moyen |
| Accroches (fiche, fenêtres, rapport du mois, Colosse, repos, titre) + curseur Musique | petit |
| Scène d'écoute `outils/ecoute_audio.tscn` + tests | petit |
| Mesures (niveaux, boucles, performance) et `BILAN_AUDIO.md` | petit |

**Limite honnête** : je ne peux pas écouter. Je mesure les niveaux, les crêtes et les coutures des boucles, mais savoir si c'est **beau** dépend de ton écoute.
