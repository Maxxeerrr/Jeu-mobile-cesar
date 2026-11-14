# Répétition du dépouillement du test des 5 secondes avec de FAUX passages (aucun humain).
# Fabrique des fichiers « passage » comme ceux que la page envoie, avec la même somme de contrôle,
# puis lance regrouper_exports_test5s.py et depouiller_test5s.py et vérifie les verdicts attendus.
# Usage : python repetition_test5s.py
import json, os, subprocess, sys, tempfile

ICI = os.path.dirname(os.path.abspath(__file__))
W, H = 1920, 1061

def fnv1a(texte):
    h = 0x811c9dc5
    for b in texte.encode("utf-8"):
        h ^= b
        h = (h * 0x01000193) & 0xFFFFFFFF
    return "%08x" % h

def js(o):
    return json.dumps(o, ensure_ascii=False, separators=(",", ":"))

def case(x, y):
    return "ABCDEFGH"[min(7, int(x / W * 8))] + str(min(3, int(y / H * 4)) + 1)

def passage(code, q1, q2, q3, statut="complet", duree=5000, plein=True, ech=1.0, sceller=True, vus=None):
    marques = {q: [{"x": x, "y": y, "case": case(x, y)} for x, y in m] for q, m in (("q1", q1), ("q2", q2), ("q3", q3))}
    rec = {"participant": code, "version": "C2-v3", "mode": "testeur_seul", "statut": statut,
           "debut_iso": "2026-11-14T10:00:00.000Z",
           "image": {"nom": "image_du_test.png", "largeur": W, "hauteur": H},
           "conditions": {"fenetre": [1920, 945], "ecran": [1920, 1080], "ratio_pixels": 1, "plein_ecran": plein, "navigateur": "essai", "stockage": "navigateur", **({"verif_ecran": {"niveaux": [8, 14, 22, 32, 44, 60], "vus": vus}} if vus is not None else {})},
           "reponses": {"q0": "une statue dans la brume", "q0b": "un roi dore, des maisons",
                        **{q: [m["case"] for m in marques[q]] for q in marques}},
           "brut": {"echelle_affichee": ech, "affichage": {"duree_ms": duree, "hors_tolerance": abs(duree - 5000) > 150},
                    **{q: {"marques": marques[q]} for q in marques}},
           "duree_reelle_ms": duree, "fin_iso": "2026-11-14T10:05:00.000Z"}
    if sceller:
        rec["controle"] = fnv1a(js(rec))
    return rec

# Points types (x, y en pixels de l'image)
STATUE = [(960, 400)]            # dans la zone de la statue
VIE = [(1150, 700), (1300, 500)]   # E3 / F2 : quartier vivant
MAL = [(500, 550), (700, 700)]     # C3 / C3 : quartier froid
RIEN = [(100, 100)]              # A1 : lande vide
FAUX_Q1 = [(300, 900)]

def ecrire(dossier, nom, participants):
    json.dump({"protocole": "C2-v3", "image": "image_du_test.png", "participants": participants}, open(os.path.join(dossier, nom), "w", encoding="utf-8"), ensure_ascii=False, indent=1)

def lancer(script, *args):
    r = subprocess.run([sys.executable, "-I", os.path.join(ICI, script), *args], capture_output=True, text=True, encoding="utf-8", errors="replace")
    return r.stdout + r.stderr

def verifier(nom, sortie, doit_contenir, doit_ne_pas_contenir=()):
    ok = all(t in sortie for t in doit_contenir) and not any(t in sortie for t in doit_ne_pas_contenir)
    print(("OK    " if ok else "ECHEC ") + nom)
    if not ok:
        print("-----\n" + sortie + "\n-----")
    return ok

tout_ok = True
with tempfile.TemporaryDirectory() as d:
    # Cas A : trois participants bons -> REUSSI
    a = os.path.join(d, "A"); os.makedirs(a)
    for c, cas in (("P1", 0), ("P2", 1), ("P3", 2)):
        ecrire(a, "resultats_%s.json" % c, [passage(c, STATUE, VIE, MAL)])
    reg = lancer("regrouper_exports_test5s.py", a, os.path.join(d, "A.json"))
    tout_ok &= verifier("A regroupement : 3 enregistrements", reg, ["3 enregistrement(s)"])
    sortie = lancer("depouiller_test5s.py", os.path.join(d, "A.json"))
    tout_ok &= verifier("A trois bons : REUSSI, 3/3 pour tous", sortie, ["participants a 3/3 : 3/3", "REUSSI"], ["somme de controle differente"])

    # Cas B : un seul parfait -> ECHOUE
    ecrire(d, "B.json", [passage("P1", STATUE, VIE, MAL), passage("P2", FAUX_Q1, VIE, MAL), passage("P3", FAUX_Q1, RIEN, RIEN)])
    sortie = lancer("depouiller_test5s.py", os.path.join(d, "B.json"))
    tout_ok &= verifier("B un seul parfait : ECHOUE", sortie, ["participants a 3/3 : 1/3", "ECHOUE"])

    # Cas C : deux parfaits sur trois -> REUSSI
    ecrire(d, "C.json", [passage("P1", STATUE, VIE, MAL), passage("P2", STATUE, VIE, MAL), passage("P3", FAUX_Q1, RIEN, RIEN)])
    sortie = lancer("depouiller_test5s.py", os.path.join(d, "C.json"))
    tout_ok &= verifier("C deux parfaits sur trois : REUSSI", sortie, ["participants a 3/3 : 2/3", "REUSSI"])

    # Cas D : passage interrompu -> exclu, verdict INCOMPLET
    ecrire(d, "D.json", [passage("P1", STATUE, VIE, MAL), passage("P2", STATUE, VIE, MAL), passage("P3", STATUE, VIE, MAL, statut="incomplet_interrompu")])
    sortie = lancer("depouiller_test5s.py", os.path.join(d, "D.json"))
    tout_ok &= verifier("D passage interrompu : exclu, INCOMPLET", sortie, ["EXCLU du verdict", "INCOMPLET"])

    # Cas E : enregistrement modifié à la main -> alerte de somme de contrôle
    p = passage("P1", STATUE, VIE, MAL); p["reponses"]["q0"] = "texte modifie apres coup"
    ecrire(d, "E.json", [p, passage("P2", STATUE, VIE, MAL), passage("P3", STATUE, VIE, MAL)])
    sortie = lancer("depouiller_test5s.py", os.path.join(d, "E.json"))
    tout_ok &= verifier("E fichier modifié : alerte de somme de contrôle", sortie, ["P1 : somme de controle differente"])

    # Cas F : code en double
    ecrire(d, "F.json", [passage("P1", STATUE, VIE, MAL), passage("P1", STATUE, VIE, MAL), passage("P3", STATUE, VIE, MAL)])
    sortie = lancer("depouiller_test5s.py", os.path.join(d, "F.json"))
    tout_ok &= verifier("F code en double : signalé", sortie, ["code participant en double : P1"])

    # Cas G : un seul participant -> INCOMPLET ; essai ignoré
    ecrire(d, "G.json", [passage("ESSAI 1", STATUE, VIE, MAL), passage("P1", STATUE, VIE, MAL)])
    sortie = lancer("depouiller_test5s.py", os.path.join(d, "G.json"))
    tout_ok &= verifier("G essai ignoré, un seul participant : INCOMPLET", sortie, ["ESSAI 1 : passage d'essai a vide, IGNORE", "INCOMPLET"])

    # Cas H : durée hors tolérance, pas plein écran, image réduite -> avertissements
    ecrire(d, "H.json", [passage("P1", STATUE, VIE, MAL, duree=5400, plein=False, ech=0.80), passage("P2", STATUE, VIE, MAL), passage("P3", STATUE, VIE, MAL)])
    sortie = lancer("depouiller_test5s.py", os.path.join(d, "H.json"))
    tout_ok &= verifier("H durée/plein écran/réduction : avertissements", sortie, ["duree d'image hors tolerance (5400 ms)", "page non plein ecran", "image reduite a 80 %"])

    # Cas I : « Ne sait pas » compte faux
    p = passage("P1", STATUE, VIE, MAL)
    p["reponses"]["q2"] = ["?"]; p["brut"]["q2"] = {"marques": [], "case": "?"}
    p["controle"] = fnv1a(js({k: v for k, v in p.items() if k != "controle"}))
    ecrire(d, "I.json", [p, passage("P2", STATUE, VIE, MAL), passage("P3", STATUE, VIE, MAL)])
    sortie = lancer("depouiller_test5s.py", os.path.join(d, "I.json"))
    tout_ok &= verifier("I « Ne sait pas » : faux, 2/3 pour P1", sortie, ["? NON", "participants a 3/3 : 2/3"])

    # Cas J : même enregistrement présent dans deux fichiers -> doublon ignoré au regroupement
    j = os.path.join(d, "J"); os.makedirs(j)
    r = passage("P1", STATUE, VIE, MAL)
    ecrire(j, "un.json", [r]); ecrire(j, "deux.json", [r, passage("P2", STATUE, VIE, MAL)])
    reg = lancer("regrouper_exports_test5s.py", j, os.path.join(d, "J.json"))
    tout_ok &= verifier("J doublon exact ignoré au regroupement", reg, ["doublon ignore : P1", "2 enregistrement(s)"])

    # Cas K : vérification d'écran faible -> avertissement pour P1 seulement ; aucun avertissement pour P2 (5 carrés) ni P3 (non faite)
    ecrire(d, "K.json", [passage("P1", STATUE, VIE, MAL, vus=2), passage("P2", STATUE, VIE, MAL, vus=5), passage("P3", STATUE, VIE, MAL)])
    sortie = lancer("depouiller_test5s.py", os.path.join(d, "K.json"))
    tout_ok &= verifier("K écran peu lumineux (2 carrés sur 6) : avertissement pour P1 seulement", sortie, ["P1 : ecran peu lumineux (distingue 2 carres sur 6"], ["P2 : ecran peu lumineux", "P3 : ecran peu lumineux"])

print("\nRESULTAT GLOBAL : " + ("TOUT EST OK" if tout_ok else "DES ECHECS"))
sys.exit(0 if tout_ok else 1)
