# Depouille le test des 5 secondes (protocole C2, version 3).
# Lit l'export de lancer_le_test.html et test_5_secondes/cle_de_correction.json.
# Usage : python depouiller_test5s.py resultats_test_5s.json
#
# Regle de reussite (INCHANGEE) : au moins 2 participants sur 3 obtiennent 3/3, seules les reponses 'juste' comptant.
# Les reponses 'defendable' sont relevees a part et ne changent pas le verdict.
import json, os, sys

def fnv1a(texte):
    h = 0x811c9dc5
    for b in texte.encode("utf-8"):
        h ^= b
        h = (h * 0x01000193) & 0xFFFFFFFF
    return "%08x" % h

def json_js(objet):
    """Meme texte que JSON.stringify de JavaScript (pour recalculer les sommes de controle)."""
    return json.dumps(objet, ensure_ascii=False, separators=(",", ":"))

racine = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "test_5_secondes")
cle = json.load(open(os.path.join(racine, "cle_de_correction.json"), encoding="utf-8"))
export = json.load(open(sys.argv[1], encoding="utf-8"))
participants = export["participants"]
traitement = cle["traitement"]
noms = {"q1": "le plus important = Colosse", "q2": "le plus d'activite = quartier servi", "q3": "le plus delaisse = quartier froid"}

avertissements = []
# ── Integrite de l'export ──
integ = export.get("integrite")
if integ:
    if integ.get("nombre") != len(participants):
        avertissements.append("integrite : nombre de participants annonce %s, trouve %d" % (integ.get("nombre"), len(participants)))
    if integ.get("somme_globale") != fnv1a(json_js(participants)):
        avertissements.append("integrite : somme globale differente (export modifie ou re-serialise ; verifier a la main)")
else:
    avertissements.append("export sans bloc d'integrite (fichier de secours d'un passage, ou format de la version 1) : seules les sommes de controle par participant sont verifiees")
codes = [p["participant"] for p in participants]
for c in sorted(set(c for c in codes if codes.count(c) > 1)):
    avertissements.append("code participant en double : " + c)

complets = []
for p in participants:
    statut = p.get("statut", "complet")          # les exports de la version 1 n'ont pas de statut
    if str(p["participant"]).upper().startswith("ESSAI"):
        avertissements.append("%s : passage d'essai a vide, IGNORE" % p["participant"])
        continue
    if "controle" in p:
        copie = {k: v for k, v in p.items() if k != "controle"}
        if fnv1a(json_js(copie)) != p["controle"]:
            avertissements.append("%s : somme de controle differente (enregistrement modifie ?)" % p["participant"])
    if statut != "complet":
        avertissements.append("%s : passage '%s' : EXCLU du verdict" % (p["participant"], statut))
        continue
    if not all(q in p.get("reponses", {}) for q in ("q0", "q1", "q2", "q3")):  # q0b (souvenirs libres) est facultative pour le verdict
        avertissements.append("%s : reponses manquantes : EXCLU du verdict" % p["participant"])
        continue
    complets.append(p)

ZONE_Q1 = cle["zones_pixels"]["q1_colosse"]["zone_juste_px"]

def classe_marque(q, m):
    """Une marque (dict x, y, case) -> juste / defendable / faux."""
    if q == "q1":
        x, y = m["x"], m["y"]
        return "juste" if ZONE_Q1[0] <= x <= ZONE_Q1[2] and ZONE_Q1[1] <= y <= ZONE_Q1[3] else "faux"
    return traitement[q].get(m["case"], "faux")

def classe(q, p):
    """Verdict d'une question pour un participant : (verdict, liste des classes de marques, cases montrees)."""
    rep = p["reponses"][q]
    marques = (p.get("brut", {}).get(q, {}) or {}).get("marques")
    if rep == ["?"] or rep == "?" or (marques is not None and len(marques) == 0):
        return "faux", [], ["?"]
    if marques is None:                       # secours : pas de coordonnees, on retombe sur les cases (Q1 par la case)
        marques = [{"case": c, "x": -1, "y": -1} for c in (rep if isinstance(rep, list) else [rep])]
        cl = [traitement[q].get(m["case"], "faux") for m in marques]
    else:
        cl = [classe_marque(q, m) for m in marques]
    n = len(cl); j = cl.count("juste"); d = cl.count("defendable")
    v = "juste" if j * 2 >= n else ("defendable" if (j + d) * 2 >= n else "faux")
    return v, cl, [m["case"] for m in marques]

print("%-7s %-22s %-22s %-22s %-6s %s" % ("part.", "Q1", "Q2", "Q3", "score", "duree d'image"))
tot = {q: 0 for q in noms}; defend = {q: 0 for q in noms}; parfaits = 0
for p in complets:
    r = p["reponses"]; det = {q: classe(q, p) for q in noms}; cl = {q: det[q][0] for q in noms}
    for q in noms:
        tot[q] += cl[q] == "juste"; defend[q] += cl[q] == "defendable"
    score = sum(cl[q] == "juste" for q in noms); parfaits += score == 3
    duree = p.get("duree_reelle_ms") or (p.get("brut", {}).get("affichage", {}) or {}).get("duree_ms", "?")
    hors = (p.get("brut", {}).get("affichage", {}) or {}).get("hors_tolerance")
    if hors:
        avertissements.append("%s : duree d'image hors tolerance (%s ms)" % (p["participant"], duree))
    cond = p.get("conditions", {})
    if cond and cond.get("plein_ecran") is False:
        avertissements.append("%s : page non plein ecran" % p["participant"])
    ve = (cond or {}).get("verif_ecran")
    if ve is not None and ve.get("vus", 6) < 4:
        avertissements.append("%s : ecran peu lumineux (distingue %s carres sur 6 a la verification) : resultat a interpreter avec prudence" % (p["participant"], ve.get("vus")))
    ech = (p.get("brut", {}) or {}).get("echelle_affichee")
    if ech is not None and ech < 0.95:
        avertissements.append("%s : image reduite a %.0f %% de sa taille" % (p["participant"], 100 * ech))
    print("%-7s %-22s %-22s %-22s %d/3    %s ms" % (p["participant"], *("%s %s" % ("+".join(det[q][2]), {"juste": "ok", "defendable": "(defendable)", "faux": "NON"}[cl[q]]) for q in noms), score, duree))

n = len(complets)
print()
for q in noms:
    print("%s : %d/%d justes (+ %d defendables non comptees)" % (noms[q], tot[q], n, defend[q]))
print("participants a 3/3 : %d/%d" % (parfaits, n))
if n != 3:
    avertissements.append("le seuil (2 participants sur 3 a 3/3) est defini pour exactement 3 participants complets ; ici %d" % n)
verdict = "REUSSI" if n >= 3 and parfaits >= 2 else ("INCOMPLET (moins de 3 participants complets)" if n < 3 else "ECHOUE")
print("Verdict C2 (au moins 2 participants sur 3 a 3/3, reponses 'juste' seulement) : " + verdict)
if avertissements:
    print("\nAVERTISSEMENTS :")
    for a in avertissements: print("  - " + a)
print("\nReponses libres Q0 (a coder a la main : eglise / ville / cimetiere / chateau / statue ou roi / jeu / nuit ou brume / autre) :")
for p in complets:
    print("  %s Q0  (qu'est-ce que c'etait) : %s" % (p["participant"], str(p["reponses"].get("q0", "")).replace("\n", " ")))
    print("  %s Q0b (souvenirs, dans l'ordre) : %s" % (p["participant"], str(p["reponses"].get("q0b", "")).replace("\n", " ")))
