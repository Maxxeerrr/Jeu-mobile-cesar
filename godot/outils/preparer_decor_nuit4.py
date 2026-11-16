"""Prépare le décor de la nuit 4 (16-17/11/2026, images Scenario de mission_nuit4/brut, non versionnées).

- Rochers (rocher_1 à 3) : godot/assets/decor/, 256 × 256, pied sur la dernière ligne, 92 % de la largeur ;
  assombris et refroidis pour tenir dans la lande (la pierre brute sortait plus claire que les maisons).
- Stèle, stèles penchées, cercle de pierres, souche : mêmes réglages que les rochers.
- Îlot flottant (ilot_1) : godot/assets/monde/ilot_1.png, 512 px de large, recadré au plus juste ; il porte les
  ruines du fond et le Colosse (rochers_flottants.gd, colosse_sur_la_carte.gd).

Utilisation (depuis la racine du dépôt) :  python godot/outils/preparer_decor_nuit4.py
"""
import os
from PIL import Image, ImageEnhance

RACINE = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
BRUT = os.path.join(RACINE, "experimentation_visuelle", "scenario", "mission_nuit4", "brut")
DECOR = os.path.join(RACINE, "godot", "assets", "decor")
MONDE = os.path.join(RACINE, "godot", "assets", "monde")
COTE = 256
LUMINOSITE = 0.78
SATURATION = 0.85


def _teinter(image: Image.Image) -> Image.Image:
    alpha = image.getchannel("A")
    rgb = ImageEnhance.Color(ImageEnhance.Brightness(image.convert("RGB")).enhance(LUMINOSITE)).enhance(SATURATION)
    rgb.putalpha(alpha)
    return rgb


def _recadrer(image: Image.Image) -> Image.Image:
    boite = image.getchannel("A").point(lambda v: 255 if v >= 128 else 0).getbbox()
    return image.crop(boite)


def rocher(nom: str, sortie: str = "") -> str:
    image = _teinter(_recadrer(Image.open(os.path.join(BRUT, nom + ".png")).convert("RGBA")))
    k = min(0.92 * COTE / image.width, 0.98 * COTE / image.height)
    petit = image.resize((round(image.width * k), round(image.height * k)), Image.LANCZOS)
    toile = Image.new("RGBA", (COTE, COTE), (0, 0, 0, 0))
    toile.paste(petit, ((COTE - petit.width) // 2, COTE - petit.height), petit)
    toile.save(os.path.join(DECOR, (sortie or nom) + ".png"), optimize=True)
    return f"{nom} {petit.size}"


def ilot(nom: str) -> str:
    image = _teinter(_recadrer(Image.open(os.path.join(BRUT, nom + ".png")).convert("RGBA")))
    k = 512 / image.width
    petit = image.resize((512, round(image.height * k)), Image.LANCZOS)
    petit.save(os.path.join(MONDE, nom + ".png"), optimize=True)
    return f"{nom} {petit.size}"


if __name__ == "__main__":
    for n in ["rocher_1", "rocher_2", "rocher_3"]:
        print(rocher(n))
    print(ilot("ilot_1"))
    # Décors de la lande (2e lot) ; la nouvelle stèle remplace l'ancienne (galet clair, dans l'historique git).
    print(rocher("stele_n4", "stele"))
    for n in ["steles_penchees", "cercle_de_pierres", "souche"]:
        print(rocher(n))
    # Les bougies : flamme blanc glacé au lieu de violette (le violet est la malédiction, D5).
    print(rocher("bougies_n4", "bougies"))
