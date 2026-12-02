"""Les quatre dernières vidéos du niveau La graine, d'après docs/storyboards/<id>.md :
Adam (coran-adam), l'invocation du repas, Partager, Le soleil et la lune.
Ni Adam, ni sa femme, ni les anges, ni le Shaytan, ni le Prophète ﷺ, ni 'Umar, ni les Ash'arites ne sont montrés :
des lieux, des objets, la lumière. Seuls les enfants et parents d'aujourd'hui sont dessinés.
Usage : python3 v_graine_fin.py <id> render"""
import math
import sys

import skia

from decors import ADAM, NOUR, SAMI, adult, appear, kitchen, living_room, question_card, refrain
from film import Film
from kit import (W, H, C, INK, TF_TITLE, birds, blink_at, clamp01, clouds, draw_text, ease, hills, kid, lerp,
                 measure, mix, motes, paint, palm, poly, pop, vgrad)
from v_coran_al_ikhlas import desert, tent
from v_croire_allah_unique import stars

PAPA = (0xE7B48C, 0x3B2A20, 0x4C7BD0)


def bubble(c, txt, x, y, sc, size=40, color=0x8A4B00):
    if sc <= 0:
        return
    tw = measure(txt, size, TF_TITLE)
    c.save(); c.translate(x, y); c.scale(sc, sc)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-tw / 2 - 24, -size, tw / 2 + 24, size * 0.55), 28, 28), paint(0xFFFFFF))
    poly(c, [(-16, size * 0.5), (6, size * 0.5), (-26, size * 1.15)], 0xFFFFFF)
    draw_text(c, txt, -tw / 2, size * 0.1, size, color, tf=TF_TITLE)
    c.restore()


def tree(c, x, y, h, t, seed=0.0, leaf=0x5E9B57, fruits=None, sway=1.0):
    s = math.sin(t * 1.2 + seed) * 4 * sway
    c.drawRect(skia.Rect(x - h * 0.06, y - h * 0.55, x + h * 0.06, y), paint(0x8B6B47))
    for dx, dy, r in ((0, -0.75, 0.32), (-0.22, -0.6, 0.24), (0.22, -0.6, 0.24), (0, -0.95, 0.22)):
        c.drawCircle(x + dx * h + s, y + dy * h, r * h, paint(leaf))
    if fruits:
        for k in range(6):
            a = k * 1.1 + seed
            c.drawCircle(x + math.cos(a) * h * 0.25 + s, y - h * 0.75 + math.sin(a) * h * 0.18, h * 0.04, paint(fruits))


# ====================== Adam ======================

def adam_chambre(c, t, d, m):
    """Le verre renversé, la tache qui s'étale ; Nour court se cacher, la porte se ferme."""
    living_room(c, t)
    c.drawRect(skia.Rect(1080, 250, 1240, 600), paint(0x9C6B40))   # la porte de la chambre
    t0, t1 = m['01']
    span = t1 - t0
    spill = t0 + span * 0.15
    k = clamp01((t - spill) / 1.5)
    c.drawOval(skia.Rect(560 - 120 * k, 600 - 20 * k, 640 + 140 * k, 620 + 22 * k), paint(0xF29E38, 220))
    c.save(); c.translate(600, 600); c.rotate(-90 * ease(clamp01((t - spill + 0.4) / 0.4)))   # le verre
    poly(c, [(-22, 0), (22, 0), (28, -70), (-28, -70)], 0xE7F3F8)
    c.restore()
    run = t0 + span * 0.55
    if t < run:
        kid(c, 480, 640, 0.95, look=0.6, blink=blink_at(t, 0.3), mood='sad' if t > spill + 1 else 'happy', **NOUR)
    else:
        x = lerp(480, 1160, clamp01((t - run) / (span * 0.3)))
        if x < 1150:
            kid(c, x, 640, 0.95, look=0.8, walk=t * 14, mood='sad', **NOUR)
    close = clamp01((t - run - span * 0.3) / 0.5)
    c.drawRect(skia.Rect(1080, 250, lerp(1240, 1090, 1 - close), 600), paint(0x7A5232))
    c.drawCircle(1100 + 120 * close, 430, 8, paint(0xF2C14E))


THINGS = ['soleil', 'arbre', 'poisson', 'oiseau', 'fleur', 'montagne']


def small_thing(c, kind, t):
    if kind == 'soleil':
        c.drawCircle(0, 0, 30, paint(0xFFD45E))
    elif kind == 'arbre':
        tree(c, 0, 40, 90, t)
    elif kind == 'poisson':
        c.drawOval(skia.Rect(-34, -16, 22, 16), paint(0x4C9BD0)); poly(c, [(18, 0), (40, -16), (40, 16)], 0x4C9BD0)
        c.drawCircle(-20, -4, 4, paint(INK))
    elif kind == 'oiseau':
        p = skia.Path(); p.moveTo(-30, 0); p.quadTo(-12, -14, 0, 0); p.quadTo(12, -14, 30, 0)
        c.drawPath(p, paint(0x5A4A3A, stroke=6))
    elif kind == 'fleur':
        for a in range(0, 360, 72):
            r = math.radians(a)
            c.drawCircle(math.cos(r) * 14, math.sin(r) * 14, 11, paint(0xE8705F))
        c.drawCircle(0, 0, 9, paint(0xF5A524))
    else:
        poly(c, [(-50, 30), (0, -40), (50, 30)], 0x8A9AAB); poly(c, [(-14, -20), (0, -40), (14, -20)], 0xFFFFFF)


def adam_ciel(c, t, d, m):
    """Un ciel immense ; sur « le nom de toutes les choses », des choses apparaissent tout autour."""
    vgrad(c, 0x8CC6E6, 0xFDF6E3)
    clouds(c, t, [(100, 140, 0.8, 5), (800, 90, 0.6, 4), (450, 220, 0.5, 3)])
    hills(c, 640, 50, 0xC9DDB2, phase=0.5, n=2)
    t0 = m['03'][0]
    for k, kind in enumerate(THINGS):
        sc = pop(t, t0 + 0.4 + k * 0.45)
        if sc > 0:
            ang = math.radians(200 + k * 28)
            x, y = W / 2 + math.cos(ang) * 420, 470 + math.sin(ang) * 300
            c.save(); c.translate(x, y + 6 * math.sin(t * 2 + k)); c.scale(sc, sc)
            c.drawCircle(0, 0, 70, paint(0xFFFFFF, 200))
            small_thing(c, kind, t)
            c.restore()


def garden(c, t, light=1.0, veil=0.0, one=0.0):
    """Le jardin : des arbres chargés, de l'eau qui coule, personne. one : l'arbre du milieu ressort."""
    vgrad(c, mix(0xA8D8F0, 0x9AA8B4, veil), mix(0xFFF4D6, 0xE4E0D6, veil), 0, 460)
    clouds(c, t, [(150, 100, 0.7, 6), (900, 70, 0.5, 4)], a=int(230 - 60 * veil))
    hills(c, 440, 60, mix(0xA9D58E, 0x9AAE90, veil), phase=0.3, n=2)
    c.drawRect(skia.Rect(0, 440, W, H), paint(mix(0x86C46E, 0x7E9A72, veil)))
    p = skia.Path()
    p.moveTo(-50, 690); p.cubicTo(300, 600, 600, 720, 900, 620); p.cubicTo(1050, 580, 1200, 640, W + 50, 600)
    c.drawPath(p, paint(0x86CDEB, stroke=34))
    for k in range(6):
        f = ((t * 0.3 + k / 6) % 1)
        c.drawCircle(lerp(-50, W + 50, f), 650 - 50 * math.sin(f * 6), 4, paint(0xFFFFFF, 180))
    dim = 1 - 0.5 * one
    for k, (x, h) in enumerate(((120, 260), (300, 300), (980, 290), (1160, 250))):
        c.save()
        lay = c.saveLayerAlpha(None, int(255 * dim))
        tree(c, x, 470 + (k % 2) * 30, h, t, seed=k, fruits=(0xE8705F, 0xF2C14E)[k % 2])
        c.restoreToCount(lay)
        c.restore()
    tree(c, 640, 470, 320, t, seed=9, leaf=0x4F8A49, sway=1 + 3 * veil)   # l'arbre : aucun fruit dessiné
    if one > 0:
        g = skia.Paint(AntiAlias=True)
        g.setShader(skia.GradientShader.MakeRadial(skia.Point(640, 330), 260, [C(0xFFFFFF, int(60 * one)), C(0xFFFFFF, 0)]))
        c.drawCircle(640, 330, 260, g)
    for k in range(12):
        x = 60 + (k * 107) % 1160
        c.drawCircle(x, 520 + (k * 31) % 60, 7, paint((0xF2C14E, 0xE8705F, 0xFFFFFF, 0xB98AE0)[k % 4]))
    birds(c, t, n=3, y=150, speed=40, seed=2)
    if light < 1:
        c.drawRect(skia.Rect(0, 0, W, H), paint(0x6E7A88, int(60 * (1 - light))))
    motes(c, t, (0, 100, W, 560), n=20, color=0xFFF4D0, seed=0.4)


def adam_jardin(c, t, d, m):
    garden(c, t, one=appear(t, m, '05'))


def adam_arbre(c, t, d, m):
    garden(c, t, veil=0.5 * ease(t / 3), one=1.0, light=1 - 0.4 * ease(t / 3))


def adam_retour_lumiere(c, t, d, m):
    k = ease(clamp01((t - 1.0) / (d - 2)))
    garden(c, t, veil=0.5 * (1 - k), light=0.6 + 0.4 * k)
    if k > 0:
        c.drawRect(skia.Rect(0, 0, W, H), paint(0xFFD88A, int(50 * k)))


def adam_porte(c, t, d, m):
    """La porte s'ouvre ; Nour sort avec un torchon pour essuyer la tache."""
    living_room(c, t)
    c.drawRect(skia.Rect(1080, 250, 1240, 600), paint(0x5A3A22))
    op = ease(t / 0.8)
    c.drawRect(skia.Rect(1080, 250, lerp(1240, 1100, op), 600), paint(0x7A5232))
    c.drawOval(skia.Rect(440, 580, 780, 642), paint(0xF29E38, 220))
    x = lerp(1160, 700, ease(clamp01((t - 0.6) / 1.8)))
    kid(c, x, 640, 0.95, look=-0.6, walk=t * 12 if t < 2.4 else None, blink=blink_at(t, 0.3), mood='neutral', **NOUR)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 60, 520, x - 20, 560), 6, 6), paint(0xFFFFFF))   # le torchon
    c.drawLine(x - 60, 532, x - 20, 532, paint(0x4C7BD0, stroke=3))


# ====================== Le repas ======================

def fries_plate(c, x, y, s=1.0, left=12):
    c.drawOval(skia.Rect(x - 130 * s, y - 30 * s, x + 130 * s, y + 30 * s), paint(0xFFFFFF))
    for k in range(left):
        a = k * 0.53
        fx, fy = x + math.cos(a * 3) * 80 * s * ((k % 4) / 4 + 0.2), y + math.sin(a * 5) * 14 * s
        c.save(); c.translate(fx, fy - 10 * s); c.rotate(-30 + (k * 37) % 60)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-26 * s, -5 * s, 26 * s, 5 * s), 3, 3), paint(0xF5C451))
        c.restore()


def repas_diner(c, t, d, m):
    """Adam pioche les frites partout dans le plat ; Nour rit ; papa sourit."""
    kitchen(c, t, morning=False)
    t0, t1 = m['01']
    adult(c, 1060, 640, 1.0, *PAPA, beard=True, look=-0.6, blink=blink_at(t, 0.4), mood='happy')
    kid(c, 860, 640, 0.95, look=-0.5, blink=blink_at(t, 1.1), mood='happy', bob=abs(math.sin(t * 8)) * 3, **NOUR)
    kid(c, 640, 640, 0.95, look=0.6, blink=blink_at(t, 2.0), mood='happy', **ADAM)
    fries_plate(c, 900, 432, 0.9)
    ph = t * 2.2   # la fourchette d'Adam va partout
    fx, fy = 900 + 120 * math.sin(ph), 400 + 10 * math.sin(ph * 2.3)
    c.drawLine(fx, fy, fx - 60, fy + 60, paint(0xB0B7BD, stroke=6))
    q = pop(t, t0 + (t1 - t0) * 0.7)
    if q > 0:
        bubble(c, 'Je connais une histoire…', 1000, 300, q, 32)


def old_dish(c, t, food=1.0, wobble=0.0):
    """Vu d'en haut : un grand plat d'autrefois sur une nappe, dans une pièce simple. Personne."""
    vgrad(c, 0xE9D9BC, 0xDCC7A2)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(240, 70, 1040, 650), 20, 20), paint(0xF4ECDA))   # la nappe
    for k in range(8):
        c.drawLine(240, 100 + k * 75, 1040, 100 + k * 75, paint(0xE2D3B4, stroke=3))
    c.drawCircle(640, 360, 220, paint(0xC08A4E))
    c.drawCircle(640, 360, 196, paint(0xE7C79A))
    for k in range(int(26 * food)):   # le repas dans le plat
        a = k * 2.4
        r = 30 + (k * 53) % 150
        x = 640 + math.cos(a) * r + wobble * 6 * math.sin(t * 5 + k)
        y = 360 + math.sin(a) * r + wobble * 6 * math.cos(t * 4 + k)
        c.drawCircle(x, y, 11, paint((0xD9A066, 0xF2D6A0, 0x9C6B40)[k % 3]))


def repas_autrefois(c, t, d, m):
    old_dish(c, t, wobble=appear(t, m, '03'))


ADVICE = ['Bismillah', 'Main droite', 'Devant soi']


def repas_conseils(c, t, d, m):
    """Trois petites lumières au bord du plat, une par conseil, avec son nom."""
    old_dish(c, t)
    t4, t5 = m['04'], m['05']
    starts = [t4[1] - 1.0, t5[0] + 0.4, t5[0] + (t5[1] - t5[0]) * 0.55]
    for k, (st, name) in enumerate(zip(starts, ADVICE)):
        sc = pop(t, st, 0.5)
        if sc <= 0:
            continue
        ang = math.radians(-150 + k * 60)
        x, y = 640 + math.cos(ang) * 300, 360 - math.sin(ang) * 250
        g = skia.Paint(AntiAlias=True)
        g.setShader(skia.GradientShader.MakeRadial(skia.Point(x, y), 60, [C(0xFFE9A8, 220), C(0xFFE9A8, 0)]))
        c.drawCircle(x, y, 60 * sc, g)
        c.drawCircle(x, y, 14 * sc, paint(0xFFF8E0))
        bubble(c, f'{k + 1}. {name}', x, y + 80, sc, 30, 0x0F6B63)


def repas_temps(c, t, d, m):
    old_dish(c, t)
    a = t / d   # la lumière du soleil tourne sur la nappe : le temps passe
    poly(c, [(240 + 800 * a, 70), (440 + 800 * a, 70), (240 + 800 * a, 650), (40 + 800 * a, 650)], 0xFFF3C8, 70)


def repas_adam(c, t, d, m):
    """Adam mange de la main droite, ce qui est devant lui ; à la fin, « al-hamdu lillah »."""
    kitchen(c, t, morning=False)
    t0 = m['08'][0]
    end = m['09'][0]
    left = int(lerp(12, 0, clamp01(t / max(end, 1))))
    adult(c, 1060, 640, 1.0, *PAPA, beard=True, look=-0.6, blink=blink_at(t, 0.4), mood='happy')
    kid(c, 860, 640, 0.95, look=-0.5, blink=blink_at(t, 1.1), mood='happy', **NOUR)
    kid(c, 640, 640, 0.95, look=0.6, blink=blink_at(t, 2.0), mood='happy', **ADAM)
    c.drawOval(skia.Rect(640, 420, 780, 446), paint(0xFFFFFF))   # l'assiette d'Adam, devant lui
    fries_plate(c, 710, 432, 0.45, left=left)
    if t < end:
        fy = 410 - 30 * abs(math.sin(t * 2))
        c.drawLine(680, fy, 660, fy + 50, paint(0xB0B7BD, stroke=6))
    q = pop(t, m['09'][0] + 1.0)
    if q > 0:
        bubble(c, 'Al-hamdu lillah !', 640, 300, q, 34, 0x1F6F4A)


# ====================== Partager ======================

def biscuits(c, x, y, n=4, s=1.0):
    for k in range(n):
        c.drawCircle(x + k * 44 * s, y, 20 * s, paint(0x6B3E26))
        c.drawCircle(x + k * 44 * s, y, 13 * s, paint(0x8B5A3C))


def recre(c, t, d, m):
    """À la récré : Adam ouvre son paquet de quatre biscuits ; Sami, à côté, regarde ses chaussures."""
    vgrad(c, 0xBFE3F2, 0xEAF7FB, 0, 380)
    c.drawRect(skia.Rect(0, 230, W, 470), paint(0xE8B48A))   # le mur de l'école
    for x in range(0, W, 90):
        c.drawLine(x, 230, x, 470, paint(0xD9A47A, stroke=3))
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xB8B8B0))
    c.drawRect(skia.Rect(380, 540, 900, 560), paint(0x8D6440))   # le banc
    c.drawRect(skia.Rect(400, 560, 416, 640), paint(0x6E4B2E)); c.drawRect(skia.Rect(864, 560, 880, 640), paint(0x6E4B2E))
    kid(c, 520, 600, 1.0, sitting=True, look=0.4, blink=blink_at(t, 0.4), swing=t * 2, **ADAM)
    kid(c, 760, 600, 1.0, sitting=True, look=-0.1, head_down=1.0, blink=blink_at(t, 1.2), mood='sad', **SAMI)
    k = appear(t, m, '01', 1.0)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(560, 470, 700, 520), 8, 8), paint(0x4C7BD0))
    if k > 0:
        biscuits(c, 575, 494, 4, 0.75)


def calm_sky(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xF3FAFD)
    clouds(c, t, [(100, 200, 0.9, 4), (800, 300, 0.7, 3), (500, 120, 0.5, 2)])
    birds(c, t, n=2, y=420, speed=30, seed=3)


def camp_tissu(c, t, d, m):
    desert(c, t, light=0.5)
    for x, y, s in ((230, 540, 1.1), (1050, 520, 0.9)):
        tent(c, x, y, s, 0xC99A6B, 0xA97E55)
    poly(c, [(450, 560), (830, 560), (900, 660), (380, 660)], 0xD8C9A8)   # le tissu au sol, vide
    poly(c, [(450, 560), (830, 560), (900, 660), (380, 660)], 0xB8A780, 0)


ITEMS = ['datte'] * 4 + ['pain'] * 4 + ['farine'] * 4   # chaque tas : une datte, un pain, un peu de farine


def item(c, kind, x, y):
    if kind == 'datte':
        c.drawOval(skia.Rect(x - 12, y - 22, x + 12, y + 22), paint(0x7A3B1E))
    elif kind == 'pain':
        c.drawOval(skia.Rect(x - 34, y - 22, x + 34, y + 22), paint(0xD9A066))
        c.drawLine(x - 14, y - 8, x + 14, y - 8, paint(0xB07A45, stroke=3))
    else:
        c.drawOval(skia.Rect(x - 30, y - 16, x + 30, y + 16), paint(0xFFFFFF))
        c.drawOval(skia.Rect(x - 18, y - 24, x + 18, y + 4), paint(0xF6F2EA))


def tissu(c, t, d, m, piles=None):
    """Vu d'en haut : les choses arrivent une à une sur le tissu, puis se rangent en tas égaux."""
    vgrad(c, 0xE9C391, 0xDDB079)
    for k in range(30):
        c.drawCircle((k * 211) % W, (k * 97) % H, 3, paint(0xC99868))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(200, 90, 1080, 630), 10, 10), paint(0xEDE2C8))
    for k in range(6):
        c.drawLine(200, 120 + k * 100, 1080, 120 + k * 100, paint(0xC2603A, 90, stroke=5))
    t6 = m.get('06', (0, 1))
    t7 = m.get('07', (99, 100))
    for k, kind in enumerate(ITEMS):
        x0, y0 = 300 + (k * 263) % 680, 170 + (k * 151) % 380
        pile = k % 4   # quatre tas égaux
        slot = k // 4
        x1, y1 = 330 + pile * 205, 360 + (slot - 1) * 70
        if piles is None:
            arrive = t6[0] + 0.3 + k * (t6[1] - t6[0] - 0.3) / len(ITEMS)
            if t < arrive:
                continue
            f = ease(clamp01((t - arrive) / 0.4))
            mv = ease(clamp01((t - t7[0] - k * 0.08) / 1.2))
            x, y = lerp(x0, x1, mv), lerp(y0 - 120 * (1 - f), y1, mv)
        else:
            x, y = x1, y1
        item(c, kind, x, y)
    if piles is not None:
        g = 0.5 + 0.5 * math.sin(t * 2)
        for p in range(4):
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(255 + p * 205, 250, 405 + p * 205, 470), 20, 20),
                        paint(0xF5A524, int(120 * g), stroke=5))
        c.drawRect(skia.Rect(0, 0, W, H), paint(0xFFE9A8, 40))


def figure_biscuits(c, t):
    kid(c, 560, 680, 1.0, look=0.5, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **ADAM)
    kid(c, 760, 680, 1.0, look=-0.1, head_down=1.0, blink=blink_at(t, 1.0), mood='sad', **SAMI)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(570, 680, 730, 712), 8, 8), paint(0x8D6440))
    biscuits(c, 590, 668, 4, 0.7)


# ====================== Le soleil et la lune ======================

def moon_phase(c, x, y, r, phase, sky=0x1B2A4E):
    """phase : 0 = nouvelle lune, 0.25 = premier quartier, 0.5 = pleine lune, 1 = de nouveau toute fine.
    La partie éclairée : le bord de la lune d'un côté, la ligne d'ombre (une demi-ellipse) de l'autre."""
    c.drawCircle(x, y, r, paint(0xF4F1E4, 40))   # la partie sombre, à peine visible
    side = 1 if phase < 0.5 else -1
    k = math.cos(2 * math.pi * phase)
    p = skia.Path()
    n = 40
    for i in range(n + 1):
        th = math.radians(-90 + 180 * i / n)
        px, py = x + side * r * math.cos(th), y + r * math.sin(th)
        (p.moveTo if i == 0 else p.lineTo)(px, py)
    for i in range(n, -1, -1):
        th = math.radians(-90 + 180 * i / n)
        p.lineTo(x + side * r * math.cos(th) * k, y + r * math.sin(th))
    p.close()
    c.drawPath(p, paint(0xF4F1E4))


def window_night(c, t, d, m):
    """Nour à la fenêtre, de dos ; une lune toute fine."""
    c.drawRect(skia.Rect(0, 0, W, H), paint(0x3A3550))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(300, 80, 980, 520), 14, 14), paint(0xFFFFFF))
    vgrad(c, 0x0E1A3A, 0x2A3F6E, 94, 506, 314, 966)
    c.save(); c.clipRect(skia.Rect(314, 94, 966, 506))
    stars(c, t, n=40, a=0.8)
    moon_phase(c, 760, 220, 50, 0.92, sky=0x16244A)
    c.restore()
    c.drawLine(640, 94, 640, 506, paint(0xFFFFFF, stroke=10))
    c.drawRect(skia.Rect(0, 600, W, H), paint(0x2E2A40))
    kid(c, 560, 700, 1.3, back=True, bob=math.sin(t * 2), **NOUR)


def sun_day(c, t, d, m, trail=False):
    """Le soleil se lève, traverse le ciel, se couche ; puis sa course laisse une ligne dorée."""
    if trail:
        k = 1.0
    else:
        t0, t1 = m['02'][0], m['03'][1]
        k = clamp01((t - t0) / max(t1 - t0, 1))
    day = math.sin(math.pi * k) if not trail else 0.85
    vgrad(c, mix(0x2A3F6E, 0x8CC6E6, day), mix(0xF7B58A, 0xEAF7FB, day), 0, H)
    if trail:
        p = skia.Path()
        for i in range(61):
            kk = i / 60
            x, y = lerp(100, 1180, kk), 560 - 420 * math.sin(math.pi * kk)
            (p.moveTo if i == 0 else p.lineTo)(x, y)
        c.save()
        c.clipRect(skia.Rect(0, 0, lerp(100, 1180, ease(clamp01((t - m['04'][0]) / 3))), H))
        c.drawPath(p, paint(0xF5A524, stroke=6))
        c.restore()
        x = lerp(100, 1180, ease(clamp01((t - m['04'][0]) / 3)))
        y = 560 - 420 * math.sin(math.pi * (x - 100) / 1080)
        c.drawCircle(x, y, 50, paint(0xFFE08A))
        f = clamp01((t - m['04'][0] - 3) / 0.6)
        if f > 0:   # « un lieu qu'Il a fixé » : la fin du chemin est marquée
            c.drawCircle(1180, 560, 16 + 4 * math.sin(t * 4), paint(0xF5A524, int(255 * f), stroke=5))
    else:
        x, y = lerp(100, 1180, k), 560 - 420 * math.sin(math.pi * k)
        g = skia.Paint(AntiAlias=True)
        g.setShader(skia.GradientShader.MakeRadial(skia.Point(x, y), 170, [C(0xFFE9A8, 160), C(0xFFE9A8, 0)]))
        c.drawCircle(x, y, 170, g)
        c.drawCircle(x, y, 56, paint(mix(0xFF9E5E, 0xFFE08A, day)))
    birds(c, t, n=3, y=220, speed=50, seed=1)
    hills(c, 560, 60, mix(0x2C3B4E, 0x7FA86A, day if not trail else 1), phase=0.6, n=3)
    c.drawRect(skia.Rect(0, 600, W, H), paint(mix(0x223042, 0x6E9A5C, day if not trail else 1)))


def frond(c, x, y, s, a=255):
    """Une vieille branche de palmier séchée, courbée (dessin d'objet)."""
    p = skia.Path()
    p.moveTo(x, y); p.cubicTo(x + 40 * s, y - 160 * s, x + 160 * s, y - 230 * s, x + 260 * s, y - 200 * s)
    c.drawPath(p, paint(0xB08A5A, a, stroke=10 * s))
    for k in range(10):
        f = 0.15 + k * 0.08
        bx = x + (40 * 3 * f * (1 - f) ** 2 + 160 * 3 * f * f * (1 - f) + 260 * f ** 3) * s
        by = y + (-160 * 3 * f * (1 - f) ** 2 - 230 * 3 * f * f * (1 - f) - 200 * f ** 3) * s
        c.drawLine(bx, by, bx + 30 * s, by + 40 * s, paint(0xB08A5A, a, stroke=4 * s))


def moon_night(c, t, d, m):
    vgrad(c, 0x0E1A3A, 0x2A3F6E)
    stars(c, t, n=70)
    t0, t1 = m['05'][0], m['06'][1]
    k = clamp01((t - t0) / max(t1 - t0 - 1.5, 1))
    ph = lerp(0.08, 0.92, k)
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(640, 300), 200, [C(0xEAF0FF, 60), C(0xEAF0FF, 0)]))
    c.drawCircle(640, 300, 200, g)
    moon_phase(c, 640, 300, 110, ph, sky=0x15234A)
    for i in range(9):   # les étapes, nuit après nuit
        x = 280 + i * 90
        moon_phase(c, x, 600, 26, 0.08 + i * 0.11, sky=0x283C69)
        if abs((0.08 + i * 0.11) - ph) < 0.06:
            c.drawCircle(x, 600, 34, paint(0xF5A524, stroke=3))
    f = appear(t, m, '06', 1.0)
    if f > 0:
        frond(c, 860, 470, 1.0, int(255 * f))


def orbits(c, t, d, m):
    """Le soleil et la lune, chacun sur sa ligne, qui ne se croisent jamais ; le jour puis la nuit."""
    k = 0.5 + 0.5 * math.sin(t * 0.6)
    vgrad(c, mix(0x1B2A4E, 0x8CC6E6, k), mix(0x2A3F6E, 0xEAF7FB, k))
    stars(c, t, n=40, a=1 - k)
    for r, col in ((300, 0xF5A524), (190, 0xC9D3E8)):
        c.drawOval(skia.Rect(640 - r * 1.7, 340 - r * 0.7, 640 + r * 1.7, 340 + r * 0.7), paint(col, 160, stroke=4))
    a = t * 0.5
    c.drawCircle(640 + math.cos(a) * 510, 340 + math.sin(a) * 210, 40, paint(0xFFD45E))
    c.drawCircle(640 + math.cos(a * 1.3 + 2) * 323, 340 + math.sin(a * 1.3 + 2) * 133, 26, paint(0xF4F1E4))
    f = appear(t, m, '09')
    if f > 0:   # « comme un poisson dans l'eau »
        x = (t * 120) % (W + 200) - 100
        c.save(); c.translate(x, 640 + 10 * math.sin(t * 3))
        lay = c.saveLayerAlpha(None, int(255 * f))
        c.drawOval(skia.Rect(-40, -18, 26, 18), paint(0x4C9BD0)); poly(c, [(-38, 0), (-64, -18), (-64, 18)], 0x4C9BD0)
        c.drawCircle(12, -4, 4, paint(INK))
        c.restoreToCount(lay)
        c.restore()
        for j in range(3):
            c.drawLine(0, 680 + j * 12, W, 680 + j * 12, paint(0x7EC4E8, int(120 * f), stroke=3))


def starry(c, t, d, m):
    vgrad(c, 0x0E1A3A, 0x2A3F6E)
    stars(c, t, n=90)
    moon_phase(c, 980, 160, 44, 0.3, sky=0x12204A)
    hills(c, 620, 50, 0x1F2A45, phase=0.8, n=3)
    c.drawRect(skia.Rect(0, 650, W, H), paint(0x182238))


# ====================== Les plans ======================

def plan(video):
    film = Film(video)
    Q = lambda lines, fig=None: (lambda c, t, d, m: question_card(c, t, lines, fig))
    def F(c, t):
        kid(c, 640, 680, 1.05, look=0.2, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **NOUR)
    def FA(c, t):
        kid(c, 640, 680, 1.05, look=0.2, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **ADAM)
    if video == 'coran-adam':
        V, BG = 0x5B3A9E, (0xEFE6FF, 0xF8F4FF)
        P = [
            ('01_chambre', adam_chambre, ['01'], 0.8, 1.0, dict(top=True)),
            ('02_ciel', adam_ciel, ['02', '03'], 1.4, 1.2, dict(top=True)),
            ('03_jardin', adam_jardin, ['04', '05'], 0.6, 1.0, dict(top=True)),
            ('04_arbre', adam_arbre, ['06'], 0.6, 1.2, dict(top=True)),
            ('05_pardon', adam_retour_lumiere, ['07', '08', '09'], 2.0, 1.4, dict(top=True)),
            ('06_porte', adam_porte, [], 0.6, 3.2, {}),
            ('07_retenir', lambda c, t, d, m: refrain(c, t, 'Je me trompe, je dis pardon.', color=V, bg=BG), ['10'], 0.6, 1.8,
             dict(no_caption=True)),
            ('08_question', Q(['Nour a renversé son jus.', 'Que peut-elle faire, comme Adam ?'], F), ['11'], 0.5, 2.2,
             dict(no_caption=True, fade_out=0.8)),
        ]
    elif video == 'pratique-invocation-repas':
        V, BG = 0x0F6B63, (0xDDF3F1, 0xF3FBFA)
        P = [
            ('01_diner', repas_diner, ['01'], 0.8, 1.0, dict(top=True)),
            ('02_autrefois', repas_autrefois, ['02', '03'], 1.4, 0.8, dict(top=True)),
            ('03_conseils', repas_conseils, ['04', '05', '06'], 1.8, 1.4, dict(top=True)),
            ('04_temps', repas_temps, ['07'], 0.6, 1.0, dict(top=True)),
            ('05_adam', repas_adam, ['08', '09'], 0.6, 2.0, dict(top=True)),
            ('06_retenir', lambda c, t, d, m: refrain(c, t, 'Bismillah avant, al-hamdu lillah après.', color=V, bg=BG),
             ['10'], 0.6, 1.8, dict(no_caption=True)),
            ('07_question', Q(["Qu'a conseillé le Prophète ﷺ", "à 'Umar pendant le repas ?"], FA), ['11'], 0.5, 2.2,
             dict(no_caption=True, fade_out=0.8)),
        ]
    elif video == 'bon-caractere-partager':
        V, BG = 0xB4232A, (0xFFE3E3, 0xFFF5F5)
        P = [
            ('01_recre', recre, ['01'], 0.8, 1.0, dict(top=True)),
            ('02_ciel', calm_sky, ['02', '03'], 1.8, 1.0, dict(top=True)),
            ('03_campement', camp_tissu, ['04', '05'], 0.6, 1.0, dict(top=True)),
            ('04_tissu', tissu, ['06', '07'], 0.6, 2.0, dict(top=True)),
            ('05_tas', lambda c, t, d, m: tissu(c, t, d, m, piles=True), ['08', '09'], 1.8, 1.4, dict(top=True)),
            ('06_retenir', lambda c, t, d, m: refrain(c, t, "Ce que j'aime, je le partage.", color=V, bg=BG), ['10'], 0.6,
             1.8, dict(no_caption=True)),
            ('07_question', Q(['Adam a quatre biscuits, et Sami n\'a rien.', 'Que peut faire Adam ?'], figure_biscuits),
             ['11'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
        ]
    else:
        V, BG = 0x8A6100, (0xFFF4D1, 0xFFFBEB)
        P = [
            ('01_fenetre', window_night, ['01'], 0.8, 1.0, dict(top=True)),
            ('02_soleil', sun_day, ['02', '03'], 0.6, 0.8, dict(top=True)),
            ('03_chemin', lambda c, t, d, m: sun_day(c, t, d, m, trail=True), ['04'], 1.6, 1.6, dict(top=True)),
            ('04_lune', moon_night, ['05', '06'], 0.8, 1.6, dict(top=True)),
            ('05_orbites', orbits, ['07', '08', '09'], 0.6, 1.4, dict(top=True)),
            ('06_etoiles', starry, ['10'], 1.8, 1.2, dict(top=True)),
            ('07_retenir', lambda c, t, d, m: refrain(c, t, 'Le soleil, la lune : Allah a tout réglé.', color=V, bg=BG),
             ['11'], 0.6, 1.8, dict(no_caption=True)),
            ('08_question', Q(['Pourquoi la lune', 'change-t-elle de forme ?'], F), ['12'], 0.5, 2.2,
             dict(no_caption=True, fade_out=0.8)),
        ]
    return film, P


if __name__ == '__main__' and len(sys.argv) > 2:
    film, PLAN = plan(sys.argv[1])
    scenes = film.build(PLAN)
    amb = []
    if sys.argv[1] == 'bon-caractere-partager':
        t0 = sum(s.duration for s in scenes[:2])
        amb = [(t0, t0 + scenes[2].duration)]
    film.render(f'/tmp/vid/out_{film.video}', f'/tmp/vid/{film.video}.mp4', ambiance=amb)
