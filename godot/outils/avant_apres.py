#!/usr/bin/env python3
"""Compose une image « avant / après » côte à côte (nuit 3, test de la surprise).

Outil de développement, pas une partie du jeu. Bibliothèque : Pillow.

Utilisation (depuis la racine du dépôt) :
    python godot/outils/avant_apres.py <avant.png> <après.png> <sortie.png>
Les deux images sont mises à la même hauteur (960 px de large chacune), séparées d'un filet,
avec une étiquette « AVANT » / « APRÈS » dans le coin.
"""
import sys

from PIL import Image, ImageDraw


def main() -> int:
    if len(sys.argv) != 4:
        print(__doc__)
        return 2
    avant = Image.open(sys.argv[1]).convert("RGB")
    apres = Image.open(sys.argv[2]).convert("RGB")
    largeur = 960
    hauteur = int(avant.height * largeur / avant.width)
    avant = avant.resize((largeur, hauteur), Image.LANCZOS)
    apres = apres.resize((largeur, int(apres.height * largeur / apres.width)), Image.LANCZOS)
    planche = Image.new("RGB", (largeur * 2 + 8, max(hauteur, apres.height)), (230, 184, 92))
    planche.paste(avant, (0, 0))
    planche.paste(apres, (largeur + 8, 0))
    dessin = ImageDraw.Draw(planche)
    for x, texte in ((12, "AVANT"), (largeur + 20, "APRES")):
        dessin.rectangle((x - 4, hauteur - 40, x + 80, hauteur - 12), fill=(15, 23, 26))
        dessin.text((x + 4, hauteur - 34), texte, fill=(236, 228, 207))
    planche.save(sys.argv[3])
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
