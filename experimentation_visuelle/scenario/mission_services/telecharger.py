# Télécharge les images Scenario de la mission « palais signatures » (adresses signées données par l'outil
# asset_download de Scenario). Usage : python -I telecharger.py brut/_adresses.txt
# Chaque ligne du fichier : <nom.png> <adresse>. Seules les adresses du CDN de Scenario sont acceptées.
import os, sys, urllib.request

fichier = sys.argv[1]
dossier = os.path.dirname(os.path.abspath(fichier))
for ligne in open(fichier, encoding="utf-8"):
    if not ligne.strip():
        continue
    nom, adresse = ligne.split(maxsplit=1)
    adresse = adresse.strip()
    assert adresse.startswith("https://cdn.cloud.scenario.com/"), adresse[:60]
    cible = os.path.join(dossier, os.path.basename(nom))
    if os.path.exists(cible):
        continue
    with urllib.request.urlopen(adresse) as r, open(cible, "wb") as f:
        f.write(r.read())
    print(nom, os.path.getsize(cible))
