"""Le niveau 5 (l'arbre qui donne des fruits), série 2 — d'après docs/storyboards/<id>.md.
Usage : python3 v_fruits_2.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni ange, ni compagnon, ni personne de l'histoire sainte n'est montré,
pas même une main ou une silhouette. L'enfant (« tu ») n'est pas dessiné non plus : seulement
les décors, les objets, les animaux et la lumière."""
import math
import os
import sys

import skia

from decors import appear, living_room, mecca, question_card, refrain
from film import Film
from kit import W, H, INK, clamp01, draw_arabic, ease, hills, lerp, mix, motes, paint, poly, pop, vgrad
from v_coran_al_ikhlas import desert
from v_croire_allah_unique import stars
from v_fleurs_1 import FOI, FOI_BG, Q, R, rrect
from v_fleurs_3 import ap
from v_jeune_arbre_1 import glow, label
from v_jeune_arbre_3 import ant
from v_lettres import ORANGE, PECHE, faconner, peach
from v_pousse_1 import VIOLET, LAV, heart
from v_pousse_2 import BON, BON_BG, PRAT, PRAT_BG

VLAV = (LAV, 0xF8F4FF)


# ======================= Lire des syllabes =======================
def paper(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xB5804D))
    c.save(); c.translate(640, 420); c.rotate(-4)
    rrect(c, -260, -150, 260, 150, 6, 0xFFFFFF)
    draw_arabic(c, 'كَتَبَ', 0, 40, 130, INK, a=int(255 * clamp01((t - 0.6) / 1.2)))
    c.restore()
    c.save(); c.translate(980, 520); c.rotate(-35)
    rrect(c, -10, -120, 10, 60, 4, 0xF2C14E); poly(c, [(-10, 60), (10, 60), (0, 86)], 0x6B5A3A)
    c.restore()


def letters_vowels(c, t, d, m):
    peach(c)
    for k, ch in enumerate('ب ت ج ل س ذ ه ك'.split()):
        draw_arabic(c, ch, 1100 - k * 130, 300, 90, ORANGE, a=int(255 * pop(t, 0.2 + 0.1 * k)))
    for k, w in enumerate(('بَ', 'بِ', 'بُ')):
        draw_arabic(c, w, 840 - k * 200, 520, 110, ORANGE, a=int(255 * ap(t, m, '02', 0.6)))
    glue = ap(t, m, '03')
    if glue > 0:
        label(c, '+', 640, 640, 70, ORANGE, a=glue)


def merge(sylls, word, rid_s, rid_w, picture):
    """Les syllabes arrivent séparées (réplique rid_s), puis se collent en un mot (rid_w)."""
    def draw(c, t, d, m):
        peach(c)
        a = ap(t, m, rid_s, absent=1.0)
        g = ap(t, m, rid_w)
        if g < 1:
            for k, s in enumerate(sylls):
                x = lerp(1000 - k * 360, 760 - k * 120, ease(g))
                draw_arabic(c, s, x, 420, 150, ORANGE, a=int(255 * a * (1 - g)))
        if g > 0:
            draw_arabic(c, word, 640, 420, 190, ORANGE, a=int(255 * g))
            c.save(); c.translate(640, 580); s = 0.4 + 0.6 * g; c.scale(s, s); picture(c, t); c.restore()
        hold = ap(t, m, '06')
        if hold > 0 and word == 'كَتَبَ':
            label(c, 'les lettres se tiennent la main', 640, 690, 40, ORANGE, a=hold)
    return draw


def pencil_pic(c, t):
    c.save(); c.rotate(-30)
    rrect(c, -90, -12, 60, 12, 4, 0xF2C14E); poly(c, [(60, -12), (60, 12), (92, 0)], 0x6B5A3A)
    c.restore()
    p = skia.Path(); p.moveTo(-100, 70); p.cubicTo(-60, 40, -20, 90, 20, 60); p.cubicTo(50, 40, 80, 80, 110, 60)
    c.drawPath(p, paint(INK, stroke=4))


def chair_pic(c, t):
    rrect(c, -60, -10, 60, 10, 4, 0x8A6A4A)
    for x in (-50, 40):
        c.drawLine(x, 10, x, 80, paint(0x6B4A2A, stroke=8))
    c.drawLine(-50, -10, -50, -100, paint(0x6B4A2A, stroke=8)); c.drawLine(-50, -90, -10, -90, paint(0x6B4A2A, stroke=6))


def door_pic(c, t):
    rrect(c, -50, -100, 50, 80, 6, 0x8A6A4A)
    op = 0.5 + 0.5 * math.sin(t * 1.5)
    poly(c, [(-50, -100), (-50 + 70 * op, -90), (-50 + 70 * op, 70), (-50, 80)], 0x6B4A2A)
    c.drawRect(skia.Rect(-50, -100, -50 + 4, 80), paint(0xFFF2C6))


def plan_syllabes(film):
    faconner(film.video)
    return [
        ('01_papier', paper, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_coller', letters_vowels, ['02', '03'], 0.5, 0.6, dict(top=True)),
        ('03_kataba', merge(('كَ', 'تَ', 'بَ'), 'كَتَبَ', '04', '05', pencil_pic), ['04', '05', '06'], 0.5, 1.4, dict(top=True)),
        ('04_jalasa', merge(('جَ', 'لَ', 'سَ'), 'جَلَسَ', '07', '08', chair_pic), ['07', '08'], 0.5, 1.4, dict(top=True)),
        ('05_dhahaba', merge(('ذَ', 'هَ', 'بَ'), 'ذَهَبَ', '09', '10', door_pic), ['09', '10'], 0.5, 1.4, dict(top=True)),
        ('06_retenir', lambda c, t, d, m: refrain(c, t, 'Syllabe par syllabe, je lis l\'arabe !', color=ORANGE,
                                                  bg=(PECHE, 0xFFF8F1), arabic='كَ تَ بَ'), ['11'], 0.6, 1.8,
         dict(no_caption=True)),
        ('07_question', Q(['Que veut dire', 'كَتَبَ ?']), ['12'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Souleymane et la fourmi =======================
def ladybug(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE7F5FA, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0x8CC27A))
    for k in range(30):
        x = (k * 47) % W
        c.drawLine(x, 700, x + 6 * math.sin(t + k), 640, paint(0x5E9B57, stroke=4))
    fly = clamp01((t - 2.2) / 2)
    x, y = lerp(640, 1000, fly), lerp(600, 220, fly)
    c.drawCircle(x, y, 22, paint(0xD8302E)); c.drawCircle(x - 14, y - 8, 12, paint(INK))
    for dx, dy in ((4, -6), (8, 8), (-4, 10)):
        c.drawCircle(x + dx, y + dy, 4, paint(INK))
    bx = lerp(-80, 540, clamp01(t / 1.8))
    c.drawCircle(bx, 560, 50, paint(0xFFFFFF)); c.drawCircle(bx, 560, 50, paint(INK, stroke=3))


def birds_army(c, t, d, m):
    desert(c, t, light=0.8, sun=0.5)
    for k in range(40):   # le ciel rempli d'oiseaux
        x = (k * 97 + t * 40) % (W + 100) - 50
        y = 80 + (k * 37) % 220
        w = 12 * (0.6 + 0.4 * abs(math.sin(t * 8 + k)))
        p = skia.Path(); p.moveTo(x - w, y - 4); p.quadTo(x, y + 4, x + w, y - 4)
        c.drawPath(p, paint(0x3A3A4A, stroke=3))
    for k in range(12):   # une longue poussière d'armée
        c.drawCircle(900 + k * 40 - 20 * t % 40, 470 - 6 * (k % 3), 40 + 4 * k, paint(0xE8D8B8, 120))
    label(c, 'Souleymane', 640, 650, 50, VIOLET, a=ap(t, m, '02'))


def valley(c, t, d, m, stop=False):
    vgrad(c, 0xF2E2C0, 0xE8CB98, 0, 400)
    c.drawRect(skia.Rect(0, 400, W, H), paint(0xC8A070))
    for k in range(5):   # des fourmilières
        x = 160 + k * 240
        c.drawOval(skia.Rect(x - 60, 520, x + 60, 580), paint(0xA8784A))
        c.drawCircle(x, 540, 10, paint(0x5A3A2A))
    for k in range(14):
        x = (k * 83 + t * 30) % W
        ant(c, x, 600 + (k % 3) * 30, 0.6, t, ph=k)
    cry = ap(t, m, '07')
    if cry > 0:
        ant(c, 640, 480, 1.8, t)
        for r in range(3):
            rr = 40 + r * 24 + (t * 40) % 24
            q = skia.Path(); q.addArc(skia.Rect(640 - rr, 440 - rr, 640 + rr, 440 + rr), 220, 100)
            c.drawPath(q, paint(VIOLET, int(180 * (1 - r / 3)), stroke=4))
    stop = ap(t, m, '08')
    x = lerp(1400, 1050, clamp01(t / 4)) if stop < 1 else 1050
    for k in range(8):
        c.drawCircle(x + k * 40, 380 - 6 * (k % 3), 40 + 4 * k, paint(0xE8D8B8, 140))


def smile(c, t, d, m):
    valley(c, t, d, {'07': (-9, 0), '08': (-9, 0)})
    a = ap(t, m, '09')
    glow(c, 640, 300, 300 * a, color=0xFFF2C6, a=160)
    if ap(t, m, '10') > 0:
        label(c, 'aide-moi à Te remercier', 640, 220, 50, VIOLET, a=ap(t, m, '10'))


def plan_souleymane(film):
    return [
        ('01_coccinelle', ladybug, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_roi', birds_army, ['02', '03', '04', '05'], 0.6, 0.6, dict(top=True)),
        ('03_vallee', valley, ['06', '07', '08'], 0.5, 0.6, dict(top=True)),
        ('04_sourire', smile, ['09', '10', '11'], 0.5, 1.0, dict(top=True)),
        ('05_retenir', R('Je fais attention aux plus petits, et je remercie Allah.', VIOLET, VLAV), ['12'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['Qu\'a fait Souleymane', 'en entendant la fourmi ?']), ['13'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Le destin =======================
def rain(c, t, n=80, a=160):
    for k in range(n):
        x = (k * 61) % W
        y = (k * 113 + t * 500) % H
        c.drawLine(x, y, x - 6, y + 22, paint(0x8CA0B8, a, stroke=2))


def picnic_rain(c, t, d, m):
    vgrad(c, 0x8A93A8, 0xC9CCD6, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xA8A08A))
    rrect(c, 820, 120, 1140, 380, 10, 0xEAEAF0)
    vgrad(c, 0x6A7388, 0x9AA3B8, 132, 368, 832, 1128)
    c.save(); c.clipRect(skia.Rect(832, 132, 1128, 368)); rain(c, t, 30, 220); c.restore()
    c.save(); c.translate(420, 520)   # le panier
    rrect(c, -130, -60, 130, 70, 14, 0xC8955A)
    c.drawArc(skia.Rect(-100, -150, 100, -10), 180, 180, False, paint(0x8A5A3A, stroke=10))
    for k in range(5):
        c.drawLine(-120 + k * 60, -60, -120 + k * 60, 70, paint(0xA8783A, stroke=4))
    c.restore()


def six_pillars(c, t, d, m):
    vgrad(c, *FOI_BG)
    poly(c, [(300, 220), (640, 100), (980, 220)], 0x2F5DA8)
    rrect(c, 300, 220, 980, 256, 6, 0x3A6BB8)
    on = ap(t, m, '02')
    for k in range(6):
        x = 345 + k * 118
        lit = 1.0 if k < 5 else on
        rrect(c, x - 30, 256, x + 30, 500, 8, mix(0xC9D6EE, 0xFFE9A8, lit))
        if k == 5 and on > 0:
            glow(c, x, 380, 90, color=0xFFF2C6, a=220 * on)
            label(c, 'le destin', x, 560, 40, FOI, a=on)
    rrect(c, 280, 500, 1000, 528, 6, 0x2F5DA8)
    ms = ap(t, m, '04')
    if ms > 0:
        label(c, 'toute chose avec mesure', 640, 650, 44, FOI, a=ms)


def effort(c, t, d, m):
    vgrad(c, 0xCFD8E6, 0xEEF2F6, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0x9C7A52))
    rain(c, t, 40, 90)
    g = clamp01(t / max(1.0, d - 1))
    h = 260 * ease(g)
    c.drawLine(640, 500, 640, 500 - h, paint(0x5E9B57, stroke=10))
    for k in range(int(6 * g)):
        y = 500 - (k + 1) * h / 7
        side = 1 if k % 2 else -1
        c.drawOval(skia.Rect(640 + (0 if side > 0 else -60), y - 14, 640 + (60 if side > 0 else 0), y + 14), paint(0x7DB56B))
    label(c, 'ne baisse pas les bras !', 640, 640, 46, FOI, a=ap(t, m, '08'))


def formula(c, t, d, m):
    vgrad(c, 0xBFE3F2, 0xF6F9FE)
    rb = ap(t, m, '10')
    for k, col in enumerate((0xE24C4C, 0xF2A05A, 0xF2C14E, 0x5E9B57, 0x4C7BD0, 0x8E6CC9)):
        r = 420 - k * 26
        p = skia.Path(); p.addArc(skia.Rect(640 - r, 620 - r, 640 + r, 620 + r), 180, 180 * rb)
        c.drawPath(p, paint(col, 200, stroke=24))
    a = ap(t, m, '10')
    rrect(c, 180, 290, 1100, 470, 30, 0xFFFFFF, a=int(235 * a))
    label(c, 'qaddara Llahou wa ma cha\'a fa\'al', 640, 360, 50, FOI, a=a)
    label(c, 'Allah l\'a décidé, et Il fait ce qu\'Il veut', 640, 440, 38, INK, a=ap(t, m, '11'))


def plan_destin(film):
    return [
        ('01_pluie', picnic_rain, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_pilier', six_pillars, ['02', '03', '04'], 0.5, 0.6, dict(top=True)),
        ('03_effort', effort, ['05', '06', '07', '08', '09'], 0.5, 0.6, dict(top=True)),
        ('04_formule', formula, ['10', '11'], 0.5, 1.4, dict(top=True)),
        ('05_retenir', R('Je fais de mon mieux, et je fais confiance à Allah.', FOI, FOI_BG), ['12'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['Que dit-on quand', 'quelque chose ne marche pas ?']), ['13'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Les animaux et la nature =======================
def cat(c, x, y, s, t):
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawOval(skia.Rect(-60, -30, 50, 30), paint(0xE2A35A))
    c.drawCircle(60, -30, 32, paint(0xE2A35A))
    poly(c, [(40, -56), (48, -86), (62, -60)], 0xE2A35A); poly(c, [(66, -60), (80, -86), (88, -54)], 0xE2A35A)
    c.drawCircle(52, -34, 4, paint(INK)); c.drawCircle(72, -34, 4, paint(INK))
    rrect(c, 60, -16, 70, -2 + 4 * math.sin(t * 6), 4, 0xE24C6A)   # la langue
    p = skia.Path(); p.moveTo(-60, 0); p.quadTo(-110, -20 + 10 * math.sin(t * 2), -96, -70)
    c.drawPath(p, paint(0xE2A35A, stroke=12))
    c.restore()


def hot_cat(c, t, d, m):
    vgrad(c, 0xFFE2A8, 0xFFF4D8, 0, 460)
    c.drawRect(skia.Rect(0, 460, W, H), paint(0xE8CB98))
    c.drawCircle(1080, 120, 70, paint(0xFFD25A))
    rrect(c, 100, 300, 1180, 470, 4, 0xD9B98A)
    cat(c, 520, 520, 1.3, t)
    c.drawOval(skia.Rect(820, 560, 940, 590), paint(0xBFD6EA))


def dog(c, x, y, s, t, drink=0.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    for lx in (-40, -20, 20, 40):
        c.drawLine(lx, 10, lx, 60, paint(0x8A6A4A, stroke=9))
    c.drawOval(skia.Rect(-60, -30, 60, 20), paint(0xB08A5A))
    c.save(); c.translate(60, -30); c.rotate(40 * drink)
    c.drawCircle(20, 0, 26, paint(0xB08A5A)); c.drawOval(skia.Rect(30, 0, 62, 20), paint(0xB08A5A))
    c.drawOval(skia.Rect(0, -14, 16, 26), paint(0x8A6A4A))
    c.drawCircle(28, -6, 4, paint(INK))
    c.restore()
    p = skia.Path(); p.moveTo(-60, -10); p.quadTo(-90, -40 + 10 * math.sin(t * 8), -80, -60)
    c.drawPath(p, paint(0xB08A5A, stroke=8))
    c.restore()


def well(c, x, y):
    rrect(c, x - 90, y - 40, x + 90, y + 60, 10, 0xA89878)
    c.drawOval(skia.Rect(x - 90, y - 60, x + 90, y - 20), paint(0x3A3A4A))
    c.drawLine(x - 80, y - 60, x - 80, y - 180, paint(0x6B4A2A, stroke=10))
    c.drawLine(x + 80, y - 60, x + 80, y - 180, paint(0x6B4A2A, stroke=10))
    c.drawLine(x - 90, y - 180, x + 90, y - 180, paint(0x6B4A2A, stroke=10))


def road_well(c, t, d, m):
    desert(c, t, light=0.9, sun=0.7)
    p = skia.Path(); p.moveTo(0, 640); p.cubicTo(400, 600, 800, 560, W, 520)
    c.drawPath(p, paint(0xE8D8B8, stroke=60))
    well(c, 760, 540)
    if ap(t, m, '05') > 0:
        dog(c, 1040, 560, 1.0, t)


def dog_drinks(c, t, d, m):
    desert(c, t, light=0.9, sun=0.7)
    well(c, 400, 540)
    shoe = ap(t, m, '08')
    dr = ap(t, m, '09') if '09' in m else shoe
    dog(c, 760, 560, 1.2, t, drink=dr)
    if shoe > 0:
        c.save(); c.translate(900, 620)
        poly(c, [(-50, -10), (40, -10), (60, 10), (-50, 10)], 0x6B4A2A)
        c.drawOval(skia.Rect(-40, -16, 40, -4), paint(0x8CC8E6))
        c.restore()
    p = ap(t, m, '09')
    if p > 0:
        glow(c, 760, 300, 260 * p, color=0xFFF2C6, a=170)
        label(c, 'pardonné', 760, 240, 60, BON, a=p)


def tree_bird(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xF2F8E6, 0, 460)
    c.drawRect(skia.Rect(0, 460, W, H), paint(0x8CC27A))
    g = clamp01(t / 3)
    c.drawLine(640, 600, 640, 600 - 300 * g, paint(0x8A6A4A, stroke=24))
    c.drawCircle(640, 600 - 320 * g, 170 * g, paint(0x5E9B57))
    for k in range(int(8 * g)):
        a = 2 * math.pi * k / 8
        c.drawCircle(640 + 120 * g * math.cos(a), 280 + 120 * g * math.sin(a), 14, paint(0xE24C4C))
    bx = lerp(1300, 780, clamp01((t - 2.5) / 2))
    c.drawOval(skia.Rect(bx - 30, 250, bx + 20, 280), paint(0x4C7BD0))
    c.drawCircle(bx - 30, 254, 14, paint(0x4C7BD0))
    label(c, 'sadaqa', 640, 680, 50, BON, a=clamp01((t - 4) / 1))


def plan_animaux(film):
    return [
        ('01_chat', hot_cat, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_route', road_well, ['02', '03', '04', '05', '06'], 0.6, 0.6, dict(top=True)),
        ('03_chien', dog_drinks, ['07', '08', '09'], 0.5, 0.6, dict(top=True)),
        ('04_vivant', dog_drinks, ['10', '11'], 0.4, 0.6, dict(top=True)),
        ('05_arbre', tree_bird, ['12'], 0.5, 1.4, dict(top=True)),
        ('06_retenir', R('Je prends soin des animaux et des plantes : c\'est une sadaqa.', BON, BON_BG), ['13'], 0.6,
         1.8, dict(no_caption=True)),
        ('07_question', Q(["Allah a remercié l'homme du puits,", 'et Il lui a pardonné.', "Qu'avait-il fait ?"]), ['14'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Le Hajj =======================
def zamzam(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xFBEBD0, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xB5804D))
    rrect(c, 300, 450, 980, 490, 8, 0x9C7A52)
    c.save(); c.translate(560, 380)
    rrect(c, -50, -100, 50, 70, 16, 0xE7F5FA); rrect(c, -50, -40, 50, 40, 4, 0x2F7D5B)
    rrect(c, -20, -130, 20, -100, 4, 0x4C7BD0)
    c.restore()
    draw_arabic(c, 'زَمْزَم', 560, 368, 34, 0xFFFFFF)
    for k in range(11):   # un chapelet
        a = 2 * math.pi * k / 11
        c.drawCircle(800 + 60 * math.cos(a), 430 + 22 * math.sin(a), 9, paint(0x8A4B2A))


def world_paths(c, t, d, m):
    vgrad(c, 0xBFE3F2, 0xE7F5FA)
    for x, y, rx, ry in ((260, 260, 180, 110), (560, 420, 140, 160), (900, 280, 260, 140), (1080, 560, 110, 80)):
        c.drawOval(skia.Rect(x - rx, y - ry, x + rx, y + ry), paint(0xC9E2B0))
    mk = (700, 380)
    glow(c, *mk, 60, color=0xFFF2C6, a=230)
    c.drawRect(skia.Rect(mk[0] - 10, mk[1] - 10, mk[0] + 10, mk[1] + 10), paint(INK))
    for k, (x, y) in enumerate(((120, 200), (300, 560), (1100, 160), (1180, 600), (500, 120), (960, 600))):   # le dernier chemin s'arrête au-dessus du texte
        u = clamp01(t * 0.3 - k * 0.15)
        p = skia.Path(); p.moveTo(x, y); p.lineTo(lerp(x, mk[0], u), lerp(y, mk[1], u))
        c.drawPath(p, paint(0xF2C14E, 200, stroke=5))
    label(c, 'Les gens viendraient de partout', 640, 690, 40, PRAT, a=ap(t, m, '05'))   # comme la leçon (22:27, sans guillemets)


def ihram(c, t, d, m):
    vgrad(c, *PRAT_BG)
    for k in range(2):
        rrect(c, 360 + k * 300, 360, 600 + k * 300, 520, 14, 0xFFFFFF)
        for j in range(4):
            c.drawLine(380 + k * 300, 390 + j * 34, 580 + k * 300, 390 + j * 34, paint(0xE6EAEA, stroke=3))
    a = ap(t, m, '07')
    label(c, 'Labbayka Llahoumma labbayk', 640, 200, 54, PRAT, a=a)
    label(c, 'me voici, ô Allah, me voici !', 640, 270, 40, INK, a=ap(t, m, '08'))


def tawaf(c, t, d, m):
    mecca(c, t, warm=0.2)
    for r in range(7):
        rr = 130 + r * 24
        ph = t * (0.8 - r * 0.05)
        for k in range(16):
            a = -ph + 2 * math.pi * k / 16   # dans le sens inverse des aiguilles d'une montre
            glow(c, 640 + rr * math.cos(a), 420 + rr * 0.32 * math.sin(a), 10, color=0xFFFFFF, a=200)
    label(c, '7 tours', 640, 660, 50, PRAT, a=ap(t, m, '09'))


def safa_arafat(c, t, d, m):
    a2 = ap(t, m, '11')
    desert(c, t, light=0.8, sun=0.4 + 0.4 * a2)
    if a2 < 1:
        for k, x in enumerate((300, 980)):
            poly(c, [(x - 140, 470), (x, 360), (x + 140, 470)], 0xC9A27A, int(255 * (1 - a2)))
            label(c, ('Safa', 'Marwa')[k], x, 340, 40, PRAT, a=1 - a2)
        u = (t * 0.3) % 1
        glow(c, lerp(300, 980, abs(2 * u - 1)), 500, 20, color=0xFFF2C6, a=230 * (1 - a2))
    if a2 > 0:
        poly(c, [(420, 470), (640, 300), (860, 470)], 0xB08A62, int(255 * a2))
        label(c, 'Arafat', 640, 280, 48, PRAT, a=a2)
    p = ap(t, m, '12')
    if p > 0:
        glow(c, 640, 150, 260 * p, color=0xFFF6D8, a=200)
        label(c, 'le Paradis', 640, 650, 54, PRAT, a=p)


def plan_hajj(film):
    return [
        ('01_zamzam', zamzam, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_monde', world_paths, ['02', '03', '04', '05'], 0.6, 0.6, dict(top=True)),
        ('03_ihram', ihram, ['06', '07', '08'], 0.5, 0.6, dict(top=True)),
        ('04_tawaf', tawaf, ['09'], 0.5, 1.0, dict(top=True)),
        ('05_safa_arafat', safa_arafat, ['10', '11', '12'], 0.5, 1.0, dict(top=True)),
        ('06_retenir', R('Labbayka Llahoumma labbayk : me voici, ô Allah !', PRAT, PRAT_BG), ['13'], 0.6, 1.8,
         dict(no_caption=True)),
        ('07_question', Q(['Que disent les pèlerins', 'pendant le Hajj ?']), ['14'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'arabe-syllabes': plan_syllabes, 'coran-souleymane-fourmi': plan_souleymane, 'croire-destin': plan_destin,
         'bon-caractere-animaux-nature': plan_animaux, 'pratique-hajj': plan_hajj}
DESERT = ('roi', 'route', 'chien', 'vivant', 'tawaf', 'safa')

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
