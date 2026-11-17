# Crédits

## Code
- Jeu écrit en GDScript avec **Godot 4.7.1** (licence MIT).
- Tests : **GUT 9.7.1** (licence MIT).

## Images (`godot/assets/sprites/`)
- **22 sprites de bâtiments en gravure (nuit du 2026-11-06, branche `pc-gravure`, propositions à valider
  par Max)** : générés avec **Scenario** (modèle *GPT Image 2.5 Flare*, qualité *low*, 1024 × 1024, fond transparent),
  puis décalés et réduits à 256 × 256 par `godot/outils/preparer_sprites.py` (aucune retouche de pixels).
  Prompts : `godot/outils/prompts_gravure.json` et `PROMPTS_IMAGES.md`. Originaux : `assets_ia/proposes/`.
  *Licence : droits d'usage des images générées à vérifier par Max selon son abonnement Scenario.*
- **Variantes** des habitations (`tente_2`, `maison_2`, `villa_2`, `villa_3`, `domus_2`, `palais_2`) : mêmes outils et même modèle, même nuit.
- **Le sol** (terre des morts, fleuve d'Oubli, rochers, chemins, terrains nus) est désormais **dessiné par le code**
  (`game/dessin_de_la_carte.gd`) : il appartient au projet. Les anciens fichiers `herbe`, `eau`, `rocher`, `route`,
  `parcelle` (PixelLab, 32 × 32) ne sont plus affichés.
- Ce qui suit décrit l'**ancien** jeu en pixel art (avant la nuit du 2026-11-06) :
- **21 images générées avec PixelLab** : herbe, eau, rocher, route, parcelle,
  tente, maison, villa, domus, palais, ferme, grenier, marché, puits, fontaine,
  thermes, temple, grand temple, école, théâtre, arène.
  *Licence : à vérifier par Max selon son abonnement PixelLab* (droits d'usage
  commercial des images générées).
- **6 images dessinées par du code** (S13) : petit autel, bassin public, bains
  publics, forum, odéon, poste de vigiles. Script : `godot/outils/dessiner_sprites.py`
  (Python + Pillow, outil de développement seulement, pas dans le jeu). Elles
  appartiennent au projet. Elles pourront être remplacées par des images PixelLab
  (prompts dans `PROMPTS_IMAGES.md`).

## Nuit 3 (2026-11-09) : interface, décor, accroche
- **18 icônes de l'interface** (`godot/assets/interface/`, 3 planches), **11 éléments de décor**
  (`godot/assets/decor/`, 2 planches) et **l'image d'accroche** du menu principal (`godot/assets/interface/accroche.jpg`) :
  générés avec **Scenario** (*GPT Image 2.5 Flare*), découpés par `godot/outils/decouper_planche.py`. Originaux et
  image d'accroche de réserve : `assets_ia/proposes_v2/`. *Licence : comme les sprites, à vérifier par Max.*
- **Matière de l'interface, mini-carte, pictogrammes, étalonnage, fumées, chauves-souris** : dessinés par le code.
- **Ancienne ambiance sonore** `ambiance.wav` (nuit 3, plus jouée depuis la mission audio, gardée pour comparer) : synthèse par `godot/outils/creer_sons.py --ambiance` (appartient au projet).

## Sons (`godot/assets/sons/`)
- **12 bruitages générés avec Scenario (modèle Mirelo SFX) et choisis à l'écoute par Max** (G5, 2026-11-07) :
  pose, démolition, évolution, feu, alerte, clic, victoire, défaite, éboulement, contagion, débordement, feu éteint.
  *Licence : droits d'usage des sons générés à vérifier par Max selon son abonnement Scenario.*
  (Les versions S14 de ces bruitages, faites par synthèse avec `godot/outils/creer_sons.py`, ont été remplacées.)
- **Mission audio (2026-11-17), tout par synthèse avec `godot/outils/creer_audio.py`** (Python + numpy, aucun
  échantillon extérieur, aucun modèle d'IA, aucune œuvre imitée) ; ils appartiennent au projet :
  - musique (`musique/`) : 2 lits (écran titre, ville), 11 phrases (piano, cordes, cloches, chœur), motifs du Roi et du Colosse ;
  - ambiance (`ambiance/`) : vent, fleuve, 5 événements rares ;
  - 13 bruitages : sélection (2), fenêtres (2), curseur, nouvel an, décret tenu, décret raté, sacrifice, contrôle,
    palier, repos, réveil.
- **Morceaux de musique (2026-11-17, après l'écoute de Max)** : `musique/piste_titre.mp3`, `piste_calme.mp3`,
  `piste_ville.mp3`, `piste_crise.mp3`, générés par **Google Lyria 3.5** via Scenario (texte → musique, 16 crédits
  chacun, 64 en tout), à partir de descriptions écrites pour le projet (aucun titre, aucun compositeur ni aucun jeu
  cité). Les 2 lits et 11 phrases de synthèse ne sont plus joués (gardés pour comparer).
  *Licence : conditions de l'API Gemini de Google (https://ai.google.dev/gemini-api/terms) et abonnement Scenario ;
  à relire par Max avant une sortie commerciale.*
- `musique.wav` (S14, synthèse) n'est plus jouée depuis le 2026-11-07.

Aucune image, aucun nom ni aucun son ne vient de Caesar III ou d'un autre jeu.

## Dessiné par le code (nuit du 2026-11-06)
Le sol, le fleuve, les rochers, l'herbe et les fleurs, les os, les cristaux, la falaise, les rochers flottants, la brume, les lueurs,
les lucioles, les âmes errantes, la vignette, l'icône du jeu (`assets/icone/icone_gravure_256.png`, faite avec le sprite du sanctuaire)
et le curseur de souris sont dessinés par du code du projet : ils lui appartiennent.

## G3 « bâtiments » (2026-11-07)
14 images de plus générées par Max via Scenario (GPT Image 2.5 Flare, prompts dans
`godot/outils/prompts_gravure.json`) : nouvelles silhouettes de `ecole`, `forum`, `vigiles`,
`temple`, `grandTemple`, `arene`, `odeon` et variantes `fontaine_2`, `bassin_2`, `petitAutel_2`,
`temple_2`, `thermes_2`, `ecole_2`, `theatre_2`. Choisies par Max sur 28 propositions
(planche : `assets_ia/g3/_planche.png`). Anciennes images : `assets_ia/proposes/*_avant_g3.png`.

## G5 « sons » (2026-11-07)
Les 8 bruitages synthétisés (S14) sont remplacés par des sons générés par Max via Scenario
(Mirelo SFX 2.0, texte → son), et 4 sont ajoutés pour les aléas (éboulement, contagion,
débordement, feu éteint). Choisis par Max à l'écoute (`assets_ia/g5/ecoute.html`, hors git).
Les anciens sons restent dans l'historique git ; `godot/outils/creer_sons.py` ne sert plus.

## Nuit 4 (2026-11-16/17) : services, décor, îlot, accroche
- 40 images générées avec Scenario (GPT Image 2.5 Flare), 119 crédits : services (`godot/assets/sprites/*_n4*.png`), rochers et
  décors de lande (`godot/assets/decor/`), îlot flottant (`godot/assets/monde/ilot_1.png`) et nouvelle accroche du menu
  (`godot/assets/interface/accroche.jpg`, retouche de l'ancienne). Registre : `experimentation_visuelle/scenario/mission_nuit4/REGISTRE.md`.
  *Licence : comme les autres images Scenario, à vérifier par Max.*
