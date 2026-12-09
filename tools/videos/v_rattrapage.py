"""Les vidéos des leçons qui n'en avaient pas encore (9 décembre 2026), d'après docs/storyboards/<id>.md :
Dire la vérité, Pourquoi faire les ablutions ?, Al-Amin.
Usage : python3 v_rattrapage.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni compagnon, ni personne de l'histoire n'est montré, pas même une main,
une silhouette ou une ombre. La famille et l'enfant ne sont pas dessinés non plus : on les reconnaît
à leurs objets (le tablier de Maman, les clés de Papa). Seulement des décors, des objets et la lumière."""
import math
import os
import sys

import skia

from decors import living_room, mecca, question_card, refrain
from film import Film
from kit import (W, H, INK, TF_TITLE, birds, clamp01, clouds, draw_arabic, draw_text, ease, hills, lerp, measure,
                 mix, paint, palm, poly, vgrad, wrap)
from v_fleurs_1 import rrect
from v_fleurs_3 import ap
from v_jeune_arbre_1 import glow, label
from v_pousse_1 import SIRA, SIRA_BG
from v_pousse_2 import BON, BON_BG, PRAT, PRAT_BG

OR = 0xC9A24A
EAU = 0x7CC4E4


# ======================= Objets communs =======================
def headline(c, text, color, a=1.0, y=70, size=54):
    """Une phrase à retenir, en grand, dans un bandeau blanc en haut."""
    if a <= 0:
        return
    lines = wrap(text, size, W - 260, TF_TITLE)
    h = len(lines) * size * 1.25 + 40
    rrect(c, 110, y, W - 110, y + h, 28, 0xFFFFFF, a=int(235 * a))
    for k, ln in enumerate(lines):
        x = (W - measure(ln, size, TF_TITLE)) / 2
        draw_text(c, ln, x, y + 20 + size * 0.95 + k * size * 1.25, size, color, tf=TF_TITLE, a=int(255 * a))


def tag(c, text, cx, cy, size=30, color=INK, bg=0xFFF6E0, a=1.0):
    if a <= 0:
        return
    w = measure(text, size, TF_TITLE) + 44
    rrect(c, cx - w / 2, cy - size * 0.9, cx + w / 2, cy + size * 0.55, 16, bg, a=int(255 * a))
    rrect(c, cx - w / 2, cy - size * 0.9, cx + w / 2, cy + size * 0.55, 16, 0xC9A27A, a=int(255 * a), stroke=3)
    draw_text(c, text, cx - w / 2 + 22, cy + size * 0.25, size, color, tf=TF_TITLE, a=int(255 * a))


def keys_papa(c, x, y, s=1.0):
    """Les clés de Papa : un anneau, deux clés dorées, un porte-clés bleu."""
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawCircle(0, 0, 16, paint(0x8A8A8A, stroke=5))
    for ang, col in ((-30, 0xD9B44A), (25, 0xC9A24A)):
        c.save(); c.rotate(ang)
        rrect(c, 10, -6, 60, 6, 3, col)
        c.drawCircle(64, 0, 11, paint(col))
        rrect(c, 40, 6, 46, 14, 1, col); rrect(c, 50, 6, 56, 12, 1, col)
        c.restore()
    rrect(c, -40, 10, -14, 40, 8, 0x4C7BD0)
    c.restore()


def apron(c, x, y, s=1.0):
    """Le tablier de Maman, sur son crochet : rouge à pois blancs."""
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawCircle(0, 0, 7, paint(0x8A8A8A))
    c.drawLine(-26, 40, 0, 0, paint(0xD9534F, stroke=5)); c.drawLine(26, 40, 0, 0, paint(0xD9534F, stroke=5))
    p = skia.Path(); p.moveTo(-30, 40); p.lineTo(30, 40); p.lineTo(44, 170); p.quadTo(0, 184, -44, 170); p.close()
    c.drawPath(p, paint(0xD9534F))
    for px, py in ((-18, 70), (14, 86), (-6, 116), (22, 138), (-24, 146)):
        c.drawCircle(px, py, 5, paint(0xFFFFFF))
    rrect(c, -22, 100, 22, 130, 6, 0xC0433F)
    c.restore()


def quran_stand(c, x, y, s=1.0):
    """Un Coran ouvert sur un support en bois croisé (rahl)."""
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawLine(-120, 110, 110, -20, paint(0x9C7A52, stroke=22))
    c.drawLine(120, 110, -110, -20, paint(0x8D6440, stroke=22))
    poly(c, [(-190, -40), (0, 0), (0, 22), (-196, -18)], 0x2F7D5B)
    poly(c, [(190, -40), (0, 0), (0, 22), (196, -18)], 0x2F7D5B)
    poly(c, [(-180, -60), (0, -16), (0, 4), (-186, -40)], 0xFFFDF5)
    poly(c, [(180, -60), (0, -16), (0, 4), (186, -40)], 0xFFFDF5)
    for k in range(4):
        c.drawLine(-160, -52 + k * 9 + 4, -24, -20 + k * 9, paint(0xB9B2A0, stroke=2))
        c.drawLine(160, -52 + k * 9 + 4, 24, -20 + k * 9, paint(0xB9B2A0, stroke=2))
    c.drawLine(0, -16, 6, 60, paint(OR, stroke=5))
    c.restore()


def quran_plan(ref):
    def draw(c, t, d, m):
        vgrad(c, 0xF6EEDC, 0xEFE2C6, 0, 500)
        c.drawRect(skia.Rect(0, 500, W, H), paint(0xD9C3A0))
        rrect(c, 900, 70, 1160, 300, 10, 0xFFFFFF)
        vgrad(c, 0xFFE9B8, 0xBFE3F2, 82, 288, 912, 1148)
        c.drawLine(1030, 82, 1030, 288, paint(0xFFFFFF, stroke=8))
        poly(c, [(912, 288), (1148, 288), (980, 620), (700, 620)], 0xFFE3A8, 50)
        rrect(c, 360, 470, 920, 500, 10, 0xB5804D)
        c.drawRect(skia.Rect(390, 500, 410, 600), paint(0x8D6440))
        c.drawRect(skia.Rect(870, 500, 890, 600), paint(0x8D6440))
        quran_stand(c, 640, 380, 1.1)
        tag(c, ref, 640, 180, 34, a=ease(clamp01((t - 0.8) / 0.6)))
    return draw


def amin_word(c, t, a):
    if a <= 0:
        return
    glow(c, 640, 205, 260, a=150 * a)
    draw_arabic(c, 'الأَمِين', 640, 250, 120, OR, int(255 * a))
    tag(c, 'al-Amin · le digne de confiance', 640, 330, 32, color=0x6A4A20, a=a)


def Qc(lines):
    return lambda c, t, d, m: question_card(c, t, lines)


# ======================= Dire la vérité =======================
def vase_pieces(c, x, y, gather=0.0):
    """Le vase bleu cassé en quatre morceaux, puis rassemblés sur un plateau."""
    if gather > 0:
        rrect(c, x - 110, y + 8, x + 110, y + 30, 10, 0xB5804D, a=int(255 * gather))
    spots = [(-80, 0, 20), (-20, 14, -35), (40, -4, 60), (95, 12, -10)]
    for k, (dx, dy, rot) in enumerate(spots):
        px, py = lerp(x + dx, x - 60 + k * 40, gather), lerp(y + dy, y, gather)
        c.save(); c.translate(px, py); c.rotate(lerp(rot, 0, gather))
        poly(c, [(-22, 6), (0, -26), (22, 6)], 0x8CC7E8)
        c.drawLine(-14, -2, 14, -2, paint(0x5FA8D3, stroke=3))
        c.restore()


def no_rug(c):
    c.drawRect(skia.Rect(630, 550, 970, 610), paint(0xD9C3A0))


def salon_casse(c, t, d, m):
    living_room(c, t)
    no_rug(c)
    # la porte de la cuisine, entrouverte, et le tablier de Maman
    rrect(c, 1080, 230, 1240, 480, 6, 0xF2C38B)
    poly(c, [(1080, 230), (1130, 244), (1130, 470), (1080, 480)], 0xE0A96E)
    apron(c, 1040, 260, 0.75)
    # la table basse, la flaque, les fleurs, le vase cassé
    rrect(c, 520, 470, 860, 490, 8, 0xB5804D)
    c.drawRect(skia.Rect(540, 490, 556, 560), paint(0x8D6440)); c.drawRect(skia.Rect(824, 490, 840, 560), paint(0x8D6440))
    c.drawOval(skia.Rect(560, 600, 820, 640), paint(0xBFE3F2))
    for k in range(3):
        c.save(); c.translate(600 + k * 60, 625); c.rotate(-10 + k * 15)
        c.drawLine(-30, 0, 20, 0, paint(0x5E9B57, stroke=4)); c.drawCircle(26, 0, 12, paint(0xF2C14E))
        c.restore()
    vase_pieces(c, 690, 590)
    # le ballon qui roule jusqu'au canapé
    k = ease(clamp01(t / 3.0))
    bx = lerp(820, 460, k)
    c.save(); c.translate(bx, 610); c.rotate(-k * 540)
    c.drawCircle(0, 0, 34, paint(0xD9534F))
    c.drawRect(skia.Rect(-34, -7, 34, 7), paint(0xFFFFFF))
    c.restore()
    # l'horloge
    c.drawCircle(640, 150, 46, paint(0xFFFFFF)); c.drawCircle(640, 150, 46, paint(0x9C7A52, stroke=6))
    c.drawLine(640, 150, 640, 118, paint(INK, stroke=5))
    a = t * 2 * math.pi / 6
    c.drawLine(640, 150, 640 + 34 * math.sin(a), 150 - 34 * math.cos(a), paint(0xD9534F, stroke=3))


def mecque_amin(c, t, d, m):
    mecca(c, t)
    amin_word(c, t, ease(clamp01((t - 0.6) / 1.4)))


def safa(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xFBE6C2, 0, 470)
    clouds(c, t, [(260, 110, 0.6, 8), (880, 80, 0.5, 6)], a=220)
    birds(c, t, n=3, y=160, speed=40, color=0x7A5A3A, seed=2)
    hills(c, 420, 60, 0xE9C391, phase=0.8, n=2)
    c.drawRect(skia.Rect(0, 450, W, H), paint(0xEFD7AE))
    # la colline d'as-Safa : un gros rocher et trois marches
    c.drawOval(skia.Rect(80, 250, 560, 560), paint(0xC9A27A))
    c.drawOval(skia.Rect(140, 280, 420, 420), paint(0xD8B48C))
    for k in range(3):
        rrect(c, 470 + k * 50, 470 - k * 34, 600 + k * 50, 500 - k * 34, 6, 0xB8936A)
    # des traces de pas, venues de partout, qui vont vers la colline
    a = ease(clamp01((t - 0.5) / 2.5))
    n = int(36 * a)
    for i in range(n):
        line = i % 4
        k = i // 4
        sx, sy = [(1250, 680), (1250, 520), (900, 715), (640, 715)][line]
        x = lerp(sx, 640, k / 9)
        y = lerp(sy, 540, k / 9) + (8 if k % 2 else -8)
        c.drawOval(skia.Rect(x - 12, y - 7, x + 12, y + 7), paint(0xB8936A))
    palm(c, 1150, 470, 150, t, seed=2)


def chemin_bien(c, t, d, m):
    vgrad(c, 0xBFE3F2, 0xEAF6E4, 0, 420)
    c.drawCircle(1080, 130, 54, paint(0xFFE08A))
    hills(c, 400, 40, 0xA8D08D, phase=0.3)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0x9CC77D))
    # le jardin, au bout du chemin
    c.drawRect(skia.Rect(866, 250, 894, 400), paint(0x8B6B47))
    c.drawCircle(880, 230, 110, paint(0x5E9B57))
    for k in range(14):
        c.drawCircle(880 + 80 * math.cos(k * 2.3), 230 + 70 * math.sin(k * 1.7), 9, paint(0xFFFFFF))
    # le chemin de pierres, qui s'éclaire pierre après pierre
    pts = [(240, 690), (330, 640), (300, 585), (400, 545), (500, 520), (590, 490), (680, 470), (760, 440)]
    r = ap(t, m, '04')
    span = (m['04'][1] - m['04'][0]) if '04' in m else 4.0
    for k, (x, y) in enumerate(pts):
        lit = clamp01((t - (m['04'][0] if '04' in m else 0) - k * span / 9) / 0.5) if r > 0 else 0
        s = 1 - k * 0.06
        c.drawOval(skia.Rect(x - 46 * s, y - 20 * s, x + 46 * s, y + 20 * s), paint(mix(0xB9B9B0, 0xFFE9A0, lit)))


def plateau(c, t, d, m):
    living_room(c, t)
    no_rug(c)
    vase_pieces(c, 640, 590, gather=1.0)
    # le ballon, rangé dans un panier près du canapé
    rrect(c, 440, 560, 540, 640, 14, 0xC9A27A)
    c.drawCircle(490, 552, 32, paint(0xD9534F)); c.drawRect(skia.Rect(458, 546, 522, 558), paint(0xFFFFFF))
    rrect(c, 440, 580, 540, 640, 14, 0xB58A5A)
    c.drawCircle(640, 150, 46, paint(0xFFFFFF)); c.drawCircle(640, 150, 46, paint(0x9C7A52, stroke=6))
    c.drawLine(640, 150, 640, 118, paint(INK, stroke=5))
    a = t * 2 * math.pi / 6
    c.drawLine(640, 150, 640 + 34 * math.sin(a), 150 - 34 * math.cos(a), paint(0xD9534F, stroke=3))


def cuisine_ouverte(c, t, d, m):
    # le couloir, et la porte de la cuisine qui s'ouvre sur la lumière
    vgrad(c, 0xEADFCB, 0xE0D2B8, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xB8936A))
    poly(c, [(0, 720), (420, 520), (860, 520), (W, 720)], 0xC9A27A)
    o = ease(clamp01(t / 2.0))
    rrect(c, 420, 230, 860, 520, 4, mix(0xC98E5A, 0xFFF1CF, o))
    glow(c, 640, 420, 420, color=0xFFE3A8, a=200 * o)
    poly(c, [(420, 520), (860, 520), (1020, 720), (260, 720)], 0xFFE3A8, int(120 * o))
    # dans la cuisine : la table, deux verres de lait, des biscuits
    a = clamp01((o - 0.3) / 0.7)
    rrect(c, 500, 430, 780, 446, 6, 0xB5804D, a=int(255 * a))
    for gx in (560, 620):
        rrect(c, gx - 16, 380, gx + 16, 430, 6, 0xFFFFFF, a=int(255 * a))
    c.drawOval(skia.Rect(670, 414, 750, 432), paint(0xFFFFFF, int(255 * a)))
    for bx in (690, 710, 730):
        c.drawCircle(bx, 412, 10, paint(0xD9A15A, int(255 * a)))
    # la porte ouverte (battant), le tablier de Maman
    poly(c, [(860, 230), (960, 200), (960, 560), (860, 520)], 0xC98E5A)
    apron(c, 1030, 250, 0.8)
    # le plateau avec les morceaux du vase, au premier plan
    vase_pieces(c, 300, 650, gather=1.0)
    headline(c, 'Je dis la vérité, même quand j\'ai peur.', BON, a=ap(t, m, '05'), y=40)


def plan_verite(film):
    return [
        ('01_salon', salon_casse, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_mecque', mecque_amin, ['02'], 1.4, 0.8, dict(top=False)),
        ('03_safa', safa, ['03'], 0.6, 0.8, dict(top=True)),
        ('04_chemin', chemin_bien, ['04'], 0.4, 1.0, dict(top=True)),
        ('05_plateau', plateau, [], 2.6, 0.0, dict(no_caption=True)),
        ('06_cuisine', cuisine_ouverte, ['05'], 2.0, 2.2, dict(no_caption=True)),
        ('07_question', Qc(['Que dois-tu faire ?']), ['06'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Pourquoi faire les ablutions ? =======================
def tiles(c):
    vgrad(c, 0xFFFFFF, 0xF4F8FA, 0, H)
    for x in range(0, W, 80):
        c.drawLine(x, 0, x, H, paint(0xBFE3F2, stroke=2))
    for y in range(0, H, 80):
        c.drawLine(0, y, W, y, paint(0xBFE3F2, stroke=2))


def sink(c, t, flow=1.0):
    rrect(c, 380, 380, 900, 430, 24, 0xFFFFFF)
    rrect(c, 380, 380, 900, 430, 24, 0xD8E2E8, stroke=3)
    p = skia.Path(); p.moveTo(420, 430); p.quadTo(640, 600, 860, 430); p.close()
    c.drawPath(p, paint(0xFFFFFF)); c.drawPath(p, paint(0xD8E2E8, stroke=3))
    c.drawRect(skia.Rect(610, 520, 670, 720), paint(0xE6ECEF))
    # le robinet et le filet d'eau
    rrect(c, 625, 300, 655, 380, 8, 0xB9C3C9)
    rrect(c, 625, 290, 740, 316, 10, 0xB9C3C9)
    if flow > 0:
        w = 8 * flow
        c.drawRect(skia.Rect(728 - w / 2, 316, 728 + w / 2, 470), paint(EAU, 210))
        for k in range(3):
            r = ((t * 30 + k * 14) % 42)
            c.drawOval(skia.Rect(728 - r, 470 - r * 0.3, 728 + r, 470 + r * 0.3), paint(EAU, int(160 * (1 - r / 42)), stroke=3))


def towel(c, x, y):
    c.drawCircle(x, y, 8, paint(0x8A8A8A))
    rrect(c, x - 50, y + 6, x + 50, y + 200, 10, 0x4C7AA3)
    for k in range(3):
        c.drawLine(x - 50, y + 150 + k * 14, x + 50, y + 150 + k * 14, paint(0x3A6890, stroke=4))


def coin_ablutions(c, t, d, m):
    tiles(c)
    towel(c, 230, 300)
    sink(c, t)
    keys_papa(c, 470, 374, 0.8)
    # par la porte ouverte : le salon et le tapis de prière
    rrect(c, 1000, 150, 1240, 720, 6, 0xF3EBDD)
    c.drawRect(skia.Rect(1000, 560, 1240, 720), paint(0xD9C3A0))
    rrect(c, 1030, 600, 1220, 650, 6, 0x1F6F4A)
    rrect(c, 1040, 608, 1210, 642, 4, 0xE2B45A, stroke=3)
    c.drawRect(skia.Rect(990, 150, 1000, 720), paint(0xC9A27A))
    # la question, en petite bulle
    q = ap(t, m, '01', delay=max(0.0, (m['01'][1] - m['01'][0]) - 1.6) if '01' in m else 0)
    if q > 0:
        c.save(); c.translate(640, 620); c.scale(q, q)
        c.drawCircle(0, 0, 52, paint(0xFFFFFF)); c.drawCircle(0, 0, 52, paint(0x7CC4E4, stroke=4))
        draw_text(c, '?', -16, 26, 76, 0x4C7BD0, tf=TF_TITLE)
        c.restore()


def drop(c, x, y, s=1.0, color=EAU, a=255):
    c.save(); c.translate(x, y); c.scale(s, s)
    p = skia.Path(); p.moveTo(0, -40); p.cubicTo(18, -12, 30, 6, 30, 20); p.cubicTo(30, 38, 16, 50, 0, 50)
    p.cubicTo(-16, 50, -30, 38, -30, 20); p.cubicTo(-30, 6, -18, -12, 0, -40)
    c.drawPath(p, paint(color, a))
    c.drawOval(skia.Rect(-14, 4, -4, 24), paint(0xFFFFFF, int(a * 0.6)))
    c.restore()


def gouttes_mots(c, t, d, m):
    tiles(c)
    sink(c, t, flow=0)
    rrect(c, 625, 300, 655, 380, 8, 0xB9C3C9); rrect(c, 625, 290, 740, 316, 10, 0xB9C3C9)
    for k in range(6):
        ph = (t * 0.7 + k / 6) % 1
        drop(c, 728, lerp(330, 470, ph), 0.35, a=int(255 * (1 - ph * 0.3)))
    a1 = ease(clamp01((t - 0.4) / 0.6))
    a2 = ease(clamp01((t - 0.4 - 0.5 * ((m['02'][1] - m['02'][0]) if '02' in m else 2)) / 0.6))
    label(c, 'les ablutions', 640, 130, 72, PRAT, a=a1)
    label(c, "wudu'", 640, 230, 80, 0x4C7BD0, a=a2)


def quatre_gouttes(c, t, d, m):
    tiles(c)
    sink(c, t, flow=0)
    s0 = m['03'][0] if '03' in m else 0
    span = (m['03'][1] - s0) if '03' in m else 4
    for k in range(4):
        x = 340 + k * 200
        fall = ease(clamp01((t - s0 - k * span / 4) / 0.8))
        y = lerp(150, 470, fall)
        if k < 3:
            p = skia.Path(); p.moveTo(x + 40, 120); p.quadTo(x + 100, 70, x + 160, 120)
            c.drawPath(p, paint(PRAT, 140, stroke=4))
        if fall < 1:
            drop(c, lerp(x, 640, fall), y, 1.0)
            draw_text(c, str(k + 1), lerp(x, 640, fall) - 10, y + 34, 40, 0xFFFFFF, tf=TF_TITLE)
        else:
            r = clamp01((t - s0 - k * span / 4 - 0.8) / 0.8)
            if r < 1:
                c.drawOval(skia.Rect(640 - 120 * r, 470 - 20 * r, 640 + 120 * r, 470 + 20 * r), paint(EAU, int(200 * (1 - r)), stroke=4))
            draw_text(c, str(k + 1), x - 12, 180, 40, PRAT, tf=TF_TITLE, a=150)


def tapis_lumiere(c, t, d, m):
    living_room(c, t, light=0.8)
    glow(c, 800, 580, 260, color=0xFFF2C6, a=150)
    rrect(c, 980, 572, 1080, 596, 6, 0x4C7AA3)
    rrect(c, 980, 560, 1080, 576, 6, 0x5B8DB8)


def lavabo_fautes(c, t, d, m):
    # vu d'en haut : la porcelaine blanche, la bonde ; l'eau emporte les petits points gris
    vgrad(c, 0xEAF4F8, 0xDDEBF1)
    c.drawOval(skia.Rect(240, 80, 1040, 660), paint(0xFFFFFF))
    c.drawOval(skia.Rect(240, 80, 1040, 660), paint(0xD8E2E8, stroke=6))
    c.drawCircle(640, 370, 34, paint(0xB9C3C9)); c.drawCircle(640, 370, 20, paint(0x8A949A))
    s0 = m['06'][0] if '06' in m else 2.0
    w = ease(clamp01((t - s0 + 0.4) / 1.2))
    # une goutte qui se forme, pendant le silence
    if t < s0:
        drop(c, 640, 120, 0.3 + 0.4 * clamp01(t / max(s0, 0.1)))
    if w > 0:
        for k in range(5):
            r = 240 - ((t * 60 + k * 48) % 240)
            c.drawCircle(640, 370, r, paint(EAU, int(90 * w * (r / 240)), stroke=5))
    for i in range(22):
        ang0 = i * 2.39
        r0 = 120 + (i * 53) % 150
        go = ease(clamp01((t - s0 - (i % 6) * 0.35) / 2.4))
        r = r0 * (1 - go)
        ang = ang0 + go * 3.0
        a = int(255 * (1 - go))
        if a > 0:
            c.drawCircle(640 + r * math.cos(ang) * 1.3, 370 + r * math.sin(ang), 7, paint(0x8A8A8A, a))
    end = clamp01((t - s0 - 3.5) / 1.0)
    for k, (x, y) in enumerate(((470, 220), (820, 250), (560, 520))):
        c.drawCircle(x, y, 10, paint(0xFFFFFF, int(230 * end)))
        glow(c, x, y, 40, a=120 * end)


def plan_ablutions(film):
    return [
        ('01_lavabo', coin_ablutions, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_wudu', gouttes_mots, ['02'], 0.5, 0.8, dict()),
        ('03_ordre', quatre_gouttes, ['03'], 0.4, 1.4, dict()),
        ('04_coran', quran_plan("Sourate al-Ma'ida (5), verset 6"), ['04'], 0.6, 0.8, dict()),
        ('05_tapis', tapis_lumiere, ['05'], 0.5, 0.8, dict(top=True)),
        ('06_eau', lavabo_fautes, ['06'], 2.4, 2.0, dict()),
        ('07_retenir', lambda c, t, d, m: refrain(c, t, 'Avant de prier, je fais mes ablutions.', color=PRAT, bg=PRAT_BG),
         ['07'], 0.6, 1.8, dict(no_caption=True)),
        ('08_question', Qc(['Pourquoi fait-on les ablutions', 'avant la prière ?']), ['08'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Al-Amin =======================
def plant(c, x, y, fresh=1.0):
    poly(c, [(x - 34, y - 50), (x + 34, y - 50), (x + 26, y), (x - 26, y)], 0xC8662E)
    col = mix(0xB8A35A, 0x4F9A4A, fresh)
    for k in range(5):
        ang = math.radians(-150 + k * 30)
        droop = (1 - fresh) * 50
        ex, ey = x + 60 * math.cos(ang), y - 60 + 60 * math.sin(ang) * (1 - (1 - fresh) * 0.8) + droop * abs(math.cos(ang))
        c.drawLine(x, y - 50, ex, ey, paint(col, stroke=6))
        c.drawOval(skia.Rect(ex - 14, ey - 8, ex + 14, ey + 8), paint(col))


def key_tag(c, x, y, s=1.0, rot=0):
    """La clé du voisin, argentée, avec une étiquette où est dessiné un pot de fleurs."""
    c.save(); c.translate(x, y); c.scale(s, s); c.rotate(rot)
    c.drawCircle(0, 0, 20, paint(0xC9CED3)); c.drawCircle(0, 0, 8, paint(0xF3EBDD))
    rrect(c, 16, -6, 90, 6, 3, 0xC9CED3)
    rrect(c, 66, 6, 72, 16, 1, 0xC9CED3); rrect(c, 78, 6, 84, 14, 1, 0xC9CED3)
    c.drawLine(-14, -14, -40, -50, paint(0x9C7A52, stroke=2))
    rrect(c, -78, -100, -18, -48, 6, 0xF2D9A6)
    poly(c, [(-60, -70), (-36, -70), (-40, -56), (-56, -56)], 0xC8662E)
    c.drawCircle(-48, -80, 8, paint(0x5E9B57))
    c.restore()


def entree(c, t, d, m):
    vgrad(c, 0xF3EBDD, 0xEADFCB, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xD9C3A0))
    # la fenêtre : le balcon du voisin, ses plantes, sa valise qui s'en va
    rrect(c, 720, 80, 1200, 420, 10, 0xFFFFFF)
    c.save(); c.clipRect(skia.Rect(734, 94, 1186, 406))
    vgrad(c, 0xBFE3F2, 0xE7F5FA, 94, 406, 734, 1186)
    c.drawRect(skia.Rect(734, 300, 1186, 406), paint(0xE6D3B3))
    rrect(c, 760, 130, 900, 300, 6, 0x4C7BD0)
    for k in range(3):
        plant(c, 960 + k * 80, 300, fresh=0.2)
    c.drawLine(734, 260, 1186, 260, paint(0x9C9C9C, stroke=4))
    go = ease(clamp01((t - 0.8) / 3.0))
    sx = lerp(830, 1260, go)
    rrect(c, sx - 34, 320, sx + 34, 390, 8, 0x3A6FB0)
    c.drawLine(sx, 320, sx, 296, paint(0x2A2A2A, stroke=4)); c.drawLine(sx - 12, 296, sx + 12, 296, paint(0x2A2A2A, stroke=4))
    c.drawCircle(sx - 20, 394, 6, paint(0x2A2A2A)); c.drawCircle(sx + 20, 394, 6, paint(0x2A2A2A))
    c.restore()
    c.drawLine(960, 94, 960, 406, paint(0xFFFFFF, stroke=8))
    # la console de l'entrée, les clés de Papa, la clé du voisin
    rrect(c, 80, 480, 640, 506, 8, 0xB5804D)
    c.drawRect(skia.Rect(110, 506, 128, 680), paint(0x8D6440)); c.drawRect(skia.Rect(592, 506, 610, 680), paint(0x8D6440))
    keys_papa(c, 200, 462, 0.9)
    a = ap(t, m, '01', delay=1.0)
    c.save(); c.translate(420, 452); c.scale(0.8 + 0.2 * a, 0.8 + 0.2 * a)
    glow(c, 0, -30, 120, color=0xFFF2C6, a=160 * a)
    key_tag(c, 0, 0, 1.1)
    c.restore()


def mecque(c, t, d, m):
    mecca(c, t)


def coffre(c, x, y, s=1.0, opened=1.0, front=True, lid=True):
    c.save(); c.translate(x, y); c.scale(s, s)
    if lid:
        poly(c, [(-200, -40), (200, -40), (200, -40 - 110 * opened), (-200, -40 - 110 * opened)], 0x7A5634)
        poly(c, [(-186, -40), (186, -40), (186, -30 - 100 * opened), (-186, -30 - 100 * opened)], 0x5E4026)
    if not front:
        c.restore()
        return
    rrect(c, -200, -40, 200, 120, 10, 0x8D6440)
    for bx in (-150, 150):
        c.drawRect(skia.Rect(bx - 10, -40, bx + 10, 120), paint(0x8A8A8A))
    c.drawRect(skia.Rect(-200, 40, 200, 54), paint(0x8A8A8A))
    c.restore()


OBJETS = [('bourse', 0xD9534F), ('collier', 0x4C7BD0), ('lampe', 0xF2C14E), ('tissu', 0x5E9B57), ('boite', 0x7A58B5)]


def objet(c, kind, x, y, s=1.0, a=255):
    c.save(); c.translate(x, y); c.scale(s, s)
    if kind == 'bourse':
        c.drawOval(skia.Rect(-34, -30, 34, 30), paint(0x9C6A3A, a))
        c.drawLine(-16, -26, 16, -26, paint(0x6A4A2A, a, stroke=6))
        for k in range(3):
            c.drawCircle(-20 + k * 20, -40, 10, paint(0xF2C14E, a))
    elif kind == 'collier':
        p = skia.Path(); p.addArc(skia.Rect(-40, -40, 40, 30), 0, 180)
        c.drawPath(p, paint(0xC9CED3, a, stroke=5))
        for k in range(5):
            ang = math.radians(20 + k * 35)
            c.drawCircle(40 * math.cos(ang), -5 + 35 * math.sin(ang), 7, paint(0xE7EEF3, a))
    elif kind == 'lampe':
        c.drawOval(skia.Rect(-40, -18, 30, 18), paint(0xC9853A, a))
        poly(c, [(26, -8), (54, -16), (54, -6), (26, 6)], 0xC9853A, a)
        c.drawCircle(-46, 0, 12, paint(0xC9853A, a, stroke=5))
        c.drawCircle(58, -22, 8, paint(0xFFB84D, a))
    elif kind == 'tissu':
        rrect(c, -40, -26, 40, 26, 10, 0xF2E6C9, a=a)
        for k in range(4):
            c.drawLine(-40, -18 + k * 12, 40, -18 + k * 12, paint(0xD9534F if k % 2 else 0x4C7BD0, a, stroke=5))
    else:
        rrect(c, -30, -24, 30, 24, 4, 0xB5804D, a=a)
        c.drawLine(-30, -8, 30, -8, paint(0x8D6440, a, stroke=4))
        c.drawCircle(0, 6, 5, paint(0xF2C14E, a))
    c.restore()


def piece_coffre(c, t, d, m):
    vgrad(c, 0xF2DDB8, 0xE9CFA2, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xD9BB8C))
    rrect(c, 960, 110, 1110, 260, 4, 0xBFE3F2)
    c.drawRect(skia.Rect(960, 110, 1110, 260), paint(0xC9A27A, stroke=10))
    coffre(c, 640, 520, 1.3, front=False)
    s0 = m['04'][0] if '04' in m else 0
    span = (m['04'][1] - s0) if '04' in m else 5
    for k, (kind, col) in enumerate(OBJETS):
        a = ease(clamp01((t - s0 - 0.3 - k * span / 6) / 0.6))
        if a <= 0:
            continue
        x, y = 430 + k * 105, lerp(380, 455 - (k % 2) * 14, a)
        objet(c, kind, x, y, 0.9, int(255 * a))
        c.drawCircle(x, y - 52, 9, paint(col, int(255 * a)))
    coffre(c, 640, 520, 1.3, lid=False)


def rue_rendre(c, t, d, m):
    s0 = m['05'][0] if '05' in m else 2.2
    if t < s0 - 0.4:   # le silence : le coffre, vide, ouvert
        vgrad(c, 0xF2DDB8, 0xE9CFA2, 0, 520)
        c.drawRect(skia.Rect(0, 520, W, H), paint(0xD9BB8C))
        coffre(c, 640, 500, 1.2)
        return
    vgrad(c, 0x9FD0E6, 0xFBE6C2, 0, 520)
    clouds(c, t, [(300, 90, 0.6, 8)], a=220)
    birds(c, t, n=3, y=140, speed=40, color=0x7A5A3A, seed=4)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xEFD7AE))
    pan = lerp(0, 220, ease(clamp01((t - s0) / 8.0)))
    c.save(); c.translate(-pan, 0)
    for k, (kind, col) in enumerate(OBJETS):
        x = 200 + k * 260
        c.drawRect(skia.Rect(x - 120, 170, x + 120, 530), paint(0xE3B97A))
        c.drawRect(skia.Rect(x + 90, 170, x + 120, 530), paint(0xD2A566))
        rrect(c, x - 52, 330, x + 52, 520, 6, 0x8D6440)
        c.drawCircle(x + 34, 430, 6, paint(0x4A3A2A))
        rrect(c, x - 60, 300, x + 60, 318, 6, col)
        a = ease(clamp01((t - s0 - 0.5 - k * 0.9) / 0.6))
        if a > 0:
            objet(c, kind, x, 560, 0.9, int(255 * a))
    c.restore()


def porte_voisin(c, t, d, m):
    vgrad(c, 0xBFE3F2, 0xEAF6FA, 0, 400)
    c.drawRect(skia.Rect(0, 400, W, H), paint(0xE9E1D2))
    c.drawRect(skia.Rect(0, 220, W, 720), paint(0xF3EBDD))
    rrect(c, 160, 270, 420, 700, 8, 0x3A6FB0)
    rrect(c, 190, 300, 390, 470, 6, 0x4C7BD0)
    draw_text(c, '12', 262, 410, 56, 0xFFFFFF, tf=TF_TITLE)
    c.drawCircle(380, 520, 10, paint(0xF2C14E))
    c.drawCircle(470, 340, 8, paint(0x8A8A8A))
    key_tag(c, 470, 372, 0.8, rot=90)
    # le balcon : les plantes redressées, les gouttes, l'arrosoir
    c.drawLine(600, 560, 1240, 560, paint(0x9C9C9C, stroke=6))
    fresh = ease(clamp01(t / 2.0))
    for k in range(3):
        plant(c, 760 + k * 170, 620, fresh=0.3 + 0.7 * fresh)
        for g in range(2):
            ph = (t * 0.6 + k * 0.3 + g * 0.5) % 1
            drop(c, 760 + k * 170 + (g * 30 - 15), lerp(560, 610, ph), 0.18, a=int(220 * (1 - ph)))
    rrect(c, 1080, 640, 1180, 700, 10, 0x5E9B57)
    poly(c, [(1080, 650), (1020, 610), (1028, 600), (1086, 636)], 0x5E9B57)
    c.drawCircle(1130, 630, 26, paint(0x4F8A49, stroke=6))
    headline(c, "Ce qu'on me confie, je le garde et je le rends.", SIRA, a=ap(t, m, '07'), y=30, size=48)


def plan_amin(film):
    return [
        ('01_cle', entree, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_mecque', mecque, ['02'], 0.6, 0.6, dict(top=True)),
        ('03_mecque_amin', mecque_amin, ['03'], 1.4, 1.0, dict()),
        ('04_coffre', piece_coffre, ['04'], 0.5, 1.2, dict(top=True)),
        ('05_rue_rendre', rue_rendre, ['05'], 2.6, 2.4, dict(top=True)),
        ('06_coran', quran_plan('Sourate an-Nisa (4), verset 58'), ['06'], 0.6, 0.8, dict()),
        ('07_voisin', porte_voisin, ['07'], 0.8, 2.0, dict(no_caption=True)),
        ('08_question', Qc(['Que dois-tu faire', 'avec la clé du voisin ?']), ['08'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'bon-caractere-03-verite': plan_verite, 'pratique-01-pourquoi-ablutions': plan_ablutions,
         'sira-04-al-amin': plan_amin}
VENT = ('mecque', 'safa', 'rue')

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
            if any(k in s.name for k in VENT):
                amb.append((t, t + s.duration))
            t += s.duration
        film.render(f'/tmp/vid/out_{video}', f'/tmp/vid/{video}.mp4', ambiance=amb)
