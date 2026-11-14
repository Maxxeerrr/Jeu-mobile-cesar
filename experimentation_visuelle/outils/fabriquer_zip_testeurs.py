# Fabrique les zips à envoyer aux testeurs à partir des fichiers de référence, pour qu'ils ne soient jamais périmés.
# Source de vérité : test_5_secondes/lancer_le_test.html, image_du_test.png, repere_neutre.png, et envoi_testeurs/test_visuel/LISEZ_MOI.txt.
# Deux zips, identiques sauf l'image affichée pour pointer (voir test_5_secondes/AUDIT_BIAIS.md §1) :
#   - test_visuel.zip        : repère « flou » (version d'origine)
#   - test_visuel_neutre.zip : repère « neutre » (un losange à l'emplacement de la ville, sans indice) : recommandé si rien n'a encore été envoyé
# Usage : python fabriquer_zip_testeurs.py
import hashlib, os, re, shutil, sys, zipfile
from PIL import Image

ICI = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(ICI, "..", "test_5_secondes")
ENVOI = os.path.join(ICI, "..", "envoi_testeurs")
DOSSIER = os.path.join(ENVOI, "test_visuel")          # dossier de travail versionné : page (repère flou), image, LISEZ_MOI
os.makedirs(DOSSIER, exist_ok=True)

page_src = open(os.path.join(SRC, "lancer_le_test.html"), encoding="utf-8", newline="").read()
motif = re.compile(r'const REPERE = "(\w+)"')
if not motif.search(page_src):
    sys.exit("ERREUR : la constante REPERE est absente de la page")
image = os.path.join(SRC, "image_du_test.png")
repere_neutre = os.path.join(SRC, "repere_neutre.png")
lisez = os.path.join(DOSSIER, "LISEZ_MOI.txt")
if not os.path.exists(lisez):
    sys.exit("LISEZ_MOI.txt manquant dans " + DOSSIER)

erreurs = []
for texte, motif_attendu in (("MODE_TESTEUR = /_testeur\\.html$/i", "détection du mode testeur"), ('VERSION_PROTOCOLE = "C2-v3"', "version de protocole"), ("test5s_v3_resultats", "clé de stockage v3")):
    if texte not in page_src: erreurs.append(motif_attendu + " absente ou inattendue")
for f in (image, repere_neutre):
    if Image.open(f).size != (1920, 1061): erreurs.append("%s n'a pas la taille 1920 x 1061" % os.path.basename(f))
if erreurs:
    sys.exit("ERREUR : " + " ; ".join(erreurs))

def page_avec(repere):
    return motif.sub('const REPERE = "%s"' % repere, page_src, count=1).encode("utf-8")

def fabriquer(nom_zip, repere):
    contenu = [("ouvrir_test_testeur.html", page_avec(repere)), ("image_du_test.png", open(image, "rb").read()), ("LISEZ_MOI.txt", open(lisez, "rb").read())]
    if repere == "neutre":
        contenu.append(("repere_neutre.png", open(repere_neutre, "rb").read()))
    chemin = os.path.join(ENVOI, nom_zip)
    if os.path.exists(chemin): os.remove(chemin)
    with zipfile.ZipFile(chemin, "w", zipfile.ZIP_DEFLATED) as z:
        for nom, octets in contenu:
            info = zipfile.ZipInfo("test_visuel/" + nom, date_time=(2026, 11, 14, 0, 0, 0))     # date fixe : zip identique si le contenu est identique
            info.compress_type = zipfile.ZIP_DEFLATED
            z.writestr(info, octets)
    with zipfile.ZipFile(chemin) as z:
        assert z.testzip() is None
        noms = z.namelist()
    empreinte = hashlib.sha256(b"".join(o for _, o in contenu)).hexdigest()[:12]
    print("%-22s repère %-7s %.1f Mo  empreinte %s  contenu : %s" % (nom_zip, repere, os.path.getsize(chemin) / 1e6, empreinte, ", ".join(n.split("/")[1] for n in noms)))

# Le dossier de travail versionné garde la page « flou » (version d'origine) : c'est la référence relue par git
with open(os.path.join(DOSSIER, "ouvrir_test_testeur.html"), "wb") as f: f.write(page_avec("flou"))
shutil.copyfile(image, os.path.join(DOSSIER, "image_du_test.png"))
if os.path.exists(os.path.join(DOSSIER, "repere_neutre.png")): os.remove(os.path.join(DOSSIER, "repere_neutre.png"))
fabriquer("test_visuel.zip", "flou")
fabriquer("test_visuel_neutre.zip", "neutre")
print("Chaque zip porte la page, l'image et les consignes ; le choix du repère est déjà fait dans chacun.")
