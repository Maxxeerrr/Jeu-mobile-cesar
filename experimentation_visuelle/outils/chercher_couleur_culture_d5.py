# Cherche des couleurs de « culture » qui respectent D5 (plus de violet : il est réservé à la malédiction) sans se confondre
# avec les autres catégories ni avec les couleurs-signaux, y compris en daltonisme et en niveaux de gris.
# Réutilise les mesures de mesurer_couleurs_d5.py. Aucune couleur n'est appliquée au jeu : ce sont des CANDIDATES chiffrées.
# Usage : python chercher_couleur_culture_d5.py
import colorsys, os, sys
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
src = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "mesurer_couleurs_d5.py"), encoding="utf-8").read().split("x = tableau")[0]
exec(src)                                                   # définit rgb, lab, de, simuler, DALTONISME, ACTUELLE

SIGNAUX = {"ambre": "e89a3c", "turquoise": "3fcfc0", "or": "e6b85c", "braise": "ff6a3a", "violet": "9b7be0"}   # charte 10 §1
AUTRES = {k: v for k, v in ACTUELLE.items() if k != "culture"}
AUTRES.update({"signal_" + k: v for k, v in SIGNAUX.items() if k != "violet"})                                  # le violet reste « malédiction » : on le garde aussi à distance
AUTRES["signal_violet"] = SIGNAUX["violet"]

def hexa(c): return "%02x%02x%02x" % tuple(int(round(v * 255)) for v in c)

def evaluer(h):
    c = rgb(h); pire = (999, None); pire_gris = (999, None)
    for nom, ref in AUTRES.items():
        r = rgb(ref)
        mn = min([de(c, r)] + [de(simuler(c, m), simuler(r, m)) for m in DALTONISME.values()])
        if mn < pire[0]: pire = (mn, nom)
        dl = abs(lab(c)[0] - lab(r)[0])
        if nom in ("sante", "signal_turquoise") and dl < pire_gris[0]: pire_gris = (dl, nom)
    return pire, pire_gris

candidats = []
# Intention de D5 : une couleur FROIDE, CLAIRE, « blanchie » (pas violette). On cherche dans la famille bleu-vert à bleu-glace,
# peu saturée, claire ; la santé reste le turquoise franc (#3fcfc0).
for teinte in range(150, 262, 3):
    for s in (0.08, 0.14, 0.2, 0.28, 0.36, 0.45):
        for v in (0.8, 0.86, 0.92, 0.98):
            r, g, b = colorsys.hsv_to_rgb(teinte / 360, s, v)
            h = hexa((r, g, b))
            (mn, contre), (dl, vs) = evaluer(h)
            candidats.append((mn, h, teinte, s, v, contre, dl))
candidats.sort(reverse=True)

print("Référence : turquoise blanchi proposé par D5 (#8fe0d6) : écart minimal %.1f (contre %s)" % evaluer("8fe0d6")[0])
print("\nMeilleures candidates (non violettes) : écart minimal toutes vues (normal + 3 daltonismes) contre toutes les autres couleurs\n")
print("%-8s %-6s %-26s %-18s" % ("couleur", "écart", "plus proche de", "teinte / sat. / val."))
vus = []
for mn, h, t, s, v, contre, dl in candidats:
    if any(abs(t - t2) < 24 and abs(v - v2) < 0.2 for t2, v2 in vus):
        continue                                           # une seule candidate par famille
    vus.append((t, v))
    print("#%-7s %-6.1f %-26s %d° / %.2f / %.2f   (écart de clarté vs santé ou turquoise-signal : %.1f)" % (h, mn, contre, t, s, v, dl))
    if len(vus) >= 6: break
print("\nLecture : un écart minimal > 20 est net ; 10 à 20 est limite en petit. La couleur choisie doit aussi garder l'idée de D5 (froide, claire, « blanchie »).")
