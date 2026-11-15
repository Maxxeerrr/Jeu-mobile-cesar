# Porte G3 (15 novembre 2026) : les familles de quartier se distinguent-elles à la taille du dézoom maximal ?
# 1. Recouvrement des silhouettes (IoU, forme seule) à 46 px (taille d'un sprite à l'écran au dézoom maximal,
#    mesurée en jeu) : entre dessins d'un même rang, même famille contre familles différentes ; et entre monuments.
# 2. Écart de la couleur moyenne entre familles, multipliée par la teinte d'une maison tiède puis froide
#    (CarteDeLumiere.TEINTE_DE_L_ETAT).
# Usage (depuis la racine du dépôt) : python -I experimentation_visuelle/outils/mesurer_familles_g3.py
import glob, itertools, os
import numpy as np
from PIL import Image

DOSSIER = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "godot", "assets", "sprites", "familles")
F = ["os", "ardoise", "cuivre", "roc"]
RANGS = ["abri", "tombe", "caveau", "mausolee", "palais"]
T = 46
TIEDE, FROIDE = np.array([0.9, 0.87, 0.76]), np.array([0.4, 0.47, 0.6])

def charger(f, taille):
    return np.asarray(Image.open(f).convert("RGBa").resize((taille, taille), Image.LANCZOS).convert("RGBA")).astype(float) / 255

def masque(a): return a[..., 3] > 0.5
def iou(m1, m2): return (m1 & m2).sum() / max(1, (m1 | m2).sum())
def images(f, r): return sorted(glob.glob(os.path.join(DOSSIER, f"{f}_{r}_[0-9].png")))

print(f"Recouvrement des silhouettes à {T} px (1 = identiques) :")
for r in RANGS:
    par = {f: [masque(charger(x, T)) for x in images(f, r)] for f in F}
    intra = [iou(a, b) for f in F for a, b in itertools.combinations(par[f], 2)]
    inter = [iou(a, b) for f, g in itertools.combinations(F, 2) for a in par[f] for b in par[g]]
    print(f"  {r:9s} même famille {np.mean(intra):.2f}   autres familles {np.mean(inter):.2f}")
sig = {f: masque(charger(os.path.join(DOSSIER, f"{f}_palais_signature.png"), T)) for f in F}
print("  monuments :", "  ".join(f"{f}/{g} {iou(sig[f], sig[g]):.2f}" for f, g in itertools.combinations(F, 2)))
moy = {f: np.concatenate([charger(x, 64)[masque(charger(x, 64))][:, :3]
                          for r in RANGS for x in images(f, r)]).mean(0) for f in F}
print("Écart de couleur moyenne (sur 255), tiède / froid :")
for f, g in itertools.combinations(F, 2):
    d = moy[f] - moy[g]
    print(f"  {f}/{g} : {np.linalg.norm(d * TIEDE) * 255:.1f} / {np.linalg.norm(d * FROIDE) * 255:.1f}")
