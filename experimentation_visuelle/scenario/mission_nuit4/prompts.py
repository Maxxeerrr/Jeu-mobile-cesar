# Nuit 4 (16-17/11/2026) : les 12 services encore à l'ancien dessin, au gabarit de l'essai de l'étape 5
# (mission_services/prompts.py : bas, pierre neutre gris-vert, seules lueurs turquoise). Les grands services restent
# 1 × 1 dans la simulation : ils sont « plus larges et plus riches », pas plus hauts.
import json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "mission_services"))
from prompts import COMMUN
GRAND = ("This is a MAJOR public building: wider and richer than a small service, it fills the whole diamond tile, "
  "but it stays LOW and squat, never a tower. ")
SERVICES = {
 "ferme": "The building: a garden of asphodels, a low walled plot of dark earth with neat rows of pale white asphodel "
   "flowers, a low stone wall with a small bone gate, one tiny turquoise lantern, a small stone shed in one corner.",
 "grenier": "The building: a storehouse of offerings, a low long stone warehouse with a heavy vaulted roof of dark slate, "
   "a wide arched door half open showing sealed urns and wrapped bundles, a few urns stacked outside.",
 "marche": "The building: a market of obols, a low open stone hall on thick square pillars under a dark slate roof, "
   "stalls with pale cloth, piles of small grey-green coins and urns, two small turquoise hanging lanterns.",
 "fontaine": "The building: a fountain of oblivion, a low round tiered stone basin, a short carved central spout pouring "
   "glowing turquoise water into the basin, pale flowers on the rim.",
 "thermes": "The building: baths of cold flame, a low square stone bathhouse with a shallow ribbed dome, steam rising, "
   "small round windows glowing turquoise, a pool of turquoise water visible through a wide arch.",
 "temple": "The building: a sanctuary, a low solid stone chapel with a steep slate roof, a round window glowing turquoise "
   "above a small arched door, a short pale bone finial, two small turquoise flame bowls by the door.",
 "ecole": "The building: a hall of registers, a low stone archive with a slate roof, tall narrow shelves of scrolls "
   "visible through two arched openings glowing faint turquoise, a small stone reading desk outside with an open ledger.",
 "theatre": "The building: a theatre of shadows, a low half-round stone auditorium with a few tiers of steps facing a small "
   "stage, a pale cloth screen on the stage lit from behind in turquoise, showing dark shadow-puppet silhouettes.",
 "grandTemple": GRAND + "The building: a great sanctuary, a broad low stone basilica with a wide shallow dome of dark "
   "verdigris copper, a large round rose window glowing turquoise, a wide stair to an arched portal, thin bone-white trims.",
 "arene": GRAND + "The building: a pit of specters, a broad low round stone amphitheatre sunk into the ground, tiers of "
   "steps around a deep central pit glowing turquoise with faint drifting ghostly wisps, low arched walls around it.",
 "bains": GRAND + "The building: great baths of mist, a broad low stone bath complex with two shallow ribbed domes, a long "
   "rectangular pool of glowing turquoise water in an open courtyard, thick mist rising, arched windows glowing turquoise.",
 "forum": GRAND + "The building: a tribunal of souls, a broad low square stone courthouse with a heavy flat roof and a "
   "short square belfry with a bell, a wide stair to a tall arched portal, a large pale stone scale emblem above the "
   "door, narrow windows glowing turquoise.",
}
def texte(n): return COMMUN + SERVICES[n]
if __name__ == "__main__":
    json.dump({n: texte(n) for n in SERVICES}, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "lot.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=0)
    print(len(SERVICES))
