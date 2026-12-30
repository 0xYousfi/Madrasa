"""Le mushaf de la vidéo al-Fatiha, dessiné par nos outils (décision du 28 décembre 2026) : l'IA n'écrit
jamais rien sur le Coran.
- couverture() : « القرآن الكريم » en or sur la couverture du mushaf fermé (image p03 gardée, graine 77) ;
- page(allumes, surligne) : la page d'al-Fatiha, texte exact de assets/quran/1.json (verset 7 sur deux lignes,
  sans changer un mot), cadre enluminé or et bleu, ronds de fin de verset ; les `allumes` premiers versets
  éclairés (fond doré pâle), ou seulement le verset `surligne`.
Polices : Amiri Quran (google/fonts, ofl/amiriquran) dans /tmp/fonts/ttf, Amiri Bold dans /tmp/fonts.

    python3 tools/videos/fatiha_mushaf.py [dossier_sortie]
"""
import json
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont

RACINE = Path(__file__).resolve().parents[2]
QF = '/tmp/fonts/ttf/amiri_quran.ttf'
AB = '/tmp/fonts/Amiri-Bold.ttf'
OR, OR2 = (201, 162, 74), (232, 200, 120)
TEAL, BLEU = (31, 92, 96), (36, 64, 120)
CREME, BRUN, DORE_PALE = (255, 250, 236), (40, 30, 20), (245, 231, 184)
V = json.load(open(RACINE / 'assets/quran/1.json'))['verses']
P03 = RACINE / 'essais/fal/fatiha/images/p03-livre-pupitre-77.jpg'
ARN = '٠١٢٣٤٥٦٧٨٩'
W, H = 1280, 720
S = 2 * W / 1024          # mesures données pour 1024 px de large ; rendu 2x puis réduit


def an(n):
    return ''.join(ARN[int(c)] for c in str(n))


def s(v):
    return int(round(v * S))


def couverture():
    im = Image.open(P03).convert('RGB').resize((s(1024), s(576)), Image.LANCZOS)
    x0, y0, x1, y1 = s(392), s(192), s(632), s(496)
    d = ImageDraw.Draw(im)
    for k, (w, col) in enumerate(((5, OR), (2, OR2))):
        i = s(14 + k * 9)
        d.rounded_rectangle((x0 + i, y0 + i, x1 - i, y1 - i), radius=s(8), outline=col, width=s(w / 2) + 1)
    cx, cy = (x0 + x1) // 2, (y0 + y1) // 2
    d.ellipse((cx - s(100), cy - s(56), cx + s(100), cy + s(56)), outline=OR, width=s(3))
    f = ImageFont.truetype(AB, s(38))
    sh = Image.new('L', im.size, 0)
    ImageDraw.Draw(sh).text((cx, cy + s(2)), 'القرآن الكريم', font=f, fill=180, anchor='mm', direction='rtl')
    im.paste((20, 50, 30), (0, 0), sh.filter(ImageFilter.GaussianBlur(s(2))))
    ImageDraw.Draw(im).text((cx, cy), 'القرآن الكريم', font=f, fill=OR2, anchor='mm', direction='rtl')
    return im.resize((W, H), Image.LANCZOS)


_FOND = {}


def _fond(titre='سُورَةُ الفَاتِحَةِ'):
    """Le fond (la pièce floutée) et la page vide avec son cadre et son titre : dessinés une seule fois par titre."""
    if titre not in _FOND:
        bg = Image.open(P03).convert('RGB').resize((s(1024), s(576))).filter(ImageFilter.GaussianBlur(s(18)))
        px0, py0, px1, py1 = s(262), s(18), s(762), s(558)
        sh = Image.new('L', bg.size, 0)
        ImageDraw.Draw(sh).rounded_rectangle((px0 + s(8), py0 + s(10), px1 + s(8), py1 + s(10)), radius=s(10), fill=150)
        bg.paste((40, 24, 10), (0, 0), sh.filter(ImageFilter.GaussianBlur(s(10))))
        d = ImageDraw.Draw(bg)
        d.rounded_rectangle((px0, py0, px1, py1), radius=s(8), fill=CREME)

        def bande(i, w, fill):
            d.rectangle((px0 + i, py0 + i, px1 - i, py1 - i), outline=fill, width=w)
        bande(s(14), s(10), OR)
        bande(s(24), s(14), BLEU)
        bande(s(38), s(3), OR)
        for x in range(px0 + s(40), px1 - s(30), s(22)):
            for y in (py0 + s(31), py1 - s(31)):
                d.polygon([(x, y - s(5)), (x + s(5), y), (x, y + s(5)), (x - s(5), y)], fill=OR2)
        for y in range(py0 + s(40), py1 - s(30), s(22)):
            for x in (px0 + s(31), px1 - s(31)):
                d.polygon([(x, y - s(5)), (x + s(5), y), (x, y + s(5)), (x - s(5), y)], fill=OR2)
        cx = (px0 + px1) // 2
        d.rounded_rectangle((cx - s(150), py0 + s(52), cx + s(150), py0 + s(100)), radius=s(24), fill=TEAL,
                            outline=OR, width=s(3))
        d.text((cx, py0 + s(78)), titre, font=ImageFont.truetype(AB, s(30)), fill=(255, 244, 214),
               anchor='mm', direction='rtl')
        _FOND[titre] = (bg, cx, py0)
    return _FOND[titre]


def page(allumes=0, surligne=None):
    """La page d'al-Fatiha ; les `allumes` premiers versets éclairés, ou seulement le verset n° `surligne`."""
    bg, cx, py0 = _fond()
    im = bg.copy()
    d = ImageDraw.Draw(im)
    fq = ImageFont.truetype(QF, s(30))
    fn = ImageFont.truetype(AB, s(18))
    lignes = []
    for k, v in enumerate(V):
        if k == 6:
            m = v.split(' ')
            lignes.append((' '.join(m[:4]), None, 7))
            lignes.append((' '.join(m[4:]), 7, 7))
        else:
            lignes.append((v, k + 1, k + 1))
    y = py0 + s(146)
    for t, n, verset in lignes:
        w = d.textlength(t, font=fq, direction='rtl')
        marge = s(44) if n else 0
        lx = cx - (w + marge) / 2
        if (surligne is None and verset <= allumes) or surligne == verset:
            d.rounded_rectangle((lx - s(10), y - s(34), lx + marge + w + s(10), y + s(12)), radius=s(10), fill=DORE_PALE)
        d.text((lx + marge + w, y), t, font=fq, fill=BRUN, anchor='rs', direction='rtl')
        if n:
            ex, ey = lx + s(14), y - s(11)
            d.ellipse((ex - s(15), ey - s(15), ex + s(15), ey + s(15)), fill=(255, 240, 200), outline=OR, width=s(3))
            d.text((ex, ey + s(1)), an(n), font=fn, fill=BRUN, anchor='mm')
        y += s(47)
    return im.resize((W, H), Image.LANCZOS)


def page_sourate(numero, titre, allumes=0):
    """La page d'une courte sourate (un verset par ligne), texte exact de assets/quran/<numero>.json, avec la basmala
    en tête (sans numéro) ; les `allumes` premiers versets éclairés."""
    q = json.load(open(RACINE / f'assets/quran/{numero}.json'))
    bg, cx, py0 = _fond(titre)
    im = bg.copy()
    d = ImageDraw.Draw(im)
    fq = ImageFont.truetype(QF, s(32))
    fn = ImageFont.truetype(AB, s(18))
    lignes = [(q['basmala'], None)] + [(v, k + 1) for k, v in enumerate(q['verses'])]
    pas = s(62)
    y = py0 + s(150) + (s(330) - pas * len(lignes)) // 2
    for t, n in lignes:
        w = d.textlength(t, font=fq, direction='rtl')
        marge = s(44) if n else 0
        lx = cx - (w + marge) / 2
        if n and n <= allumes:
            d.rounded_rectangle((lx - s(10), y - s(36), lx + marge + w + s(10), y + s(13)), radius=s(10), fill=DORE_PALE)
        d.text((lx + marge + w, y), t, font=fq, fill=BRUN if n else TEAL, anchor='rs', direction='rtl')
        if n:
            ex, ey = lx + s(14), y - s(11)
            d.ellipse((ex - s(15), ey - s(15), ex + s(15), ey + s(15)), fill=(255, 240, 200), outline=OR, width=s(3))
            d.text((ex, ey + s(1)), an(n), font=fn, fill=BRUN, anchor='mm')
        y += pas
    return im.resize((W, H), Image.LANCZOS)


if __name__ == '__main__':
    out = Path(sys.argv[1] if len(sys.argv) > 1 else '/tmp/fatiha_mushaf')
    out.mkdir(parents=True, exist_ok=True)
    couverture().save(out / 'p03-couverture.jpg', quality=92)
    page().save(out / 'p04-page.jpg', quality=92)
    page(allumes=7).save(out / 'p04-page-7.jpg', quality=92)
    page(surligne=2).save(out / 'p08-verset-2.jpg', quality=92)
    print(out)
