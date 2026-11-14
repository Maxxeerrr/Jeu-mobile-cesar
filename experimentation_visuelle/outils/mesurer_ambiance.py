# Mesure l ambiance d une capture : luminosite, part de pixels sombres, de pierre beige, de lampes ambre.
# Usage : python mesurer_ambiance.py image1.png image2.png ... (budget cible : voir 08_CHARTE_ARTISTIQUE.md, par. 3)
import sys, colorsys, warnings
warnings.filterwarnings("ignore")
from PIL import Image
for p in sys.argv[1:]:
    im = Image.open(p).convert("RGB"); im.thumbnail((400,400))
    px = list(im.getdata()); n=len(px)
    sombre=clair=lampe=beige=0; lum=0
    for r,g,b in px:
        h,s,v = colorsys.rgb_to_hsv(r/255,g/255,b/255); h*=360
        lum += 0.2126*r+0.7152*g+0.0722*b
        if v<0.20: sombre+=1
        if v>0.60: clair+=1
        if s>0.6 and v>0.85 and 25<=h<=50: lampe+=1
        if 25<=h<=55 and 0.15<s<0.5 and 0.45<v<0.9: beige+=1
    print("%-34s lum.moy %3.0f/255 | sombre %2.0f%% | clair %2.0f%% | beige/pierre chaude %2.0f%% | lampes ambre vives %.1f%%"%(p.split('/')[-1],lum/n,100*sombre/n,100*clair/n,100*beige/n,100*lampe/n))
