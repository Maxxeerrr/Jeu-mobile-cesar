# Mesure : l'image floue qui réapparaît pour pointer (Q1 à Q3) laisse-t-elle retrouver la statue SANS l'avoir vue pendant les 5 secondes ?
# Si oui, Q1 mesure « la statue est la tache la plus voyante de l'image floue », pas « l'œil l'a saisie en premier ».
# On rejoue le filtre de la page (flou gaussien + luminosité) et on regarde si la statue ressort comme tache la plus claire / contrastée.
# Usage : python mesurer_biais_flou_test5s.py
import os
import numpy as np
from PIL import Image, ImageFilter

ICI = os.path.dirname(os.path.abspath(__file__))
im = Image.open(os.path.join(ICI, "..", "test_5_secondes", "image_du_test.png")).convert("RGB")
W, H = im.size
ZONE = (855, 267, 1064, 532)                  # zone « juste » de Q1 (statue élargie de 40 px)

def traiter(flou_px, lum, gris, egalise):
    x = im.filter(ImageFilter.GaussianBlur(flou_px)) if flou_px else im
    a = np.asarray(x).astype(float)
    if gris:
        g = a.mean(axis=2, keepdims=True); a = np.repeat(g, 3, axis=2)
    a = np.clip(a * lum, 0, 255)
    if egalise:                                # écrase le contraste local : on garde seulement la silhouette générale de la ville
        a = 0.5 * a + 0.5 * a.mean()
    return a

def evaluer(a):
    lum = a.mean(axis=2)
    hors = np.ones_like(lum, bool); hors[ZONE[1]:ZONE[3], ZONE[0]:ZONE[2]] = False
    dans = lum[ZONE[1]:ZONE[3], ZONE[0]:ZONE[2]]
    # 1) le point le plus clair de l'image floue tombe-t-il dans la statue ?
    y, x = np.unravel_index(np.argmax(lum), lum.shape)
    max_dans = ZONE[0] <= x <= ZONE[2] and ZONE[1] <= y <= ZONE[3]
    # 2) rang de la statue parmi les cases de 120 x 120 px par luminosité moyenne (1 = la plus claire)
    pas = 120; scores = []
    for j in range(0, H - pas + 1, pas):
        for i in range(0, W - pas + 1, pas):
            scores.append((lum[j:j + pas, i:i + pas].mean(), i + pas / 2, j + pas / 2))
    scores.sort(reverse=True)
    rang = next((k + 1 for k, (_, cx, cy) in enumerate(scores) if ZONE[0] <= cx <= ZONE[2] and ZONE[1] <= cy <= ZONE[3]), None)
    # 3) l'or de la statue (rouge >> bleu) ressort-il encore ?
    chroma = a[..., 0] - a[..., 2]
    or_dans = chroma[ZONE[1]:ZONE[3], ZONE[0]:ZONE[2]].max(); or_hors = chroma[hors].max()
    return max_dans, rang, len(scores), or_dans, or_hors, dans.mean(), lum[hors].mean()

print("%-34s %-14s %-12s %-22s %s" % ("réglage", "plus clair", "rang statue", "or (rouge-bleu) dedans/hors", "lum. statue/reste"))
for nom, p in (("image NETTE (pour mémoire)", (0, 1.0, False, False)),
               ("PAGE ACTUELLE : flou 14 px, lum x1,5", (14, 1.5, False, False)),
               ("flou 30 px, lum x1,5", (30, 1.5, False, False)),
               ("flou 30 px, gris, lum x1,5", (30, 1.5, True, False)),
               ("flou 50 px, gris, lum x1,5", (50, 1.5, True, False)),
               ("flou 50 px, gris, contraste réduit", (50, 1.5, True, True)),
               ("flou 80 px, gris, contraste réduit", (80, 1.5, True, True))):
    md, rang, n, od, oh, ld, lh = evaluer(traiter(*p))
    print("%-34s %-14s %-12s %-22s %.0f / %.0f" % (nom, "statue" if md else "ailleurs", "%d sur %d" % (rang, n), "%.0f / %.0f" % (od, oh), ld, lh))
