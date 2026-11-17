# Bilan de la mission audio (17 novembre 2026)

Branche **`audio`** (partie de `nuit-4-glow-up`), **un commit local, rien n'est poussé**. Audit préalable : `AUDIO_AUDIT.md`.
**Aucun crédit payant dépensé** : tout est fabriqué par synthèse, par le code.

> **Important :** je ne peux pas écouter. J'ai **mesuré** les niveaux, les crêtes, les coutures des boucles et le
> déclenchement de chaque son. Savoir si c'est **beau**, si le mélange est réussi, si l'univers se reconnaît les yeux
> fermés : ça dépend **de ton écoute** (§7).

## 1. Ressources créées (toutes par `godot/outils/creer_audio.py`, synthèse, propriété du projet)

| Famille | Fichiers (`godot/assets/sons/…`) | Contenu |
|---|---|---|
| Musique | `musique/lit_titre.wav`, `musique/lit_ville.wav` (48 s, bouclent sans couture) | titre : chœur fermé « oh » sur ré et la, bourdon, ombre de mi bémol ; ville : cordes graves en ré qui glissent vers si bémol et reviennent |
| | `musique/phrase_*.wav` (11) | piano feutré (4), cordes (2), cloches (2), clochettes, chœur (2) ; chacune avec sa réverbération de pierre |
| | `musique/motif_roi.wav`, `musique/motif_colosse.wav` | **le Roi** : ré, fa, mi, mi bémol, ré (chœur + piano + glas) ; **le Colosse** : quintes graves qui montent aux cloches, chœur ouvert, grondement |
| Ambiance | `ambiance/vent.wav` (48 s), `ambiance/fleuve.wav` (32 s), en boucle | vent de lande en rafales + souffle surnaturel ; fleuve lointain avec clapotis |
| | `ambiance/evt_*.wav` (5) | craquement de pierre, grondement, souffle, écho de cloche, plainte du Colosse |
| Bruitages | `selection`, `selection_service`, `fenetre_ouvre`, `fenetre_ferme`, `curseur`, `nouvel_an`, `decret_tenu`, `decret_rate`, `sacrifice`, `controle`, `palier`, `repos`, `reveil` | voir §2 |

Total : 48 Mo de WAV sources (24 kHz, 16 bits) ; Godot les compresse à l'import (QOA) : **le `jeu.exe` ne grossit que de 11 Mo** (116 → 128 Mo).
Les **12 bruitages de G5** que tu avais choisis (pose, démolition, évolution, feu…) **n'ont pas été touchés**.

## 2. Ce qui sonne en jeu, et quand

| Moment | Son |
|---|---|
| Écran titre | thème « titre » (lit + phrases du titre), le **motif du Roi** après 2,5 s |
| On entre dans la ville | fondu de 4 s vers le thème « ville » ; une phrase toutes les 10 à 32 s de silence, jamais l'une des 3 dernières |
| En fond, toujours | vent + fleuve (plus bas) ; un événement rare toutes les 20 à 50 s, hauteur et volume variés |
| Clic sur une case | `selection` (maison, route, vide) ou `selection_service` (un service : petite lueur en plus) |
| Fenêtres (menu, aide, options, crédits…) | `fenetre_ouvre` / `fenetre_ferme` |
| Curseur de volume | `curseur`, plus aigu quand le volume monte : on entend son réglage |
| Mois 1 | `nouvel_an` (cloche grave), puis 2 s après le **motif du Roi** qui annonce le décret |
| Décret jugé | `decret_tenu` (sceau + quinte de cloches) ou `decret_rate` (glas qui grince) |
| Sacrifice payé, contrôle du Roi, palier atteint | `sacrifice` (pièces dans le vide), `controle` (deux coups de bâton + murmure), `palier` (chœur + cloche) |
| Étage du Colosse bâti | **motif du Colosse** (avant : le bruitage `evolution`) |
| Mise au repos / réveil | `repos` (souffle qui descend) / `reveil` (qui remonte) |
| Imprévus, fin de partie, pose, démolition, montée d'une maison | comme avant (G5) |

Règles anti-cacophonie : au plus **3 bruitages par mois**, décalés de 0,35 s, les plus importants d'abord ; un même
bruitage n'est pas rejoué à moins de 0,08 s ; pendant un motif, le lit baisse de 7 dB et les phrases se taisent.

## 3. Modifications techniques

| Fichier | Changement |
|---|---|
| `godot/game/sons.gd` | réécrit autour de l'existant : **bus Musique / Ambiance / Effets** (créés au démarrage) + **limiteur** sur Master ; 6 voix ; anti-répétition ; variation de hauteur ±4 % sur les sons fréquents ; `jouer_en_suite`, `jouer_le_theme`, `jouer_un_motif`, `tout_arreter` ; `bruitages_du_mois` lit aussi décret, palier, contrôle, sacrifice, nouvelle année (fonction pure, testée) |
| `godot/game/musique.gd` (nouveau) | lits en fondu enchaîné, phrases au hasard avec mémoire, motifs, son propre hasard (jamais celui de la partie) |
| `godot/game/ambiance_sonore.gd` (nouveau) | nappes vent + fleuve, événements rares |
| `godot/game/reglages.gd`, `menus.gd` | curseur **« Musique »** dans les Options (défaut 0,7) ; les anciens fichiers de réglages se lisent toujours |
| `godot/game/fenetre.gd` | son à l'ouverture et à la fermeture |
| `godot/game/scene_jeu.gd` | accroches : thème selon l'écran titre, sélection, repos, Colosse, sons du mois ; `quitter()` arrête les sons longs une image avant de fermer (sinon fuite mémoire signalée par Godot) |
| `godot/outils/creer_audio.py` (nouveau) | fabrique tous les sons et mesure (`--mesurer`) |
| `godot/outils/apercu_audio.py` (nouveau) | simule quelques minutes de jeu, mesure le mélange, écrit un fichier à écouter |
| `godot/outils/ecoute_audio.tscn` / `.gd` (nouveau) | **scène d'écoute** (§7) |
| `godot/outils/verifier_audio.gd` (nouveau) | joue la vraie scène et vérifie chaque déclenchement |
| `godot/tests/test_sons.gd` | 10 tests de plus |
| `CREDITS.md`, `TODO.md` (24, 25), `ROADMAP.md` (G5), `AUDIO_AUDIT.md`, ce bilan | documentation |

**Pas touché** : `godot/sim/`, `godot/data/`, `REGLES.md`, la sauvegarde et son format (vérifié avec `git diff` : aucune ligne).

## 4. Tests et mesures

| Vérification | Résultat |
|---|---|
| Tests GUT | **716 / 716** (706 + 10 nouveaux) |
| Projet sans erreur (`--headless --quit`) | OK |
| Sauvegarde (`verifier_sauvegarde.gd`) | « ville identique après relance » |
| Déclenchements dans le vrai jeu (`verifier_audio.gd`) | **12 / 12** : thème titre, motif du Roi, thème ville, vent et fleuve, sélection d'un service, repos, réveil, fenêtre ouverte, fenêtre fermée, motif du Colosse, nouvelle année |
| Coutures des boucles | saut à la couture plus petit que les pas ordinaires du son (−6 à −17 dB) : **pas de clic attendu** |
| Niveaux du mélange (aperçu de 3 min, volumes par défaut) | ville **−25,1 LUFS**, titre **−24,5 LUFS** (référence pour un jeu PC : −24 ± 2) ; crêtes −7,5 et −10,5 dB : **aucune saturation**, le limiteur n'a rien à faire |
| Performance (même scène, son en marche puis coupé) | 30,3 ms contre 30,4 ms par image : **coût du son invisible** |
| Fuites mémoire à la fermeture | celles du son corrigées (vérifié) ; il reste une fuite de **texture** qui existait déjà avant (TODO 24) |
| `jeu.exe` | refait avec le son (8 h 44) |

## 5. Problèmes restants

- **Rien n'a été écouté.** Le timbre du piano, du chœur et des cloches est fait par calcul : il peut sonner « synthétique ».
- Le **chœur** est la partie la plus fragile de la synthèse (une voix chantée est difficile à imiter par le calcul).
- Les deux **lits** durent 48 s : avec les phrases par-dessus, la boucle ne devrait pas se remarquer, mais à vérifier en jouant longtemps.
- 48 Mo de WAV dans le dépôt git (pas d'encodeur Ogg disponible sans nouvelle dépendance).
- Les **anciens** `ambiance.wav` et `musique.wav` restent sur le disque (TODO 25).

## 6. Pour revenir en arrière

Tout est dans un seul commit sur la branche `audio` : `git switch nuit-4-glow-up` remet le jeu comme avant.
Pour garder le reste mais retrouver l'ancien bruitage du Colosse : remettre `sons.jouer("evolution")` dans `batir_l_etage_du_colosse`.

## 7. Ce que tu dois écouter toi-même (≈ 15 minutes, au casque puis sur les enceintes)

1. **`audio_apercu/apercu_titre.wav`** (2 min) et **`audio_apercu/apercu_ville.wav`** (3 min) : le mélange tel que le jeu
   le produit, volumes par défaut. *Est-ce qu'on reconnaît l'univers les yeux fermés ? Trop triste, trop vide, trop chargé ?*
2. **La scène d'écoute** : ouvrir `godot/outils/ecoute_audio.tscn` dans Godot, puis F6. Un bouton par son ; les thèmes y
   jouent « en vrai » (lit + phrases au hasard). Bouton « ancienne ambiance.wav » pour comparer avec la nuit 3.
3. Les **deux motifs** (Roi, Colosse) : sont-ils reconnaissables ? Le Roi est-il assez inquiétant, le Colosse assez grand ?
4. Les **bruitages d'interface** (sélection, fenêtres, curseur) : discrets ou agaçants à la 50ᵉ fois ?
5. **En jouant** (`builds/jeu.exe`, 10 min) : la musique gêne-t-elle ? les sons du mois s'empilent-ils ?

## 8. Recommandations pour la suite

- **Après ton écoute**, me dire pour chaque groupe : garder / refaire / supprimer. Je retouche la synthèse (gratuit).
- Si le **piano ou le chœur** sonnent trop « synthétiques » : on peut garder la structure (lits, phrases, motifs) et
  remplacer seulement ces fichiers par des versions générées avec Scenario (MiniMax Music, ElevenLabs Music, Mirelo SFX).
  **Cela coûte des crédits : uniquement avec ton accord.** La structure est faite pour : il suffit de remplacer les WAV.
- Plus tard : une couche de musique qui **change avec la ville** (plus de phrases quand la ville brille, plus sombre en
  disette) : la structure le permet sans rien changer aux règles.

## 9. Retouche après ton écoute (17 novembre, suite)

Ton retour : *musique trop plate, sauf le Colosse (les cloches) ; il faut un twist, ça ne donne pas envie de jouer.*

| Quoi | Résultat |
|---|---|
| Choix | le modèle le moins cher (Google Lyria 3.5 via Scenario), un essai validé par toi, puis 3 morceaux |
| Crédits | **64** (4 × 16), rien d'autre |
| Morceaux (`godot/assets/sons/musique/`) | `piste_titre` (majestueux, chœur qui monte), `piste_calme` (début de partie, dépouillé), `piste_ville` (ton essai : pulsation 76, cloches, mélodie à la flûte grave), `piste_crise` (glas, tambours en battement de cœur, accord de mi bémol qui ne se résout pas) ; ≈ 2 min chacun, ré mineur avec le même « accord qui grince » |
| Ce qui change en jeu | la musique suit la ville : **calme** avant le premier palier, **vie** ensuite, **crise** pendant une famine ou une révolte. La crise arrive tout de suite (fondu de 4 s) ; les autres changements attendent la fin du morceau (pas de mélodie coupée). Les motifs du Roi et du Colosse restent par-dessus (le morceau baisse de 7 dB) ; le motif du Roi ne joue plus seul sur l'écran titre (le morceau du titre le remplace) |
| Niveaux | morceaux mesurés à −10,8 / −11,5 / −10,8 / −11,6 LUFS, ramenés chacun à **−20 LUFS** par un gain dans `musique.gd` (un peu plus présent que l'ancien lit, −23) |
| Code | `game/musique.gd` réécrit (morceaux au lieu de lit + phrases) ; `sons.gd` : `regler_l_humeur` ; `scene_jeu.gd` : `_regler_l_humeur_de_la_musique` (lit `ville.palier`, `ville.mois_de_famine`, la révolte du rapport : rien n'est décidé) ; scène d'écoute (boutons calme / vie / crise, « ancienne musique ») ; `verifier_audio.gd` |
| Vérifications | tests **717 / 717** ; projet sans erreur ; `verifier_audio` **15 / 15** (dont : calme au début, crise immédiate, fin de crise à la fin du morceau) ; sauvegarde « ville identique après relance » ; temps par image 30,4 ms avec le son, 30,3 sans ; `jeu.exe` refait (139 Mo) |
| Pas touché | `sim/`, `data/`, `REGLES.md`, la sauvegarde ; les ambiances et bruitages |

**Pas vérifié (je ne peux pas écouter)** : que les morceaux calme, crise et titre suivent bien leur description ; que le
retour au début d'un morceau ne s'entende pas trop (chaque morceau finit en s'éteignant, puis repart) ; l'équilibre
morceau / motifs / bruitages. Licence : conditions de l'API Gemini, à relire avant une sortie commerciale.
