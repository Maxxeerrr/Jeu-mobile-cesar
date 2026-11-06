# BRIEF_SCENARIO — Session génération d'images avec Scenario

À lancer **en présence de Max** (il valide le style). Claude Code ne décide jamais seul
quelles images sont gardées. Mis à jour le 2026-11-06 : le jeu est maintenant dans
**le royaume des morts**, en **gravure** (voir `THEME_MORTS.md` et `STYLE.md`).

> **Nuit du 2026-11-06 :** la session autonome `SESSION_NUIT_2.md` utilise ce brief mais avec
> **son propre plafond** (70 images et 600 crédits) et **sans** l'arrêt « validation de Max » :
> les images choisies sont des *propositions* sur la branche `pc-gravure`. Les appels à
> l'API passent **uniquement** par `godot/outils/scenario_generer.py` (clés en variables
> d'environnement, plafond obligatoire, modèle `model_openai-gpt-image-2-5-flare`).

## 0. Contexte
- Jeu PC (Godot 4.7.1), city-builder, monde : royaume des morts. Style : gravure sur
  linoléum, contours noirs épais, os pâle et ardoise claire, flammes turquoise.
- Outil retenu : **Scenario**, plan Starter (15 $ le mois, **en mensuel**, 1 500 crédits,
  API + MCP inclus). Max ne l'a **pas encore pris** : il le prend au moment de la
  production (étape 4). Les tests se font avec les 50 crédits gratuits par jour.
- Modèle : **GPT Image 2.5 Flare**, 1:1 (1024×1024), qualité **Low**, fond **Transparent**,
  1 image par appel.
- Tests déjà faits (voir `JOURNAL_SCENARIO.md`) : tour 1 et 2 (Rome peinte, écarté),
  tour 3 (3 styles : papier, gravure, argile → **gravure retenue**), tour 3b (maison des
  morts : colonnes 70 %, os 80 % trop large).
- Règle V1 (`godot/data/donnees_batiments.gd`) : tous les bâtiments occupent **1 case**.
- Les prompts sont dans `PROMPTS_IMAGES.md` (bloc commun + bloc de style + ligne d'objet).

## 1. Règles de la session
1. **Pas de clé dans le dépôt.** La clé/le MCP est configuré hors du repo (OAuth, variable
   d'environnement ou config locale de Claude Code). Jamais dans un fichier suivi par git,
   ni dans un log, ni dans le journal.
2. **Budget en crédits (voir §2).** Dépasser = s'arrêter et prévenir Max, sans exception.
3. Ne touche pas à `godot/sim/`, `godot/game/`, ni aux tests. Cette session ne produit que :
   `assets_ia/` (essais), `godot/outils/traiter_sprites.py` (déjà écrit), `STYLE.md`,
   `JOURNAL_SCENARIO.md`. Les sprites ne sont copiés dans `godot/assets/sprites/`
   qu'en session P6, après validation de Max.
4. Pas de téléchargement hors Scenario. Pas de WebFetch/WebSearch.
5. Images de test dans `assets_ia/tour4/` (le dossier `assets_ia/` est ignoré par git sauf
   `assets_ia/valides/`, où on met ce que Max a validé).
6. Mode de travail : plan court d'abord, Max valide, puis exécution.
7. Toujours utiliser les **trois blocs** de `PROMPTS_IMAGES.md` (commun + style + objet),
   sans les reformuler. Si un prompt doit changer, on le note dans le journal.

## 2. Budget en crédits (plafonds)
Le coût réel d'une image est inconnu (« 2 » affiché sur le bouton, non confirmé).
**Étape 0 obligatoire : générer 1 image test, noter le solde avant/après, annoncer le coût réel.**

| Étape | Plafond | Logique |
|---|---|---|
| Étape 0 : calibrage du coût | 10 CU | 1 à 2 images |
| Tour 4 (4 images de test, gratuit du jour) | 50 CU | 4 objets × jusqu'à 3 essais |
| Production P6 (22 sprites + retouches) | 450 CU | ≈ 22 images × 3 essais max, au coût mesuré |
| **Réserve à ne pas toucher** | **≥ 600 CU** | régénérations après coup, imprévus |

Les 22 sprites = 5 niveaux d'habitation + 17 bâtiments (liste dans `PROMPTS_IMAGES.md`).
Le sol est dessiné par le code : pas d'image à générer pour lui.

Règles de coupe :
- **Coût par image > 10 CU** : STOP après l'étape 0, rapport à Max (on baissera la qualité ou
  la résolution). Ne pas continuer.
- **Maximum 3 essais par image.** Au 3e échec : noter l'échec dans le journal, passer à la suivante.
- **À 80 % du plafond de l'étape en cours** : point d'étape dans le journal, prévenir Max.
- **Jamais de génération en boucle sans compteur.** Compteur de crédits dépensés dans
  `JOURNAL_SCENARIO.md` après chaque lot ; relire le solde réel de Scenario si le MCP le permet.
- Ne jamais augmenter la qualité (Medium/High) ni la résolution sans l'accord de Max.

## 3. Étapes de la session

### Étape 0 — Branchement et coût
Vérifier que le MCP/l'API Scenario répond (ou, sans abonnement, que Max colle les prompts à
la main). Générer 1 image (la maison). Lire le solde. Annoncer : coût par image, nombre
d'images possibles dans le budget.

### Étape 1 — Tour 4 : le style tient-il sur plusieurs objets ? (4 images)
Générer, avec les trois blocs de `PROMPTS_IMAGES.md` : **maison** (recadrée : le toit ne
dépasse pas des murs, ardoise claire), **temple** (Sanctuaire), **marché**, **ferme**.
Sans image de référence au premier essai. Si le style dérive, refaire avec
`assets_ia/valides/reference_maison_os.png` en référence.

### Étape 2 — Mesure automatique
Lancer `python godot/outils/traiter_sprites.py assets_ia/tour4` : transparence réelle,
emprise en %, centrage du pied, planches de contrôle (grande et 130 px). Résultats dans
`JOURNAL_SCENARIO.md`. Correction automatique permise : mise à l'échelle commune,
jamais de retouche de pixels.

### Étape 3 — STOP : validation de Max
Présenter les planches. **Ne pas lancer la production.** Max valide ou refuse ; il
remplit les champs « À CONFIRMER » de `STYLE.md` (couleurs exactes, taille finale).

### Étape 4 — Production (P6, seulement si Max a validé et pris l'abonnement)
Générer les 22 sprites avec les prompts figés de `PROMPTS_IMAGES.md`, 1 à 3 essais par
image, contrôle automatique par `traiter_sprites.py`. Lots de 8 à 10 images puis point
d'étape. Rangement dans `assets_ia/valides/`, puis dans `godot/assets/sprites/` (noms
exacts du tableau), `CREDITS.md` à jour. Le **sol** est refait par un script (aplats
gravés, `STYLE.md` §6). Le passage au filtre de textures lissé et l'adaptation de
`tests/test_images.gd` (attend du 32×32) sont une session de code **séparée**.

## 4. Fin de session
1. Résumé dans `JOURNAL_SCENARIO.md` : crédits dépensés / solde restant, images gardées / ratées,
   décisions de Max.
2. Message de commit proposé (pas de commit des images brutes ; seul `assets_ia/valides/`).
3. Rappeler à Max : **date de renouvellement de l'abonnement Scenario** (le résilier si la
   production est terminée).

## 5. Critères d'arrêt immédiat
- Coût par image > 10 CU, ou crédits restants < 600 CU.
- Le MCP renvoie des erreurs répétées (3 d'affilée) : s'arrêter, ne pas insister.
- Le résultat s'éloigne du style (colonnes, terre cuite, crânes, texte, fond) : s'arrêter et demander.
