# Registre Scenario : nuit 4 (16-17/11/2026)

Accord de Max : **150 crédits au plus** pour la nuit. Compteur du projet au départ (1er-16/11) : **754**.
Modèle GPT Image 2.5 Flare, 1024², transparent, qualité moyenne, 3 crédits par image. Textes : `prompts.py`.

## Lot 1 : les 12 services encore à l'ancien dessin (39 crédits)

| Service | Fichier brut | Intégré comme | Asset Scenario |
|---|---|---|---|
| Jardin d'asphodèles | ferme | ferme_n4 | asset_rc1sBBvgG5YEtAgAq7vRBhcq |
| Entrepôt d'offrandes | grenier | grenier_n4 | asset_H5qQvahPviLoMXQRz8A3RAQT |
| Marché des oboles | marche | marche_n4 | asset_Xi9wii5mtik56MSLxCk5iY5N |
| Fontaine d'oubli | fontaine | fontaine_n4 | asset_K3d1VnQGWc8DiBe2YXqkmbB4 |
| Bains de flamme froide | thermes | thermes_n4 | asset_8wk2zqiRJFjAgN5ASNcKUyB9 |
| Sanctuaire | temple | temple_n4 | asset_D6vbWEMG3iD5aEAA8Wi7Guxi |
| Salle des registres | ecole | ecole_n4 | asset_7P2Yhjnn6YcrzGqMtKHznDPC |
| Théâtre d'ombres | theatre | theatre_n4 | asset_WA2wNCziemQVbdcVBcf2zFpz |
| Grand sanctuaire | grandTemple | grandTemple_n4 | asset_f5YxqeL6N2WVgZugXSMsKrLb |
| Fosse des spectres | arene | arene_n4 | asset_QeQJXT19Gca33zpzS79FtUVu |
| Grands bains de brume | bains | bains_n4 | asset_4syG95NmtyyEtj5Hv7YcbgPj |
| Tribunal des âmes | forum_a | forum_n4 | asset_LvbJ5q9kqZZN4doAYTatTo8u |
| Tribunal (2e version, non utilisée) | forum_b | — | asset_CAz6rJNQT1Qndmb1Ys2Mk3ic |

Incident : la limite de Scenario (2 tâches en parallèle) a refusé 6 demandes sur 12 ; en relançant, j'ai mal apparié les
réponses : le Tribunal a été fait deux fois (3 crédits perdus) et la Fosse a été refaite à part. 13 images, 39 crédits.
Cumul de la nuit : **39 / 150**.

## Lot 2 : rochers et îlot flottant (12 crédits)

| Image | Intégrée comme | Asset Scenario |
|---|---|---|
| amas de blocs moussus, éclat de cristal | `assets/decor/rocher_1.png` | asset_rFcePTwZevNmFMqaTg5wdpxJ |
| monolithe penché | `assets/decor/rocher_2.png` | asset_wajC3R2UiiDuEZyDk67vFsQd |
| dalles de roche affleurantes, fissure turquoise | `assets/decor/rocher_3.png` | asset_4QKZEE1Veu7euePs52u9iLqH |
| îlot flottant (plateau vide, cône de roche, racines) | `assets/monde/ilot_1.png` | asset_E2r4DoxrZ5VW636z6Zkh4jvp |

Préparation : `godot/outils/preparer_decor_nuit4.py` (assombris à 78 %, saturation 85 %). Cumul de la nuit : **51 / 150**.

## Lot 3 : décors de la lande (12 crédits)

| Image | Intégrée comme | Asset Scenario |
|---|---|---|
| stèle à croissant gravé | `assets/decor/stele.png` (remplace le galet clair, ancien dans git) | asset_BxGEg4EXeqeKseetFnyGjm3n |
| stèles penchées (petit cimetière oublié) | `assets/decor/steles_penchees.png` | asset_ba8kYHJw2c9RhA54GyTkZ6nW |
| cercle de pierres levées, spirale turquoise | `assets/decor/cercle_de_pierres.png` | asset_55QK9L66udEeLjyaqJyiBgq7 |
| souche creuse, champignons | `assets/decor/souche.png` | asset_7MF7pLLU7yqvTFZNBEhiobCJ |

Cumul de la nuit : **63 / 150**.

## Lot 4 : nouvelle image d'accroche du menu (14 crédits)

Retouche de l'ancienne accroche (téléversée : asset_qRvHaAfAaqFDNJrrFKwAeAKs) avec le Colosse à la hache en référence
(asset_3PsCqadfNznmF6gxLz8Fimdm), 1920 × 1088, qualité haute : le Colosse sur son îlot domine la cité, l'aurore violette
devient turquoise (D5 : le violet = la malédiction). Résultat : asset_SJqdK7QHB2hB4FLaFnpRu5uD, recadré en 1920 × 1080 dans
`godot/assets/interface/accroche.jpg` (l'ancienne est dans l'historique git). Le lent zoom du menu pivote maintenant depuis
le haut (`ecran_titre.gd`) pour ne pas couper la couronne. Cumul de la nuit : **77 / 150**.

## Lot 5 : seconde version des six services les plus posés (18 crédits)

| Service | Intégré comme | Asset Scenario |
|---|---|---|
| Sanctuaire : chapelle octogonale, coupole d'ardoise | `temple_n4b` | asset_NdAaSCLkaB9wcnPF5xnEhtNV |
| Salle des registres : toit à gradins, tourelle d'escalier | `ecole_n4b` | asset_MA2cA4PgoXnShjJLKc4NYcMo |
| Bains de flamme froide : voûte en berceau, oculi | `thermes_n4b` | asset_Agt9LsgxfUtkKDCTV8Zp87r9 |
| Fontaine d'oubli : bassin carré, obélisque, quatre becs d'os | `fontaine_n4b` | asset_x8ALgSnRj59njyD3igoSxZjq |
| Théâtre d'ombres : salle en fer à cheval, écran rond | `theatre_n4b` | asset_uttbygmnfrcMsCe2Y8rm8z2b |
| Marché des oboles : cour murée, étals sous auvents | `marche_n4b` | asset_mP4QCYGeBKskj7VgJX4JzPci |

Choix case par case (`Affichage.DESSINS_ALTERNES`). Cumul de la nuit : **95 / 150**.

## Lot 6 : seconde version du jardin et de l'entrepôt (6 crédits)

| Service | Intégré comme | Asset Scenario |
|---|---|---|
| Jardin d'asphodèles : haie d'épines, margelle, arceau d'os | `ferme_n4b` | asset_hUvaDPeuKfAyZkSQoYPBpaCh |
| Entrepôt d'offrandes : grenier carré, toit pyramidal, poulie | `grenier_n4b` | asset_prEicEGNLkSi9hGjHXaLyNE7 |

Cumul de la nuit : **101 / 150**.

## Lot 7 : second dessin neuf des cinq petits services de l'étape 5 (15 crédits)

| Service | Intégré comme | Asset Scenario |
|---|---|---|
| Puits d'oubli : margelle carrée sous petit toit d'ardoise, treuil d'os | `puits_n4b` | asset_5dtsE4BtHk4AcDS8dCG9SXpw |
| Bassin d'oubli : bassin rond, dalles, nénuphars pâles | `bassin_n4b` | asset_BNghccHAq38Bq3uHRp7Pzd9n |
| Autel du souvenir : estrade ronde à degrés, urne à flamme | `petitAutel_n4b` | asset_SyfrfM4ocqP9R1ip19gjSY5n |
| Salle des murmures : salle à pignon, rangée d'ouïes rondes | `odeon_n4b` | asset_D4xcZCe2eN1tHYZJbWYRvgpV |
| Poste des gardiens : tour ronde trapue, toit conique | `vigiles_n4b` | asset_zwxLhchX6oW9RercTBgNDVn9 |

Ces cinq services ne montrent plus que leurs deux dessins neufs (les anciens, à hautes arches d'os, restent dans les
fichiers). **Tous les services du jeu sont maintenant au gabarit de l'étape 5.** Cumul de la nuit : **116 / 150**.

## Lot 8 : bougies du décor (3 crédits)
Trois bougies d'os sur une dalle, flamme blanc glacé (avant : violette, couleur de la malédiction, D5) :
asset_ha6PBRPNmnVE2QAqoFKzskwG → `assets/decor/bougies.png`. **Total de la nuit : 119 / 150.**
