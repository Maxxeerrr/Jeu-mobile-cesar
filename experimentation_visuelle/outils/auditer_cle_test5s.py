# Audit de la clé du test des 5 secondes (aucun humain).
# Données : outils/donnees_audit_cle_test5s.txt (sortie de prototype_v2/essais_Ax_cle.gd : position de chaque habitation
# dans les vrais pixels de l'image 1920 x 1061, avec son état).
# Questions : (1) la clé v2 (calculée dans un repère décalé) est-elle encore juste dans le vrai repère ?
#             (2) combien d'habitations changent de case ? (3) le test est-il sélectif (hasard) ?
import json, os, random, sys
ICI = os.path.dirname(os.path.abspath(__file__))
W, H = 1920, 1061
COLOSSE_CASES = {"D2", "E2"}
SEUIL_PART, SEUIL_NB = 0.60, 20      # règle de la clé : au moins 60 % ; au moins 20 habitations

def nom(c, l): return "ABCDEFGH"[c] + str(l + 1)

maisons, anc, nouv = [], {}, {}
for ligne in open(os.path.join(ICI, "donnees_audit_cle_test5s.txt"), encoding="utf-8"):
    t = ligne.strip().split("|")
    if t[0] == "MAISON":
        maisons.append((t[3], float(t[4]), float(t[5])))
    elif t[0] in ("CLE_ANCIENNE", "CLE_NOUVELLE"):
        c, l = map(int, t[1].split(","))
        (anc if t[0] == "CLE_ANCIENNE" else nouv)[(c, l)] = json.loads(t[2])

def classer(comptes):
    vie, mal, tot = set(), set(), {}
    for (c, l), d in comptes.items():
        if not (0 <= c < 8 and 0 <= l < 4):
            continue
        n = sum(d.values()); tot[nom(c, l)] = n
        chaud = (d["allumee"] + d["tiede"]) / n if n else 0
        froid = (d["froide"] + d["eteinte"]) / n if n else 0
        n_nom = nom(c, l)
        if n_nom in COLOSSE_CASES or n < SEUIL_NB:
            continue
        if chaud >= SEUIL_PART: vie.add(n_nom)
        if froid >= SEUIL_PART: mal.add(n_nom)
    return vie, mal, tot

cle = json.load(open(os.path.join(ICI, "..", "test_5_secondes", "cle_de_correction.json"), encoding="utf-8"))
vie_a, mal_a, tot_a = classer(anc)
vie_n, mal_n, tot_n = classer(nouv)
print("Habitations lues : %d" % len(maisons))
print("Clé enregistrée (v2)      vie=%s mal=%s" % (sorted(cle["vie"]), sorted(cle["mal"])))
print("Recalcul ANCIEN repère    vie=%s mal=%s  (doit être égal à la clé enregistrée)" % (sorted(vie_a), sorted(mal_a)))
print("Recalcul VRAIS pixels     vie=%s mal=%s" % (sorted(vie_n), sorted(mal_n)))
print("Identique ancien/vrai : vie %s, mal %s" % (vie_a == vie_n, mal_a == mal_n))
print("  vie : retirées %s, ajoutées %s" % (sorted(vie_a - vie_n), sorted(vie_n - vie_a)))
print("  mal : retirées %s, ajoutées %s" % (sorted(mal_a - mal_n), sorted(mal_n - mal_a)))

# Habitations qui changent de case entre les deux repères
def case_de(x, y): return nom(min(7, int(x / (W / 8))), min(3, int(y / (H / 4))))
chg = 0
print("\nPart d'habitations chaudes (tièdes ou allumées) par case, vrais pixels :")
for l in range(4):
    print("  " + "  ".join("%s %3d%% (%2d)" % (nom(c, l), 100 * (nouv.get((c, l), {"allumee": 0, "tiede": 0, "froide": 0, "eteinte": 0})["allumee"] + nouv.get((c, l), {"tiede": 0})["tiede"]) / max(1, sum(nouv.get((c, l), {"a": 0}).values())), sum(nouv.get((c, l), {"a": 0}).values())) for c in range(8)))

# Case la plus proche d'une limite : marge d'erreur de la clé
print("\nCases dont le verdict dépend de la limite (une case limite = écart < 8 points de 60 %) :")
for (c, l), d in sorted(nouv.items()):
    if not (0 <= c < 8 and 0 <= l < 4): continue
    n = sum(d.values())
    if n < SEUIL_NB: continue
    chaud = (d["allumee"] + d["tiede"]) / n; froid = 1 - chaud
    if abs(chaud - SEUIL_PART) < 0.08 or abs(froid - SEUIL_PART) < 0.08:
        print("  %s : %d habitations, %.0f %% chaudes, %.0f %% froides" % (nom(c, l), n, 100 * chaud, 100 * froid))

# Sensibilité : décalage de la grille de dx, dy pixels -> les verdicts changent-ils ?
def classer_decale(dx, dy):
    d2 = {}
    for etat, x, y in maisons:
        k = (int((x + dx) // (W / 8)), int((y + dy) // (H / 4)))
        d = d2.setdefault(k, {"allumee": 0, "tiede": 0, "froide": 0, "eteinte": 0}); d[etat] += 1
    return classer(d2)
print("\nSensibilité : grille décalée (une marque ne tombe jamais exactement sur la grille du calcul)")
for dx, dy in [(-20, 0), (20, 0), (0, -10), (0, 10), (-20, -10), (20, 10)]:
    v, m, _ = classer_decale(dx, dy)
    print("  décalage (%+d, %+d) px : vie retirées %s ajoutées %s ; mal retirées %s ajoutées %s" % (dx, dy, sorted(vie_n - v), sorted(v - vie_n), sorted(mal_n - m), sorted(m - mal_n)))

# Hasard : taux de réussite d'un participant qui pointe n'importe où, selon la règle « moitié des marques justes »
traitement = cle["traitement"]
def hasard(nmax, n_essais=100000, zone_q1=cle["zones_pixels"]["q1_colosse"]["zone_juste_px"], traite=traitement, seed=3):
    rnd = random.Random(seed); res = {"q1": 0, "q2": 0, "q3": 0, "trois": 0}
    for _ in range(n_essais):
        ok = []
        for q in ("q1", "q2", "q3"):
            n = rnd.randint(1, nmax); j = 0
            for _ in range(n):
                x, y = rnd.uniform(0, W), rnd.uniform(0, H)
                if q == "q1": j += zone_q1[0] <= x <= zone_q1[2] and zone_q1[1] <= y <= zone_q1[3]
                else: j += traite[q][case_de(x, y)] == "juste"
            ok.append(j * 2 >= n)
        for q, o in zip(("q1", "q2", "q3"), ok): res[q] += o
        res["trois"] += all(ok)
    return {k: round(100 * v / n_essais, 2) for k, v in res.items()}
print("\nChance de réussir au hasard (en %), selon le nombre maximal de marques :")
for nmax in (1, 2, 3, 4):
    print("  jusqu'à %d marque(s) : %s" % (nmax, hasard(nmax)))
# Joueur « malin » : ne pointe que dans la ville construite (cases non vides) mais au hasard dedans
vides = set(cle["cases_vides"])
def hasard_ville(nmax, n_essais=100000, seed=4):
    rnd = random.Random(seed); res = {"q1": 0, "q2": 0, "q3": 0, "trois": 0}
    zone_q1 = cle["zones_pixels"]["q1_colosse"]["zone_juste_px"]
    cases = [c for c in traitement["q2"] if c not in vides]
    for _ in range(n_essais):
        ok = []
        for q in ("q1", "q2", "q3"):
            n = rnd.randint(1, nmax); j = 0
            for _ in range(n):
                if q == "q1":
                    x, y = rnd.uniform(0, W), rnd.uniform(0, H)   # la statue n'est pas devinable par la grille
                    # ce joueur sait pointer dans la ville : tirage dans les cases construites
                    c = rnd.choice(cases); col, lig = "ABCDEFGH".index(c[0]), int(c[1]) - 1
                    x, y = (col + rnd.random()) * W / 8, (lig + rnd.random()) * H / 4
                    j += zone_q1[0] <= x <= zone_q1[2] and zone_q1[1] <= y <= zone_q1[3]
                else:
                    c = rnd.choice(cases); j += traitement[q][c] == "juste"
            ok.append(j * 2 >= n)
        for q, o in zip(("q1", "q2", "q3"), ok): res[q] += o
        res["trois"] += all(ok)
    return {k: round(100 * v / n_essais, 2) for k, v in res.items()}
print("\nChance au hasard pour quelqu'un qui pointe seulement dans la ville construite (%d cases) :" % len([c for c in traitement["q2"] if c not in vides]))
for nmax in (1, 4):
    print("  jusqu'à %d marque(s) : %s" % (nmax, hasard_ville(nmax)))
