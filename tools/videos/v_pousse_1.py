"""La pousse, série 1 — d'après docs/storyboards/<id>.md :
croire-allah-entend-voit, coran-an-nas, croire-les-anges, sira-chez-halima.
Usage : python3 v_pousse_1.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni compagnon, ni ange, ni personne de l'histoire sainte n'est montré,
pas même une main ou une silhouette. On montre les lieux, les objets, la lumière.
Seuls les enfants et les parents d'aujourd'hui sont dessinés."""
import json
import math
import os
import sys

import skia

from decors import ADAM, NOUR, SAMI, adult, appear, kitchen, living_room, mecca, question_card, refrain
from film import DEPOT, GAP_VERSET, Film, duree_fichier
from kit import (W, H, C, INK, TF_TITLE, birds, blink_at, clamp01, clouds, draw_arabic, draw_text, ease, hills,
                 kid, lerp, measure, mix, motes, paint, palm, poly, pop, vgrad)
from v_coran_al_ikhlas import desert, tent
from v_croire_allah_unique import stars
from v_bon_caractere_merci import cake

LINA = dict(skin=0xC99A73, hair=0x2B1D14, shirt=0x8E6CC9, pants=0x4A3F7A, hair_style='long')
YANIS = dict(skin=0xE2B08A, hair=0x6B4226, shirt=0x3E8FC4, pants=0x2E4A66)
INES = dict(skin=0xB98260, hair=0x24170F, shirt=0xE8705F, pants=0x4A5A7A, hair_style='long')
AYOUB = dict(skin=0x8D5A3B, hair=0x1A120C, shirt=0x5FA36B, pants=0x34506B)
LEO = dict(skin=0xF1C7A5, hair=0xC9A45C, shirt=0xF2C14E, pants=0x3D4F6B)

VIOLET, LAV = 0x5B3A9E, 0xEFE6FF
FOI, FOI_BG = 0x1F6F4A, (0xE3F4E8, 0xF7FBF6)
SIRA, SIRA_BG = 0x8A4B00, (0xFFF1D6, 0xFFF9EC)


def question_mark(c, x, y, sc):
    if sc <= 0:
        return
    c.save(); c.translate(x, y); c.scale(sc, sc)
    c.drawCircle(0, 0, 40, paint(0xFFFFFF))
    draw_text(c, '?', -13, 20, 56, 0x8A4B00, tf=TF_TITLE)
    c.restore()


def whisper(c, x, y, t, a=1.0, color=0x8E6CC9):
    """De toutes petites ondes : quelqu'un parle tout bas."""
    for r in range(3):
        rr = 10 + r * 12 + ((t * 18) % 12)
        q = skia.Path()
        q.addArc(skia.Rect(x - rr, y - rr, x + rr, y + rr), -40, 80)
        c.drawPath(q, paint(color, int(160 * a * (1 - rr / 46)), stroke=3))


def moon(c, x, y, r, sky):
    """Un croissant de lune."""
    c.drawCircle(x, y, r, paint(0xF4F1E4))
    c.drawCircle(x + r * 0.45, y - r * 0.25, r * 0.88, paint(sky))


# ======================= Allah voit et entend tout =======================

def bedroom(c, t, d, m, lamp=1.0, talk=True):
    """La chambre de Lina, le soir : le lit, la couverture, la lampe, la fenêtre et les étoiles."""
    vgrad(c, 0x3B3560, 0x4A4270, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0x2E2A48))
    # la fenêtre
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(820, 80, 1140, 360), 12, 12), paint(0xD9D2EE))
    vgrad(c, 0x0E1A3A, 0x2A3F6E, 92, 348, 832, 1128)
    c.save(); c.clipRect(skia.Rect(832, 92, 1128, 348))
    stars(c, t, n=30, a=0.9, ymax=250)
    moon(c, 1060, 160, 32, 0x14214A)
    c.restore()
    c.drawLine(980, 92, 980, 348, paint(0xD9D2EE, stroke=8))
    # la lampe de chevet et son halo
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(220, 400), 260, [C(0xFFE3A0, int(110 * lamp)), C(0xFFE3A0, 0)]))
    c.drawCircle(220, 400, 260, g)
    c.drawRect(skia.Rect(150, 470, 290, 560), paint(0x8B6B47))
    c.drawRect(skia.Rect(214, 400, 226, 470), paint(0x6B5136))
    poly(c, [(180, 400), (260, 400), (244, 350), (196, 350)], mix(0xA89A80, 0xFFE3A0, lamp))
    # le lit
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(330, 380, 360, 640), 10, 10), paint(0x9C7A52))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(340, 520, 900, 600), 16, 16), paint(0x9C7A52))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(370, 440, 500, 500), 30, 30), paint(0xFFFFFF))   # oreiller
    kid(c, 470, 566, 1.15, sitting=True, look=0.6, blink=blink_at(t, 0.7), bob=math.sin(t * 1.4) * 0.8, **LINA)
    p = skia.Path()   # la couverture, jusqu'à la taille
    p.moveTo(420, 500); p.cubicTo(520, 480, 700, 470, 880, 500); p.lineTo(880, 560); p.lineTo(420, 560); p.close()
    c.drawPath(p, paint(0x6FA8DC))
    for k in range(4):
        c.drawCircle(500 + k * 110, 528, 10, paint(0xA9CBEA))
    if talk:
        whisper(c, 520, 430, t, a=0.8)


def lina_bed(c, t, d, m):
    bedroom(c, t, d, m)
    question_mark(c, 580, 300, pop(t, m['01'][1] - 2.4))


def window_sky(c, t, d, m):
    """On s'approche de la fenêtre : le ciel immense, et un murmure qui monte."""
    z = 1 + 0.25 * ease(t / d)
    vgrad(c, 0x0E1A3A, 0x3A4F86)
    c.save(); c.translate(W / 2, H / 2); c.scale(z, z); c.translate(-W / 2, -H / 2)
    stars(c, t, n=90, a=1.0, ymax=560)
    moon(c, 980, 280, 54, 0x101D44)
    c.restore()
    hills(c, 640, 40, 0x1A2546, phase=0.5, n=3)
    c.drawRect(skia.Rect(0, 660, W, H), paint(0x1A2546))
    for k in range(5):   # le murmure, en petites lumières qui montent
        f = ((t * 0.18 + k / 5) % 1)
        c.drawCircle(640 + 40 * math.sin(f * 7 + k), 640 - f * 520, 4 + 2 * (1 - f), paint(0xFFF2C6, int(220 * (1 - f))))


def road(c, t, pan=0.0, light=0.0, dark=0.0):
    """Le désert d'autrefois, une route qui part au loin."""
    desert(c, t, light=light, pan=pan)
    if dark > 0:
        c.drawRect(skia.Rect(0, 0, W, H), paint(0x2A2440, int(90 * dark)))


def two_sticks(c, t, d, m):
    """Deux bâtons de marche posés contre un rocher, au bord d'une route : deux voyageurs."""
    road(c, t, light=0.3)
    poly(c, [(560, 470), (720, 470), (1000, H), (260, H)], 0xE2C08F)
    c.drawOval(skia.Rect(860, 560, 1120, 690), paint(0xA98463))
    c.drawOval(skia.Rect(880, 560, 1100, 650), paint(0xBF9A76))
    for k, ang in enumerate((-12, -4)):
        c.save(); c.translate(930 + k * 60, 690); c.rotate(ang)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-7, -300, 7, 0), 7, 7), paint(0x7A5A3A))
        c.restore()
    for k in range(2):   # deux sacs de voyage
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(1010 + k * 60, 640, 1060 + k * 60, 690), 14, 14), paint(0x8E6A4A))


def palace(c, t, d, m):
    """Un grand palais au bord d'un fleuve, très loin. Le vent se lève, le ciel se voile."""
    k = ease(t / d)
    vgrad(c, mix(0xE6B98A, 0x8A7A9A, k), mix(0xFFE2B5, 0xC9A88A, k), 0, 470)
    clouds(c, t, [(100, 90, 0.8, 22), (700, 140, 0.6, 30)], color=0xE7D6C8, a=180)
    hills(c, 430, 40, 0xC99868, phase=1.1, n=3)
    c.drawRect(skia.Rect(0, 450, W, H), paint(0xD9B27E))
    p = skia.Path()   # le fleuve
    p.moveTo(-50, 520); p.cubicTo(300, 480, 600, 560, 900, 500); p.cubicTo(1050, 470, 1200, 500, W + 50, 480)
    p.lineTo(W + 50, 540); p.cubicTo(1100, 560, 900, 600, 600, 610); p.cubicTo(300, 600, 100, 580, -50, 590); p.close()
    c.drawPath(p, paint(0x6FA9C9))
    # le palais : des colonnes, des murs, une grande porte ; vu de loin
    x0, y0 = 700, 470
    c.drawRect(skia.Rect(x0, y0 - 130, x0 + 360, y0), paint(0xE9D3A8))
    c.drawRect(skia.Rect(x0 + 60, y0 - 190, x0 + 300, y0 - 130), paint(0xDCC294))
    for i in range(8):
        c.drawRect(skia.Rect(x0 + 16 + i * 44, y0 - 120, x0 + 30 + i * 44, y0), paint(0xC9AE7E))
    c.drawRect(skia.Rect(x0 + 150, y0 - 80, x0 + 210, y0), paint(0x6B5136))
    poly(c, [(x0 + 40, y0 - 190), (x0 + 180, y0 - 240), (x0 + 320, y0 - 190)], 0xCDB083)
    for i in range(10):   # palmiers le long du fleuve
        palm(c, 80 + i * 60 if i < 5 else 1080 + (i - 5) * 40, 470, 60, t, seed=i)
    for i in range(16):   # le vent soulève le sable
        f = ((t * 0.5 + i / 16) % 1)
        c.drawLine(f * W, 620 + (i * 37) % 80, f * W + 50, 618 + (i * 37) % 80, paint(0xF2DDB8, int(160 * k), stroke=3))


def light_sky(c, t, d, m):
    """« Que va leur répondre Allah ? » : un silence, puis le ciel s'éclaire au-dessus de la route."""
    k = clamp01((t - m['08'][0] + 0.3) / 2.5)
    vgrad(c, mix(0x8A7A9A, 0x9FD0E6, k), mix(0xC9A88A, 0xFFF0C8, k), 0, 470)
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(W / 2, 80), 600, [C(0xFFF6D8, int(200 * k)), C(0xFFF6D8, 0)]))
    c.drawCircle(W / 2, 80, 600, g)
    for i in range(9):   # rayons doux
        a = math.radians(30 + i * 15)
        p = skia.Path()
        p.moveTo(W / 2, -40)
        p.lineTo(W / 2 + math.cos(a - 0.03) * 900, -40 + math.sin(a - 0.03) * 900)
        p.lineTo(W / 2 + math.cos(a + 0.03) * 900, -40 + math.sin(a + 0.03) * 900)
        c.drawPath(p, paint(0xFFF6D8, int(50 * k)))
    hills(c, 430, 60, mix(0xB8987A, 0xE9C391, k), phase=0.4, n=2)
    c.drawRect(skia.Rect(0, 470, W, H), paint(mix(0xB8987A, 0xEFD7AE, k)))
    poly(c, [(600, 470), (680, 470), (1000, H), (280, H)], mix(0xA88A6A, 0xE2C08F, k))
    motes(c, t, (0, 100, W, 600), n=30, color=0xFFF4D0, seed=0.7)


def walking_road(c, t, d, m):
    """La route vers le palais : deux traces de pas qui avancent."""
    pan = 120 * ease(t / d)
    desert(c, t, light=0.8, pan=pan)
    c.save(); c.translate(-pan * 0.7, 0)
    c.drawRect(skia.Rect(980, 400, 1120, 466), paint(0xE9D3A8))   # le palais, tout petit
    c.drawRect(skia.Rect(1010, 380, 1090, 400), paint(0xDCC294))
    c.restore()
    poly(c, [(600, 470), (680, 470), (1000, H), (280, H)], 0xE2C08F)
    n = int(clamp01(t / (d * 0.8)) * 16)
    for k in range(n):   # deux rangées de pas, côte à côte
        f = k / 16
        for side in (-1, 1):
            x = lerp(640, 640, f) + side * lerp(70, 10, f) + (8 if k % 2 else -8) * (1 - f)
            y = lerp(H - 30, 480, f)
            s = 1 - 0.85 * f
            c.drawOval(skia.Rect(x - 10 * s, y - 6 * s, x + 10 * s, y + 6 * s), paint(0xC4925A))


def lina_back(c, t, d, m):
    bedroom(c, t, d, m, talk=appear(t, m, '11') > 0)
    # une petite étoile s'allume près de la couverture quand on parle du bien fait en cachette
    a = appear(t, m, '12')
    if a > 0:
        g = 0.6 + 0.4 * math.sin(t * 4)
        c.drawCircle(760, 470, 8 * a, paint(0xFFE08A, int(255 * g)))
        c.drawCircle(760, 470, 20 * a, paint(0xFFE08A, int(60 * g)))


def fig_lina(c, t):
    kid(c, 640, 680, 1.05, look=0.2, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **LINA)


def plan_entend(film):
    R = lambda txt: (lambda c, t, d, m: refrain(c, t, txt, color=FOI, bg=FOI_BG))
    return [
        ('01_chambre', lina_bed, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_ciel', window_sky, ['02', '03'], 0.6, 1.0, dict(top=True)),
        ('03_route', two_sticks, ['04'], 0.6, 0.8, dict(top=True)),
        ('04_palais', palace, ['05', '06'], 0.6, 0.8, dict(top=True)),
        ('05_lumiere', light_sky, ['07', '08', '09'], 0.8, 1.2, dict(top=True)),
        ('06_marche', walking_road, ['10'], 0.4, 1.4, dict(top=True)),
        ('07_chambre', lina_back, ['11', '12'], 0.6, 1.0, dict(top=True)),
        ('08_retenir', R('Allah m\'entend, même quand je parle tout bas.'), ['13'], 0.6, 1.8, dict(no_caption=True)),
        ('09_question', lambda c, t, d, m: question_card(c, t, ['Lina parle à Allah tout bas.', 'Est-ce qu\'Allah l\'entend ?'],
                                                         fig_lina), ['14'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= An-Nas =======================

NAS = json.load(open(f'{DEPOT}/assets/quran/114.json'))['verses']


def cake_table(c, t, d, m):
    """Sami devant le dernier gâteau ; une petite voix chuchote."""
    kitchen(c, t)
    cake(c, 930, 438, 0.7)
    kid(c, 700, 660, 1.2, look=0.8, blink=blink_at(t, 0.5), bob=math.sin(t * 2), **SAMI)
    a = clamp01((t - m['01'][0] - (m['01'][1] - m['01'][0]) * 0.45) / 0.5)
    if a > 0:   # le chuchotement : des points gris qui tournent près de sa tête
        for k in range(6):
            ang = t * 2 + k
            c.drawCircle(700 + 48 * math.cos(ang), 400 + 18 * math.sin(ang), 5, paint(0x7A7A8A, int(150 * a)))


def whisper_close(c, t, d, m):
    """Le gâteau tout près ; une ombre grise qui murmure, sans forme."""
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xB5804D))
    cake(c, 640, 520, 1.6)
    for k in range(14):
        ang = t * 1.2 + k * 0.45
        r = 220 + 20 * math.sin(t * 2 + k)
        c.drawCircle(640 + r * math.cos(ang), 380 + 0.5 * r * math.sin(ang), 5, paint(0x6A6A7A, 110))


def verse_times(film, rid, m):
    ps = film.morceaux(rid)
    t, out = m[rid][0], []
    for p in ps:
        dd = duree_fichier(p)
        if '/quran/' in p:
            out.append((t, t + dd))
        t += dd + GAP_VERSET
    return out


def mushaf_nas(film):
    def draw(c, t, d, m):
        vgrad(c, LAV, 0xF8F4FF)
        vt = verse_times(film, '03', m)
        c.save(); c.translate(W / 2, 420); c.scale(0.84, 0.84)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-360, -300, 360, 300), 12, 12), paint(0xFFFDF5))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-342, -282, 342, 282), 10, 10), paint(0xC9A24A, stroke=5))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-180, -270, 180, -226), 20, 20), paint(VIOLET))
        draw_arabic(c, 'سُورَةُ النَّاسِ', 0, -236, 28, 0xFFFFFF)
        for k, v in enumerate(NAS):
            y = -160 + k * 76
            on = vt and vt[k][0] - 0.1 <= t <= vt[k][1] + 0.2
            done = vt and t > vt[k][0]
            if on:
                c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-320, y - 48, 320, y + 16), 12, 12), paint(0xF5E7B8))
            draw_arabic(c, v, 0, y, 34, 0x1D2B24 if done or (vt and t < vt[0][0]) else 0x9A93A8)
        c.restore()
    return draw


def heart(c, x, y, s, color, a=255):
    p = skia.Path()
    p.moveTo(x, y + 60 * s)
    p.cubicTo(x - 110 * s, y - 10 * s, x - 60 * s, y - 90 * s, x, y - 40 * s)
    p.cubicTo(x + 60 * s, y - 90 * s, x + 110 * s, y - 10 * s, x, y + 60 * s)
    c.drawPath(p, paint(color, a))


def protection(c, t, d, m):
    """Un cœur ; des points gris s'approchent (le chuchoteur)… puis le nom d'Allah brille et ils reculent."""
    vgrad(c, LAV, 0xF8F4FF)
    rec = appear(t, m, '06', 0.3)
    heart(c, W / 2, 400, 1.6, 0xE8A0B4)
    if rec > 0:
        g = skia.Paint(AntiAlias=True)
        g.setShader(skia.GradientShader.MakeRadial(skia.Point(W / 2, 380), 320, [C(0xFFF2C6, int(200 * rec)), C(0xFFF2C6, 0)]))
        c.drawCircle(W / 2, 380, 320, g)
        draw_arabic(c, 'اللَّه', W / 2, 410, 90, VIOLET, int(255 * rec))
    near = appear(t, m, '05') * (1 - rec)
    for k in range(16):
        ang = k * 2 * math.pi / 16 + t * 0.4
        r = lerp(520, 230, near) + lerp(0, 260, rec)
        c.drawCircle(W / 2 + r * math.cos(ang) * 1.3, 390 + r * 0.7 * math.sin(ang), 6, paint(0x6A6A7A, int(170 * (1 - 0.7 * rec))))


def night_pillow(film):
    """Le soir : un oreiller, une lampe ; trois cartes s'allument (les trois sourates), puis « × 3 »."""
    def draw(c, t, d, m):
        vgrad(c, 0x2E2A50, 0x3E3868, 0, H)
        g = skia.Paint(AntiAlias=True)
        g.setShader(skia.GradientShader.MakeRadial(skia.Point(200, 300), 280, [C(0xFFE3A0, 120), C(0xFFE3A0, 0)]))
        c.drawCircle(200, 300, 280, g)
        c.drawRect(skia.Rect(140, 360, 260, 440), paint(0x8B6B47))
        poly(c, [(160, 300), (240, 300), (226, 250), (174, 250)], 0xFFE3A0)
        c.drawRect(skia.Rect(194, 300, 206, 360), paint(0x6B5136))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(80, 560, W - 80, 700), 30, 30), paint(0x6FA8DC))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(420, 480, 760, 580), 44, 44), paint(0xFFFFFF))
        names = ['الإِخْلَاص', 'الفَلَق', 'النَّاس']
        t0 = m['09'][0]
        for k, nm in enumerate(names):   # de droite à gauche : 112, 113, 114
            sc = pop(t, t0 + 0.3 + k * 0.8)
            if sc <= 0:
                continue
            x = 1000 - k * 220
            c.save(); c.translate(x, 260); c.scale(sc, sc)
            col = VIOLET if k == 2 else 0x8A7AB8
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-95, -70, 95, 70), 18, 18), paint(0xFFFDF5))
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-95, -70, 95, 70), 18, 18), paint(col, stroke=5))
            draw_arabic(c, nm, 0, 14, 36, col)
            c.restore()
        a = appear(t, m, '10', 1.2)
        if a > 0:
            for k in range(3):
                sc = pop(t, m['10'][0] + 1.6 + k * 0.5)
                if sc > 0:
                    c.save(); c.translate(560 + k * 80, 420); c.scale(sc, sc)
                    c.drawCircle(0, 0, 28, paint(0xF5A524))
                    draw_text(c, str(k + 1), -9, 12, 34, 0xFFFFFF, tf=TF_TITLE)
                    c.restore()
        stars(c, t, n=20, a=0.6, ymax=200)
    return draw


def fig_sami(c, t):
    kid(c, 640, 680, 1.05, look=0.2, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **SAMI)


def plan_nas(film):
    return [
        ('01_gateau', cake_table, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_chuchoteur', whisper_close, ['02'], 0.4, 0.6, dict(top=True)),
        ('03_sourate', mushaf_nas(film), ['03'], 0.6, 1.2, dict(iris=True, top=True)),
        ('04_protection', protection, ['04', '05', '06'], 0.6, 1.2, dict(top=True)),
        ('05_soir', night_pillow(film), ['07', '08', '09', '10'], 0.8, 1.4, dict(top=True)),
        ('06_retenir', lambda c, t, d, m: refrain(c, t, 'Avec an-Nas, je demande la protection d\'Allah.', color=VIOLET,
                                                  bg=(LAV, 0xF8F4FF), arabic=NAS[0]), ['11'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', lambda c, t, d, m: question_card(c, t, ['Une petite voix te pousse à mal faire.',
                                                                'Que peux-tu faire ?'], fig_sami),
         ['12'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Les anges =======================

def maman_yanis(c, t, d, m):
    living_room(c, t, light=0.2)
    adult(c, 760, 640, 1.1, 0xE2B08A, 0x6B4226, 0xC0504D, scarf=0x7A3B5A, look=-0.5, blink=blink_at(t, 0.8),
          bob=math.sin(t * 1.4) * 0.8)
    kid(c, 560, 640, 0.95, look=0.7, blink=blink_at(t, 0.3), bob=math.sin(t * 2), **YANIS)
    question_mark(c, 520, 330, pop(t, m['01'][0] + 1.4))


def sky_up(c, t, d, m):
    """On lève les yeux : le ciel devient lumineux. Aucune forme, seulement la lumière."""
    k = ease(t / d)
    vgrad(c, mix(0x8CC6E6, 0xEAF6FF, k), mix(0xE4F3FA, 0xFFFBEA, k))
    clouds(c, t, [(100, 420 - 300 * k, 0.9, 10), (800, 520 - 300 * k, 0.7, 8), (420, 640 - 300 * k, 0.6, 12)], a=220)
    li = appear(t, m, '03')
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(W / 2, 120), 520, [C(0xFFFFFF, int(230 * li)), C(0xFFF6D8, 0)]))
    c.drawCircle(W / 2, 120, 520, g)
    for i in range(12):
        a = math.radians(i * 30 + t * 4)
        p = skia.Path()
        p.moveTo(W / 2 + math.cos(a - 0.04) * 60, 120 + math.sin(a - 0.04) * 60)
        p.lineTo(W / 2 + math.cos(a) * 700, 120 + math.sin(a) * 700)
        p.lineTo(W / 2 + math.cos(a + 0.04) * 60, 120 + math.sin(a + 0.04) * 60)
        c.drawPath(p, paint(0xFFF6D8, int(60 * li)))
    motes(c, t, (0, 0, W, H), n=30, color=0xFFF4D0, seed=0.1)


def book_light(c, t, d, m):
    """Un Coran fermé sur son support ; un rayon de lumière descend sur lui."""
    vgrad(c, 0xEFE6D2, 0xE2D3B4)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xC9A57A))
    k = ease(t / d)
    poly(c, [(560, 0), (720, 0), (820, 520), (460, 520)], 0xFFF6D8, int(120 * k))
    c.save(); c.translate(640, 470)
    poly(c, [(-160, 60), (0, -10), (160, 60), (150, 74), (0, 6), (-150, 74)], 0x8B6B47)   # le support
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-120, -90, 120, 20), 10, 10), paint(0x1F6F4A))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-108, -78, 108, 8), 8, 8), paint(0xC9A24A, stroke=4))
    c.drawCircle(0, -35, 22, paint(0xC9A24A, stroke=4))
    c.restore()
    motes(c, t, (460, 0, 820, 520), n=16, color=0xFFF4D0, seed=0.5)


def town(c, t, dawn, gold):
    """Les toits d'une ville d'aujourd'hui, un minaret ; à l'aube, des fenêtres s'allument."""
    top = mix(mix(0x2A3F6E, 0xF7B58A, dawn), 0xF2C98A, gold)
    bot = mix(mix(0x6A5A8A, 0xFFE2B5, dawn), 0xFFE7B0, gold)
    vgrad(c, top, bot, 0, 600)
    if gold > 0:
        c.drawCircle(1050, 300, 60, paint(0xFFD27A, int(255 * gold)))
    else:
        stars(c, t, n=30, a=1 - dawn, ymax=300)
    for i, x in enumerate(range(-20, W, 120)):
        h = 120 + (i * 53) % 140
        col = mix(mix(0x2B2F4E, 0xE8C9A0, dawn), 0xF0D3A4, gold)
        c.drawRect(skia.Rect(x, 560 - h, x + 104, 600), paint(col))
        for r in range(int(h / 40)):
            for k in range(2):
                if (i * 5 + r * 3 + k) % 3 == 0:
                    lit = clamp01(dawn * 2 - ((i + r) % 4) * 0.25) * (1 - gold)
                    c.drawRect(skia.Rect(x + 18 + k * 46, 560 - h + 20 + r * 40, x + 40 + k * 46, 560 - h + 40 + r * 40),
                               paint(mix(0x3A3F5E, 0xFFD27A, lit)))
    # le minaret
    mc = mix(mix(0x30365A, 0xF2E2C4, dawn), 0xF7E6C6, gold)
    c.drawRect(skia.Rect(600, 240, 650, 600), paint(mc))
    c.drawRect(skia.Rect(590, 300, 660, 316), paint(mc))
    poly(c, [(596, 240), (654, 240), (625, 190)], mc)
    c.drawRect(skia.Rect(0, 600, W, H), paint(mix(0x22263E, 0xD9C3A0, max(dawn, gold))))


def dawn_asr(c, t, d, m):
    """L'aube, puis le 'asr : la même ville sous deux lumières."""
    t_asr = m['07'][0] + (m['07'][1] - m['07'][0]) * 0.55
    dawn = clamp01(t / max(t_asr, 1))
    gold = clamp01((t - t_asr) / 1.5)
    town(c, t, ease(dawn), ease(gold))
    birds(c, t, n=3, y=200, speed=40, color=0x3A3A4A, seed=6)


def rise(c, t, d, m):
    """La lumière monte vers le ciel ; puis un silence avant la réponse."""
    k = ease(t / d)
    vgrad(c, mix(0x9FD0E6, 0x5E7FC0, k), mix(0xFFF0C8, 0xBFD8F2, k))
    for i in range(24):
        f = ((t * 0.25 + i / 24) % 1)
        x = 200 + (i * 173) % 880
        c.drawCircle(x, H - f * (H + 40), 3 + 3 * (1 - f), paint(0xFFF6D8, int(230 * (1 - f))))
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(W / 2, -80), 520, [C(0xFFFFFF, 200), C(0xFFFFFF, 0)]))
    c.drawCircle(W / 2, -80, 520, g)


def two_mats(c, t, d, m):
    """Deux tapis de prière côte à côte, un grand et un petit, dans la lumière."""
    living_room(c, t, light=0.5 + 0.5 * ease(t / d))
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xD9C3A0))
    for x0, w, col in ((380, 300, 0x1F6F4A), (720, 190, 0x8E3B46)):
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x0, 520, x0 + w, 690), 8, 8), paint(col))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x0 + 12, 532, x0 + w - 12, 678), 6, 6), paint(0xE2B45A, stroke=3))
        poly(c, [(x0 + w / 2 - 30, 560), (x0 + w / 2 + 30, 560), (x0 + w / 2, 530)], 0xE2B45A)
    motes(c, t, (300, 300, 1000, 700), n=20, color=0xFFF4D0, seed=0.9)


def fig_yanis(c, t):
    kid(c, 640, 680, 1.05, look=0.2, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **YANIS)


def plan_anges(film):
    return [
        ('01_salon', maman_yanis, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_lumiere', sky_up, ['02', '03', '04'], 0.6, 1.0, dict(top=True)),
        ('03_coran', book_light, ['05'], 0.6, 1.0, dict(top=True)),
        ('04_ville', dawn_asr, ['06', '07'], 0.6, 1.2, dict(top=True)),
        ('05_monter', rise, ['08', '09', '10'], 0.6, 2.0, dict(top=True)),
        ('06_tapis', two_mats, ['11', '12'], 0.6, 1.2, dict(top=True)),
        ('07_retenir', lambda c, t, d, m: refrain(c, t, 'Que les anges me trouvent en prière\u00a0!', color=FOI, bg=FOI_BG),
         ['13'], 0.6, 1.8, dict(no_caption=True)),
        ('08_question', lambda c, t, d, m: question_card(c, t, ['Comment les anges trouvent-ils', 'les croyants ?'],
                                                         fig_yanis), ['14'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Chez Halima =======================

def camel(c, x, y, s, t, col=0xC99A6B, flip=False, walk=None):
    """Une chamelle de profil, sans selle ni cavalier."""
    c.save(); c.translate(x, y); c.scale(-s if flip else s, s)
    a = 14 * math.sin(walk) if walk is not None else 0
    for k, lx in enumerate((-50, -30, 40, 60)):
        c.save(); c.translate(lx, -70); c.rotate(a if k % 2 else -a)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-6, 0, 6, 72), 6, 6), paint(mix(col, 0x000000, 0.15)))
        c.restore()
    c.drawOval(skia.Rect(-80, -130, 90, -60), paint(col))
    c.drawOval(skia.Rect(-40, -165, 40, -100), paint(col))     # la bosse
    p = skia.Path()   # le cou et la tête
    p.moveTo(70, -110); p.cubicTo(110, -140, 100, -190, 120, -200); p.lineTo(150, -195); p.lineTo(150, -180)
    p.cubicTo(130, -180, 125, -140, 90, -80); p.close()
    c.drawPath(p, paint(col))
    c.drawCircle(136, -194, 3, paint(INK))
    c.restore()


def donkey(c, x, y, s, t, col=0x9A8C80, walk=None):
    """Une petite ânesse de profil, sans cavalier."""
    c.save(); c.translate(x, y); c.scale(s, s)
    a = 20 * math.sin(walk) if walk is not None else 0
    for k, lx in enumerate((-36, -22, 26, 40)):
        c.save(); c.translate(lx, -50); c.rotate(a if k % 2 else -a)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-5, 0, 5, 50), 5, 5), paint(mix(col, 0x000000, 0.2)))
        c.restore()
    c.drawOval(skia.Rect(-55, -95, 60, -45), paint(col))
    p = skia.Path()
    p.moveTo(45, -85); p.lineTo(75, -120); p.lineTo(100, -105); p.lineTo(95, -95); p.lineTo(60, -60); p.close()
    c.drawPath(p, paint(col))
    c.drawOval(skia.Rect(70, -150, 82, -112), paint(col))      # les oreilles
    c.drawOval(skia.Rect(80, -146, 92, -110), paint(col))
    c.drawCircle(88, -108, 2.5, paint(INK))
    c.drawLine(-55, -80, -70, -50, paint(col, stroke=4))      # la queue
    c.restore()


def party(c, t, d, m):
    """L'anniversaire : Léo et sa console au centre, deux amis autour ; Ayoub seul ; Inès hésite."""
    vgrad(c, 0xFBEFE0, 0xF3E1C8, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xD9C3A0))
    for k in range(13):   # une guirlande de fanions
        x = 60 + k * 95
        y = 70 + 18 * math.sin(k * math.pi / 2.0) ** 2
        poly(c, [(x, y), (x + 60, y), (x + 30, y + 46)], (0xE8705F, 0xF2C14E, 0x4C7BD0, 0x5FA36B)[k % 4])
    c.drawLine(40, 74, W - 40, 74, paint(0x9C7A52, stroke=3))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(160, 470, 640, 492), 8, 8), paint(0xB5804D))   # table
    c.drawRect(skia.Rect(180, 492, 196, 640), paint(0x8D6440))
    c.drawRect(skia.Rect(604, 492, 620, 640), paint(0x8D6440))
    cake(c, 300, 468, 0.6)
    for k, col in enumerate((0xE8705F, 0x4C7BD0, 0xF2C14E)):   # ballons
        y = 170 + 10 * math.sin(t * 1.3 + k)
        c.drawLine(480 + k * 60, y + 40, 470 + k * 60, 470, paint(0x8A8A8A, stroke=2))
        c.drawOval(skia.Rect(455 + k * 60, y - 40, 505 + k * 60, y + 40), paint(col))
    kid(c, 400, 660, 0.85, look=0.3, blink=blink_at(t, 0.3), mood='happy', **LEO)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(370, 560, 430, 590), 10, 10), paint(0x2E3440))   # la console
    kid(c, 280, 660, 0.8, look=0.8, blink=blink_at(t, 1.1), mood='happy', **ADAM)
    kid(c, 520, 660, 0.8, look=-0.8, blink=blink_at(t, 2.0), mood='happy', **NOUR)
    kid(c, 1080, 660, 0.85, look=-0.6, blink=blink_at(t, 0.9), mood='sad', **AYOUB)
    hes = math.sin(t * 1.6)
    kid(c, 800, 660, 0.85, look=hes, blink=blink_at(t, 1.7), **INES)
    question_mark(c, 800, 360, pop(t, m['01'][1] - 1.8))


def drought(c, t, d, m, animals=True, pan=0.0):
    """Le désert, une année de sécheresse : terre craquelée ; au loin des tentes et des montures, sans cavaliers."""
    desert(c, t, light=0.7, pan=pan)
    for k in range(18):   # craquelures
        x, y = (k * 211) % W, 520 + (k * 67) % 180
        p = skia.Path(); p.moveTo(x, y); p.lineTo(x + 30, y + 12); p.lineTo(x + 52, y + 4); p.lineTo(x + 80, y + 18)
        c.drawPath(p, paint(0xB98E5E, stroke=3))
    for i in range(3):   # herbes sèches
        x = 160 + i * 400
        for k in range(5):
            c.drawLine(x + k * 6, 640, x + k * 6 - 8 + k * 4, 612, paint(0xA8875A, stroke=3))
    tent(c, 980 - pan * 0.3, 500, 0.7, 0xA9826A, 0x8A6650)
    tent(c, 1140 - pan * 0.3, 490, 0.55, 0xA9826A, 0x8A6650)
    if animals:
        for k in range(4):
            camel(c, 260 + k * 110 - pan * 0.5, 520, 0.35, t, flip=True, walk=t * 3 + k)
        donkey(c, 720 - pan * 0.5, 520, 0.45, t, walk=t * 3)


def mecca_scene(c, t, d, m):
    mecca(c, t, pan=40 * ease(t / d))


def caravan(c, t, d, m):
    drought(c, t, d, m, pan=80 * ease(t / d))
    a = appear(t, m, '04')
    if a > 0:   # « Parmi elles, Halima » : la petite ânesse s'éclaire, rien d'autre
        g = skia.Paint(AntiAlias=True)
        g.setShader(skia.GradientShader.MakeRadial(skia.Point(720 - 40, 470), 120, [C(0xFFF2C6, int(160 * a)), C(0xFFF2C6, 0)]))
        c.drawCircle(720 - 40, 470, 120, g)


def cradle(c, t, d, m):
    """Un berceau en osier vide, à l'ombre d'un mur de La Mecque."""
    vgrad(c, 0xF3E3C3, 0xE9D2A8, 0, 500)
    c.drawRect(skia.Rect(0, 500, W, H), paint(0xDCC294))
    c.drawRect(skia.Rect(0, 0, 420, 520), paint(0xE6CFA4))   # l'ombre d'un mur
    poly(c, [(420, 0), (520, 0), (520, 520), (420, 520)], 0xD8BF92)
    c.save(); c.translate(640, 560)
    c.drawOval(skia.Rect(-180, -90, 180, 40), paint(0xC79A5E))
    for k in range(9):
        c.drawLine(-160 + k * 40, -70, -150 + k * 40, 30, paint(0xA87C45, stroke=4))
    c.drawOval(skia.Rect(-160, -100, 160, -50), paint(0xEBD9B8))   # l'intérieur, vide
    c.drawOval(skia.Rect(-120, -92, 0, -62), paint(0xFFFFFF, 200))  # un petit linge plié
    c.restore()
    k = appear(t, m, '07')
    for i in range(3):   # des pas qui s'éloignent
        c.drawOval(skia.Rect(900 + i * 90, 620 - i * 20, 920 + i * 90, 632 - i * 20), paint(0xC4925A, int(200 * k)))


def lone_donkey(c, t, d, m):
    """Une seule ânesse attachée ; les autres sont parties (des traces au loin)."""
    drought(c, t, d, m, animals=False)
    c.drawRect(skia.Rect(560, 470, 570, 560), paint(0x7A5A3A))   # le piquet
    c.drawLine(565, 490, 640, 500, paint(0x8A6A4A, stroke=3))
    donkey(c, 680, 600, 0.9, t)
    for i in range(10):
        c.drawOval(skia.Rect(900 + i * 34, 600 - i * 12, 912 + i * 34, 606 - i * 12), paint(0xC4925A))


def milk(c, t, d, m):
    """Le soir, la vieille chamelle près de la tente ; le seau se remplit de lait."""
    k0 = m['12'][0]
    desert(c, t, light=0.9, sun=0.1)
    c.drawRect(skia.Rect(0, 0, W, H), paint(0xF7A25A, 40))
    tent(c, 300, 600, 1.4, 0xC99A6B, 0xA97E55)
    camel(c, 760, 640, 0.95, t, col=0xB98A5E)
    fill = clamp01((t - k0 - 0.8) / max(m['12'][1] - k0, 1))
    c.save(); c.translate(860, 650)
    c.drawRect(skia.Rect(-50, -70, 50, 0), paint(0x9C7A52))
    c.drawRect(skia.Rect(-44, -70 * fill, 44, -4), paint(0xFFFDF5))
    c.drawOval(skia.Rect(-50, -78, 50, -62), paint(0x7A5A3A, stroke=4))
    c.restore()
    if 0 < fill < 1:
        c.drawLine(860, 520, 860, 650 - 70 * fill, paint(0xFFFDF5, stroke=6))


def race(c, t, d, m):
    """La petite ânesse file en tête ; les autres montures, loin derrière."""
    pan = t * 160
    desert(c, t, light=0.8)
    for k in range(5):   # le sable qui défile
        x = (W - (pan * 1.4 + k * 300) % (W + 200))
        c.drawOval(skia.Rect(x, 620 + k * 14, x + 120, 630 + k * 14), paint(0xD9B27E))
    for k in range(3):
        camel(c, 200 + k * 120 - 40 * ease(t / d), 600, 0.4, t, flip=False, walk=t * 4 + k)
    donkey(c, 860 + 40 * ease(t / d), 640, 0.85, t, walk=t * 14)
    for k in range(6):   # la poussière derrière elle
        f = ((t * 2 + k / 6) % 1)
        c.drawCircle(780 - f * 120, 630 - f * 20, 10 + 14 * f, paint(0xE9D2A8, int(200 * (1 - f))))


def fig_ines(c, t):
    kid(c, 640, 680, 1.05, look=0.2, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **INES)


def plan_halima(film):
    return [
        ('01_anniversaire', party, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_mecque', mecca_scene, ['02'], 0.6, 0.6, dict(top=True)),
        ('03_secheresse', caravan, ['03', '04', '05'], 0.6, 0.8, dict(top=True)),
        ('04_berceau', cradle, ['06', '07'], 0.6, 1.0, dict(top=True)),
        ('05_seule', lone_donkey, ['08', '09', '10'], 0.6, 1.0, dict(top=True)),
        ('06_lait', milk, ['11', '12'], 0.6, 1.2, dict(top=True)),
        ('07_course', race, ['13'], 0.4, 1.6, dict(top=True)),
        ('08_retenir', lambda c, t, d, m: refrain(c, t, 'Halima a choisi l\'orphelin : la baraka est venue.', color=SIRA,
                                                  bg=SIRA_BG), ['14'], 0.6, 1.8, dict(no_caption=True)),
        ('09_question', lambda c, t, d, m: question_card(c, t, ['Personne ne prend le petit orphelin.', 'Que fait Halima ?'],
                                                         fig_ines), ['15'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'croire-allah-entend-voit': plan_entend, 'coran-an-nas': plan_nas, 'croire-les-anges': plan_anges,
         'sira-chez-halima': plan_halima}

if __name__ == '__main__':
    video = sys.argv[1]
    film = Film(video)
    scenes = film.build(PLANS[video](film))
    if sys.argv[2] == 'frames':
        from kit import save_png
        os.makedirs('/tmp/vid/frames', exist_ok=True)
        for s in scenes:
            for f in (0.3, 0.85):
                save_png(s, s.duration * f, f'/tmp/vid/frames/{video}_{s.name}_{f}.png')
        print(round(sum(s.duration for s in scenes), 1), 's')
    else:
        amb = []
        t = 0
        for s in scenes:   # léger vent sur les scènes du désert d'autrefois
            if any(k in s.name for k in ('route', 'palais', 'lumiere', 'marche', 'mecque', 'secheresse', 'seule',
                                         'lait', 'course')):
                amb.append((t, t + s.duration))
            t += s.duration
        film.render(f'/tmp/vid/out_{video}', f'/tmp/vid/{video}.mp4', ambiance=amb)
