"""Prépare les habitations des trois familles de quartier (étape 3 de la refonte, mission de nuit du 2026-11-14).

Source : experimentation_visuelle/scenario/mission_nuit/brut/<famille>_<rang>_<n>.png (1024 × 1024, Scenario Flare).
Sortie : godot/assets/sprites/familles/<famille>_<rang>_<n>.png (256 × 256), avec exactement le même traitement
que preparer_sprites.py (largeur 65 %, hauteur 95 % au plus, pied sur la dernière ligne, alpha prémultiplié).
Familles : os (ossuaire), ardoise (ardoise et fer), cuivre (vert-de-gris). Rangs : abri, tombe, caveau, mausolee, palais.

Utilisation (depuis la racine du dépôt) :
    python godot/outils/preparer_familles.py
    python godot/outils/preparer_familles.py --fin-etape-3   (seulement les palais signatures et les ruines du roc)
"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import preparer_sprites as p

p.SOURCE = os.path.join(p.RACINE, "experimentation_visuelle", "scenario", "mission_nuit", "brut")
p.SORTIE = os.path.join(p.RACINE, "godot", "assets", "sprites", "familles")
MOTIF = re.compile(r"^(os|ardoise|cuivre|roc)_(abri|tombe|caveau|mausolee|palais)_(\d)\.png$")

# La famille « ardoise » est peinte en ardoise sombre : mesuré, sa clarté moyenne est 54 (os 99, cuivre 81). Dans un
# quartier froid (teinte bleu-gris du jeu), elle devenait presque noire. On relève ses tons moyens (courbe gamma,
# les noirs du trait restent noirs) : elle reste la plus sombre des trois, mais lisible.
GAMMA_DE_LA_FAMILLE = {"ardoise": 0.8, "roc": 0.9}

# Retour du test v5 (15/11) : ardoise et roc avaient presque la même couleur moyenne (clarté 0,276 / 0,293, aucune teinte
# franche) et se confondaient, surtout froids. On les écarte par la teinte, sans sortir de la pierre froide de la charte :
# l'ardoise vire au bleu-gris d'une vraie ardoise, le roc à l'olive (et un peu plus clair, gamma 0,9). Multiplicateurs
# (R, G, B) appliqués avant la courbe de clarté ; les fenêtres ambre restent ambre. Avant : sans cette ligne (voir git).
TEINTE_DE_LA_FAMILLE = {"ardoise": (0.92, 0.99, 1.14), "roc": (1.08, 1.03, 0.88)}

def relever(chemin: str, gamma: float, teinte=(1.0, 1.0, 1.0)) -> None:
    from PIL import Image
    image = Image.open(chemin).convert("RGBA")
    r, g, b, a = image.split()
    tables = [[round(255 * (min(1.0, (v / 255) * k)) ** gamma) for v in range(256)] for k in teinte]
    Image.merge("RGBA", (r.point(tables[0]), g.point(tables[1]), b.point(tables[2]), a)).save(chemin, optimize=True)

if __name__ == "__main__" and "--fin-etape-3" not in sys.argv:
    for nom in sorted(os.listdir(p.SOURCE)):
        if MOTIF.match(nom):
            print(p.preparer(nom[:-4]))
            famille = nom.split("_")[0]
            if famille in GAMMA_DE_LA_FAMILLE:
                relever(os.path.join(p.SORTIE, nom), GAMMA_DE_LA_FAMILLE[famille], TEINTE_DE_LA_FAMILLE.get(famille, (1.0, 1.0, 1.0)))


# Les ruines des trois familles : un élément du décor de la lande (godot/assets/decor/, 160 × 160, comme le
# reste du décor) ; pied sur la dernière ligne, largeur 92 % de l'image (la ruine couvre presque sa case).
from PIL import Image

def preparer_ruine(nom: str) -> str:
    image = Image.open(os.path.join(p.SOURCE, nom + ".png")).convert("RGBA")
    boite = image.getchannel("A").point(lambda v: 255 if v >= p.SEUIL_ALPHA else 0).getbbox()
    recadre = image.crop(boite)
    k = min(0.92 * 160 / recadre.width, 0.92 * 160 / recadre.height)
    petit = recadre.convert("RGBa").resize((max(1, round(recadre.width * k)), max(1, round(recadre.height * k))), Image.LANCZOS).convert("RGBA")
    toile = Image.new("RGBA", (160, 160), (0, 0, 0, 0))
    toile.paste(petit, ((160 - petit.width) // 2, 160 - petit.height))
    cible = os.path.join(p.RACINE, "godot", "assets", "decor", nom + ".png")
    toile.save(cible, optimize=True)
    return "%s %dx%d" % (nom, petit.width, petit.height)

if __name__ == "__main__" and "--fin-etape-3" not in sys.argv:
    for nom in sorted(os.listdir(p.SOURCE)):
        if nom.startswith("ruine_") and nom.endswith(".png"):
            print(preparer_ruine(nom[:-4]))


# Fin de l'étape 3 (15 novembre 2026) : les quatre palais signatures et les deux ruines du roc.
# Source : experimentation_visuelle/scenario/mission_palais/brut/ (images retenues, renommées).
# Un palais signature est plus large que les autres habitations : 80 % de la largeur de l'image (au lieu de 65 %),
# soit à l'écran la largeur entière de sa case : le monument remplit son îlot.
LARGEUR_D_UN_PALAIS_SIGNATURE = 0.80

if __name__ == "__main__" and "--fin-etape-3" in sys.argv:
    p.SOURCE = os.path.join(p.RACINE, "experimentation_visuelle", "scenario", "mission_palais", "brut")
    largeur_normale = p.LARGEUR_VISEE
    p.LARGEUR_VISEE = LARGEUR_D_UN_PALAIS_SIGNATURE
    for famille in ("os", "ardoise", "cuivre", "roc"):
        nom = famille + "_palais_signature"
        print(p.preparer(nom))
        if famille in GAMMA_DE_LA_FAMILLE:
            relever(os.path.join(p.SORTIE, nom + ".png"), GAMMA_DE_LA_FAMILLE[famille], TEINTE_DE_LA_FAMILLE.get(famille, (1.0, 1.0, 1.0)))
    p.LARGEUR_VISEE = largeur_normale
    for nom in ("ruine_roc_1", "ruine_roc_2"):
        print(preparer_ruine(nom))
