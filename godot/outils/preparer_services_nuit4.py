"""Prépare les 12 services refaits la nuit 4 (16-17/11/2026, 39 crédits Scenario) au gabarit de l'étape 5.

Source : experimentation_visuelle/scenario/mission_nuit4/brut/<nom>.png (1024 × 1024, non versionnées).
Sortie : godot/assets/sprites/<nom>_n4.png (traitement de preparer_sprites.py). Les anciens dessins restent dans le
dossier ; `Affichage.DESSIN_UNIQUE` montre le nouveau. Les quatre grands services (grand sanctuaire, fosse, grands
bains, tribunal) prennent 80 % de la largeur au lieu de 65 % : ils couvrent leur case, sans monter plus haut.

Utilisation (depuis la racine du dépôt) :  python godot/outils/preparer_services_nuit4.py
"""
import os, shutil, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import preparer_sprites as p

BRUT = os.path.join(p.RACINE, "experimentation_visuelle", "scenario", "mission_nuit4", "brut")
PETITS = ["ferme", "grenier", "marche", "fontaine", "thermes", "temple", "ecole", "theatre"]
GRANDS = ["grandTemple", "arene", "bains", "forum"]
SOURCE_DU_GRAND = {"forum": "forum_a"}
LARGEUR_D_UN_GRAND = 0.80
ALTERNES = ["temple", "ecole", "thermes", "fontaine", "theatre", "marche", "ferme", "grenier",
            "puits", "bassin", "petitAutel", "odeon", "vigiles"]

if __name__ == "__main__":
    dossier = tempfile.mkdtemp()
    for nom in PETITS + GRANDS:
        shutil.copy(os.path.join(BRUT, SOURCE_DU_GRAND.get(nom, nom) + ".png"), os.path.join(dossier, nom + "_n4.png"))
    p.SOURCE = dossier
    # Seconde version des six services les plus posés (même nuit, 18 crédits) : <nom>_n4b.
    for nom in ALTERNES:
        shutil.copy(os.path.join(BRUT, nom + "_b.png"), os.path.join(dossier, nom + "_n4b.png"))
    for nom in PETITS:
        print(p.preparer(nom + "_n4"))
    for nom in ALTERNES:
        print(p.preparer(nom + "_n4b"))
    p.LARGEUR_VISEE = LARGEUR_D_UN_GRAND
    for nom in GRANDS:
        print(p.preparer(nom + "_n4"))
