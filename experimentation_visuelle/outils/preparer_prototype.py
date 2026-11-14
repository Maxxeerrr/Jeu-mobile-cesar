"""Prépare les images du prototype (mission nocturne du 12 novembre 2026, hors du jeu).

- Bâtiments : même règle que le jeu (STYLE.md §5) : le bâtiment est mis à l'échelle pour que sa
  largeur vaille 65 % de l'image (ou 95 % de la hauteur pour les tours), centré, pied en bas.
  Sortie en 512 × 512 (le jeu utilise 256 × 256 ; voir 05_PROTOTYPE_GRAPHIQUE.md).
- Planches (Colosse, décor, ruines) : découpées en objets séparés d'après la transparence.
- Copie de quelques images actuelles du jeu (lecture seule) pour la comparaison avant / après.

Utilisation, depuis la racine du dépôt :
    python experimentation_visuelle/outils/preparer_prototype.py
"""
import os
import shutil
from PIL import Image

ICI = os.path.dirname(os.path.abspath(__file__))
RACINE = os.path.dirname(ICI)
SOURCE = os.path.join(RACINE, "scenario")
SORTIE = os.path.join(RACINE, "prototype", "images")
JEU = os.path.join(os.path.dirname(RACINE), "godot", "assets", "sprites")
COTE = 512
LARGEUR_VISEE = 0.65
HAUTEUR_MAXI = 0.95
SEUIL = 24

BATIMENTS = ["bat_tombe_maison", "bat_caveau", "bat_mausolee", "bat_palais_fleches", "bat_palais_columbarium",
    "bat_palais_reliquaire", "bat_palais_degres", "bat_bains", "bat_jardin"]
DU_JEU = ["tente", "maison", "villa", "domus", "palais", "marche", "temple", "vigiles", "theatre", "puits",
    "ecole", "grenier", "ferme", "fontaine", "forum"]


def boite(image):
    return image.split()[3].point(lambda v: 255 if v > SEUIL else 0).getbbox()


def cadrer(image, cote=COTE):
    """Recadre comme le jeu : largeur à 65 % (hauteur limitée à 95 %), centré, pied en bas."""
    b = boite(image)
    decoupe = image.crop(b)
    echelle = min(cote * LARGEUR_VISEE / decoupe.width, cote * HAUTEUR_MAXI / decoupe.height)
    taille = (max(1, round(decoupe.width * echelle)), max(1, round(decoupe.height * echelle)))
    decoupe = decoupe.resize(taille, Image.LANCZOS)
    sortie = Image.new("RGBA", (cote, cote), (0, 0, 0, 0))
    sortie.paste(decoupe, ((cote - taille[0]) // 2, cote - taille[1]), decoupe)
    return sortie


def objets(image, minimum=1500):
    """Découpe une planche en objets : composantes connexes de la transparence, de haut en bas."""
    alpha = image.split()[3].point(lambda v: 255 if v > SEUIL else 0)
    petit = alpha.resize((image.width // 4, image.height // 4), Image.NEAREST)
    pixels = petit.load()
    vu = set()
    boites = []
    for y in range(petit.height):
        for x in range(petit.width):
            if pixels[x, y] == 0 or (x, y) in vu:
                continue
            pile = [(x, y)]
            vu.add((x, y))
            x0 = x1 = x
            y0 = y1 = y
            compte = 0
            while pile:
                cx, cy = pile.pop()
                compte += 1
                x0, x1, y0, y1 = min(x0, cx), max(x1, cx), min(y0, cy), max(y1, cy)
                for dx in (-2, -1, 0, 1, 2):
                    for dy in (-2, -1, 0, 1, 2):
                        nx, ny = cx + dx, cy + dy
                        if 0 <= nx < petit.width and 0 <= ny < petit.height and pixels[nx, ny] and (nx, ny) not in vu:
                            vu.add((nx, ny))
                            pile.append((nx, ny))
            if compte * 16 >= minimum:
                boites.append((x0 * 4, y0 * 4, (x1 + 1) * 4, (y1 + 1) * 4))
    # Ordre de lecture : par rangée (moitié haute puis basse), puis de gauche à droite.
    boites.sort(key=lambda b: (0 if (b[1] + b[3]) / 2 < image.height / 2 else 1, b[0]))
    return [image.crop(b) for b in boites]


def main():
    os.makedirs(SORTIE, exist_ok=True)
    for nom in BATIMENTS:
        image = Image.open(os.path.join(SOURCE, nom + ".png")).convert("RGBA")
        cadrer(image).save(os.path.join(SORTIE, nom + ".png"))
        cadrer(image, 256).save(os.path.join(SORTIE, nom + "_256.png"))
    print("bâtiments :", len(BATIMENTS))

    # Le Colosse : six cellules de 512 × 512, alignées sur le bas et le milieu du socle.
    planche = Image.open(os.path.join(SOURCE, "colosse_six_etapes.png")).convert("RGBA")
    for i in range(6):
        cellule = planche.crop(((i % 3) * 512, (i // 3) * 512, (i % 3 + 1) * 512, (i // 3 + 1) * 512))
        b = boite(cellule)
        # Milieu du socle : on le mesure sur le bas de l'objet (les 25 % du bas).
        bas = cellule.crop((0, b[3] - (b[3] - b[1]) // 4, 512, b[3]))
        bb = boite(bas)
        milieu = (bb[0] + bb[2]) // 2
        sortie = Image.new("RGBA", (512, 640), (0, 0, 0, 0))
        decoupe = cellule.crop(b)
        sortie.paste(decoupe, (256 - (milieu - b[0]), 640 - decoupe.height), decoupe)
        sortie.save(os.path.join(SORTIE, "colosse_%d.png" % (i + 1)))
        print("colosse %d : socle large de %d px, hauteur %d px" % (i + 1, bb[2] - bb[0], decoupe.height))

    for planche_nom, noms in [("decor_petits_objets", ["lampe", "cypres", "ame_face", "ame_dos", "obelisque", "banc"]),
            ("decor_ruines", ["ruine_main", "ruine_couronne", "ruine_arche", "ruine_escalier"])]:
        morceaux = objets(Image.open(os.path.join(SOURCE, planche_nom + ".png")).convert("RGBA"))
        print(planche_nom, ":", len(morceaux), "objets pour", len(noms), "noms")
        for nom, morceau in zip(noms, morceaux):
            morceau.save(os.path.join(SORTIE, nom + ".png"))

    # Copies des images actuelles du jeu, pour la comparaison (les originaux ne sont pas touchés).
    for nom in DU_JEU:
        shutil.copyfile(os.path.join(JEU, nom + ".png"), os.path.join(SORTIE, "jeu_" + nom + ".png"))
    print("copies du jeu :", len(DU_JEU))


if __name__ == "__main__":
    main()
