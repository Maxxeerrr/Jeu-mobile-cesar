# Fabrique la clé de correction et l'image de repérage du test des 5 secondes, version 4.
# Entrée : test_5_secondes_v4/donnees_cle.txt (écrit par godot/outils/capture_test_5s.gd : position en pixels et
# état de chaque habitation, rectangle de la statue).
# Sorties : test_5_secondes_v4/cle_de_correction.json et test_5_secondes_v4/repere_neutre.png.
#
# La RÈGLE est celle de la version 3, inchangée (cle_de_correction.json de test_5_secondes/, champ « regle ») :
#   vie : au moins 60 % des habitations de la case sont tièdes ou allumées (20 habitations au moins) ;
#   mal : au moins 60 % froides ou éteintes ; les cases de la statue sont retirées de « vie » et « mal ».
#   Défendables : Q2 = cases de la statue qui ne sont pas « vie » ; Q3 = cases de moins de 20 habitations, et celles
#   de la statue. Q1 se note au pixel : rectangle utile de la statue élargi de 40 px.
# Seule nouveauté de la v4 : Q1 n'accepte qu'UNE marque (Q1b, « d'autres endroits ? », est recueillie sans être notée).
# Usage : python -I fabriquer_cle_test5s_v4.py
import json, os, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ICI = os.path.dirname(os.path.abspath(__file__))
DOSSIER = os.path.join(ICI, "..", "test_5_secondes_v4")
SEUIL_PART, SEUIL_NB, MARGE_Q1 = 0.60, 20, 40
COLS, LIGNES = "ABCDEFGH", 4

maisons, statue, W, H = [], None, None, None
for ligne in open(os.path.join(DOSSIER, "donnees_cle.txt"), encoding="utf-8"):
    t = ligne.strip().split("|")
    if t[0] == "IMAGE":
        W, H = int(t[1]), int(t[2])
    elif t[0] == "MAISON":
        maisons.append((t[3], float(t[4]), float(t[5])))
    elif t[0] == "STATUE":
        statue = [int(float(v)) for v in t[1:5]]
cw, ch = W / len(COLS), H / LIGNES

def case(x, y):
    return COLS[min(len(COLS) - 1, int(x // cw))] + str(min(LIGNES - 1, int(y // ch)) + 1)

toutes = [c + str(l) for l in range(1, LIGNES + 1) for c in COLS]
comptes = {n: {"eteinte": 0, "froide": 0, "tiede": 0, "allumee": 0} for n in toutes}
for etat, x, y in maisons:
    if 0 <= x < W and 0 <= y < H:
        comptes[case(x, y)][etat] += 1
# Les cases de la statue : celles que son rectangle utile recouvre.
cases_statue = sorted({case(x, y) for x in np.linspace(statue[0], statue[2] - 1, 12) for y in np.linspace(statue[1], statue[3] - 1, 12)})
vie, mal, vides, part_chaude = [], [], [], {}
for n in toutes:
    d = comptes[n]; tot = sum(d.values())
    part_chaude[n] = (d["allumee"] + d["tiede"]) / tot if tot else None
    if tot < SEUIL_NB:
        vides.append(n)
    if n in cases_statue or tot < SEUIL_NB:
        continue
    if (d["allumee"] + d["tiede"]) / tot >= SEUIL_PART:
        vie.append(n)
    if (d["froide"] + d["eteinte"]) / tot >= SEUIL_PART:
        mal.append(n)
zone_q1 = [statue[0] - MARGE_Q1, statue[1] - MARGE_Q1, statue[2] + MARGE_Q1, statue[3] + MARGE_Q1]
traitement = {"q1": {n: ("juste" if n in cases_statue else "faux") for n in toutes},
              "q2": {n: ("juste" if n in vie else ("defendable" if n in cases_statue else "faux")) for n in toutes},
              "q3": {n: ("juste" if n in mal else ("defendable" if (n in vides or n in cases_statue) else "faux")) for n in toutes}}
# Information (hors verdict, comme en v3) : les cases les plus froides (au plus 3 % d'habitations chaudes, 20 habitations au moins).
plus_froides = sorted(n for n in mal if part_chaude[n] is not None and part_chaude[n] <= 0.03)

# Chance de réussir au hasard (même simulation qu'en v3 : on pointe au hasard sur toute l'image ; Q1 : 1 marque ; Q2, Q3 : 1 à 4).
def juste(q, marques):
    if q == "q1":
        x, y = marques[0]
        return zone_q1[0] <= x <= zone_q1[2] and zone_q1[1] <= y <= zone_q1[3]
    cl = [traitement[q][case(x, y)] for x, y in marques]
    return cl.count("juste") * 2 >= len(cl)
random.seed(7)
N = 100000
reussites = {"q1": 0, "q2": 0, "q3": 0}; trois = 0
for _ in range(N):
    ok = []
    for q in ("q1", "q2", "q3"):
        k = 1 if q == "q1" else random.randint(1, 4)
        r = juste(q, [(random.uniform(0, W), random.uniform(0, H)) for _ in range(k)])
        reussites[q] += r; ok.append(r)
    trois += all(ok)
hasard = {q: round(reussites[q] / N, 4) for q in reussites}
hasard["trois_sur_trois"] = round(trois / N, 5)
hasard["note"] = "simulation de %d participants qui pointent au hasard sur toute l'image (Q1 : 1 marque ; Q2, Q3 : 1 à 4) ; trois = les trois questions justes à la fois" % N

cle = {
    "version": "v4",
    "protocole": "C2-v4",
    "grille": {"colonnes": len(COLS), "lignes": LIGNES, "cellule_px": [round(cw, 1), round(ch, 2)]},
    "colosse": cases_statue,
    "vie": vie, "mal": mal,
    "regle": "identique à la v3 : vie : au moins 60 % des habitations de la case sont tièdes ou allumées (20 habitations au moins) ; mal : au moins 60 % froides ou éteintes ; les cases de la statue sont retirées de « vie » et « mal »",
    "questions": {
        "q1": {"texte": "Cliquez sur l'endroit qui a attiré votre regard en premier (un seul).", "intention": "repérer la statue (1re chose qui attire l'œil)", "juste": cases_statue, "marques_max": 1},
        "q1b": {"texte": "D'autres endroits ont-ils attiré votre regard ensuite ? (facultatif)", "intention": "information seulement, NON notée", "marques_max": 3},
        "q2": {"texte": "Parmi les endroits construits, où avez-vous l'impression qu'il y a le plus de vie ?", "intention": "repérer le quartier servi et éclairé", "juste": vie},
        "q3": {"texte": "Parmi les endroits construits, lesquels vous paraissent les plus délaissés, abandonnés ?", "intention": "repérer les quartiers mal servis et froids", "juste": mal}},
    "traitement": traitement,
    "traitement_note": "Défendables (relevés à part, non comptés) : Q2 = cases de la statue ; Q3 = cases de moins de 20 habitations et cases de la statue.",
    "cases_vides": vides,
    "cases_les_plus_froides": plus_froides,
    "comptes_par_case": comptes,
    "hasard": hasard,
    "image": {"fichier": "image_du_test.png", "taille": [W, H],
              "origine": "capture du vrai jeu (étape 2 de la refonte, 2026-11-14), godot/outils/capture_test_5s.gd ; la statue est l'image du prototype (colosse_6), posée pour la photo seulement"},
    "zones_pixels": {"q1_colosse": {"bbox_px": statue, "marge_px": MARGE_Q1, "zone_juste_px": zone_q1,
                                    "note": "Q1 se note au pixel : la marque est juste si elle tombe dans le rectangle utile de la statue élargi de 40 px."},
                     "q2_q3": "Les marques sont rangées dans la case de la grille 8 x 4 (A1 à H4) où elles tombent, puis le tableau « traitement » s'applique."},
    "regle_de_note": {"marques_par_question": "Q1 : 1 ; Q1b : 0 à 3 (non notée) ; Q2, Q3 : 1 à 4",
                      "juste": "au moins la moitié des marques sont « juste » (Q1 : la marque unique)",
                      "defendable": "pas juste, mais au moins la moitié des marques sont « juste » ou « défendable » : relevé à part, ne compte pas",
                      "faux": "le reste, y compris « Ne sait pas »"},
}
json.dump(cle, open(os.path.join(DOSSIER, "cle_de_correction.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=1)

# Image de repérage neutre : seulement l'emplacement de la ville (enveloppe convexe des habitations ET de la statue,
# sans trou ni lumière), comme en v3.
pts = [(x, y) for _, x, y in maisons] + [(statue[0], statue[1]), (statue[2], statue[1]), (statue[0], statue[3]), (statue[2], statue[3])]
def enveloppe(points):
    points = sorted(set(points))
    def croix(o, a, b): return (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    bas, haut = [], []
    for q in points:
        while len(bas) >= 2 and croix(bas[-2], bas[-1], q) <= 0: bas.pop()
        bas.append(q)
    for q in reversed(points):
        while len(haut) >= 2 and croix(haut[-2], haut[-1], q) <= 0: haut.pop()
        haut.append(q)
    return bas[:-1] + haut[:-1]
marge = [(x + dx, y + dy) for x, y in pts for dx, dy in ((-30, 0), (30, 0), (0, -18), (0, 18))]
masque = Image.new("L", (W, H), 0)
ImageDraw.Draw(masque).polygon(enveloppe(marge), fill=255)
m = np.asarray(masque.filter(ImageFilter.GaussianBlur(6))).astype(float) / 255.0
fond = np.array([22, 24, 24], float); ville = np.array([70, 76, 74], float)
img = fond[None, None, :] * (1 - m[..., None]) + ville[None, None, :] * m[..., None]
Image.fromarray(img.astype("uint8")).save(os.path.join(DOSSIER, "repere_neutre.png"))

print("Image %dx%d ; %d habitations ; statue %s -> cases %s" % (W, H, len(maisons), statue, cases_statue))
print("vie (Q2 justes) :", vie)
print("mal (Q3 justes) :", mal)
print("cases vides (<20 habitations) :", vides)
print("les plus froides (info) :", plus_froides)
print("hasard :", {k: v for k, v in hasard.items() if k != "note"})
for l in range(1, LIGNES + 1):
    print("  " + "  ".join("%s:%3d/%3s" % (c + str(l), sum(comptes[c + str(l)].values()),
          ("%.0f%%" % (100 * part_chaude[c + str(l)])) if part_chaude[c + str(l)] is not None else "-") for c in COLS))
