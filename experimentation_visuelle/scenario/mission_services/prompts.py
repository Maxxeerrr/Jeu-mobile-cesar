# Textes envoyés à Scenario pour l'étape 5 (essai de 5 petits services 1 × 1, 15 novembre 2026). Base : le texte commun
# de la mission de nuit, mais les ouvertures et l'eau sont TURQUOISE (couleur réservée aux services, décision D5) et le
# service est BAS (retour du test v5 : les services hauts masquaient le pied des monuments).
import json, os
COMMUN = ("Isometric game sprite for a city-builder, true isometric 2:1 angle, ONE small building that fits entirely inside ONE "
  "isometric diamond tile, compact footprint, no base slab, no ground, no annexes, no scenery, no text, no people, isolated on "
  "transparent background. Linocut print style, bold dark ink outlines, flat limited colors, visible carved hatching texture, "
  "slightly imperfect hand-printed look. Funerary architecture of a realm of the dead: old, melancholic, sober, weathered by time. "
  "Light from the upper left, main facade facing front-right. No classical columns, no pediment, no chimney, no skulls, no "
  "terracotta, no torches, no runes, no faces, no cast shadow on the ground. Stone is cold desaturated grey-green, neutral, "
  "never beige, never yellow, with thin bone-white trims. This is a public SERVICE building, LOW and compact, never taller than a "
  "two-storey house, so it does not hide the buildings behind it. The only glowing parts are vivid TURQUOISE (spectral blue-green), "
  "never amber. ")
SERVICES = {
 "puits": "The building: a well of oblivion, a low round stone well, NO tall arch and no tall frame, only a small bone crossbar "
   "over it, with a bucket, its water glowing vivid turquoise.",
 "bassin": "The building: a basin of oblivion, a very low rectangular stone pool, barely above ground level, rippling vivid "
   "turquoise water, a few pale flowers on its rim, one short lantern post glowing turquoise.",
 "petitAutel": "The building: a small altar of remembrance, a low square carved stone block with a shallow bowl on top holding "
   "a short turquoise spectral flame, carved geometric patterns on its sides, a few small offerings.",
 "odeon": "The building: a hall of whispers, a small squat round stone hall with a low rounded roof, narrow arched openings "
   "glowing turquoise, one small arched door, a tiny pale finial on top.",
 "vigiles": "The building: a guardians' post, a small square stone watch house with a flat crenellated roof, no tall tower, "
   "one narrow turquoise lantern window, a short lantern bracket, a small arched door.",
}
def texte(n): return COMMUN + SERVICES[n]
if __name__ == "__main__":
    json.dump({n: texte(n) for n in SERVICES}, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "lot.json"), "w", encoding="utf-8"), ensure_ascii=False, indent=0)
    for n in SERVICES: print(n, json.dumps(texte(n)))
