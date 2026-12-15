"""Le niveau 4 (les fleurs), série 3 — d'après docs/storyboards/<id>.md.
Usage : python3 v_fleurs_3.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni ange, ni compagnon, ni personne de l'histoire sainte n'est montré,
pas même une main ou une silhouette. L'enfant (« tu ») n'est pas dessiné non plus : seulement
les décors, les objets, les animaux et la lumière."""
import math
import os
import sys

import skia

import v_lettres as VL
from decors import appear, mecca, question_card, refrain
from film import Film
from kit import W, H, INK, clamp01, draw_arabic, ease, hills, lerp, mix, motes, paint, poly, pop, vgrad
from v_croire_allah_unique import stars
from v_fleurs_1 import Q, R, canteen, rrect
from v_jeune_arbre_1 import glow, label
from v_jeune_arbre_3 import bee
from v_lettres import ORANGE, PECHE, pair_letter, peach, repeat
from v_lettres_2 import NAMES, pair_word
from v_pousse_1 import VIOLET, LAV, SIRA, SIRA_BG
from v_pousse_2 import BON, BON_BG, PRAT, PRAT_BG, medina, sheep

# ======================= Les lettres ك ل م ن =======================
VL.PAIR.update({'kaf': ('ك', 'ك'), 'lam': ('ل', 'ل'), 'mim': ('م', 'م'), 'nun': ('ں', 'ن')})
NAMES.update({'kaf': 'kaf', 'lam': 'lam', 'mim': 'mim', 'nun': 'noun'})


def book(c, t):
    rrect(c, -60, -44, 60, 44, 6, 0x2F7D5B)
    rrect(c, -52, -36, 52, 36, 4, 0xE2B45A, stroke=3)
    c.drawLine(0, -44, 0, 44, paint(0x1F5A3F, stroke=4))


def lemon(c, t):
    c.drawOval(skia.Rect(-52, -36, 52, 36), paint(0xF2D33A))
    c.drawCircle(52, 0, 8, paint(0xE2C02A))
    poly(c, [(-10, -36), (14, -58), (24, -40)], 0x5E9B57)


def banana(c, t):
    p = skia.Path(); p.moveTo(-60, -20); p.cubicTo(-40, 40, 40, 40, 64, -24)
    p.cubicTo(36, 14, -30, 14, -60, -20)
    c.drawPath(p, paint(0xF2C14E))
    c.drawPath(p, paint(0xB08A2A, stroke=3))
    c.drawLine(64, -24, 72, -36, paint(0x6B5A3A, stroke=6))


def bee_pic(c, t):
    bee(c, 0, 0, 1.6, t)


def sit_table(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 430)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0xB5804D))
    rrect(c, 120, 420, 1160, 470, 10, 0xD9A86A)
    for k, (pic, x) in enumerate(((book, 330), (lemon, 640), (banana, 940))):
        sc = pop(t, 0.3 + 0.5 * k)
        if sc > 0:
            c.save(); c.translate(x, 370); c.scale(1.4 * sc, 1.4 * sc); pic(c, t); c.restore()
    bx = lerp(1300, 200, (t * 0.12) % 1)
    bee(c, bx, 200 + 40 * math.sin(t * 2), 1.3, t)


def four_letters(c, t, d, m):
    peach(c)
    for k, (key, x) in enumerate((('kaf', 1090), ('lam', 830), ('mim', 500), ('nun', 220))):
        sc = pop(t, 0.3 + k * 0.4)
        if sc <= 0:
            continue
        c.save(); c.translate(x, 420); c.scale(sc, sc); c.translate(-x, -420)
        pair_letter(c, key, x, 470, 200)
        c.restore()
        VL.label(c, NAMES[key], x, 660, 46)


def plan_lettres(film):
    return [
        ('01_situation', sit_table, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_familles', four_letters, ['02'], 0.6, 1.0, dict(top=True)),
        ('03_kaf', pair_word('kaf', '03', '05', 'كِتَاب', book), ['03'], 0.6, 0.6, dict(top=True)),
        ('04_kaf_repeter', repeat('kaf', '04'), ['04'], 0.4, 3.0, dict(top=True)),
        ('05_kaf_mot', pair_word('kaf', '03', '05', 'كِتَاب', book), ['05'], 0.4, 1.0, dict(top=True)),
        ('06_lam', pair_word('lam', '06', '08', 'لَيْمُون', lemon), ['06'], 0.6, 0.6, dict(top=True)),
        ('07_lam_repeter', repeat('lam', '07'), ['07'], 0.4, 3.0, dict(top=True)),
        ('08_lam_mot', pair_word('lam', '06', '08', 'لَيْمُون', lemon), ['08'], 0.4, 1.0, dict(top=True)),
        ('09_mim', pair_word('mim', '09', '11', 'مَوْز', banana), ['09'], 0.6, 0.6, dict(top=True)),
        ('10_mim_repeter', repeat('mim', '10'), ['10'], 0.4, 3.0, dict(top=True)),
        ('11_mim_mot', pair_word('mim', '09', '11', 'مَوْز', banana), ['11'], 0.4, 1.0, dict(top=True)),
        ('12_nun', pair_word('nun', '12', '14', 'نَحْلَة', bee_pic), ['12'], 0.6, 0.6, dict(top=True)),
        ('13_nun_repeter', repeat('nun', '13'), ['13'], 0.4, 3.0, dict(top=True)),
        ('14_nun_mot', pair_word('nun', '12', '14', 'نَحْلَة', bee_pic), ['14'], 0.4, 1.2, dict(top=True)),
        ('15_retenir', lambda c, t, d, m: refrain(c, t, 'Lam est grande, mim est ronde, et noun a son point !',
                                                  color=ORANGE, bg=(PECHE, 0xFFF8F1), arabic='ل   م   ن'),
         ['15'], 0.6, 1.8, dict(no_caption=True)),
        ('16_question', Q(['Quel mot veut dire', '« l\'abeille » en arabe ?']), ['16'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= La sadaqa =======================
def biscuits(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE7F5FA, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xC9B8A0))
    for k in range(5):
        c.drawLine(k * 300, 420, k * 300 - 120, H, paint(0xB8A68E, stroke=3))
    rrect(c, 300, 430, 980, 470, 8, 0x8A6A4A)
    c.drawLine(360, 470, 360, 600, paint(0x6B5A3A, stroke=12)); c.drawLine(920, 470, 920, 600, paint(0x6B5A3A, stroke=12))
    rrect(c, 520, 380, 760, 432, 10, 0xE26D8A)
    for k, x in enumerate((590, 690)):
        c.drawCircle(x, 360, 44, paint(0xD9A05A)); c.drawCircle(x, 360, 44, paint(0xB07A3A, stroke=4))
        for j in range(5):
            c.drawCircle(x - 18 + (j * 13) % 36, 345 + (j * 11) % 30, 4, paint(0x6B3A1A))


def seed_grows(c, t, d, m):
    vgrad(c, 0xCFE8F7, 0xF6FBEA, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0x9C7A52))
    sprout = appear(t, m, '04')
    ears = appear(t, m, '05')
    grains = appear(t, m, '06')
    c.drawOval(skia.Rect(620, 500, 660, 524), paint(0xE2B45A))
    if sprout > 0:
        h = 320 * ease(sprout)
        c.drawLine(640, 500, 640, 500 - h, paint(0x5E9B57, stroke=10))
    for k in range(7):
        a = clamp01(ears * 7 - k)
        if a <= 0:
            continue
        ang = math.radians(-75 + k * 25)
        x1, y1 = 640 + 210 * math.sin(ang) * 0.9, 180 + 60 * abs(math.sin(ang))
        c.drawLine(640, 320, lerp(640, x1, a), lerp(320, y1, a), paint(0x7DAA4A, stroke=6))
        if a >= 1:
            c.save(); c.translate(x1, y1); c.rotate(math.degrees(ang))
            c.drawOval(skia.Rect(-16, -46, 16, 6), paint(0xE2B45A))
            for j in range(int(8 * grains)):
                c.drawCircle(-8 + 16 * (j % 2), -38 + 5 * j, 4, paint(0xFFE08A))
            c.restore()
    label(c, '7 épis', 330, 300, 46, PRAT, a=ears)
    label(c, '× 100 grains', 960, 300, 46, PRAT, a=grains)
    motes(c, t, (300, 80, 980, 480), n=18, color=0xFFF4D0, seed=9)


def piggy(c, t, d, m):
    vgrad(c, *PRAT_BG)
    c.save(); c.translate(640, 420)
    c.drawOval(skia.Rect(-170, -120, 170, 110), paint(0xF2A0B5))
    c.drawCircle(170, -10, 46, paint(0xE88CA3))
    c.drawCircle(160, -16, 6, paint(INK)); c.drawCircle(184, -16, 6, paint(INK))
    for x in (-110, -40, 50, 120):
        rrect(c, x - 18, 90, x + 18, 150, 8, 0xE88CA3)
    rrect(c, -40, -130, 40, -114, 6, 0x6B3A4A)
    c.restore()
    u = ((t - (m['07'][0] if '07' in m else 0)) * 0.5) % 1
    c.drawCircle(640 + 300 * u, 280 - 120 * math.sin(u * math.pi), 26, paint(0xF2C14E))
    label(c, 'toujours plein !', 640, 650, 50, PRAT, a=appear(t, m, '07', 1.0))


def kind_acts(c, t, d, m):
    vgrad(c, *PRAT_BG)
    for k, rid in enumerate(('09', '10', '11')):
        a = appear(t, m, rid)
        x = 260 + k * 380
        rrect(c, x - 160, 220, x + 160, 560, 24, 0xFFFFFF, a=int(255 * max(a, 0.25)))
        c.save(); c.translate(x, 380); sc = 0.4 + 0.6 * a; c.scale(sc, sc)
        if k == 0:   # une bulle de bonne parole
            rrect(c, -110, -70, 110, 50, 40, 0xBFE3F2)
            poly(c, [(-40, 46), (-70, 100), (0, 46)], 0xBFE3F2)
            label(c, 'merci !', 0, 0, 44, PRAT)
        elif k == 1:   # un sac qu'on porte à deux poignées
            rrect(c, -80, -40, 80, 90, 14, 0xD9A86A)
            c.drawArc(skia.Rect(-50, -90, 50, -10), 180, 180, False, paint(0x8A5A3A, stroke=10))
        else:   # une pierre écartée du chemin
            c.drawRect(skia.Rect(-140, 40, 140, 80), paint(0xD9B98A))
            x0 = lerp(0, 120, ease(a))
            c.drawOval(skia.Rect(x0 - 40, -10 + 60 * ease(a) * 0, x0 + 40, 44), paint(0x8C8C8C))
        c.restore()
    s = appear(t, m, '12')
    if s > 0:
        glow(c, 640, 140, 120, color=0xFFE3A8, a=220 * s)
        c.drawCircle(640, 140, 60 * s, paint(0xFFD25A))
        p = skia.Path(); p.addArc(skia.Rect(610, 120, 670, 172), 20, 140)
        c.drawPath(p, paint(0x8A4B00, int(255 * s), stroke=6))
        c.drawCircle(620, 128, 5, paint(0x8A4B00, int(255 * s))); c.drawCircle(660, 128, 5, paint(0x8A4B00, int(255 * s)))


def plan_sadaqa(film):
    return [
        ('01_biscuits', biscuits, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_graine', seed_grows, ['02', '03', '04', '05', '06'], 0.5, 1.0, dict(top=True)),
        ('03_tirelire', piggy, ['07'], 0.5, 0.8, dict(top=True)),
        ('04_gestes', kind_acts, ['08', '09', '10', '11', '12'], 0.5, 1.0, dict(top=True)),
        ('05_retenir', R('Je donne pour Allah, même un sourire.', PRAT, PRAT_BG), ['13'], 0.6, 1.8, dict(no_caption=True)),
        ('06_question', Q(['Un copain est triste,', "et tu n'as rien à lui donner.", 'Quelle sadaqa peux-tu lui faire ?']), ['14'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Pardonner =======================
def spilled(c, t, d, m):
    vgrad(c, 0xF3EBDD, 0xEADFCB, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xD9C3A0))
    for k, col in enumerate((0x4C7BD0, 0xE26D8A, 0x3FA36B, 0xF2C14E)):   # des cartables alignés
        x = 200 + k * 270
        rrect(c, x - 70, 330, x + 70, 470, 20, col)
        rrect(c, x - 50, 390, x + 50, 440, 10, mix(col, 0xFFFFFF, 0.3))
    fall = ease(clamp01((t - 0.4) / 0.8))
    c.save(); c.translate(lerp(560, 640, fall), lerp(500, 620, fall)); c.rotate(90 * fall)
    rrect(c, -60, -30, 60, 30, 10, 0xF6D98A)
    c.restore()
    for k in range(4):
        c.drawCircle(600 + k * 30, 640 + (k % 2) * 8, 8 * fall, paint(0xC8955A))


def ap(t, m, rid, delay=0.0, absent=0.0):
    """Comme appear, mais une réplique absente de la scène vaut « absent »."""
    return appear(t, m, rid, delay) if rid in m else absent


def door_bag(c, t, d, m):
    medina(c, t)
    gone = ap(t, m, '05', absent=1.0) * (1 - ap(t, m, '10'))
    if gone < 1:
        a = int(255 * (1 - gone))
        c.save(); c.translate(760, 620)
        rrect(c, -50, -70, 50, 30, 16, 0xD9C3A0, a=a)
        c.drawLine(-30, -70, 30, -70, paint(0xA88A62, a, stroke=8))
        c.restore()
    if gone > 0:
        c.drawRect(skia.Rect(0, 0, W, H), paint(0x5A6A8A, int(70 * gone)))
        for k in range(3):
            c.drawCircle(500 + k * 70, 120, 50, paint(0x9AA3AE, int(200 * gone)))
    honor = ap(t, m, '11')
    if honor > 0:
        glow(c, 640, 270, 200 * honor, color=0xFFE3A8, a=200)
        label(c, 'honneur', 640, 290, 54, BON, a=honor)


def verse_light(c, t, d, m):
    vgrad(c, *BON_BG)
    a = appear(t, m, '06')
    glow(c, 640, 120, 400 * a, color=0xFFF2C6, a=200)
    for k in range(10):
        u = (t * 0.2 + k / 10) % 1
        c.drawCircle(300 + k * 75, 80 + 500 * u, 5, paint(0xFFE3A8, int(200 * (1 - u) * a)))
    label(c, "N'aimez-vous pas", 640, 360, 58, BON, a=appear(t, m, '08'))
    label(c, "qu'Allah vous pardonne ?", 640, 440, 58, BON, a=appear(t, m, '08', 0.4))
    label(c, 'Si !', 640, 580, 80, 0x2F7D5B, a=appear(t, m, '09'))


def plan_pardonner(film):
    return [
        ('01_gouter', spilled, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_medine', door_bag, ['02', '03', '04', '05'], 0.6, 0.6, dict(top=True)),
        ('03_verset', verse_light, ['06', '07', '08', '09'], 0.5, 0.8, dict(top=True)),
        ('04_retour', door_bag, ['10', '11'], 0.4, 1.0, dict(top=True)),
        ('05_retenir', R('Je pardonne, comme j\'aime qu\'Allah me pardonne.', BON, BON_BG), ['12'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['Qu\'a fait Abou Bakr', 'après le verset ?']), ['13'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Les moqueries =======================
def canteen_laughs(c, t, d, m):
    canteen(c, t, d, m)
    for k in range(4):
        sc = pop(t, 0.8 + 0.4 * k)
        if sc > 0:
            x, y = 220 + k * 260, 260 + 30 * (k % 2)
            c.save(); c.translate(x, y); c.scale(sc, sc)
            rrect(c, -70, -36, 70, 36, 30, 0xFFFFFF)
            label(c, 'hi hi', 0, 12, 36, 0x8A4B00)
            c.restore()


def mocking_words(c, t, d, m):
    mecca(c, t, warm=0.2)
    for k, (w, rid) in enumerate((('poète !', '04'), ('magicien !', '04'), ('…', '03'), ('…', '03'))):
        a = appear(t, m, rid, 0.6 * k)
        if a <= 0:
            continue
        x = 250 + k * 260
        y = 250 + 20 * math.sin(t * 2 + k)
        rrect(c, x - 100, y - 40, x + 100, y + 34, 30, 0xFFFFFF, a=int(200 * a))
        label(c, w, x, y + 12, 36, 0x6B5A48, a=a)


def the_name(c, t, d, m):
    vgrad(c, *SIRA_BG)
    shine = appear(t, m, '05')
    glow(c, 640, 330, 160 + 160 * shine, color=0xFFE3A8, a=220 * shine)
    draw_arabic(c, 'مُحَمَّد', 640, 380, 150, SIRA, a=int(255 * max(0.3, shine)))
    label(c, 'celui qu\'on loue', 640, 500, 44, SIRA, a=appear(t, m, '06'))
    mud = appear(t, m, '07') * (1 - appear(t, m, '09', 0.8))
    if mud > 0:
        drift = 120 * appear(t, m, '09', 0.8)
        label(c, 'Moudhammam', 980 + drift, 200 - drift * 0.5, 44, 0x8C8C8C, a=mud)
    label(c, 'Allah me protège', 640, 640, 46, 0x2F7D5B, a=appear(t, m, '08'))


def prayer_night(c, t, d, m):
    vgrad(c, 0x1E2A4E, 0x3A4A78, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0x2E3556))
    stars(c, t, n=40, seed=5, ymax=300)
    rrect(c, 900, 90, 1140, 290, 10, 0x4A5A88)
    glow(c, 640, 420, 260, color=0xFFD9A0, a=120)
    rrect(c, 500, 520, 780, 660, 8, 0x1F6F4A)
    rrect(c, 516, 534, 764, 646, 6, 0xE2B45A, stroke=3)
    poly(c, [(600, 534), (640, 500), (680, 534)], 0x1F6F4A)


def plan_moqueries(film):
    return [
        ('01_cantine', canteen_laughs, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_mecque', mocking_words, ['02', '03', '04'], 0.6, 0.6, dict(top=True)),
        ('03_nom', the_name, ['05', '06', '07', '08', '09'], 0.5, 1.0, dict(top=True)),
        ('04_priere', prayer_night, ['10', '11'], 0.5, 1.0, dict(top=True)),
        ('05_retenir', R('Quand on se moque de moi, je patiente et je pense à Allah.', SIRA, SIRA_BG), ['12'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['Que faisait le Prophète ﷺ', 'quand on se moquait de lui ?']), ['13'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Ayyoub =======================
def sick_room(c, t, d, m):
    vgrad(c, 0xEFE6FF, 0xF8F4FF, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xD9C9E8))
    rrect(c, 360, 420, 920, 470, 8, 0xB89AD8)
    c.drawLine(420, 470, 420, 620, paint(0x8E7CC3, stroke=10)); c.drawLine(860, 470, 860, 620, paint(0x8E7CC3, stroke=10))
    rrect(c, 440, 300, 470, 420, 14, 0xFFFFFF)   # le thermomètre
    c.drawCircle(455, 410, 20, paint(0xE24C4C)); rrect(c, 449, 330, 461, 410, 6, 0xE24C4C)
    poly(c, [(560, 320), (620, 320), (612, 420), (568, 420)], 0xCFE9F5)   # le verre d'eau
    rrect(c, 680, 370, 860, 420, 6, 0x4C7BD0)   # un livre
    for k in range(6):   # des petits points qui grattent
        x = 1000 + 50 * math.sin(k * 2.1 + t)
        c.drawCircle(x + k * 20, 200 + k * 30, 6, paint(0xE26D8A, int(150 + 100 * math.sin(t * 4 + k))))


def field(c, t, d, m, bloom=1.0, gray=0.0):
    vgrad(c, mix(0x9FD0E6, 0x8A93A8, gray), mix(0xF2F8E6, 0xC9CCD6, gray), 0, 460)
    c.drawRect(skia.Rect(0, 460, W, H), paint(mix(0x8CC27A, 0xA8A08A, gray)))
    hills(c, 460, 24, mix(0x7DB56B, 0x9A9480, gray), phase=0.6)
    for k in range(40):
        x = (k * 97) % W
        y = 480 + (k * 53) % 220
        if bloom > k / 40:
            c.drawCircle(x, y, 9, paint((0xE26D8A, 0xF2C14E, 0xFFFFFF, 0x8E6CC9)[k % 4]))
    for k in range(int(5 * bloom)):
        sheep(c, 300 + k * 160, 560 + (k % 2) * 40, 0.8, t, seed=k)
    if gray > 0:
        for k in range(4):
            c.drawCircle(200 + k * 280, 120, 80, paint(0x9AA3AE, int(220 * gray)))


def field_story(c, t, d, m):
    g = appear(t, m, '04')
    lost = appear(t, m, '05')
    field(c, t, d, m, bloom=1 - 0.8 * lost, gray=g)


def night_call(c, t, d, m):
    vgrad(c, 0x1E2A4E, 0x5A6AA8)
    stars(c, t, n=70, seed=11)
    hills(c, 600, 30, 0x1E2A40, phase=0.3)
    up = appear(t, m, '07')
    y = lerp(560, 120, ease(clamp01((t - m['07'][0]) / 4))) if '07' in m else 560
    glow(c, 640, y, 60, color=0xFFF2C6, a=230 * up)
    ans = appear(t, m, '08')
    if ans > 0:
        glow(c, 640, 120, 300 * ans, color=0xFFF2C6, a=160)


def spring(c, t, d, m):
    field(c, t, d, m, bloom=0.2 + 0.0, gray=0.3 * (1 - appear(t, m, '10')))
    crack = appear(t, m, '09')
    if crack > 0:
        p = skia.Path(); p.moveTo(560, 600); p.lineTo(600, 580); p.lineTo(640, 610); p.lineTo(690, 585); p.lineTo(720, 600)
        c.drawPath(p, paint(0x5A4632, int(255 * crack), stroke=6))
    jet = appear(t, m, '10')
    if jet > 0:
        h = 260 * jet
        for k in range(14):
            u = (t * 1.2 + k / 14) % 1
            x = 640 + (u * 120) * (1 if k % 2 else -1)
            y = 590 - h * math.sin(u * math.pi)
            c.drawCircle(x, y, 10 * (1 - u * 0.5), paint(0x8CC8E6, 230))
        c.drawOval(skia.Rect(520, 580, 760, 630), paint(0x8CC8E6, int(200 * jet)))
        glow(c, 640, 480, 200 * jet, color=0xE7F5FA, a=150)


def bloom_back(c, t, d, m):
    b = appear(t, m, '12')
    field(c, t, d, m, bloom=0.3 + 0.7 * b)
    if b > 0:
        for k in range(int(3 * b)):
            sheep(c, 980 + k * 90, 640, 0.7, t, seed=k + 7)
    label(c, 'Quel bon serviteur !', 640, 200, 56, VIOLET, a=appear(t, m, '14'))


def plan_ayyoub(film):
    return [
        ('01_varicelle', sick_room, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_champ', field_story, ['02', '03', '04', '05', '06'], 0.6, 0.6, dict(top=True)),
        ('03_invocation', night_call, ['07', '08'], 0.5, 0.8, dict(top=True)),
        ('04_source', spring, ['09', '10', '11'], 0.5, 0.8, dict(top=True)),
        ('05_refleurit', bloom_back, ['12', '13', '14'], 0.5, 1.0, dict(top=True)),
        ('06_retenir', R('Quand c\'est difficile, je patiente et je parle à Allah.', VIOLET, (LAV, 0xF8F4FF)), ['15'], 0.6,
         1.8, dict(no_caption=True)),
        ('07_question', Q(['Tu es malade, et tu dois', 'rester à la maison.', 'Que fais-tu, comme Ayyoub ?']), ['16'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'arabe-lettres-kaf-lam-mim-nun': plan_lettres, 'pratique-sadaqa': plan_sadaqa,
         'bon-caractere-pardonner': plan_pardonner, 'sira-moqueries': plan_moqueries, 'coran-ayyoub': plan_ayyoub}
DESERT = ('medine', 'retour', 'mecque')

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
