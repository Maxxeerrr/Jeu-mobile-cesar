"""Dessine en pixel art (32 x 32) les 6 bâtiments qui n'ont pas d'image.
Vue 3/4 iso (2:1), même palette que les sprites PixelLab existants."""
import os
import random
import sys
from PIL import Image, ImageDraw

SORTIE = sys.argv[1] if len(sys.argv) > 1 else "."

OUT = (71, 43, 51, 255)
TOIT = [(232, 146, 88, 255), (218, 128, 74, 255), (194, 92, 55, 255), (162, 71, 50, 255), (139, 62, 48, 255)]
MUR = [(236, 214, 178, 255), (225, 198, 161, 255), (206, 171, 132, 255), (173, 122, 83, 255), (148, 99, 71, 255)]
MARBRE = [(248, 244, 234, 255), (228, 222, 208, 255), (205, 196, 180, 255), (170, 160, 146, 255)]
PIERRE = [(200, 190, 170, 255), (176, 164, 144, 255), (150, 138, 120, 255), (120, 108, 96, 255)]
EAU = [(210, 240, 252, 255), (130, 200, 236, 255), (82, 156, 214, 255), (52, 112, 176, 255)]
ROUGE = [(226, 70, 52, 255), (186, 44, 40, 255), (130, 30, 34, 255)]
FEU = [(255, 236, 120, 255), (255, 184, 60, 255), (236, 108, 36, 255)]
BOIS = [(150, 100, 60, 255), (110, 70, 45, 255)]
BRONZE = [(150, 130, 90, 255), (100, 85, 60, 255)]


def P(x, y, z):
    return (16 + (x - y), 16 + (x + y) / 2.0 - z)


def poly(d, pts, c):
    d.polygon([(round(a), round(b)) for a, b in pts], fill=c)


def boite(d, x0, y0, x1, y1, z0, z1, haut, gauche, droite):
    poly(d, [P(x0, y1, z0), P(x1, y1, z0), P(x1, y1, z1), P(x0, y1, z1)], gauche)
    poly(d, [P(x1, y0, z0), P(x1, y1, z0), P(x1, y1, z1), P(x1, y0, z1)], droite)
    poly(d, [P(x0, y0, z1), P(x1, y0, z1), P(x1, y1, z1), P(x0, y1, z1)], haut)


def toit_a_deux_pans(d, x0, y0, x1, y1, z, h):
    """Faîtage le long de x."""
    ym = (y0 + y1) / 2.0
    poly(d, [P(x0, y0, z), P(x1, y0, z), P(x1, ym, z + h), P(x0, ym, z + h)], TOIT[3])
    poly(d, [P(x0, y1, z), P(x1, y1, z), P(x1, ym, z + h), P(x0, ym, z + h)], TOIT[1])
    poly(d, [P(x1, y0, z), P(x1, y1, z), P(x1, ym, z + h)], MUR[2])


def toit_en_croupe(d, x0, y0, x1, y1, z, h):
    cx, cy = (x0 + x1) / 2.0, (y0 + y1) / 2.0
    s = P(cx, cy, z + h)
    poly(d, [P(x0, y0, z), P(x1, y0, z), s], TOIT[3])
    poly(d, [P(x0, y0, z), P(x0, y1, z), s], TOIT[3])
    poly(d, [P(x0, y1, z), P(x1, y1, z), s], TOIT[1])
    poly(d, [P(x1, y0, z), P(x1, y1, z), s], TOIT[2])


def colonnes_gauche(d, x0, x1, y, z0, z1, pas=2, c=MARBRE[0], ombre=MARBRE[3]):
    x = x0 + 0.5
    while x <= x1:
        a, b = P(x, y, z0), P(x, y, z1)
        d.line([(round(a[0]), round(a[1])), (round(b[0]), round(b[1]))], fill=c)
        d.line([(round(a[0]) + 1, round(a[1])), (round(b[0]) + 1, round(b[1]))], fill=ombre)
        x += pas


def colonnes_droite(d, y0, y1, x, z0, z1, pas=2, c=MARBRE[1], ombre=MARBRE[3]):
    y = y0 + 0.5
    while y <= y1:
        a, b = P(x, y, z0), P(x, y, z1)
        d.line([(round(a[0]), round(a[1])), (round(b[0]), round(b[1]))], fill=c)
        d.line([(round(a[0]) - 1, round(a[1])), (round(b[0]) - 1, round(b[1]))], fill=ombre)
        y += pas


def px(im, x, y, c):
    if 0 <= x < 32 and 0 <= y < 32:
        im.putpixel((x, y), c)


def texture(im, couleurs, graine, force=10):
    """Un léger grain sur les grandes surfaces (comme les sprites PixelLab)."""
    r = random.Random(graine)
    ens = set(couleurs)
    for y in range(32):
        for x in range(32):
            p = im.getpixel((x, y))
            if p in ens and r.random() < 0.18:
                k = r.choice([-force, force])
                im.putpixel((x, y), tuple(max(0, min(255, v + k)) for v in p[:3]) + (255,))


def tuiles(im):
    """Rangs de tuiles : une ligne sur deux un peu plus sombre sur les toits."""
    ens = set(TOIT)
    for y in range(0, 32, 2):
        for x in range(32):
            p = im.getpixel((x, y))
            if p in ens:
                i = TOIT.index(p)
                im.putpixel((x, y), TOIT[min(i + 1, len(TOIT) - 1)])


def contour(im):
    """Contour sombre sur le bord de la silhouette."""
    a = im.copy()
    for y in range(32):
        for x in range(32):
            if a.getpixel((x, y))[3] == 0:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if not (0 <= nx < 32 and 0 <= ny < 32) or a.getpixel((nx, ny))[3] == 0:
                    im.putpixel((x, y), OUT)
                    break


def ombre_au_sol(d, x0, y0, x1, y1):
    poly(d, [P(x0, y0 + 1.5, 0), P(x1 + 1.5, y0, 0), P(x1 + 1.5, y1 + 1.5, 0), P(x0, y1 + 1.5, 0)], (40, 50, 30, 90))


def nouveau():
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


# ─── 1. Petit autel ───
def petit_autel():
    im, d = nouveau()
    boite(d, 3, 3, 12, 12, 0, 2, PIERRE[0], PIERRE[1], PIERRE[2])
    boite(d, 5, 5, 10, 10, 2, 3, MARBRE[1], MARBRE[2], MARBRE[3])
    boite(d, 6, 6, 9, 9, 3, 8, MARBRE[0], MARBRE[1], MARBRE[2])
    boite(d, 5.5, 5.5, 9.5, 9.5, 8, 9, MARBRE[1], MARBRE[2], MARBRE[3])
    texture(im, PIERRE[:3] + MARBRE[:3], 1, 8)
    contour(im)
    # la flamme
    cx, cy = P(7.5, 7.5, 9)
    cx, cy = round(cx), round(cy)
    for (x, y, c) in [(0, -1, FEU[2]), (-1, -1, FEU[2]), (1, -1, FEU[2]), (0, -2, FEU[1]), (-1, -2, FEU[1]),
                      (0, -3, FEU[0]), (1, -3, FEU[1]), (0, -4, FEU[0]), (0, -5, FEU[1])]:
        px(im, cx + x, cy + y, c)
    # deux petits vases d'offrande
    for (vx, vy) in [P(4, 11, 2), P(11, 4, 2)]:
        px(im, round(vx), round(vy) - 1, TOIT[2])
        px(im, round(vx), round(vy) - 2, TOIT[1])
    return im


# ─── 2. Bassin public ───
def bassin():
    im, d = nouveau()
    boite(d, 1, 3, 14, 12, 0, 3, PIERRE[0], PIERRE[1], PIERRE[2])
    # l'eau, en creux dans le rebord
    poly(d, [P(2.5, 4.5, 2.5), P(12.5, 4.5, 2.5), P(12.5, 10.5, 2.5), P(2.5, 10.5, 2.5)], EAU[2])
    poly(d, [P(3.5, 5.5, 2.5), P(12.5, 5.5, 2.5), P(12.5, 10.5, 2.5), P(3.5, 10.5, 2.5)], EAU[1])
    # la bouche d'eau, au fond
    boite(d, 6.5, 3, 8.5, 4.5, 3, 8, MARBRE[0], MARBRE[1], MARBRE[2])
    texture(im, PIERRE[:3], 2, 8)
    contour(im)
    # reflets et filet d'eau
    r = random.Random(3)
    for _ in range(9):
        x, y = P(r.uniform(4, 12), r.uniform(6, 10), 2.5)
        px(im, round(x), round(y), EAU[0])
    bx, by = P(7.5, 5, 6.5)
    for k in range(4):
        px(im, round(bx), round(by) + k, EAU[0] if k % 2 == 0 else EAU[1])
    return im


# ─── 3. Bains publics ───
def bains():
    im, d = nouveau()
    boite(d, 1, 1, 14, 14, 0, 9, MUR[1], MUR[1], MUR[3])
    # soubassement
    poly(d, [P(1, 14, 0), P(14, 14, 0), P(14, 14, 1.5), P(1, 14, 1.5)], PIERRE[1])
    poly(d, [P(14, 1, 0), P(14, 14, 0), P(14, 14, 1.5), P(14, 1, 1.5)], PIERRE[2])
    # fenêtres en arc, petites, sur les deux faces
    for x in (3.5, 7.5, 11.5):
        poly(d, [P(x - 0.7, 14, 3), P(x + 0.7, 14, 3), P(x + 0.7, 14, 5.5), P(x - 0.7, 14, 5.5)], (96, 52, 50, 255))
        px(im, round(P(x, 14, 6.3)[0]), round(P(x, 14, 6.3)[1]), (96, 52, 50, 255))
    for y in (3.5, 7.5, 11.5):
        poly(d, [P(14, y - 0.7, 3), P(14, y + 0.7, 3), P(14, y + 0.7, 5.5), P(14, y - 0.7, 5.5)], OUT)
    # corniche claire
    poly(d, [P(1, 14, 8), P(14, 14, 8), P(14, 14, 9), P(1, 14, 9)], MUR[0])
    poly(d, [P(14, 1, 8), P(14, 14, 8), P(14, 14, 9), P(14, 1, 9)], MUR[2])
    # le dôme, posé au milieu du toit plat
    cx, cy = P(7.5, 7.5, 9)
    cx, cy = round(cx), round(cy)
    d.ellipse([cx - 8, cy - 4, cx + 8, cy + 4], fill=MUR[3])
    d.chord([cx - 7, cy - 10, cx + 7, cy + 4], 180, 360, fill=TOIT[2])
    d.chord([cx - 7, cy - 10, cx + 1, cy + 4], 180, 270, fill=TOIT[1])
    d.chord([cx - 5, cy - 9, cx - 1, cy - 2], 180, 270, fill=TOIT[0])
    d.rectangle([cx - 1, cy - 5, cx, cy - 4], fill=MARBRE[1])
    tuiles(im)
    texture(im, MUR[:4], 4, 7)
    contour(im)
    # vapeur
    for (x, y) in [(cx + 2, cy - 6), (cx + 3, cy - 7), (cx + 2, cy - 8), (cx + 3, cy - 9), (cx - 3, cy - 7), (cx - 4, cy - 8)]:
        if im.getpixel((x, y))[3] == 0:
            px(im, x, y, (235, 235, 235, 170))
    return im


# ─── 4. Forum ───
def forum():
    im, d = nouveau()
    boite(d, 0, 0, 15, 15, 0, 1, PIERRE[0], PIERRE[1], PIERRE[2])
    # dalles
    for k in range(3, 15, 3):
        a, b = P(k, 0, 1), P(k, 15, 1)
        d.line([(round(a[0]), round(a[1])), (round(b[0]), round(b[1]))], fill=PIERRE[1])
        a, b = P(0, k, 1), P(15, k, 1)
        d.line([(round(a[0]), round(a[1])), (round(b[0]), round(b[1]))], fill=PIERRE[1])
    # portique au fond (le long de y = 0..3)
    boite(d, 0.5, 0.5, 14.5, 3, 1, 2, MARBRE[1], MARBRE[2], MARBRE[3])
    poly(d, [P(0.5, 0.5, 2), P(14.5, 0.5, 2), P(14.5, 0.5, 9), P(0.5, 0.5, 9)], MARBRE[3])
    colonnes_gauche(d, 1, 14, 3, 2, 9, pas=2)
    boite(d, 0, 0, 15, 3.5, 9, 10, MARBRE[0], MARBRE[1], MARBRE[2])
    toit_a_deux_pans(d, 0, 0, 15, 3.5, 10, 2.5)
    # portique sur le côté gauche (le long de x = 0..3)
    boite(d, 0.5, 3.5, 3, 14.5, 1, 2, MARBRE[1], MARBRE[2], MARBRE[3])
    colonnes_droite(d, 4, 14, 3, 2, 8, pas=2)
    boite(d, 0, 3.5, 3.5, 15, 8, 9, MARBRE[0], MARBRE[1], MARBRE[2])
    # la statue, au milieu
    boite(d, 8, 8, 10, 10, 1, 4, MARBRE[0], MARBRE[1], MARBRE[2])
    sx, sy = P(9, 9, 4)
    sx, sy = round(sx), round(sy)
    for (x, y, c) in [(0, -1, BRONZE[1]), (1, -1, BRONZE[1]), (0, -2, BRONZE[0]), (1, -2, BRONZE[1]),
                      (0, -3, BRONZE[0]), (1, -3, BRONZE[1]), (-1, -3, BRONZE[0]), (0, -4, BRONZE[0]), (0, -5, BRONZE[0])]:
        px(im, sx + x, sy + y, c)
    tuiles(im)
    texture(im, PIERRE[:2], 5, 6)
    contour(im)
    return im


# ─── 5. Odéon ───
def odeon():
    im, d = nouveau()
    boite(d, 2, 2, 13, 13, 0, 7, MUR[1], MUR[1], MUR[3])
    # gradins visibles par de grandes arcades sur la face droite
    for y in (4, 7.5, 11):
        poly(d, [P(13, y - 1, 1), P(13, y + 1, 1), P(13, y + 1, 4.5), P(13, y, 5.5), P(13, y - 1, 4.5)], (96, 52, 50, 255))
    # entrée à colonnes sur la face gauche
    poly(d, [P(4, 13, 0), P(11, 13, 0), P(11, 13, 6), P(4, 13, 6)], MUR[3])
    colonnes_gauche(d, 4, 11, 13.6, 0, 6, pas=2)
    poly(d, [P(3.5, 13.8, 6), P(11.5, 13.8, 6), P(7.5, 13.8, 8.5)], MARBRE[1])
    toit_en_croupe(d, 1.5, 1.5, 13.5, 13.5, 7, 6)
    tuiles(im)
    texture(im, MUR[:3], 6, 7)
    contour(im)
    return im


# ─── 6. Poste de vigiles ───
def vigiles():
    im, d = nouveau()
    boite(d, 3, 3, 12, 12, 0, 7, MUR[1], MUR[1], MUR[3])
    # soubassement de pierre
    poly(d, [P(3, 12, 0), P(12, 12, 0), P(12, 12, 1.5), P(3, 12, 1.5)], PIERRE[1])
    poly(d, [P(12, 3, 0), P(12, 12, 0), P(12, 12, 1.5), P(12, 3, 1.5)], PIERRE[2])
    # porte rouge
    poly(d, [P(6, 12, 0), P(9, 12, 0), P(9, 12, 4.5), P(7.5, 12, 5.5), P(6, 12, 4.5)], ROUGE[1])
    poly(d, [P(6.6, 12, 0.5), P(8.4, 12, 0.5), P(8.4, 12, 4), P(6.6, 12, 4)], ROUGE[0])
    # petite fenêtre sur la face droite
    poly(d, [P(12, 6, 3.5), P(12, 8, 3.5), P(12, 8, 5), P(12, 6, 5)], (96, 52, 50, 255))
    toit_a_deux_pans(d, 2.5, 2.5, 12.5, 12.5, 7, 4)
    tuiles(im)
    texture(im, MUR[:3], 7, 7)
    contour(im)
    # échelle appuyée sur la face droite
    for k in range(0, 9):
        a = P(12.6, 10, k * 0.9)
        px(im, round(a[0]), round(a[1]), BOIS[0])
        b = P(12.6, 8.4, k * 0.9)
        px(im, round(b[0]), round(b[1]), BOIS[0])
        if k % 2 == 0:
            for t in (8.8, 9.4):
                c = P(12.6, t, k * 0.9)
                px(im, round(c[0]), round(c[1]), BOIS[1])
    # seau
    sx, sy = P(13, 4.5, 0)
    sx, sy = round(sx), round(sy)
    for (x, y, c) in [(0, -1, PIERRE[2]), (1, -1, PIERRE[3]), (0, -2, PIERRE[1]), (1, -2, PIERRE[2]), (0, -3, OUT), (1, -3, OUT)]:
        px(im, sx + x, sy + y, c)
    # bannière rouge au faîte
    fx, fy = P(7.5, 7.5, 11)
    fx, fy = round(fx), round(fy)
    for k in range(0, 6):
        px(im, fx, fy - k, BOIS[1])
    for (x, y, c) in [(1, -5, ROUGE[0]), (2, -5, ROUGE[0]), (3, -5, ROUGE[1]), (1, -4, ROUGE[0]), (2, -4, ROUGE[1]), (3, -4, ROUGE[2]), (1, -3, ROUGE[1])]:
        px(im, fx + x, fy + y, c)
    return im


SPRITES = {
    "petitAutel": petit_autel,
    "bassin": bassin,
    "bains": bains,
    "forum": forum,
    "odeon": odeon,
    "vigiles": vigiles,
}

if __name__ == "__main__":
    os.makedirs(SORTIE, exist_ok=True)
    planche = Image.new("RGBA", (256 * len(SPRITES), 256), (60, 90, 40, 255))
    for i, (nom, f) in enumerate(SPRITES.items()):
        im = f()
        im.save(os.path.join(SORTIE, nom + ".png"))
        planche.alpha_composite(im.resize((256, 256), Image.NEAREST), (i * 256, 0))
    planche.save(os.path.join(SORTIE, "_planche.png"))
    print("ok")
