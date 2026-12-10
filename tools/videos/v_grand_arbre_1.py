"""Le niveau 6 (Le grand arbre), série 1 — d'après docs/storyboards/<id>.md :
« Le bien ne se perd jamais », « Sourate ad-Duha », « Isra : le voyage de nuit »,
« Houd rappelle les cadeaux d'Allah ».
Usage : python3 v_grand_arbre_1.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni ange, ni compagnon, ni personne de l'histoire sainte n'est montré,
pas même une main ou une silhouette ; ni Bouraq, ni Dôme du Rocher (al-Aqsa : un bâtiment de pierre
à toit plat). La famille et l'enfant ne sont pas dessinés : on les reconnaît à leurs objets.
Pour Houd : les cadeaux d'Allah et le salut des croyants, jamais la fin du peuple."""
import json
import math
import os
import sys

import skia

from decors import living_room, question_card, refrain
from film import Film, DEPOT, GAP_VERSET, duree_fichier
from kit import (W, H, INK, TF_TITLE, birds, clamp01, clouds, draw_arabic, draw_text, ease, hills, lerp, measure,
                 mix, motes, paint, palm, poly, pop, vgrad, wrap)
from v_arabe_compter import theiere
from v_croire_allah_unique import stars
from v_famille import fauteuil_papi
from v_fleurs_1 import rrect, clock
from v_fleurs_3 import ap
from v_jeune_arbre_1 import glow, label
from v_pousse_1 import camel
from v_pousse_2 import sheep
from v_rattrapage import headline, tag, quran_stand, quran_plan

# Couleurs des univers (lib/models/universes.dart)
FOI, FOI_BG = 0x8A6100, (0xFFF4D1, 0xFFFBEA)
CORAN, CORAN_BG = 0x5B3A9E, (0xEFE6FF, 0xF8F4FF)
SIRA, SIRA_BG = 0x1F4E8C, (0xE1EEFF, 0xF4F8FF)
OR = 0xE2B23A
NUIT = (0x101A3E, 0x26365F)


def R(txt, color, bg, arabic=None):
    return lambda c, t, d, m: refrain(c, t, txt, color=color, bg=bg, arabic=arabic)


def Qc(lines, figure=None):
    return lambda c, t, d, m: question_card(c, t, lines, figure)


# ======================= Objets communs =======================
def star5(c, x, y, r, color=OR, a=255, rot=0.0):
    """Une étoile dorée à cinq branches, arrondie."""
    if a <= 0 or r <= 0:
        return
    p = skia.Path()
    for k in range(10):
        rr = r if k % 2 == 0 else r * 0.48
        ang = math.radians(k * 36 - 90) + rot
        (p.moveTo if k == 0 else p.lineTo)(x + math.cos(ang) * rr, y + math.sin(ang) * rr)
    p.close()
    pt = paint(color, int(a))
    pt.setPathEffect(skia.CornerPathEffect.Make(r * 0.18))
    c.drawPath(p, pt)


def folded_drawing(c, x, y, s=1.0, opened=0.0):
    """Le dessin pour Mamie : plié, ou déplié (une maison, un soleil, un cœur)."""
    c.save(); c.translate(x, y); c.scale(s, s)
    if opened < 0.5:
        rrect(c, -70, -50, 70, 50, 6, 0xFFFFFF)
        c.drawLine(-70, 0, 70, 0, paint(0xD8D2C4, stroke=3))
        c.drawCircle(40, -26, 12, paint(0xF5C542))
        poly(c, [(-50, 38), (-50, 14), (-30, 0), (-10, 14), (-10, 38)], 0xE8705F, 160)
    else:
        rrect(c, -110, -150, 110, 150, 8, 0xFFFFFF)
        c.drawRect(skia.Rect(-110, -150, 110, 150), paint(0xD8D2C4, stroke=3))
        c.drawCircle(60, -100, 26, paint(0xF5C542))
        poly(c, [(-70, 40), (-70, -20), (-20, -60), (30, -20), (30, 40)], 0xE8705F)
        rrect(c, -35, 0, -10, 40, 3, 0x8D6440)
        c.drawRect(skia.Rect(-110, 40, 110, 70), paint(0x8CBF6E))
        heart(c, 60, 10, 0.6, 0xD9534F)
        draw_text(c, 'Pour Mamie', -82, 120, 30, 0x4C7BD0, tf=TF_TITLE)
    c.restore()


def heart(c, x, y, s, color, a=255):
    c.save(); c.translate(x, y); c.scale(s, s)
    p = skia.Path(); p.moveTo(0, 30); p.cubicTo(-60, -10, -30, -55, 0, -25); p.cubicTo(30, -55, 60, -10, 0, 30)
    c.drawPath(p, paint(color, a))
    c.restore()


def drawer(c, t, opened=1.0, warm=0.0):
    """Un tiroir de commode en bois qui s'ouvre, avec le dessin plié et un crayon."""
    vgrad(c, 0xF3EBDD, 0xEADFCB)
    rrect(c, 150, 120, 1130, 700, 20, 0xB5804D)
    rrect(c, 180, 150, 1100, 330, 12, 0xA8743F)
    c.drawCircle(640, 240, 16, paint(0xD9B44A))
    o = ease(opened) * 0.6
    top = 380 - 60 * o
    rrect(c, 180, top, 1100, 680 + 20 * o, 12, 0x8D6440)
    if warm > 0:
        glow(c, 640, 520, 360, color=0xFFE7A8, a=180 * warm)
    rrect(c, 160, 640 + 20 * o, 1120, 700 + 20 * o, 12, 0xB5804D)
    c.drawCircle(640, 670 + 20 * o, 16, paint(0xD9B44A))
    if o > 0.05:
        folded_drawing(c, 560, 520 - 30 * o, 1.2)
        c.save(); c.translate(780, 540); c.rotate(-18)
        rrect(c, -90, -9, 70, 9, 4, 0xF2C14E)
        poly(c, [(70, -9), (96, 0), (70, 9)], 0xE8C9A0)
        c.drawCircle(94, 0, 3, paint(0xD9534F))
        c.restore()


def magnifier(c, x, y, r, a=255):
    c.drawCircle(x, y, r, paint(0xE7F3FA, int(a * 0.6)))
    c.drawCircle(x, y, r, paint(0x9C7A52, a, stroke=12))
    c.save(); c.translate(x, y); c.rotate(45)
    rrect(c, r, -14, r + 130, 14, 8, 0x9C7A52, a=a)
    c.restore()


def hadith_book(c, x, y, text, a=1.0):
    if a <= 0:
        return
    rrect(c, x - 120, y - 150, x + 120, y + 150, 10, 0x7A2E3A, a=int(255 * a))
    rrect(c, x - 104, y - 134, x + 104, y + 134, 8, 0xD9B44A, a=int(255 * a), stroke=4)
    tag(c, text, x, y + 10, 26, color=0x7A2E3A, a=a)


def night_mecca(c, t, dawn=0.0, lit=True, kaaba=True, hijr=False):
    """La Mecque d'autrefois, sans personne : la nuit, ou l'aube qui se lève."""
    vgrad(c, mix(NUIT[0], 0xF2A98A, dawn), mix(NUIT[1], 0xFFE08A, dawn), 0, 470)
    if dawn < 1:
        stars(c, t, n=70, a=1 - dawn, seed=4, ymax=330)
    if dawn > 0:
        glow(c, 900, 470, 380 * dawn, color=0xFFE9B0, a=220 * dawn)
    hills(c, 360, 90, mix(0x1E2648, 0xB98A6A, dawn), phase=0.6, n=3)
    hills(c, 420, 60, mix(0x28305A, 0xC9996F, dawn), phase=2.1, n=2)
    c.drawRect(skia.Rect(0, 450, W, H), paint(mix(0x3A3550, 0xE0C08E, dawn)))
    house, sh = mix(0x5A4A5E, 0xE2B985, dawn), mix(0x463A4C, 0xC99A6B, dawn)
    for i, x in enumerate([40, 150, 250, 340, 780, 880, 980, 1100, 1190]):
        h = 70 + (i * 37) % 50
        w = 90 + (i * 23) % 30
        c.drawRect(skia.Rect(x, 470 - h, x + w, 472), paint(house))
        c.drawRect(skia.Rect(x + w - 16, 470 - h, x + w, 472), paint(sh))
        win = 0xFFD27A if (lit and i in (2, 6)) else mix(0x2A2438, 0x8A6A4A, dawn)
        c.drawRect(skia.Rect(x + 20, 470 - h + 22, x + 36, 470 - h + 40), paint(win))
    if kaaba:
        kx, ky = 585, 472
        if hijr:   # le muret en demi-cercle du Hijr
            p = skia.Path(); p.addArc(skia.Rect(kx + 60, ky - 40, kx + 230, ky + 40), 270, 180)
            c.drawPath(p, paint(0xF4EFE4, stroke=12))
        c.drawRect(skia.Rect(kx, ky - 92, kx + 110, ky), paint(0x232323))
        c.drawRect(skia.Rect(kx + 80, ky - 92, kx + 110, ky), paint(0x111111))
        c.drawRect(skia.Rect(kx, ky - 72, kx + 110, ky - 64), paint(0xC9A24A))
    c.drawRect(skia.Rect(0, 560, W, H), paint(mix(0x2E2A40, 0xE8CB98, dawn)))
    for x, s in ((120, 1.0), (1180, 0.9)):
        palm(c, x, 640, 200 * s, t, seed=x, trunk=mix(0x3A2E2A, 0x9B7650, dawn), leaf=mix(0x2A3A3A, 0x4F8A49, dawn))


def crescent(c, x, y, r, color=0xFFF4D2, sky=NUIT[0], a=255):
    c.drawCircle(x, y, r, paint(color, a))
    c.drawCircle(x + r * 0.45, y - r * 0.2, r * 0.9, paint(sky, a))


def aqsa(c, x, y, s=1.0, door_light=0.0, lamps=0.0, night=True, a=255):
    """La mosquée al-Aqsa : un bâtiment de pierre à toit plat, sept arcs (pas de coupole)."""
    c.save(); c.translate(x, y); c.scale(s, s)
    stone, dark = (0xBDB09A, 0x9A8D78) if night else (0xE6D8BC, 0xC9B898)
    rrect(c, -260, -170, 260, 0, 6, stone, a=a)
    c.drawRect(skia.Rect(-270, -186, 270, -168), paint(dark, a))
    for k in range(7):
        ax = -210 + k * 70
        big = (k == 3)
        w, h = (30, 120) if big else (22, 90)
        col = mix(0x3A3550, 0xFFD27A, door_light) if big else (0x4A4458 if night else 0x8D7F66)
        rrect(c, ax - w, -h, ax + w, 0, w, col, a=a)
        c.drawRect(skia.Rect(ax - w, -h / 2, ax + w, 0), paint(col, a))
    if lamps > 0:
        for lx in (-70, 70):
            glow(c, lx, -80, 60, color=0xFFD27A, a=220 * lamps)
            c.drawCircle(lx, -80, 9, paint(0xFFE9A8, int(255 * lamps)))
    c.restore()


def olive_tree(c, x, y, s=1.0, a=255):
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawLine(0, 0, -6, -60, paint(0x6B5A44, a, stroke=10))
    for dx, dy, r in ((-30, -70, 34), (10, -90, 38), (34, -64, 30), (-6, -60, 30)):
        c.drawCircle(dx, dy, r, paint(0x7E8F5A, a))
    c.restore()


# ======================= Le bien ne se perd jamais =======================
def entree(c, t, d, m):
    vgrad(c, 0xF6E9D2, 0xEADBC0, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xC9AE88))
    # la porte d'entrée et sa petite fenêtre : la voiture bleue s'éloigne
    rrect(c, 820, 110, 1080, 560, 8, 0x8D6440)
    rrect(c, 880, 160, 1020, 280, 6, 0xBFE3F2)
    c.save(); c.clipRect(skia.Rect(880, 160, 1020, 280))
    cx = 900 + 220 * clamp01(t / 5)
    rrect(c, cx - 40, 238, cx + 40, 262, 8, 0x4C7BD0); rrect(c, cx - 24, 222, cx + 20, 242, 6, 0x4C7BD0)
    c.restore()
    c.drawCircle(1050, 360, 10, paint(0xD9B44A))
    # la console, le plateau de Mamie (deux verres vides), le dessin plié
    rrect(c, 120, 400, 720, 430, 8, 0xC9A27A)
    c.drawRect(skia.Rect(150, 430, 170, 560), paint(0xA8834F)); c.drawRect(skia.Rect(670, 430, 690, 560), paint(0xA8834F))
    c.drawOval(skia.Rect(160, 386, 360, 404), paint(0xD9B44A))
    for gx in (220, 300):
        poly(c, [(gx - 16, 330), (gx + 16, 330), (gx + 12, 392), (gx - 12, 392)], 0xE7EEF2, 220)
    folded_drawing(c, 520, 350, 0.9)


def tiroir(c, t, d, m):
    drawer(c, t, opened=clamp01(t / 2.0))


def atome(c, t, d, m):
    a1 = ap(t, m, '05')
    if a1 <= 0:
        quran_plan('Sourate an-Nisa (4), verset 40')(c, t, d, m)
        return
    vgrad(c, 0xFFF4D1, 0xFFFBEA)
    tag(c, 'Sourate an-Nisa (4), verset 40', 640, 200, 30, a=1.0)
    g = ease(ap(t, m, '06'))
    c.drawCircle(640, 400, 3 + 22 * g, paint(OR))
    if g > 0:
        glow(c, 640, 400, 80 * g, color=0xFFE08A, a=200 * g)
    mx = lerp(1000, 640, ease(clamp01((t - m['05'][0]) / 2.5)))
    magnifier(c, mx, 400, 120)


def etoiles(c, t, d, m):
    vgrad(c, 0xFFF4D1, 0xFFFBEA)
    a = clamp01(t / 1.5)
    split = ease(clamp01((t - 2.0) / 1.5))
    for k, dx in enumerate((-1, 0, 1)):
        if k != 1 and split <= 0:
            continue
        star5(c, 480 + dx * 150 * split, 380, 80 if k == 1 else 80 * split, a=255 * a)
    hadith_book(c, 1000, 400, 'Sahih al-Bukhari 6491', a=ap(t, m, '08'))


def tiroir_etoile(c, t, d, m):
    drawer(c, t, opened=1.0, warm=ap(t, m, '09'))
    s = ease(ap(t, m, '09'))
    glow(c, 560, 280, 200 * s, color=0xFFE08A, a=220 * s)
    star5(c, 560, 280, 110 * s, a=255 * s)
    if ap(t, m, '10') > 0:
        tag(c, 'un bien complet', 560, 440, 34, color=FOI, a=ap(t, m, '10'))


def multiplie(c, t, d, m):
    vgrad(c, 0xFFF4D1, 0xFFFBEA)
    a = ap(t, m, '11')
    star5(c, 150, 150, 40, a=255)
    label(c, '1', 150, 240, 56, FOI)
    n = int(10 * clamp01((t - m['11'][0]) / 3.0)) if a > 0 else 0
    for k in range(n):   # dix étoiles, de droite à gauche
        star5(c, 1100 - k * 95, 330, 34)
    if n:
        label(c, '10', 1180, 350, 56, FOI)
    b = ap(t, m, '12')
    if b > 0:
        cnt = int(700 * clamp01((t - m['12'][0]) / 3.0))
        for k in range(cnt):
            x = 60 + (k * 97) % 1160
            y = 430 + (k * 53) % 250
            c.drawCircle(x, y, 3, paint(OR, 230))
        label(c, '700', 640, 560, 90, FOI, a=b)
        label(c, '… et bien plus', 640, 640, 44, FOI, a=ap(t, m, '12', delay=1.5))


def devine(c, t, d, m):
    drawer(c, t, opened=1.0, warm=0.6)
    q = ap(t, m, '13') * (1 - ap(t, m, '14'))
    s = 110 * (1 + 0.15 * ap(t, m, '14'))
    glow(c, 560, 280, 200 + 60 * ap(t, m, '14'), color=0xFFE08A, a=220)
    star5(c, 560, 280, s)
    if q > 0:
        label(c, '?', 760, 320, 150, 0xFFF6E0, a=q)


def salon_the(c, t, d, m):
    living_room(c, t, light=0.4)
    rrect(c, 420, 520, 860, 560, 20, 0x9C7A52)
    c.drawRect(skia.Rect(470, 560, 490, 640), paint(0x8D6440)); c.drawRect(skia.Rect(790, 560, 810, 640), paint(0x8D6440))
    theiere(c, t, 560, 520, 0.8)
    folded_drawing(c, 760, 400, 0.55, opened=1.0)
    n = int(10 * clamp01((t - 0.8) / 2.5))
    for k in range(n):
        ang = math.radians(200 + k * 140 / 9)
        star5(c, 640 + 380 * math.cos(ang), 400 + 210 * math.sin(ang), 26)


def plan_bien(film):
    return [
        ('01_entree', entree, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_tiroir', tiroir, ['02', '03'], 0.6, 0.8, dict(top=True)),
        ('03_atome', atome, ['04', '05', '06'], 0.4, 0.8, dict(top=True)),
        ('04_etoiles', etoiles, ['07', '08'], 0.4, 0.6, dict(top=True)),
        ('05_bien_complet', tiroir_etoile, ['09', '10'], 2.4, 1.2, dict(top=True)),
        ('06_dix', multiplie, ['11', '12'], 0.4, 1.0, dict(top=True)),
        ('07_devine', devine, ['13', '14'], 0.4, 2.4, dict(top=True)),
        ('08_the', salon_the, ['15'], 0.6, 0.8, dict(top=True)),
        ('09_retenir', R('Un bien, Allah le multiplie.', FOI, FOI_BG), ['16'], 0.6, 1.8, dict(no_caption=True)),
        ('10_question', Qc(['Pourquoi ton dessin, pas encore donné,', 'n\'est-il pas perdu ?']), ['17'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Sourate ad-Duha =======================
DUHA = json.load(open(f'{DEPOT}/assets/quran/93.json'))


def verse_times(film, rid, m):
    t, out = m[rid][0], []
    for p in film.morceaux(rid):
        dd = duree_fichier(p)
        if '/quran/' in p:
            out.append((t, t + dd))
        t += dd + GAP_VERSET
    return out


def phone(c, x, y, s=1.0, ring=0.0, t=0.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    rrect(c, -50, -90, 50, 90, 14, 0x2C2C34)
    if ring > 0:
        rrect(c, -42, -78, 42, 78, 8, 0xFFFFFF, a=int(255 * ring))
        draw_text(c, 'Mamie', -38, -10, 26, INK, tf=TF_TITLE, a=int(255 * ring))
        heart(c, 0, 30, 0.45, 0xD9534F, a=int(255 * ring))
        w = 6 * math.sin(t * 30)
        for sx in (-1, 1):
            for k in range(2):
                c.drawLine(sx * (66 + k * 14) + w, -20, sx * (66 + k * 14) + w, 20, paint(0x7A6A5A, int(200 * ring), stroke=4))
    else:
        rrect(c, -42, -78, 42, 78, 8, 0x3A3A44)
    c.restore()


def salon_dimanche(c, t, d, m, ring=0.0):
    living_room(c, t, light=0.8)
    clock(c, 780, 250, 44, t)
    rrect(c, 420, 190, 560, 330, 6, 0xFFFFFF)        # le calendrier
    for k in range(7):
        c.drawRect(skia.Rect(432 + k * 18, 240, 446 + k * 18, 254), paint(0xD8D2C4))
    c.drawCircle(543, 247, 12, paint(0xD9534F, stroke=3))
    rrect(c, 470, 470, 820, 500, 12, 0x9C7A52)
    phone(c, 640, 440, 0.6, ring=ring, t=t)


def dimanche(c, t, d, m):
    salon_dimanche(c, t, d, m)


def lever(c, t, d, m):
    vgrad(c, 0x5B3A9E, 0xFFE08A, 0, 520)
    glow(c, 640, 520, 300, color=0xFFF2C6, a=230)
    c.drawCircle(640, 540, 70, paint(0xFFE9A8))
    hills(c, 520, 50, 0xD9A066, phase=0.3, n=3)
    c.drawRect(skia.Rect(0, 560, W, H), paint(0xC98E58))
    birds(c, t, n=3, y=200, speed=40, color=0x5A3A6A, seed=2)
    a = clamp01(t / 1.2)
    draw_arabic(c, 'الضُّحَى', 640, 230, 110, 0xFFFFFF, int(255 * a))
    label(c, 'ad-Duha · la lumière du matin · 11 versets', 640, 320, 34, 0xFFFFFF, a=ap(t, m, '03', absent=a))


def mecque_nuits(c, t, d, m):
    night_mecca(c, t)
    n = 0
    if '05' in m:
        s0, s1 = m['05']
        f = clamp01((t - s0) / max(0.1, (s1 - s0)))
        n = int(f * 3 + 0.999) if f > 0 else 0
        mx = 100 + ((f * 3) % 1) * 1080 if f < 1 else -200
        if f < 1:
            crescent(c, mx, 110, 30)
    for k in range(n):
        c.drawCircle(1080 + k * 40, 660, 10, paint(0xFFF4D2))
    if ap(t, m, '07') > 0:
        label(c, '?', 640, 250, 120, 0xFFF4D2, a=ap(t, m, '07'))


def duha_mushaf(film):
    verses = DUHA['verses']

    def draw(c, t, d, m):
        vt = verse_times(film, '08', m)
        start = vt[0][0] if vt else 4.0
        dawn = ease(clamp01(t / 4.0))
        if t < start - 0.2:
            night_mecca(c, t, dawn=dawn)
            return
        vgrad(c, *CORAN_BG)
        # page du mushaf : deux colonnes (de droite à gauche), versets 1-6 puis 7-11
        rrect(c, 70, 130, 1210, 700, 14, 0xFFFDF5)
        rrect(c, 88, 148, 1192, 682, 12, 0xC9A24A, stroke=5)
        rrect(c, 470, 160, 810, 208, 22, CORAN)
        draw_arabic(c, 'سُورَةُ الضُّحَى', 640, 196, 28, 0xFFFFFF)
        for k, v in enumerate(verses):
            col, row = (0, k) if k < 6 else (1, k - 6)
            cx = 925 if col == 0 else 355
            y = 270 + row * 76
            on = vt and k < len(vt) and vt[k][0] - 0.1 <= t <= vt[k][1] + 0.2
            if on:
                rrect(c, cx - 265, y - 46, cx + 265, y + 22, 12, 0xF5E7B8)
            done = vt and k < len(vt) and t > vt[k][0]
            draw_arabic(c, v, cx - 20, y, 30, 0x1D2B24 if done else 0x9A93A8)
            c.drawCircle(cx + 240, y - 12, 17, paint(CORAN))
            label(c, str(k + 1), cx + 240, y - 1, 22, 0xFFFFFF)
    return draw


def matin_nuit(c, t, d, m):
    vgrad(c, 0xFFD99A, 0xFFF1D0, 0, 560, 0, 640)
    c.drawCircle(320, 420, 70, paint(0xFFE9A8))
    hills(c, 520, 40, 0xE0B070, phase=0.4, n=2)
    vgrad(c, NUIT[0], NUIT[1], 0, 560, 640, W)
    c.save(); c.clipRect(skia.Rect(640, 0, W, 560))
    stars(c, 0, n=60, seed=6, ymax=480)
    c.restore()
    crescent(c, 1110, 190, 40, sky=0x182447)
    c.drawRect(skia.Rect(0, 560, W, H), paint(0xC98E58))
    a = ap(t, m, '10')
    if a > 0:
        rrect(c, 260, 260, 1020, 380, 20, CORAN, a=int(230 * a))
        draw_arabic(c, DUHA['verses'][2], 640, 340, 56, 0xFFFFFF, int(255 * a))


def maison_abri(c, t, d, m):
    vgrad(c, 0x6A4A8A, 0xF2B88A, 0, 520)
    hills(c, 470, 40, 0x8A6A5A, phase=1.0, n=2)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xD9B98A))
    rrect(c, 380, 220, 900, 560, 6, 0xD9A86A)
    c.drawRect(skia.Rect(380, 200, 900, 230), paint(0xC9955A))
    rrect(c, 580, 360, 700, 560, 50, 0x6B4A2E)
    glow(c, 640, 470, 120, color=0xFFD27A, a=240)
    rrect(c, 595, 380, 685, 560, 40, 0xFFD27A)
    rrect(c, 540, 556, 740, 580, 6, 0xB5523B)
    rrect(c, 760, 500, 810, 560, 18, 0xB8643A)
    rrect(c, 200, 610, 1080, 690, 18, CORAN, a=220)
    draw_arabic(c, DUHA['verses'][5], 640, 668, 48, 0xFFFFFF)


def vignette_soupe(c, x, y):
    rrect(c, x - 70, y + 10, x + 70, y + 30, 8, 0xC9A27A)
    c.drawOval(skia.Rect(x - 70, y - 40, x + 70, y + 20), paint(0xE8705F))
    c.drawOval(skia.Rect(x - 60, y - 40, x + 60, y - 20), paint(0xF5C542))
    for k in range(3):
        c.drawLine(x - 20 + k * 20, y - 60, x - 26 + k * 20, y - 100, paint(0xFFFFFF, 180, stroke=5))


def vignette_porte(c, x, y):
    rrect(c, x - 70, y - 110, x + 70, y + 40, 6, 0x6B4A2E)
    rrect(c, x - 56, y - 96, x + 20, y + 40, 4, 0xFFE9B0)
    poly(c, [(x + 20, y - 96), (x + 60, y - 110), (x + 60, y + 50), (x + 20, y + 40)], 0x8D6440)
    c.drawOval(skia.Rect(x - 50, y + 20, x + 30, y + 50), paint(0xB5804D))
    for k in range(3):
        c.drawOval(skia.Rect(x - 40 + k * 22, y + 12, x - 18 + k * 22, y + 30), paint(0xE6B870))


def vignette_bulle(c, x, y):
    rrect(c, x - 110, y - 90, x + 110, y + 30, 30, 0xFFF6E0)
    poly(c, [(x - 40, y + 28), (x - 70, y + 70), (x - 10, y + 28)], 0xFFF6E0)
    c.drawCircle(x - 60, y - 30, 22, paint(0xF5C542))
    p = skia.Path(); p.moveTo(x, y - 60); p.quadTo(x - 18, y - 20, x, y - 10); p.quadTo(x + 18, y - 20, x, y - 60)
    c.drawPath(p, paint(0x7CC4E4))
    c.drawOval(skia.Rect(x + 40, y - 46, x + 80, y - 14), paint(0x8B4A2B))


def vignettes(c, t, d, m):
    vgrad(c, *CORAN_BG)
    for k, (rid, fn, v) in enumerate((('12', vignette_soupe, 8), ('13', vignette_porte, 9), ('14', vignette_bulle, 10))):
        x = 1060 - k * 420   # de droite à gauche, comme les versets
        a = ap(t, m, rid)
        # sous le sous-titre, qui peut tenir sur deux lignes
        rrect(c, x - 180, 190, x + 180, 590, 30, 0xFFFFFF, a=int(120 + 135 * a))
        if a > 0:
            c.saveLayer(skia.Rect(x - 180, 190, x + 180, 590), paint(0xFFFFFF, int(255 * a)))
            fn(c, x, 400)
            c.restore()
            draw_arabic(c, DUHA['verses'][v], x, 660, 30, CORAN, int(255 * a))


def telephone(c, t, d, m):
    ring = ap(t, m, '16')
    salon_dimanche(c, t, d, m, ring=ring)


def plan_duha(film):
    return [
        ('01_dimanche', dimanche, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_lever', lever, ['02', '03'], 0.6, 0.6, dict(top=True)),
        ('03_mecque_nuits', mecque_nuits, ['04', '05', '06', '07'], 0.6, 2.4, dict(top=True)),
        ('04_sourate', duha_mushaf(film), ['08'], 4.0, 0.8, dict(top=True)),
        ('05_matin_nuit', matin_nuit, ['09', '10'], 0.4, 0.8, dict(top=True)),
        ('06_abri', maison_abri, ['11'], 0.4, 0.8, dict(top=True)),
        ('07_vignettes', vignettes, ['12', '13', '14'], 0.4, 0.8, dict(top=True)),
        ('08_telephone', telephone, ['15', '16', '17'], 2.4, 0.8, dict(top=True)),
        ('09_retenir', R('Allah ne m\'oublie jamais.', CORAN, CORAN_BG), ['18'], 0.6, 1.8, dict(no_caption=True)),
        ('10_question', Qc(['Pourquoi Allah a-t-Il révélé', 'la sourate ad-Duha ?']), ['19'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Isra : le voyage de nuit =======================
def papi_soir(c, t, d, m):
    vgrad(c, 0x2A3466, 0x3E4A7A, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0x6A5A4A))
    rrect(c, 120, 100, 340, 320, 10, 0x1E2850)
    stars(c, t, n=12, seed=9, ymax=200)
    fauteuil_papi(c, t, x=820, y=640)


def ecole_soir(c, t, d, m):
    k = ease(clamp01((t - d * 0.55) / 1.2))
    if k < 1:
        vgrad(c, 0xBFE3F5, 0xF4FBFF, 0, 470)
        c.drawRect(skia.Rect(0, 470, W, H), paint(0xC9C2B4))
        rrect(c, 380, 500, 900, 530, 10, 0x5E9B57)
        c.drawRect(skia.Rect(420, 530, 440, 600), paint(0x4A7A45)); c.drawRect(skia.Rect(840, 530, 860, 600), paint(0x4A7A45))
        poly(c, [(560, 498), (720, 470), (660, 498)], 0xFFFFFF)
        poly(c, [(560, 498), (720, 470), (640, 488)], 0xE4E8EE)
    if k > 0:
        c.saveLayer(None, paint(0xFFFFFF, int(255 * k)))
        papi_soir(c, t, d, m)
        c.restore()


def livre_mecque(c, t, d, m):
    z = ease(clamp01((t - m['03'][0]) / 2.0)) if '03' in m else 0
    if z < 1:
        papi_soir(c, t, d, m)
    if z > 0:
        c.saveLayer(None, paint(0xFFFFFF, int(255 * z)))
        night_mecca(c, t)
        c.restore()


def carte(c, t, d, m):
    vgrad(c, 0xF1E3C2, 0xE6D3AC)
    rrect(c, 30, 30, 1250, 690, 20, 0xB8945F, stroke=10)
    mk, jr = (760, 600), (420, 130)
    for k in range(40):
        f = k / 39
        x = lerp(mk[0], jr[0], f) + 90 * math.sin(f * 7)
        y = lerp(mk[1], jr[1], f)
        if k % 2 == 0:
            c.drawCircle(x, y, 4, paint(0x7A5A3A))
    for k, f in enumerate((0.2, 0.45, 0.7)):
        x = lerp(mk[0], jr[0], f) + 90 * math.sin(f * 7) + 60
        camel(c, x, lerp(mk[1], jr[1], f) + 10, 0.35, t, col=0xB8945F)
    n = int(clamp01(t / 4.0) * 8)
    for k in range(n):
        c.drawCircle(980, 120 + k * 60, 14, paint(0xE2B23A))
    for (x, y), name in ((mk, 'La Mecque'), (jr, 'Jérusalem')):
        c.drawCircle(x, y, 14, paint(0xC0392B))
        label(c, name, x - 150, y + 12, 36, 0x5A3A20)
    tag(c, 'des semaines de route', 1000, 640, 30, color=0x5A3A20)


def panorama(c, t, d, m, arc=1.0, words=True):
    vgrad(c, *NUIT)
    stars(c, t, n=90, seed=2, ymax=500)
    hills(c, 470, 70, 0x1E2648, phase=0.9, n=2)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0x262A44))
    # à gauche, loin : al-Aqsa sur sa colline d'oliviers
    c.drawOval(skia.Rect(60, 470, 520, 600), paint(0x2E3452))
    for x in (110, 170, 420, 470):
        olive_tree(c, x, 530, 0.5, a=200)
    aqsa(c, 290, 520, 0.55, lamps=0.3)
    # à droite : la Kaaba et les toits de La Mecque
    for i, x in enumerate((820, 900, 1120, 1190)):
        h = 50 + (i * 23) % 30
        c.drawRect(skia.Rect(x, 600 - h, x + 70, 602), paint(0x4A3F55))
    c.drawRect(skia.Rect(990, 540, 1080, 602), paint(0x232323))
    c.drawRect(skia.Rect(990, 556, 1080, 562), paint(0xC9A24A))
    if arc > 0:   # le chemin d'étoiles, de la Kaaba à la mosquée
        n = int(30 * arc)
        for k in range(n):
            f = k / 29
            x = lerp(1035, 290, f)
            y = 520 - 300 * math.sin(math.pi * f)
            star5(c, x, y, 9, color=0xF5D27A, a=230)
        if arc >= 1:
            crescent(c, 662, 190, 22)


def nuit_unique(c, t, d, m):
    arc = ease(clamp01((t - m['08'][0] + 0.2) / 4.0)) if '08' in m else 0
    panorama(c, t, d, m, arc=arc)
    if ap(t, m, '08') > 0:
        tag(c, 'Une seule nuit', 640, 640, 40, color=SIRA, a=ap(t, m, '08'))
    if ap(t, m, '09') > 0:
        tag(c, 'Sourate al-Isra (17), verset 1', 640, 700 - 2, 28, color=SIRA, a=ap(t, m, '09'))


def aqsa_nuit(c, t, d, m):
    vgrad(c, *NUIT)
    stars(c, t, n=60, seed=3, ymax=260)
    c.drawRect(skia.Rect(0, 600, W, H), paint(0x3A3A50))
    for x in (120, 1160):
        olive_tree(c, x, 620, 1.0)
    aqsa(c, 640, 600, 1.4, door_light=clamp01(t / 1.5), lamps=ap(t, m, '10', delay=0.8))


def deux_coupes(c, t, d, m):
    vgrad(c, *NUIT)
    rrect(c, 160, 470, 1120, 560, 8, 0xD8CBB0)
    for k in range(6):
        c.drawLine(160 + k * 160, 470, 160 + k * 160, 560, paint(0xBFB296, stroke=3))
    chose = ap(t, m, '12')
    # la coupe sombre, à gauche
    a2 = int(255 * (1 - 0.6 * chose))
    poly(c, [(380, 330), (520, 330), (490, 450), (410, 450)], 0x6A6A78, a2)
    c.drawOval(skia.Rect(380, 318, 520, 342), paint(0x5A1F2A, a2))
    rrect(c, 430, 450, 470, 470, 4, 0x6A6A78, a=a2)
    # le bol de lait, à droite
    dx = 12 * chose
    if chose > 0:
        glow(c, 820 - dx, 390, 170, color=0xFFFFFF, a=200 * chose)
    p = skia.Path(); p.addArc(skia.Rect(720 - dx, 300, 920 - dx, 470), 0, 180)
    c.drawPath(p, paint(0xE7D3B0))
    c.drawOval(skia.Rect(720 - dx, 370, 920 - dx, 400), paint(0xFBFAF5))
    if ap(t, m, '13') > 0:
        tag(c, 'la nature pure', 820, 220, 34, color=SIRA, a=ap(t, m, '13'))


def livre_mihrab(c, t, d, m):
    papi_soir(c, t, d, m)
    c.drawRect(skia.Rect(0, 0, W, H), paint(0x101A3E, 140))
    rrect(c, 340, 110, 940, 610, 14, 0xFFF8E8)
    rrect(c, 370, 140, 910, 580, 10, SIRA, stroke=6)
    p = skia.Path()
    p.moveTo(540, 520); p.lineTo(540, 300); p.quadTo(540, 210, 640, 200); p.quadTo(740, 210, 740, 300); p.lineTo(740, 520)
    c.drawPath(p, paint(SIRA, stroke=6))
    tag(c, 'Sahih Muslim 172', 640, 560, 28, color=SIRA)


def mecque_matin(c, t, d, m):
    night_mecca(c, t, dawn=0.85, lit=False)
    a = ap(t, m, '16')
    if a > 0:
        c.save()
        c.drawOval(skia.Rect(330, 140, 950, 365), paint(0xFFFBF0, int(230 * a)))
        c.clipPath(skia.Path().addOval(skia.Rect(340, 150, 940, 355)))
        c.drawRect(skia.Rect(330, 300, 950, 365), paint(0xE6D8BC, int(255 * a)))
        steps = clamp01((t - m['16'][0]) / 3.0)
        if steps > 0.66:
            for x in (420, 860):
                olive_tree(c, x, 318, 0.55, a=int(255 * a))
        aqsa(c, 640, 318, 0.65, night=False, a=int(255 * a * clamp01(steps * 3)))
        c.restore()


def plan_isra(film):
    return [
        ('01_ecole_papi', ecole_soir, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_livre_mecque', livre_mecque, ['02', '03', '04', '05'], 0.6, 0.8, dict(top=True)),
        ('03_carte', carte, ['06'], 0.4, 0.8, dict(top=True)),
        ('04_mecque_nuit_etoiles', nuit_unique, ['07', '08', '09'], 0.4, 1.0,
         dict(top=True)),
        ('05_aqsa', aqsa_nuit, ['10'], 0.4, 1.0, dict(top=True)),
        ('06_coupes', deux_coupes, ['11', '12', '13'], 0.4, 0.8, dict(top=True)),
        ('07_mihrab', livre_mihrab, ['14'], 0.4, 0.8, dict(top=True)),
        ('08_mecque_matin', mecque_matin, ['15', '16'], 0.4, 1.0, dict(top=True)),
        ('09_retenir', R('Subhan Allah : pour Allah, rien n\'est difficile.', SIRA, SIRA_BG), ['17'], 0.6, 1.8,
         dict(no_caption=True)),
        ('10_question', Qc(['Pourquoi le Prophète ﷺ a-t-il pu faire', 'un si long voyage en une seule nuit ?']), ['18'],
         0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Houd =======================
def gift_box(c, x, y, s, col, ribbon=OR, opened=False, a=255):
    c.save(); c.translate(x, y); c.scale(s, s)
    rrect(c, -50, -40, 50, 40, 6, col, a=a)
    if not opened:
        rrect(c, -56, -56, 56, -36, 6, col, a=a)
        c.drawRect(skia.Rect(-8, -56, 8, 40), paint(ribbon, a))
        bow(c, 0, -58, 1.0, ribbon, a)
    c.restore()


def bow(c, x, y, s, col=OR, a=255):
    c.save(); c.translate(x, y); c.scale(s, s)
    c.drawOval(skia.Rect(-30, -16, -2, 8), paint(col, a)); c.drawOval(skia.Rect(2, -16, 30, 8), paint(col, a))
    c.drawCircle(0, -2, 7, paint(col, a))
    c.restore()


def salon_aid(c, t, d, m, tidy=0.0):
    living_room(c, t, light=0.5)
    # la guirlande « Aïd Moubarak »
    c.drawLine(340, 170, 960, 170, paint(0x9C7A52, stroke=3))
    for k in range(9):
        x = 360 + k * 70
        poly(c, [(x, 170), (x + 50, 170), (x + 25, 220)], (0xE8705F, 0xF5C542, 0x5E9B57)[k % 3])
    label(c, 'Aïd Moubarak', 640, 290, 40, 0x9A4A0B)
    if tidy < 0.5:
        for x, col in ((420, 0xD9534F), (560, 0x5E9B57), (720, 0x4C7BD0), (860, 0xD9534F)):
            gift_box(c, x, 600, 0.9, col, opened=True)
            poly(c, [(x - 70, 640), (x - 20, 610), (x - 40, 650)], 0xF5C542)
        rrect(c, 980, 470, 1180, 500, 10, 0x9C7A52)
        rrect(c, 1020, 400, 1110, 470, 4, 0xFFFFFF)
        draw_text(c, 'Merci', 1030, 446, 24, 0xC9C2B4, tf=TF_TITLE)
    else:
        rrect(c, 400, 520, 900, 550, 12, 0x9C7A52)
        for k, col in enumerate((0xD9534F, 0x5E9B57, 0x4C7BD0, 0xF2C14E)):
            gift_box(c, 470 + k * 120, 490, 0.7, col)


def aid(c, t, d, m):
    salon_aid(c, t, d, m)


def ark_small(c, x, y, s=1.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    poly(c, [(-120, 0), (120, 0), (90, 50), (-90, 50)], 0x8D6440)
    rrect(c, -60, -50, 60, 0, 6, 0xA8834F)
    c.restore()


def valley(c, t, pan=0.0, dim=0.0, gifts=0.0, halo=0.0, morning=0.0):
    """Le pays des 'Ad : un pré, des sources, des jardins, des montagnes. Personne."""
    top = mix(mix(0x9FD0E6, 0x8A97A6, dim), 0xF6C9A0, morning)
    vgrad(c, top, mix(0xEAF6F2, 0xFFE9C8, morning), 0, 430)
    if morning > 0:
        glow(c, 980, 420, 260, color=0xFFE9B0, a=220 * morning)
        c.drawCircle(980, 420, 50, paint(0xFFE9A8))
    hills(c, 320, 160, mix(0x9A8F86, 0x6E6560, dim), phase=0.3 + pan * 0.001, n=2)
    hills(c, 400, 80, mix(0x7FB06A, 0x5E7F52, dim), phase=1.4 + pan * 0.002, n=3)
    c.save(); c.translate(-pan, 0)
    c.drawRect(skia.Rect(-100, 430, W + 600, H), paint(mix(0x8CBF6E, 0x6E9258, dim)))
    # les sources et le ruisseau
    p = skia.Path(); p.moveTo(900, 430); p.cubicTo(860, 520, 980, 580, 940, H)
    c.drawPath(p, paint(0x7CC4E4, stroke=34))
    for k in range(4):
        f = ((t * 0.5 + k / 4) % 1)
        c.drawCircle(lerp(900, 940, f) + 20 * math.sin(f * 6), lerp(430, H, f), 5, paint(0xFFFFFF, 180))
    # les jardins
    for x in (1180, 1280, 1380, 1480):
        palm(c, x, 560, 150, t, seed=x)
        c.drawCircle(x - 40, 560, 34, paint(0x5E9B57)); c.drawCircle(x + 40, 570, 30, paint(0x6FA85E))
    # le troupeau
    for k in range(6):
        sheep(c, 380 + (k % 3) * 70 + 8 * math.sin(t + k), 560 + (k // 3) * 50, 0.8, t)
    # le berceau à l'ombre d'un palmier et les petites sandales près du ruisseau
    palm(c, 640, 540, 170, t, seed=3)
    rrect(c, 600, 560, 700, 600, 14, 0xA8834F)
    p = skia.Path(); p.addArc(skia.Rect(600, 540, 700, 620), 0, 180)
    c.drawPath(p, paint(0x8D6440, stroke=6))
    for k in range(3):
        rrect(c, 790 + k * 34, 610, 812 + k * 34, 650, 10, 0xB5804D)
    # les cadeaux d'Allah, chacun avec son ruban doré
    for k, (x, y) in enumerate(((450, 500), (650, 470), (920, 400), (1330, 450))):
        a = clamp01(gifts * 4 - k)
        if a > 0:
            if halo > 0:
                glow(c, x, y + 60, 120, color=0xFFE9A8, a=180 * halo)
            bow(c, x, y, 1.2, mix(0xC9C2B4, OR, max(1 - dim, halo)), int(255 * a))
    c.restore()


def livre_vallee(c, t, d, m):
    z = ease(clamp01((t - m['03'][0]) / 2.0)) if '03' in m else 0
    if z < 1:
        papi_soir(c, t, d, m)
    if z > 0:
        c.saveLayer(None, paint(0xFFFFFF, int(255 * z)))
        pan = 300 * ease(clamp01((t - m['04'][0]) / 4.0)) if '04' in m else 0
        valley(c, t, pan=pan)
        ark_small(c, 120 - pan, 300, 0.6)
        if ap(t, m, '04') > 0:
            tag(c, "les 'Ad", 640, 660, 36, color=CORAN, a=ap(t, m, '04'))
        c.restore()


def cadeaux_allah(c, t, d, m):
    pan = 300 * ease(clamp01(t / max(1.0, d)))
    valley(c, t, pan=pan, gifts=clamp01((t - m['06'][0]) / 4.0) if '06' in m else 0)


def montagnes(c, t, d, m):
    valley(c, t, pan=300, dim=ap(t, m, '08') * 0.8, gifts=1.0)


def chemin_vide(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xEAF6F2, 0, 430)
    hills(c, 320, 160, 0x9A8F86, phase=0.3, n=2)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0x8CBF6E))
    poly(c, [(560, 300), (720, 300), (900, H), (380, H)], 0xD9B98A)
    for x in (420, 860):
        palm(c, x, 520, 190, t, seed=x)
    for k, x in enumerate((560, 640, 720)):
        rrect(c, x - 30, 250, x + 30, 300, 4, 0xD9A86A)
        rrect(c, x - 8, 274, x + 8, 300, 4, 0x6B4A2E)


def souvenez(c, t, d, m):
    valley(c, t, pan=300, gifts=1.0, halo=ap(t, m, '11'))
    a = ap(t, m, '13')
    if a > 0:   # une petite bourse de cuir, fermée : aucun salaire
        rrect(c, 1020, 600, 1160, 640, 10, 0x9A8F86)
        c.drawOval(skia.Rect(1050, 530, 1130, 610), paint(0x8D6440, int(255 * a)))
        c.drawLine(1070, 540, 1110, 540, paint(0x5A3A22, int(255 * a), stroke=6))


def matin_salut(c, t, d, m):
    valley(c, t, pan=300, gifts=1.0, morning=ease(clamp01(t / 4.0)))


def coran_houd(c, t, d, m):
    if ap(t, m, '18') <= 0:
        vgrad(c, 0xF6EEDC, 0xEFE2C6, 0, 500)
        c.drawRect(skia.Rect(0, 500, W, H), paint(0xD9C3A0))
        quran_stand(c, 640, 420, 1.2)
        rrect(c, 470, 150, 810, 210, 24, CORAN)
        draw_arabic(c, 'سُورَةُ هُود', 640, 194, 34, 0xFFFFFF)
        tag(c, 'Sourate Houd (11)', 640, 280, 32, color=CORAN)
    else:
        salon_aid(c, t, d, m, tidy=1.0)


def merci(c, t, d, m):
    vgrad(c, *CORAN_BG)
    rrect(c, 470, 300, 810, 620, 12, 0xFFFFFF)
    draw_text(c, 'Merci !', 545, 430, 64, 0xD9534F, tf=TF_TITLE)
    heart(c, 640, 520, 1.0, 0xD9534F)
    headline(c, 'Je me souviens des cadeaux d\'Allah : al-hamdou lillah !', CORAN, a=clamp01(t / 0.8), y=60, size=50)


def plan_houd(film):
    return [
        ('01_aid', aid, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_livre_vallee', livre_vallee, ['02', '03', '04'], 0.6, 0.8, dict(top=True)),
        ('03_cadeaux', cadeaux_allah, ['05', '06'], 0.4, 1.4, dict(top=True)),
        ('04_montagnes', montagnes, ['07', '08'], 0.4, 0.8, dict(top=True)),
        ('05_chemin', chemin_vide, ['09', '10'], 0.4, 2.4, dict(top=True)),
        ('06_souvenez', souvenez, ['11', '12', '13'], 0.4, 1.0, dict(top=True)),
        ('07_matin', matin_salut, ['14', '15', '16'], 0.4, 1.0, dict(top=True)),
        ('08_sourate_houd', coran_houd, ['17', '18', '19'], 0.4, 0.8, dict(top=True)),
        ('09_retenir', merci, ['20'], 0.6, 1.8, dict(no_caption=True)),
        ('10_question', Qc(['Pourquoi Houd parle-t-il des troupeaux,', 'des jardins et des sources ?']), ['21'],
         0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'croire-bien-ne-se-perd-pas': plan_bien, 'coran-ad-duha': plan_duha, 'sira-isra': plan_isra,
         'coran-houd': plan_houd}
VENT = ('mecque', 'carte', 'aqsa', 'coupes', 'nuits', 'abri')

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
