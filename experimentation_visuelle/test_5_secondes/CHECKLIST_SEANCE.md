# Checklist de séance : test C2 des 5 secondes (à cocher au fur et à mesure)

**Nature du test** : uniquement un test de **perception visuelle** à partir d'une image affichée **5 secondes**. Les participants ne jouent pas au jeu et ne reçoivent **aucune explication** sur son univers ni sur ses bâtiments.
**Critère de réussite (inchangé)** : au moins **2 participants sur 3** obtiennent **3/3**, avec les seules réponses « juste ».
Document de référence détaillé : `PROTOCOLE.md`. Cette checklist n'en change aucune règle.

## Règles à ne jamais enfreindre
- Ne jamais expliquer l'image avant le test, ni après, **avant la fin des trois passages**.
- Ne jamais nommer un bâtiment, un lieu, le jeu, ni dire « ville », « statue », « roi ».
- Ne jamais suggérer un endroit, ni désigner du regard ou du doigt.
- Lire les questions **mot pour mot**, sans reformuler.
- Ne pas commenter, confirmer ni infirmer une réponse (pas de « très bien », « d'accord » ; dire seulement « Merci »).
- Ne pas montrer les résultats ni les réponses des autres participants.
- Ne pas modifier la clé, les questions ou le barème après le début des essais.
- Si le participant demande « c'est quoi ? » : « Je vous le dirai à la fin. »

---

## A. Avant l'arrivée des participants
Prévoir 20 minutes. Les participants ne sont pas dans la pièce.

**Écran et navigateur**
- [ ] Ordinateur avec un écran **1920 × 1080** (Paramètres d'affichage : échelle de l'interface 100 % si possible).
- [ ] Navigateur **Chrome ou Edge** (pas de mode lecture, pas d'extension qui modifie les pages).
- [ ] Luminosité de l'écran **80 % ou plus** ; filtre de lumière bleue / mode nuit **désactivé** ; pièce peu éclairée, pas de reflet sur l'écran.
- [ ] Notifications désactivées (mode « ne pas déranger »), autres applications fermées.
- [ ] Ouvrir `test_5_secondes/lancer_le_test.html` par **double-clic**.
- [ ] Appuyer sur **F11** (plein écran) ; vérifier qu'aucune barre du navigateur n'est visible.

**Lecture de l'écran d'accueil** (ligne grise en bas, réservée à l'examinateur)
- [ ] « Image : **1920×1061** » (sinon : arrêter, l'image est absente ou modifiée).
- [ ] « Plein écran : **oui** » (sinon : refaire F11).
- [ ] « Stockage : **navigateur** » (si « mémoire » : le test reste possible, voir la rubrique « Mode mémoire » ci-dessous).
- [ ] Aucune ligne orange d'alerte (sinon : la lire ; si elle parle de données illisibles ou d'image, **me prévenir avant de continuer**).

**Essai technique avec le code `ESSAI`** (sans personne dans la pièce)
- [ ] Saisir `ESSAI`, cliquer **Lancer** ; l'image occupe tout l'écran **5 secondes**, puis disparaît seule.
- [ ] Répondre à Q0 et Q0b (n'importe quoi), puis à Q1, Q2, Q3 (cliquer 2 ou 3 endroits sur l'image, tester **Annuler la dernière marque**, puis **Valider**).
- [ ] Écran final : « durée d'image … dans la tolérance » et « enregistré dans le navigateur » (ou « en mémoire seulement, fichier téléchargé »).
- [ ] Cliquer **Exporter les résultats (JSON)** : un fichier `resultats_test_5s.json` apparaît dans Téléchargements ; l'ouvrir : il contient le participant `ESSAI` avec les 4 réponses.
- [ ] Les passages `ESSAI` sont **ignorés** au dépouillement : rien à effacer. Les renommer ou déplacer le fichier d'essai pour ne pas le confondre avec les vrais exports.
- [ ] Cliquer **Participant suivant** : l'accueil réapparaît, sans aucune réponse affichée.
- [ ] Préparer sur papier 3 exemplaires de `FEUILLE_DE_REPONSES.md` (P1, P2, P3) et ouvrir `SUIVI_PARTICIPANTS.md`.
- [ ] **Ne pas ouvrir `cle_de_correction.json`** avant la fin des trois passages.

---

## B. Pour chaque participant (P1, puis P2, puis P3)
Choisir le code dans cet ordre, sans en changer : **P1, P2, P3**. Un code ne sert qu'une fois.

**Avant le passage**
- [ ] Le participant **ne connaît pas** le projet : lui demander « Avez-vous déjà participé à un test ou vu des images de ce projet ? » (sans nommer le jeu). Si oui : passage annulé, trouver une autre personne.
- [ ] Il n'a pas parlé aux participants précédents du contenu du test (leur demander de ne rien révéler).
- [ ] La page est sur l'écran d'accueil, **les résultats des autres participants ne sont pas visibles**.
- [ ] Le participant s'assoit en face de l'écran, **plein cadre**, à une distance de lecture normale (environ 60 cm).

**Texte exact à lire avant le test** (lire tel quel, sans rien ajouter)
> « Je vais vous montrer une image pendant 5 secondes. Regardez-la, puis je vous poserai quelques questions. Il n'y a pas de bonne ou de mauvaise réponse. »

**Lancer l'image**
- [ ] Demander : « Prêt ? »
- [ ] Saisir le code (**P1**, **P2** ou **P3**), cliquer **Lancer**. L'image apparaît seule 5 secondes.
- [ ] **Ne rien dire, ne pas bouger la souris, ne pas regarder l'écran** pendant l'image.

**Questions, dans cet ordre, mot pour mot**
1. **Q0** : « En une phrase : qu'est-ce que c'était, d'après vous ? »
2. **Q0b** : « Dites tout ce dont vous vous souvenez : ce que vous avez remarqué, dans l'ordre où cela vous est revenu. »
3. **Q1** : « Montrez-moi ce qui a attiré votre regard en premier. Si c'était à plusieurs endroits, montrez-les tous. »
4. **Q2** : « Parmi les endroits construits, montrez-moi où vous avez l'impression qu'il y a le plus de vie. Vous pouvez montrer plusieurs endroits. »
5. **Q3** : « Parmi les endroits construits, montrez-moi ceux qui vous paraissent les plus délaissés, abandonnés. Vous pouvez montrer plusieurs endroits. »

**Consignes pour enregistrer les réponses (Q1 à Q3)**
- [ ] L'image réapparaît **floutée, sans grille** : le participant **montre du doigt** 1 à 4 endroits (aucune case à nommer).
- [ ] L'examinateur clique **l'endroit exact montré** (une marque numérotée apparaît), **sans commenter**, puis **Valider**.
- [ ] Doigt imprécis : dire seulement « Pouvez-vous montrer plus précisément ? » (sans suggérer d'endroit).
- [ ] « Je ne sais pas » : cliquer **Ne sait pas** (compte faux). Ne pas insister.
- [ ] Ne pas laisser le participant regarder l'écran de l'examinateur ; ne rien lire à voix haute de ce qui s'affiche.

**Pendant tout le passage**
- [ ] Aucun commentaire, aucune approbation, aucun indice. Neutralité de la voix et du visage.
- [ ] Noter sur la feuille papier toute hésitation, tout silence long, tout mot spontané (« une église ? », « c'est joli », etc.).

**Vérification de l'enregistrement (écran final, face à l'examinateur)**
- [ ] « Merci. » s'affiche ; lire la ligne grise : « durée d'image mesurée **… ms** (dans la tolérance) ».
- [ ] « **enregistré dans le navigateur** » (ou « en mémoire seulement, fichier téléchargé » en mode mémoire).
- [ ] Noter la durée dans `SUIVI_PARTICIPANTS.md`. Si « **HORS tolérance** » : le noter, le passage reste valable mais signalé.

---

## C. Après chaque passage (avant de faire entrer le participant suivant)
- [ ] **Résultat enregistré** : la ligne grise de l'écran d'accueil indique « Résultats enregistrés : n (complets : n) » en hausse d'une unité.
- [ ] Cliquer **Exporter les résultats (JSON)** ; vérifier la présence du fichier dans Téléchargements. **Renommer le fichier** pour ne pas l'écraser : `export_apres_P1.json`, puis `export_apres_P2.json`, etc. (chaque export contient tous les passages déjà enregistrés).
- [ ] Remplir `SUIVI_PARTICIPANTS.md` (sauf le score, qui ne se remplit qu'après le dépouillement) et ranger la feuille papier face cachée.
- [ ] Cliquer **Participant suivant** : l'écran d'accueil ne doit montrer **aucune réponse précédente**. **Tourner l'écran ou ne pas laisser l'écran final visible** : en mode mémoire, l'écran final contient le JSON des réponses précédentes.
- [ ] Remercier le participant **sans rien expliquer** et lui demander de **ne pas parler du test** aux suivants.
- [ ] **Ne pas fermer ni recharger la page** entre deux passages (si c'est nécessaire, le faire entre deux participants, jamais pendant).

**Si un passage est interrompu** (fermeture, rechargement, erreur, participant qui quitte) : le passage est conservé comme « incomplet » et **exclu** du verdict ; le remplacer par **une autre personne**, avec **un nouveau code** (P1bis, P2bis, P3bis), et le noter dans `SUIVI_PARTICIPANTS.md`. Une personne qui a vu l'image ne repasse jamais.

**Mode mémoire** (stockage du navigateur indisponible) : la page télécharge un fichier `passage_Pn.json` à la fin de chaque participant et affiche le JSON ; vérifier le fichier **avant** de faire entrer le suivant, et ne jamais recharger la page.

---

## D. Après les trois passages
- [ ] **Regrouper les exports** : le dernier export (`export_apres_P3.json`) contient les trois participants. En mode mémoire (fichiers `passage_P1.json`, `passage_P2.json`, `passage_P3.json`), les mettre seuls dans un dossier et lancer :
  `python outils/regrouper_exports_test5s.py <dossier>` (crée `resultats_regroupes.json`).
- [ ] **Lancer le dépouillement** :
  `python outils/depouiller_test5s.py <fichier_exporté>.json`
  Lire le verdict, les scores par question, les **avertissements** (durée, plein écran, somme de contrôle, passages incomplets) et les **réponses libres Q0 et Q0b**.
- [ ] Reporter dans `SUIVI_PARTICIPANTS.md` le score et les anomalies de chaque participant.
- [ ] **Conserver les remarques spontanées** : photographier ou recopier les trois feuilles papier.
- [ ] **Coder les réponses libres Q0 et Q0b** à la main (église, ville, cimetière, château, statue ou roi, jeu, nuit ou brume, autre), sans modifier les réponses brutes.
- [ ] Ouvrir `cle_de_correction.json` **seulement maintenant** si on veut vérifier une case.
- [ ] **Préparer les éléments à transmettre pour analyse** : le fichier d'export final (JSON, brut, non modifié), la sortie complète du dépouillement (copiée telle quelle), `SUIVI_PARTICIPANTS.md` rempli, les trois feuilles papier (photos), la description de l'écran et du navigateur utilisés. Ne rien reformuler, ne rien corriger.
- [ ] Seulement ensuite, expliquer l'image et le jeu aux participants s'ils le demandent.

## Ce qui n'est pas modifiable pendant la séance
La clé, les questions, l'image, le barème et le critère (au moins 2 participants sur 3 à 3/3, réponses « juste » seulement). Les réponses « défendable » restent **hors score**.
