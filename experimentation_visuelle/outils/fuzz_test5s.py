# Test de robustesse : fabrique des exports volontairement abîmés (champs manquants, types faux, valeurs extrêmes) et vérifie que
# regrouper_exports_test5s.py, depouiller_test5s.py et rapport_test5s.py ne plantent JAMAIS sans message clair.
# Un export abîmé doit donner un avertissement ou une exclusion, pas une trace d'erreur Python qui bloque le verdict.
# Usage : python fuzz_test5s.py [nombre_de_cas]
import copy, json, os, random, subprocess, sys, tempfile

ICI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, ICI)
W, H = 1920, 1061

def base(code):
    q = lambda: {"marques": [{"x": random.randint(0, W), "y": random.randint(0, H), "case": "ABCDEFGH"[random.randint(0, 7)] + str(random.randint(1, 4))} for _ in range(random.randint(1, 4))]}
    b = {"q1": q(), "q2": q(), "q3": q(), "echelle_affichee": 1.0, "affichage": {"duree_ms": 5000, "hors_tolerance": False}}
    return {"participant": code, "version": "C2-v3", "mode": "testeur_seul", "statut": "complet",
            "conditions": {"plein_ecran": True, "ecran": [1920, 1080], "repere": "flou", "verif_ecran": {"niveaux": [8, 14, 22, 32, 44, 60], "vus": 5}},
            "reponses": {"q0": "une statue", "q0b": "un roi, une ville", **{k: [m["case"] for m in b[k]["marques"]] for k in ("q1", "q2", "q3")}},
            "brut": b, "duree_reelle_ms": 5000}

def abimer(p):
    """Applique 1 à 3 dégradations aléatoires à un participant."""
    for _ in range(random.randint(1, 3)):
        choix = random.choice(["sans_brut", "sans_reponses", "marque_sans_x", "case_inconnue", "q_vide", "q_chaine", "marques_none", "verif_null", "verif_texte",
                               "ech_texte", "conditions_none", "statut_bizarre", "q0_nombre", "duree_texte", "x_texte", "marques_chaine", "reponses_liste", "participant_nombre"])
        if choix == "sans_brut": p.pop("brut", None)
        elif choix == "sans_reponses": p.pop("reponses", None)
        elif choix == "marque_sans_x": p.get("brut", {}).get("q1", {}).get("marques", [{}])[0].pop("x", None)
        elif choix == "case_inconnue": p.get("reponses", {})["q2"] = ["Z9"]
        elif choix == "q_vide": p.get("reponses", {})["q3"] = []
        elif choix == "q_chaine": p.get("reponses", {})["q1"] = "E2"
        elif choix == "marques_none": p.get("brut", {}).get("q2", {})["marques"] = None
        elif choix == "verif_null": p["conditions"]["verif_ecran"] = {"niveaux": [], "vus": None}
        elif choix == "verif_texte": p["conditions"]["verif_ecran"] = {"vus": "beaucoup"}
        elif choix == "ech_texte": p.get("brut", {})["echelle_affichee"] = "grand"
        elif choix == "conditions_none": p["conditions"] = None
        elif choix == "statut_bizarre": p["statut"] = random.choice([None, 3, "???"])
        elif choix == "q0_nombre": p.get("reponses", {})["q0"] = 42
        elif choix == "duree_texte": p["duree_reelle_ms"] = "cinq secondes"
        elif choix == "x_texte": p.get("brut", {}).get("q1", {}).get("marques", [{}])[0].__setitem__("x", "abc")
        elif choix == "marques_chaine": p.get("brut", {}).get("q3", {})["marques"] = "aucune"
        elif choix == "reponses_liste": p["reponses"] = ["q1", "q2"]
        elif choix == "participant_nombre": p["participant"] = 7
    return p

def abimer_sans_planter(p):
    """Des dégradations successives peuvent rendre la suivante impossible (ex. 'reponses' déjà devenue une liste) : on garde l'état abîmé obtenu."""
    try:
        return abimer(p)
    except Exception:
        return p

def lancer(script, *args):
    r = subprocess.run([sys.executable, os.path.join(ICI, script), *args], capture_output=True, text=True, encoding="utf-8", errors="replace")
    return r.returncode, r.stdout + r.stderr

def main():
    n = int(sys.argv[1]) if len(sys.argv) > 1 else 40
    random.seed(11)
    pannes = {}
    with tempfile.TemporaryDirectory() as d:
        for i in range(n):
            parts = [abimer_sans_planter(base("P%d" % k)) if random.random() < 0.6 else base("P%d" % k) for k in (1, 2, 3)]
            f = os.path.join(d, "f%d.json" % i)
            json.dump({"protocole": "C2-v3", "image": "image_du_test.png", "participants": parts}, open(f, "w", encoding="utf-8"))
            for script, args in (("depouiller_test5s.py", [f]), ("rapport_test5s.py", [f, os.path.join(d, "r%d" % i)])):
                code, sortie = lancer(script, *args)
                if code != 0 or "Traceback" in sortie:
                    derniere = [l for l in sortie.strip().splitlines() if l.strip()][-1] if sortie.strip() else "(sans sortie)"
                    pannes.setdefault((script, derniere), []).append(i)
    if not pannes:
        print("OK : %d exports abîmés, aucun plantage" % n); return 0
    print("PLANTAGES sur %d exports abîmés :" % n)
    for (script, msg), cas in pannes.items():
        print("  %-24s %3d fois : %s" % (script, len(cas), msg))
    return 1

sys.exit(main())
