"""Prépare les 5 petits services de l'étape 5 (essai du 15 novembre 2026, 15 crédits Scenario).

Source : experimentation_visuelle/scenario/mission_services/brut/<nom>.png (1024 × 1024).
Sortie : godot/assets/sprites/<nom>.png, avec le traitement de preparer_sprites.py. Ce sont de NOUVELLES variantes
(puits_3, bassin_3, petitAutel_3, vigiles_3, odeon_2) : les anciens dessins sont conservés.

Utilisation (depuis la racine du dépôt) :  python godot/outils/preparer_services.py
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import preparer_sprites as p

p.SOURCE = os.path.join(p.RACINE, "experimentation_visuelle", "scenario", "mission_services", "brut")
NOUVELLES = ["puits_3", "bassin_3", "petitAutel_3", "odeon_2", "vigiles_3"]

if __name__ == "__main__":
    for nom in NOUVELLES:
        print(p.preparer(nom))
