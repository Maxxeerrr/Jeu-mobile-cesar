#!/usr/bin/env python3
"""Découpe une planche d'icônes (grille régulière, fond transparent) en icônes carrées.

Outil de développement (nuit 3), pas une partie du jeu. Bibliothèque : Pillow.
Chaque case de la grille est recadrée sur sa partie visible (opacité > 40), centrée dans un
carré avec une petite marge, puis réduite à la taille voulue (lissage de qualité).

Utilisation (depuis la racine du dépôt) :
    python godot/outils/decouper_planche.py <planche.png> <colonnes> <lignes> <dossier> nom1 nom2 ...
    (un nom par case, de gauche à droite puis de haut en bas ; « - » saute une case)
Options : --taille N (128 par défaut) ; --apercu fichier.png (planche de contrôle à 32 et 48 px) ;
--pied (décor debout : le motif touche le bas du carré, centré en largeur).
"""
import argparse
import os

from PIL import Image

SEUIL = 40
MARGE = 0.06


def boite_visible(case: Image.Image):
    alpha = case.getchannel("A").point(lambda v: 255 if v > SEUIL else 0)
    return alpha.getbbox()


def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("planche")
    p.add_argument("colonnes", type=int)
    p.add_argument("lignes", type=int)
    p.add_argument("dossier")
    p.add_argument("noms", nargs="+")
    p.add_argument("--taille", type=int, default=128)
    p.add_argument("--apercu", default="")
    p.add_argument("--pied", action="store_true", help="pose le motif en bas du carré (décor debout), au lieu de le centrer")
    a = p.parse_args()

    planche = Image.open(a.planche).convert("RGBA")
    lc, hc = planche.width / a.colonnes, planche.height / a.lignes
    os.makedirs(a.dossier, exist_ok=True)
    faites = []
    for i, nom in enumerate(a.noms):
        if nom == "-":
            continue
        col, lig = i % a.colonnes, i // a.colonnes
        case = planche.crop((int(col * lc), int(lig * hc), int((col + 1) * lc), int((lig + 1) * hc)))
        boite = boite_visible(case)
        if boite is None:
            print(f"{nom} : case vide")
            continue
        motif = case.crop(boite)
        cote = int(max(motif.size) * (1 + 2 * MARGE))
        carre = Image.new("RGBA", (cote, cote), (0, 0, 0, 0))
        y = cote - motif.height - 1 if a.pied else (cote - motif.height) // 2
        carre.paste(motif, ((cote - motif.width) // 2, y))
        carre = carre.resize((a.taille, a.taille), Image.LANCZOS)
        chemin = os.path.join(a.dossier, nom + ".png")
        carre.save(chemin)
        faites.append(carre)
        print(f"{nom} : {chemin} (motif {motif.width}x{motif.height})")

    if a.apercu and faites:
        fond = (24, 30, 33, 255)
        apercu = Image.new("RGBA", (len(faites) * 56 + 8, 100), fond)
        for i, icone in enumerate(faites):
            for taille, y in ((32, 8), (48, 46)):
                petit = icone.resize((taille, taille), Image.LANCZOS)
                apercu.alpha_composite(petit, (8 + i * 56 + (48 - taille) // 2, y))
        apercu.save(a.apercu)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
