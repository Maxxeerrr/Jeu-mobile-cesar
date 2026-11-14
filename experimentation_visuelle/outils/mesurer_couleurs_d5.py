# Mesure pour la décision D5 : les couleurs de catégorie restent-elles distinguables ?
# Compare, pour chaque paire de catégories, l'écart de couleur (CIEDE2000 simplifié par ΔE76 en Lab) :
#   - en vision normale, et en simulation de daltonisme (protanopie, deutéranopie, tritanopie, matrices de Machado 2009, sévérité 1)
#   - en niveaux de gris (écart de luminance L*)
# pour la palette ACTUELLE du jeu (game/affichage.gd, COULEUR_DE_CATEGORIE) et la palette PROPOSÉE par D5 (culture : violet -> turquoise blanchi).
# Repères usuels de ΔE76 : < 10 très proche, 10 à 20 difficile à distinguer en petit, > 25 net.
# Usage : python mesurer_couleurs_d5.py
import itertools
import numpy as np

ACTUELLE = {"base": "cbbf9f", "habitation": "f0d49a", "vivres": "e89a3c", "sante": "3fcfc0", "culture": "9b7be0", "securite": "d65a3a"}
PROPOSEE = dict(ACTUELLE, culture="8fe0d6")

def rgb(h): return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)]) / 255.0
def lin(c): return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
def delin(c): return np.where(c <= 0.0031308, 12.92 * c, 1.055 * np.power(np.clip(c, 0, None), 1 / 2.4) - 0.055)
M = np.array([[0.4124, 0.3576, 0.1805], [0.2126, 0.7152, 0.0722], [0.0193, 0.1192, 0.9505]])
def lab(c):
    xyz = M @ lin(c) / np.array([0.95047, 1.0, 1.08883])
    f = np.where(xyz > 216 / 24389, np.cbrt(xyz), (24389 / 27 * xyz + 16) / 116)
    return np.array([116 * f[1] - 16, 500 * (f[0] - f[1]), 200 * (f[1] - f[2])])
DALTONISME = {   # Machado, Oliveira, Fernandes 2009, sévérité 1,0 (appliquée en RGB linéaire)
    "protanopie": np.array([[0.152286, 1.052583, -0.204868], [0.114503, 0.786281, 0.099216], [-0.003882, -0.048116, 1.051998]]),
    "deutéranopie": np.array([[0.367322, 0.860646, -0.227968], [0.280085, 0.672501, 0.047413], [-0.011820, 0.042940, 0.968881]]),
    "tritanopie": np.array([[1.255528, -0.076749, -0.178779], [-0.078411, 0.930809, 0.147602], [0.004733, 0.691367, 0.303900]]),
}
def simuler(c, m): return np.clip(delin(np.clip(m @ lin(c), 0, 1)), 0, 1)
def de(a, b): return float(np.linalg.norm(lab(a) - lab(b)))

def tableau(nom, pal):
    print("\n== %s ==" % nom)
    print("%-22s %7s %7s %7s %7s | %s" % ("paire", "normal", "prot.", "deut.", "trit.", "écart de luminance L* (gris)"))
    pires = []
    for a, b in itertools.combinations(pal, 2):
        ca, cb = rgb(pal[a]), rgb(pal[b])
        v = [de(ca, cb)] + [de(simuler(ca, m), simuler(cb, m)) for m in DALTONISME.values()]
        dl = abs(lab(ca)[0] - lab(cb)[0])
        pires.append((min(v), a, b, v, dl))
    for mn, a, b, v, dl in sorted(pires)[:6]:
        print("%-22s %7.1f %7.1f %7.1f %7.1f | %.1f" % (a + " / " + b, *v, dl))
    return {(a, b): (mn, dl) for mn, a, b, v, dl in pires}

x = tableau("palette ACTUELLE (les 6 paires les plus proches)", ACTUELLE)
y = tableau("palette PROPOSÉE par D5 (culture = turquoise blanchi #8fe0d6)", PROPOSEE)
(a1, l1), (a2, l2) = x[("sante", "culture")], y[("sante", "culture")]
print("\nPaire santé / culture : actuelle min(ΔE, daltonisme) = %.1f, écart de luminance %.1f  ->  proposée %.1f, écart de luminance %.1f" % (a1, l1, a2, l2))
print("Lecture : sous ~10 la paire se confond à petite taille ; en gris, un écart de L* sous ~10 interdit de les séparer par la seule clarté.")
