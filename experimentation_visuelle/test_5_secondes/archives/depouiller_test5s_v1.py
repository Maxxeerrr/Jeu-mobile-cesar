# Depouille le test des 5 secondes : lit resultats_test_5s.json (export de lancer_le_test.html) et cle_de_correction.json.
# Usage : python depouiller_test5s.py resultats_test_5s.json
import json, os, sys
cle = json.load(open(os.path.join(os.path.dirname(__file__), "..", "test_5_secondes", "cle_de_correction.json"), encoding="utf-8"))
data = json.load(open(sys.argv[1], encoding="utf-8"))["participants"]
zones = {"q1": set(cle["colosse"]), "q2": set(cle["vie"]), "q3": set(cle["mal"])}
noms = {"q1": "le plus important = Colosse", "q2": "le plus vivant = quartier servi", "q3": "le plus menace = quartier froid"}
tot = {q: 0 for q in zones}; parfaits = 0
print("%-6s %-8s %-8s %-8s %-6s  duree reelle" % ("part.", "Q1", "Q2", "Q3", "score"))
for p in data:
    r = p["reponses"]; ok = {q: r.get(q) in zones[q] for q in zones}
    for q in zones: tot[q] += ok[q]
    parfaits += all(ok.values())
    print("%-6s %-8s %-8s %-8s %d/3    %s ms" % (p["participant"], *(("%s %s" % (r.get(q, "-"), "ok" if ok[q] else "NON") for q in zones)), sum(ok.values()), p.get("duree_reelle_ms", "?")))
n = len(data); print()
for q in zones: print("%s : %d/%d" % (noms[q], tot[q], n))
print("participants a 3/3 : %d/%d" % (parfaits, n))
seuil = (2 * n + 2) // 3 if n else 0
verdict = "REUSSI" if n >= 3 and parfaits >= 2 else ("INCOMPLET (moins de 3 participants)" if n < 3 else "ECHOUE")
print("Verdict C2 (au moins 2 participants sur 3 a 3/3) : " + verdict)
print("Reponses libres (a coder a la main : eglise / ville / cimetiere / jeu / autre) :")
for p in data: print("  %s : %s" % (p["participant"], p["reponses"].get("q0", "").replace("\n", " ")))
