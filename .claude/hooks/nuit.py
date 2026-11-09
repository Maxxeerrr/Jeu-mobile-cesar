#!/usr/bin/env python3
"""Verrou de durée de la nuit 3 (utilisé par .claude/settings.json).

Deux usages :
  python .claude/hooks/nuit.py debut   -> événement « UserPromptSubmit » : note l'heure de départ
                                           quand le message contient « SESSION_NUIT_3 ».
  python .claude/hooks/nuit.py fin     -> événement « Stop » : refuse que Claude Code s'arrête
                                           tant que 6 h 30 ne se sont pas écoulées, sauf sortie anticipée (après 5 h) si
                                           JOURNAL_NUIT_3.md contient une ligne « PEAUFINAGE ÉPUISÉ ».

Sortie de secours pour Max : créer le fichier vide .claude/nuit_stop.txt
(ou supprimer .claude/nuit_debut.txt) : le verrou s'ouvre aussitôt.
Aucun accès au réseau, rien d'autre que de petits fichiers dans .claude/.
"""
import json
import sys
import time
from datetime import datetime
from pathlib import Path

DOSSIER = Path(__file__).resolve().parent.parent          # .claude/
DEBUT = DOSSIER / "nuit_debut.txt"
STOP = DOSSIER / "nuit_stop.txt"
COMPTEUR = DOSSIER / "nuit_blocages.txt"
JOURNAL = DOSSIER / "nuit_verrou.log"
MARQUE = "SESSION_NUIT_3"
DUREE_MINIMALE = 6 * 3600 + 30 * 60      # 6 h 30, les 30 dernières minutes sont la phase finale
DUREE_ANTICIPEE = 5 * 3600               # sortie anticipée possible à partir de 5 h, avec preuve dans le journal
JOURNAL_NUIT = DOSSIER.parent / "JOURNAL_NUIT_3.md"
ATTESTATION = "PEAUFINAGE ÉPUISÉ"
BLOCAGES_MAX = 600                       # sécurité contre une boucle folle

RONDE = [
    "Interface : passe tous les écrans à 400 % sur une capture. Alignements au pixel, espacements irréguliers, "
    "texte collé au bord, icône mal centrée optiquement, liseré qui ne se raccorde pas.",
    "Résolutions : relance les captures en 1280x720, 1366x768, 1600x900, 1920x1080 et 2560x1440, fenêtre "
    "redimensionnée à la souris. Corrige tout ce qui déborde, se chevauche ou devient illisible.",
    "Bâtiments : pour chacun des 22 bâtiments, vérifie pose, survol, sélection, ruine, feu, crue, et son socle "
    "coloré. Une anomalie = un correctif = un commit.",
    "Couleurs : cherche dans game/ toute couleur écrite en dur hors des constantes de Affichage ; ramène-la à "
    "la palette. Vérifie le contraste texte / fond (lisibilité) de chaque texte de l'interface.",
    "Mouvements : flammes, fumées, âmes, barques, chiffres flottants. Cherche les saccades, les départs "
    "synchronisés, les éléments qui traversent un bâtiment, les pics de temps par image (outils/mesure_perf.gd).",
    "Menus : menu principal, pause, options, crédits, confirmation. Teste clavier (Entrée, Échap, focus visible) et "
    "souris, aux bords des boutons, avec et sans sauvegarde. Transitions et fondus : durée et cohérence.",
    "Textes : relis chaque texte affiché (fautes, accords, mots de Rome oubliés, termes absents de THEME_MORTS.md, "
    "mots coupés ou trop longs). Corrige les textes affichés seulement.",
    "Sons : niveaux relatifs (aucun son plus fort que les autres), clics, pose, démolition, alerte, ambiance en "
    "boucle sans coupure audible ; volume des options effectivement appliqué.",
    "Ambiance : refais l'image avant / après, décris-la comme un inconnu ; pousse plus fort ce qui change le moins "
    "(étalonnage, lumière, brume, cycle).",
    "Tests et robustesse : ajoute les tests manquants pour le code écrit cette nuit, lance outils/endurance.gd, "
    "outils/verifier_sauvegarde.gd, outils/simuler_partie.gd (résultat identique) ; cherche les cas limites "
    "(carte pleine, partie vide, sauvegarde absente ou abîmée, clic sur le bord d'un panneau).",
    "Revue de code : relis ton propre diff (git diff base..HEAD) avec un œil neuf ou un agent de relecture ; "
    "simplifie, supprime le code mort, commente en français simple ce qui est obscur.",
    "Documentation : STYLE.md (section refonte), README.md, REPRISE.md, ROADMAP.md, CREDITS.md, TODO.md, "
    "JOURNAL_NUIT_3.md à jour, captures avant / après dans docs/refonte/.",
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
    # Le départ n'est noté que pour le vrai message de lancement (« ... SESSION_NUIT_3 ... exécute ... »),
    # pour qu'une simple question sur le fichier ne déclenche pas le compte à rebours.
    if MARQUE in prompt and "exécute" in prompt.lower().replace("execute", "exécute"):
        ancien = DEBUT.exists() and (time.time() - DEBUT.stat().st_mtime) < 12 * 3600
        if not ancien:
            DEBUT.write_text(str(time.time()), encoding="utf-8")
            for f in (STOP, COMPTEUR):
                if f.exists():
                    f.unlink()
            ecrire_journal("Début de la nuit enregistré par le verrou.")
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
        f"LA NUIT N'EST PAS FINIE. Il s'est écoulé {h} h {m:02d} depuis ton début ; tu dois travailler encore "
        f"{rh} h {rm:02d} avant le droit de conclure (règle stricte de SESSION_NUIT_3.md, Max l'exige : "
        f"7 h de travail, que tout soit fini ou non). Une conclusion maintenant est une faute. "
        f"Écris dans JOURNAL_NUIT_3.md : « Tentation de conclure à T+{h} h {m:02d} : refusée ». "
        f"Puis continue à peaufiner, mais de façon UTILE : choisis le défaut qu'un joueur verrait le plus "
        f"(menu, interface, ce qu'on voit tout le temps), prouve-le par une capture avant / après, un défaut = un "
        f"changement = un commit, annule si la grille ou les tests baissent. Pas de changement invisible. "
        f"Si tu n'en trouves plus, passe à un chantier de profondeur (variantes, animations, sensation de jeu, ambiance). "
        f"Sujet de la ronde pour cette reprise (n° {n + 1}) : {sujet} "
        f"Si, après 5 h, tu as vraiment tout épuisé, la sortie existe : une ligne « {ATTESTATION} » + preuves dans JOURNAL_NUIT_3.md. Quand ce sujet est épuisé, enchaîne sur le suivant de la « ronde des détails » (SESSION_NUIT_3.md, §4). "
        f"Relance `date` avant de reprendre."
    )
    ecrire_journal(f"Fin refusée (n° {n + 1}) à {h} h {m:02d}.")
    sys.stdout.write(json.dumps({"decision": "block", "reason": message}))
    return 0


if __name__ == "__main__":
    mode = sys.argv[1] if len(sys.argv) > 1 else ""
    sys.exit(debut() if mode == "debut" else fin() if mode == "fin" else 0)
