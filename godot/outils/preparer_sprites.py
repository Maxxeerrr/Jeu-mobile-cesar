"""Prépare les sprites de la gravure pour le jeu (nuit 2, phase N3).

Pour chacune des 22 images de `assets_ia/proposes/` (1024 × 1024) :
- le bâtiment est décalé vers le bas, SANS retouche de pixels, pour que son pied
  (le bas de la partie visible) touche le bas de l'image : le jeu pose alors le bas
  de l'image sur la pointe du bas du losange de la case (`Affichage.rect_debout`) ;
- l'image est réduite à 256 × 256 (LANCZOS, en alpha prémultiplié pour ne pas
  créer de liseré sombre autour du dessin) ;
- le résultat est écrit dans `godot/assets/sprites/<identifiant>.png`, sous le
  même nom que l'ancien sprite.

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
    _, _, _, bas = boite
    decalage = image.height - bas
    decale = Image.new("RGBA", image.size, (0, 0, 0, 0))
    decale.paste(image, (0, decalage))
    petit = decale.convert("RGBa").resize((COTE_FINAL, COTE_FINAL), Image.LANCZOS).convert("RGBA")
    os.makedirs(SORTIE, exist_ok=True)
    cible = os.path.join(SORTIE, identifiant + ".png")
    petit.save(cible, optimize=True)
    return f"{identifiant:12s} décalé de {decalage:3d} px vers le bas -> {os.path.getsize(cible) // 1024} Ko"


if __name__ == "__main__":
    for nom in IDENTIFIANTS:
        print(preparer(nom))
