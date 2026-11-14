# Mesure la "pierre" d'un sprite (pixels ni contour, ni fenetre allumee, ni turquoise) avant / apres un etalonnage.
# Usage : python mesurer_pierre.py  (lit prototype_v2/images, ecrit le tableau a l'ecran)
import colorsys, os, warnings
warnings.filterwarnings("ignore")
from PIL import Image
D = os.path.join(os.path.dirname(__file__), "..", "prototype_v2", "images")
NOMS = ["bat_tombe_maison","bat_caveau","bat_mausolee","bat_palais_fleches","bat_palais_columbarium","bat_palais_reliquaire",
        "bat_palais_degres","bat_bains","bat_jardin","bat_abri_de_brume","bat_sanctuaire_2x2","bat_grand_sanctuaire_3x3","jeu_palais","jeu_maison","jeu_marche"]
GRADES = {"orig":((1,1,1),0,1),"froid":((0.80,0.90,0.92),0,1),"froid+desat":((0.80,0.90,0.92),0.15,1),"fort":((0.62,0.76,0.78),0.28,0.88)}
def pierre(path, g):
    t,d,c = GRADES[g]
    im = Image.open(path).convert("RGBA"); im.thumbnail((200,200))
    vs=[]; rgb=[0,0,0]; n=0
    for r,gg,b,a in im.getdata():
        if a<200: continue
        lum=0.299*r+0.587*gg+0.114*b
        r2,g2,b2=[(lum+(x-lum)*(1-d))*tt*c for x,tt in zip((r,gg,b),t)]
        r2,g2,b2=[min(255,max(0,v)) for v in (r2,g2,b2)]
        h,s,v=colorsys.rgb_to_hsv(r2/255,g2/255,b2/255)
        if v<0.22: continue                      # contours et ombres noires
        if s>0.55 and v>0.55 and 20<h*360<55: continue   # fenetres ambre
        if 160<h*360<190 and s>0.45: continue    # turquoise (portes, flammes)
        vs.append(v); rgb[0]+=r2; rgb[1]+=g2; rgb[2]+=b2; n+=1
    if n==0: return None
    return sum(vs)/n, "#%02x%02x%02x"%(int(rgb[0]/n),int(rgb[1]/n),int(rgb[2]/n))
print("%-28s"%"image" + "".join("%-22s"%g for g in GRADES))
for nom in NOMS:
    p=os.path.join(D,nom+".png")
    if not os.path.exists(p): continue
    print("%-28s"%nom + "".join("V %.2f %s    "%pierre(p,g) for g in GRADES))
print("Cible (image A) : #545d4e V 0.36 ... #889275 V 0.57 ; valeurs par rang dans 10_PALETTE : 0.30 a 0.46 pour l'habitation")
