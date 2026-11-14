# Règle de notation du test des 5 secondes (v3), UNE SEULE FOIS, partagée par depouiller_test5s.py et rapport_test5s.py.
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
