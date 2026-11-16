import sys, glob, os
from PIL import Image
fs = sorted(glob.glob(os.path.join(sys.argv[1], "*.png"))); W = 6; s = 320
pl = Image.new("RGB", (W*s, ((len(fs)+W-1)//W)*s), (40, 52, 50))
for i, f in enumerate(fs):
    im = Image.open(f).convert("RGBA").resize((s, s)); pl.paste(im, ((i % W)*s, (i//W)*s), im)
pl.save(sys.argv[2]); print([os.path.basename(f) for f in fs])
