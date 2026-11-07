# Conception — G3 « Bâtiments » (glow up n°2, chantier 3)

*Écrit le 2026-11-07, branche `pc-gravure`. Proposition de Claude ; Max a tranché : tout reste
dans une case.*

## Intention
Plusieurs bâtiments sont encore de simples boîtes (effet « cube »), douze n'ont aucune
variante, et les monuments ne se distinguent pas d'un puits. But : des silhouettes
reconnaissables de loin, moins de répétition dans les quartiers, des monuments imposants.

## Non-objectifs
- **Aucune règle ne change** ; `sim/` et `data/` ne bougent pas. Simulation identique.
- **Tout reste dans une case**, à l'image comme à l'écran (décision de Max) : pas
  d'agrandissement des monuments à l'affichage. La prestance vient de la **hauteur** et de la
  silhouette, dans la case (largeur 65 % de l'image, hauteur jusqu'à 95 %, comme les autres).
- Pas de nouveau style : même gravure, même modèle (GPT Image 2.5 Flare, low, 1024², fond
  transparent), même bloc de prompt commun et de style (`godot/outils/prompts_gravure.json`).

## Ce qui est décidé
1. **Redessiner les boîtes** (nouvelle image principale) :
   - Salle des registres (`ecole`) : tour d'archives à étages, rouleaux et casiers.
   - Tribunal des âmes (`forum`) : balance géante sous un portique d'os.
   - Poste des gardiens (`vigiles`) : tour de guet étroite surmontée d'une lanterne turquoise.
   - Sanctuaire (`temple`) : flèche fine, parvis de dalles.
2. **Monuments plus imposants** (nouvelle image principale, dans la case) : Grand sanctuaire
   (`grandTemple`, aujourd'hui trop petit), Fosse des spectres (`arene`), Salle des murmures
   (`odeon`). Tribunal : déjà au point 1.
3. **Une variante** (`_2`) pour les services souvent posés qui n'en ont pas : `fontaine`,
   `bassin`, `petitAutel`, `temple`, `thermes`, `ecole`, `theatre`.

## Façon de faire
- 2 propositions par objet (14 objets, 28 images, 56 crédits) ; Max choisit sur une planche.
  Un objet refusé a droit à un 3e essai. **Plafond : 45 images / 90 crédits.**
- Les images retenues passent par le même traitement que la nuit 2 (65 % de large, pied en bas,
  256 px) ; les anciennes images restent dans `assets_ia/` (rien n'est effacé).
- Une variante n'est gardée que si on la distingue de l'image principale à la taille du jeu.

## Vérification
Planche de comparaison (ancien / propositions, taille réelle du jeu), captures de la belle
ville avant / après, tests (images présentes, variantes déclarées), simulation identique, perf.
