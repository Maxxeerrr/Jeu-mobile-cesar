#!/usr/bin/env python3
"""Critère 2 de la grille de revue (nuit 3) : contraste bâtiment / sol.

Outil de développement. Compare la luminance moyenne des sprites de bâtiments (pixels opaques)
à celle d'un morceau de sol vide pris sur une capture. Plus l'écart est grand, plus les
bâtiments ressortent. Repères : < 0,15 = 0 point ; 0,15 à 0,30 = 1 ; > 0,30 = 2.

Utilisation (depuis la racine du dépôt) :
    python godot/outils/mesurer_contraste.py <capture.png> x0 y0 x1 y1
(le rectangle est un morceau de sol sans bâtiment, en pixels de la capture)
Option --sprites : un second rectangle de la même capture, pris sur des bâtiments, remplace
la moyenne des fichiers de sprites (utile quand l'étalonnage de l'écran change leur teinte).
"""
import glob
import os
import sys

from PIL import Image

RACINE = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))


def lum(p) -> float:
    r, g, b = p[:3]
    return (0.2126 * r + 0.7152 * g + 0.0722 * b) / 255.0


def moyenne(image: Image.Image) -> float:
    pixels = list(image.convert("RGB").resize((64, 64)).get_flattened_data())
    return sum(lum(p) for p in pixels) / len(pixels)


def moyenne_des_sprites() -> float:
    total, n = 0.0, 0
    for f in glob.glob(os.path.join(RACINE, "godot", "assets", "sprites", "*.png")):
        im = Image.open(f).convert("RGBA")
        if im.width < 200:
            continue
        for p in im.resize((64, 64)).get_flattened_data():
            if p[3] > 200:
                total += lum(p)
                n += 1
    return total / max(n, 1)


def main() -> int:
    args = sys.argv[1:]
    if len(args) not in (5, 10):
        print(__doc__)
        return 2
    capture = Image.open(args[0])
    sol = moyenne(capture.crop(tuple(int(v) for v in args[1:5])))
    batis = moyenne(capture.crop(tuple(int(v) for v in args[6:10]))) if len(args) == 10 else moyenne_des_sprites()
    ecart = batis - sol
    note = 0 if abs(ecart) < 0.15 else (1 if abs(ecart) < 0.30 else 2)
    print(f"bâtiments {batis:.3f} · sol {sol:.3f} · écart {ecart:+.3f} => {note} point(s)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
