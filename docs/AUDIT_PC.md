# Audit « héritage mobile » (2026-12-01)

Demande de Max : le jeu a commencé sur téléphone, où tout devait être à l'écran (pas de survol, peu de place, gros
boutons pour le doigt). Sur PC, ces contraintes n'existent plus. Voici ce qui en reste, et ce que je propose.
Déjà corrigé ce matin : panneau des objectifs en bref, 2 alertes à l'écran, marques à la demande, fenêtres Alertes /
Objectifs / Bâtiments détruits, pause à chaque menu.

## A. Ce qui change le plus l'impression de « brouillon »

1. **Toute l'interface est agrandie 2,25 fois** (`game/affichage.gd`, `ECHELLE_INTERFACE`). C'est la mise en page du
   téléphone : l'écran utile ne fait que 853 × 480 « points », alors un texte de 11 points fait 25 pixels en 1920 × 1080.
   Les barres, panneaux et boutons prennent donc une grande part de l'écran.
   **Proposition** : un réglage « Taille de l'interface » dans les Options (Petite / Moyenne / Grande), avec Moyenne
   ≈ 1,75 par défaut (au lieu de 2,25) : environ 30 % de place gagnée pour la carte. À vérifier en 1280 × 720, où le
   texte devient plus petit.
2. **Trop de systèmes de messages qui « poppent »** : pastilles du journal (bas droite), cartes d'annonce (haut),
   parchemin du Roi, alertes, bulle du tutoriel, chiffres qui montent de la carte, onde du palier. Sur téléphone,
   il n'y avait pas de journal à consulter facilement ; sur PC, si.
   **Proposition** : les pastilles ne servent plus qu'aux messages graves ; tout le reste va au journal, dont le
   bouton s'allume (« ! ») quand il y a du nouveau. Les cartes d'annonce (palier, étage du Colosse) restent, une à la
   fois.
3. **« Nouveaux bâtiments : Puits, Bassin, Fontaine et 14 autres »** (ta capture) : sur téléphone, c'était le seul
   moyen de le dire.
   **Proposition** : plus de pastille ; un point lumineux « nouveau » sur l'onglet de la catégorie concernée (en bas)
   et sur chaque bâtiment nouveau dans le plateau, jusqu'à ce qu'on le survole ; une ligne au journal.

## B. Ce qui est fait pour le doigt et peut être plus fin à la souris

4. **Le zoom de départ est réglé pour viser une case au doigt** (`TAILLE_CASE_CONFORTABLE` = 52 points : « en dessous
   de 40, un doigt ne vise plus »). À la souris, on vise très bien plus petit.
   **Proposition** : démarrer plus loin (≈ 36) : on voit plus de ville d'un coup.
5. **Mini-carte : boutons « + » et « − » de zoom** : utiles au doigt ; la molette fait la même chose.
   **Proposition** : les retirer (garder « recentrer » et l'œil).
6. **« Nouvelle partie » dans l'aide se confirme en touchant deux fois le même bouton** (« un premier toucher arme
   le bouton »). **Proposition** : une vraie fenêtre de confirmation, comme ailleurs.
7. **La fiche d'un bâtiment** se ferme en « touchant le vide ». À la souris, c'est surprenant de fermer en cliquant
   la carte (on voulait peut-être juste cliquer ailleurs). **Proposition** : Échap, clic droit ou la croix ; un clic
   sur un autre bâtiment change de fiche.

## C. Ce que le PC permet en plus (le téléphone ne pouvait pas)

8. **Le survol** : sur téléphone, toute info devait être écrite à l'écran. Sur PC, plusieurs nombres peuvent passer
   dans une bulle au survol : les variations de la barre du haut (+1 017, −22…), le détail de la colère, les notes du
   panneau.
9. **Le clavier** : il n'y a que les flèches/ZQSD, + −, Espace, 1, 2, Échap, F11, F (Finances) et Ctrl+Z.
   **Proposition** : une touche par catégorie de construction, une pour Démolir, une pour le journal (J), les
   objectifs (O), l'aide (F1), la vitesse 3, et la liste des touches dans l'aide.
10. **Pause quand la fenêtre du jeu perd le focus** (Alt+Tab) : courant sur PC, à mettre dans les Options.

## D. Technique (sans effet visible immédiat)

11. Le moteur de rendu est « Compatibilité » (choisi pour Android). Sur PC, « Forward+ » permettrait plus d'effets
    de lumière, mais il faudrait revérifier tous les shaders : à garder pour plus tard.
12. Restes sans effet : l'imitation du clic par un toucher d'écran, la sauvegarde quand « l'appli passe à
    l'arrière-plan », des commentaires qui parlent encore du doigt. À nettoyer en passant.
