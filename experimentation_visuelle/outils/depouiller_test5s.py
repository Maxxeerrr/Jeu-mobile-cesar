# Depouille le test des 5 secondes (protocole C2, versions 3 et 4 ; la version est lue dans l'export).
# Lit l'export de lancer_le_test.html et test_5_secondes/cle_de_correction.json.
# Usage : python depouiller_test5s.py resultats_test_5s.json
#
# Regle de reussite (INCHANGEE) : au moins 2 participants sur 3 obtiennent 3/3, seules les reponses 'juste' comptant.
# Les reponses 'defendable' sont relevees a part et ne changent pas le verdict.
import json, os, sys

def fnv1a(texte):
    h = 0x811c9dc5
    for b in texte.encode("utf-8"):
        h ^= b
        h = (h * 0x01000193) & 0xFFFFFFFF
    return "%08x" % h

def json_js(objet):
    """Meme texte que JSON.stringify de JavaScript (pour recalculer les sommes de controle)."""
    return json.dumps(objet, ensure_ascii=False, separators=(",", ":"))

export = json.load(open(sys.argv[1], encoding="utf-8"))
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from notation_test5s import dossier_du_test
# La clé de la version qui a produit l'export (v3 : test_5_secondes/, v4 : test_5_secondes_v4/).
racine = dossier_du_test(export.get("protocole"))
cle = json.load(open(os.path.join(racine, "cle_de_correction.json"), encoding="utf-8"))
print("Protocole %s ; cle : %s" % (export.get("protocole", "?"), os.path.basename(os.path.normpath(racine))))
participants = export["participants"]
traitement = cle["traitement"]
noms = {"q1": "premier regard = statue", "q2": "le plus d'activite = quartier servi", "q3": "le plus delaisse = quartier froid"}

avertissements = []
# ── Integrite de l'export ──
integ = export.get("integrite")
if integ:
    if integ.get("nombre") != len(participants):
        avertissements.append("integrite : nombre de participants annonce %s, trouve %d" % (integ.get("nombre"), len(participants)))
    if integ.get("somme_globale") != fnv1a(json_js(participants)):
        avertissements.append("integrite : somme globale differente (export modifie ou re-serialise ; verifier a la main)")
else:
    avertissements.append("export sans bloc d'integrite (fichier de secours d'un passage, ou format de la version 1) : seules les sommes de controle par participant sont verifiees")
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from notation_test5s import verdict_question, nettoyer
illisibles = [p for p in participants if not (isinstance(p, dict) and "participant" in p)]
participants = [p for p in participants if isinstance(p, dict) and "participant" in p]
if illisibles:
    avertissements.append("%d enregistrement(s) illisible(s) (sans code participant) : IGNORE(S)" % len(illisibles))
for p in participants:
    p["participant"] = p["participant"] if isinstance(p["participant"], str) else str(p["participant"])
codes = [p["participant"] for p in participants]
for c in sorted(set(c for c in codes if codes.count(c) > 1)):
    avertissements.append("code participant en double : " + c)

complets = []
for p in participants:
    statut = p.get("statut", "complet")          # les exports de la version 1 n'ont pas de statut
    if str(p["participant"]).upper().startswith("ESSAI"):
        avertissements.append("%s : passage d'essai a vide, IGNORE" % p["participant"])
        continue
    if "controle" in p:
        copie = {k: v for k, v in p.items() if k != "controle"}
        if fnv1a(json_js(copie)) != p["controle"]:
            avertissements.append("%s : somme de controle differente (enregistrement modifie ?)" % p["participant"])
    if statut != "complet":
        avertissements.append("%s : passage '%s' : EXCLU du verdict" % (p["participant"], statut))
        continue
    propre, raison = nettoyer(p)                  # q0b (souvenirs libres) est facultative pour le verdict
    if raison:
        avertissements.append("%s : %s : EXCLU du verdict" % (p["participant"], raison))
        continue
    # v4 et v5 : Q1 n'a qu'UNE marque (la page refuse un second clic). Un export qui en porte plusieurs a été modifié ou vient
    # d'une autre page : on le signale, sans changer la note (la règle de note reste celle de la clé).
    if export.get("protocole") in ("C2-v4", "C2-v5") and len(propre["reponses"].get("q1") or []) > 1:
        avertissements.append("%s : Q1 porte %d marques alors que la page n'en accepte qu'une (export modifie ?) : a verifier a la main" % (propre["participant"], len(propre["reponses"]["q1"])))
    complets.append(propre)

ZONE_Q1 = cle["zones_pixels"]["q1_colosse"]["zone_juste_px"]
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
def classe(q, p):
    return verdict_question(q, p, traitement, ZONE_Q1)

print("%-7s %-22s %-22s %-22s %-6s %s" % ("part.", "Q1", "Q2", "Q3", "score", "duree d'image"))
tot = {q: 0 for q in noms}; defend = {q: 0 for q in noms}; parfaits = 0
for p in complets:
    r = p["reponses"]; det = {q: classe(q, p) for q in noms}; cl = {q: det[q][0] for q in noms}
    for q in noms:
        tot[q] += cl[q] == "juste"; defend[q] += cl[q] == "defendable"
    score = sum(cl[q] == "juste" for q in noms); parfaits += score == 3
    duree = p.get("duree_reelle_ms") or (p.get("brut", {}).get("affichage", {}) or {}).get("duree_ms", "?")
    hors = (p.get("brut", {}).get("affichage", {}) or {}).get("hors_tolerance")
    if hors:
        avertissements.append("%s : duree d'image hors tolerance (%s ms)" % (p["participant"], duree))
    cond = p.get("conditions", {})
    if cond and cond.get("plein_ecran") is False:
        avertissements.append("%s : page non plein ecran" % p["participant"])
    ve = (cond or {}).get("verif_ecran")
    if ve is not None and isinstance(ve.get("vus"), (int, float)) and ve["vus"] < 4:
        avertissements.append("%s : ecran peu lumineux (distingue %s carres sur 6 a la verification) : resultat a interpreter avec prudence" % (p["participant"], ve.get("vus")))
    ech = (p.get("brut", {}) or {}).get("echelle_affichee")
    if ech is not None and ech < 0.95:
        avertissements.append("%s : image reduite a %.0f %% de sa taille" % (p["participant"], 100 * ech))
    print("%-7s %-22s %-22s %-22s %d/3    %s ms" % (p["participant"], *("%s %s" % ("+".join(det[q][2]), {"juste": "ok", "defendable": "(defendable)", "faux": "NON"}[cl[q]]) for q in noms), score, duree))

n = len(complets)
# Information seulement (NE CHANGE PAS le verdict) : Q3 « stricte » = marques sur les cases les plus froides (0 à 3 % d'habitations chaudes, voir AUDIT_CLE.md)
FROIDES = set(cle.get("cases_les_plus_froides", ["B2", "D1", "E1", "D4", "E4"]))
print()
print("Q3 stricte (information, hors verdict) : part des marques sur les cases les plus froides %s" % sorted(FROIDES))
for p in complets:
    cases = [c for c in (p["reponses"].get("q3") or []) if c != "?"]
    print("  %s : %d marque(s) sur %d dans les cases les plus froides" % (p["participant"], sum(c in FROIDES for c in cases), len(cases)))
if export.get("protocole") in ("C2-v4", "C2-v5"):
    print("Q1b (autres endroits apres le premier regard, information, NON notee) :")
    for p in complets:
        cases = p["reponses"].get("q1b")
        print("  %s : %s" % (p["participant"], "+".join(cases) if cases else "aucun autre endroit"))
for q in noms:
    print("%s : %d/%d justes (+ %d defendables non comptees)" % (noms[q], tot[q], n, defend[q]))
print("participants a 3/3 : %d/%d" % (parfaits, n))
if n != 3:
    avertissements.append("le seuil (2 participants sur 3 a 3/3) est defini pour exactement 3 participants complets ; ici %d" % n)
verdict = "REUSSI" if n >= 3 and parfaits >= 2 else ("INCOMPLET (moins de 3 participants complets)" if n < 3 else "ECHOUE")
print("Verdict C2 (au moins 2 participants sur 3 a 3/3, reponses 'juste' seulement) : " + verdict)
if avertissements:
    print("\nAVERTISSEMENTS :")
    for a in avertissements: print("  - " + a)
print("\nReponses libres Q0 (a coder a la main : eglise / ville / cimetiere / chateau / statue ou roi / jeu / nuit ou brume / autre) :")
for p in complets:
    print("  %s Q0  (qu'est-ce que c'etait) : %s" % (p["participant"], str(p["reponses"].get("q0", "")).replace("\n", " ")))
    print("  %s Q0b (souvenirs, dans l'ordre) : %s" % (p["participant"], str(p["reponses"].get("q0b", "")).replace("\n", " ")))
if export.get("protocole") == "C2-v5":
    print("\nQ4 (differences de formes ou de silhouettes, libre, information, NON notee, hors verdict) :")
    for p in complets:
        print("  %s Q4 : %s" % (p["participant"], str(p["reponses"].get("q4", "")).replace("\n", " ")))
