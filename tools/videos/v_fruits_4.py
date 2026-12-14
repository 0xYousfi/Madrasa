"""Le niveau 5 (l'arbre qui donne des fruits), série 4 — d'après docs/storyboards/<id>.md.
Usage : python3 v_fruits_4.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni ange, ni compagnon, ni personne de l'histoire sainte n'est montré,
pas même une main ou une silhouette. L'enfant (« tu ») n'est pas dessiné non plus : seulement
les décors, les objets, les animaux et la lumière."""
import math
import os
import sys

import skia

from decors import mecca
from film import Film
from kit import TF_TITLE, measure
from kit import W, H, INK, clamp01, draw_arabic, ease, hills, lerp, mix, paint, palm, poly, pop, vgrad
from v_croire_allah_unique import stars
from v_fleurs_1 import Q, R, dates, rrect
from v_fleurs_3 import ap
from v_jeune_arbre_1 import glow, label
from v_jeune_arbre_2 import lantern
from v_jeune_arbre_3 import CREA, CREA_BG, mushaf
from v_lettres import ORANGE, PECHE, peach
from v_pousse_1 import VIOLET, LAV, SIRA, SIRA_BG
from v_pousse_2 import BON, BON_BG, PRAT, PRAT_BG
from decors import refrain

VLAV = (LAV, 0xF8F4FF)


def bubble(c, x, y, w, h, a, color=0xFFFFFF, tail=-1):
    if a <= 0:
        return
    c.save(); c.translate(x, y); c.scale(0.6 + 0.4 * a, 0.6 + 0.4 * a)
    rrect(c, -w / 2, -h / 2, w / 2, h / 2, 26, color, a=int(255 * a))
    p = skia.Path(); p.moveTo(tail * 30, h / 2 - 2); p.lineTo(tail * 60, h / 2 + 34); p.lineTo(tail * 70, h / 2 - 2)
    c.drawPath(p, paint(color, int(255 * a)))
    c.restore()


# ======================= Le voyage et l'éternuement =======================
def car(c, x, y, s=1.0, t=0.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    rrect(c, -150, -60, 150, 20, 26, 0xD9534F)
    rrect(c, -90, -115, 70, -50, 22, 0xD9534F)
    rrect(c, -78, -104, -12, -58, 10, 0xBFE3F2)
    rrect(c, 0, -104, 58, -58, 10, 0xBFE3F2)
    for wx in (-90, 90):
        c.save(); c.translate(wx, 22); c.rotate(-t * 300)
        c.drawCircle(0, 0, 34, paint(0x2C2C34)); c.drawCircle(0, 0, 14, paint(0xC9C9D2))
        c.drawLine(-12, 0, 12, 0, paint(0x2C2C34, stroke=4))
        c.restore()
    c.restore()


def road(c, t, speed=0.0):
    vgrad(c, 0x9FD0E6, 0xE7F5FA, 0, 430)
    c.drawCircle(1080, 150, 60, paint(0xFFE08A))
    hills(c, 430, 26, 0x9CC77D, phase=t * speed * 0.05)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0x7E8A92))
    c.drawRect(skia.Rect(0, 440, W, 470), paint(0x8CBF6E))
    off = (t * speed * 120) % 160
    for k in range(10):
        x = k * 160 - off
        rrect(c, x, 586, x + 80, 596, 4, 0xFFFFFF)


def car_road(c, t, d, m):
    road(c, t, 0.0)
    car(c, lerp(-200, 640, ease(clamp01(t / 2.2))), 560, t=t)


def road_dua(c, t, d, m):
    road(c, t, 1.0)
    car(c, 380, 560, t=t * 3)
    a = ap(t, m, '03')
    if a > 0:
        # 43:13, la fin du verset : ce que l'on entend (extrait de la récitation d'al-Hudhaify).
        rrect(c, 200, 222, 1080, 436, 24, 0xFFFFFF, a=int(235 * a))
        draw_arabic(c, 'سُبْحَانَ الَّذِي سَخَّرَ لَنَا هَٰذَا', 640, 294, 48, PRAT, int(255 * a))
        draw_arabic(c, 'وَمَا كُنَّا لَهُ مُقْرِنِينَ', 640, 364, 48, PRAT, int(255 * a))
        label(c, 'Soubhana lladhi sakhkhara lana hadha, wa ma kounna lahou mouqrinin', 640, 418, 26, INK,
              a=ap(t, m, '04'))


def tissues(c, x, y):
    rrect(c, x - 110, y - 60, x + 110, y + 60, 14, 0x7FB3D5)
    rrect(c, x - 60, y - 66, x + 60, y - 50, 8, 0x5A8FB5)
    p = skia.Path(); p.moveTo(x - 30, y - 60); p.quadTo(x, y - 150, x + 34, y - 64)
    c.drawPath(p, paint(0xFFFFFF))


def sneeze(c, t, d, m):
    vgrad(c, *PRAT_BG)
    tissues(c, 640, 600)
    sc = pop(t, 0.4)
    if sc > 0 and ap(t, m, '07') <= 0:
        label(c, 'Atchoum !', 640, 330, 80 * min(sc, 1.2), PRAT)
    for k, (rid, x, y, ar, tr) in enumerate((('07', 330, 290, 'الْحَمْدُ لِلَّهِ', 'al-hamdou lillah'),
                                             ('08', 950, 370, 'يَرْحَمُكَ اللَّهُ', 'yarhamouka Llah'),
                                             ('09', 360, 470, 'يَهْدِيكُمُ اللَّهُ', 'yahdikoumou Llah'))):
        a = ap(t, m, rid)
        bubble(c, x, y, 420, 130, a, tail=1 if k != 1 else -1)
        if a > 0:
            draw_arabic(c, ar, x, y - 2, 44, PRAT, int(255 * a))
            label(c, tr, x, y + 44, 26, INK, a=a)


def plan_voyage(film):
    return [
        ('01_voiture', car_road, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_invocation', road_dua, ['02', '03', '04', '05'], 0.4, 0.8, dict(top=True)),
        ('03_eternuement', sneeze, ['06', '07', '08', '09'], 0.4, 1.0, dict(top=True)),
        ('04_retenir', R('En voiture ou en éternuant, je pense à Allah.', PRAT, PRAT_BG), ['10'], 0.6, 1.8,
         dict(no_caption=True)),
        ('05_question', Q(['Que dit-on', 'quand on éternue ?']), ['11'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Issa et Maryam =======================
def photo(c, t, d, m):
    vgrad(c, 0xF3EBDD, 0xEADFCB)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xB5804D))
    c.save(); c.translate(640, 380); c.rotate(-3)
    rrect(c, -190, -230, 190, 150, 10, 0x9C7A52)
    rrect(c, -165, -205, 165, 125, 6, 0xFCE9D2)
    # un hochet et une petite couverture : pas de bébé dessiné
    c.drawCircle(-30, -60, 46, paint(0xF5A524)); c.drawCircle(-30, -60, 30, paint(0xFFD27A))
    c.drawLine(-30, -14, 40, 80, paint(0xE26D8A, stroke=16))
    for k in range(5):
        c.drawCircle(-120 + k * 60, 100, 10, paint(0x7FB3D5))
    c.restore()


def desert_palm(c, t, d, m, fall=0.0, stream=0.0):
    vgrad(c, 0xF6C98A, 0xFBE6C2, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xE8CB98))
    hills(c, 470, 24, 0xE2B97E, phase=0.3)
    glow(c, 640, 330, 340, a=150 + 60 * math.sin(t * 1.5))
    if stream > 0:
        p = skia.Path(); p.moveTo(0, 640)
        for x in range(0, W + 40, 40):
            p.lineTo(x, 640 + 14 * math.sin(x / 70 + t * 2))
        p.lineTo(W, 700); p.lineTo(0, 700); p.close()
        c.drawPath(p, paint(0x6FB7D9, int(255 * stream)))
    palm(c, 640, 600, 360, t)
    for k in range(int(6 * fall)):
        y = lerp(300, 600, clamp01(fall * 6 - k))
        dates(c, 540 + k * 40, y, 0.5, True)


def palm_light(c, t, d, m):
    desert_palm(c, t, d, m)


def palm_dates(c, t, d, m):
    desert_palm(c, t, d, m, fall=clamp01(t / 3.0), stream=clamp01((t - 1.5) / 1.5))


def cradle(c, t, d, m):
    vgrad(c, 0xF9EDD6, 0xFFF8EC)
    glow(c, 640, 470, 260 + 40 * math.sin(t * 2), a=160 + 60 * ap(t, m, '09'))
    c.save(); c.translate(640, 520)
    p = skia.Path(); p.moveTo(-200, -60); p.quadTo(0, 120, 200, -60); p.close()
    c.drawPath(p, paint(0xC8A87A)); c.drawPath(p, paint(0x9C7A52, stroke=8))
    rrect(c, -150, -80, 150, -40, 18, 0xFFFFFF)
    c.drawLine(-160, 60, -220, 130, paint(0x9C7A52, stroke=10)); c.drawLine(160, 60, 220, 130, paint(0x9C7A52, stroke=10))
    c.restore()
    a = ap(t, m, '10')
    if a > 0:
        draw_arabic(c, 'إِنِّي عَبْدُ اللَّهِ', 640, 320, 70, VIOLET, int(255 * a))
        label(c, '« Je suis vraiment le serviteur d\'Allah. » (19:30)', 640, 380, 30, INK, a=a)


def plan_issa(film):
    return [
        ('01_photo', photo, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_palmier', palm_light, ['02', '03', '04', '05', '06'], 0.4, 0.8, dict(top=True)),
        ('03_dattes', palm_dates, ['07', '08'], 0.4, 0.6, dict(top=True)),
        ('04_berceau', cradle, ['09', '10', '11'], 0.4, 1.0, dict(top=True)),
        ('05_retenir', R('Issa est le serviteur d\'Allah et Son prophète.', VIOLET, VLAV), ['12'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['Qu\'a dit le bébé Issa', 'quand il a parlé ?']), ['13'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Le grand pardon =======================
def card(c, x, y, rot, face, a=255):
    c.save(); c.translate(x, y); c.rotate(rot)
    rrect(c, -50, -72, 50, 72, 10, 0xFFFFFF if face else 0x4C7BD0, a=a)
    rrect(c, -50, -72, 50, 72, 10, 0x9A93A8, a=a, stroke=3)
    if face:
        c.drawCircle(0, 0, 20, paint(0xE8705F, a))
    c.restore()


def cards_table(c, t, d, m):
    vgrad(c, 0xF3EBDD, 0xEADFCB, 0, 400)
    c.drawRect(skia.Rect(0, 400, W, H), paint(0x3F7D5A))
    for k in range(5):
        card(c, 360 + k * 50, 520, -20 + k * 10, False)
    s = pop(t, 1.2)
    for k in range(4):
        card(c, 780 + k * 60, lerp(700, 520, clamp01(s)), -10 + k * 8, True)
    if t > 2.0:
        label(c, 'Gagné !', 640, 330, 70 * pop(t, 2.0), 0xF5A524)


def mecca_arrive(c, t, d, m):
    mecca(c, t, pan=0.2 * clamp01(t / d), warm=0.6, dawn=0.4)


def staff(c, x, y, a=255):
    """Le bâton de l'histoire (Bukhari 4287), seul : il entre par le bord de l'image, rien d'autre n'est dessiné."""
    dx, dy = 0.55, -1.0
    c.drawLine(x, y, x + dx * 900, y + dy * 900, paint(0x7A4E2A, a, stroke=14))
    c.drawLine(x + dx * 6, y + dy * 6, x + dx * 900, y + dy * 900, paint(0x9C6A3E, a, stroke=6))


IDOLS = [120 + k * 95 for k in range(12) if not 520 < 120 + k * 95 < 760]


def idols(c, t, d, m):
    """Les idoles restent debout ; le bâton les touche l'une après l'autre (« il les frappait avec un bâton »)."""
    mecca(c, t, warm=0.5)
    n = len(IDOLS)
    t0 = m['05'][0] if '05' in m else 0.0
    t1 = m['06'][1] if '06' in m else d
    p = clamp01((t - t0) / max(0.1, t1 - t0)) * n   # combien d'idoles le bâton a déjà touchées
    for k, x in enumerate(IDOLS):
        dt = (p - (k + 0.5)) * (t1 - t0) / n
        ang = 7 * math.exp(-3.5 * dt) * math.sin(dt * 14) if dt > 0 else 0.0
        c.save(); c.translate(x, 600); c.rotate(ang)
        rrect(c, -16, -70, 16, 0, 6, 0x8C8C8C)
        c.drawCircle(0, -82, 18, paint(0x8C8C8C))
        c.restore()
    vis = ap(t, m, '05') * (1 - clamp01((t - t1 + 0.6) / 0.6))
    if vis > 0:
        k = min(n - 1, int(p))
        f = clamp01(p - k)
        x0 = IDOLS[k] + 18
        x1 = IDOLS[min(n - 1, k + 1)] + 18
        hit = clamp01(1 - abs(f - 0.5) * 4)      # le bâton descend au milieu de chaque pas
        x = lerp(x0, x1, ease(clamp01((f - 0.6) / 0.4))) if f > 0.6 else x0
        y = 560 - 45 * (1 - hit)
        staff(c, x, y, int(255 * vis))
    a = ap(t, m, '06')
    if a > 0:
        rrect(c, 250, 196, 1030, 336, 20, 0xFFFFFF, a=int(230 * a))
        # 17:81, traduction Hamidullah, mot pour mot
        label(c, '« La Vérité (l\'Islam) est venue', 640, 256, 36, SIRA, a=a)
        label(c, 'et l\'Erreur a disparu. »', 640, 306, 36, SIRA, a=a)


def town_night(c, t, d, m):
    """Réplique 10 : les portes de la ville sont fermées, les lanternes s'allument (Muslim 1780 :
    qui ferme sa porte est à l'abri). Réplique 12 : le jour se lève, « Il leur a pardonné »."""
    safe = ap(t, m, '10')
    free = ap(t, m, '12')
    vgrad(c, mix(0x2A3F6E, 0xF6C98A, free), mix(0x6A5A8A, 0xFBE6C2, free))
    if free < 1:
        stars(c, t, n=40, a=1 - free, seed=3)
    for k in range(7):
        x = 110 + k * 175
        h = 160 + (k * 53) % 90
        rrect(c, x - 70, 640 - h, x + 70, 640, 6, mix(0x4A3F5A, 0xD9B98A, free))
        rrect(c, x - 22, 640 - 70, x + 22, 640, 4, mix(0x2C2534, 0x7A5A3A, free))
        if safe > 0:   # la porte fermée, éclairée : deux battants et un loquet
            glow(c, x, 640 - 40, 60, color=0xFFD27A, a=110 * safe * (1 - free))
            c.drawLine(x, 640 - 68, x, 640, paint(0x1E1826, int(255 * safe), stroke=3))
            c.drawCircle(x + 8, 640 - 34, 3.5, paint(0xFFD27A, int(255 * safe)))
        lantern(c, x, 640 - h + 55, 0.55, 0.25 + 0.75 * max(safe, free))
    c.drawRect(skia.Rect(0, 640, W, H), paint(mix(0x3A3248, 0xE8CB98, free)))
    a10 = safe * (1 - ap(t, m, '11'))   # le carton part avant « Il leur a pardonné » : jamais deux cartons ensemble
    if a10 > 0:
        rrect(c, 330, 250, 950, 350, 20, 0xFFFFFF, a=int(220 * a10))
        label(c, 'Qui ferme sa porte est à l\'abri', 640, 318, 44, SIRA, a=a10)
    if free > 0:
        label(c, 'Il leur a pardonné', 640, 318, 52, SIRA, a=free)


def plan_pardon(film):
    return [
        ('01_cartes', cards_table, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_mecque', mecca_arrive, ['02', '03'], 0.4, 0.6, dict(top=True)),
        ('03_idoles', idols, ['04', '05', '06'], 0.4, 0.8, dict(top=True)),
        ('04_pardon', town_night, ['07', '08', '09', '10', '11', '12'], 0.4, 1.2, dict(top=True)),
        ('05_retenir', R('Même quand c\'est moi qui gagne, je choisis de pardonner.', SIRA, SIRA_BG), ['13'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['Les gens de La Mecque avaient peur.', "Qu'a fait le Prophète ﷺ ?"]), ['14'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= At-Takathur =======================
def card_pile(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE7F5FA, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xC9B8A0))
    n = min(40, int(t * 10))
    for k in range(n):
        card(c, 640 + ((k * 37) % 120) - 60, 600 - k * 7, ((k * 53) % 40) - 20, k % 3 == 0)
    label(c, str(n), 960, 400, 90, VIOLET)


def three_things(c, t, d, m):
    vgrad(c, *VLAV)
    a1, a2, a3 = ap(t, m, '08'), ap(t, m, '08', delay=1.2), ap(t, m, '09')
    if a1 > 0:   # une assiette
        c.drawCircle(300, 430, 110 * a1, paint(0xFFFFFF)); c.drawCircle(300, 430, 70 * a1, paint(0xF3EBDD))
        label(c, 'mangé', 300, 600, 40, VIOLET, a=a1)
    if a2 > 0:   # un tee-shirt
        p = skia.Path()
        for x, y in ((-90, -90), (-30, -110), (30, -110), (90, -90), (130, -30), (80, -10), (80, 110), (-80, 110),
                     (-80, -10), (-130, -30)):
            p.lineTo(640 + x * a2, 430 + y * a2) if p.countPoints() else p.moveTo(640 + x * a2, 430 + y * a2)
        p.close(); c.drawPath(p, paint(0x4C7BD0))
        label(c, 'porté', 640, 600, 40, VIOLET, a=a2)
    if a3 > 0:   # un cadeau donné, qui brille
        glow(c, 980, 430, 170, a=200 * a3)
        rrect(c, 980 - 90 * a3, 430 - 80 * a3, 980 + 90 * a3, 430 + 90 * a3, 10, 0xE8705F)
        rrect(c, 980 - 14 * a3, 430 - 80 * a3, 980 + 14 * a3, 430 + 90 * a3, 2, 0xFFE08A)
        label(c, 'donné', 980, 600, 40, VIOLET, a=a3)


def blessings(c, t, d, m):
    vgrad(c, 0xFFF1D6, 0xFFF9EC)
    for k, (x, y) in enumerate(((300, 360), (640, 300), (980, 360), (460, 520), (820, 520))):
        a = clamp01((t - 0.3 - k * 0.4) / 0.5)
        glow(c, x, y, 90, color=0xFFE08A, a=200 * a)
        c.drawCircle(x, y, 26 * a, paint(0xF5A524))


def plan_takathur(film):
    return [
        ('01_cartes', card_pile, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_sourate', mushaf(film, 102, '02', size=22), ['02', '03', '04'], 0.6, 0.8, dict()),
        ('03_a_toi', three_things, ['05', '06', '07', '08', '09'], 0.4, 1.0, dict(top=True)),
        ('04_bienfaits', blessings, ['10'], 0.4, 0.8, dict(top=True)),
        ('05_retenir', R('Je ne cherche pas à avoir plus que les autres : je remercie Allah.', VIOLET, VLAV), ['11'], 0.6,
         1.8, dict(no_caption=True)),
        ('06_question', Q(['Qu\'est-ce qui est vraiment à nous,', 'selon le Prophète ﷺ ?']), ['12'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= L'humilité =======================
def finish(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE7F5FA, 0, 430)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0xC96A4A))
    for k in range(4):
        c.drawLine(0, 470 + k * 60, W, 470 + k * 60, paint(0xFFFFFF, stroke=4))
    for k in range(10):
        rrect(c, 900, 230 + k * 40, 930, 270 + k * 40, 0, 0x2C2C34 if k % 2 else 0xFFFFFF)
    sc = pop(t, 1.0)
    if sc > 0:   # une coupe
        c.save(); c.translate(500, 330); c.scale(sc, sc)
        p = skia.Path(); p.moveTo(-70, -80); p.lineTo(70, -80); p.quadTo(60, 20, 0, 30); p.quadTo(-60, 20, -70, -80)
        c.drawPath(p, paint(0xF5A524))
        rrect(c, -12, 30, 12, 80, 2, 0xF5A524); rrect(c, -50, 80, 50, 100, 6, 0xC9871E)
        c.restore()


def wheat(c, x, y, bend, full=1.0, a=255):
    c.save(); c.translate(x, y)
    p = skia.Path(); p.moveTo(0, 0); p.quadTo(0, -200, 90 * bend, -260 + 60 * bend)
    c.drawPath(p, paint(0x9C8A3A, a, stroke=7))
    tip = (90 * bend, -260 + 60 * bend)
    c.translate(*tip); c.rotate(30 + 110 * bend)
    for k in range(6):
        for s in (-1, 1):
            c.drawOval(skia.Rect(s * 16 - 13 * full, -k * 26 - 18, s * 16 + 13 * full, -k * 26 + 14), paint(0xE0B24A, a))
    c.restore()


def wheat_field(c, t, d, m, rise=0.0):
    vgrad(c, 0xFBE6C2, 0xFFF6E6, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xC8A87A))
    for k in range(7):
        x = 160 + k * 160
        bend = 0.9 if k != 3 else lerp(0.9, 0.95, rise)
        wheat(c, x, 640 - (120 * rise if k == 3 else 0), bend)
    if rise > 0:
        glow(c, 640, 330, 220, a=180 * rise)


def humble_story(c, t, d, m):
    wheat_field(c, t, d, m)


def home_mosque(c, t, d, m):
    vgrad(c, *BON_BG)
    # la maison : un balai et un bol
    rrect(c, 160, 300, 560, 620, 10, 0xF3E1C7)
    p = skia.Path(); p.moveTo(130, 310); p.lineTo(360, 170); p.lineTo(590, 310); p.close()
    c.drawPath(p, paint(0xC96A4A))
    c.drawLine(280, 400, 330, 600, paint(0x9C7A52, stroke=8))
    poly(c, [(310, 580), (360, 580), (370, 620), (300, 620)], 0xE0B24A)
    c.drawOval(skia.Rect(400, 560, 500, 610), paint(0x4C7BD0))
    a = ap(t, m, '05')
    if a > 0:   # la mosquée
        c.save(); c.translate(940, 620)
        c.drawCircle(0, -220 * a, 90 * a, paint(0x3FA36B))
        rrect(c, -180, -220 * a, 180, 0, 10, 0xFFFFFF)
        rrect(c, 200, -330 * a, 240, 0, 6, 0xFFFFFF)
        c.restore()


def raised(c, t, d, m):
    wheat_field(c, t, d, m, rise=ap(t, m, '06'))


def plan_humilite(film):
    return [
        ('01_course', finish, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_epis', humble_story, ['02', '03'], 0.4, 0.6, dict(top=True)),
        ('03_maison', home_mosque, ['04', '05'], 0.4, 0.6, dict(top=True)),
        ('04_eleve', raised, ['06', '07', '08', '09'], 0.4, 1.0, dict(top=True)),
        ('05_retenir', R('Je ne regarde personne de haut : Allah élève les humbles.', BON, BON_BG), ['10'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['Que faisait le Prophète ﷺ', 'à la maison ?']), ['11'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Luqman =======================
def armchair(c, t, d, m):
    vgrad(c, 0xF3EBDD, 0xEADFCB, 0, 500)
    c.drawRect(skia.Rect(0, 500, W, H), paint(0xB5804D))
    glow(c, 900, 260, 200, a=150)
    rrect(c, 380, 300, 760, 560, 40, 0x7A4E8A)
    rrect(c, 340, 420, 420, 600, 30, 0x6A3E7A); rrect(c, 720, 420, 800, 600, 30, 0x6A3E7A)
    c.save(); c.translate(570, 480); c.rotate(-8)   # le livre posé
    rrect(c, -80, -16, 80, 16, 4, 0x3F7D5A)
    c.restore()


def wise_book(c, t, d, m):
    vgrad(c, *VLAV)
    glow(c, 640, 400, 260, a=170)
    c.save(); c.translate(640, 420)
    for s in (-1, 1):
        p = skia.Path(); p.moveTo(0, -120); p.quadTo(s * 120, -150, s * 240, -120); p.lineTo(s * 240, 120)
        p.quadTo(s * 120, 90, 0, 120); p.close()
        c.drawPath(p, paint(0xFFFDF5)); c.drawPath(p, paint(0xC9A24A, stroke=4))
        for k in range(5):
            c.drawLine(s * 40, -80 + k * 36, s * 200, -80 + k * 36, paint(0xD8CFE6, stroke=6))
    c.restore()
    label(c, 'Luqman', 640, 640, 46, VIOLET, a=clamp01(t / 0.8))


def seed_rock(c, t, d, m):
    vgrad(c, 0x2A3F6E, 0x46507A)
    a = ap(t, m, '06')
    p = skia.Path(); p.moveTo(340, 640); p.quadTo(400, 330, 640, 300); p.quadTo(900, 320, 950, 640); p.close()
    c.drawPath(p, paint(0x7A7484))
    if a > 0:
        c.save()
        ray = skia.Path(); ray.moveTo(580, 210); ray.lineTo(700, 210); ray.lineTo(660, 470); ray.lineTo(620, 470); ray.close()
        c.drawPath(ray, paint(0xFFF2C6, int(110 * a)))
        c.restore()
        glow(c, 640, 470, 70, a=255 * a)
        c.drawCircle(640, 470, 7, paint(0x8A6A2A))


def advice(c, t, d, m):
    vgrad(c, *VLAV)
    # les mots de la leçon (31:17-19 redits sans guillemets)
    items = (('07', 'Accomplir la prière'), ('08', 'Ordonner le bien, et patienter'), ('09', 'Pas d\'orgueil'),
             ('10', 'Marcher tranquillement, baisser sa voix'))
    for k, (rid, txt) in enumerate(items):
        a = ap(t, m, rid)
        if a <= 0:
            continue
        y = 260 + k * 110
        rrect(c, 260, y - 44, 1020, y + 44, 22, 0xFFFFFF, a=int(255 * a))
        c.drawCircle(320, y, 26, paint(VIOLET, int(255 * a)))
        label(c, str(k + 1), 320, y + 13, 34, 0xFFFFFF, a=a)
        label(c, txt, 685, y + 14, min(38, 38 * 600 / measure(txt, 38, TF_TITLE)), VIOLET, a=a)


def plan_luqman(film):
    return [
        ('01_fauteuil', armchair, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_sagesse', wise_book, ['02', '03', '04', '05'], 0.4, 0.6, dict(top=True)),
        ('03_graine', seed_rock, ['06'], 0.4, 1.0, dict(top=True)),
        ('04_conseils', advice, ['07', '08', '09', '10', '11'], 0.4, 1.0, dict(top=True)),
        ('05_retenir', R('Comme le fils de Luqman, j\'écoute les bons conseils.', VIOLET, VLAV), ['12'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(["D'après Luqman, où était cachée", "la graine qu'Allah voit ?"]), ['13'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Les quatre compagnons =======================
def board_hearts(c, t, d, m):
    vgrad(c, 0xF3EBDD, 0xEADFCB, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xC8A87A))
    rrect(c, 240, 220, 1040, 500, 10, 0x2F5D4A)
    rrect(c, 240, 220, 1040, 500, 10, 0x9C7A52, stroke=12)
    for k in range(4):
        sc = pop(t, 0.6 + 0.4 * k)
        if sc > 0:
            x, y = 380 + k * 175, 360
            c.save(); c.translate(x, y); c.scale(sc, sc)
            p = skia.Path(); p.moveTo(0, 30); p.cubicTo(-60, -10, -30, -60, 0, -30); p.cubicTo(30, -60, 60, -10, 0, 30)
            c.drawPath(p, paint(0xFFFFFF, stroke=5))
            c.restore()


NAMES = (('03', 'Abou Bakr', 'أَبُو بَكْرٍ'), ('05', '\'Umar', 'عُمَرُ'), ('07', '\'Uthman', 'عُثْمَانُ'),
         ('09', '\'Ali', 'عَلِيٌّ'))


def milk_bowl(c, x, y, s, level, a=1.0):
    """Un bol de terre vu un peu de haut ; level = 0 (vide) à 1 (plein)."""
    A = int(255 * a)
    c.save(); c.translate(x, y); c.scale(s, s)
    body = skia.Path(); body.addArc(skia.Rect(-90, -70, 90, 70), 0, 180); body.close()
    c.drawPath(body, paint(0xC8875A, A))
    c.drawOval(skia.Rect(-90, -18, 90, 18), paint(0x8A5A3A, A))
    if level > 0.02:
        k = 0.55 + 0.45 * level
        c.drawOval(skia.Rect(-84 * k, -15 * k + (1 - level) * 22, 84 * k, 15 * k + (1 - level) * 22), paint(0xFFFDF5, A))
    c.drawOval(skia.Rect(-90, -18, 90, 18), paint(0x6E4528, A, stroke=4))
    c.restore()


def milk_dream(c, t, span, a):
    """Un panneau de rêve : le bol de lait baisse (la première part), puis le reste va dans un petit bol pour 'Umar."""
    s0, s1 = span
    u = clamp01((t - s0) / max(0.1, s1 - s0))
    A = int(255 * a)
    rrect(c, 300, 185, 980, 505, 30, 0x3A3466, a=int(255 * a))
    rrect(c, 300, 185, 980, 505, 30, 0xD8CFE6, a=int(160 * a), stroke=3)
    for k in range(9):
        c.drawCircle(340 + (k * 173) % 600, 215 + (k * 61) % 60, 3, paint(0xFFF2C6, int(A * (0.5 + 0.5 * math.sin(t * 2 + k)))))
    drank = ease(clamp01((u - 0.12) / 0.3))     # « a bu du lait »
    give = ease(clamp01((u - 0.5) / 0.25))       # « il en a donné le reste à 'Umar »
    milk_bowl(c, 470, 330, 1.0, 1 - 0.6 * drank - 0.4 * give, a)
    if give > 0:
        milk_bowl(c, 810, 345, 0.7, give, a)
        if give < 1:
            for k in range(7):
                q = (give * 1.6 - k * 0.1)
                if 0 < q < 1:
                    x, y = lerp(545, 800, q), lerp(300, 320, q) - 110 * math.sin(math.pi * q)
                    c.drawCircle(x, y, 9, paint(0xFFFDF5, A))
        label(c, 'pour \'Umar', 810, 425, 32, 0xFFFFFF, a=a * give)
    ca = a * ease(clamp01((u - 0.72) / 0.15))
    if ca > 0:
        label(c, 'Le lait du rêve : le savoir', 640, 482, 36, 0xFFE08A, a=ca)


def four_lamps(c, t, d, m):
    vgrad(c, 0x2A3F6E, 0x6A5A8A)
    stars(c, t, n=30, seed=11, ymax=200)
    for k, (rid, fr, ar) in enumerate(NAMES):
        lit = ap(t, m, rid)
        x = 250 + k * 260
        lantern(c, x, 380, 1.3, lit)
        label(c, fr, x, 540, 36, 0xFFFFFF, a=0.35 + 0.65 * lit)
        if lit > 0:
            draw_arabic(c, ar, x, 610, 40, 0xFFE08A, int(255 * lit))
    a = ap(t, m, '06') * (1 - ap(t, m, '07'))
    if a > 0 and '06' in m:   # le rêve du lait (Bukhari 82) : aucune personne, seulement le lait
        milk_dream(c, t, m['06'], a)


def plan_compagnons(film):
    return [
        ('01_tableau', board_hearts, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_lampes', four_lamps, ['02', '03', '04', '05', '06', '07', '08', '09', '10', '11'], 0.4, 1.0, dict(top=True)),
        ('03_retenir', R('J\'aime les compagnons, et je prends exemple sur eux.', SIRA, SIRA_BG), ['12'], 0.6, 1.8,
         dict(no_caption=True)),
        ('04_question', Q(['Que représentait le lait dans le rêve', 'du Prophète ﷺ sur \'Umar ?']), ['13'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Mes premières phrases =======================
def neighbor_door(c, t, d, m):
    vgrad(c, 0xF3EBDD, 0xEADFCB)
    c.drawRect(skia.Rect(0, 600, W, H), paint(0xB5A08A))
    rrect(c, 500, 180, 780, 600, 10, 0x8A5A3A)
    rrect(c, 520, 200, 760, 600, 6, 0x9C6A46)
    c.drawCircle(730, 410, 12, paint(0xF5A524))
    rrect(c, 470, 600, 810, 640, 8, 0x5E9B57)
    bubble(c, 920, 260, 220, 110, ap(t, m, '01', delay=1.0), tail=-1)
    if ap(t, m, '01', delay=1.0) > 0:
        label(c, '?', 920, 285, 70, ORANGE)


PHRASES = (('04', 'السَّلَامُ عَلَيْكُمْ', 'as-salamou \'alaykoum'), ('05', 'وَعَلَيْكُمُ السَّلَامُ', 'wa \'alaykoumou s-salam'),
           ('06', 'اِسْمِي', 'ismi + ton prénom'), ('07', 'شُكْرًا', 'choukran'), ('08', 'مَعَ السَّلَامَةِ', 'ma\'a s-salama'))


def phrases(c, t, d, m):
    peach(c)
    shown = [p for p in PHRASES if ap(t, m, p[0]) > 0]
    for k, (rid, ar, tr) in enumerate(shown[-3:]):
        a = ap(t, m, rid)
        x = 430 if k % 2 == 0 else 850
        y = 280 + k * 150
        bubble(c, x, y, 520, 120, a, tail=1 if k % 2 == 0 else -1)
        if a > 0:
            draw_arabic(c, ar, x, y - 2, 44, ORANGE, int(255 * a))
            label(c, tr, x, y + 42, 26, INK, a=a)
    if not shown:
        label(c, 'des phrases !', 640, 420, 70, ORANGE, a=clamp01(t / 0.6))


def plan_phrases(film):
    return [
        ('01_voisin', neighbor_door, ['01'], 0.8, 0.6, dict(top=True)),
        ('02_phrases', phrases, ['02', '03', '04', '05', '06', '07', '08'], 0.4, 1.0, dict(top=True)),
        ('03_retenir', lambda c, t, d, m: refrain(c, t, 'Avec quelques phrases, je parle déjà arabe !', color=ORANGE,
                                                  bg=(PECHE, 0xFFF8F1), arabic='شُكْرًا'), ['09'], 0.6, 1.8,
         dict(no_caption=True)),
        ('04_question', Q(['Comment dit-on', '« merci » en arabe ?']), ['10'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Le ciel et les étoiles =======================
def night_hills(c, t, d, m, many=1.0):
    vgrad(c, 0x0E1A3A, 0x2A3F6E)
    stars(c, t, n=int(40 + 120 * many), seed=5, ymax=480)
    hills(c, 560, 30, 0x14223F, phase=0.2)
    c.drawRect(skia.Rect(0, 600, W, H), paint(0x0F1830))


def sky_open(c, t, d, m):
    night_hills(c, t, d, m, many=clamp01(t / 3.0))


def star_lamps(c, t, d, m):
    night_hills(c, t, d, m)
    for k in range(7):
        x, y = 180 + k * 155, 220 + (k * 83) % 160
        lantern(c, x, y, 0.5, 0.6 + 0.4 * math.sin(t * 2 + k), color=0xFFF2C6)


def guide_star(c, t, d, m):
    night_hills(c, t, d, m, many=0.4)
    glow(c, 980, 180, 120, a=230)
    c.drawCircle(980, 180, 10, paint(0xFFFFFF))
    a = ap(t, m, '07')
    if a > 0:   # un chemin de pointillés vers l'étoile, et une chamelle au loin
        for k in range(int(14 * a)):
            x, y = lerp(160, 900, k / 14), lerp(640, 300, k / 14)
            c.drawCircle(x, y, 6, paint(0xFFE08A))
        c.save(); c.translate(240, 600); c.scale(0.8, 0.8)
        c.drawOval(skia.Rect(-60, -40, 60, 10), paint(0x6A5A7A))
        c.drawCircle(-10, -50, 26, paint(0x6A5A7A))
        for lx in (-40, -15, 20, 45):
            c.drawLine(lx, 0, lx, 60, paint(0x6A5A7A, stroke=8))
        c.drawLine(55, -20, 85, -80, paint(0x6A5A7A, stroke=12)); c.drawCircle(92, -86, 14, paint(0x6A5A7A))
        c.restore()


def verse_sky(c, t, d, m):
    night_hills(c, t, d, m)
    a = ap(t, m, '09')
    if a > 0:
        rrect(c, 230, 260, 1050, 400, 20, 0x0E1A3A, a=int(200 * a))
        draw_arabic(c, 'إِنَّ فِي خَلْقِ السَّمَاوَاتِ وَالْأَرْضِ', 640, 340, 50, 0xFFE08A, int(255 * a))
        label(c, '3:190', 640, 385, 26, 0xFFFFFF, a=a)


def plan_ciel(film):
    return [
        ('01_nuit', sky_open, ['01', '02', '03'], 0.8, 0.6, dict(top=True)),
        ('02_lampes', star_lamps, ['04', '05'], 0.4, 0.6, dict(top=True)),
        ('03_chemin', guide_star, ['06', '07'], 0.4, 0.8, dict(top=True)),
        ('04_verset', verse_sky, ['08', '09', '10'], 0.4, 1.0, dict(top=True)),
        ('05_retenir', R('Quand je regarde le ciel, je pense à Allah qui l\'a créé.', CREA, CREA_BG), ['11'], 0.6, 1.8,
         dict(no_caption=True)),
        ('06_question', Q(['À quoi servent', 'les étoiles ?']), ['12'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'pratique-voyage-eternuement': plan_voyage, 'coran-issa-maryam': plan_issa, 'sira-grand-pardon': plan_pardon,
         'coran-at-takathur': plan_takathur, 'bon-caractere-humilite': plan_humilite, 'coran-luqman': plan_luqman,
         'sira-quatre-compagnons': plan_compagnons, 'arabe-premieres-phrases': plan_phrases,
         'creation-ciel-etoiles': plan_ciel}
DESERT = ('palmier', 'dattes', 'mecque', 'idoles')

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
