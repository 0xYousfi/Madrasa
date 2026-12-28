"""Le mushaf de la vidéo al-Fatiha, dessiné par nos outils (décision du 28 décembre 2026) : l'IA n'écrit
jamais rien sur le Coran. 1) « القرآن الكريم » en or sur la couverture du mushaf fermé (image p03 gardée) ;
2) la page d'al-Fatiha, texte exact de assets/quran/1.json (verset 7 sur deux lignes, sans changer un mot),
cadre enluminé or et bleu, ronds de fin de verset.
Polices : Amiri Quran (google/fonts, ofl/amiriquran) et Amiri Bold dans /tmp/fonts.

    python3 tools/videos/fatiha_mushaf.py [dossier_sortie]
"""
import json, math, sys
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont, ImageFilter
SS=2
RACINE = Path(__file__).resolve().parents[2]
OUT = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/fatiha_mushaf'); OUT.mkdir(parents=True, exist_ok=True)
QF='/tmp/fonts/ttf/amiri_quran.ttf'; AB='/tmp/fonts/Amiri-Bold.ttf'
OR=(201,162,74); OR2=(232,200,120); TEAL=(31,92,96); BLEU=(36,64,120); CREME=(255,250,236); BRUN=(40,30,20)
V=json.load(open(RACINE / 'assets/quran/1.json'))['verses']
ARN='٠١٢٣٤٥٦٧٨٩'
def an(n): return ''.join(ARN[int(c)] for c in str(n))

# 1) La couverture : calligraphie dorée posée sur le mushaf fermé de l'image gardée.
im=Image.open(RACINE / 'essais/fal/fatiha/images/p03-livre-pupitre-77.jpg').convert('RGB').resize((1024*SS,576*SS),Image.LANCZOS)
x0,y0,x1,y1=[v*SS for v in (392,192,632,496)]
d=ImageDraw.Draw(im)
for k,(w,col) in enumerate(((5,OR),(2,OR2))):
    i=(14+k*9)*SS
    d.rounded_rectangle((x0+i,y0+i,x1-i,y1-i),radius=8*SS,outline=col,width=w*SS//2+1)
cx,cy=(x0+x1)//2,(y0+y1)//2
# médaillon
d.ellipse((cx-100*SS,cy-56*SS,cx+100*SS,cy+56*SS),outline=OR,width=3*SS)
f=ImageFont.truetype(AB,38*SS)
sh=Image.new('L',im.size,0); ImageDraw.Draw(sh).text((cx,cy+2*SS),'القرآن الكريم',font=f,fill=180,anchor='mm',direction='rtl')
im.paste((20,50,30),(0,0),sh.filter(ImageFilter.GaussianBlur(2*SS)))
ImageDraw.Draw(im).text((cx,cy),'القرآن الكريم',font=f,fill=OR2,anchor='mm',direction='rtl')
im.resize((1024,576),Image.LANCZOS).save(OUT / 'p03-couverture.jpg',quality=92)

# 2) La page d'al-Fatiha, dessinée : texte exact (assets/quran/1.json), cadre enluminé.
W,H=1024*SS,576*SS
bg=Image.open(RACINE / 'essais/fal/fatiha/images/p03-livre-pupitre-77.jpg').convert('RGB').resize((W,H)).filter(ImageFilter.GaussianBlur(18*SS))
pg=bg.copy(); d=ImageDraw.Draw(pg)
px0,py0,px1,py1=262*SS,18*SS,762*SS,558*SS
sh=Image.new('L',(W,H),0); ImageDraw.Draw(sh).rounded_rectangle((px0+8*SS,py0+10*SS,px1+8*SS,py1+10*SS),radius=10*SS,fill=150)
pg.paste((40,24,10),(0,0),sh.filter(ImageFilter.GaussianBlur(10*SS)))
d=ImageDraw.Draw(pg)
d.rounded_rectangle((px0,py0,px1,py1),radius=8*SS,fill=CREME)
# bordure enluminée : bande dorée, bande bleue à motifs, filet doré
def bande(i,w,fill): d.rectangle((px0+i,py0+i,px1-i,py1-i),outline=fill,width=w)
bande(14*SS,10*SS,OR); bande(24*SS,14*SS,BLEU); bande(38*SS,3*SS,OR)
# petits motifs (losanges dorés) dans la bande bleue
step=22*SS
for x in range(px0+40*SS,px1-30*SS,step):
    for y in (py0+31*SS,py1-31*SS):
        d.polygon([(x,y-5*SS),(x+5*SS,y),(x,y+5*SS),(x-5*SS,y)],fill=OR2)
for y in range(py0+40*SS,py1-30*SS,step):
    for x in (px0+31*SS,px1-31*SS):
        d.polygon([(x,y-5*SS),(x+5*SS,y),(x,y+5*SS),(x-5*SS,y)],fill=OR2)
# cartouche du titre
cx=(px0+px1)//2
d.rounded_rectangle((cx-150*SS,py0+52*SS,cx+150*SS,py0+100*SS),radius=24*SS,fill=TEAL,outline=OR,width=3*SS)
d.text((cx,py0+78*SS),'سُورَةُ الفَاتِحَةِ',font=ImageFont.truetype(AB,30*SS),fill=(255,244,214),anchor='mm',direction='rtl')
# les versets, chacun avec son rond de fin de verset
fq=ImageFont.truetype(QF,30*SS)
y=py0+146*SS
lignes=[]
for k,v in enumerate(V):
    if k==6:
        m=v.split(' '); lignes.append((' '.join(m[:4]),None)); lignes.append((' '.join(m[4:]),k+1))
    else: lignes.append((v,k+1))
for t,n in lignes:
    w=d.textlength(t,font=fq,direction='rtl')
    lx=cx-(w+(44*SS if n else 0))/2
    d.text((lx+(44*SS if n else 0)+w,y),t,font=fq,fill=BRUN,anchor='rs',direction='rtl')
    if n:
        ex,ey=lx+14*SS,y-11*SS
        d.ellipse((ex-15*SS,ey-15*SS,ex+15*SS,ey+15*SS),fill=(255,240,200),outline=OR,width=3*SS)
        d.text((ex,ey+1*SS),an(n),font=ImageFont.truetype(AB,18*SS),fill=BRUN,anchor='mm')
    y+=47*SS
pg.resize((1024,576),Image.LANCZOS).save(OUT / 'p04-page.jpg',quality=92)
