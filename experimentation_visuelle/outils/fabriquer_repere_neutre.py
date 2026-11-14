# Fabrique test_5_secondes/repere_neutre.png : une image de repérage SANS information sur la lumière ni sur la statue.
# Elle montre seulement où se trouve la ville (empreinte des habitations, d'après outils/donnees_audit_cle_test5s.txt),
# pour que le participant pointe de mémoire, sans pouvoir répondre en cherchant la tache la plus claire ou la plus dorée.
# Usage : python fabriquer_repere_neutre.py
import os
import numpy as np
from PIL import Image, ImageFilter

ICI = os.path.dirname(os.path.abspath(__file__))
W, H = 1920, 1061
pts = []
for ligne in open(os.path.join(ICI, "donnees_audit_cle_test5s.txt"), encoding="utf-8"):
    t = ligne.strip().split("|")
    if t[0] == "MAISON":
        pts.append((float(t[4]), float(t[5])))
# Enveloppe convexe des habitations (aucun trou : sinon la place vide de la statue se verrait)
def enveloppe(points):
    points = sorted(set(points))
    def croix(o, a, b): return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    bas = []
    for q in points:
        while len(bas) >= 2 and croix(bas[-2], bas[-1], q) <= 0: bas.pop()
        bas.append(q)
    haut = []
    for q in reversed(points):
        while len(haut) >= 2 and croix(haut[-2], haut[-1], q) <= 0: haut.pop()
        haut.append(q)
    return bas[:-1] + haut[:-1]
from PIL import ImageDraw
marge = [(x + dx, y + dy) for x, y in pts for dx, dy in ((-30, 0), (30, 0), (0, -18), (0, 18))]
masque = Image.new("L", (W, H), 0)
ImageDraw.Draw(masque).polygon(enveloppe(marge), fill=255)
masque = masque.filter(ImageFilter.GaussianBlur(6))
m = np.asarray(masque).astype(float) / 255.0
fond = np.array([22, 24, 24], float); ville = np.array([70, 76, 74], float)   # luminosité uniforme dans la ville : aucune indication de vie
img = fond[None, None, :] * (1 - m[..., None]) + ville[None, None, :] * m[..., None]
Image.fromarray(img.astype("uint8")).save(os.path.join(ICI, "..", "test_5_secondes", "repere_neutre.png"))
print("repere_neutre.png écrit (%d habitations)" % len(pts))
