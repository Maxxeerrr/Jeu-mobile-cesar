# Vocabulaire simple (2026-11-24, branche `termes-simples`)

Retour des testeurs : les mots du jeu étaient trop compliqués. Règle : **une mécanique ou une ressource se nomme
par ce qu'elle fait, en français courant** (un enfant de 12 ans comprend). Le décor garde son style : le nom du
jeu (Asphodèle), le Roi Sans-Tête, le Passeur, le fleuve d'Oubli, le Colosse et ses étages.

Seuls les **textes affichés** changent. Les identifiants internes (`tribut`, `ble`, `offrandes`, `sceaux`,
`palier`, `decret`, `gardiens`…), `REGLES.md` et tous les chiffres restent tels quels.
Ce fichier remplace la partie « Vocabulaire » de `THEME_MORTS.md` pour tout ce qui est affiché.

## Ressources et argent

| Avant | Après | Ce que ça fait vraiment |
|---|---|---|
| obole(s) | **or** (« 150 or ») | l'argent du jeu |
| âme(s) | **habitant(s)** | la population ; la moitié travaille |
| offrandes (stock, production) | **nourriture** | produite par les potagers, gardée au grenier, portée par le marché |
| sacrifice au Roi Sans-Tête | **taxe du Roi** | chaque année au mois 12, dès l'an 2, le Roi prend 3 or par habitant déclaré |
| mécontentement (« Mécont. ») | **colère** | monte avec la famine, l'impôt haut, la dette, le manque d'eau ; à 80 l'impôt n'est plus payé, à 100 révolte |
| entretien | **frais** (« Frais : 278 / mois ») | ce que coûtent les bâtiments chaque mois |
| mettre au repos / au repos / réveiller | **mettre en pause / en pause / relancer** | le bâtiment ne sert plus, ses frais baissent de moitié, ses travailleurs partent ailleurs |
| Impôt des âmes | **Impôt** | ce que rapportent les habitants chaque mois (bas, normal, haut) |
| déclaration Honnête / Arrangée / Truquée | **Honnête / Un peu fausse / Très fausse** | combien d'habitants on déclare au Roi (100 %, 75 %, 50 %) ; mentir risque un contrôle et une amende |

## Besoins des habitations (services)

| Avant | Après | Ce que ça fait vraiment |
|---|---|---|
| oubli | **eau** | puits, fontaine, bassin |
| offrandes (service) | **nourriture** | le marché |
| souvenir | **religion** | temple, autel |
| veillées | **loisirs** | théâtre, arène |
| purification | **hygiène** | bains ; protège de la maladie |
| registres | **éducation** | école |

## Niveaux d'une habitation

| Avant | Après |
|---|---|
| Habitation vide | Habitation vide (inchangé) |
| Abri de brume | **Cabane** |
| Tombe-maison | **Petite maison** |
| Caveau | **Maison** |
| Mausolée | **Grande maison** |
| Palais d'ossements | **Palais** |
| une habitation « monte en rang » | **monte d'un niveau** (« rang » est gardé pour la ville) |

## Bâtiments

| Avant | Après | Ce que ça fait |
|---|---|---|
| Chemin d'ombre | **Chemin** | relie les habitations |
| Habitation | Habitation (inchangé) | la maison à poser |
| Jardin d'asphodèles (« jardin ») | **Potager** | produit la nourriture |
| Entrepôt d'offrandes (« entrepôt ») | **Grenier** | garde la nourriture |
| Marché des oboles | **Marché** | porte la nourriture aux habitations |
| Puits / Fontaine / Bassin d'oubli | **Puits / Fontaine / Bassin** | eau |
| Bains de flamme froide | **Bains** | hygiène |
| Grands bains de brume | **Grands bains** | hygiène, plus loin |
| Sanctuaire / Grand sanctuaire | **Temple / Grand temple** | religion |
| Autel du souvenir | **Autel** | religion, petit |
| Salle des registres | **École** | éducation |
| Tribunal des âmes | **Grande école** | éducation, plus loin |
| Théâtre d'ombres | **Théâtre** | loisirs |
| Salle des murmures | **Petit théâtre** | loisirs, petit |
| Fosse des spectres | **Arène** | loisirs, plus loin |
| Poste des gardiens (« gardiens ») | **Poste de pompiers** (« pompiers ») | éteint les incendies autour |
| menu « Vivres » | **Nourriture** | la catégorie des potagers, greniers, marchés |

## Ordres du Roi, Colosse, rang de la ville

| Avant | Après | Ce que ça fait vraiment |
|---|---|---|
| décret | **ordre du Roi** (« ordre ») | chaque année dès l'an 2 : une condition à tenir jusqu'au mois 12 |
| demande du Roi (nuit 5) | **caprice du Roi** (« caprice », masculin : tenu, raté) | chaque année des ans 3 à 10, au mois 6 : une petite demande à tenir avant la fin du mois 9 ; nom choisi par Max le 2026-12-01 |
| sceau | **médaille** | gagnée quand l'ordre est tenu ; une médaille = le droit de bâtir un étage du Colosse |
| palier (de la ville) | **rang** (de la ville) | un seuil d'habitants qui rapporte des points au score |
| Hameau des ombres / Bourg des âmes / Cité des brumes / Grande nécropole / Capitale des morts | **Hameau / Village / Ville / Grande ville / Capitale des morts** | les 5 rangs |
| ordre « Veillées » | **« Plus d'autels »** | bâtir N autels de plus |
| ordre « Silence » | **« Pas de fontaine »** | ne poser ni bassin ni fontaine |
| ordre « Gardiens » | **« Assez de pompiers »** | 1 poste de pompiers pour N habitations |
| ordre « Ville vivante » | **« Maisons bien servies »** | X % des habitations avec 2 services |
| ordre « Grande ville » | **« Plus d'habitants »** | +X % d'habitants dans l'année |

## Événements et alertes

| Avant | Après | Ce que ça fait vraiment |
|---|---|---|
| disette d'offrandes | **famine** | pas assez de nourriture ; après 3 mois, 10 % des habitations partent chaque mois |
| flamme errante | **incendie** | un bâtiment prend feu, détruit le mois suivant sans pompiers, peut gagner ses voisins |
| contagion d'oubli | **maladie** | dans un quartier serré sans hygiène, vide d'un coup des habitations |
| éboulement | **effondrement** | un vieux bâtiment (ou en dette) s'écroule |
| troubles des ombres | **révolte** | colère à 100 : les 2 bâtiments les plus chers sont détruits |
| offrandes gâtées | **mauvaise récolte** | les potagers produisent moins toute l'année |
| malédiction du Passeur / maudit | inchangé | un bâtiment près du fleuve s'arrête quelques mois (le Passeur est un personnage du décor) |

## Textes devenus trop longs (vérifié par `outils/capture_hud.gd` à 1280×720 et 1366×768)

- Onglet « Nourriture » du menu du bas (53 points pour 44) : onglets élargis de 74 à 86 points.
- « « Pas de nouvelle fontaine » » dans le panneau des objectifs (135 points pour 131) : l'ordre s'appelle
  **« Pas de fontaine »** (la condition dessous dit « ni bassin ni fontaine »).
- « (3 fois) » se coupait en fin de ligne dans les pastilles : espace insécable avant « fois ».
- La page « Le but du jeu » de l'aide dépassait de 2 lettres sa limite : une tournure raccourcie.

## Hésitations (le mot le plus simple a été choisi)

- **taxe du Roi** plutôt que « paiement au Roi » : plus court dans la barre du haut. À ne pas confondre avec
  l'**impôt**, qui est ce que la ville gagne.
- **colère** plutôt que « mécontentement » : plus court et plus parlant.
- **médaille** plutôt que « jeton » ou « sceau ».
- **potager** plutôt que « ferme » : on garde le mot masculin des anciens textes (« un jardin » → « un potager »).
- **frais** plutôt que « entretien » ou « dépenses ».

## Session « jouable » (2026-11-26) : termes ajoutés et bulles d'explication (G12)

### Termes ajoutés (à relire par Max)
| Terme affiché | Ce que ça veut dire | Où |
|---|---|---|
| **Premiers pas** | 8 petits objectifs des premières minutes (tracer un chemin, poser 6 habitations…), un peu d'or chacun | panneau des objectifs, journal |
| **Quartier illuminé** | un carré de 5 × 5 cases dont toutes les maisons (8 au moins) sont allumées : +5 % d'impôt, +300 points | panneau, carte (rayon de lumière), mini-carte, écran de fin |
| **Presque illuminé** | il manque une ou deux maisons allumées ; le panneau dit quel service manque | panneau, carte (pointillé turquoise) |
| **Grâce du Roi** | le Roi efface une taxe qu'on ne peut pas payer (1 fois en Normal, 3 en Doux, 0 en Exigeant) | journal, menu « Nouvelle partie » |
| **Difficulté : Doux / Normal / Exigeant** | les réglages d'une partie, choisis au départ | « Nouvelle partie », écran de fin |
| ordre **« Garder de l'or »** | avoir au moins N or au mois 12, avant la taxe | panneau, journal |
| ordre **« Deuil »** | démolir un temple, un autel ou un théâtre, sans le remplacer | panneau, journal |

Mots écartés : « Dîme d'ombre » (trop compliqué pour un débutant, l'ordre s'appelle « Garder de l'or »), « phare de
quartier » (pas affiché : le rayon de lumière se comprend sans nom).

### Une phrase pour chaque terme du haut de l'écran et du panneau
| Terme | Bulle (survol) |
|---|---|
| Or, Habitants, Nourriture | détail des chiffres du mois (déjà là avant la session) |
| Impôt (Bas / Normal / Haut) | « un clic change le taux ; plus haut rapporte plus, mais met les habitants en colère » |
| Colère | ce qui la fait monter, la prévision du mois prochain, les seuils (déjà là) |
| Date, Taxe du Roi dans N mois | la fin du règne et la taxe (déjà là) |
| Premiers pas | « Chaque premier pas rapporte un peu d'or. Ensuite : grandir jusqu'au rang « Hameau ». » |
| Habitants (panneau) | le prochain rang et la fin du règne (déjà là) |
| **Score** | « Compté à la fin de l'an 10 : habitants + 1 000 par rang + 2 000 par étage du Colosse + 300 par quartier illuminé. » (ajouté) |
| Quartiers illuminés | ce qu'est un quartier illuminé et ce qu'il rapporte (ajouté) |
| Ordre du Roi | la condition, ce qu'on gagne et ce qu'on risque (déjà là) |
| **Colosse** | « La statue du Roi : chaque ordre tenu permet d'en bâtir un étage, payé en or. Un étage : un petit bonus et 2 000 points. » (ajouté) |
| Taxe du Roi | le montant et comment il se calcule (déjà là ; dit maintenant le prix selon l'année) |
| **Travailleurs** | « La moitié des habitants travaille. Un bâtiment sans assez de travailleurs s'arrête. » (ajouté) |
| **Frais** | « Ce que coûtent vos bâtiments chaque mois (la moitié pour un bâtiment en pause). » (ajouté) |
| **Voir un service (V)** | dans la vue des besoins (l'œil), un bouton par service : ses cases en turquoise, les maisons qui ne l'ont pas cerclées de rouge |
