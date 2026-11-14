# Simulation « et si » (aucun humain, aucune image du jeu modifiée) :
# de combien faudrait-il renforcer la lumière des quartiers servis (ou assombrir les quartiers froids) pour que le modèle de saillance
# les fasse ressortir, sans que la statue perde sa première place ? Sert à orienter l'étape 2 (carte de lumière, 4 états d'habitation).
# Modèle de saillance : le même que mesurer_saillance_test5s.py (contraste local de luminosité et de couleur).
# Usage : python simuler_lumiere_test5s.py
import os
import numpy as np
from PIL import Image

ICI = os.path.dirname(os.path.abspath(__file__))
im = Image.open(os.path.join(ICI, "..", "test_5_secondes", "image_du_test.png")).convert("RGB")
W, H = im.size
ECH = 4
base = np.asarray(im.resize((W // ECH, H // ECH), Image.LANCZOS)).astype(float)
h, w = base.shape[:2]

def gauss(a, sigma):
    r = int(3 * sigma) + 1
    k = np.exp(-0.5 * (np.arange(-r, r + 1) / sigma) ** 2); k /= k.sum()
    a = np.apply_along_axis(lambda v: np.convolve(np.pad(v, r, mode="edge"), k, mode="valid"), 0, a)
    return np.apply_along_axis(lambda v: np.convolve(np.pad(v, r, mode="edge"), k, mode="valid"), 1, a)

def saillance(a):
    R, G, B = a[..., 0], a[..., 1], a[..., 2]
    total = 0
    for canal in ((R + G + B) / 3, R - G, B - (R + G) / 2):
        t = np.zeros((h, w))
        for fin, gros in ((1, 4), (2, 8), (4, 16), (2, 16), (4, 32)):
            t += np.abs(gauss(canal, fin) - gauss(canal, gros))
        total = total + t / (t.max() or 1)
    s = gauss(total, 3)
    return s / s.max()

cw, ch = w / 8, h / 4
def cases(s):
    return {"ABCDEFGH"[c] + str(l + 1): s[int(l * ch):int((l + 1) * ch), int(c * cw):int((c + 1) * cw)].mean() for l in range(4) for c in range(8)}

VIE = ["E3", "F2", "F3"]
MAL = ["B2", "B3", "C2", "C3", "D1", "D3", "D4", "E1", "E4", "G2", "G3"]
STATUE = ["D2", "E2"]

def masque_cases(noms):
    m = np.zeros((h, w), bool)
    for n in noms:
        c, l = "ABCDEFGH".index(n[0]), int(n[1]) - 1
        m[int(l * ch):int((l + 1) * ch), int(c * cw):int((c + 1) * cw)] = True
    return m

chaud = (base[..., 0] - base[..., 2] > 12) & (base.mean(axis=2) > 45)     # fenêtres ambre et pierre éclairée
m_vie, m_mal = masque_cases(VIE), masque_cases(MAL)
# La statue (zone de Q1) ne change jamais : on mesure seulement l'effet sur les quartiers
x0, y0, x1, y1 = 855 // ECH, 267 // ECH, 1064 // ECH, 532 // ECH
m_statue = np.zeros((h, w), bool); m_statue[y0:y1, x0:x1] = True

def appliquer(k_vie, k_mal, halo):
    a = base.copy()
    sel = chaud & m_vie & ~m_statue
    a[sel] = np.clip(a[sel] * k_vie, 0, 255)
    if halo > 0:                                                              # flaque ambre : la lumière déborde sur le sol autour des fenêtres éclairées
        lueur = gauss(np.where(sel, base.mean(axis=2), 0.0), 7)
        a[..., 0] = np.clip(a[..., 0] + halo * lueur * 1.0, 0, 255)
        a[..., 1] = np.clip(a[..., 1] + halo * lueur * 0.6, 0, 255)
    froid = m_mal & ~m_statue
    a[froid] = a[froid] * k_mal
    return a

def lumi_cases(a):
    lum = a.mean(axis=2)
    return {"ABCDEFGH"[c] + str(l + 1): lum[int(l * ch):int((l + 1) * ch), int(c * cw):int((c + 1) * cw)].mean() for l in range(4) for c in range(8)}

def lire_lum(a):                                                              # échelle « coup d'œil » : luminosité moyenne par case
    c = lumi_cases(a); rang = sorted(c, key=lambda k: -c[k])
    return np.mean([c[n] for n in VIE]), np.mean([c[n] for n in MAL]), [rang.index(n) + 1 for n in VIE], rang[:5]

def lire(s):
    c = cases(s)
    rang = sorted(c, key=lambda k: -c[k])
    return (np.mean([c[n] for n in VIE]), np.mean([c[n] for n in MAL]), [rang.index(n) + 1 for n in VIE], [rang.index(n) + 1 for n in STATUE], rang[:4])

print("%-46s %-8s %-8s %-14s %-9s %s" % ("variante", "vie", "froid", "rangs vie", "rang statue", "4 premières cases"))
for nom, p in (("référence (image du test)", (1.0, 1.0, 0)),
               ("fenêtres des quartiers servis x1,5", (1.5, 1.0, 0)),
               ("fenêtres des quartiers servis x2", (2.0, 1.0, 0)),
               ("fenêtres x2 + flaque ambre faible", (2.0, 1.0, 0.5)),
               ("fenêtres x2 + flaque ambre forte", (2.0, 1.0, 1.0)),
               ("quartiers froids assombris x0,6", (1.0, 0.6, 0)),
               ("fenêtres x2 + flaque forte + froid x0,6", (2.0, 0.6, 1.0)),
               ("fenêtres x3 + flaque forte + froid x0,5", (3.0, 0.5, 1.0))):
    a = appliquer(*p)
    v, f, rv, rs, top = lire(saillance(a))
    lv, lf, lrv, ltop = lire_lum(a)
    print("%-46s %-8.3f %-8.3f %-14s %-9s %-26s | lum. vie %.0f / froid %.0f, rangs vie %s" % (nom, v, f, rv, rs, top, lv, lf, lrv))
print("\nLecture : 'vie' = saillance moyenne de E3, F2, F3 ; 'froid' = celle des 11 cases froides ; rangs sur 32 cases (1 = la plus saillante).")
print("Objectif de lisibilité visé (hypothèse de travail) : les 3 cases 'vie' dans les 6 premières, la statue toujours dans les 3 premières.")
