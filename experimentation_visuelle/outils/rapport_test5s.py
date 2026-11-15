# Rapport visuel du test des 5 secondes : dessine les marques de chaque participant sur l'image, une image par question,
# et écrit un rapport Markdown (scores, marques, réponses libres). À lancer APRÈS les trois passages.
# Usage : python rapport_test5s.py <export.json ou DOSSIER des fichiers resultats_P1.json...> [dossier_de_sortie]
# Le verdict officiel reste celui de depouiller_test5s.py (son texte est recopié dans le rapport).
import json, os, subprocess, sys
from PIL import Image, ImageDraw, ImageFont

ICI = os.path.dirname(os.path.abspath(__file__))
# La clé et l'image dépendent de la version du test (lue dans l'export, voir main) : chargées par charger_la_cle.
RACINE = cle = traitement = ZONE_Q1 = None
W, H = 1920, 1061

def charger_la_cle(protocole):
    global RACINE, cle, traitement, ZONE_Q1, W, H
    from notation_test5s import dossier_du_test
    RACINE = dossier_du_test(protocole)
    cle = json.load(open(os.path.join(RACINE, "cle_de_correction.json"), encoding="utf-8"))
    traitement = cle["traitement"]
    ZONE_Q1 = cle["zones_pixels"]["q1_colosse"]["zone_juste_px"]
    W, H = (cle.get("image", {}).get("taille") or [1920, 1061])
COULEURS = [(255, 90, 90), (90, 170, 255), (110, 230, 120), (255, 210, 70), (220, 120, 255)]
QUESTIONS = [("q1", "Q1 : ce qui a attiré le regard en premier"), ("q2", "Q2 : le plus de vie"), ("q3", "Q3 : le plus délaissé")]

sys.path.insert(0, ICI)
from notation_test5s import verdict_question, nettoyer
from codage_libre_test5s import ligne as codage_ligne, rang_statue

def verdict(q, p):
    v, cl, _ = verdict_question(q, p, traitement, ZONE_Q1)
    return v, cl

def police(taille):
    for nom in ("arial.ttf", "segoeui.ttf", "DejaVuSans.ttf"):
        try: return ImageFont.truetype(nom, taille)
        except OSError: pass
    return ImageFont.load_default()

def fond_avec_cle(q, avec_cle):
    im = Image.open(os.path.join(RACINE, "image_du_test.png")).convert("RGB")
    im = Image.eval(im, lambda v: min(255, int(v * 1.6)))          # éclaircie pour que les marques se lisent
    calque = Image.new("RGBA", im.size, (0, 0, 0, 0)); d = ImageDraw.Draw(calque)
    cw, ch = W / 8, H / 4
    for ligne in range(4):
        for col in range(8):
            nom = "ABCDEFGH"[col] + str(ligne + 1); x0, y0 = col * cw, ligne * ch
            if avec_cle:
                t = traitement[q][nom]
                couleur = {"juste": (60, 220, 90, 70), "defendable": (240, 200, 40, 45), "faux": (0, 0, 0, 0)}[t]
                if t != "faux": d.rectangle([x0, y0, x0 + cw, y0 + ch], fill=couleur)
            d.rectangle([x0, y0, x0 + cw, y0 + ch], outline=(255, 255, 255, 40))
            d.text((x0 + 6, y0 + 4), nom, fill=(255, 255, 255, 110), font=police(18))
    if avec_cle and q == "q1":
        d.rectangle(ZONE_Q1, outline=(60, 220, 90, 255), width=4)
    return Image.alpha_composite(im.convert("RGBA"), calque)

def main():
    entree = sys.argv[1]
    if os.path.isdir(entree):                       # un dossier de fichiers « un participant » : on les regroupe d'abord
        regroupe = os.path.join(entree, "resultats_regroupes.json")
        subprocess.run([sys.executable, "-I", os.path.join(ICI, "regrouper_exports_test5s.py"), entree, regroupe], check=True, capture_output=True)
        dossier_sortie = os.path.join(entree, "rapport_test5s"); entree = regroupe
    else:
        dossier_sortie = os.path.join(os.path.dirname(os.path.abspath(entree)), "rapport_test5s")
    export = json.load(open(entree, encoding="utf-8"))
    charger_la_cle(export.get("protocole"))
    sortie = sys.argv[2] if len(sys.argv) > 2 else dossier_sortie
    os.makedirs(sortie, exist_ok=True)
    brutes = [p for p in export["participants"] if isinstance(p, dict) and p.get("statut", "complet") == "complet" and not str(p.get("participant", "")).upper().startswith("ESSAI")]
    parts, exclus = [], []
    for p in brutes:
        propre, raison = nettoyer(p)
        (parts if propre else exclus).append(propre if propre else "%s : %s" % (p.get("participant", "?"), raison))
    lignes = ["# Rapport du test des 5 secondes", "", "Participants complets : %d (%s)" % (len(parts), ", ".join(p["participant"] for p in parts)), ""]
    if exclus:
        lignes += ["**Enregistrements exclus (illisibles) :** " + " ; ".join(exclus), ""]
    lignes += ["## Verdict officiel (`depouiller_test5s.py`)", "", "```"]
    r = subprocess.run([sys.executable, "-I", os.path.join(ICI, "depouiller_test5s.py"), entree], capture_output=True, text=True, encoding="utf-8", errors="replace")
    lignes += [r.stdout.rstrip(), "```", ""]
    f = police(26)
    for q, titre in QUESTIONS:
        for avec_cle, suffixe in ((False, "brut"), (True, "avec_cle")):
            base = fond_avec_cle(q, avec_cle).convert("RGB")
            im = Image.new("RGB", (W, H + 60), (20, 20, 20)); im.paste(base, (0, 60)); d = ImageDraw.Draw(im)    # bande de légende au-dessus de l'image
            for i, p in enumerate(parts):
                couleur = COULEURS[i % len(COULEURS)]
                d.rectangle([20 + i * 140, 14, 44 + i * 140, 40], fill=couleur); d.text((52 + i * 140, 12), p["participant"], fill=(255, 255, 255), font=f)
                for k, m in enumerate((p.get("brut", {}).get(q, {}) or {}).get("marques") or []):
                    x, y = m["x"], m["y"] + 60
                    d.ellipse([x - 20, y - 20, x + 20, y + 20], outline=couleur, width=5)
                    d.text((x - 7, y - 15), str(k + 1), fill=(255, 255, 255), font=f)
            im.save(os.path.join(sortie, "%s_%s.png" % (q, suffixe)))
        lignes += ["## " + titre, "", "![](%s_avec_cle.png)" % q, "", "Sans la clé : `%s_brut.png`. Vert = cases justes, jaune = défendables.  " % q, ""]
        lignes += ["| Participant | Marques (case ; pixel) | Verdict |", "|---|---|---|"]
        for p in parts:
            marques = (p.get("brut", {}).get(q, {}) or {}).get("marques") or []
            v, cl = verdict(q, p)
            txt = ", ".join("%s (%d,%d) %s" % (m["case"], m["x"], m["y"], c) for m, c in zip(marques, cl)) or "ne sait pas"
            lignes.append("| %s | %s | **%s** |" % (p["participant"], txt, v))
        lignes.append("")
        if q == "q1" and export.get("protocole") in ("C2-v4", "C2-v5"):
            lignes += ["**Q1b** (d'autres endroits ensuite, information, non notée) : " + " ; ".join(
                "%s : %s" % (p["participant"], ", ".join("%s (%d,%d)" % (m["case"], m["x"], m["y"]) for m in ((p.get("brut", {}).get("q1b", {}) or {}).get("marques") or [])) or "aucun")
                for p in parts), ""]
    lignes += ["## Réponses libres (à coder à la main : église / ville / cimetière / château / statue ou roi / jeu / nuit ou brume / autre)", ""]
    for p in parts:
        lignes += ["- **%s** — Q0 : %s" % (p["participant"], str(p["reponses"].get("q0", "")).strip().replace("\n", " ")),
                   "  - Q0b : %s" % str(p["reponses"].get("q0b", "")).strip().replace("\n", " ")]
        if export.get("protocole") == "C2-v5":
            lignes.append("  - Q4 (formes et silhouettes, non notée, hors verdict) : %s" % str(p["reponses"].get("q4", "")).strip().replace("\n", " "))
    lignes += ["", "### Aide au codage (mots-clés par ordre d'apparition ; à confirmer à la main, le texte ci-dessus fait foi)", "",
               "| Participant | Q0 (qu'est-ce que c'était) | Q0b (souvenirs, dans l'ordre) | Statue ou roi cité au rang |", "|---|---|---|---|"]
    for p in parts:
        q0, q0b = p["reponses"].get("q0", ""), p["reponses"].get("q0b", "")
        r, src = rang_statue(q0, q0b)
        lignes.append("| %s | %s | %s | %s |" % (p["participant"], codage_ligne(q0), codage_ligne(q0b), ("%d dans %s (1 = cité en premier)" % (r, src)) if r else "jamais cité"))
    lignes += ["", "## Conditions de passage", "", "| Participant | Durée d'image (ms) | Plein écran | Image affichée à | Écran | Vérif. écran (carrés vus sur 6) | Mode | Image de pointage |", "|---|---|---|---|---|---|---|---|"]
    for p in parts:
        c = p.get("conditions", {}); b = p.get("brut", {})
        lignes.append("| %s | %s | %s | %s | %s | %s | %s | %s |" % (p["participant"], p.get("duree_reelle_ms", "?"), "oui" if c.get("plein_ecran") else "NON",
            "%.0f %%" % (100 * b["echelle_affichee"]) if b.get("echelle_affichee") is not None else "?", "×".join(map(str, c.get("ecran", []))), (c.get("verif_ecran") or {}).get("vus", "non fait"), p.get("mode", "accompagné"), c.get("repere", "flou (v3 d'origine)")))
    open(os.path.join(sortie, "rapport.md"), "w", encoding="utf-8").write("\n".join(lignes) + "\n")
    print("Rapport écrit dans", os.path.abspath(sortie))

main()
