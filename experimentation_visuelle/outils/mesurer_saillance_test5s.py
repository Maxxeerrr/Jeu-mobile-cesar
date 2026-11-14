# Prédiction « où l'œil va en premier » : modèle de saillance simplifié (centre-périphérie, type Itti-Koch) sur l'image du test.
# Ce n'est PAS un participant : c'est un point de comparaison objectif, avant les vrais résultats.
# Il répond à : la statue est-elle ce que l'image met le plus en avant ? Les quartiers servis ressortent-ils ?
# Usage : python mesurer_saillance_test5s.py [chemin_image] [dossier_de_sortie_pour_la_carte]
import os, sys
import numpy as np
from PIL import Image

ICI = os.path.dirname(os.path.abspath(__file__))
chemin = sys.argv[1] if len(sys.argv) > 1 else os.path.join(ICI, "..", "test_5_secondes", "image_du_test.png")
sortie = sys.argv[2] if len(sys.argv) > 2 else None
im = Image.open(chemin).convert("RGB")
W, H = im.size
ECH = 4                                                     # on travaille à 1/4 de la taille (480 x 265)
petit = np.asarray(im.resize((W // ECH, H // ECH), Image.LANCZOS)).astype(float)
h, w = petit.shape[:2]

def gauss(a, sigma):
    r = int(3 * sigma) + 1
    k = np.exp(-0.5 * (np.arange(-r, r + 1) / sigma) ** 2); k /= k.sum()
    a = np.apply_along_axis(lambda v: np.convolve(np.pad(v, r, mode="edge"), k, mode="valid"), 0, a)
    return np.apply_along_axis(lambda v: np.convolve(np.pad(v, r, mode="edge"), k, mode="valid"), 1, a)

R, G, B = petit[..., 0], petit[..., 1], petit[..., 2]
lum = (R + G + B) / 3
rg = R - G
by = B - (R + G) / 2
cartes = []
for canal, poids in ((lum, 1.0), (rg, 1.0), (by, 1.0)):
    total = np.zeros((h, w))
    for fin, gros in ((1, 4), (2, 8), (4, 16), (2, 16), (4, 32)):   # centre-périphérie : petit flou moins gros flou
        total += np.abs(gauss(canal, fin) - gauss(canal, gros))
    total /= total.max() if total.max() else 1
    cartes.append(poids * total)
sai = sum(cartes)
sai = gauss(sai, 3)
sai /= sai.max()

# ── Lectures ──
x0, y0, x1, y1 = [v // ECH for v in (855, 267, 1064, 532)]      # zone « juste » de Q1
zone = sai[y0:y1, x0:x1]
hors = np.ones_like(sai, bool); hors[y0:y1, x0:x1] = False
yy, xx = np.unravel_index(np.argmax(sai), sai.shape)
print("Point le plus saillant : (%d, %d) px de l'image -> %s" % (xx * ECH, yy * ECH, "DANS la zone de la statue" if x0 <= xx <= x1 and y0 <= yy <= y1 else "ailleurs"))
print("Saillance moyenne : statue %.2f ; reste de l'image %.2f ; reste de la ville construite : voir cases ci-dessous" % (zone.mean(), sai[hors].mean()))
# top 10 % des pixels : où sont-ils ?
seuil = np.quantile(sai, 0.97)
fort = sai >= seuil
print("Parmi les 3 %% de pixels les plus saillants : %.0f %% sont dans la zone de la statue (la zone fait %.1f %% de l'image)" % (100 * fort[y0:y1, x0:x1].sum() / fort.sum(), 100 * zone.size / sai.size))

cw, ch = w / 8, h / 4
moy = {}
for l in range(4):
    for c in range(8):
        moy["ABCDEFGH"[c] + str(l + 1)] = sai[int(l * ch):int((l + 1) * ch), int(c * cw):int((c + 1) * cw)].mean()
classement = sorted(moy, key=lambda k: -moy[k])
print("\nSaillance moyenne par case (rang entre parenthèses) :")
for l in range(4):
    print("  " + "  ".join("%s %.2f (%2d)" % ("ABCDEFGH"[c] + str(l + 1), moy["ABCDEFGH"[c] + str(l + 1)], classement.index("ABCDEFGH"[c] + str(l + 1)) + 1) for c in range(8)))
vie, mal = ["E3", "F2", "F3"], ["B2", "B3", "C2", "C3", "D1", "D3", "D4", "E1", "E4", "G2", "G3"]
print("\nCases 'vie' (E3, F2, F3) : saillance moyenne %.2f, rangs %s" % (np.mean([moy[c] for c in vie]), [classement.index(c) + 1 for c in vie]))
print("Cases 'mal' : saillance moyenne %.2f, rangs %s" % (np.mean([moy[c] for c in mal]), sorted(classement.index(c) + 1 for c in mal)))
print("Cases E2/D2 (statue) : rangs %s" % [classement.index(c) + 1 for c in ("D2", "E2")])
print("Les 5 cases les plus saillantes : %s" % classement[:5])

if sortie:
    os.makedirs(sortie, exist_ok=True)
    carte = (255 * sai).astype("uint8")
    fond = np.asarray(im.resize((w, h))).astype(float)
    teinte = np.zeros_like(fond); teinte[..., 0] = 255 * sai; teinte[..., 1] = 90 * sai
    Image.fromarray(np.clip(0.55 * fond + 0.9 * teinte, 0, 255).astype("uint8")).resize((W // 2, H // 2)).save(os.path.join(sortie, "saillance_superposee.png"))
    print("Carte écrite dans", os.path.abspath(sortie))
