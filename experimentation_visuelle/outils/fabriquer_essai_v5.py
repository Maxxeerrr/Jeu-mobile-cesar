# Essai ESSAI_V5 (15 novembre 2026) : fabrique des exports FICTIFS du test des 5 secondes v5, au format exact de
# lancer_le_test.html (même ordre des champs, même scellement fnv1a : les sommes de contrôle ont été comparées à celles
# calculées par la page elle-même), pour essayer depouiller_test5s.py, rapport_test5s.py et regrouper_exports_test5s.py.
# Sorties dans test_5_secondes_v5/essai_ESSAI_V5/ : A/ (le seul passage d'essai, à ignorer) et B/ (essai + quatre
# participants FICTIFS : P7 et P8 parfaits, P9 faux en Q2, P10 avec deux marques en Q1). RIEN de cela n'est un résultat.
# Usage : python -I fabriquer_essai_v5.py
import json, os

ICI = os.path.dirname(os.path.abspath(__file__))
SORTIE = os.path.join(ICI, "..", "test_5_secondes_v5", "essai_ESSAI_V5")

def fnv(t):
    h = 0x811c9dc5
    for b in t.encode("utf-8"):
        h ^= b
        h = (h * 0x01000193) & 0xffffffff
    return "%08x" % h

def js(o): return json.dumps(o, separators=(",", ":"), ensure_ascii=False)

def sceller(r):
    c = dict(r); c.pop("controle", None); r["controle"] = fnv(js(c)); return r

def marques(pts):
    return {"marques": [{"x": x, "y": y, "case": k} for x, y, k in pts],
            "clics": [{"action": "ajout", "x": x, "y": y, "t_ms": 1000} for x, y, k in pts], "duree_ms": 4000}

def passage(code, q1, q2, q3, q4):
    return sceller({"participant": code, "version": "C2-v5", "mode": "testeur_seul", "statut": "complet",
        "debut_iso": "2026-11-15T12:00:00.000Z", "fin_iso": "2026-11-15T12:04:00.000Z",
        "image": {"nom": "image_du_test.png", "largeur": 1920, "hauteur": 1061},
        "conditions": {"fenetre": [1920, 1080], "ecran": [1920, 1080], "ratio_pixels": 1, "plein_ecran": True, "repere": "neutre",
                       "verif_ecran": {"niveaux": [8, 14, 22, 32, 44, 60], "vus": 5}, "navigateur": "essai fictif", "stockage": "memoire"},
        "reponses": {"q0": "texte fictif de l'essai", "q0b": "souvenirs fictifs", "q1": [p[2] for p in q1], "q1b": ["A1"],
                     "q2": [p[2] for p in q2], "q3": [p[2] for p in q3], "q4": q4},
        "brut": {"q0": {"texte": "x", "duree_ms": 1}, "q1": marques(q1), "q1b": marques([[100, 100, "A1"]]), "q2": marques(q2),
                 "q3": marques(q3), "q4": {"texte": q4, "duree_ms": 1}, "echelle_affichee": 1,
                 "affichage": {"duree_ms": 5003, "hors_tolerance": False, "images": 300}},
        "duree_reelle_ms": 5003})

def exporter(parts):
    return json.dumps({"protocole": "C2-v5", "image": "image_du_test.png", "exporte_le": "2026-11-15T12:10:00.000Z",
                       "participants": parts, "integrite": {"nombre": len(parts), "somme_globale": fnv(js(parts))}}, indent=1, ensure_ascii=False)

if __name__ == "__main__":
    q1 = [[960, 400, "E2"]]
    q2 = [[1080, 660, "E3"], [1320, 400, "F2"]]
    q3 = [[840, 130, "D1"], [1080, 130, "E1"], [360, 400, "B2"]]
    essai = [passage("ESSAI_V5", q1, q2, q3, "essai : des tours et des dômes (texte fictif)")]
    tous = essai + [passage("P7", q1, q2, q3, "pointus et arrondis (fictif)"), passage("P8", q1, q2, q3, "(fictif)"),
                    passage("P9", q1, [[120, 950, "A4"]], q3, "(fictif)"),
                    passage("P10", [[960, 400, "E2"], [1080, 400, "E2"]], q2, q3, "(fictif) deux marques en Q1")]
    print("contrôles :", [p["controle"] for p in tous], "somme globale B :", fnv(js(tous)), "A :", fnv(js(essai)))
    for dossier, nom, parts in (("A", "resultats_ESSAI_V5.json", essai), ("B", "resultats_fictifs.json", tous)):
        os.makedirs(os.path.join(SORTIE, dossier), exist_ok=True)
        with open(os.path.join(SORTIE, dossier, nom), "w", encoding="utf-8") as f:
            f.write(exporter(parts))
