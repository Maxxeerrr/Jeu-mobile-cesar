# Regroupe plusieurs fichiers d'export du test des 5 secondes (par exemple passage_P1.json, passage_P2.json, passage_P3.json
# telecharges en mode « memoire ») en un seul fichier lisible par depouiller_test5s.py. Ne modifie aucun enregistrement.
# Usage : python regrouper_exports_test5s.py <dossier contenant les fichiers .json> [fichier_de_sortie.json]
import glob, json, os, sys

dossier = sys.argv[1]
sortie = sys.argv[2] if len(sys.argv) > 2 else os.path.join(dossier, "resultats_regroupes.json")
fichiers = sorted(f for f in glob.glob(os.path.join(dossier, "*.json")) if os.path.abspath(f) != os.path.abspath(sortie))
participants, vus, protocoles = [], {}, set()
for f in fichiers:
    data = json.load(open(f, encoding="utf-8"))
    protocoles.add(data.get("protocole", "inconnu"))
    for p in data.get("participants", []):
        cle = (p["participant"], p.get("controle"))
        if cle in vus:                       # meme enregistrement present dans deux fichiers : gardé une seule fois
            print("doublon ignore : %s (%s et %s)" % (p["participant"], os.path.basename(vus[cle]), os.path.basename(f)))
            continue
        vus[cle] = f
        participants.append(p)
if len(protocoles) > 1: print("ATTENTION : fichiers de protocoles differents : " + ", ".join(sorted(protocoles)))
json.dump({"protocole": protocoles.pop() if len(protocoles) == 1 else "mixte", "image": "image_du_test.png", "participants": participants}, open(sortie, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
print("%d fichier(s) lu(s), %d enregistrement(s) ecrit(s) dans %s" % (len(fichiers), len(participants), sortie))
for p in participants:
    print("  %s : %s" % (p["participant"], p.get("statut", "?")))
