"""Fabrique les sons du jeu par synthèse (S14) : aucun fichier venu d'ailleurs,
donc aucun souci de droits. Python seul (modules standard), outil de
développement : le jeu n'en dépend pas.

Utilisation (depuis godot/) :  python outils/creer_sons.py
Écrit les fichiers .wav dans assets/sons/.
"""
import math
import os
import random
import struct
import wave

TAUX = 22050
DOSSIER = os.path.join(os.path.dirname(__file__), "..", "assets", "sons")


def ecrire(nom, echantillons):
    os.makedirs(DOSSIER, exist_ok=True)
    pic = max(1e-9, max(abs(e) for e in echantillons))
    gain = 0.85 / pic
    with wave.open(os.path.join(DOSSIER, nom + ".wav"), "wb") as f:
        f.setnchannels(1)
        f.setsampwidth(2)
        f.setframerate(TAUX)
        f.writeframes(b"".join(struct.pack("<h", int(max(-1.0, min(1.0, e * gain)) * 32767)) for e in echantillons))


def silence(duree):
    return [0.0] * int(TAUX * duree)


def mixer(base, son, debut, volume=1.0):
    i0 = int(debut * TAUX)
    if len(base) < i0 + len(son):
        base.extend([0.0] * (i0 + len(son) - len(base)))
    for i, e in enumerate(son):
        base[i0 + i] += e * volume
    return base


def pince(freq, duree, brillance=0.5, graine=0):
    """Corde pincée (Karplus-Strong) : une sorte de lyre."""
    r = random.Random(graine)
    n = max(2, int(TAUX / freq))
    tampon = [r.uniform(-1, 1) for _ in range(n)]
    sortie = []
    amorti = 0.996 - (1.0 - brillance) * 0.01
    for i in range(int(TAUX * duree)):
        j = i % n
        e = tampon[j]
        sortie.append(e)
        tampon[j] = amorti * 0.5 * (e + tampon[(j + 1) % n])
    return sortie


def bruit(duree, graine=0, passe_bas=0.2):
    r = random.Random(graine)
    sortie, prec = [], 0.0
    for _ in range(int(TAUX * duree)):
        prec += passe_bas * (r.uniform(-1, 1) - prec)
        sortie.append(prec)
    return sortie


def enveloppe(son, attaque=0.005, chute=4.0):
    n = len(son)
    a = max(1, int(attaque * TAUX))
    return [e * (i / a if i < a else math.exp(-chute * (i - a) / TAUX)) for i, e in enumerate(son)]


def sinus(freq, duree, glisse=0.0):
    sortie, phase = [], 0.0
    for i in range(int(TAUX * duree)):
        f = freq + glisse * i / TAUX
        phase += 2 * math.pi * f / TAUX
        sortie.append(math.sin(phase))
    return sortie


def note(nom):
    """« D4 » → fréquence."""
    noms = {"C": -9, "D": -7, "E": -5, "F": -4, "G": -2, "A": 0, "B": 2}
    demi = noms[nom[0]] + (1 if "#" in nom else 0) + 12 * (int(nom[-1]) - 4)
    return 440.0 * 2 ** (demi / 12.0)


# ─── Les bruitages ───

def son_pose():
    # Un « toc » de pierre posée : un coup sourd et un petit bruit.
    s = enveloppe(sinus(140, 0.18, glisse=-250), 0.002, 25)
    return mixer(s, enveloppe(bruit(0.08, 1, 0.5), 0.001, 60), 0, 0.5)


def son_demolition():
    s = enveloppe(bruit(0.6, 2, 0.12), 0.003, 6)
    for k in range(5):
        mixer(s, enveloppe(bruit(0.07, 10 + k, 0.4), 0.001, 50), 0.05 + k * 0.08, 0.6)
    return mixer(s, enveloppe(sinus(90, 0.3, glisse=-120), 0.002, 12), 0, 0.6)


def son_evolution():
    # Petit arpège joyeux, montant.
    s = silence(0.9)
    for k, n in enumerate(["D5", "F#5", "A5", "D6"]):
        mixer(s, enveloppe(pince(note(n), 0.6, 0.9, k), 0.002, 5), k * 0.07, 0.8)
    return s


def son_feu():
    # Un souffle qui s'embrase, avec des crépitements.
    s = enveloppe(bruit(0.9, 3, 0.08), 0.15, 3)
    r = random.Random(4)
    for _ in range(14):
        mixer(s, enveloppe(bruit(0.02, r.randint(0, 999), 0.7), 0.001, 120), r.uniform(0.05, 0.8), 0.5)
    return s


def son_alerte():
    # Un gong grave, deux coups.
    s = silence(1.4)
    for t in (0.0, 0.45):
        g = [math.sin(2 * math.pi * 98 * i / TAUX) + 0.5 * math.sin(2 * math.pi * 147.5 * i / TAUX)
             + 0.25 * math.sin(2 * math.pi * 262 * i / TAUX) for i in range(int(TAUX * 0.9))]
        mixer(s, enveloppe(g, 0.004, 4), t, 0.8)
    return s


def son_clic():
    return enveloppe(sinus(1200, 0.03, glisse=-8000), 0.001, 120)


def son_victoire():
    s = silence(2.2)
    for k, n in enumerate(["D5", "F#5", "A5", "D6", "A5", "D6"]):
        mixer(s, enveloppe(pince(note(n), 1.2, 0.9, 20 + k), 0.002, 3), k * 0.14, 0.8)
    for n in ("D4", "A4", "D5"):
        mixer(s, enveloppe(pince(note(n), 1.5, 0.7, 40), 0.002, 2), 0.84, 0.6)
    return s


def son_defaite():
    s = silence(2.2)
    for k, n in enumerate(["A4", "F4", "D4", "A3"]):
        mixer(s, enveloppe(pince(note(n), 1.2, 0.6, 30 + k), 0.002, 2.5), k * 0.3, 0.8)
    return s


# ─── La musique d'ambiance : lyre et bourdon, en boucle ───

def musique():
    duree = 32.0
    s = silence(duree)
    # Bourdon doux (ré et la), qui respire.
    for i in range(len(s)):
        t = i / TAUX
        souffle = 0.55 + 0.45 * math.sin(2 * math.pi * t / 8.0)
        s[i] += 0.10 * souffle * (math.sin(2 * math.pi * note("D3") * t) + 0.6 * math.sin(2 * math.pi * note("A3") * t))
    # Mélodie en mode dorien de ré, 2 notes par seconde environ.
    gamme = ["D4", "E4", "F4", "G4", "A4", "B4", "C5", "D5"]
    r = random.Random(7)
    t, k = 0.0, 3
    motif = []
    while t < duree - 2.0:
        k = max(0, min(len(gamme) - 1, k + r.choice([-2, -1, -1, 0, 1, 1, 2])))
        longueur = r.choice([0.5, 0.5, 0.75, 1.0, 1.5])
        motif.append((t, gamme[k]))
        t += longueur
    for i, (t, n) in enumerate(motif):
        mixer(s, enveloppe(pince(note(n), 2.0, 0.6, 100 + i), 0.002, 2.2), t, 0.5)
        if i % 4 == 0:
            mixer(s, enveloppe(pince(note(n) / 2, 2.5, 0.5, 300 + i), 0.002, 1.8), t, 0.3)
    # Fondu aux deux bouts pour une boucle sans « clic ».
    f = int(TAUX * 0.5)
    for i in range(f):
        s[i] *= i / f
        s[-1 - i] *= i / f
    return s[:int(TAUX * duree)]


# ─── Nuit 3 : l'ambiance de fond, en boucle (bourdon, vent, souffles, clochettes lointaines) ───

def ambiance():
    """40 secondes qui bouclent sans couture : le bourdon et ses respirations tombent juste sur
    40 s (nombres entiers de cycles), le vent et les souffles sont fondus d'un bout sur l'autre."""
    duree = 40.0
    marge = 4.0
    n = int(TAUX * duree)
    s = [0.0] * int(TAUX * (duree + marge))
    # Le bourdon : deux notes graves (55 et 82,5 Hz) et un souffle lent (périodes de 8 et 10 s).
    for i in range(len(s)):
        t = i / TAUX
        souffle = 0.6 + 0.25 * math.sin(2 * math.pi * t / 8.0) + 0.15 * math.sin(2 * math.pi * t / 10.0)
        s[i] += 0.16 * souffle * (math.sin(2 * math.pi * 55.0 * t) + 0.55 * math.sin(2 * math.pi * 82.5 * t)
                                  + 0.2 * math.sin(2 * math.pi * 110.0 * t + 0.4))
    # Le vent : un bruit très filtré, dont la force monte et descend lentement.
    vent = bruit(duree + marge, graine=11, passe_bas=0.02)
    for i in range(len(s)):
        t = i / TAUX
        force = 0.5 + 0.5 * math.sin(2 * math.pi * t / 13.0 + 1.3) * math.sin(2 * math.pi * t / 7.0)
        s[i] += 1.6 * vent[i] * (0.35 + 0.65 * max(0.0, force))
    # Des souffles : des bouffées d'air qui passent (bruit filtré, montée et descente douces).
    r = random.Random(23)
    for k in range(6):
        debut = r.uniform(0.0, duree - 3.0)
        longueur = r.uniform(2.0, 3.5)
        b = bruit(longueur, graine=40 + k, passe_bas=0.05)
        b = [e * math.sin(math.pi * i / len(b)) ** 2 for i, e in enumerate(b)]
        mixer(s, b, debut, 1.4)
    # Des clochettes lointaines, rares, avec deux échos.
    for k, (moment, nom) in enumerate([(5.0, "D6"), (17.5, "A5"), (26.0, "F6"), (34.0, "C6")]):
        cloche = enveloppe(pince(note(nom), 3.5, 0.9, 500 + k), 0.002, 1.2)
        for echo, volume in ((0.0, 0.11), (0.33, 0.05), (0.71, 0.025)):
            mixer(s, cloche, moment + echo, volume)
    # La boucle : la fin (au-delà de 40 s) est fondue sur le début.
    m = int(TAUX * marge)
    for i in range(m):
        a = i / m
        s[i] = s[i] * a + s[n + i] * (1.0 - a)
    return s[:n]


def son_malediction():
    """La malédiction du Passeur (2026-11-11, remplace le bruit d'eau du débordement) : un glas
    grave et lointain, un souffle qui descend comme un murmure, puis une corde pincée qui grince."""
    duree = 2.6
    base = silence(duree)
    glas = [0.6 * a + 0.3 * b for a, b in zip(sinus(note("D2"), duree), sinus(note("D2") * 2.01, duree))]
    mixer(base, enveloppe(glas, attaque=0.02, chute=1.3), 0.0, 0.9)
    murmure = bruit(duree * 0.8, graine=7, passe_bas=0.05)
    murmure = [e * math.sin(math.pi * i / len(murmure)) for i, e in enumerate(murmure)]
    mixer(base, murmure, 0.25, 0.45)
    chute = sinus(note("A3"), 1.4, glisse=-90.0)
    mixer(base, enveloppe(chute, attaque=0.3, chute=1.8), 0.4, 0.25)
    mixer(base, pince(note("C#3"), 1.6, brillance=0.3, graine=3), 1.1, 0.5)
    return base


if __name__ == "__main__":
    import sys
    # « --malediction » : ne refait que le son de la malédiction du Passeur (le fichier garde son
    # nom interne « debordement », comme les règles gardent « crue » dans le code).
    if "--malediction" in sys.argv:
        ecrire("debordement", son_malediction())
        print("son : debordement (malédiction du Passeur)")
        sys.exit(0)
    # « --ambiance » : ne fabrique que l'ambiance de la nuit 3 (les bruitages choisis par Max en G5,
    # générés avec Scenario, ne doivent pas être écrasés).
    if "--ambiance" in sys.argv:
        ecrire("ambiance", ambiance())
        print("son : ambiance")
        sys.exit(0)
    for nom, f in [("pose", son_pose), ("demolition", son_demolition), ("evolution", son_evolution),
                   ("feu", son_feu), ("alerte", son_alerte), ("clic", son_clic),
                   ("victoire", son_victoire), ("defaite", son_defaite), ("musique", musique)]:
        ecrire(nom, f())
        print("son :", nom)
