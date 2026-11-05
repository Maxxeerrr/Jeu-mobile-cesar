"""Contrôle des images générées par IA (banc d'essai P4, voir BRIEF_SCENARIO.md).

Pour chaque image d'un dossier, l'outil vérifie :
- qu'elle a un canal de transparence (RGBA) et une vraie transparence autour ;
- la place qu'elle prend dans son cadre (largeur et hauteur en %) ;
- que le bâtiment est dans la cible de largeur (55 à 75 % du cadre) ;
- que son pied est centré (milieu du bas décalé de moins de 5 % du cadre).

Il fabrique ensuite deux planches côte à côte sur fond d'herbe (une grande, une
à la taille du jeu, 130 pixels par image) et écrit un tableau en Markdown.

Il ne retouche jamais une image : il mesure et il montre.
Les cases de sol (herbe, route…) sont mesurées mais pas jugées sur la largeur.

Utilisation (depuis la racine du dépôt) :
    python godot/outils/traiter_sprites.py assets_ia/tour2
Résultats : assets_ia/tour2/planches/ (deux planches et tableau.md).
Python + Pillow, outil de développement seulement.
"""
import glob
import os
import sys
import unicodedata

from PIL import Image, ImageDraw, ImageFont

# La cible d'emprise d'un bâtiment dans son cadre (BRIEF_SCENARIO.md, étape 2).
LARGEUR_MINI = 55.0
LARGEUR_MAXI = 75.0
DECALAGE_MAXI_DU_PIED = 5.0
# Seuil d'opacité à partir duquel un pixel compte comme « dessiné ».
OPACITE_VISIBLE = 10
# Les images qui sont du sol, pas des bâtiments.
SOLS = {"herbe", "route", "eau", "rocher"}

TAILLE_GRANDE = 256
TAILLE_JEU = 130
MARGE = 14
HAUTEUR_LEGENDE = 34
COULEUR_HERBE = (96, 138, 78)
COULEUR_TEXTE = (245, 240, 225)
EXTENSIONS = ("*.png", "*.webp")


def mesurer(chemin):
    """Les mesures d'une image, dans un dictionnaire."""
    nom = os.path.splitext(os.path.basename(chemin))[0]
    image = Image.open(chemin)
    largeur, hauteur = image.size
    mesure = {"nom": nom, "chemin": chemin, "taille": image.size, "mode": image.mode,
              "transparente": False, "largeur": 0.0, "hauteur": 0.0, "pied": 0.0,
              "sol": nom in SOLS, "remarques": []}

    if image.mode != "RGBA":
        mesure["remarques"].append("pas de canal de transparence")
        return mesure

    alpha = image.getchannel("A")
    visible = alpha.point(lambda v: 255 if v > OPACITE_VISIBLE else 0)
    boite = visible.getbbox()
    if boite is None:
        mesure["remarques"].append("image vide")
        return mesure

    # Vraie transparence : les quatre coins sont transparents.
    coins = [alpha.getpixel(p) for p in [(0, 0), (largeur - 1, 0), (0, hauteur - 1), (largeur - 1, hauteur - 1)]]
    mesure["transparente"] = max(coins) <= OPACITE_VISIBLE
    if not mesure["transparente"]:
        mesure["remarques"].append("fond non transparent")

    gauche, haut, droite, bas = boite
    mesure["largeur"] = 100.0 * (droite - gauche) / largeur
    mesure["hauteur"] = 100.0 * (bas - haut) / hauteur

    # Le pied : le milieu des pixels dessinés sur les dernières lignes du bas.
    epaisseur = max(1, (bas - haut) // 30)
    xs = []
    for y in range(bas - epaisseur, bas):
        for x in range(gauche, droite):
            if visible.getpixel((x, y)):
                xs.append(x)
    milieu_du_pied = (min(xs) + max(xs)) / 2.0 if xs else largeur / 2.0
    mesure["pied"] = 100.0 * (milieu_du_pied - largeur / 2.0) / largeur

    if not mesure["sol"]:
        if mesure["largeur"] < LARGEUR_MINI:
            mesure["remarques"].append("trop petit (< %d %%)" % LARGEUR_MINI)
        elif mesure["largeur"] > LARGEUR_MAXI:
            mesure["remarques"].append("trop large (> %d %%)" % LARGEUR_MAXI)
        if abs(mesure["pied"]) > DECALAGE_MAXI_DU_PIED:
            mesure["remarques"].append("pied décalé")
    return mesure


def police(taille):
    try:
        return ImageFont.load_default(size=taille)
    except TypeError:
        return ImageFont.load_default()


def planche(mesures, taille, chemin):
    """Toutes les images côte à côte sur fond d'herbe, avec leur nom et leur largeur."""
    colonnes = min(4, len(mesures))
    rangees = (len(mesures) + colonnes - 1) // colonnes
    case_l = taille + MARGE
    case_h = taille + MARGE + HAUTEUR_LEGENDE
    feuille = Image.new("RGB", (colonnes * case_l + MARGE, rangees * case_h + MARGE), COULEUR_HERBE)
    dessin = ImageDraw.Draw(feuille)
    ecriture = police(14 if taille >= 200 else 11)

    for i, m in enumerate(mesures):
        x = MARGE + (i % colonnes) * case_l
        y = MARGE + (i // colonnes) * case_h
        image = Image.open(m["chemin"]).convert("RGBA").resize((taille, taille), Image.LANCZOS)
        feuille.paste(image, (x, y), image)
        verdict = ", ".join(m["remarques"]) or ("sol" if m["sol"] else "ok")
        # La police de secours de Pillow n'a pas les accents : on les retire.
        verdict = unicodedata.normalize("NFKD", verdict).encode("ascii", "ignore").decode()
        dessin.text((x, y + taille + 2), "%s  %.0f %%" % (m["nom"], m["largeur"]), fill=COULEUR_TEXTE, font=ecriture)
        dessin.text((x, y + taille + 17), verdict, fill=COULEUR_TEXTE, font=ecriture)

    feuille.save(chemin)
    return chemin


def tableau(mesures):
    lignes = ["| Image | Taille | Transparente | Largeur | Hauteur | Pied (décalage) | Verdict |",
              "|---|---|---|---|---|---|---|"]
    for m in mesures:
        verdict = "sol (largeur non jugée)" if m["sol"] and not m["remarques"] else (", ".join(m["remarques"]) or "ok")
        lignes.append("| %s | %d×%d | %s | %.0f %% | %.0f %% | %+.1f %% | %s |" % (
            m["nom"], m["taille"][0], m["taille"][1], "oui" if m["transparente"] else "NON",
            m["largeur"], m["hauteur"], m["pied"], verdict))
    return "\n".join(lignes)


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    dossier = sys.argv[1]
    chemins = sorted(c for motif in EXTENSIONS for c in glob.glob(os.path.join(dossier, motif)))
    if not chemins:
        print("Aucune image dans", dossier)
        sys.exit(1)

    # Les bâtiments d'abord, le sol ensuite.
    mesures = sorted((mesurer(c) for c in chemins), key=lambda m: (m["sol"], m["nom"]))
    sortie = os.path.join(dossier, "planches")
    os.makedirs(sortie, exist_ok=True)
    print(planche(mesures, TAILLE_GRANDE, os.path.join(sortie, "planche_grande.png")))
    print(planche(mesures, TAILLE_JEU, os.path.join(sortie, "planche_taille_jeu.png")))
    texte = tableau(mesures)
    with open(os.path.join(sortie, "tableau.md"), "w", encoding="utf-8") as fichier:
        fichier.write(texte + "\n")
    sys.stdout.reconfigure(encoding="utf-8")
    print()
    print(texte)


if __name__ == "__main__":
    main()
