"""Télécharge des images générées sur Scenario (outil de développement, pas le jeu).

Lit un fichier de liste : une ligne par image, « nom_du_fichier adresse ». N'accepte que les
adresses du serveur de Scenario (https://cdn.cloud.scenario.com/), et n'écrit que des images
ou des sons (.png, .wav, .mp3, .m4a) dans le dossier de la liste.

Utilisation (depuis la racine du dépôt) :
    python godot/outils/telecharger_scenario.py assets_ia/g3/_adresses.txt
"""
import os
import sys
import urllib.request

PREFIXE_PERMIS = "https://cdn.cloud.scenario.com/"


def main() -> int:
    if len(sys.argv) != 2:
        print(__doc__)
        return 2
    liste = os.path.abspath(sys.argv[1])
    dossier = os.path.dirname(liste)
    erreurs = 0
    with open(liste, encoding="utf-8") as f:
        for ligne in f:
            ligne = ligne.strip()
            if not ligne or ligne.startswith("#"):
                continue
            nom, adresse = ligne.split(maxsplit=1)
            if not adresse.startswith(PREFIXE_PERMIS) or os.path.basename(nom) != nom or not nom.endswith((".png", ".wav", ".mp3", ".m4a")):
                print(f"{nom} : refusé (adresse ou nom non permis)")
                erreurs += 1
                continue
            try:
                with urllib.request.urlopen(adresse, timeout=60) as reponse:
                    donnees = reponse.read()
                with open(os.path.join(dossier, nom), "wb") as sortie:
                    sortie.write(donnees)
                print(f"{nom} : ok ({len(donnees) // 1024} Ko)")
            except Exception as e:  # noqa: BLE001 — on rapporte et on continue
                print(f"{nom} : échec ({e})")
                erreurs += 1
    return 1 if erreurs else 0


if __name__ == "__main__":
    sys.exit(main())
