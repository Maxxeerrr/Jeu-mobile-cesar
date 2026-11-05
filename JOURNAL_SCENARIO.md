# Journal du banc d'essai des images (P4)

## Tour 2 — 2026-11-05
- Images générées par Max (l'après-midi, hors de cette session), données à Claude
  dans la conversation, rangées dans `assets_ia/tour2/` (dossier ignoré par git).
- Crédits dépensés : non connus de Claude (générées par Max).
- Contrôle : `python godot/outils/traiter_sprites.py assets_ia/tour2`
  → planches `assets_ia/tour2/planches/planche_grande.png` et `planche_taille_jeu.png`.

| Image | Taille | Transparente | Largeur | Hauteur | Pied (décalage) | Verdict |
|---|---|---|---|---|---|---|
| ferme | 1024×1024 | oui | 92 % | 70 % | -2.8 % | trop large (> 75 %) |
| maison | 1024×1024 | oui | 68 % | 67 % | -1.6 % | ok |
| marche | 1024×1024 | oui | 89 % | 75 % | +2.4 % | trop large (> 75 %) |
| temple | 1024×1024 | oui | 76 % | 81 % | +2.3 % | trop large (> 75 %) |
| tente | 1024×1024 | oui | 63 % | 67 % | +1.3 % | ok |
| villa | 1024×1024 | oui | 94 % | 77 % | -5.5 % | trop large (> 75 %), pied décalé |
| herbe | 1024×1024 | oui | 84 % | 58 % | +0.1 % | sol (largeur non jugée) |
| route | 1024×1024 | oui | 90 % | 57 % | +0.0 % | sol (largeur non jugée) |

### Observations (avis de Claude, la décision reste à Max)
- **Style :** cohérent sur les 8 images (peint, lisse, lumière chaude en haut à gauche,
  sable et terre cuite).
- **Emprise :** maison et tente dans la cible ; temple juste au-dessus (socle à
  marches) ; ferme, marché et villa sont des petits domaines (champ et clôture,
  étals et dallage, jardin et cyprès) qui ne tiennent pas dans une case.
- **Sol :** herbe et route sont des dalles avec épaisseur (tranche de terre sous
  l'herbe, bord épais de la route), et plus « rondes » qu'un losange 2:1
  (rapport largeur/hauteur ≈ 1,5 au lieu de 2). Elles ne se raccorderaient pas.

### Décision de Max
- **Style validé, à recadrer** (2026-11-05) : ferme, marché, villa et temple à regénérer plus compacts (1 case) ; le sol sera dessiné par le code ou regénéré plat. Recopié dans `ROADMAP.md` (🔸 P4) et `STYLE.md`.
