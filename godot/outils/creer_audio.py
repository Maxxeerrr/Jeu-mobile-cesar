"""Identité sonore d'Asphodèle (mission audio, 17/11/2026) : musique, ambiance et
bruitages fabriqués par synthèse. Aucun échantillon venu d'ailleurs : tout
appartient au projet. Outil de développement (Python + numpy) ; le jeu n'en
dépend pas.

Utilisation (depuis godot/) :
    python outils/creer_audio.py            fabrique tout
    python outils/creer_audio.py --mesurer  mesure seulement (niveaux, crêtes, coutures)

Direction (AUDIO_AUDIT.md §3) : ré éolien, mi bémol pour le Roi ; un lit continu
qui boucle sans couture + des phrases rares ; deux motifs (le Roi, le Colosse).

Coutures des boucles : tout ce qui tient longtemps (bourdons, souffles, vent) est
périodique sur la longueur L de la boucle (fréquences arrondies à k / L, bruits
filtrés par transformée de Fourier, donc circulaires) ; les notes et la
réverbération qui débordent sont repliées sur le début.
"""
import os
import sys
import wave

import numpy as np

TAUX = 24000
RACINE = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "sons")
DOSSIER_MUSIQUE = os.path.join(RACINE, "musique")
DOSSIER_AMBIANCE = os.path.join(RACINE, "ambiance")
DOSSIER_EFFETS = RACINE

RAPPORT = []


# ─── Outils de base ──────────────────────────────────────────────────────────

def temps(duree):
    return np.arange(int(round(duree * TAUX))) / TAUX


def midi(nom):
    """« D4 », « Eb3 », « F#2 » → fréquence en hertz."""
    notes = {"C": 0, "D": 2, "E": 4, "F": 5, "G": 7, "A": 9, "B": 11}
    n = notes[nom[0]]
    reste = nom[1:]
    if reste.startswith("b"):
        n -= 1
        reste = reste[1:]
    elif reste.startswith("#"):
        n += 1
        reste = reste[1:]
    octave = int(reste)
    return 440.0 * 2 ** ((n + 12 * (octave + 1) - 69) / 12)


def periodique(f, longueur):
    """Arrondit une fréquence pour qu'elle fasse un nombre entier de tours sur la boucle."""
    return max(1, round(f * longueur)) / longueur


def filtre_fft(x, courbe):
    """Filtre circulaire : `courbe(freqs)` donne le gain. Garde la périodicité d'un signal bouclé."""
    x = np.asarray(x, dtype=np.float64)
    if x.ndim == 2:
        return np.stack([filtre_fft(x[c], courbe) for c in range(x.shape[0])])
    spectre = np.fft.rfft(x)
    f = np.fft.rfftfreq(len(x), 1 / TAUX)
    return np.fft.irfft(spectre * courbe(f), len(x))


def passe_bas(fc, ordre=2):
    return lambda f: 1 / np.sqrt(1 + (f / fc) ** (2 * ordre))


def passe_haut(fc, ordre=2):
    return lambda f: 1 / np.sqrt(1 + (fc / np.maximum(f, 1e-3)) ** (2 * ordre))


def passe_bande(fc, largeur_octaves=1.0):
    def courbe(f):
        o = np.log2(np.maximum(f, 1.0) / fc)
        return np.exp(-0.5 * (o / (largeur_octaves / 2.355)) ** 2)
    return courbe


def produit(*courbes):
    def courbe(f):
        g = np.ones_like(f)
        for c in courbes:
            g = g * c(f)
        return g
    return courbe


def bruit(n, graine):
    return np.random.default_rng(graine).standard_normal(n)


def enveloppe(n, attaque, chute, tenue=None):
    """Attaque en secondes, puis tenue (secondes) puis chute exponentielle (constante en secondes)."""
    t = np.arange(n) / TAUX
    env = np.minimum(1.0, t / max(attaque, 1e-4))
    env = np.sin(env * np.pi / 2) ** 2
    debut_chute = attaque + (tenue or 0.0)
    apres = np.maximum(0.0, t - debut_chute)
    return env * np.exp(-apres / max(chute, 1e-4))


def fondu_fin(x, duree):
    n = min(int(duree * TAUX), x.shape[-1])
    if n > 0:
        x[..., -n:] *= np.cos(np.linspace(0, np.pi / 2, n)) ** 2
    return x


def inserer(cible, son, debut):
    """Ajoute un son mono dans une piste mono à partir de `debut` secondes (coupé au bout)."""
    i = int(round(debut * TAUX))
    k = max(0, min(len(son), len(cible) - i))
    cible[i:i + k] += son[:k]
    return cible


def stereo(mono, pan=0.0):
    """pan de -1 (gauche) à 1 (droite), loi à puissance constante."""
    a = (pan + 1) * np.pi / 4
    return np.stack([mono * np.cos(a), mono * np.sin(a)]) * np.sqrt(2)


def poser(cible, son, debut, boucle=False):
    """Ajoute `son` (stéréo) dans `cible` à partir de `debut` secondes ; replié si `boucle`."""
    i = int(round(debut * TAUX))
    n = son.shape[-1]
    L = cible.shape[-1]
    if boucle:
        idx = (np.arange(n) + i) % L
        np.add.at(cible, (slice(None), idx), son)
    else:
        fin = min(L, i + n)
        if fin > i:
            cible[:, i:fin] += son[:, :fin - i]
    return cible


# ─── Réverbération ───────────────────────────────────────────────────────────

def reponse_de_salle(duree, graine, sombre=1.0):
    """Réponse impulsionnelle stéréo : bruit qui s'éteint, les aigus plus vite (pierre, voûte)."""
    n = int(duree * TAUX)
    t = np.arange(n) / TAUX
    canaux = []
    for c in range(2):
        b = bruit(n, graine * 7 + c)
        graves = filtre_fft(b, passe_bas(500)) * np.exp(-t * 6.9 / duree)
        medium = filtre_fft(b, produit(passe_bande(1400, 2.0))) * np.exp(-t * 6.9 / (duree * 0.6))
        aigus = filtre_fft(b, passe_bande(4500, 2.0)) * np.exp(-t * 6.9 / (duree * 0.3)) / sombre
        ir = graves * 1.2 + medium * 0.8 + aigus * 0.35
        ir *= np.minimum(1.0, t / 0.02)  # pas de claquement direct
        canaux.append(ir)
    ir = np.stack(canaux)
    return ir / np.sqrt(np.sum(ir ** 2) / 2)


def reverberer(x, ir, mouille=0.35, boucle=False):
    """x stéréo. boucle=True : convolution circulaire (pour un lit périodique)."""
    n = x.shape[-1]
    m = ir.shape[-1]
    taille = n if boucle else n + m
    taille_fft = 1 << int(np.ceil(np.log2(max(taille, n + m))))
    sortie = np.zeros((2, taille))
    for c in range(2):
        y = np.fft.irfft(np.fft.rfft(x[c], taille_fft) * np.fft.rfft(ir[c], taille_fft), taille_fft)[:n + m]
        if boucle:
            plie = y[:n].copy()
            reste = y[n:]
            while len(reste):
                k = min(n, len(reste))
                plie[:k] += reste[:k]
                reste = reste[k:]
            sortie[c] = plie
        else:
            sortie[c] = y[:taille]
    seche = x if boucle else np.pad(x, ((0, 0), (0, m)))
    return seche * (1 - mouille) + sortie * mouille * 0.25


# ─── Instruments ─────────────────────────────────────────────────────────────

def cordes(f, duree, attaque=1.5, relache=2.0, voix=3, eclat=1.0, graine=0, longueur=None):
    """Pupitre de cordes graves : dents de scie douces, légère vibration, voix désaccordées.
    `longueur` : rend le son périodique sur cette longueur (pour un lit)."""
    n = int(duree * TAUX)
    t = np.arange(n) / TAUX
    rng = np.random.default_rng(graine)
    s = np.zeros(n)
    for v in range(voix):
        desaccord = 2 ** (rng.uniform(-6, 6) / 1200)
        fv = f * desaccord
        vib_f = rng.uniform(4.2, 5.4)
        if longueur:
            fv = periodique(fv, longueur)
            vib_f = periodique(vib_f, longueur)
        vibrato = 0.0018 * np.sin(2 * np.pi * vib_f * t + rng.uniform(0, 6.28))
        phase = 2 * np.pi * fv * (t + np.cumsum(vibrato) / TAUX)
        k_max = int(min(24, 2200 / fv))
        for k in range(1, k_max + 1):
            amp = (1 / k) * np.exp(-(k * fv) / (1800 * eclat))
            s += amp * np.sin(k * phase + rng.uniform(0, 6.28))
    s /= voix
    if longueur:
        return s
    return s * enveloppe(n, attaque, 1e9) * _relache(n, relache)


def _relache(n, relache):
    env = np.ones(n)
    k = min(n, int(relache * TAUX))
    env[n - k:] = np.cos(np.linspace(0, np.pi / 2, k)) ** 2
    return env


def piano(f, duree=7.0, force=1.0, graine=0):
    """Piano feutré, lointain : partiels un peu inharmoniques, deux cordes qui battent, marteau doux."""
    n = int(duree * TAUX)
    t = np.arange(n) / TAUX
    rng = np.random.default_rng(graine)
    B = 0.00035
    s = np.zeros(n)
    tau0 = 2.6 * (261.0 / f) ** 0.35
    for k in range(1, 16):
        fk = k * f * np.sqrt(1 + B * k * k)
        if fk > 7000:
            break
        amp = force * (1 / k ** 1.3) * np.exp(-k * f / (2500 * (0.6 + 0.4 * force)))
        tau = tau0 / (1 + 0.55 * (k - 1))
        for corde in (-0.6, 0.6):
            s += 0.5 * amp * np.sin(2 * np.pi * fk * 2 ** (corde / 1200) * t + rng.uniform(0, 6.28)) * np.exp(-t / tau)
    marteau = filtre_fft(bruit(n, graine + 99), passe_bande(f * 3, 1.5)) * np.exp(-t / 0.006) * 0.15 * force
    s = (s + marteau) * np.minimum(1.0, t / 0.004)
    return filtre_fft(s, passe_bas(2600))


CLOCHE = [  # rapport, amplitude, durée relative (bourdon, fondamentale, tierce mineure, quinte, nominale…)
    (0.5, 0.55, 1.0), (1.0, 0.8, 0.6), (1.19, 0.5, 0.45), (1.5, 0.35, 0.35), (2.0, 0.6, 0.3),
    (2.51, 0.25, 0.2), (2.66, 0.2, 0.18), (3.01, 0.18, 0.15), (4.16, 0.12, 0.1), (5.43, 0.08, 0.07)]


def cloche(f, duree=8.0, force=1.0, graine=0, sombre=1.0):
    n = int(duree * TAUX)
    t = np.arange(n) / TAUX
    rng = np.random.default_rng(graine)
    s = np.zeros(n)
    for rapport, amp, rel in CLOCHE:
        fk = f * rapport
        if fk > 9000:
            continue
        d = duree * rel
        battement = 1 + 0.08 * np.sin(2 * np.pi * rng.uniform(0.3, 1.2) * t)
        s += amp * np.sin(2 * np.pi * fk * t + rng.uniform(0, 6.28)) * np.exp(-t / (d / 3)) * battement
    frappe = filtre_fft(bruit(n, graine + 5), passe_bande(f * 4, 2.0)) * np.exp(-t / 0.01) * 0.3
    s = (s + frappe) * np.minimum(1.0, t / 0.002) * force
    return filtre_fft(s, passe_bas(3500 / sombre))


VOYELLE_OH = [(450, 1.0, 90), (800, 0.6, 110), (2830, 0.12, 170)]
VOYELLE_AH = [(700, 1.0, 110), (1220, 0.55, 120), (2600, 0.15, 160)]


def choeur(f, duree, attaque=2.0, relache=2.5, voix=4, voyelle=VOYELLE_OH, graine=0, longueur=None):
    """Chœur très doux : timbre de voix par formants, voix désaccordées, souffle."""
    n = int(duree * TAUX)
    t = np.arange(n) / TAUX
    rng = np.random.default_rng(graine)
    s = np.zeros(n)
    for v in range(voix):
        fv = f * 2 ** (rng.uniform(-9, 9) / 1200)
        vib_f = rng.uniform(4.5, 5.5)
        if longueur:
            fv = periodique(fv, longueur)
            vib_f = periodique(vib_f, longueur)
        vibrato = 0.004 * np.sin(2 * np.pi * vib_f * t + rng.uniform(0, 6.28))
        phase_vib = 2 * np.pi * fv * np.cumsum(vibrato) / TAUX
        for k in range(1, int(4000 / fv) + 1):
            h = k * fv
            gain = sum(a * np.exp(-0.5 * ((h - fc) / bw) ** 2) for fc, a, bw in voyelle) + 0.02
            s += gain / np.sqrt(k) * np.sin(2 * np.pi * h * t + k * phase_vib + rng.uniform(0, 6.28))
    s /= voix
    souffle = filtre_fft(bruit(n, graine + 3), produit(passe_bande(voyelle[1][0], 1.5))) * 0.04
    s = s + souffle
    if longueur:
        return s
    return s * enveloppe(n, attaque, 1e9) * _relache(n, relache)


# ─── Mesures ─────────────────────────────────────────────────────────────────

def _ponderation_k(f):
    """Pondération K (BS.1770) approchée : coupe sous 40 Hz, +4 dB au-dessus de 2 kHz."""
    hp = 1 / np.sqrt(1 + (38 / np.maximum(f, 1)) ** 4)
    plateau = 1 + (10 ** (4 / 20) - 1) / (1 + (1500 / np.maximum(f, 1)) ** 2)
    return hp * plateau


def loudness(x):
    """Sonie intégrée approchée (LUFS), avec les deux portes de BS.1770."""
    x = np.atleast_2d(x)
    y = filtre_fft(x, _ponderation_k)
    bloc, pas = int(0.4 * TAUX), int(0.1 * TAUX)
    puissances = []
    for i in range(0, max(1, y.shape[-1] - bloc + 1), pas):
        puissances.append(np.sum(np.mean(y[:, i:i + bloc] ** 2, axis=1)))
    p = np.array(puissances) + 1e-20
    l = -0.691 + 10 * np.log10(p)
    p = p[l > -70]
    if len(p) == 0:
        return -99.0
    relatif = -0.691 + 10 * np.log10(np.mean(p)) - 10
    p = p[-0.691 + 10 * np.log10(p) > relatif]
    return float(-0.691 + 10 * np.log10(np.mean(p)))


def crete_db(x):
    return float(20 * np.log10(np.max(np.abs(x)) + 1e-12))


def couture_db(x):
    """Saut à la couture d'une boucle comparé aux plus grands pas ordinaires (99,9e centile), en dB.
    Négatif : la couture est plus douce que les pas ordinaires du son, donc inaudible."""
    x = np.atleast_2d(x)
    saut = np.max(np.abs(x[:, 0] - x[:, -1]))
    pas = np.percentile(np.abs(np.diff(x, axis=1)), 99.9) + 1e-12
    return float(20 * np.log10(saut / pas + 1e-12))


def normaliser(x, lufs_cible, crete_max=-3.0):
    x = np.atleast_2d(x).astype(np.float64)
    l = loudness(x)
    x = x * 10 ** ((lufs_cible - l) / 20)
    c = crete_db(x)
    if c > crete_max:
        x *= 10 ** ((crete_max - c) / 20)
    return x


# ─── Écriture ────────────────────────────────────────────────────────────────

def ecrire(dossier, nom, x, boucle=False, note=""):
    os.makedirs(dossier, exist_ok=True)
    x = np.atleast_2d(x)
    donnees = np.clip(np.round(x.T * 32767), -32768, 32767).astype("<i2")
    chemin = os.path.join(dossier, nom + ".wav")
    with wave.open(chemin, "wb") as f:
        f.setnchannels(x.shape[0])
        f.setsampwidth(2)
        f.setframerate(TAUX)
        f.writeframes(donnees.tobytes())
    ligne = {"nom": os.path.relpath(chemin, RACINE).replace("\\", "/"), "duree": x.shape[-1] / TAUX,
             "lufs": loudness(x), "crete": crete_db(x), "couture": couture_db(x) if boucle else None, "note": note}
    RAPPORT.append(ligne)
    print("  %-34s %5.1f s  %6.1f LUFS  crête %5.1f dB%s" % (ligne["nom"], ligne["duree"], ligne["lufs"], ligne["crete"],
          "  couture %+5.1f dB" % ligne["couture"] if boucle else ""))


# ─── Musique ─────────────────────────────────────────────────────────────────

L_LIT = 48.0  # longueur des lits de musique (boucle)


def _lfo(t, periodes, phase=0.0):
    return 0.5 - 0.5 * np.cos(2 * np.pi * periodes / L_LIT * t + phase)


def lit_ville():
    """Bourdon de cordes graves en ré, qui glisse lentement vers si bémol et revient (une fois par boucle)."""
    t = temps(L_LIT)
    champ_1 = [("D2", 1.0), ("A2", 0.7), ("D3", 0.45), ("F3", 0.25)]
    champ_2 = [("Bb1", 0.8), ("F2", 0.6), ("D3", 0.45), ("Bb2", 0.3)]
    melange = _lfo(t, 1, 0.0)  # 0 → 1 → 0 sur 48 s
    s = np.zeros((2, len(t)))
    for i, (nom, a) in enumerate(champ_1):
        c = cordes(midi(nom), L_LIT, voix=3, eclat=0.6, graine=10 + i, longueur=L_LIT)
        s += stereo(c * a * (1 - 0.85 * melange) * (0.75 + 0.25 * _lfo(t, 3, i)), pan=(-0.4 + 0.27 * i))
    for i, (nom, a) in enumerate(champ_2):
        c = cordes(midi(nom), L_LIT, voix=3, eclat=0.6, graine=20 + i, longueur=L_LIT)
        s += stereo(c * a * (0.85 * melange) * (0.75 + 0.25 * _lfo(t, 2, i)), pan=(0.4 - 0.27 * i))
    air = filtre_fft(bruit(len(t), 31), passe_bande(900, 2.5)) * (0.4 + 0.6 * _lfo(t, 4, 1.0))
    air2 = filtre_fft(bruit(len(t), 32), passe_bande(900, 2.5)) * (0.4 + 0.6 * _lfo(t, 4, 2.5))
    s += np.stack([air, air2]) * 0.05
    s = filtre_fft(s, passe_bas(1600))
    s = reverberer(s, reponse_de_salle(5.0, 1), mouille=0.45, boucle=True)
    return normaliser(s, -23.0)


def lit_titre():
    """Plus sombre : chœur fermé « oh » sur ré et la, bourdon profond, une ombre de mi bémol qui passe."""
    t = temps(L_LIT)
    s = np.zeros((2, len(t)))
    for i, (nom, a, pan) in enumerate([("D3", 0.8, -0.3), ("A3", 0.55, 0.3), ("D4", 0.25, 0.0)]):
        c = choeur(midi(nom), L_LIT, voix=4, graine=40 + i, longueur=L_LIT)
        s += stereo(c * a * (0.7 + 0.3 * _lfo(t, 2, i * 1.3)), pan)
    ombre = choeur(midi("Eb4"), L_LIT, voix=3, graine=45, longueur=L_LIT) * 0.22 * _lfo(t, 1, np.pi) ** 2
    s += stereo(ombre, 0.2)
    for i, (nom, a) in enumerate([("D2", 0.9), ("A1", 0.5)]):
        s += stereo(cordes(midi(nom), L_LIT, voix=3, eclat=0.4, graine=50 + i, longueur=L_LIT) * a * (0.8 + 0.2 * _lfo(t, 3, i)), 0.0)
    s = filtre_fft(s, passe_bas(1800))
    s = reverberer(s, reponse_de_salle(6.0, 2), mouille=0.5, boucle=True)
    return normaliser(s, -22.0)


def _phrase(evenements, duree, salle=5.0, mouille=0.45, lufs=-23.0, graine=0):
    """evenements : liste de (début, son mono, pan)."""
    s = np.zeros((2, int(duree * TAUX)))
    for debut, son, pan in evenements:
        poser(s, stereo(son, pan), debut)
    s = reverberer(s, reponse_de_salle(salle, 3 + graine), mouille=mouille)
    s = fondu_fin(s, 1.5)
    return normaliser(s, lufs)


def phrases():
    p = {}
    sc = [("A4", 0.0), ("F4", 1.7), ("D4", 3.5), ("E4", 6.2)]
    p["piano_1"] = _phrase([(d, piano(midi(n), 7, 0.7, i), -0.2 + 0.15 * i) for i, (n, d) in enumerate(sc)], 15, graine=1)
    sc = [("D5", 0.0), ("C5", 2.3), ("A4", 3.1), ("F4", 5.8), ("G4", 8.2)]
    p["piano_2"] = _phrase([(d, piano(midi(n), 7, 0.6, 10 + i), 0.25 - 0.1 * i) for i, (n, d) in enumerate(sc)], 17, graine=2)
    acc = [(["D4", "A4"], 0.0), (["C4", "G4"], 3.2), (["Bb3", "F4"], 6.4), (["A3"], 9.6)]
    ev = []
    for j, (notes, d) in enumerate(acc):
        for i, n in enumerate(notes):
            ev.append((d + 0.05 * i, piano(midi(n), 8, 0.55, 20 + j * 3 + i), -0.3 + 0.6 * i))
    p["piano_3"] = _phrase(ev, 19, graine=3)
    sc = [("F4", 0.0), ("E4", 2.0), ("D4", 2.9), ("A3", 6.5)]
    p["piano_4"] = _phrase([(d, piano(midi(n), 8, 0.5, 30 + i), 0.1) for i, (n, d) in enumerate(sc)], 16, graine=4)

    p["cordes_1"] = _phrase([(0.0, cordes(midi("D3"), 6.5, 2.0, 2.5, graine=60), -0.2),
                             (4.5, cordes(midi("F3"), 6.0, 2.0, 2.5, graine=61), 0.0),
                             (8.5, cordes(midi("E3"), 7.0, 2.0, 3.0, graine=62), 0.2)], 19, salle=6.0, graine=5)
    p["cordes_2"] = _phrase([(0.0, cordes(midi("A2"), 6.0, 2.5, 2.5, graine=63), 0.0),
                             (4.0, cordes(midi("Bb2"), 5.0, 2.0, 2.5, graine=64), 0.1),
                             (7.5, cordes(midi("A2"), 7.0, 2.0, 3.5, graine=65), -0.1)], 18, salle=6.0, graine=6)

    p["cloche_1"] = _phrase([(0.0, cloche(midi("D4"), 10, 0.8, 70, sombre=1.4), 0.3)], 14, salle=7.0, mouille=0.6, graine=7)
    p["cloche_2"] = _phrase([(0.0, cloche(midi("A3"), 9, 0.7, 71, sombre=1.4), -0.4),
                             (3.2, cloche(midi("D3"), 10, 0.8, 72, sombre=1.5), 0.2)], 16, salle=7.0, mouille=0.6, graine=8)
    clochettes = [(0.0, "A5"), (0.7, "F5"), (1.9, "D6"), (3.4, "E5")]
    p["clochettes"] = _phrase([(d, cloche(midi(n), 5, 0.35, 80 + i, sombre=1.0), -0.6 + 0.4 * i) for i, (d, n) in enumerate(clochettes)],
                              11, salle=6.0, mouille=0.65, lufs=-25.0, graine=9)

    p["choeur_1"] = _phrase([(0.0, choeur(midi(n), 11, 3.0, 4.0, graine=90 + i), -0.4 + 0.4 * i) for i, n in enumerate(["D3", "A3", "F4"])],
                            17, salle=6.0, mouille=0.55, graine=10)
    p["choeur_2"] = _phrase([(0.0, choeur(midi("A3"), 7, 2.5, 3.0, voyelle=VOYELLE_AH, graine=95), -0.2),
                             (4.5, choeur(midi("Bb3"), 4.5, 1.5, 2.0, voyelle=VOYELLE_AH, graine=96), 0.0),
                             (8.0, choeur(midi("A3"), 7, 1.5, 3.5, voyelle=VOYELLE_AH, graine=97), 0.2)], 18, salle=6.0, mouille=0.55, graine=11)
    return p


def motif_du_roi():
    """Le Roi : ré, fa, mi, mi bémol, ré — descente plaintive par demi-tons. Chœur + piano grave + glas."""
    notes = [("D4", 0.0, 2.2), ("F4", 1.9, 2.2), ("E4", 3.8, 2.0), ("Eb4", 5.5, 2.2), ("D4", 7.4, 4.5)]
    ev = []
    for i, (n, d, duree) in enumerate(notes):
        ev.append((d, choeur(midi(n), duree + 1.5, 0.6, 1.5, voix=5, graine=100 + i), -0.15 + 0.07 * i))
        ev.append((d, piano(midi(n) / 2, 6, 0.55, 110 + i), 0.0))
    ev.append((0.0, cordes(midi("D2"), 12.0, 1.5, 3.0, graine=120) * 0.7, 0.0))
    ev.append((7.4, cloche(midi("D3"), 9, 0.8, 121, sombre=1.5), 0.25))
    return _phrase(ev, 19, salle=6.5, mouille=0.5, lufs=-19.0, graine=12)


def motif_du_colosse():
    """Le Colosse : quintes graves qui montent (ré, la, ré, mi) aux cloches, chœur ouvert, grondement."""
    ev = []
    for i, (n, d) in enumerate([("D2", 0.0), ("A2", 1.3), ("D3", 2.6), ("E3", 4.1)]):
        ev.append((d, cloche(midi(n) * 2, 9, 0.9, 130 + i, sombre=1.6), -0.3 + 0.2 * i))
        ev.append((d, cordes(midi(n), 7.0 - d * 0.4, 0.4, 3.0, graine=135 + i) * 0.6, 0.0))
    ev.append((4.1, choeur(midi("A3"), 6.5, 1.0, 3.0, voyelle=VOYELLE_AH, voix=6, graine=140), -0.2))
    ev.append((4.1, choeur(midi("E4"), 6.5, 1.2, 3.0, voyelle=VOYELLE_AH, voix=6, graine=141), 0.2))
    t = temps(5.0)
    gronde = filtre_fft(bruit(len(t), 142), passe_bas(70, 3)) * enveloppe(len(t), 0.6, 1.4) * 3.0
    ev.append((0.0, gronde, 0.0))
    return _phrase(ev, 16, salle=7.0, mouille=0.5, lufs=-18.0, graine=13)


# ─── Ambiance ────────────────────────────────────────────────────────────────

L_VENT = 48.0
L_FLEUVE = 32.0


def vent():
    """Vent de lande (bandes de bruit qui respirent) + souffle surnaturel (sifflement grave et lent)."""
    t = temps(L_VENT)
    s = np.zeros((2, len(t)))
    for c in range(2):
        for j, (fc, larg, a, per) in enumerate([(220, 2.0, 1.0, 3), (520, 1.6, 0.6, 5), (1300, 1.4, 0.25, 7)]):
            b = filtre_fft(bruit(len(t), 200 + c * 10 + j), passe_bande(fc, larg))
            ph = 1.7 * j + 2.1 * c
            rafale = 0.35 + 0.65 * (0.5 - 0.5 * np.cos(2 * np.pi * per / L_VENT * t + ph)) ** 2
            s[c] += b * a * rafale
        # le souffle du royaume : une bande étroite qui gonfle deux fois par boucle
        sif = filtre_fft(bruit(len(t), 220 + c), passe_bande(340, 0.25))
        s[c] += sif * 0.5 * (0.5 - 0.5 * np.cos(2 * np.pi * 2 / L_VENT * t + 0.8 + c * 0.4)) ** 3
    return normaliser(s, -27.0)


def fleuve():
    """Le fleuve, loin : eau grave et continue, quelques clapotis (repliés sur la boucle)."""
    t = temps(L_FLEUVE)
    s = np.zeros((2, len(t)))
    for c in range(2):
        s[c] = filtre_fft(bruit(len(t), 300 + c), produit(passe_bas(900, 2), passe_bande(380, 3.0))) * (
            0.8 + 0.2 * np.sin(2 * np.pi * 3 / L_FLEUVE * t + c))
    rng = np.random.default_rng(310)
    for i in range(70):
        d = rng.uniform(0, L_FLEUVE)
        f = rng.uniform(250, 700)
        tt = temps(0.12)
        bulle = np.sin(2 * np.pi * f * tt * (1 + 2.5 * tt)) * np.exp(-tt / 0.03) * rng.uniform(0.15, 0.45)
        poser(s, stereo(bulle, rng.uniform(-0.8, 0.8)), d, boucle=True)
    s = filtre_fft(s, passe_bas(1400))
    s = reverberer(s, reponse_de_salle(2.0, 9), mouille=0.3, boucle=True)
    return normaliser(s, -29.0)


def evenements_d_ambiance():
    e = {}
    # craquement de pierre : éclats secs puis un frottement grave
    n = int(2.5 * TAUX)
    rng = np.random.default_rng(400)
    s = np.zeros(n)
    for i in range(9):
        d = int((0.05 + i * 0.07 + rng.uniform(0, 0.05)) * TAUX)
        k = int(0.03 * TAUX)
        s[d:d + k] += filtre_fft(bruit(k, 401 + i), passe_bande(rng.uniform(900, 2500), 1.5)) * np.exp(-np.arange(k) / (0.006 * TAUX)) * rng.uniform(0.4, 1.0)
    frot = filtre_fft(bruit(n, 410), passe_bande(160, 1.5)) * enveloppe(n, 0.1, 0.5) * 0.5
    e["craquement"] = _ambiance_evt(s + frot, 0.4, -29.0, 4.0)
    # grondement lointain : très grave, lent
    n = int(6.0 * TAUX)
    g = filtre_fft(bruit(n, 420), produit(passe_bas(80, 3), passe_bande(55, 2.0))) * enveloppe(n, 1.8, 1.6)
    e["grondement"] = _ambiance_evt(g, 0.0, -28.0, 3.0)
    # souffle du royaume : une expiration avec un timbre de voix
    n = int(5.0 * TAUX)
    tt = np.arange(n) / TAUX
    b = bruit(n, 430)
    souffle = sum(filtre_fft(b, passe_bande(fc, 0.5)) * a for fc, a in [(450, 1.0), (800, 0.6), (2600, 0.15)])
    souffle *= np.sin(np.pi * np.minimum(1, tt / 4.6)) ** 2
    e["souffle"] = _ambiance_evt(souffle, -0.5, -28.0, 4.0)
    # écho de cloche, très loin, presque tout en réverbération
    e["echo_cloche"] = _ambiance_evt(cloche(midi("G3"), 9, 0.6, 440, sombre=2.0), 0.6, -29.0, 8.0, mouille=0.8)
    # écho du Colosse : une plainte métallique qui glisse vers le bas (la pierre géante qui travaille)
    n = int(6.0 * TAUX)
    tt = np.arange(n) / TAUX
    f = 92 * (1 - 0.06 * tt / 6)
    plainte = sum(np.sin(2 * np.pi * np.cumsum(f * r) / TAUX) * a for r, a in [(1, 1.0), (2.76, 0.4), (5.4, 0.15)])
    plainte = plainte * enveloppe(n, 1.5, 1.8) * (1 + 0.3 * np.sin(2 * np.pi * 0.7 * tt))
    e["echo_colosse"] = _ambiance_evt(plainte, -0.7, -29.0, 6.0, mouille=0.7)
    return e


def _ambiance_evt(mono, pan, lufs, salle, mouille=0.5):
    s = reverberer(stereo(mono, pan), reponse_de_salle(salle, 11), mouille=mouille)
    return normaliser(fondu_fin(s, 0.8), lufs)


# ─── Bruitages ───────────────────────────────────────────────────────────────

def _effet(mono, pan=0.0, salle=1.2, mouille=0.25, crete=-6.0, lufs=-20.0):
    s = reverberer(stereo(mono, pan), reponse_de_salle(salle, 21), mouille=mouille)
    s = fondu_fin(s, 0.15)
    return normaliser(s, lufs, crete)


def bruitages():
    e = {}
    # sélection : une dalle qu'on effleure (frottement court + petit choc sourd)
    n = int(0.3 * TAUX)
    tt = np.arange(n) / TAUX
    frot = filtre_fft(bruit(n, 500), passe_bande(1100, 1.2)) * enveloppe(n, 0.01, 0.05)
    choc = np.sin(2 * np.pi * 140 * tt) * np.exp(-tt / 0.03)
    e["selection"] = _effet(frot * 0.6 + choc * 0.8, lufs=-24.0)
    # sélection d'un service : la même, avec une lueur (deux partiels de verre)
    lueur = sum(np.sin(2 * np.pi * f * tt) * a for f, a in [(1175, 0.25), (1760, 0.12)]) * enveloppe(n, 0.005, 0.12)
    e["selection_service"] = _effet(frot * 0.5 + choc * 0.7 + lueur, salle=1.6, mouille=0.35, lufs=-24.0)
    # fenêtres : un souffle qui s'ouvre (monte) ou se referme (descend)
    for nom, (f0, f1, d) in {"fenetre_ouvre": (300, 1300, 0.45), "fenetre_ferme": (1100, 280, 0.35)}.items():
        n = int(d * TAUX)
        tt = np.arange(n) / TAUX
        b = bruit(n, 510)
        blocs = 12
        sortie = np.zeros(n)
        for k in range(blocs):
            fc = f0 * (f1 / f0) ** (k / (blocs - 1))
            fen = np.exp(-0.5 * ((tt - d * k / (blocs - 1)) / (d / blocs)) ** 2)
            sortie += filtre_fft(b, passe_bande(fc, 1.0)) * fen
        sortie *= np.sin(np.pi * tt / d) ** 1.5
        ton = np.sin(2 * np.pi * (220 if "ouvre" in nom else 196) * tt) * np.sin(np.pi * tt / d) * 0.15
        e[nom] = _effet(sortie + ton, salle=1.4, mouille=0.3, lufs=-27.0)
    # curseur : un minuscule tintement de verre
    n = int(0.09 * TAUX)
    tt = np.arange(n) / TAUX
    e["curseur"] = _effet(sum(np.sin(2 * np.pi * f * tt) * a for f, a in [(2093, 1.0), (3140, 0.3)]) * np.exp(-tt / 0.018),
                          salle=0.6, mouille=0.15, lufs=-30.0)
    # nouvelle année : une cloche grave, loin, et une rafale
    n = int(7.0 * TAUX)
    rafale = filtre_fft(bruit(n, 520), passe_bande(400, 2.0)) * enveloppe(n, 1.2, 1.5) * 0.25
    e["nouvel_an"] = _effet(cloche(midi("D3"), 7, 0.9, 521, sombre=1.4) + rafale, salle=5.0, mouille=0.5, crete=-3.0, lufs=-19.0)
    # décret tenu : le sceau (choc de cire sourd) puis une quinte ouverte qui s'éclaire
    n = int(4.0 * TAUX)
    tt = np.arange(n) / TAUX
    sceau = (np.sin(2 * np.pi * 95 * tt) * np.exp(-tt / 0.06) + filtre_fft(bruit(n, 530), passe_bas(600)) * np.exp(-tt / 0.02) * 0.5)
    quinte = np.zeros(n)
    for i, nm in enumerate(["D4", "A4", "D5"]):
        inserer(quinte, cloche(midi(nm), 3.6, 0.45, 531 + i), 0.25 + i * 0.12)
    e["decret_tenu"] = _effet(sceau + quinte, salle=3.0, mouille=0.4, crete=-3.0, lufs=-18.0)
    # décret raté : glas (ré et mi bémol frappés ensemble, ils grincent)
    e["decret_rate"] = _effet(cloche(midi("D3"), 6, 0.8, 540, sombre=1.5) + cloche(midi("Eb3"), 6, 0.6, 541, sombre=1.5),
                              salle=4.0, mouille=0.45, crete=-3.0, lufs=-18.0)
    # sacrifice : des pièces qui tombent dans le vide (tintements de plus en plus loin)
    n = int(2.2 * TAUX)
    s = np.zeros(n)
    rng = np.random.default_rng(550)
    for i in range(9):
        d = int((0.03 + i * 0.11 + rng.uniform(0, 0.04)) * TAUX)
        k = int(0.25 * TAUX)
        tt = np.arange(k) / TAUX
        f = rng.uniform(2600, 3600) * (1 - 0.03 * i)
        clink = sum(np.sin(2 * np.pi * f * r * tt) * a for r, a in [(1, 1.0), (1.47, 0.5), (2.09, 0.3)]) * np.exp(-tt / 0.05)
        s[d:d + k] += clink[:max(0, min(k, n - d))] * (0.9 ** i)
    s = filtre_fft(s, passe_bas(5000))
    e["sacrifice"] = _effet(s, salle=3.5, mouille=0.55, lufs=-24.0)
    # contrôle du Roi : deux coups de bâton sur la pierre, puis un murmure
    n = int(1.8 * TAUX)
    tt = np.arange(n) / TAUX
    coups = np.zeros(n)
    for d in (0.0, 0.42):
        i = int(d * TAUX)
        k = n - i
        t2 = np.arange(k) / TAUX
        coups[i:] += (np.sin(2 * np.pi * 120 * t2) * np.exp(-t2 / 0.05) + filtre_fft(bruit(k, 560 + i), passe_bande(700, 1.5)) * np.exp(-t2 / 0.012) * 0.6)
    murmure = filtre_fft(bruit(n, 565), passe_bande(1800, 1.5)) * np.clip((tt - 0.7) / 0.3, 0, 1) * np.exp(-np.maximum(0, tt - 1.0) / 0.25) * 0.25
    e["controle"] = _effet(coups + murmure, salle=2.5, mouille=0.35, crete=-5.0, lufs=-23.0)
    # palier : un chœur qui s'élève sur une quinte, une cloche claire
    n = int(4.5 * TAUX)
    ch = choeur(midi("D4"), 4.5, 1.2, 2.0, voix=5, voyelle=VOYELLE_AH, graine=570) + choeur(midi("A4"), 4.5, 1.6, 2.0, voix=5, voyelle=VOYELLE_AH, graine=571)
    bel = inserer(np.zeros(len(ch)), cloche(midi("D5"), 3.5, 0.5, 572), 1.0)
    e["palier"] = _effet(ch * 0.7 + bel, salle=4.5, mouille=0.5, crete=-3.0, lufs=-19.0)
    # repos / réveil : la lueur qui baisse (souffle qui descend) ou remonte
    for nom, (f0, f1) in {"repos": (660, 330), "reveil": (330, 660)}.items():
        n = int(0.9 * TAUX)
        tt = np.arange(n) / TAUX
        f = f0 * (f1 / f0) ** (tt / 0.9)
        ton = np.sin(2 * np.pi * np.cumsum(f) / TAUX) * np.sin(np.pi * tt / 0.9) ** 2 * 0.5
        souffle = filtre_fft(bruit(n, 580), passe_bande((f0 + f1) / 1.5, 1.5)) * np.sin(np.pi * tt / 0.9) ** 2 * 0.4
        e[nom] = _effet(ton + souffle, salle=1.8, mouille=0.4, lufs=-26.0)
    return e


# ─── Programme ───────────────────────────────────────────────────────────────

def mesurer_les_existants():
    global TAUX
    print("Bruitages existants (G5, gardés) :")
    for nom in sorted(os.listdir(RACINE)):
        if nom.endswith(".wav"):
            with wave.open(os.path.join(RACINE, nom)) as f:
                n, c, w, taux = f.getnframes(), f.getnchannels(), f.getsampwidth(), f.getframerate()
                brut = np.frombuffer(f.readframes(n), dtype="<i2" if w == 2 else np.int32).astype(np.float64) / (32768 if w == 2 else 2 ** 31)
            x = brut.reshape(-1, c).T
            ancien, TAUX = TAUX, taux
            print("  %-22s %5.1f s  %6.1f LUFS  crête %5.1f dB  (%d Hz, %d canal)" % (nom, n / taux, loudness(x), crete_db(x), taux, c))
            TAUX = ancien


def main():
    if "--mesurer" in sys.argv:
        mesurer_les_existants()
        return
    print("Musique :")
    ecrire(DOSSIER_MUSIQUE, "lit_ville", lit_ville(), boucle=True)
    ecrire(DOSSIER_MUSIQUE, "lit_titre", lit_titre(), boucle=True)
    for nom, s in phrases().items():
        ecrire(DOSSIER_MUSIQUE, "phrase_" + nom, s)
    ecrire(DOSSIER_MUSIQUE, "motif_roi", motif_du_roi())
    ecrire(DOSSIER_MUSIQUE, "motif_colosse", motif_du_colosse())
    print("Ambiance :")
    ecrire(DOSSIER_AMBIANCE, "vent", vent(), boucle=True)
    ecrire(DOSSIER_AMBIANCE, "fleuve", fleuve(), boucle=True)
    for nom, s in evenements_d_ambiance().items():
        ecrire(DOSSIER_AMBIANCE, "evt_" + nom, s)
    print("Bruitages :")
    for nom, s in bruitages().items():
        ecrire(DOSSIER_EFFETS, nom, s)


if __name__ == "__main__":
    main()
