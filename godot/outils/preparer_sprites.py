"""Prépare les sprites de la gravure pour le jeu (nuit 2, phase N3).

Pour chacune des 22 images de `assets_ia/proposes/` (1024 × 1024) :
- le bâtiment (la partie visible) est mis à l'échelle pour que sa LARGEUR vaille 65 % de
  l'image, comme le suppose `Affichage.LARGEUR_BATIMENT_DANS_L_IMAGE` : tous les
  bâtiments occupent 1 case (règle V1), donc la même largeur. Une tour très haute est
  limitée par sa hauteur (95 % de l'image au plus). C'est une simple mise à l'échelle,
  jamais une retouche de pixels ;
- il est centré en largeur, et son pied (le bas de la partie visible) touche le bas de
  l'image : le jeu pose alors le bas de l'image sur la pointe du bas du losange de la
  case (`Affichage.rect_debout`) ;
- l'image est réduite à 256 × 256 (LANCZOS, en alpha prémultiplié pour ne pas créer de
  liseré sombre autour du dessin) et écrite dans `godot/assets/sprites/<identifiant>.png`,
  sous le même nom que l'ancien sprite.

Utilisation (depuis la racine du dépôt) :
    python godot/outils/preparer_sprites.py
Python + Pillow, outil de développement seulement. Il n'écrit que les 22 fichiers
des bâtiments : le sol, les chemins et les terrains nus sont dessinés par le code.
"""
import os
import sys

from PIL import Image

RACINE = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
SOURCE = os.path.join(RACINE, "assets_ia", "proposes")
SORTIE = os.path.join(RACINE, "godot", "assets", "sprites")
COTE_FINAL = 256
# Un pixel compte comme « visible » à partir de cette opacité (comme traiter_sprites.py).
SEUIL_ALPHA = 128
# Doivent rester égales à Affichage.LARGEUR_BATIMENT_DANS_L_IMAGE (un test le vérifie).
LARGEUR_VISEE = 0.65
HAUTEUR_MAXI = 0.95
# Marge gardée autour de la partie visible (liseré presque transparent), en pixels de 1024.
MARGE = 6

# Les variantes des habitations et des services les plus répétés (autre dessin, même rôle) : `<id>_2`, `<id>_3`.
# Doit rester égal à Affichage.VARIANTES (un test le vérifie).
VARIANTES = {"tente": 2, "maison": 2, "villa": 3, "domus": 2, "palais": 2, "puits": 3, "marche": 2, "ferme": 2, "grenier": 2, "vigiles": 3, "fontaine": 2, "bassin": 3, "petitAutel": 3, "temple": 2, "thermes": 2, "ecole": 2, "theatre": 2, "odeon": 2}

IDENTIFIANTS = [
    "tente", "maison", "villa", "domus", "palais", "ferme", "grenier", "marche", "puits",
    "fontaine", "bassin", "thermes", "bains", "petitAutel", "temple", "grandTemple",
    "ecole", "forum", "theatre", "odeon", "arene", "vigiles",
]


def preparer(identifiant: str) -> str:
    chemin = os.path.join(SOURCE, identifiant + ".png")
    image = Image.open(chemin).convert("RGBA")
    visible = image.getchannel("A").point(lambda v: 255 if v >= SEUIL_ALPHA else 0)
    boite = visible.getbbox()
    if boite is None:
        sys.exit(f"{identifiant} : image vide")
    gauche, haut, droite, bas = boite
    largeur, hauteur = droite - gauche, bas - haut

    # Facteur total (1024 -> 256 compris) : largeur visée, sans dépasser la hauteur permise.
    k = min(LARGEUR_VISEE * COTE_FINAL / largeur, HAUTEUR_MAXI * COTE_FINAL / hauteur)

    # On ne garde que le bâtiment et sa marge, on le met à l'échelle, puis on le pose.
    recadre = image.crop((max(0, gauche - MARGE), max(0, haut - MARGE),
                          min(image.width, droite + MARGE), min(image.height, bas + MARGE)))
    taille = (max(1, round(recadre.width * k)), max(1, round(recadre.height * k)))
    petit = recadre.convert("RGBa").resize(taille, Image.LANCZOS).convert("RGBA")

    # Centré en largeur ; le bas de la partie visible sur la dernière ligne.
    x = round(COTE_FINAL / 2 - ((gauche + droite) / 2 - max(0, gauche - MARGE)) * k)
    y = round(COTE_FINAL - (bas - max(0, haut - MARGE)) * k)
    toile = Image.new("RGBA", (COTE_FINAL, COTE_FINAL), (0, 0, 0, 0))
    toile.paste(petit, (x, y))
    # L'arrondi peut laisser le pied une ligne trop haut : on le recale sur la dernière ligne.
    ecart = COTE_FINAL - toile.getchannel("A").point(lambda v: 255 if v >= SEUIL_ALPHA else 0).getbbox()[3]
    if ecart > 0:
        toile = Image.new("RGBA", (COTE_FINAL, COTE_FINAL), (0, 0, 0, 0))
        toile.paste(petit, (x, y + ecart))

    os.makedirs(SORTIE, exist_ok=True)
    cible = os.path.join(SORTIE, identifiant + ".png")
    toile.save(cible, optimize=True)
    vu = toile.getchannel("A").point(lambda v: 255 if v >= SEUIL_ALPHA else 0).getbbox()
    return (f"{identifiant:12s} x{k * 4:4.2f}  largeur {100 * (vu[2] - vu[0]) / COTE_FINAL:3.0f} %  "
            f"hauteur {100 * (vu[3] - vu[1]) / COTE_FINAL:3.0f} %  pied à la ligne {vu[3]}")


if __name__ == "__main__":
    for nom in IDENTIFIANTS:
        print(preparer(nom))
        for numero in range(2, VARIANTES.get(nom, 1) + 1):
            print(preparer(f"{nom}_{numero}"))
