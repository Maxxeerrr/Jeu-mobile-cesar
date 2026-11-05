# BRIEF_SCENARIO — Session génération d'images avec Scenario

À lancer **après** la session de nuit (P0 à P3 bis), en étant présent au début.
Ce n'est PAS une session de nuit : Max valide le style. Claude Code ne décide jamais seul
quelles images sont gardées.

## 0. Contexte
- Jeu PC (Godot 4.7.1), city-builder romain, style lisse et peint (plus de pixel art).
- Outil retenu : **Scenario**, plan Starter (15 $/mois, 1 500 crédits/mois, API + MCP inclus).
- Modèle validé en test : **GPT Image 2.5 Flare**, 1:1 (1024×1024), qualité **Low**,
  fond **transparent**, 1 image par appel.
- Premier test (8 images) : style cohérent, transparence réelle, MAIS emprises incohérentes
  (maison/tente ≈ 65 % du cadre ; villa, marché, ferme, temple 76 à 94 % avec socles/annexes)
  et cases de sol (herbe, route) non raccordables (tranche de terre, bordure).
- Règle V1 (`godot/data/donnees_batiments.gd`) : **tous les bâtiments occupent 1 case**.

## 1. Règles de la session
1. **Pas de clé dans le dépôt.** La clé/le MCP est configuré hors du repo (variable
   d'environnement ou config locale de Claude Code). Ne jamais écrire une clé dans un fichier
   suivi par git, ni dans un log, ni dans le journal.
2. **Budget en crédits (voir §2).** Dépasser = s'arrêter et prévenir Max, sans exception.
3. Ne touche pas à `godot/sim/`, `godot/game/`, ni aux tests. Cette session ne produit que :
   `assets_ia/` (essais), `outils/traiter_sprites.py`, `STYLE.md`, `JOURNAL_SCENARIO.md`.
   Les sprites ne sont copiés dans `godot/assets/sprites/` qu'APRÈS validation de Max (P6).
4. Pas de téléchargement hors Scenario. Pas de WebFetch/WebSearch.
5. Images de test dans `assets_ia/tour2/` (ajouter `assets_ia/` au `.gitignore` sauf les
   fichiers validés par Max, qu'on met ensuite dans `assets_ia/valides/`).
6. Mode de travail : plan court d'abord, Max valide, puis exécution (règle 3 du CLAUDE.md
   reste valable ici).

## 2. Budget en crédits (plafonds)
Le coût réel d'une image est inconnu (« 2 » affiché sur le bouton, non confirmé).
**Étape 0 obligatoire : générer 1 image test, noter le solde avant/après, annoncer le coût réel.**

| Étape | Plafond | Logique |
|---|---|---|
| Étape 0 : calibrage du coût | 10 CU | 1 à 2 images |
| Tour 2 (8 images de référence) | 150 CU | 8 images × jusqu'à 3 essais, coût mesuré |
| Production P6 (33 sprites + variantes de route) | 600 CU | ≈ 45 images × 3 essais max |
| **Réserve à ne pas toucher** | **≥ 400 CU** | régénérations après choix du style, imprévus |

Total prévu ≈ 760 CU sur 1 500.

Règles de coupe :
- **Coût par image > 10 CU** : STOP après l'étape 0, rapport à Max (on baissera la qualité ou
  la résolution, ou on change de réglage). Ne pas continuer.
- **Maximum 3 essais par image.** Au 3e échec : noter l'échec dans le journal, passer à la suivante.
- **À 80 % du plafond de l'étape en cours** : écrire un point d'étape dans le journal et prévenir Max.
- **Jamais de génération en boucle sans compteur.** Tenir un compteur de crédits dépensés dans
  `JOURNAL_SCENARIO.md` après chaque lot et relire le solde réel de Scenario si le MCP le permet.
- Ne jamais augmenter la qualité (Medium/High) ni la résolution sans l'accord de Max.

## 3. Étapes de la session

### Étape 0 — Branchement et coût
Vérifier que le MCP/l'API Scenario répond. Générer 1 image (la maison). Lire le solde.
Annoncer : coût par image, nombre d'images possibles dans le budget.

### Étape 1 — Tour 2 : fixer style et emprise (8 images)
Références de style : joindre la **maison** et le **temple** du premier test (si l'outil accepte
des images de référence).

Bloc commun à ajouter à chaque prompt :
> Isometric game sprite for a city-builder, ancient Roman setting, smooth clean stylized
> painterly look, soft light from the top-left, warm sand stone walls, terracotta roof tiles,
> true isometric 2:1 angle, ONE small building that fits entirely inside ONE isometric diamond
> tile, compact footprint, no extra base slab, no annexes, no side buildings, no ground, no
> scenery, no text, no people, isolated on transparent background.

Prompts par objet (1×1 case, tous au même point de vue) : maison, tente, villa, temple, marché,
ferme, grenier, puits. Pour les bâtiments « grands » (villa, marché, ferme), insister :
« compact, small, simplified, same footprint as a small house ».

Sol (deux variantes à tester, sans épaisseur) :
> Seamless flat isometric diamond ground tile, grass texture, edge-to-edge, no thickness, no
> border, no dirt edge, perfectly flat top-down diamond, transparent outside the diamond.
Idem pour la route (une tuile « ligne droite » et une « croisement »).
Alternative si l'IA échoue 3 fois : sol généré en code dans Godot, IA réservée aux bâtiments.

### Étape 2 — Mesure automatique
Écrire `outils/traiter_sprites.py` (Python + Pillow, déjà dispo) qui, pour chaque image d'un
dossier : vérifie RGBA + transparence réelle, mesure la boîte englobante en % du cadre,
signale tout bâtiment hors de 55–75 % de largeur, ou dont le pied n'est pas centré
(centre du bas décalé de plus de 5 %), puis produit une planche de contrôle sur fond d'herbe
(grande et à 130 px). Sortie : tableau dans `JOURNAL_SCENARIO.md`.
Correction automatique permise : mise à l'échelle commune par catégorie, jamais de retouche
de pixels.

### Étape 3 — STOP : validation de Max
Présenter les planches. **Ne pas lancer la production.** Max choisit les images de référence
et valide ou refuse le style. Écrire `STYLE.md` (prompt commun final, réglages, références,
emprise cible) uniquement une fois que Max a dit oui.

### Étape 4 — Production (P6, seulement si Max a validé)
Générer les 33 sprites (+ variantes de route) avec le prompt figé de `STYLE.md`, 1 à 3 essais
par image, contrôle automatique par `traiter_sprites.py`. Lot de 8 à 10 images puis point
d'étape. Rangement final dans `godot/assets/sprites/` avec les identifiants de
`donnees_batiments.gd`. Mise à jour de `CREDITS.md` (outil, modèle, date).
Le passage du filtre de textures en lissé et l'adaptation des tests d'images
(`tests/test_images.gd` attend du 32×32) sont une session SÉPARÉE du code.

## 4. Fin de session
1. Résumé dans `JOURNAL_SCENARIO.md` : crédits dépensés / solde restant, images gardées / ratées,
   décisions de Max.
2. Message de commit proposé (pas de commit sans accord de Max pour les images).
3. Rappeler à Max : **date de renouvellement de l'abonnement Scenario** (résilier si la
   production est terminée).

## 5. Critères d'arrêt immédiat
- Coût par image > 10 CU, ou crédits restants < 400 CU.
- Le MCP renvoie des erreurs répétées (3 d'affilée) : s'arrêter, ne pas insister.
- Le résultat s'éloigne du style validé (dérive) : s'arrêter et demander.
