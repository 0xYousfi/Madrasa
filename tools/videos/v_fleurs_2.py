"""Le niveau 4 (les fleurs), série 2 — d'après docs/storyboards/<id>.md.
Usage : python3 v_fleurs_2.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni ange, ni compagnon, ni personne de l'histoire sainte n'est montré,
pas même une main ou une silhouette. L'enfant (« tu ») n'est pas dessiné non plus : seulement
les décors, les objets, les animaux et la lumière. Le Paradis n'est jamais représenté en détail."""
import math
import os
import sys

import skia

import v_lettres as VL
from decors import appear, living_room, mecca, question_card, refrain
from film import Film
from kit import W, H, INK, clamp01, draw_arabic, ease, hills, lerp, mix, motes, paint, poly, pop, vgrad
from v_coran_al_ikhlas import desert
from v_croire_allah_unique import stars
from v_fleurs_1 import FOI_BG, Q, R, horse, rrect, dates as date_pile
from v_jeune_arbre_1 import FOI, glow, label
from v_jeune_arbre_2 import lantern
from v_jeune_arbre_3 import mushaf
from v_lettres import ORANGE, PECHE, draw_word, pair_letter, peach, repeat, word_card
from v_lettres_2 import NAMES, pair_word
from v_pousse_1 import VIOLET, LAV
from v_pousse_2 import PRAT, PRAT_BG, medina

# ======================= Les lettres ع غ ف ق =======================
# La lettre sans point, puis la même avec ses points (pris dans la police).
VL.PAIR.update({'ayn': ('ع', 'ع'), 'ghayn': ('ع', 'غ'), 'fa': ('ڡ', 'ف'), 'qaf': ('ٯ', 'ق')})
NAMES.update({'ayn': 'ayn', 'ghayn': 'ghayn', 'fa': 'fa', 'qaf': 'qaf'})


def grapes(c, t):
    for k, (x, y) in enumerate(((-30, -40), (0, -40), (30, -40), (-15, -12), (15, -12), (0, 16))):
        c.drawCircle(x, y, 17, paint(0x7A4BA8))
        c.drawCircle(x - 5, y - 6, 5, paint(0xB08BD6))
    c.drawLine(0, -58, 6, -80, paint(0x6B5A3A, stroke=5))
    poly(c, [(6, -76), (40, -92), (30, -66)], 0x5E9B57)


def cloud_pic(c, t):
    dx = 6 * math.sin(t)
    for x, y, r in ((-40, 0, 32), (0, -18, 40), (40, 0, 32), (0, 10, 34)):
        c.drawCircle(x + dx, y, r, paint(0xBFD6EA))


def elephant(c, t, s=1.0, col=0x9AA3AE):
    c.save(); c.scale(s, s)
    c.drawOval(skia.Rect(-60, -40, 50, 30), paint(col))
    for x in (-45, -15, 15, 35):
        c.drawRect(skia.Rect(x, 10, x + 16, 50), paint(col))
    c.drawCircle(55, -28, 30, paint(col))
    c.drawOval(skia.Rect(30, -50, 60, -6), paint(mix(col, 0x000000, 0.15)))
    p = skia.Path(); p.moveTo(78, -30); p.cubicTo(100, -10, 96, 30, 80, 42)
    c.drawPath(p, paint(col, stroke=14))
    c.drawCircle(64, -36, 3.5, paint(INK))
    c.restore()


def moon(c, t):
    a, b = skia.Path(), skia.Path()
    a.addCircle(0, 0, 44); b.addCircle(20, -12, 40)
    glow(c, 0, 0, 80, color=0xFFF2C6, a=150)
    c.drawPath(skia.Op(a, b, skia.PathOp.kDifference_PathOp), paint(0xF2C14E))


def sit_imagier(c, t, d, m):
    """Un imagier ouvert : du raisin, un nuage, un éléphant, la lune. Aucun enfant dessiné."""
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 430)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0xB5804D))
    c.save(); c.translate(W / 2, 450)
    rrect(c, -440, -250, 440, 190, 16, 0xFFFFFF)
    c.drawLine(0, -250, 0, 190, paint(0xD9D0C0, stroke=4))
    for k, (pic, x, y) in enumerate(((grapes, 220, -100), (cloud_pic, -220, -100), (elephant, 220, 90), (moon, -220, 80))):
        sc = pop(t, 0.3 + 0.5 * k)
        if sc > 0:
            c.save(); c.translate(x, y); c.scale(1.2 * sc, 1.2 * sc); pic(c, t); c.restore()
    c.restore()


def four_letters(c, t, d, m):
    peach(c)
    for k, (key, x) in enumerate((('ayn', 1090), ('ghayn', 830), ('fa', 500), ('qaf', 220))):
        sc = pop(t, 0.3 + k * 0.4)
        if sc <= 0:
            continue
        c.save(); c.translate(x, 420); c.scale(sc, sc); c.translate(-x, -420)
        pair_letter(c, key, x, 470, 200)
        c.restore()
        VL.label(c, NAMES[key], x, 660, 46)


def dots_refrain(c, t, d, m):
    refrain(c, t, 'Un point pour fa, deux points pour qaf !', color=ORANGE, bg=(PECHE, 0xFFF8F1), arabic='ف     ق')


def plan_lettres(film):
    return [
        ('01_situation', sit_imagier, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_familles', four_letters, ['02'], 0.6, 1.0, dict(top=True)),
        ('03_ayn', pair_word('ayn', '03', '05', 'عِنَب', grapes), ['03'], 0.6, 0.6, dict(top=True)),
        ('04_ayn_repeter', repeat('ayn', '04'), ['04'], 0.4, 3.0, dict(top=True)),
        ('05_ayn_mot', pair_word('ayn', '03', '05', 'عِنَب', grapes), ['05'], 0.4, 1.0, dict(top=True)),
        ('06_ghayn', pair_word('ghayn', '06', '08', 'غَيْمَة', cloud_pic), ['06'], 0.6, 0.6, dict(top=True)),
        ('07_ghayn_repeter', repeat('ghayn', '07'), ['07'], 0.4, 3.0, dict(top=True)),
        ('08_ghayn_mot', pair_word('ghayn', '06', '08', 'غَيْمَة', cloud_pic), ['08'], 0.4, 1.0, dict(top=True)),
        ('09_fa', pair_word('fa', '09', '11', 'فِيل', elephant), ['09'], 0.6, 0.6, dict(top=True)),
        ('10_fa_repeter', repeat('fa', '10'), ['10'], 0.4, 3.0, dict(top=True)),
        ('11_fa_mot', pair_word('fa', '09', '11', 'فِيل', elephant), ['11'], 0.4, 1.0, dict(top=True)),
        ('12_qaf', pair_word('qaf', '12', '14', 'قَمَر', moon), ['12'], 0.6, 0.6, dict(top=True)),
        ('13_qaf_repeter', repeat('qaf', '13'), ['13'], 0.4, 3.0, dict(top=True)),
        ('14_qaf_mot', pair_word('qaf', '12', '14', 'قَمَر', moon), ['14'], 0.4, 1.2, dict(top=True)),
        ('15_retenir', dots_refrain, ['15'], 0.6, 1.8, dict(no_caption=True)),
        ('16_question', Q(['Quel mot veut dire', '« l\'éléphant » en arabe ?']), ['16'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Youssouf pardonne =======================
def classroom_notes(c, t, d, m):
    vgrad(c, 0xF3EBDD, 0xEADFCB, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xD9C3A0))
    rrect(c, 340, 80, 940, 300, 8, 0x2F5D4A)
    for k in range(3):
        x = 230 + k * 410
        rrect(c, x - 150, 470, x + 150, 500, 6, 0x9C7A52)
        c.drawLine(x - 130, 500, x - 130, 620, paint(0x7A5A3A, stroke=8))
        c.drawLine(x + 130, 500, x + 130, 620, paint(0x7A5A3A, stroke=8))
    # le petit papier passe de table en table
    u = (t * 0.35) % 1
    x = lerp(230, 1050, u)
    y = 450 - 60 * math.sin(u * math.pi)
    c.save(); c.translate(x, y); c.rotate(20 * math.sin(t * 3))
    rrect(c, -34, -22, 34, 22, 4, 0xFFFFFF)
    c.drawLine(-20, -6, 20, -6, paint(0xB0B0B0, stroke=3)); c.drawLine(-20, 6, 12, 6, paint(0xB0B0B0, stroke=3))
    c.restore()


def granaries(c, t, d, m):
    vgrad(c, 0xF2C98A, 0xFFE9B8, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE8CB98))
    glow(c, 1050, 160, 160, color=0xFFE3A8, a=200)
    c.drawCircle(1050, 160, 56, paint(0xFFD25A))
    hills(c, 470, 14, 0xD9B98A, phase=0.5)
    for k in range(5):
        x = 180 + k * 200
        h = 200 + 30 * (k % 2)
        rrect(c, x - 70, 470 - h, x + 70, 470, 30, 0xD9A86A)
        c.drawOval(skia.Rect(x - 70, 470 - h - 40, x + 70, 470 - h + 40), paint(0xC8955A))
        rrect(c, x - 20, 420, x + 20, 470, 6, 0x8A5A3A)
    for k in range(18):   # des épis de blé au premier plan
        x = 40 + k * 70
        sw = 6 * math.sin(t * 1.5 + k)
        c.drawLine(x, H, x + sw, 600, paint(0xC8A24A, stroke=5))
        c.drawOval(skia.Rect(x + sw - 9, 560, x + sw + 9, 610), paint(0xE2B45A))


def road(c, t, d, m):
    desert(c, t, light=0.7, sun=0.5)
    for k in range(4):
        x = 1300 - ((t * 60 + k * 160) % 1500)
        c.save(); c.translate(x, 560)
        bob = 4 * math.sin(t * 6 + k)
        # un âne chargé de sacs vides
        c.drawOval(skia.Rect(-55, -40 + bob, 45, 5 + bob), paint(0x8C8C8C))
        for lx in (-45, -20, 15, 35):
            c.drawLine(lx, bob, lx, 40, paint(0x6E6E6E, stroke=9))
        c.drawOval(skia.Rect(-95, -62 + bob, -45, -30 + bob), paint(0x8C8C8C))
        poly(c, [(-78, -60 + bob), (-74, -88 + bob), (-66, -60 + bob)], 0x6E6E6E)
        rrect(c, -30, -70 + bob, 20, -30 + bob, 10, 0xD9C3A0)
        c.restore()


def palace_door(c, t, d, m):
    vgrad(c, 0xF2C98A, 0xFFE9B8, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xE8CB98))
    rrect(c, 300, 120, 980, 540, 10, 0xE9D2A8)
    for k in range(6):
        c.drawRect(skia.Rect(330 + k * 110, 140, 370 + k * 110, 520), paint(0xD9BE90))
    op = appear(t, m, '08')
    rrect(c, 540, 240, 740, 540, 90, 0x5A3E28)
    if op > 0:
        c.save(); c.clipRRect(skia.RRect.MakeRectXY(skia.Rect(540, 240, 740, 540), 90, 90))
        glow(c, 640, 420, 260 * op, color=0xFFF2C6, a=255)
        c.restore()
    label(c, 'Youssouf', 640, 620, 54, VIOLET, a=op)


def eleven_lights(c, t, d, m):
    vgrad(c, 0x2A3F6E, 0x6A5A8A)
    stars(c, t, n=40, seed=12)
    big = appear(t, m, '11')
    glow(c, 640, 220, 120 + 200 * big, color=0xFFF2C6, a=220 * big)
    for k in range(11):
        x = 110 + k * 106
        a = clamp01(big * 1.6 - k * 0.05)
        lantern(c, x, 470 + 18 * math.sin(k), 0.9, a * (0.6 + 0.4 * appear(t, m, '12')))
    if big > 0:
        label(c, 'aucun reproche', 640, 660, 50, 0xFFF2C6, a=big)


def plan_youssouf(film):
    return [
        ('01_secret', classroom_notes, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_egypte', granaries, ['02', '03', '04'], 0.6, 0.6, dict(top=True)),
        ('03_route', road, ['05', '06', '07'], 0.5, 0.6, dict(top=True)),
        ('04_porte', palace_door, ['08', '09', '10'], 0.5, 0.6, dict(top=True)),
        ('05_pardon', eleven_lights, ['11', '12', '13'], 0.5, 1.2, dict(top=True)),
        ('06_retenir', R('Comme Youssouf, je pardonne de bon cœur.', VIOLET, (LAV, 0xF8F4FF)), ['14'], 0.6, 1.8,
         dict(no_caption=True)),
        ('07_question', Q(['Ton copain a raconté ton secret.', "Le lendemain, il s'excuse.", 'Que fais-tu, comme Youssouf ?']), ['15'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= L'Aïd =======================
def bowl(c, x, y, n, t0, t):
    c.drawOval(skia.Rect(x - 150, y - 20, x + 150, y + 40), paint(0xFFFFFF))
    c.drawOval(skia.Rect(x - 150, y - 20, x + 150, y + 40), paint(0xC9A24A, stroke=4))
    for k in range(n):
        sc = pop(t, t0 + 0.5 * k)
        if sc <= 0:
            continue
        dx = (k - (n - 1) / 2) * 50
        c.save(); c.translate(x + dx, y - 10); c.rotate(-15 + 12 * k); c.scale(sc, sc)
        c.drawOval(skia.Rect(-18, -28, 18, 28), paint(0x8A4A26))
        c.drawLine(-4, -16, 3, 14, paint(0x5A2E18, stroke=3))
        c.restore()


def morning_bed(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBE3C6, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xE9D6B8))
    rrect(c, 860, 70, 1160, 300, 10, 0xFFFFFF)
    vgrad(c, 0xBFE3F2, 0xFFE9B8, 82, 288, 872, 1148)
    rrect(c, 100, 380, 700, 540, 24, 0x8E7CC3)
    rrect(c, 110, 340, 300, 410, 30, 0xF4F0FF)
    # habits neufs pliés
    rrect(c, 360, 350, 600, 400, 10, 0x3FA36B)
    rrect(c, 380, 310, 580, 352, 10, 0xF2C14E)
    bowl(c, 920, 520, 3, 1.0, t)
    motes(c, t, (0, 60, W, 500), n=14, color=0xFFF4D0, seed=4)


def two_feasts(c, t, d, m):
    vgrad(c, 0x2A3F6E, 0x6A5A8A)
    stars(c, t, n=50, seed=8)
    swap = appear(t, m, '03')
    for k, (x, name) in enumerate(((400, 'Aïd al-Fitr'), (880, 'Aïd al-Adha'))):
        lantern(c, x, 300, 1.4 * (1 - swap), 0.6 * (1 - swap))
        if swap > 0:
            glow(c, x, 300, 160 * swap, color=0xFFF2C6, a=200)
            a, b = skia.Path(), skia.Path()
            a.addCircle(x, 300, 80 * swap); b.addCircle(x + 34 * swap, 300 - 18 * swap, 74 * swap)
            c.drawPath(skia.Op(a, b, skia.PathOp.kDifference_PathOp), paint(0xFFF2C6))
            label(c, name, x, 470, 50, 0xFFF2C6, a=appear(t, m, '04'))
    label(c, 'après le Ramadan', 400, 530, 34, 0xF6D98A, a=appear(t, m, '05'))


def odd_dates(c, t, d, m):
    vgrad(c, *PRAT_BG)
    t0 = m['07'][0] if '07' in m else 1.0
    n = 5 if t > t0 + 2.4 else (3 if t > t0 + 1.2 else 1)
    bowl(c, 640, 430, n, t0, t)
    for k, x in enumerate((440, 640, 840)):
        label(c, ('1', '3', '5')[k], x, 250, 80, PRAT, a=clamp01((t - t0 - 1.2 * k) / 0.4))


def two_roads(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xF2F8E6, 0, 300)
    c.drawRect(skia.Rect(0, 300, W, H), paint(0xE8D8B8))
    for k in range(7):   # les maisons
        x = 60 + k * 180
        rrect(c, x, 330, x + 120, 430, 6, 0xF2E2C4)
        rrect(c, x + 45, 380, x + 75, 430, 4, 0x8A5A3A)
    rrect(c, 520, 170, 760, 300, 10, 0xFFFFFF)   # le lieu de la prière, un grand espace ouvert
    label(c, 'prière de l\'Aïd', 640, 250, 34, PRAT)
    pa, pb = skia.Path(), skia.Path()
    pa.moveTo(120, 700); pa.cubicTo(300, 560, 500, 520, 600, 310)
    pb.moveTo(1160, 700); pb.cubicTo(980, 560, 780, 520, 680, 310)
    c.drawPath(pa, paint(0xD9B98A, stroke=34)); c.drawPath(pb, paint(0xD9B98A, stroke=34))
    back = appear(t, m, '09')
    for path, on in ((pa, 1 - back), (pb, back)):
        meas = skia.PathMeasure(path, False)
        L = meas.getLength()
        u = (t * 0.3) % 1
        pos, _ = meas.getPosTan((u if path is pa else 1 - u) * L)
        if on > 0.05:
            glow(c, pos.x(), pos.y(), 40, color=0xFFE3A8, a=230 * on)
    label(c, 'aller', 260, 680, 36, INK, a=1 - back * 0.5)
    label(c, 'retour', 1020, 680, 36, INK, a=back)


def party(c, t, d, m):
    living_room(c, t, light=0.5)
    for k in range(9):   # une guirlande
        x = 80 + k * 140
        y = 60 + 30 * math.sin(k * 0.9)
        poly(c, [(x - 30, y), (x + 30, y), (x, y + 50)], (0xE26D8A, 0xF2C14E, 0x4C7BD0, 0x3FA36B)[k % 4])
    for k in range(4):   # des ballons qui flottent
        x = 560 + k * 110
        y = 300 + 20 * math.sin(t * 1.5 + k)
        c.drawLine(x, y + 50, x + 10, y + 200, paint(0x6B5A48, stroke=2))
        c.drawOval(skia.Rect(x - 40, y - 50, x + 40, y + 50), paint((0xE26D8A, 0xF2C14E, 0x4C7BD0, 0x3FA36B)[k]))
    label(c, 'Aïd moubarak !', 640, 690, 54, PRAT, a=appear(t, m, '11'))


def plan_aid(film):
    return [
        ('01_matin', morning_bed, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_deux_fetes', two_feasts, ['02', '03', '04', '05'], 0.6, 0.6, dict(top=True)),
        ('03_dattes', odd_dates, ['06', '07'], 0.5, 1.0, dict(top=True)),
        ('04_chemins', two_roads, ['08', '09'], 0.5, 1.0, dict(top=True)),
        ('05_fete', party, ['10', '11'], 0.5, 1.0, dict(top=True)),
        ('06_retenir', R('L\'Aïd, c\'est notre fête, un cadeau d\'Allah !', PRAT, PRAT_BG), ['12'], 0.6, 1.8,
         dict(no_caption=True)),
        ('07_question', Q(['Combien de fêtes de l\'Aïd', 'Allah nous a-t-Il données ?']), ['13'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Le Paradis =======================
def gift(c, t, d, m):
    vgrad(c, *FOI_BG)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xE6D2B8))
    sh = 4 * math.sin(t * 7) * (t % 3 < 0.5)
    c.save(); c.translate(640 + sh, 440)
    rrect(c, -160, -120, 160, 100, 10, 0x4C7BD0)
    rrect(c, -180, -160, 180, -110, 10, 0x3A63B0)
    c.drawRect(skia.Rect(-20, -160, 20, 100), paint(0xF2C14E))
    c.drawOval(skia.Rect(-90, -220, -5, -160), paint(0xF2C14E, stroke=14))
    c.drawOval(skia.Rect(5, -220, 90, -160), paint(0xF2C14E, stroke=14))
    c.restore()
    label(c, '?', 900, 260, 120, FOI, a=pop(t, 1.0))
    if '03' in m:
        glow(c, 640, 360, 400 * appear(t, m, '03'), color=0xFFF2C6, a=180)


def garden(c, t, d, m):
    vgrad(c, 0xCFE8F7, 0xF6FBEA, 0, 380)
    c.drawRect(skia.Rect(0, 380, W, H), paint(0xA8D69A))
    glow(c, 640, 120, 500, color=0xFFF6D8, a=200)
    for k, (col, x0) in enumerate(((0xBFE3F2, 260), (0xFFFFFF, 640), (0xF2C14E, 1020))):
        a = appear(t, m, '05', 0.5 * k)
        if a <= 0:
            continue
        p = skia.Path(); p.moveTo(x0, 380)
        p.cubicTo(x0 - 80, 480, x0 + 80, 560, x0 - 40 * (k - 1), H)
        c.drawPath(p, paint(col, int(255 * a), stroke=60))
        for j in range(4):
            u = (t * 0.25 + j / 4) % 1
            meas = skia.PathMeasure(p, False)
            pos, _ = meas.getPosTan(u * meas.getLength())
            c.drawCircle(pos.x(), pos.y(), 6, paint(0xFFFFFF, int(180 * a)))
    for k in range(10):   # des arbres ronds
        x = 60 + k * 130
        c.drawLine(x, 380, x, 330, paint(0x8A6A4A, stroke=10))
        c.drawCircle(x, 310, 40, paint(0x5E9B57))
    motes(c, t, (0, 0, W, H), n=30, color=0xFFF4D0, seed=6)


def peace_words(c, t, d, m):
    vgrad(c, *FOI_BG)
    glow(c, 640, 330, 340, color=0xFFF2C6, a=170)
    a = appear(t, m, '07')
    y = 330 + 8 * math.sin(t * 1.4)
    draw_arabic(c, 'سَلَامًا سَلَامًا', 640, y, 90, FOI, a=int(255 * a))
    label(c, 'salam, salam', 640, y + 110, 50, FOI, a=a)
    r = appear(t, m, '08')
    if r > 0:   # une porte pour ceux qui jeûnent, un croissant au-dessus
        rrect(c, 1010, 300, 1170, 600, 70, 0xFFFFFF, a=int(230 * r))
        aa, bb = skia.Path(), skia.Path()
        aa.addCircle(1090, 250, 34); bb.addCircle(1104, 240, 30)
        c.drawPath(skia.Op(aa, bb, skia.PathOp.kDifference_PathOp), paint(0xF2C14E, int(255 * r)))
        label(c, 'ar-Rayyan', 1090, 650, 34, FOI, a=r)


def light_door(c, t, d, m):
    vgrad(c, 0x2A3F6E, 0x6A7AB8)
    stars(c, t, n=60, seed=3)
    op = appear(t, m, '09')
    rrect(c, 520, 160, 760, 600, 120, 0x1E2A4E)
    c.save(); c.clipRRect(skia.RRect.MakeRectXY(skia.Rect(520, 160, 760, 600), 120, 120))
    glow(c, 640, 400, 100 + 300 * op, color=0xFFF6D8, a=255)
    c.restore()
    glow(c, 640, 400, 250 * op, color=0xFFF2C6, a=120)
    for k, rid in enumerate(('10', '11', '12')):
        label(c, ('aucun œil', 'aucune oreille', 'aucune imagination')[k], (220, 640, 1060)[k], 690, 38, 0xFFF2C6,
              a=appear(t, m, rid))


def seeds_refrain(c, t, d, m):
    refrain(c, t, 'Allah récompense chaque bonne action, même la plus petite.', color=FOI, bg=FOI_BG)
    for k in range(9):
        sc = pop(t, 0.8 + 0.25 * k)
        if sc > 0:
            glow(c, 240 + k * 100, 600, 26 * sc, color=0xF2C14E, a=230)


def plan_paradis(film):
    return [
        ('01_surprise', gift, ['01', '02', '03'], 0.8, 0.6, dict(top=True)),
        ('02_jardin', garden, ['04', '05', '06'], 0.5, 0.6, dict(top=True)),
        ('03_salam', peace_words, ['07', '08'], 0.5, 0.8, dict(top=True)),
        ('04_merveilles', light_door, ['09', '10', '11', '12'], 0.5, 1.2, dict(top=True)),
        ('05_retenir', seeds_refrain, ['13'], 0.6, 1.8, dict(no_caption=True)),
        ('06_question', Q(['Allah a préparé au Paradis des merveilles', 'que personne ne peut imaginer.', 'Est-ce vrai ?']), ['14'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Al-Fil =======================
def slide(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE7F5FA, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0x8CC27A))
    c.drawLine(760, 200, 760, 560, paint(0xC84C6A, stroke=14))
    c.drawLine(860, 200, 860, 560, paint(0xC84C6A, stroke=14))
    for k in range(5):
        c.drawLine(760, 240 + k * 60, 860, 240 + k * 60, paint(0xC84C6A, stroke=10))
    poly(c, [(760, 200), (760, 240), (420, 560), (360, 560)], 0xF2C14E)
    rrect(c, 740, 180, 880, 214, 10, 0x4C7BD0)
    # une petite pelle, toute seule
    c.save(); c.translate(240, 610); c.rotate(-25)
    rrect(c, -8, -70, 8, 20, 4, 0x3FA36B); poly(c, [(-26, 20), (26, 20), (18, 64), (-18, 64)], 0x3FA36B)
    c.restore()


def army(c, t, d, m):
    desert(c, t, light=0.5, sun=0.3)
    stop = appear(t, m, '05')
    adv = (t * 18) * (1 - stop)
    for k in range(3):
        c.save(); c.translate(980 - adv + k * 170, 500 - k * 10); c.scale(-1, 1)
        elephant(c, t, s=1.0 - 0.15 * k, col=0x8A8F98)
        c.restore()
    for k in range(10):   # la poussière qui avance
        x = 1250 - adv + k * 30 - 100
        c.drawCircle(x, 470 - 10 * (k % 3), 50 + 8 * k, paint(0xE8D8B8, 110))
    label(c, 'La Mecque', 200, 640, 40, VIOLET, a=appear(t, m, '05'))


def birds_over_kaaba(c, t, d, m):
    mecca(c, t, warm=0.3)
    go = appear(t, m, '07')
    for g in range(4):   # des oiseaux par groupes, l'un après l'autre
        tg = (t - m.get('07', (0, 0))[0] - 1.5 * g) if '07' in m else -1
        if tg < 0:
            continue
        x0 = W + 100 - tg * 220
        for b in range(6):
            x = x0 + (b % 3) * 50 + 20 * (b // 3)
            y = 120 + g * 50 + (b // 3) * 30 + 6 * math.sin(t * 8 + b)
            w = 18 * (0.6 + 0.4 * abs(math.sin(t * 10 + b)))
            p = skia.Path(); p.moveTo(x - w, y - 6); p.quadTo(x, y + 6, x + w, y - 6)
            c.drawPath(p, paint(0x3A3A4A, stroke=4))
            if appear(t, m, '08') > 0:   # de petites pierres d'argile
                py = y + ((t * 200 + b * 37) % 300)
                if py < 450:
                    c.drawCircle(x, py, 4, paint(0xB06A3A))
    fail = appear(t, m, '09')
    if fail > 0:
        label(c, 'le plan a échoué', 640, 690, 46, VIOLET, a=fail)


def plan_fil(film):
    return [
        ('01_parc', slide, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_armee', army, ['02', '03', '04', '05', '06'], 0.6, 0.6, dict(top=True)),
        ('03_oiseaux', birds_over_kaaba, ['07', '08', '09'], 0.5, 1.0, dict(top=True)),
        ('04_sourate', mushaf(film, 105, '11'), ['10', '11'], 0.6, 0.8, dict(top=True)),
        ('05_retenir', R('Allah protège Sa maison : Il est plus fort que tout.', VIOLET, (LAV, 0xF8F4FF)), ['12'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(["Qu'est-ce qui est venu contre", "l'armée aux éléphants ?"]), ['13'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'arabe-lettres-ayn-ghayn-fa-qaf': plan_lettres, 'coran-youssouf-pardonne': plan_youssouf,
         'pratique-aid': plan_aid, 'croire-paradis': plan_paradis, 'coran-al-fil': plan_fil}
DESERT = ('egypte', 'route', 'porte', 'armee', 'oiseaux')

if __name__ == '__main__':
    video = sys.argv[1]
    film = Film(video)
    scenes = film.build(PLANS[video](film))
    if sys.argv[2] == 'frames':
        from kit import save_png
        os.makedirs('/tmp/vid/frames', exist_ok=True)
        for s in scenes:
            for f in (0.35, 0.85):
                save_png(s, s.duration * f, f'/tmp/vid/frames/{video}_{s.name}_{f}.png')
        print(round(sum(s.duration for s in scenes), 1), 's')
    else:
        amb, t = [], 0
        for s in scenes:
            if any(k in s.name for k in DESERT):
                amb.append((t, t + s.duration))
            t += s.duration
        film.render(f'/tmp/vid/out_{video}', f'/tmp/vid/{video}.mp4', ambiance=amb)
