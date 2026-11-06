#!/usr/bin/env python3
"""Génère des images avec l'API Scenario (modèle GPT Image 2.5 Flare), avec un plafond.

Outil de développement seulement (pas de dépendance : bibliothèque standard de Python).
Il lit les prompts dans `godot/outils/prompts_gravure.json` (bloc commun + bloc de style
+ ligne de l'objet, voir `PROMPTS_IMAGES.md`) et range les images dans un dossier.

CLÉS : variables d'environnement SCENARIO_API_KEY et SCENARIO_API_SECRET.
Elles ne sont jamais écrites dans un fichier, ni affichées.

Utilisation (depuis la racine du dépôt) :
    python godot/outils/scenario_generer.py --liste
    python godot/outils/scenario_generer.py --objet maison --dossier assets_ia/tour4 --essais 1
    python godot/outils/scenario_generer.py --objet maison --dry-run

PLAFONDS (obligatoires, pour ne pas vider les crédits) :
- `--plafond-images N` (ou SCENARIO_PLAFOND_IMAGES) : nombre maximum d'images pour
  TOUTES les exécutions réunies (compté dans `assets_ia/registre_scenario.json`).
- `--plafond-cu X` (ou SCENARIO_PLAFOND_CU) : crédits maximum, si Scenario renvoie le coût
  d'une image (le script cherche un champ « credit » dans la réponse). Sinon, seul le
  plafond en images s'applique.
Une image est comptée AVANT l'appel : en cas de doute, le script s'arrête.

Codes de sortie : 0 = ok ; 2 = plafond atteint ; 3 = erreur de l'API ; 4 = mauvais usage.
"""
import argparse
import base64
import json
import os
import sys
import time
import urllib.error
import urllib.request

RACINE = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
FICHIER_PROMPTS = os.path.join(os.path.dirname(__file__), "prompts_gravure.json")
REGISTRE = os.path.join(RACINE, "assets_ia", "registre_scenario.json")
BASE = os.environ.get("SCENARIO_API_BASE", "https://api.cloud.scenario.com/v1").rstrip("/")
DELAI_MAX_S = 300
PAUSE_S = 3


def sortir(code: int, message: str) -> None:
    print(message, file=sys.stderr)
    sys.exit(code)


def charger_prompts() -> dict:
    with open(FICHIER_PROMPTS, encoding="utf-8") as f:
        return json.load(f)


def construire_prompt(donnees: dict, objet: str) -> str:
    if objet not in donnees["objets"]:
        sortir(4, f"Objet inconnu : {objet}. Voir --liste.")
    return " ".join([donnees["commun"], donnees["style"], donnees["objets"][objet]])


def en_tete() -> dict:
    cle = os.environ.get("SCENARIO_API_KEY", "")
    secret = os.environ.get("SCENARIO_API_SECRET", "")
    if not cle or not secret:
        sortir(4, "SCENARIO_API_KEY et SCENARIO_API_SECRET doivent être définies (variables d'environnement).")
    jeton = base64.b64encode(f"{cle}:{secret}".encode()).decode()
    return {"Authorization": f"Basic {jeton}", "Content-Type": "application/json"}


def appel(methode: str, chemin: str, corps: dict | None = None) -> dict:
    """Appel JSON avec 3 essais sur les erreurs temporaires (429, 5xx, réseau)."""
    url = f"{BASE}{chemin}"
    donnees = json.dumps(corps).encode() if corps is not None else None
    derniere = ""
    for essai in range(3):
        requete = urllib.request.Request(url, data=donnees, method=methode, headers=en_tete())
        try:
            with urllib.request.urlopen(requete, timeout=60) as reponse:
                return json.loads(reponse.read().decode() or "{}")
        except urllib.error.HTTPError as erreur:
            texte = erreur.read().decode(errors="replace")[:300]
            derniere = f"HTTP {erreur.code} : {texte}"
            if erreur.code not in (429, 500, 502, 503, 504):
                break
        except (urllib.error.URLError, TimeoutError) as erreur:
            derniere = f"réseau : {erreur}"
        time.sleep(5 * (essai + 1))
    sortir(3, f"Erreur de l'API sur {methode} {chemin} — {derniere}")
    return {}


def trouver(obj, noms: tuple[str, ...]):
    """Première valeur trouvée dans l'objet imbriqué pour l'un des noms de champs."""
    if isinstance(obj, dict):
        for nom in noms:
            if nom in obj and obj[nom] not in (None, ""):
                return obj[nom]
        for valeur in obj.values():
            trouve = trouver(valeur, noms)
            if trouve is not None:
                return trouve
    elif isinstance(obj, list):
        for valeur in obj:
            trouve = trouver(valeur, noms)
            if trouve is not None:
                return trouve
    return None


def cout_en_credits(obj) -> float | None:
    """Cherche un nombre dans un champ dont le nom contient « credit »."""
    if isinstance(obj, dict):
        for nom, valeur in obj.items():
            if "credit" in nom.lower() and isinstance(valeur, (int, float)) and not isinstance(valeur, bool):
                return float(valeur)
            trouve = cout_en_credits(valeur)
            if trouve is not None:
                return trouve
    elif isinstance(obj, list):
        for valeur in obj:
            trouve = cout_en_credits(valeur)
            if trouve is not None:
                return trouve
    return None


def adresses_images(job: dict) -> list[str]:
    """Adresses des images d'un job terminé (plusieurs formes de réponse possibles)."""
    adresses: list[str] = []
    images = trouver(job, ("images",))
    if isinstance(images, list):
        for image in images:
            if isinstance(image, dict) and image.get("url"):
                adresses.append(image["url"])
    if adresses:
        return adresses
    identifiants = trouver(job, ("assetIds",))
    if isinstance(identifiants, list):
        for identifiant in identifiants:
            actif = appel("GET", f"/assets/{identifiant}")
            adresse = trouver(actif, ("url",))
            if adresse:
                adresses.append(adresse)
    return adresses


def lire_registre() -> dict:
    if os.path.exists(REGISTRE):
        with open(REGISTRE, encoding="utf-8") as f:
            return json.load(f)
    return {"images": 0, "credits": 0.0, "journal": []}


def ecrire_registre(registre: dict) -> None:
    os.makedirs(os.path.dirname(REGISTRE), exist_ok=True)
    with open(REGISTRE, "w", encoding="utf-8") as f:
        json.dump(registre, f, ensure_ascii=False, indent=2)


def prochain_numero(dossier: str, objet: str) -> int:
    numero = 1
    while os.path.exists(os.path.join(dossier, f"{objet}_{numero}.png")):
        numero += 1
    return numero


def telecharger(adresse: str, chemin: str) -> None:
    requete = urllib.request.Request(adresse, headers={"User-Agent": "jeu-outils/1.0"})
    with urllib.request.urlopen(requete, timeout=120) as reponse, open(chemin, "wb") as f:
        f.write(reponse.read())


def generer_une_image(prompt: str, taille: int, qualite: str) -> tuple[dict, str]:
    corps = {
        "prompt": prompt,
        "numOutputs": 1,
        "width": taille,
        "height": taille,
        "quality": qualite,
        "background": "transparent",
    }
    modele = charger_prompts()["modele"]
    reponse = appel("POST", f"/generate/custom/{modele}", corps)
    identifiant = trouver(reponse, ("jobId", "id"))
    if not identifiant:
        sortir(3, "Réponse de l'API sans identifiant de job : " + json.dumps(reponse)[:300])
    debut = time.time()
    while time.time() - debut < DELAI_MAX_S:
        time.sleep(PAUSE_S)
        job = appel("GET", f"/jobs/{identifiant}")
        etat = str(trouver(job, ("status",)) or "").lower()
        if etat in ("success", "succeeded", "completed", "complete"):
            return job, str(identifiant)
        if etat in ("failure", "failed", "canceled", "cancelled", "error"):
            sortir(3, f"Le job {identifiant} a échoué : " + json.dumps(job)[:300])
    sortir(3, f"Le job {identifiant} n'est pas fini après {DELAI_MAX_S} s.")
    return {}, ""


def main() -> None:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("--liste", action="store_true", help="liste les objets possibles")
    p.add_argument("--verifier-cles", action="store_true", help="dit si les clés sont définies (sans les afficher)")
    p.add_argument("--objet", help="identifiant (maison, temple…)")
    p.add_argument("--dossier", default="assets_ia/essais", help="dossier de sortie")
    p.add_argument("--essais", type=int, default=1, help="nombre d'images à générer (une par appel)")
    p.add_argument("--taille", type=int, default=1024, help="côté en pixels (multiple de 16)")
    p.add_argument("--qualite", default="low", choices=["low", "medium", "high"], help="qualité (low par défaut)")
    p.add_argument("--plafond-images", type=int, default=int(os.environ.get("SCENARIO_PLAFOND_IMAGES", "0")))
    p.add_argument("--plafond-cu", type=float, default=float(os.environ.get("SCENARIO_PLAFOND_CU", "0")))
    p.add_argument("--dry-run", action="store_true", help="affiche le prompt et la requête, n'appelle rien")
    a = p.parse_args()

    if a.verifier_cles:
        presentes = bool(os.environ.get("SCENARIO_API_KEY")) and bool(os.environ.get("SCENARIO_API_SECRET"))
        print("clés : présentes" if presentes else "clés : MANQUANTES")
        sys.exit(0 if presentes else 4)
    donnees = charger_prompts()
    if a.liste:
        print("\n".join(sorted(donnees["objets"])))
        return
    if not a.objet:
        sortir(4, "Donne un objet avec --objet (ou --liste).")
    if a.taille % 16 != 0 or not 256 <= a.taille <= 2048:
        sortir(4, "--taille doit être un multiple de 16 entre 256 et 2048.")
    if a.essais < 1 or a.essais > 5:
        sortir(4, "--essais doit être entre 1 et 5 par appel du script.")
    prompt = construire_prompt(donnees, a.objet)

    if a.dry_run:
        print("Modèle :", donnees["modele"])
        print("Requête :", json.dumps({"numOutputs": 1, "width": a.taille, "height": a.taille,
                                       "quality": a.qualite, "background": "transparent"}))
        print("Prompt :", prompt)
        return

    if a.plafond_images <= 0:
        sortir(4, "Donne un plafond : --plafond-images N (ou SCENARIO_PLAFOND_IMAGES). Refus de générer sans plafond.")

    dossier = os.path.join(RACINE, a.dossier) if not os.path.isabs(a.dossier) else a.dossier
    os.makedirs(dossier, exist_ok=True)
    registre = lire_registre()

    for _ in range(a.essais):
        if registre["images"] >= a.plafond_images:
            sortir(2, f"Plafond atteint : {registre['images']} images sur {a.plafond_images}. Arrêt.")
        if a.plafond_cu > 0 and registre["credits"] >= a.plafond_cu:
            sortir(2, f"Plafond de crédits atteint : {registre['credits']} sur {a.plafond_cu}. Arrêt.")
        # On compte l'image AVANT l'appel : si le script plante, on n'en dépense pas plus.
        registre["images"] += 1
        ecrire_registre(registre)

        job, identifiant = generer_une_image(prompt, a.taille, a.qualite)
        credits = cout_en_credits(job)
        adresses = adresses_images(job)
        if not adresses:
            sortir(3, f"Job {identifiant} terminé sans image : " + json.dumps(job)[:300])
        numero = prochain_numero(dossier, a.objet)
        chemin = os.path.join(dossier, f"{a.objet}_{numero}.png")
        telecharger(adresses[0], chemin)

        if credits is not None:
            registre["credits"] += credits
        registre["journal"].append({"date": time.strftime("%Y-%m-%d %H:%M:%S"), "objet": a.objet,
                                    "fichier": os.path.relpath(chemin, RACINE), "job": identifiant,
                                    "credits": credits})
        ecrire_registre(registre)
        texte_credits = f"{credits}" if credits is not None else "coût non fourni par l'API"
        print(f"OK {os.path.relpath(chemin, RACINE)} — crédits : {texte_credits} — "
              f"total : {registre['images']} images, {registre['credits']} crédits")


if __name__ == "__main__":
    main()
