"""Aperçu du mélange (mission audio) : simule quelques minutes de jeu comme le fait Godot
(lit de musique, phrases au hasard avec silences, vent, fleuve, événements rares, quelques
bruitages) avec les volumes par défaut des Options, mesure la sonie et les crêtes, et écrit
un fichier à écouter. Outil de développement ; n'entre pas dans le jeu.

Utilisation (depuis godot/) : python outils/apercu_audio.py [titre|ville] [minutes]
"""
import os, sys, wave
import numpy as np
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import creer_audio as ca

SONS = ca.RACINE
def lire(chemin):
    with wave.open(os.path.join(SONS, chemin)) as f:
        c, n, sr = f.getnchannels(), f.getnframes(), f.getframerate()
        x = np.frombuffer(f.readframes(n), "<i2").astype(np.float64).reshape(-1, c).T / 32768
    if sr != ca.TAUX:  # bruitages G5 en 48 ou 22 kHz : rééchantillonnage simple
        m = int(x.shape[1] * ca.TAUX / sr)
        x = np.stack([np.interp(np.linspace(0, x.shape[1] - 1, m), np.arange(x.shape[1]), x[k]) for k in range(c)])
    return np.vstack([x, x]) if c == 1 else x

def db(v): return 10 ** (v / 20)
def lin_slider(v): return v  # Reglages.en_decibels : linear_to_db(v)

theme = sys.argv[1] if len(sys.argv) > 1 else "ville"
minutes = float(sys.argv[2]) if len(sys.argv) > 2 else 3.0
L = int(minutes * 60 * ca.TAUX)
rng = np.random.default_rng(7)
general, musique, effets, ambiance = 0.8, 0.7, 1.0, 0.7   # Reglages par défaut
mix = np.zeros((2, L))
def poser(son, t, gain):
    i = int(t * ca.TAUX); k = min(son.shape[1], L - i)
    if k > 0: mix[:, i:i + k] += son[:, :k] * gain

lit = lire(f"musique/lit_{theme}.wav")
for d in range(0, L, lit.shape[1]):
    poser(lit, d / ca.TAUX, musique)
phrases = {"titre": ["choeur_1", "choeur_2", "cloche_1", "cordes_2", "piano_4"],
           "ville": ["piano_1", "piano_2", "piano_3", "piano_4", "cordes_1", "cordes_2", "cloche_1", "cloche_2", "clochettes", "choeur_1", "choeur_2"]}[theme]
t, recentes = (2.5 if theme == "titre" else 6.0), []
if theme == "titre":
    m = lire("musique/motif_roi.wav"); poser(m, t, musique); t += m.shape[1] / ca.TAUX + 5
while t < L / ca.TAUX:
    choix = [p for p in phrases if p not in recentes] or phrases
    p = choix[rng.integers(len(choix))]; recentes = (recentes + [p])[-3:]
    s = lire(f"musique/phrase_{p}.wav"); poser(s, t, musique * db(rng.uniform(-3, 0)))
    t += s.shape[1] / ca.TAUX + rng.uniform(10, 32)
for nom, g in (("vent", 0.0), ("fleuve", -4.0)):
    n = lire(f"ambiance/{nom}.wav")
    for d in range(0, L, n.shape[1]): poser(n, d / ca.TAUX, ambiance * db(g))
t = rng.uniform(10, 20); dernier = ""
while t < L / ca.TAUX:
    e = rng.choice([x for x in ["craquement", "grondement", "souffle", "echo_cloche", "echo_colosse"] if x != dernier]); dernier = e
    s = lire(f"ambiance/evt_{e}.wav"); poser(s, t, ambiance * db(-rng.uniform(0, 4))); t += s.shape[1] / ca.TAUX + rng.uniform(20, 50)
if theme == "ville":
    for t, nom in [(20, "selection_service"), (24, "pose"), (25.5, "pose"), (40, "evolution"), (61, "fenetre_ouvre"), (64, "fenetre_ferme"),
                   (90, "nouvel_an"), (100, "decret_tenu"), (125, "sacrifice"), (150, "selection")]:
        if t < L / ca.TAUX: poser(lire(nom + ".wav"), t, effets * db(-6))
    m = lire("musique/motif_colosse.wav")
    if 160 < L / ca.TAUX: poser(m, 160, musique)
mix *= general
# limiteur du bus maître (plafond -1 dB) : on compte seulement ce qu'il aurait à rattraper
crete = ca.crete_db(mix)
print(f"{theme} : {minutes:.0f} min  sonie {ca.loudness(mix):.1f} LUFS  crête {crete:.1f} dB  (limiteur {'actif' if crete > -1 else 'au repos'})")
ca.TAUX = ca.TAUX
sortie = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "audio_apercu", f"apercu_{theme}.wav")
x = np.clip(mix, -0.999, 0.999)
with wave.open(sortie, "wb") as f:
    f.setnchannels(2); f.setsampwidth(2); f.setframerate(ca.TAUX); f.writeframes((x.T * 32767).astype("<i2").tobytes())
print("écrit :", os.path.normpath(sortie))
