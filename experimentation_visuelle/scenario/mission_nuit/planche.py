# Usage : python -I planche.py sortie.png fichier1.png fichier2.png ... (planche de contrôle, fond gris, nom sous chaque image)
import sys, os
from PIL import Image, ImageDraw
fs = sys.argv[2:]; n = 6
o = Image.new("RGB", (n * 230, ((len(fs) + n - 1) // n) * 250), (52, 58, 60)); d = ImageDraw.Draw(o)
for i, f in enumerate(fs):
    im = Image.open(f).convert("RGBA"); bb = im.getchannel("A").point(lambda v: 255 if v >= 128 else 0).getbbox()
    im = im.crop(bb); im.thumbnail((220, 220)); x, y = (i % n) * 230, (i // n) * 250
    o.paste(im, (x + 5 + (220 - im.width) // 2, y + 225 - im.height), im); d.text((x + 5, y + 230), os.path.basename(f), fill=(235, 235, 235))
o.save(sys.argv[1])
