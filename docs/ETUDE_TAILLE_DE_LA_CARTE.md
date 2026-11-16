# Étude : agrandir la carte ? (2026-11-16)

Demande de Max : « ce qui m'embête c'est la taille de la carte, étudie le fait de l'agrandir énormément, légèrement ou
moyennement ». Rien n'est changé dans le jeu : mesures faites avec des tailles temporaires, puis tout remis à 48 × 48.

## 1. La carte actuelle plafonne déjà les bons joueurs (mesuré)
Joueur automatique, carte classique 48 × 48 (`REGLES.md` 17.9 et 18.1) :
- **Joueur rapide** : la carte est pleine entre l'an 7 et l'an 8 (22 560 âmes). Ses 6 parties finissent **toutes au même score,
  39 560** : il n'a plus rien à bâtir pendant les 2 à 3 dernières années.
- **Joueur lent** : il remplit la carte dans 2 parties sur 6 avant l'an 10.
- Conséquence : le meilleur joueur ne peut pas faire mieux qu'un bon joueur. Le score ne départage plus le haut du classement,
  et les paliers (jusqu'à 20 000 âmes) ont été calés sur ce plafond.

## 2. Ce que coûte une carte plus grande (mesuré, carte entièrement bâtie : le pire cas)
| Côté | Cases | × | Un mois de simulation | Écrire la sauvegarde | Lire la sauvegarde | Image affichée (médiane) |
|---|---|---|---|---|---|---|
| 48 (aujourd'hui) | 2 304 | 1 | 32 ms | 12 ms | 25 ms | 3,3 ms |
| 64 (légèrement) | 4 096 | 1,8 | 60 ms | 25 ms | 61 ms | (non mesuré) |
| 96 (moyennement) | 9 216 | 4 | 172 ms | 64 ms | 159 ms | 4,7 ms |
| 160 (énormément) | 25 600 | 11 | 625 ms | 198 ms | 472 ms | (non mesuré) |

Lecture :
- **L'affichage tient** : 700 appels de dessin quelle que soit la taille (seule la partie à l'écran est dessinée).
- **La simulation est le point faible** : elle grandit un peu plus vite que le nombre de cases. Le mois tombe toutes les
  10 secondes ; au-delà d'environ 50 ms, on sent un petit à-coup à chaque mois (à 96 : 172 ms, un vrai accroc ; à 160 : plus
  d'une demi-seconde). La sauvegarde de chaque mois s'y ajoute.
- Ces chiffres sont pour une carte **pleine** : en début de partie, une grande carte vide coûte bien moins.

## 3. Ce qu'il faudrait changer, selon la taille
| | Légèrement (64) | Moyennement (96) | Énormément (160) |
|---|---|---|---|
| Plafond d'âmes (estimé) | ~40 000 | ~90 000 | ~250 000 |
| Le joueur rapide la remplit-il en 10 ans ? | oui, vers l'an 8-9 | à peine, vers l'an 10 | jamais |
| À-coup de chaque mois (carte pleine) | léger | net : **optimisation obligatoire** | très fort : **refonte obligatoire** (mois découpé en plusieurs images) |
| Carte classique | agrandie autour de l'actuelle (comme 32 → 48 en V2) | idem | idem, mais quasi tout est neuf |
| Générateur de cartes | rien | plus de rochers, fleuve plus large ou deux fleuves | à repenser (sinon de grands vides) |
| Paliers, Colosse, score | ajouter 1 palier | ajouter 2 à 3 paliers, revoir les coûts du Colosse | tout recalibrer |
| Joueur automatique | son plan se répète déjà | idem, à vérifier | idem, mesures très longues (8 min pour remplir une carte) |
| Sessions estimées | 2 | 4 (dont 1 d'optimisation) | 7 ou plus |

## 4. Ce qui ne dépend pas de la taille
- Le joueur humain lent (le plus proche d'un débutant) finit souvent entre 6 000 et 17 000 âmes : il n'utilise même pas toute
  la carte actuelle. **L'agrandir ne change presque rien pour lui** ; ça compte pour les bons joueurs et pour la sensation
  d'espace (choisir où bâtir, ne pas voir le bord tout de suite).

## 5. Recommandation de Claude
**Moyennement : 96 × 96**, en 4 sessions, **après** le test des amis :
1. Optimiser le mois (viser moins de 50 ms sur une carte 96 pleine) : Opus / élevé.
2. Passer à 96 × 96 : carte classique agrandie autour de l'actuelle, générateur ajusté : Opus / élevé.
3. Paliers et Colosse recalibrés, mesurés avec le joueur automatique : Opus / moyen.
4. Contrôles (affichage, sauvegarde, captures) : Sonnet / moyen.

Pourquoi pas « légèrement » : le meilleur joueur bute encore sur le bord vers l'an 8-9. Pourquoi pas « énormément » : une partie
de 10 ans n'a pas le temps de remplir une carte 11 fois plus grande ; on paierait beaucoup de travail (et de lenteur) pour du vide.
Pourquoi après le test : le test de ce soir et celui des amis se font sur la carte actuelle ; leurs retours (« trop petit ? »,
« trop grand ? ») diront si c'est vraiment le bon chantier.

Correction faite au passage : poser un bâtiment relisait toute la ville pour les cadenas ; seul un terrain le fait maintenant
(remplir une carte 160 prenait 8 minutes à cause de ça).
