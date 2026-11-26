#!/usr/bin/env python3
"""Verrou de durée de la session « jouable » (utilisé par .claude/settings.json).

Deux usages :
  python .claude/hooks/nuit.py debut   -> événement « UserPromptSubmit » : note l'heure de départ
                                           quand le message contient « SESSION_JOUABLE » et « exécute ».
  python .claude/hooks/nuit.py fin     -> événement « Stop » : refuse que Claude Code s'arrête
                                           tant que 6 h 30 ne se sont pas écoulées, sauf sortie anticipée (après 5 h) si
                                           JOURNAL_JOUABLE.md contient une ligne « PEAUFINAGE ÉPUISÉ ».

Sortie de secours pour Max : créer le fichier vide .claude/jouable_stop.txt
(ou supprimer .claude/jouable_debut.txt) : le verrou s'ouvre aussitôt.
Aucun accès au réseau, rien d'autre que de petits fichiers dans .claude/.
"""
import json
import sys
import time
from datetime import datetime
from pathlib import Path

DOSSIER = Path(__file__).resolve().parent.parent          # .claude/
DEBUT = DOSSIER / "jouable_debut.txt"
STOP = DOSSIER / "jouable_stop.txt"
COMPTEUR = DOSSIER / "jouable_blocages.txt"
JOURNAL = DOSSIER / "jouable_verrou.log"
MARQUE = "SESSION_JOUABLE"
DUREE_MINIMALE = 6 * 3600 + 30 * 60      # 6 h 30, les 30 dernières minutes sont la phase finale
DUREE_ANTICIPEE = 5 * 3600               # sortie anticipée possible à partir de 5 h, avec preuve dans le journal
JOURNAL_NUIT = DOSSIER.parent / "JOURNAL_JOUABLE.md"
ATTESTATION = "PEAUFINAGE ÉPUISÉ"
BLOCAGES_MAX = 600                       # sécurité contre une boucle folle

RONDE = [
    "Mesure : relance le joueur expert, le lent, le moyen et « sans décrets » (outils/simuler_partie_prudente.gd, "
    "6 parties chacun). Compare au tableau de SESSION_JOUABLE.md §0.2 et à la grille du §5. Écris l'écart dans le journal.",
    "Premières minutes : refais les captures des 60 premières secondes d'une vraie partie (outils/capture_test_5s.gd). "
    "Qu'est-ce qui est vide, flou, trop long, trop écrit ? Corrige le plus faible.",
    "Lisibilité : pour chaque mécanique nouvelle (quartiers illuminés, caprices, difficulté, objectifs), un joueur qui n'a "
    "rien lu comprend-il ce qui se passe, par le texte, la couleur, le son ou le mouvement ?",
    "Débutant : rejoue le joueur lent sur 3 cartes à numéro différentes. Où s'effondre-t-il ? Pourquoi ? Traite la cause.",
    "Textes : relis chaque texte affiché (fautes, accords, mots de Rome oubliés, termes absents de THEME_MORTS.md, mots "
    "trop longs, vocabulaire simple). Chaque terme du HUD a-t-il son infobulle ?",
    "Résolutions : 1280x720, 1366x768, 1920x1080, 2560x1440. Corrige tout ce qui déborde, se chevauche ou devient illisible.",
    "Mouvements et perf : saccades, pics de temps par image (outils/mesure_perf.gd), carte pleine. Cible : image médiane "
    "<= 4 ms, figeage par action <= 30 ms, simulation identique.",
    "Menus et clavier : choix de difficulté, menu principal, pause, options, écran de fin. Entrée, Échap, focus visible, "
    "avec et sans sauvegarde.",
    "Sons : niveaux relatifs, clics, pose, alerte, ambiance en boucle sans coupure audible.",
    "Robustesse : carte pleine, partie vide, sauvegarde absente ou abîmée, ancienne sauvegarde, clic au bord d'un panneau ; "
    "outils/endurance.gd et outils/verifier_sauvegarde.gd ; tests des cas limites.",
    "Revue de code : relis ton propre diff (git diff termes-simples..jouable) avec un oeil neuf ou un agent de relecture ; "
    "supprime le code mort, commente en français simple ce qui est obscur.",
    "Documentation : REGLES.md section 21 (avant, après, mesure, à relire), README.md, REPRISE.md, ROADMAP.md, CREDITS.md, "
    "TODO.md, docs/VOCABULAIRE.md, JOURNAL_JOUABLE.md à jour, captures avant / après dans docs/jouable/.",
]


def lire_entree() -> dict:
    try:
        return json.loads(sys.stdin.read() or "{}")
    except Exception:
        return {}


def ecrire_journal(texte: str) -> None:
    try:
        with JOURNAL.open("a", encoding="utf-8") as f:
            f.write(f"{datetime.now().isoformat(timespec='seconds')}  {texte}\n")
    except Exception:
        pass


def debut() -> int:
    entree = lire_entree()
    prompt = str(entree.get("prompt", ""))
    # Le départ n'est noté que pour le vrai message de lancement (« ... SESSION_JOUABLE ... exécute ... »),
    # pour qu'une simple question sur le fichier ne déclenche pas le compte à rebours.
    if MARQUE in prompt and "exécute" in prompt.lower().replace("execute", "exécute"):
        ancien = DEBUT.exists() and (time.time() - DEBUT.stat().st_mtime) < 12 * 3600
        if not ancien:
            DEBUT.write_text(str(time.time()), encoding="utf-8")
            for f in (STOP, COMPTEUR):
                if f.exists():
                    f.unlink()
            ecrire_journal("Début de la session enregistré par le verrou.")
    return 0


def fin() -> int:
    if STOP.exists() or not DEBUT.exists():
        return 0
    try:
        depart = float(DEBUT.read_text(encoding="utf-8").strip())
    except Exception:
        return 0
    ecoule = time.time() - depart
    if ecoule >= DUREE_MINIMALE:
        ecrire_journal(f"Fin autorisée à {ecoule / 3600:.2f} h.")
        return 0

    if ecoule >= DUREE_ANTICIPEE:
        try:
            texte = JOURNAL_NUIT.read_text(encoding="utf-8")
        except Exception:
            texte = ""
        # La ligne doit commencer par l'attestation (pas une simple mention dans une phrase)
        if any(l.strip().lstrip("#*- ").startswith(ATTESTATION) for l in texte.splitlines()):
            ecrire_journal(f"Fin anticipée autorisée à {ecoule / 3600:.2f} h (peaufinage épuisé attesté).")
            return 0

    try:
        n = int(COMPTEUR.read_text(encoding="utf-8").strip())
    except Exception:
        n = 0
    if n >= BLOCAGES_MAX:
        ecrire_journal("Trop de refus : le verrou s'ouvre par sécurité.")
        return 0
    COMPTEUR.write_text(str(n + 1), encoding="utf-8")

    h, m = int(ecoule // 3600), int(ecoule % 3600 // 60)
    reste = DUREE_MINIMALE - ecoule
    rh, rm = int(reste // 3600), int(reste % 3600 // 60)
    sujet = RONDE[n % len(RONDE)]
    message = (
        f"LA SESSION N'EST PAS FINIE. Il s'est écoulé {h} h {m:02d} depuis ton début ; tu dois travailler encore "
        f"{rh} h {rm:02d} avant le droit de conclure (règle stricte de SESSION_JOUABLE.md, Max l'exige : "
        f"7 h de travail, que tout soit fini ou non). Une conclusion maintenant est une faute. "
        f"Écris dans JOURNAL_JOUABLE.md : « Tentation de conclure à T+{h} h {m:02d} : refusée ». "
        f"Puis continue à peaufiner, mais de façon UTILE : choisis le défaut qu'un joueur ressentirait le plus "
        f"(l'argent qui ne compte pas, un début vide, un terme obscur, une habitation qu'on ne comprend pas), prouve-le par une mesure ou une capture avant / après, un défaut = un "
        f"changement = un commit, annule si la grille ou les tests baissent. Pas de changement invisible. "
        f"Si tu n'en trouves plus, passe à un chantier de profondeur (équilibre, lisibilité, sensation de jeu, ambiance). "
        f"Sujet de la ronde pour cette reprise (n° {n + 1}) : {sujet} "
        f"Si, après 5 h, tu as vraiment tout épuisé, la sortie existe : une ligne « {ATTESTATION} » + preuves dans JOURNAL_JOUABLE.md. Quand ce sujet est épuisé, enchaîne sur le suivant de la « ronde des détails » (SESSION_JOUABLE.md, §8). "
        f"Relance `date` avant de reprendre."
    )
    ecrire_journal(f"Fin refusée (n° {n + 1}) à {h} h {m:02d}.")
    sys.stdout.write(json.dumps({"decision": "block", "reason": message}))
    return 0


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else ""
    sys.exit(debut() if mode == "debut" else fin() if mode == "fin" else 0)
