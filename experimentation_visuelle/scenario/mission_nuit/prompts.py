# Textes envoyés à Scenario pour la mission de nuit (étape 3, architecture). Base : texte exact de l'étape 0
# (job_nyrQVQrb2SzyJhrPuJRVcgcr), plus la règle de la charte : pierre gris-vert froid, 1 à 3 ouvertures ambre.
COMMUN = ("Isometric game sprite for a city-builder, true isometric 2:1 angle, ONE small building that fits entirely inside ONE "
  "isometric diamond tile, compact footprint, no base slab, no ground, no annexes, no scenery, no text, no people, isolated on "
  "transparent background. Linocut print style, bold dark ink outlines, flat limited colors, visible carved hatching texture, "
  "slightly imperfect hand-printed look. Funerary architecture of a realm of the dead: old, melancholic, sober, weathered by time. "
  "Light from the upper left, main facade facing front-right. The roof does not overhang the walls. No classical columns, no pediment, "
  "no chimney, no skulls, no terracotta, no torches, no runes, no faces, no cast shadow on the ground. "
  "Stone is cold desaturated grey-green (sage grey, never beige, never yellow). Only {fen} openings glow with warm amber candlelight, "
  "the other windows are dark.")
FAMILLES = {
 "os": "Style of the Ossuary quarter: pale cold grey stone with thin bone-white trims, curved bone ribs used as beams and arches, rounded arched openings.",
 "ardoise": "Style of the Slate-and-Iron quarter: dark charcoal slate walls and very steep pointed slate roofs, black wrought-iron railings, finials and lantern brackets, narrow pointed gothic openings, austere and vertical.",
 "roc": "Style of the Rock-cut quarter: the dwelling is carved directly into a rough monolithic block of dark grey-green rock, flat facades cut into the stone with carved frames, square and trapezoid doorways, stepped and chiselled rock tops instead of a roof, no roof tiles at all.",
 "cuivre": "Style of the Verdigris quarter: grey-green stone with rounded roofs and domes of oxidized verdigris green copper, round oculus windows, curved copper gutters, soft rounded silhouette.",
}
RANGS = {
 "abri": ("1", "The building: a very small, very low shelter for newly arrived souls, the humblest dwelling, barely taller than a person, patched and makeshift."),
 "tombe": ("1 or 2", "The building: a small one-storey tomb-house for ordinary souls, squat and simple."),
 "caveau": ("2", "The building: a one-and-a-half-storey vault house for comfortable souls, a little taller and finer than a tomb-house."),
 "mausolee": ("2 or 3", "The building: a two-storey mausoleum house for well-off souls, taller, with a distinctive crowning element."),
 "palais": ("3", "The building: a tall palace of bones for the wealthiest souls, narrow footprint but the tallest and most elaborate silhouette of the quarter."),
}
def texte(famille, rang, detail=""):
    fen, r = RANGS[rang]
    return COMMUN.format(fen=fen) + " " + FAMILLES[famille] + " " + r + (" " + detail if detail else "")
