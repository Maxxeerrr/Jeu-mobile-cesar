# Compare les silhouettes (forme seule, meme largeur, pied aligne) : recouvrement IoU. 0 = tout different, 1 = identiques.
# Usage : python analyser_silhouettes.py [recherche]
import itertools, os, sys, warnings
warnings.filterwarnings("ignore")
from PIL import Image
import numpy as np
D = os.path.join(os.path.dirname(__file__), "..", "prototype_v2", "images")
def masque(nom):
    im = Image.open(os.path.join(D, nom + ".png")).convert("RGBA")
    a = im.getchannel("A").point(lambda v: 255 if v > 20 else 0); a = a.crop(a.getbbox())
    return np.array(a.resize((100, max(1, round(100 * a.height / a.width)))), dtype=bool)
def etire(m, sx=1.0, sy=1.0):
    h, w = m.shape; im = Image.fromarray((m * 255).astype("uint8")).resize((max(1, round(w * sx)), max(1, round(h * sy))))
    return np.array(im) > 127
def iou(a, b, w=100):
    # centre horizontalement, pied aligne
    H = max(a.shape[0], b.shape[0]); W = max(a.shape[1], b.shape[1])
    def cadre(m):
        c = np.zeros((H, W), bool); x = (W - m.shape[1]) // 2; c[H - m.shape[0]:, x:x + m.shape[1]] = m; return c
    A, B = cadre(a), cadre(b); return (A & B).sum() / max((A | B).sum(), 1)
def hl(m): return m.shape[0] / m.shape[1]
if __name__ == "__main__":
    pool = sorted(f[:-4] for f in os.listdir(D) if f.endswith(".png") and f.startswith(("bat_", "jeu_")) and "sanctuaire" not in f)
    M = {n: masque(n) for n in pool}
    if len(sys.argv) > 1 and sys.argv[1] == "recherche":
        # meilleurs triplets (rang 2, 3, 4) dans le pool, sans etirement puis avec etirement vertical <= x1.3
        cands = [n for n in pool if "palais" not in n and n not in ("jeu_palais", "jeu_temple", "jeu_ecole", "bat_jardin", "jeu_ferme", "jeu_grenier", "jeu_marche", "jeu_theatre", "jeu_forum", "jeu_fontaine", "jeu_puits", "jeu_vigiles", "bat_bains")]
        print("candidats rangs 2-4 :", cands)
        for n in cands: print("  %-18s h/l %.2f" % (n, hl(M[n])))
