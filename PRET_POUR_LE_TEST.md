# Ce qui manque pour lancer le test des amis

Écrit le 2026-11-16 (heure d'autonomie de Claude, 11 h 56 – 12 h 56). Ordre = priorité : chaque ligne suppose les précédentes.
Les numéros J renvoient à `ROADMAP.md` ; les règles à `REGLES.md` section 17.

| # | Ce qu'il faut | Pourquoi c'est bloquant | Modèle / effort | État |
|---|---|---|---|---|
| 0 | **⚠ Obéir aux décrets nuit au joueur lent** (`REGLES.md` 17.10) : mesurer caprice par caprice (Gardiens et Silence soupçonnés), puis ajuster | Un débutant qui obéit au Roi voit sa ville s'effondrer : il ne comprendra pas pourquoi | Opus / élevé | **trouvé et corrigé** dans l'heure : c'était Silence (plus de Puits pendant un an). Les Puits sont de nouveau permis ; obéir rapporte (`REGLES.md` 17.10) |
| 1 | **Fin à l'an 10, paliers, score** dans la simulation (J6) | Sans ça, le jeu s'arrête encore à 5 000 âmes | Opus / moyen | **fait** (simulation, sauvegarde, tests) |
| 2 | **Le Colosse dans la simulation** : étages payés, 6 bonus (J7) | C'est l'objectif de long terme et le gros du score | Opus / élevé | **fait** (simulation, bouton dans le panneau ; mesure en cours) |
| 3 | **Aide « But du jeu »** : 10 ans, score, paliers, décrets, sceaux, Colosse | Tes amis doivent comprendre seuls ce qu'ils cherchent | Sonnet / moyen | **fait** (section « Le but du jeu » en tête de l'aide) |
| 4 | **Tutoriel** : l'accueil et la fin parlent du score et du Colosse | Le premier écran doit dire le but en une phrase | Sonnet / moyen | **fait** (accueil et fin du tutoriel) |
| 5 | **À l'écran (J8)** : carte du décret, palier dans la barre, bouton « Bâtir l'étage », Colosse dessiné sur la carte, écran de fin avec score et meilleur score | Sans affichage, décrets et Colosse sont invisibles | Opus / moyen | **en partie** : carte du décret, palier, score, bouton de l'étage, écran de fin, meilleur score, messages du journal faits. Colosse dessiné sur son îlot au bord de la carte (style B à la hache choisi par Max, 6 étages) : **fait** |
| 6 | **Décrets plus durs (J5)** : cibles qui grandissent avec la ville et les années, mesurées | Sinon le Colosse complet est gratuit (8 sceaux sur 9 en jouant) | Opus / élevé | **fait et mesuré** (`REGLES.md` 17.9) ; Ville vivante et Grande ville à revoir après le test |
| 7 | **Mesure de l'équilibre du Colosse** : coûts des étages, bonus « petits » | Bonus trop forts = jeu trop facile | Sonnet / élevé | **mesuré** (17.9) : bon écart entre joueurs ; à revoir avec les vrais retours |
| 8 | **Blocage faute de travailleurs** (`TODO.md` point 12) : au moins une alerte « bâtiment à l'arrêt » | Un ami bloqué sans comprendre arrête de jouer | Sonnet / moyen | **fait** : message du journal (quel bâtiment, ce qu'il manque, comment s'en sortir) |
| 9 | **Barre du haut allégée + bâtiments sous cadenas** (J10, J11, plans déjà écrits) | Un débutant voit trop de choses au début | Opus / élevé (deux sessions) | **cadenas faits** (J10, `REGLES.md` 18 ; le joueur rapide grandit 12 mois plus lentement, à décider) ; barre du haut : à faire |
| 10 | **🔸 Max joue deux parties à la main** (J13) | Vérifier le rythme réel et le plaisir avant les amis | Max | à faire |
| 11 | **Kit de test (J14)** : `jeu.exe`, fichier « bilan de partie » écrit par le jeu, fiche de questions, message neutre | Recueillir des retours comparables | Sonnet / moyen | **brouillon fait** (`test_amis/`, bilan écrit par le jeu) ; reste à zipper avec le `jeu.exe` final |

**Réglé (Max, 2026-11-16) : un mois dure maintenant 10 secondes, soit 20 minutes pour 10 ans.** Question d'origine : un mois dure 5 secondes à la vitesse ×1
(`data/donnees_temps.gd`), donc **les 10 ans défilent en 10 minutes** sans pause (5 minutes en ×2). Avec la fin à
l'an 10, une partie est peut-être trop courte, ou trop pressée pour un débutant. À juger en J13 (ta partie à la main) :
garder, ou allonger le mois (par exemple 10 secondes).

**Fait en plus le 2026-11-16 :** des cartes différentes à chaque partie (`REGLES.md` section 19) ; la carte classique reste le
choix par défaut pour comparer les scores entre amis.

**Peut attendre après le test :** les trois difficultés (J9), les sons, Steam, la carte différente à chaque partie,
le visuel des bâtiments.
