# Clé de signature de l'APK finale

Android ne met à jour une appli que si la nouvelle version est signée avec **la même clé**.
Perdre la clé (ou son mot de passe) = impossible de publier une mise à jour du jeu.
**Aucun mot de passe dans ce fichier, ni nulle part dans le projet.**

## Où elle est
- Fichier : `C:\Users\blooo\cles-android\jeu-romain.keystore` (hors du projet, donc jamais sur GitHub)
- Alias de la clé : `jeu-romain`
- Mot de passe : dans le gestionnaire de mots de passe de Max (et sur papier, rangé à part)
- `.gitignore` refuse `*.keystore` et `*.jks`, au cas où.

## Les copies de secours (à faire tout de suite après la création)
- [ ] Copie 1 : clé USB
- [ ] Copie 2 : cloud (ex. Google Drive)
- Vérifier une fois par an que les copies s'ouvrent encore (commande `keytool -list` ci-dessous).

## Créer la clé (une seule fois, déjà fait — ne pas refaire !)
```
mkdir C:\Users\blooo\cles-android
keytool -genkeypair -v -keystore C:\Users\blooo\cles-android\jeu-romain.keystore -alias jeu-romain -keyalg RSA -keysize 2048 -validity 10000
```
`keytool` demande un mot de passe (le même sert pour la clé), puis nom, ville, pays.

## Vérifier qu'une copie est bonne
```
keytool -list -v -keystore C:\Users\blooo\cles-android\jeu-romain.keystore
```

## Fabriquer l'APK finale
1. Godot → Projet → Exporter… → Android → section **Keystore** :
   *Release* = le chemin du fichier, *Release User* = `jeu-romain`, *Release Password* = le mot de passe.
   Godot les garde dans `godot/.godot/export_credentials.cfg` (ignoré par git).
2. À chaque nouvelle version : augmenter `version/code` (1, 2, 3…) et `version/name` dans l'export.
3. Depuis `godot/` : `$G --headless --export-release Android ../builds/jeu-finale.apk`

## Attention
L'APK de debug et l'APK finale n'ont pas la même signature : pour passer de l'une à
l'autre sur le téléphone, il faut désinstaller l'appli (ce qui efface la partie).
