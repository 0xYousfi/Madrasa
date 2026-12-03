"""Le jeune arbre, série 1 — d'après docs/storyboards/<id>.md.
Usage : python3 v_jeune_arbre_1.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni compagnon, ni personne de l'histoire sainte n'est montré,
pas même une main ou une silhouette. On montre les lieux, les objets, la lumière.
Seuls les enfants et les parents d'aujourd'hui sont dessinés."""
import json
import math
import os
import sys

import skia

from decors import adult, appear, mecca, question_card, refrain
from film import DEPOT, Film
from kit import (W, H, C, INK, TF_TITLE, birds, blink_at, clamp01, draw_arabic, draw_text, ease, hills, kid, lerp,
                 measure, mix, motes, paint, palm, poly, pop, vgrad)
from v_coran_al_ikhlas import desert
from v_croire_allah_unique import stars
from v_pousse_1 import INES, LINA, VIOLET, LAV, SIRA, SIRA_BG, camel, question_mark, town, verse_times, book_light, heart
from v_pousse_2 import BON, BON_BG, PRAT, PRAT_BG, fig, medina

FOI, FOI_BG = 0x2F5DA8, (0xE4ECFA, 0xF6F9FE)
RAYAN = dict(skin=0xC48E66, hair=0x1E1611, shirt=0x3E8FC4, pants=0x34506B)
HAMZA = dict(skin=0xE2B08A, hair=0x3B2A20, shirt=0xE0893A, pants=0x2E4A66)
SOFIA = dict(skin=0xE7B48C, hair=0x6B4226, shirt=0x5FA36B, pants=0x4A3F7A, hair_style='long')
MAMAN = dict(skin=0xB98260, hair=0x24170F, shirt=0x8E6CC9, pants=0x4A4466, scarf=0x2F5DA8)


def glow(c, x, y, r, color=0xFFF2C6, a=200):
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(x, y), r, [C(color, int(a)), C(color, 0)]))
    c.drawCircle(x, y, r, g)


def label(c, text, x, y, size, color, a=1.0, arabic=False):
    if a <= 0:
        return
    if arabic:
        draw_arabic(c, text, x, y, size, color, int(255 * a))
    else:
        draw_text(c, text, x - measure(text, size, TF_TITLE) / 2, y, size, color, tf=TF_TITLE, a=int(255 * a))


# ======================= Les livres révélés =======================

def shelf(c, t, d, m):
    vgrad(c, 0xF3EBDD, 0xE8DCC4)
    c.drawRect(skia.Rect(0, 560, W, H), paint(0xB98E62))
    cols = (0xC0504D, 0x2F5DA8, 0xF2C14E, 0x5FA36B, 0x8E6CC9, 0xE0893A, 0x3E8FC4)
    for r, y in enumerate((150, 300, 450)):
        c.drawRect(skia.Rect(80, y + 10, 760, y + 26), paint(0x8B6B47))
        x = 100
        k = r * 3
        while x < 730:
            w = 26 + (k * 7) % 18
            h = 90 + (k * 13) % 40
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x, y + 10 - h, x + w, y + 10), 4, 4), paint(cols[k % len(cols)]))
            x += w + 6
            k += 1
    # le Coran sur son support, à part
    c.save(); c.translate(1000, 520)
    poly(c, [(-130, 50), (0, -8), (130, 50), (120, 62), (0, 4), (-120, 62)], 0x8B6B47)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-96, -76, 96, 16), 10, 10), paint(0x1F6F4A))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-86, -66, 86, 6), 8, 8), paint(0xC9A24A, stroke=4))
    c.restore()
    glow(c, 1000, 470, 160, a=120 * appear(t, m, '01', 2.5))
    kid(c, 820, 690, 1.0, look=0.6, blink=blink_at(t, 0.2), bob=math.sin(t * 2), **LINA)
    question_mark(c, 860, 400, pop(t, m['01'][1] - 1.2) if '01' in m else 1)


def night_sky(c, t, d, m):
    vgrad(c, 0x0E1A3A, 0x2F4A80, 0, 520)
    stars(c, t, n=70, ymax=480)
    hills(c, 520, 40, 0x1A2546, phase=0.5, n=3)
    c.drawRect(skia.Rect(0, 540, W, H), paint(0x1A2546))
    # des chemins de lumière qui descendent du ciel vers la terre (les messagers ne sont pas montrés)
    for k, x in enumerate((260, 520, 780, 1040)):
        a = appear(t, m, '02', 0.6 + k * 0.5)
        if a > 0:
            glow(c, x, 540, 90, a=160 * a)
            c.drawLine(x, 0, x, 540, paint(0xFFF2C6, int(50 * a), stroke=6))
    b = appear(t, m, '03', 0.3)
    if b > 0:   # « à certains, un livre » : deux lumières deviennent plus fortes
        for x in (520, 1040):
            glow(c, x, 500, 150, a=200 * b)


BOOKS = (('التَّوْرَاة', 'Tawrat', 'Moussa', '04'), ('الزَّبُور', 'Zabour', 'Dawoud', '05'), ('الإِنْجِيل', 'Injil', "'Issa", '06'))


def four_lights(c, t, d, m, quran=False):
    vgrad(c, 0x1B2A55, mix(0x4A5F9A, 0xF0C98A, 0.3 if quran else 0), 0, H)
    stars(c, t, n=50, ymax=300)
    for k, (ar, fr, who, rid) in enumerate(BOOKS):
        a = appear(t, m, rid) if not quran else 1.0
        x = 220 + k * 280
        if a <= 0:
            continue
        glow(c, x, 330, 120, a=170 * a)
        c.drawCircle(x, 330, 34 * a, paint(0xFFF2C6))
        label(c, ar, x, 470, 46, 0xFFF2C6, a, arabic=True)
        label(c, fr + ' · ' + who, x, 530, 30, 0xDDE6FF, a)
    if quran:
        k = appear(t, m, '08', -0.3)
        x = 1060
        glow(c, x, 330, 220, a=230 * k)
        c.drawCircle(x, 330, 60 * k, paint(0xFFF6D8))
        label(c, 'القُرْآن', x, 480, 64, 0xFFF6D8, k, arabic=True)
        # verset après verset : de petites lumières descendent
        v = appear(t, m, '09')
        if v > 0:
            for j in range(6):
                f = (t * 0.35 + j / 6) % 1
                c.drawCircle(x + 24 * math.sin(j * 2.1), 60 + f * 230, 6, paint(0xFFF6D8, int(220 * v * (1 - f))))


def plan_livres(film):
    return [
        ('01_bibliotheque', shelf, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_ciel', night_sky, ['02', '03'], 0.6, 0.8, dict(top=True)),
        ('03_livres', lambda c, t, d, m: four_lights(c, t, d, m), ['04', '05', '06'], 0.4, 0.8, dict(top=True)),
        ('04_coran', lambda c, t, d, m: four_lights(c, t, d, m, quran=True), ['07', '08', '09'], 0.6, 1.4, dict(top=True)),
        ('05_garde', book_light, ['10', '11', '12'], 0.6, 1.0, dict(top=True)),
        ('06_retenir', lambda c, t, d, m: refrain(c, t, 'Allah a envoyé des livres : le dernier, c\'est le Coran.', color=FOI,
                                                  bg=FOI_BG, arabic='القُرْآن'), ['13'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', lambda c, t, d, m: question_card(c, t, ['Quel livre Allah a-t-Il donné', 'au Prophète Muhammad ﷺ ?'],
                                                         fig(LINA)), ['14'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= L'adhan =======================

def window_dawn(c, t, d, m, listen=False):
    town(c, t, 0.75, 0.0)
    # le cadre de la fenêtre, vu de l'intérieur
    for r in (skia.Rect(0, 0, W, 90), skia.Rect(0, 640, W, H), skia.Rect(0, 0, 110, H), skia.Rect(W - 110, 0, W, H)):
        c.drawRect(r, paint(0xF1E4CC))
    c.drawRect(skia.Rect(630, 90, 650, 640), paint(0xE6D5B5))
    c.drawRect(skia.Rect(110, 600, W - 110, 640), paint(0xD9C3A0))
    kid(c, 330, 720, 1.1, back=True, bob=math.sin(t * 2), **RAYAN)
    if listen or '01' in m:
        k = appear(t, m, '01', 1.5) if '01' in m else 1.0
        for r in range(3):
            rr = 30 + r * 28 + ((t * 30) % 28)
            q = skia.Path()
            q.addArc(skia.Rect(625 - rr, 230 - rr, 625 + rr, 230 + rr), -60, 120)
            c.drawPath(q, paint(0xFFFFFF, int(170 * k * (1 - rr / 115)), stroke=4))
            q = skia.Path()
            q.addArc(skia.Rect(625 - rr, 230 - rr, 625 + rr, 230 + rr), 120, 120)
            c.drawPath(q, paint(0xFFFFFF, int(170 * k * (1 - rr / 115)), stroke=4))


def bell(c, x, y, s, a):
    c.save(); c.translate(x, y); c.scale(s, s)
    p = skia.Path()
    p.moveTo(-60, 40); p.cubicTo(-60, -20, -40, -80, 0, -80); p.cubicTo(40, -80, 60, -20, 60, 40); p.close()
    c.drawPath(p, paint(0xC9A24A, int(255 * a)))
    c.drawCircle(0, 50, 14, paint(0x8B6B2A, int(255 * a)))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-70, 34, 70, 46), 6, 6), paint(0xB08A38, int(255 * a)))
    c.restore()


def horn(c, x, y, s, a):
    c.save(); c.translate(x, y); c.scale(s, s)
    p = skia.Path()
    p.moveTo(-90, -10); p.cubicTo(-20, -30, 40, -40, 90, -80); p.lineTo(100, -20); p.cubicTo(40, -10, -20, 10, -90, 8); p.close()
    c.drawPath(p, paint(0xE8D8B8, int(255 * a)))
    c.drawPath(p, paint(0xB89A6A, int(255 * a), stroke=4))
    c.restore()


def bell_horn(c, t, d, m):
    vgrad(c, 0xF6E7C8, 0xEAD3A8)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xD8B98A))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(240, 470, 1040, 540), 30, 30), paint(0xBFA27A))
    a = appear(t, m, '04')
    b = appear(t, m, '05')
    fade = 1 - clamp01((t - (d - 1.4)) / 1.0)
    bell(c, 460, 400 + 6 * math.sin(t * 6) * a, 1.0, a * fade)
    horn(c, 820, 440, 1.0, b * fade)


def roof_sunrise(c, t, d, m):
    k = ease(clamp01((t - (m['07'][0] if '07' in m else 0)) / 3))
    vgrad(c, mix(0x5A6AA0, 0x9FD0E6, k), mix(0xF2B8A0, 0xFFF0C8, k), 0, 470)
    sy = 470 - 200 * k
    glow(c, 640, sy, 300, a=200)
    c.drawCircle(640, sy, 60, paint(0xFFE7A0))
    for k2, x in enumerate((90, 1180)):
        palm(c, x, 480, 170, t, seed=k2)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE8CB98))
    c.drawRect(skia.Rect(300, 380, 980, 720), paint(0xE6C9A0))
    c.drawRect(skia.Rect(290, 368, 990, 388), paint(0xC9A877))
    for x in (420, 600, 780):
        c.drawRect(skia.Rect(x, 470, x + 60, 540), paint(0x5A3E2A))
    motes(c, t, (300, 200, 980, 470), n=16, color=0xFFF4D0, seed=0.7)


def minaret(c, t, d, m):
    town(c, t, 1.0, 0.4)
    birds(c, t, n=4, y=180, speed=40, color=0x3A3A4A, seed=3)
    a = appear(t, m, '09')
    if a > 0:
        c.save(); c.translate(W / 2, 140); s = pop(t, m['09'][0])
        c.scale(s, s)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-230, -70, 230, 50), 30, 30), paint(0xFFFFFF, 230))
        draw_arabic(c, 'اللَّهُ أَكْبَرُ', 0, 20, 64, PRAT)
        c.restore()


def plan_adhan(film):
    return [
        ('01_fenetre', window_dawn, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_medine', lambda c, t, d, m: medina(c, t, mosque=True, door=0.0), ['02', '03'], 0.6, 0.6, dict(top=True)),
        ('03_cloche', bell_horn, ['04', '05'], 0.4, 1.4, dict(top=True)),
        ('04_toit', roof_sunrise, ['06', '07'], 0.6, 1.6, dict(top=True)),
        ('05_minaret', minaret, ['08', '09'], 0.6, 1.0, dict(top=True)),
        ('06_ecoute', lambda c, t, d, m: window_dawn(c, t, d, m, listen=True), ['10', '11'], 0.6, 1.0, dict(top=True)),
        ('07_retenir', lambda c, t, d, m: refrain(c, t, 'J\'entends l\'adhan, je le répète.', color=PRAT, bg=PRAT_BG,
                                                  arabic='اللَّهُ أَكْبَرُ'), ['12'], 0.6, 1.8, dict(no_caption=True)),
        ('08_question', lambda c, t, d, m: question_card(c, t, ['Que fait-on', 'quand on entend l\'adhan ?'], fig(RAYAN)),
         ['13'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Al-Kawthar =======================

KAWTHAR = json.load(open(f'{DEPOT}/assets/quran/108.json'))['verses']
KAWTHAR = [v if isinstance(v, str) else v.get('text', v.get('ar', '')) for v in KAWTHAR]


def gift(c, t, d, m):
    vgrad(c, 0xFFF1D6, 0xFFF9EC)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xE8C9A0))
    c.drawRect(skia.Rect(500, 510, 1180, 540), paint(0x8B6B47))
    o = ease(clamp01((t - 1.0) / 1.2))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(760, 380, 960, 510), 10, 10), paint(0x8E6CC9))
    c.drawRect(skia.Rect(848, 380, 872, 510), paint(0xF2C14E))
    c.save(); c.translate(860, 380 - 60 * o); c.rotate(-12 * o)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-110, -30, 110, 4), 8, 8), paint(0x7A58B5))
    c.drawRect(skia.Rect(-12, -30, 12, 4), paint(0xF2C14E))
    c.drawOval(skia.Rect(-50, -60, 0, -28), paint(0xF2C14E)); c.drawOval(skia.Rect(0, -60, 50, -28), paint(0xF2C14E))
    c.restore()
    motes(c, t, (760, 240, 960, 400), n=int(14 * o) + 1, color=0xF5A524, seed=0.2)
    kid(c, 420, 690, 1.1, look=0.5, blink=blink_at(t, 0.4), bob=math.sin(t * 2), mood='happy', **HAMZA)
    question_mark(c, 460, 360, pop(t, m['01'][1] - 1.0) if '01' in m else 1)


def three_lines(c, t, d, m):
    vgrad(c, LAV, 0xF8F4FF)
    for k, v in enumerate(KAWTHAR):
        a = appear(t, m, '02', 1.0 + k * 0.6)
        c.save(); c.translate(W / 2, 250 + k * 120); s = 0.6 + 0.4 * a
        c.scale(s, s)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-470, -70, 470, 30), 24, 24), paint(0xFFFFFF, int(230 * a)))
        draw_arabic(c, v, 0, 10, 40, VIOLET, int(255 * a))
        c.restore()
        label(c, str(k + 1), 230, 262 + k * 120, 40, 0xC9A24A, a)


def mushaf_kawthar(film):
    def draw(c, t, d, m):
        vgrad(c, LAV, 0xF8F4FF)
        vt = verse_times(film, '05', m)
        c.save(); c.translate(W / 2, 400); c.scale(0.9, 0.9)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-420, -220, 420, 220), 12, 12), paint(0xFFFDF5))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-402, -202, 402, 202), 10, 10), paint(0xC9A24A, stroke=5))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-180, -192, 180, -148), 20, 20), paint(VIOLET))
        draw_arabic(c, 'سُورَةُ الكَوْثَرِ', 0, -158, 28, 0xFFFFFF)
        for k, v in enumerate(KAWTHAR):
            y = -70 + k * 90
            on = vt and vt[k][0] - 0.1 <= t <= vt[k][1] + 0.2
            if on:
                c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-385, y - 52, 385, y + 18), 12, 12), paint(0xF5E7B8))
            draw_arabic(c, v, 0, y, 34, 0x1D2B24 if (vt and (t > vt[k][0] or t < vt[0][0])) else 0x9A93A8)
        c.restore()
    return draw


def wonder(c, t, d, m):
    medina(c, t, mosque=True, door=0.0)
    for k, rid in enumerate(('06', '07')):
        question_mark(c, 560 + k * 160, 200 - k * 30, pop(t, m[rid][0] + 0.3) if rid in m else 1)


def river(c, t, d, m):
    vgrad(c, 0xBFE3F5, 0xF4FBFF, 0, 420)
    glow(c, 640, 160, 420, color=0xFFFBEA, a=200)
    hills(c, 420, 50, 0x9FD3A0, phase=0.3, n=3)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0x8CC98E))
    p = skia.Path()
    p.moveTo(520, 430); p.cubicTo(600, 520, 380, 600, 460, H); p.lineTo(900, H); p.cubicTo(760, 600, 860, 520, 700, 430); p.close()
    c.drawPath(p, paint(0x7FC4E6))
    for k in range(8):   # reflets qui coulent
        f = (t * 0.25 + k / 8) % 1
        x = lerp(610, 680, f) + 60 * math.sin(k)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 24, 430 + f * 290, x + 24, 436 + f * 290), 3, 3), paint(0xFFFFFF, int(200 * (1 - f))))
    for k, (x, y) in enumerate(((220, 470), (330, 520), (1000, 470), (1110, 540), (160, 600), (1180, 620))):
        c.drawRect(skia.Rect(x - 8, y - 80, x + 8, y), paint(0x8B6B47))
        for j in range(5):
            c.drawCircle(x + 34 * math.cos(j * 1.3), y - 100 + 22 * math.sin(j * 1.3), 36, paint(0x6FB46A))
        for j in range(6):
            c.drawCircle(x + 40 * math.cos(j + k), y - 100 + 30 * math.sin(j * 2 + k), 7, paint(0xFFD3E0))
    motes(c, t, (0, 100, W, 500), n=24, color=0xFFFFFF, seed=0.4)
    b = appear(t, m, '09', 0.3)
    if b > 0:
        glow(c, 640, 520, 260, color=0xFFF2C6, a=150 * b)


def prayer_mat(c, t, d, m):
    vgrad(c, 0xF6EEDD, 0xEEDFC4)
    c.drawRect(skia.Rect(0, 560, W, H), paint(0xC9A57A))
    c.drawRect(skia.Rect(860, 120, 1120, 420), paint(0xBFE3F5))
    c.drawRect(skia.Rect(860, 120, 1120, 420), paint(0xE6D5B5, stroke=14))
    poly(c, [(860, 420), (1120, 420), (780, 720), (420, 720)], 0xFFF6D8, 70)
    k = ease(clamp01(t / 2))
    c.save(); c.translate(640, 640); c.scale(1, 0.35)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-170, -300 * k, 170, 300), 14, 14), paint(0x2F7D5B))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-150, -280 * k, 150, 280), 12, 12), paint(0xC9A24A, stroke=6))
    c.restore()
    for k2 in range(3):
        a = appear(t, m, '12', 0.3 + k2 * 0.5)
        if a > 0:
            heart(c, 400 + k2 * 240, 280, 0.5 * a, 0xE8705F)


def plan_kawthar(film):
    return [
        ('01_cadeau', gift, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_trois', three_lines, ['02'], 0.6, 1.2, dict(top=True)),
        ('03_medine', lambda c, t, d, m: medina(c, t, mosque=True, door=0.0), ['03', '04'], 0.6, 0.6, dict(top=True)),
        ('04_sourate', mushaf_kawthar(film), ['05'], 0.6, 1.0, dict(iris=True, top=True)),
        ('05_question', wonder, ['06', '07'], 0.4, 1.2, dict(top=True)),
        ('06_fleuve', river, ['08', '09'], 0.6, 1.6, dict(top=True)),
        ('07_priere', prayer_mat, ['10', '11', '12'], 0.6, 1.0, dict(top=True)),
        ('08_retenir', lambda c, t, d, m: refrain(c, t, 'Allah me donne beaucoup : je Le remercie en priant.', color=VIOLET,
                                                  bg=(LAV, 0xF8F4FF), arabic=KAWTHAR[0]), ['13'], 0.6, 1.8, dict(no_caption=True)),
        ('09_question', lambda c, t, d, m: question_card(c, t, ['Qu\'est-ce', 'qu\'al-Kawthar ?'], fig(HAMZA)),
         ['14'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Garder un secret =======================

def secret_box(c, x, y, s, a=1.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-70, -60, 70, 30), 10, 10), paint(0xE8705F, int(255 * a)))
    c.drawRect(skia.Rect(-10, -60, 10, 30), paint(0xFFFFFF, int(255 * a)))
    c.drawOval(skia.Rect(-40, -86, 0, -58), paint(0xFFFFFF, int(255 * a)))
    c.drawOval(skia.Rect(0, -86, 40, -58), paint(0xFFFFFF, int(255 * a)))
    c.restore()


def bench(c, t, d, m):
    vgrad(c, 0xBFE3F5, 0xF4FBFF, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xC9C2B4))
    c.drawRect(skia.Rect(0, 300, W, 470), paint(0xE8D8C0))
    for x in range(40, W, 160):
        c.drawRect(skia.Rect(x, 330, x + 110, 420), paint(0xBFE3F5))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(640, 540, 1100, 566), 8, 8), paint(0x8B5E3C))
    for x in (680, 1050):
        c.drawRect(skia.Rect(x, 566, x + 16, 640), paint(0x6E4A2E))
    secret_box(c, 900, 540, 0.9)
    kid(c, 470, 700, 1.05, look=0.6, blink=blink_at(t, 0.3), bob=math.sin(t * 2), **INES)
    for k in range(2):
        question_mark(c, 200 + k * 120, 300 - k * 40, pop(t, m['01'][0] + 3.0 + k * 0.4) if '01' in m else 1)


def alley_games(c, t, d, m):
    medina(c, t, door=0.0)
    cols = (0x3E8FC4, 0xE8705F, 0xF2C14E, 0x5FA36B)
    for k in range(7):
        x = 360 + k * 70 + 6 * math.sin(t * 0.8 + k)
        c.drawCircle(x, 650 + (k % 3) * 12, 10, paint(cols[k % 4]))
    bx = 860 + 30 * math.sin(t * 1.3)
    c.drawCircle(bx, 640, 26, paint(0xD9B98A)); c.drawCircle(bx, 640, 26, paint(0x8B6B47, stroke=4))
    a = appear(t, m, '04', 1.0)
    if a > 0:   # la course : des traces de pas qui s'en vont
        for k in range(int(8 * a)):
            c.drawOval(skia.Rect(980 + k * 34, 690 - k * 14, 994 + k * 34, 698 - k * 14), paint(0xC7955F, 200))


def door_evening(c, t, d, m, close=0.0):
    k = ease(t / d)
    vgrad(c, mix(0xF2C98A, 0x6A5A8A, k * 0.7 + close * 0.3), mix(0xFFE2B5, 0xC99A8A, k), 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(mix(0xE8CB98, 0xB49A7A, k)))
    c.drawRect(skia.Rect(300, 160, 980, 620), paint(mix(0xE6C9A0, 0xC9AA88, k)))
    c.drawRect(skia.Rect(290, 150, 990, 172), paint(0xC9A877))
    c.drawRect(skia.Rect(560, 330, 720, 620), paint(0x3A2A1E))
    glow(c, 640, 480, 180, color=0xFFD27A, a=200)
    c.drawRect(skia.Rect(580, 350, 700, 620), paint(0xFFD27A, 200))
    op = 1 - close
    c.save(); c.translate(560, 330); c.scale(max(0.05, 1 - 0.85 * op), 1)
    c.drawRect(skia.Rect(0, 0, 160, 290), paint(0x8B5E3C))
    for j in range(4):
        c.drawLine(40 * j + 20, 8, 40 * j + 20, 282, paint(0x6E4A2E, stroke=3))
    c.restore()
    for k2 in range(5):
        c.drawOval(skia.Rect(1100 - k2 * 90, 690 - k2 * 12, 1114 - k2 * 90, 698 - k2 * 12), paint(0xC7955F, 200))


def door_close(c, t, d, m):
    k = ease(clamp01((t - (m['12'][1] if '12' in m else 0)) / 1.5))
    door_evening(c, d * 0.99, d, m, close=k)
    glow(c, 640, 600, 60 + 30 * math.sin(t * 2), color=0xFFE08A, a=220)


def family(c, t, d, m):
    vgrad(c, 0xFFF1D6, 0xFFF9EC)
    c.drawRect(skia.Rect(0, 560, W, H), paint(0xE8C9A0))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(300, 420, 980, 540), 40, 40), paint(0x8E6CC9))   # un canapé
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(280, 330, 1000, 440), 40, 40), paint(0x7A58B5))
    adult(c, 760, 690, 1.0, look=-0.4, blink=blink_at(t, 0.7), bob=math.sin(t * 1.6), **MAMAN)
    kid(c, 520, 700, 1.0, look=0.5, blink=blink_at(t, 0.1), bob=math.sin(t * 2), **INES)
    a = appear(t, m, '14', 1.5)
    if a > 0:
        heart(c, 640, 250, 0.9 * a, 0xE8705F)


def plan_secret(film):
    return [
        ('01_banc', bench, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_ruelle', alley_games, ['02', '03', '04'], 0.6, 0.8, dict(top=True)),
        ('03_maison', lambda c, t, d, m: door_evening(c, t, d, m), ['05', '06', '07', '08', '09', '10'], 0.6, 0.8, dict(top=True)),
        ('04_secret', door_close, ['11', '12', '13'], 0.6, 1.6, dict(top=True)),
        ('05_famille', family, ['14'], 0.6, 1.2, dict(top=True)),
        ('06_retenir', lambda c, t, d, m: refrain(c, t, 'Un secret qu\'on me confie, je le garde.', color=BON, bg=BON_BG),
         ['15'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', lambda c, t, d, m: question_card(c, t, ['Les copains veulent connaître', 'la surprise de Maya.',
                                                                 'Que fait Inès ?'], fig(INES)),
         ['16'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Khadija =======================

def purse(c, t, d, m):
    vgrad(c, 0xF6EEDD, 0xEEDFC4)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xC9A57A))
    c.drawRect(skia.Rect(560, 510, 1200, 540), paint(0x8B6B47))
    c.save(); c.translate(1000, 470); c.rotate(-8)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-170, -18, 170, 18), 18, 18), paint(0xE9C38A))
    for k in range(5):
        c.drawLine(-120 + k * 60, -10, -100 + k * 60, 10, paint(0xC99A5A, stroke=4))
    c.restore()
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(700, 440, 820, 510), 20, 20), paint(0xC0504D))
    n = int(clamp01((t - 1.0) / 3) * 7)
    for k in range(n):
        c.drawCircle(860 + (k % 4) * 36, 500 - (k // 4) * 14, 16, paint(0xD9B44A))
        c.drawCircle(860 + (k % 4) * 36, 500 - (k // 4) * 14, 16, paint(0xA8862A, stroke=3))
    kid(c, 420, 700, 1.05, look=0.5, blink=blink_at(t, 0.5), bob=math.sin(t * 2), mood='happy', **SOFIA)


def market(c, t, d, m):
    mecca(c, t, pan=30 * ease(t / d), kaaba=False)
    cols = (0xC0504D, 0x2F5DA8, 0xF2C14E, 0x5FA36B, 0x8E6CC9)
    for k in range(5):
        x = 120 + k * 230
        c.drawRect(skia.Rect(x, 470, x + 8, 600), paint(0x6E4A2E)); c.drawRect(skia.Rect(x + 172, 470, x + 180, 600), paint(0x6E4A2E))
        poly(c, [(x - 10, 480), (x + 190, 480), (x + 170, 440), (x + 10, 440)], cols[k])
        c.drawRect(skia.Rect(x, 560, x + 180, 600), paint(0xB98E62))
        for j in range(3):
            c.drawOval(skia.Rect(x + 12 + j * 56, 520, x + 58 + j * 56, 566), paint((0xC9A24A, 0xA9826A, 0xE0893A)[(j + k) % 3]))
    c.drawRect(skia.Rect(0, 600, W, H), paint(0xE8CB98))


def mecca_hills(c, t, d, m):
    mecca(c, t, pan=40 * ease(t / d))
    a = appear(t, m, '05', 0.3)
    if a > 0:   # « il disait la vérité » : une douce lumière sur la ville, sans personne
        glow(c, 640, 420, 300, color=0xFFF2C6, a=120 * a)


def caravan_away(c, t, d, m, back=False):
    desert(c, t, light=0.9 if back else 0.5, sun=0.2 if not back else 0.0)
    if back:
        c.drawRect(skia.Rect(0, 0, W, H), paint(0xFF9A4D, 40))
    k = ease(t / d)
    n = 5
    for i in range(n):
        x = (lerp(1300, 520, k) + i * 120) if back else (lerp(380, 1100, k) + i * 110 - n * 110)
        s = lerp(0.55, 0.42, k) if not back else lerp(0.35, 0.5, k)
        y = 560 - (0 if back else 40 * k)
        camel(c, x, y, s, t, flip=back, walk=t * 4 + i)
        sz = 1.25 if back else 1.0
        c.save(); c.translate(x - 5 * s, y - 175 * s)   # les marchandises
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-46 * s * sz, -34 * s * sz, 46 * s * sz, 0), 8, 8), paint((0xA9826A, 0xC0504D, 0x2F5DA8)[i % 3]))
        c.restore()


def house_warm(c, t, d, m):
    door_evening(c, d * 0.6, d, m, close=0.0)
    glow(c, 640, 470, 220 + 20 * math.sin(t * 1.5), color=0xFFE08A, a=160)
    motes(c, t, (300, 200, 980, 620), n=18, color=0xFFF4D0, seed=0.8)


def plan_khadija(film):
    return [
        ('01_monnaie', purse, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_marche', market, ['02', '03'], 0.6, 0.6, dict(top=True)),
        ('03_mecque', mecca_hills, ['04', '05', '06'], 0.6, 0.8, dict(top=True)),
        ('04_caravane', lambda c, t, d, m: caravan_away(c, t, d, m), ['07', '08'], 0.6, 1.6, dict(top=True)),
        ('05_retour', lambda c, t, d, m: caravan_away(c, t, d, m, back=True), ['09', '10', '11'], 0.6, 0.8, dict(top=True)),
        ('06_maison', house_warm, ['12', '13'], 0.6, 1.2, dict(top=True)),
        ('07_retenir', lambda c, t, d, m: refrain(c, t, 'La confiance se gagne en étant honnête.', color=SIRA, bg=SIRA_BG),
         ['14'], 0.6, 1.8, dict(no_caption=True)),
        ('08_question', lambda c, t, d, m: question_card(c, t, ['Pourquoi Khadija a-t-elle confié', 'ses marchandises',
                                                                 'à Muhammad ﷺ ?'], fig(SOFIA)),
         ['15'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'croire-les-livres': plan_livres, 'pratique-adhan': plan_adhan, 'coran-al-kawthar': plan_kawthar,
         'bon-caractere-garder-secret': plan_secret, 'sira-khadija': plan_khadija}
DESERT = ('medine', 'toit', 'ruelle', 'maison', 'marche', 'mecque', 'caravane', 'retour', 'question_k')

if __name__ == '__main__':
    video = sys.argv[1]
    film = Film(video)
    scenes = film.build(PLANS[video](film))
    if sys.argv[2] == 'frames':
        from kit import save_png
        os.makedirs('/tmp/vid/frames', exist_ok=True)
        for s in scenes:
            save_png(s, s.duration * 0.85, f'/tmp/vid/frames/{video}_{s.name}_0.85.png')
        print(round(sum(s.duration for s in scenes), 1), 's')
    else:
        amb, t = [], 0
        for s in scenes:
            if any(k in s.name for k in DESERT):
                amb.append((t, t + s.duration))
            t += s.duration
        film.render(f'/tmp/vid/out_{video}', f'/tmp/vid/{video}.mp4', ambiance=amb)
