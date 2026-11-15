# Règle de notation du test des 5 secondes (v3 et v4), UNE SEULE FOIS, partagée par depouiller_test5s.py et rapport_test5s.py.
# v4 : Q1 n'a qu'une marque (même règle : 1 sur 1) ; Q1b est recueillie mais jamais notée.
# Une question est juste si au moins la moitié des marques sont justes ; défendable si au moins la moitié sont justes ou défendables ; sinon fausse.
# Q1 se note au pixel (zone de la statue élargie) ; Q2 et Q3 par case de la grille 8 x 4 (tableau « traitement » de la clé).

def classe_marque(q, m, traitement, zone_q1):
    """Une marque (dict x, y, case) -> 'juste' / 'defendable' / 'faux'."""
    if q == "q1":
        return "juste" if zone_q1[0] <= m["x"] <= zone_q1[2] and zone_q1[1] <= m["y"] <= zone_q1[3] else "faux"
    return traitement[q].get(m["case"], "faux")

def verdict_question(q, p, traitement, zone_q1):
    """Verdict d'une question pour un participant : (verdict, classes des marques, cases montrées)."""
    rep = p["reponses"].get(q)
    marques = (p.get("brut", {}).get(q, {}) or {}).get("marques")
    if rep == ["?"] or rep == "?" or (marques is not None and len(marques) == 0) or rep is None:
        return "faux", [], ["?"]
    if marques is None:                       # secours : pas de coordonnées dans l'export, on retombe sur les cases (pour Q1 : la case)
        cases = rep if isinstance(rep, list) else [rep]
        cl = [traitement[q].get(c, "faux") for c in cases]
    else:
        cases = [m["case"] for m in marques]
        cl = [classe_marque(q, m, traitement, zone_q1) for m in marques]
    n, j, d = len(cl), cl.count("juste"), cl.count("defendable")
    v = "juste" if j * 2 >= n else ("defendable" if (j + d) * 2 >= n else "faux")
    return v, cl, cases


def _nombre(x):
    return isinstance(x, (int, float)) and not isinstance(x, bool)


def nettoyer(p):
    """Rend un enregistrement de participant sûr à lire (types vérifiés, champs non essentiels écartés).
    Renvoie (enregistrement propre, None) ou (None, raison d'exclusion). N'altère pas l'original."""
    if not isinstance(p, dict):
        return None, "enregistrement illisible (ce n'est pas un objet)"
    c = dict(p)
    c["participant"] = str(p.get("participant", "?"))
    rep = p.get("reponses")
    if not isinstance(rep, dict) or any(q not in rep for q in ("q0", "q1", "q2", "q3")):
        return None, "reponses manquantes ou illisibles"
    rep = dict(rep)
    for q in ("q1", "q2", "q3"):
        r = rep[q]
        if isinstance(r, str):
            r = [r]
        if not isinstance(r, list) or not all(isinstance(x, str) for x in r):
            return None, "reponse %s illisible" % q
        rep[q] = r
    c["reponses"] = rep
    brut = dict(p["brut"]) if isinstance(p.get("brut"), dict) else {}
    for q in ("q1", "q2", "q3"):
        bq = brut.get(q)
        if not isinstance(bq, dict):
            brut.pop(q, None)                               # pas de coordonnées : la notation retombe sur les cases
            continue
        m = bq.get("marques")
        if m is None:
            continue
        if not isinstance(m, list) or not all(isinstance(x, dict) and _nombre(x.get("x")) and _nombre(x.get("y")) and isinstance(x.get("case"), str) for x in m):
            return None, "marques de %s illisibles" % q
    if not _nombre(brut.get("echelle_affichee")):
        brut.pop("echelle_affichee", None)
    if not isinstance(brut.get("affichage"), dict):
        brut["affichage"] = {}
    c["brut"] = brut
    cond = dict(p["conditions"]) if isinstance(p.get("conditions"), dict) else {}
    if not isinstance(cond.get("ecran"), list):
        cond.pop("ecran", None)
    ve = cond.get("verif_ecran")
    if not isinstance(ve, dict) or not _nombre(ve.get("vus")):
        cond.pop("verif_ecran", None)
    c["conditions"] = cond
    if not _nombre(c.get("duree_reelle_ms")):
        c.pop("duree_reelle_ms", None)
    return c, None


import os as _os

def dossier_du_test(protocole):
    """Le dossier (page, image, clé) de la version du test qui a produit cet export."""
    ici = _os.path.dirname(_os.path.abspath(__file__))
    nom = {"C2-v4": "test_5_secondes_v4", "C2-v5": "test_5_secondes_v5"}.get(str(protocole), "test_5_secondes")
    return _os.path.join(ici, "..", nom)
