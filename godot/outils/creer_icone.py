"""Fabrique l'icône de l'appli (S16) à partir de l'image du temple du jeu,
agrandie sans flou (pixel art), sur un fond chaud. Python + Pillow, outil de
développement seulement.

Utilisation (depuis godot/) :  python outils/creer_icone.py
"""
import os
from PIL import Image, ImageDraw

ICI = os.path.dirname(__file__)
SPRITE = os.path.join(ICI, "..", "assets", "sprites", "temple.png")
DOSSIER = os.path.join(ICI, "..", "assets", "icone")


def fond(taille):
    """Un dégradé du sable (en haut) à la terre cuite (en bas), avec un soleil."""
    im = Image.new("RGBA", (taille, taille))
    d = ImageDraw.Draw(im)
    haut, bas = (246, 214, 150), (196, 92, 55)
    for y in range(taille):
        t = y / (taille - 1)
        c = tuple(round(h + (b - h) * t) for h, b in zip(haut, bas))
        d.line([(0, y), (taille, y)], fill=c + (255,))
    r = taille * 0.22
    cx, cy = taille * 0.5, taille * 0.38
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(255, 240, 200, 150))
    return im


def temple(echelle):
    s = Image.open(SPRITE).convert("RGBA")
    return s.resize((s.width * echelle, s.height * echelle), Image.NEAREST)


def poser_au_centre(im, sprite, decalage_y=0):
    x = (im.width - sprite.width) // 2
    y = (im.height - sprite.height) // 2 + decalage_y
    im.alpha_composite(sprite, (x, y))
    return im


if __name__ == "__main__":
    os.makedirs(DOSSIER, exist_ok=True)
    # Icône classique 192 × 192 (et celle du projet Godot).
    poser_au_centre(fond(192), temple(5), 4).save(os.path.join(DOSSIER, "icone_192.png"))
    # Icône adaptative Android : fond et premier plan séparés, 432 × 432 ;
    # le temple reste dans la zone sûre (les 2/3 du milieu).
    fond(432).save(os.path.join(DOSSIER, "icone_fond_432.png"))
    poser_au_centre(Image.new("RGBA", (432, 432), (0, 0, 0, 0)), temple(8), 8).save(
        os.path.join(DOSSIER, "icone_premier_plan_432.png"))
    print("icônes écrites dans", DOSSIER)
