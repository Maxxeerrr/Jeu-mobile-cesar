# Textes envoyés à Scenario pour la mission « palais signatures » (fin de l'étape 3, 15 novembre 2026).
# Base : le texte commun de la mission de nuit (../mission_nuit/prompts.py), dont on change seulement la taille :
# un palais signature remplit toute sa case (au lieu d'une « petite » maison) et n'est pas une tour.
import os, sys, json
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "mission_nuit"))
import prompts as nuit

COMMUN = nuit.COMMUN.replace(
    "ONE small building that fits entirely inside ONE isometric diamond tile, compact footprint",
    "ONE monumental building that fits entirely inside ONE isometric diamond tile, its footprint fills the whole tile")

PALAIS = {
 "os": "The building: the signature palace of the Ossuary quarter, its emblematic monument, NOT a tower: a broad, imposing, "
   "ancient funerary hall under a great barrel vault framed by enormous curved bone ribs arching over the roof like the skeleton "
   "of a giant beast, a monumental rounded arched portal on the front facade, a rounded apse at the back, a row of smaller ribbed "
   "arches along the side, a low ribbed dome crowning the centre. Massive, wide, venerable silhouette shaped like a ribbed hump.",
 "ardoise": "The building: the signature palace of the Slate-and-Iron quarter, its emblematic monument, NOT a single tower: a "
   "soaring gothic cathedral-palace of dark slate, one very tall central needle spire flanked by a cluster of four lower pointed "
   "spires and steep gables, black wrought-iron flying buttresses and iron crown-work, iron finials on every point, narrow pointed "
   "lancet openings. Very tall, jagged, austere silhouette like a crown of black needles, the tallest building of the city.",
 "cuivre": "The building: the signature palace of the Verdigris quarter, its emblematic monument, NOT a tower: a monumental domed "
   "palace, a large central dome of oxidized verdigris copper on a high drum ringed with round oculus openings, four smaller copper "
   "domes at the corners, one large round rose window on the front facade, patinated green copper with pale streaks and drips, "
   "curved copper cornices. Broad, rounded, stepped silhouette like a cluster of domes, majestic and patinated.",
 "roc": "The building: the signature palace of the Rock-cut quarter, its emblematic monument, NOT a tower: a colossal palace carved "
   "into a single huge outcrop of rough dark grey-green rock, a heavy sculpted rock mass with a monumental trapezoid gate deeply cut "
   "into the front face between two carved square pillars, terraces and stepped levels chiselled into the stone, and two sharp "
   "natural rock needles rising from the top, one much taller than the other. Massive wide base, unmistakable silhouette of a carved "
   "mountain with twin spikes.",
}

RUINE_ROC = ("Isometric game sprite for a city-builder, true isometric 2:1 angle, ONE small ruin that fits entirely inside ONE "
  "isometric diamond tile, no ground, no base slab, no scenery, no text, no people, isolated on transparent background. Linocut print "
  "style, bold dark ink outlines, flat limited colors, visible carved hatching texture, slightly imperfect hand-printed look. "
  "Light from the upper left. No skulls, no runes, no faces, no cast shadow on the ground. Stone is cold desaturated grey-green "
  "(sage grey, never beige, never yellow). Abandoned for centuries: NO light at all, every opening is dark and empty, a little "
  "pale moss in the cracks. Style of the Rock-cut quarter: architecture carved directly into rough monolithic blocks of dark "
  "grey-green rock, carved frames, square and trapezoid doorways, stepped chiselled tops, no roof tiles. ")
RUINES = {
 "ruine_roc_1": RUINE_ROC + "The ruin: the broken front of an old rock-cut dwelling, a split monolithic block with a dark "
   "trapezoid doorway still standing, its stepped top collapsed into a heap of cut stone blocks on one side. Low and wide.",
 "ruine_roc_2": RUINE_ROC + "The ruin: a half-eroded rock needle that was once carved into a dwelling, a cracked leaning "
   "pinnacle of rock with two dark square window holes and a few carved steps at its foot, fallen blocks around. Low, worn.",
}

def texte(famille):
    return COMMUN.format(fen="3 or 4") + " " + nuit.FAMILLES[famille] + " " + PALAIS[famille]

if __name__ == "__main__":
    json.dump({**{f + "_signature": texte(f) for f in PALAIS}, **RUINES},
              open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "lot.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=0)
    print(texte("roc"))
