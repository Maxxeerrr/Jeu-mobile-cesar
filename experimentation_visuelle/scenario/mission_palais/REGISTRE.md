# Registre Scenario — mission « palais signatures » (15 novembre 2026, fin de l'étape 3)

Plafond de la mission : 144 crédits (300 sur les deux missions). Compteur Scenario (projet, depuis le 1er novembre) :
**667 au départ**, **703 à la fin** : **36 crédits dépensés** (vérifié avec l'outil `usage` de Scenario, pas estimé).
Cumul des deux missions : 156 + 36 = **192 / 300** ; restant : **108**.

Modèle : GPT Image 2.5 Flare, 1024 × 1024, fond transparent, qualité moyenne : 3 crédits par image (estimation à blanc
vérifiée). Textes : `prompts.py` (base : le texte commun de la mission de nuit ; un palais signature « remplit sa case »
et « n'est pas une tour »). Téléchargement : `telecharger.py` (adresses du CDN de Scenario seulement, accord de Max).

| Lot | Contenu | Images | Crédits | Retenues | Intégrées |
|---|---|---|---|---|---|
| 1 | 4 palais signatures × 2 propositions (a, b) | 8 | 24 | 3 (os a, cuivre b, roc b) | 3 |
| 2 | 2 ruines du roc | 2 | 6 | 2 | 2 |
| 3 | palais d'ardoise, 2 nouvelles propositions (c, d) | 2 | 6 | 1 (ardoise c) | 1 |
| **Total** | | **12** | **36** | **6** | **6** |

Choix :
- **os a** (halle à côtes d'os et dôme) plutôt que b : plus de bougies, portail plus net.
- **cuivre b** plutôt que a : cuivre moins turquoise. Mesuré avec le calque des fenêtres : 0,03 % de pixels pris pour une
  « fenêtre turquoise » (a : 0,19 %) ; le turquoise est réservé aux services (D5).
- **roc b** plutôt que a : deux aiguilles plus hautes, porte encadrée de piliers éclairés.
- **ardoise c** : la b (couronne de flèches, retenue d'abord) se confondait en jeu avec les maisons gothiques voisines,
  elles aussi hérissées de flèches. La c (donjon de pierre pâle, UNE flèche de fer en cage) se lit au premier coup d'œil.

Écartées (gardées dans `brut/`, non versionnées) : os b, ardoise a, ardoise b, ardoise d, cuivre a, roc a.
Planche de contrôle : `../../captures/fin_etape_3/assets_palais.png`.
