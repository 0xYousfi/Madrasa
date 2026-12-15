"""Le jeune arbre, séries 3 et 4 (et la Pierre noire) — d'après docs/storyboards/<id>.md.
Les lettres ص ض ط ظ et les voyelles sont dans v_lettres_2.py.
Usage : python3 v_jeune_arbre_3.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni ange, ni compagnon, ni personne de l'histoire sainte n'est montré,
pas même une main ou une silhouette. Seuls les enfants et les parents d'aujourd'hui sont dessinés."""
import json
import math
import os
import sys

import skia

from decors import appear, mecca, question_card, refrain
from film import DEPOT, Film
from kit import (W, H, C, INK, blink_at, clamp01, draw_arabic, ease, hills, kid, lerp, mix, motes, paint, poly, pop,
                 vgrad)
from v_coran_al_ikhlas import desert
from v_croire_allah_unique import stars
from v_jeune_arbre_1 import (FOI, HAMZA, RAYAN, SOFIA, door_evening, glow, label, secret_box, river)
from v_jeune_arbre_2 import ELIAS, SAMI, candy, lantern, wall
from v_pousse_1 import INES, LINA, VIOLET, LAV, SIRA, SIRA_BG, heart, question_mark, town, verse_times
from v_pousse_2 import BON, BON_BG, PRAT, PRAT_BG, fig, medina

ILYES = dict(skin=0xD9A47E, hair=0x2B1D14, shirt=0x3FA36B, pants=0x34506B)
YANIS = dict(skin=0xE7B48C, hair=0x3B2A20, shirt=0x8E6CC9, pants=0x2E4A66)
CREA, CREA_BG = 0x2F7D5B, (0xE3F4E1, 0xF6FBF5)


def mushaf(film, n, rid, size=34):
    """Les versets de la sourate n, surlignés pendant la récitation de la réplique rid."""
    q = json.load(open(f'{DEPOT}/assets/quran/{n}.json'))
    verses, name = q['verses'], q['name_ar']

    def draw(c, t, d, m):
        vgrad(c, LAV, 0xF8F4FF)
        vt = verse_times(film, rid, m)
        rows = len(verses)
        h = 120 + rows * (size + 34)
        c.save(); c.translate(W / 2, 400)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-470, -h / 2, 470, h / 2), 12, 12), paint(0xFFFDF5))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-452, -h / 2 + 18, 452, h / 2 - 18), 10, 10), paint(0xC9A24A, stroke=5))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-180, -h / 2 + 28, 180, -h / 2 + 72), 20, 20), paint(VIOLET))
        draw_arabic(c, 'سُورَةُ ' + name, 0, -h / 2 + 62, 26, 0xFFFFFF)
        for k, v in enumerate(verses):
            y = -h / 2 + 120 + k * (size + 34) + size * 0.6
            on = vt and k < len(vt) and vt[k][0] - 0.1 <= t <= vt[k][1] + 0.2
            if on:
                c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-440, y - size - 14, 440, y + 16), 12, 12), paint(0xF5E7B8))
            draw_arabic(c, v, 0, y, size, 0x1D2B24 if (vt and k < len(vt) and t > vt[k][0]) else 0x9A93A8)
        c.restore()
    return draw


def R(txt, color, bg, arabic=None):
    return lambda c, t, d, m: refrain(c, t, txt, color=color, bg=bg, arabic=arabic)


def Q(lines, who):
    return lambda c, t, d, m: question_card(c, t, lines, fig(who))


def ground_room(c, top=0xFFF1D6, bot=0xFFF9EC, floor=0xE8C9A0, y=560):
    vgrad(c, top, bot)
    c.drawRect(skia.Rect(0, y, W, H), paint(floor))


# ======================= La Pierre noire =======================

def schoolyard(c, t, d, m):
    vgrad(c, 0xBFE3F5, 0xF4FBFF, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xC9C2B4))
    c.drawCircle(640 + 20 * math.sin(t * 2), 600, 34, paint(0xFFFFFF))
    c.drawCircle(640 + 20 * math.sin(t * 2), 600, 34, paint(INK, stroke=3))
    kid(c, 380, 700, 1.0, look=0.7, blink=blink_at(t, 0.2), bob=math.sin(t * 3), mood='sad', **ILYES)
    kid(c, 900, 700, 1.0, look=-0.7, blink=blink_at(t, 0.6), bob=math.sin(t * 3 + 1), **SAMI)
    for k in range(2):
        question_mark(c, 520 + k * 240, 300 - k * 30, pop(t, 1.0 + k * 0.6))


def kaaba_site(c, t, d, m, stone=0.0, cloth=0.0, banners=0.0):
    """La Kaaba en reconstruction ; la Pierre noire ; le tissu dont les bords se soulèvent seuls."""
    mecca(c, t, kaaba=False)
    c.drawRect(skia.Rect(470, 250, 810, 600), paint(0x7A6E62))
    for r in range(8):
        for k in range(5):
            x = 480 + k * 66 + (r % 2) * 20
            y = 590 - r * 44
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x, y - 40, x + 62, y), 4, 4), paint(mix(0x8B7E70, 0x6F6458, (r + k) % 3 * 0.3)))
    for x in (450, 830):   # l'échafaudage de bois
        c.drawRect(skia.Rect(x - 6, 200, x + 6, 600), paint(0x8B6B47))
    c.drawRect(skia.Rect(440, 300, 840, 312), paint(0x8B6B47))
    if banners > 0:   # l'agitation des tribus : des ombres de bannières, sans personne
        for k in range(6):
            x = 200 + k * 180 + (k > 2) * 160
            a = banners * (0.5 + 0.5 * math.sin(t * 5 + k))
            poly(c, [(x, 640), (x + 8, 640), (x + 8, 470), (x + 70, 490 + 10 * math.sin(t * 6 + k)), (x + 8, 510)],
                 (0x8E3B46, 0x2F5DA8, 0x2F7D5B, 0xC9A24A)[k % 4], int(140 * a))
    lift = ease(cloth)
    cx, cy = 640, lerp(660, 420, lift)
    if stone > 0:
        if cloth > 0:
            c.drawOval(skia.Rect(cx - 150, cy - 10, cx + 150, cy + 34), paint(0xE8D8B8))
            for k, (dx, dy) in enumerate(((-150, 12), (150, 12), (-90, 30), (90, 30))):
                c.drawCircle(cx + dx, cy + dy, 9, paint(0xC9A24A, int(255 * min(1, cloth * 3))))
        c.drawOval(skia.Rect(cx - 46, cy - 40, cx + 46, cy + 18), paint(0x1E1A1A))
        c.drawOval(skia.Rect(cx - 30, cy - 30, cx - 4, cy - 14), paint(0x4A4040))


def cloth_lift(c, t, d, m):
    """Le tissu apparaît (12), ses bords se marquent (13), puis tout monte ensemble (14)."""
    if '14' in m and t > m['14'][0]:
        cloth = 0.02 + 0.98 * clamp01((t - m['14'][0]) / 2.5)
    else:
        cloth = 0.01
    kaaba_site(c, t, d, m, stone=1, cloth=cloth)


def plan_pierre(film):
    def door_light(c, t, d, m):
        door_evening(c, 2, 4, m)
        # pas de lumière qui grandit à la porte sur « Qui est entré ? » : elle « jouerait » le Prophète ﷺ
        label(c, 'al-Amin', 640, 250, 60, SIRA, appear(t, m, '11'))
    return [
        ('01_recre', schoolyard, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_kaaba', lambda c, t, d, m: kaaba_site(c, t, d, m), ['02', '03'], 0.6, 0.6, dict(top=True)),
        ('03_dispute', lambda c, t, d, m: kaaba_site(c, t, d, m, stone=1, banners=clamp01(t / 2)), ['04', '05', '06', '07'], 0.6, 0.6,
         dict(top=True)),
        ('04_porte', door_light, ['08', '09', '10', '11'], 0.6, 0.8, dict(top=True)),
        ('05_tissu', cloth_lift, ['12', '13', '14'], 0.6, 1.6, dict(top=True)),
        ('06_retenir', R('Une bonne idée peut rendre la paix à tous.', SIRA, SIRA_BG), ['15'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', Q(['Comment Ilyes peut-il', 'régler la dispute ?'], ILYES), ['16'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Al-'Asr =======================

def tablet(c, t, d, m):
    ground_room(c, 0xF2C98A, 0xFFE2B5)
    c.drawRect(skia.Rect(820, 120, 1160, 420), paint(0xFFD9A0))
    glow(c, 990, 270, 200, color=0xFFF0C0, a=160)
    off = clamp01((t - 1.5) / 0.6)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(520, 470, 740, 540), 12, 12), paint(0x333A44))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(532, 480, 728, 530), 8, 8), paint(mix(0x7FC4E6, 0x1A1E24, off)))
    kid(c, 360, 700, 1.05, look=0.6, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **YANIS)
    question_mark(c, 400, 360, pop(t, m['01'][1] - 1.0) if '01' in m else 1)


def hourglass(c, t, d, m):
    vgrad(c, 0xF6C79A, 0xFFE8C2)
    glow(c, 640, 360, 320, color=0xFFF2C6, a=150)
    k = clamp01(t / d)
    c.save(); c.translate(640, 380)
    c.drawRect(skia.Rect(-130, -230, 130, -210), paint(0x8B6B47)); c.drawRect(skia.Rect(-130, 210, 130, 230), paint(0x8B6B47))
    top = skia.Path(); top.moveTo(-100, -210); top.lineTo(100, -210); top.lineTo(10, -10); top.lineTo(-10, -10); top.close()
    bot = skia.Path(); bot.moveTo(-10, 10); bot.lineTo(10, 10); bot.lineTo(100, 210); bot.lineTo(-100, 210); bot.close()
    c.drawPath(top, paint(0xFFFFFF, 120)); c.drawPath(bot, paint(0xFFFFFF, 120))
    sand = 0xE0B060
    h1 = 180 * (1 - k)
    c.save(); c.clipPath(top, skia.ClipOp.kIntersect, True)
    c.drawRect(skia.Rect(-100, -10 - h1, 100, -10), paint(sand)); c.restore()
    c.save(); c.clipPath(bot, skia.ClipOp.kIntersect, True)
    c.drawRect(skia.Rect(-100, 210 - 180 * k, 100, 210), paint(sand)); c.restore()
    c.drawLine(0, -10, 0, 210 - 180 * k, paint(sand, stroke=4))
    c.drawPath(top, paint(0x8B6B47, stroke=4)); c.drawPath(bot, paint(0x8B6B47, stroke=4))
    c.restore()
    if '06' in m and t >= m['06'][0]:
        question_mark(c, 900, 250, pop(t, m['06'][0]))


def four_lights(c, t, d, m):
    vgrad(c, 0x2A3466, 0x6A5A8A)
    stars(c, t, n=40, ymax=300)
    items = [('09', 'croire'), ('10', 'le bien'), ('11', 'la vérité'), ('12', 'la patience')]
    for k, (rid, name) in enumerate(items):
        a = appear(t, m, rid)
        x = 250 + k * 260
        if a <= 0:
            lantern(c, x, 380, 1.4, 0)
            continue
        lantern(c, x, 380, 1.4, a)
        label(c, name, x, 520, 40, 0xFFF2C6, a)
    if '13' in m and t >= m['13'][0]:
        label(c, '4', 640, 200, 90, 0xFFE08A, appear(t, m, '13'))


def plan_asr(film):
    return [
        ('01_tablette', tablet, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_sourate', mushaf(film, 103, '02', 40), ['02'], 0.6, 1.0, dict(iris=True, top=True)),
        ('03_sablier', hourglass, ['03', '04', '05', '06', '07'], 0.6, 0.6, dict(top=True)),
        ('04_quatre', four_lights, ['08', '09', '10', '11', '12', '13'], 0.6, 1.4, dict(top=True)),
        ('05_retenir', R('Mon temps est précieux : je le remplis de bien.', VIOLET, (LAV, 0xF8F4FF), 'وَالْعَصْرِ'),
         ['14'], 0.6, 1.8, dict(no_caption=True)),
        ('06_question', Q(['Qui ne perd pas', 'son temps ?'], YANIS), ['15'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Les 5 prières =======================

PRAYERS = [('03', 'Fajr', 0.05), ('04', 'Dhouhr', 0.5), ('05', "'Asr", 0.72), ('06', 'Maghrib', 0.95), ('07', "'Icha", 1.2)]


def fridge(c, t, d, m):
    ground_room(c, 0xEAF2F4, 0xF6FAFB, 0xC9C2B4)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(760, 100, 1060, 620), 20, 20), paint(0xF4F6F8))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(760, 100, 1060, 620), 20, 20), paint(0xB8C2CC, stroke=4))
    c.drawRect(skia.Rect(820, 200, 1000, 420), paint(0xFFFFFF))
    c.drawCircle(910, 200, 12, paint(0xE8705F))
    for k in range(5):
        c.drawRect(skia.Rect(840, 230 + k * 36, 980, 244 + k * 36), paint(0xB8C2CC))
    kid(c, 420, 700, 1.05, look=0.6, blink=blink_at(t, 0.3), bob=math.sin(t * 2), **RAYAN)


def sun_day(c, t, d, m):
    cur = 0.0
    times = [(m[r][0], p) for r, n, p in PRAYERS if r in m]
    for i, (t0, p) in enumerate(times):
        if t >= t0:
            prev = times[i - 1][1] if i else 0.0
            cur = lerp(prev, p, ease(clamp01((t - t0) / 1.0)))
    night = clamp01((cur - 0.95) / 0.25) + clamp01((0.15 - cur) / 0.15) * 0.6
    sky_top = mix(mix(0x9FD0E6, 0xF29A6A, clamp01((cur - 0.75) / 0.2)), 0x16244A, night)
    vgrad(c, sky_top, mix(0xFBE6C2, 0x3A4F86, night), 0, 470)
    if cur < 1.0:
        a = math.pi * clamp01(cur)
        sx, sy = 640 - 520 * math.cos(a), 460 - 330 * math.sin(a)
        glow(c, sx, sy, 140, color=0xFFE7A0, a=200)
        c.drawCircle(sx, sy, 46, paint(0xFFD27A))
    else:
        stars(c, t, n=50, ymax=300)
        c.drawCircle(980, 160, 40, paint(0xFFF6D8))
    c.drawRect(skia.Rect(0, 470, W, H), paint(mix(0xE8CB98, 0x2E2A40, night)))
    for k2 in range(9):   # la ville
        x = 40 + k2 * 140
        h = 90 + (k2 * 37) % 80
        c.drawRect(skia.Rect(x, 470 - h, x + 110, 470), paint(mix(0xE6C9A0, 0x3A3F6E, night)))
    for i, (rid, name, pos) in enumerate(PRAYERS):
        a = appear(t, m, rid)
        label(c, name, 160 + i * 240, 620, 40, mix(PRAT, 0xFFF2C6, night), a)


def plan_prieres(film):
    def wash(c, t, d, m):
        river(c, t, d, m)
        glow(c, 640, 400, 300, color=0xFFFFFF, a=160 * appear(t, m, '14'))
    return [
        ('01_frigo', fridge, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_soleil', sun_day, ['02', '03', '04', '05', '06', '07'], 0.6, 1.2, dict(top=True)),
        ('03_riviere', river, ['08', '09', '10', '11', '12', '13'], 0.6, 0.8, dict(top=True)),
        ('04_propre', wash, ['14'], 0.4, 1.4, dict(top=True)),
        ('05_retenir', R('Cinq prières, cinq rendez-vous avec Allah.', PRAT, PRAT_BG), ['15'], 0.6, 1.8, dict(no_caption=True)),
        ('06_question', Q(['Quelle prière fait-on', 'quand le soleil se couche ?'], RAYAN), ['16'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Ne pas se moquer =======================

def glasses_bench(c, t, d, m):
    vgrad(c, 0xBFE3F5, 0xF4FBFF, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xC9C2B4))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(640, 540, 1100, 566), 8, 8), paint(0x8B5E3C))
    for x in (680, 1050):
        c.drawRect(skia.Rect(x, 566, x + 16, 640), paint(0x6E4A2E))
    for dx in (-36, 36):   # des lunettes
        c.drawCircle(870 + dx, 520, 28, paint(INK, stroke=6))
    c.drawLine(860, 520, 880, 520, paint(INK, stroke=5))
    kid(c, 420, 700, 1.05, look=0.6, blink=blink_at(t, 0.3), bob=math.sin(t * 2), **ILYES)


def arak(c, t, d, m, sway=1.0, laugh=0.0):
    vgrad(c, 0xBFE3F5, 0xFBEFD5, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xE8CB98))
    a = math.radians(6 * sway * math.sin(t * 2.4))
    c.save(); c.translate(640, 640); c.rotate(math.degrees(a))
    c.drawRect(skia.Rect(-22, -300, 22, 0), paint(0x8B6B47))
    for k in range(9):
        x = -150 + (k % 3) * 150
        y = -420 + (k // 3) * 70
        c.drawCircle(x, y, 80, paint((0x5E9B5A, 0x6FB46A, 0x4E8A4C)[k % 3]))
    for k in range(5):   # de petites branches de siwak
        c.drawLine(-90 + k * 45, -300, -100 + k * 45, -250, paint(0x9A7350, stroke=6))
    c.restore()
    if laugh > 0:
        for k in range(3):
            label(c, 'ha ha', 260 + k * 380, 200 + 30 * math.sin(t * 6 + k), 40, 0x9A93A8, laugh)


def uhud(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xF4FBFF, 0, 520)
    k = ease(clamp01(t / 2))
    poly(c, [(-100, 520), (300, 200 - 60 * k), (520, 300), (760, 140 - 60 * k), (1100, 300), (1400, 520)], 0x9A6B4E)
    poly(c, [(300, 200 - 60 * k), (380, 250), (260, 260)], 0xB98260)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xE8CB98))
    c.drawLine(560, 700, 640, 620, paint(0x9A7350, stroke=10))   # un siwak, tout petit devant la montagne
    label(c, 'Ouhoud', 760, 120, 56, 0xFFFFFF, appear(t, m, '09', 0.5))


def plan_moquer(film):
    def heart_scene(c, t, d, m):
        vgrad(c, *BON_BG)
        glow(c, 640, 380, 260, color=0xFFD3D3, a=180)
        s = 1 + 0.06 * math.sin(t * 3)
        heart(c, 640, 380, 1.4 * s, 0xE8705F)
    return [
        ('01_lunettes', glasses_bench, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_arak', lambda c, t, d, m: arak(c, t, d, m, sway=appear(t, m, '06') * 1.0 + 0.2), ['02', '03', '04', '05', '06'], 0.6, 0.6,
         dict(top=True)),
        ('03_rires', lambda c, t, d, m: arak(c, t, d, m, sway=1.0, laugh=1 - appear(t, m, '08')), ['07', '08'], 0.4, 0.8, dict(top=True)),
        ('04_ouhoud', uhud, ['09'], 0.6, 1.6, dict(top=True)),
        ('05_coeur', heart_scene, ['10', '11'], 0.6, 1.0, dict(top=True)),
        ('06_retenir', R('Je ne me moque de personne.', BON, BON_BG), ['12'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', Q(['Des enfants rient des lunettes de Théo.', 'Que fait Ilyes ?'], ILYES), ['13'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Le rêve de Youssouf =======================

def bed_morning(c, t, d, m, night=0.0, cloud=None, turn=0.0):
    vgrad(c, mix(0xFFF1D6, 0x1E2A50, night), mix(0xFFF9EC, 0x2A3466, night))
    c.drawRect(skia.Rect(0, 560, W, H), paint(mix(0xE8C9A0, 0x3A3F6E, night)))
    c.drawRect(skia.Rect(820, 120, 1120, 380), paint(mix(0xBFE3F5, 0x16244A, night)))
    if night > 0.5:
        c.drawCircle(1040, 180, 26, paint(0xFFF6D8))
    o = ease(clamp01(t / 2)) if night == 0 else 0
    c.drawRect(skia.Rect(820, 120, 970 - 120 * o, 380), paint(0xE8705F))
    c.drawRect(skia.Rect(970 + 120 * o, 120, 1120, 380), paint(0xE8705F))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(160, 470, 700, 600), 20, 20), paint(mix(0x8E6CC9, 0x4A3F7A, night)))
    c.save(); c.translate(260, 470); c.rotate(-8 + 16 * turn)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-70, -36, 70, 20), 20, 20), paint(mix(0xFFFFFF, 0xB8C2CC, night)))
    c.restore()
    if cloud is not None:
        x = lerp(420, 1300, cloud)
        for k, (dx, r) in enumerate(((0, 50), (50, 40), (-50, 36))):
            c.drawCircle(x + dx, 260, r, paint(0x4A4F6A, int(220 * (1 - cloud))))


def eleven(c, t, d, m):
    vgrad(c, 0x0E1A3A, 0x2F4A80)
    stars(c, t, n=40, ymax=600)
    pts = [(200 + (k % 6) * 170, 180 + (k // 6) * 130) for k in range(11)]
    bow = ease(clamp01((t - d * 0.6) / 1.5))
    for k, (x, y) in enumerate(pts):
        a = clamp01((t - 0.3 - k * 0.25) / 0.4)
        if a <= 0:
            continue
        yy = y + 60 * bow
        glow(c, x, yy, 40, color=0xFFF6D8, a=200 * a)
        c.drawCircle(x, yy, 9 * a, paint(0xFFFFFF))
    ma = clamp01((t - 3.4) / 0.6)
    if ma > 0:
        c.drawCircle(980, 520 + 40 * bow, 54, paint(0xFFF6D8, int(255 * ma)))
        c.drawCircle(1004, 506 + 40 * bow, 48, paint(0x2A3F70, int(255 * ma)))
    sa = clamp01((t - 4.2) / 0.6)
    if sa > 0:
        glow(c, 300, 560 + 40 * bow, 160, color=0xFFD27A, a=220 * sa)
        c.drawCircle(300, 560 + 40 * bow, 60, paint(0xFFD27A, int(255 * sa)))


def plan_youssouf(film):
    def heart_room(c, t, d, m):
        bed_morning(c, t, d, m)
        heart(c, 900, 520, 0.7 * (1 + 0.05 * math.sin(t * 3)), 0xE8705F)
    return [
        ('01_reveil', lambda c, t, d, m: (bed_morning(c, t, d, m),
                                          kid(c, 900, 700, 1.0, look=-0.6, blink=blink_at(t, 0.4), bob=math.sin(t * 2), mood='happy', **INES)),
         ['01'], 0.8, 0.8, dict(top=True)),
        ('02_nuit', lambda c, t, d, m: (vgrad(c, 0x0E1A3A, 0x2F4A80), stars(c, t, n=60, ymax=600)), ['02', '03'], 0.6, 0.6, dict(top=True)),
        ('03_etoiles', eleven, ['04'], 0.4, 1.8, dict(top=True)),
        ('04_maison', lambda c, t, d, m: door_evening(c, 0.5, 6, m), ['05', '06', '07', '08', '09'], 0.6, 0.8, dict(top=True)),
        ('05_aimer', heart_room, ['10', '11'], 0.6, 0.8, dict(top=True)),
        ('06_cauchemar', lambda c, t, d, m: bed_morning(c, t, d, m, night=1.0, cloud=clamp01((t - 1.0) / 3),
                                                        turn=ease(clamp01((t - (m['13'][0] if '13' in m else d)) / 0.8))),
         ['12', '13'], 0.6, 1.0, dict(top=True)),
        ('07_retenir', R('Un beau rêve se raconte à ceux qu\'on aime.', VIOLET, (LAV, 0xF8F4FF)), ['14'], 0.6, 1.8, dict(no_caption=True)),
        ('08_question', Q(['Ce matin, tu te souviens d\'un beau rêve.', 'À qui le racontes-tu ?'], INES), ['15'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= La grotte de Hira =======================

def book(c, t, d, m):
    ground_room(c)
    c.drawRect(skia.Rect(420, 520, 1180, 548), paint(0x8B6B47))
    o = ease(clamp01(t / 1.5))
    c.save(); c.translate(820, 500)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-180, -20, 0, 14), 6, 6), paint(0xFFFFFF))
    c.save(); c.scale(lerp(-0.2, 1, o), 1)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(0, -20, 180, 14), 6, 6), paint(0xFFFFFF))
    c.restore()
    for k in range(4):
        c.drawLine(-160, -10 + k * 6, -20, -10 + k * 6, paint(0x9A93A8, stroke=2))
    c.restore()
    kid(c, 360, 700, 1.05, look=0.6, blink=blink_at(t, 0.3), bob=math.sin(t * 2), **SAMI)


def mountain_night(c, t, d, m, cave_light=0.0, word=0.0):
    vgrad(c, 0x0E1A3A, 0x2F4A80)
    stars(c, t, n=60, ymax=400)
    poly(c, [(80, 720), (560, 200), (700, 260), (1180, 720)], 0x3A3550)
    poly(c, [(560, 200), (640, 250), (560, 260)], 0x4A4566)
    c.drawRect(skia.Rect(0, 640, W, H), paint(0x2A2640))
    for k in range(10):   # La Mecque, en bas, quelques lumières
        c.drawRect(skia.Rect(60 + k * 120, 660, 140 + k * 120, 700), paint(0x3A3F6E))
        c.drawCircle(100 + k * 120, 680, 3, paint(0xFFE08A, 180))
    c.drawOval(skia.Rect(570, 280, 640, 330), paint(0x15121F))   # l'entrée de la grotte
    if cave_light > 0:
        glow(c, 605, 305, 220, color=0xFFF0C0, a=230 * cave_light)
        c.drawOval(skia.Rect(570, 280, 640, 330), paint(0xFFF6D8, int(255 * cave_light)))
    if word > 0:
        c.save(); c.translate(W / 2, 170); s = 0.7 + 0.3 * ease(word); c.scale(s, s)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-150, -70, 150, 40), 26, 26), paint(0xFFFFFF, int(220 * word)))
        draw_arabic(c, 'اقْرَأْ', 0, 22, 80, SIRA, int(255 * word))
        c.restore()


def alaq_text(c, t, d, m):
    vgrad(c, 0xFFF4E3, 0xFFFBF3)
    q = json.load(open(f'{DEPOT}/assets/quran/cites/versets.json'))['references']
    ref = next((v for k, v in q.items() if '(96)' in k), None)
    lines = ref['versets'][:2] if ref else ['اقْرَأْ بِاسْمِ رَبِّكَ الَّذِي خَلَقَ']
    for k, v in enumerate(lines):
        a = clamp01((t - 0.4 - k * 1.6) / 0.8)
        draw_arabic(c, v, W / 2, 320 + k * 120, 54, SIRA, int(255 * a))


def plan_hira(film):
    def cave(c, t, d, m):
        mountain_night(c, t, d, m, cave_light=appear(t, m, '05'), word=appear(t, m, '06', 0.3))
    def house(c, t, d, m):
        door_evening(c, 5, 6, m)
        glow(c, 640, 470, 200 + 30 * math.sin(t * 1.5), color=0xFFE08A, a=170)
    return [
        ('01_livre', book, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_montagne', lambda c, t, d, m: mountain_night(c, t, d, m), ['02', '03', '04'], 0.6, 0.6, dict(top=True)),
        ('03_lis', cave, ['05', '06', '07', '08'], 0.6, 1.6, dict(top=True)),
        ('04_versets', alaq_text, ['09', '10'], 0.6, 1.0, dict(top=True)),
        ('05_khadija', house, ['11', '12', '13', '14'], 0.6, 1.0, dict(top=True)),
        ('06_retenir', R('Le Coran a commencé par un mot : lis !', SIRA, SIRA_BG, 'اقْرَأْ'), ['15'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', Q(['Dans la grotte, le premier mot de Jibril', 'au Prophète ﷺ a été : « Lis ! »', 'Est-ce vrai ?'], SAMI), ['16'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= L'invocation de la maison =======================

def front_door(c, t, d, m, open_=1.0, word=None, street=False):
    if street:
        vgrad(c, 0xBFE3F5, 0xF4FBFF, 0, 470)
        c.drawRect(skia.Rect(0, 470, W, H), paint(0xC9C2B4))
    else:
        ground_room(c, 0xF6EEDD, 0xEEDFC4, 0xC9A57A, 600)
    c.drawRect(skia.Rect(440, 140, 840, 620), paint(0xE6D5B5))
    c.drawRect(skia.Rect(480, 180, 800, 620), paint(0xFFF2C6 if not street else 0xBFE3F5))
    c.save(); c.translate(480, 180); c.scale(max(0.08, 1 - 0.85 * open_), 1)
    c.drawRect(skia.Rect(0, 0, 320, 440), paint(0x8B5E3C))
    c.drawCircle(280, 230, 12, paint(0xC9A24A))
    c.restore()
    c.drawRect(skia.Rect(460, 620, 820, 650), paint(0x7A5A3A))   # le paillasson
    if word:
        a = appear(t, m, word[1], 0.3)
        if a > 0:
            c.save(); c.translate(640, 700); c.scale(0.7 + 0.3 * a, 0.7 + 0.3 * a)
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-380, -50, 380, 40), 24, 24), paint(0xFFFFFF, int(230 * a)))
            label(c, word[0], 0, 14, 44, PRAT, a)
            c.restore()


def plan_maison(film):
    def coming_in(c, t, d, m):
        front_door(c, t, d, m, open_=ease(clamp01(t / 1.2)))
        k = clamp01((t - 1.2) / 0.8)
        c.save(); c.translate(lerp(640, 1000, k), lerp(560, 600, k)); c.rotate(-360 * k)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-40, -30, 40, 30), 8, 8), paint(0xE8705F))
        c.restore()
    def bismillah(c, t, d, m):
        front_door(c, t, d, m, open_=1.0, word=('Bismillah', '02'))
        glow(c, 640, 400, 300, color=0xFFF2C6, a=170 * appear(t, m, '03'))
    def salam(c, t, d, m):
        ground_room(c, 0xFFF1D6, 0xFFF9EC)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(300, 420, 980, 540), 40, 40), paint(0x8E6CC9))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(280, 330, 1000, 440), 40, 40), paint(0x7A58B5))
        label(c, "as-salamou 'alaykoum", 640, 220, 54, PRAT, appear(t, m, '05', 0.3))
        kid(c, 640, 700, 1.0, look=0.0, blink=blink_at(t, 0.4), bob=math.sin(t * 2), mood='happy', **ELIAS)
    return [
        ('01_cartable', coming_in, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_entrer', bismillah, ['02', '03', '04'], 0.6, 1.4, dict(top=True)),
        ('03_salam', salam, ['05'], 0.6, 0.8, dict(top=True)),
        ('04_sortir', lambda c, t, d, m: front_door(c, t, d, m, open_=ease(clamp01(t / 1.5)), street=True,
                                                    word=("Bismillah, tawakkaltou 'ala Allah", '07')),
         ['06', '07', '08', '09'], 0.6, 0.8, dict(top=True)),
        ('05_porte', lambda c, t, d, m: front_door(c, t, d, m, open_=0.5 + 0.5 * math.sin(t * 1.5), word=('Bismillah', '10')),
         ['10'], 0.6, 1.0, dict(top=True)),
        ('06_retenir', R('J\'entre avec Bismillah, je sors avec Bismillah.', PRAT, PRAT_BG, 'بِسْمِ اللَّهِ'), ['11'], 0.6, 1.8,
         dict(no_caption=True)),
        ('07_question', Q(['Que dit-on', 'en sortant de la maison ?'], ELIAS), ['12'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Al-Kafirun =======================

def two_paths(c, t, d, m):
    vgrad(c, 0xBFE3F5, 0xF4FBFF, 0, 420)
    hills(c, 420, 40, 0x9FD3A0, phase=0.4, n=3)
    c.drawRect(skia.Rect(0, 430, W, H), paint(0x8CC98E))
    for k in range(14):
        x = 120 + (k * 97) % 1040
        y = 520 + (k * 53) % 180
        c.drawCircle(x, y, 10, paint((0xFFD3E0, 0xFFF2A8, 0xFFFFFF)[k % 3]))
    for side in (-1, 1):
        p = skia.Path()
        p.moveTo(640, H); p.cubicTo(640, 600, 640 + side * 200, 520, 640 + side * 380, 430)
        p.lineTo(640 + side * 340, 430); p.cubicTo(640 + side * 160, 520, 600 if side < 0 else 680, 600, 600 if side < 0 else 680, H)
        p.close()
        c.drawPath(p, paint(0xE8D8B8))
    glow(c, 1000, 420, 200, color=0xFFF2C6, a=200 * appear(t, m, '06'))


def ball_garden(c, t, d, m, two=False):
    vgrad(c, 0xBFE3F5, 0xF4FBFF, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0x8CC98E))
    k = (math.sin(t * 2) + 1) / 2
    bx = lerp(460, 820, k)
    c.drawCircle(bx, 560 - 120 * math.sin(math.pi * k), 30, paint(0xFFFFFF))
    c.drawCircle(bx, 560 - 120 * math.sin(math.pi * k), 30, paint(INK, stroke=3))
    kid(c, 360, 700, 1.0, look=0.6, blink=blink_at(t, 0.4), bob=math.sin(t * 3), mood='happy', **HAMZA)
    kid(c, 920, 700, 1.0, look=-0.6, blink=blink_at(t, 0.7), bob=math.sin(t * 3 + 1), mood='happy',
        skin=0xF0C8A8, hair=0xB07A3A, shirt=0x5B9BD5, pants=0x34506B)


def plan_kafirun(film):
    return [
        ('01_voisin', ball_garden, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_mecque', lambda c, t, d, m: mecca(c, t, kaaba=False, warm=0.4), ['02', '03', '04'], 0.6, 0.6, dict(top=True)),
        ('03_sourate', mushaf(film, 109, '05', 30), ['05'], 0.6, 1.0, dict(iris=True, top=True)),
        ('04_chemins', two_paths, ['06', '07', '08'], 0.6, 1.4, dict(top=True)),
        ('05_bons', ball_garden, ['09', '10'], 0.6, 0.8, dict(top=True)),
        ('06_retenir', R('Je n\'adore qu\'Allah, et je fais le bien avec tous.', VIOLET, (LAV, 0xF8F4FF)), ['11'], 0.6, 1.8,
         dict(no_caption=True)),
        ('07_question', Q(["Ton voisin n'a pas la même religion que toi.", "Il t'invite à jouer au ballon.", 'Que fais-tu ?'], HAMZA), ['12'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= La fourmi et l'abeille =======================

def ant(c, x, y, s, t, ph=0.0):
    c.save(); c.translate(x, y); c.scale(s, s)
    for k in range(3):
        a = math.sin(t * 12 + ph + k) * 6
        c.drawLine(-10 + k * 10, 0, -16 + k * 10 + a, 14, paint(0x2A1E18, stroke=2))
        c.drawLine(-10 + k * 10, 0, -16 + k * 10 - a, -14, paint(0x2A1E18, stroke=2))
    c.drawCircle(-14, 0, 7, paint(0x3A2A20)); c.drawCircle(0, 0, 6, paint(0x3A2A20)); c.drawOval(skia.Rect(6, -7, 26, 7), paint(0x3A2A20))
    c.restore()


def bee(c, x, y, s, t):
    c.save(); c.translate(x, y); c.scale(s, s)
    w = abs(math.sin(t * 30)) * 10
    c.drawOval(skia.Rect(-14, -22 - w, 6, -4), paint(0xFFFFFF, 180)); c.drawOval(skia.Rect(-2, -22 - w, 18, -4), paint(0xFFFFFF, 180))
    c.drawOval(skia.Rect(-20, -10, 22, 12), paint(0xF2C14E))
    for k in range(2):
        c.drawRect(skia.Rect(-8 + k * 12, -10, -2 + k * 12, 12), paint(0x2A1E18))
    c.restore()


def park(c, t, d, m):
    vgrad(c, 0xBFE3F5, 0xF4FBFF, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0x8CC98E))
    for k in range(9):
        f = (t * 0.08 + k / 9) % 1
        ant(c, lerp(200, 1000, f), 640 + 6 * math.sin(f * 20), 1.2, t, k)
    c.drawLine(980, 560, 980, 470, paint(0x3F8A3A, stroke=6))
    for k in range(6):
        a = k * math.pi / 3
        c.drawCircle(980 + 22 * math.cos(a), 450 + 22 * math.sin(a), 16, paint(0xFFD3E0))
    c.drawCircle(980, 450, 12, paint(0xF2C14E))
    bee(c, 980 + 30 * math.sin(t * 2), 400 + 12 * math.sin(t * 5), 1.4, t)
    kid(c, 300, 700, 1.0, look=0.6, blink=blink_at(t, 0.4), bob=math.sin(t * 2), mood='happy', **INES)


def two_names(c, t, d, m):
    vgrad(c, *CREA_BG)
    for k, (ar, fr, x) in enumerate((('النَّمْل', 'Les fourmis', 860), ('النَّحْل', 'Les abeilles', 420))):
        a = clamp01((t - 0.4 - k * 1.2) / 0.5)
        if a <= 0:
            continue
        c.save(); c.translate(x, 380); s = 0.7 + 0.3 * a; c.scale(s, s)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-190, -150, 190, 150), 30, 30), paint(0xFFFFFF))
        draw_arabic(c, ar, 0, -20, 80, CREA)
        label(c, fr, 0, 90, 40, CREA)
        c.restore()


def ground_ants(c, t, d, m):
    vgrad(c, 0xF4E3C2, 0xE8CB98, 0, 300)
    c.drawRect(skia.Rect(0, 300, W, H), paint(0xD9B98A))
    p = skia.Path(); p.addOval(skia.Rect(520, 520, 760, 620))
    c.drawPath(p, paint(0xB8945F))
    c.drawOval(skia.Rect(610, 555, 670, 590), paint(0x3A2A1E))   # l'entrée de la fourmilière
    warn = appear(t, m, '05')
    for k in range(7):
        start = (180 + k * 140, 420 + (k % 2) * 80)
        f = ease(clamp01((t - (m['05'][0] if '05' in m else d) - k * 0.15) / 1.4)) if warn > 0 else 0
        x = lerp(start[0], 640, f); y = lerp(start[1], 572, f)
        if f < 0.97:
            ant(c, x, y, 2.2, t, k)
    ant(c, 640, 470, 3.0, t, 0.3)   # la petite fourmi qui prévient
    if warn > 0:
        for r in range(3):
            rr = 40 + r * 24 + ((t * 40) % 24)
            q = skia.Path(); q.addArc(skia.Rect(640 - rr, 470 - rr, 640 + rr, 470 + rr), 200, 140)
            c.drawPath(q, paint(0xE8705F, int(200 * warn * (1 - r / 3)), stroke=4))
    dust = clamp01(t / 2)
    for k in range(8):   # la poussière de l'armée, au loin, sans personne
        c.drawCircle(1100 + 40 * math.sin(k), 120 + 20 * (k % 3), 40 + 6 * k, paint(0xE8D8B8, int(120 * dust)))


def hive(c, t, d, m):
    vgrad(c, 0xBFE3F5, 0xF4FBFF, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0x8CC98E))
    poly(c, [(-80, 470), (220, 180), (460, 470)], 0x9A8A7A)
    c.drawRect(skia.Rect(860, 160, 900, 620), paint(0x8B6B47))
    for k in range(6):
        c.drawCircle(820 + (k % 3) * 60, 150 + (k // 3) * 60, 70, paint(0x6FB46A))
    c.drawOval(skia.Rect(830, 270, 930, 390), paint(0xD9A441))
    for k in range(4):
        c.drawLine(838, 290 + k * 24, 922, 290 + k * 24, paint(0xB8862E, stroke=3))
    for k in range(5):
        a = t * 1.5 + k * 1.2
        bee(c, 880 + 160 * math.cos(a), 330 + 80 * math.sin(a * 1.3), 1.0, t + k)
    hc = appear(t, m, '10', 0.3)
    if hc > 0:   # une goutte de miel aux couleurs qui changent
        col = mix(0xF2C14E, 0xC9762E, 0.5 + 0.5 * math.sin(t * 2))
        c.drawCircle(600, 560, 46 * hc, paint(col))
        poly(c, [(600, 470), (560, 540), (640, 540)], col, int(255 * hc))
    if appear(t, m, '11') > 0:
        heart(c, 600, 380, 0.5 * appear(t, m, '11'), 0xE8705F)


def plan_fourmi(film):
    def together(c, t, d, m):
        vgrad(c, *CREA_BG)
        ant(c, 460, 420, 4.0, t)
        bee(c, 820, 400 + 14 * math.sin(t * 4), 4.0, t)
        heart(c, 640, 240, 0.5 * (1 + 0.06 * math.sin(t * 3)), 0xE8705F)
    def light(c, t, d, m):
        vgrad(c, 0xF4E3C2, 0xFFF6E0)
        glow(c, 640, 380, 280, color=0xFFF2C6, a=200)
        ant(c, 640, 600, 2.6, t)
    return [
        ('01_parc', park, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_sourates', two_names, ['02'], 0.6, 0.8, dict(top=True)),
        ('03_armee', lambda c, t, d, m: (desert(c, t, light=0.6, sun=0.2),
                                        [c.drawCircle(1000 + 50 * math.sin(k + t), 470 - 10 * (k % 3), 50 + 8 * k, paint(0xE8D8B8, 140))
                                         for k in range(8)]), ['03'], 0.6, 0.6, dict(top=True)),
        ('04_fourmi', ground_ants, ['04', '05'], 0.6, 1.4, dict(top=True)),
        ('05_sourire', light, ['06', '07'], 0.6, 0.8, dict(top=True)),
        ('06_abeille', hive, ['08', '09', '10', '11'], 0.6, 0.8, dict(top=True)),
        ('07_ensemble', together, ['12', '13'], 0.6, 1.0, dict(top=True)),
        ('08_retenir', R('Comme la fourmi et l\'abeille, je pense aux autres.', CREA, CREA_BG), ['14'], 0.6, 1.8, dict(no_caption=True)),
        ('09_question', Q(['Qu\'a fait la petite fourmi', 'en voyant l\'armée arriver ?'], INES), ['15'], 0.5, 2.2,
         dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'sira-05-pierre-noire': plan_pierre, 'coran-al-asr': plan_asr, 'pratique-cinq-prieres': plan_prieres,
         'bon-caractere-ne-pas-se-moquer': plan_moquer, 'coran-reve-youssouf': plan_youssouf, 'sira-grotte-hira': plan_hira,
         'pratique-invocation-maison': plan_maison, 'coran-al-kafirun': plan_kafirun, 'creation-fourmi-abeille': plan_fourmi}
DESERT = ('kaaba', 'dispute', 'tissu', 'mecque', 'armee', 'arak', 'rires', 'ouhoud', 'montagne')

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
