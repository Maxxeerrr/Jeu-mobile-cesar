# Fabrique le zip à envoyer aux testeurs à partir des fichiers de référence, pour que le zip ne soit jamais périmé.
# Source de vérité : test_5_secondes/lancer_le_test.html et test_5_secondes/image_du_test.png.
# Usage : python fabriquer_zip_testeurs.py
import hashlib, os, shutil, sys, zipfile

ICI = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(ICI, "..", "test_5_secondes")
ENVOI = os.path.join(ICI, "..", "envoi_testeurs")
DOSSIER = os.path.join(ENVOI, "test_visuel")
ZIP = os.path.join(ENVOI, "test_visuel.zip")

os.makedirs(DOSSIER, exist_ok=True)
page = os.path.join(DOSSIER, "ouvrir_test_testeur.html")
image = os.path.join(DOSSIER, "image_du_test.png")
shutil.copyfile(os.path.join(SRC, "lancer_le_test.html"), page)
shutil.copyfile(os.path.join(SRC, "image_du_test.png"), image)
if not os.path.exists(os.path.join(DOSSIER, "LISEZ_MOI.txt")):
    sys.exit("LISEZ_MOI.txt manquant dans " + DOSSIER)

# Contrôles avant d'envoyer quoi que ce soit
texte = open(page, encoding="utf-8").read()
import re
repere = re.search(r'const REPERE = "(\w+)"', texte).group(1)           # "flou" (défaut) ou "neutre" : voir AUDIT_BIAIS.md
fichiers_zip = ["ouvrir_test_testeur.html", "image_du_test.png", "LISEZ_MOI.txt"]
if repere == "neutre":
    shutil.copyfile(os.path.join(SRC, "repere_neutre.png"), os.path.join(DOSSIER, "repere_neutre.png")); fichiers_zip.append("repere_neutre.png")
else:
    if os.path.exists(os.path.join(DOSSIER, "repere_neutre.png")): os.remove(os.path.join(DOSSIER, "repere_neutre.png"))
erreurs = []
if "MODE_TESTEUR = /_testeur\\.html$/i" not in texte: erreurs.append("détection du mode testeur absente")
if 'VERSION_PROTOCOLE = "C2-v3"' not in texte: erreurs.append("version de protocole inattendue")
if "test5s_v3_resultats" not in texte: erreurs.append("clé de stockage v3 absente")
if not page.lower().endswith("_testeur.html"): erreurs.append("le nom du fichier doit finir par _testeur.html")
from PIL import Image
if Image.open(image).size != (1920, 1061): erreurs.append("l'image n'a pas la taille 1920 x 1061")
if erreurs:
    sys.exit("ERREUR : " + " ; ".join(erreurs))

if os.path.exists(ZIP): os.remove(ZIP)
with zipfile.ZipFile(ZIP, "w", zipfile.ZIP_DEFLATED) as z:
    for nom in fichiers_zip:
        z.write(os.path.join(DOSSIER, nom), "test_visuel/" + nom)

with zipfile.ZipFile(ZIP) as z:
    assert z.testzip() is None
    contenu = z.namelist()
empreinte = hashlib.sha256(b"".join(open(os.path.join(DOSSIER, n), "rb").read() for n in fichiers_zip)).hexdigest()[:12]   # contenu seulement : stable d'une fabrication à l'autre
print("Zip fabriqué : %s (%.1f Mo)" % (os.path.abspath(ZIP), os.path.getsize(ZIP) / 1e6))
print("Image de pointage (repère) : " + repere)
print("Contenu : " + ", ".join(contenu))
print("Empreinte (pour savoir si deux testeurs ont la même version) : " + empreinte)
