"""La pousse, séries 2 et 3 — d'après docs/storyboards/<id>.md.
Usage : python3 v_pousse_2.py <id de la leçon> [frames|render]

Règle absolue : ni prophète, ni compagnon, ni personne de l'histoire sainte n'est montré,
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
from v_pousse_1 import (AYOUB, INES, LINA, YANIS, VIOLET, LAV, FOI, SIRA, SIRA_BG, camel, moon, question_mark, town,
                        verse_times)

BON, BON_BG = 0xB4232A, (0xFFE3E3, 0xFFF5F5)
PRAT, PRAT_BG = 0x0F6B63, (0xEEF7F6, 0xF8FCFB)
CREA, CREA_BG = 0x2F7D5B, (0xE3F4E8, 0xF7FBF6)


def fig(kidstyle):
    def f(c, t):
        kid(c, 640, 680, 1.05, look=0.2, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **kidstyle)
    return f


def words_card(c, t, text, color, y=360, size=70, t0=0.3, a=1.0):
    sc = pop(t, t0)
    if sc <= 0:
        return
    tw = measure(text, size, TF_TITLE)
    c.save(); c.translate(W / 2, y); c.scale(sc, sc)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-tw / 2 - 40, -size, tw / 2 + 40, size * 0.6), 30, 30), paint(0xFFFFFF, int(255 * a)))
    draw_text(c, text, -tw / 2, size * 0.2, size, color, tf=TF_TITLE, a=int(255 * a))
    c.restore()


def medina(c, t, night=0.0, door=1.0, mosque=False):
    """Une ruelle de Médine d'autrefois : murs de terre, palmiers, une porte de bois ; sans personne."""
    vgrad(c, mix(0x9FD0E6, 0x16244A, night), mix(0xFBE6C2, 0x3A4F86, night), 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(mix(0xE8CB98, 0x2E2A40, night)))
    if night > 0.5:
        stars(c, t, n=40, a=night, ymax=300)
        moon(c, 1040, 120, 34, mix(0x9FD0E6, 0x16244A, night))
    for k, x in enumerate((120, 1150)):
        palm(c, x, 470, 160, t, seed=k, leaf=mix(0x5E9B57, 0x2A3A30, night))
    if mosque:   # une mosquée simple au loin : murs de terre, toit de palmes
        c.drawRect(skia.Rect(860, 360, 1100, 470), paint(mix(0xD9B98A, 0x3A3550, night)))
        c.drawRect(skia.Rect(850, 350, 1110, 366), paint(mix(0x8B6B47, 0x2A2440, night)))
    wall = mix(0xE6C9A0, 0x4A4466, night)
    c.drawRect(skia.Rect(260, 200, 760, 600), paint(wall))
    c.drawRect(skia.Rect(260, 190, 760, 212), paint(mix(0xC9A877, 0x3A3550, night)))
    c.drawRect(skia.Rect(430, 360, 590, 600), paint(mix(0x5A3E2A, 0x1E1A2E, night)))   # l'embrasure
    c.save(); c.translate(430, 360)
    c.scale(max(0.05, 1 - 0.85 * door), 1)
    c.drawRect(skia.Rect(0, 0, 160, 240), paint(mix(0x8B5E3C, 0x3A2A26, night)))
    for k in range(4):
        c.drawLine(40 * k + 20, 8, 40 * k + 20, 232, paint(mix(0x6E4A2E, 0x2A1E1A, night), stroke=3))
    c.restore()
    c.drawRect(skia.Rect(0, 600, W, H), paint(mix(0xE8CB98, 0x2E2A40, night)))


# ======================= Aider à la maison =======================

def plates(c, x, y, n, a=255):
    for k in range(n):
        c.drawOval(skia.Rect(x - 50, y - k * 10 - 8, x + 50, y - k * 10 + 8), paint(0xFFFFFF, a))
        c.drawOval(skia.Rect(x - 50, y - k * 10 - 8, x + 50, y - k * 10 + 8), paint(0xD9D2C4, a, stroke=2))


def kitchen_table(c, t, d, m, helping=False):
    kitchen(c, t)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(680, 440, 1180, 462), 8, 8), paint(0xB5804D))
    if helping:
        n = 1 + int(clamp01((t - 0.5) / max(d - 1.5, 1)) * 4)
        plates(c, 860, 436, n)
        kid(c, 760, 650, 1.0, look=0.6, blink=blink_at(t, 0.6), mood='happy', bob=math.sin(t * 2), **SAMI)
    else:
        for x in (760, 900, 1040):
            c.drawOval(skia.Rect(x - 40, 428, x + 40, 444), paint(0xFFFFFF))
        a = clamp01(t / d)
        kid(c, lerp(600, 180, ease(a)), 650, 1.0, back=True, walk=t * 7, **SAMI)


def house_open(c, t, d, m):
    medina(c, t, door=0.4 + 0.6 * ease(t / d))
    motes(c, t, (300, 200, 760, 600), n=16, color=0xFFF4D0, seed=0.3)


def mosque_far(c, t, d, m):
    medina(c, t, door=1 - ease(clamp01(t / d)), mosque=True)


def sandal(c, t, d, m):
    """Une sandale de cuir et un fil sur une natte, puis un vêtement plié avec une aiguille."""
    vgrad(c, 0xF3E3C3, 0xE9D2A8, 0, H)
    for k in range(9):   # la natte
        c.drawRect(skia.Rect(140, 360 + k * 32, 1140, 376 + k * 32), paint(0xD7B57E))
        c.drawRect(skia.Rect(140, 376 + k * 32, 1140, 392 + k * 32), paint(0xC9A56B))
    a2 = appear(t, m, '07')
    c.save(); c.translate(460, 480); c.rotate(-12)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-70, -170, 70, 170), 70, 70), paint(0x8B5A2B))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-56, -156, 56, 156), 56, 56), paint(0xA8743F))
    c.drawLine(-50, -60, 50, -40, paint(0x5A3A1E, stroke=10))
    c.restore()
    k = clamp01((t - 0.8) / 2)   # le fil qui passe dans le cuir
    p = skia.Path(); p.moveTo(560, 420)
    p.cubicTo(640, 380, 680, 470, lerp(560, 780, k), lerp(420, 520, k))
    c.drawPath(p, paint(0xF2E6C8, stroke=4))
    if a2 > 0:
        c.save(); c.translate(860, 470); c.scale(a2, a2)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-150, -90, 150, 90), 14, 14), paint(0xEDE6D6))
        c.drawLine(-150, -10, 150, -10, paint(0xD9D0BC, stroke=4))
        c.drawLine(-60, 40, 120, -60, paint(0x8A8A8A, stroke=4))
        c.drawCircle(120, -60, 6, paint(0x8A8A8A, stroke=3))
        c.restore()


def plan_aider(film):
    return [
        ('01_cuisine', lambda c, t, d, m: kitchen_table(c, t, d, m), ['01'], 0.8, 0.8, dict(top=True)),
        ('02_maison', house_open, ['02', '03', '04'], 0.6, 0.8, dict(top=True)),
        ('03_priere', mosque_far, ['05'], 0.4, 0.8, dict(top=True)),
        ('04_sandale', sandal, ['06', '07'], 1.6, 1.2, dict(top=True)),
        ('05_aider', lambda c, t, d, m: kitchen_table(c, t, d, m, helping=True), ['08', '09', '10'], 0.6, 1.4, dict(top=True)),
        ('06_retenir', lambda c, t, d, m: refrain(c, t, 'À la maison, j\'aide comme le Prophète ﷺ.', color=BON, bg=BON_BG),
         ['11'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', lambda c, t, d, m: question_card(c, t, ['Que faisait le Prophète ﷺ', 'à la maison ?'], fig(SAMI)),
         ['12'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Les invocations du coucher et du réveil =======================

def split_room(c, t, d, m):
    vgrad(c, 0x2E2A50, 0x3E3868, 0, H, 0, W / 2)
    vgrad(c, 0xFFE9B8, 0xFFF6E6, 0, H, W / 2, W)
    for x0, night in ((0, True), (W / 2, False)):
        c.save(); c.clipRect(skia.Rect(x0, 0, x0 + W / 2, H))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x0 + 120, 90, x0 + 360, 280), 10, 10), paint(0xD9D2EE))
        vgrad(c, *((0x0E1A3A, 0x2A3F6E) if night else (0x8CC6E6, 0xFFE9B8)), 100, 270, x0 + 130, x0 + 350)
        if night:
            moon(c, x0 + 300, 150, 24, 0x14214A)
        else:
            c.drawCircle(x0 + 300, 230, 30, paint(0xFFD27A))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x0 + 80, 470, x0 + 560, 560), 16, 16), paint(0x9C7A52))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x0 + 100, 410, x0 + 220, 470), 26, 26), paint(0xFFFFFF))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x0 + 200, 440, x0 + 540, 500), 20, 20), paint(0x6FA8DC))
        c.restore()
    kid(c, 230, 480, 0.6, sitting=True, blink=1.0, **NOUR)
    kid(c, 1000, 660, 0.9, mood='happy', blink=blink_at(t, 0.5), bob=abs(math.sin(t * 4)) * -10, **NOUR)
    c.drawLine(W / 2, 0, W / 2, H, paint(0xFFFFFF, stroke=6))


def pillow_lamp(c, t, d, m):
    lamp = 1 - clamp01((t - d + 2.5) / 2)
    vgrad(c, 0x2E2A50, 0x3E3868)
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(300, 300), 300, [C(0xFFE3A0, int(130 * lamp)), C(0xFFE3A0, 0)]))
    c.drawCircle(300, 300, 300, g)
    c.drawRect(skia.Rect(240, 360, 360, 440), paint(0x8B6B47))
    poly(c, [(260, 300), (340, 300), (326, 250), (274, 250)], mix(0x7A7090, 0xFFE3A0, lamp))
    c.drawRect(skia.Rect(294, 300, 306, 360), paint(0x6B5136))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(80, 560, W - 80, 700), 30, 30), paint(0x6FA8DC))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(520, 470, 860, 570), 44, 44), paint(0xFFFFFF))
    stars(c, t, n=20, a=0.6, ymax=200)


def dua_card(ar, latin, color):
    def draw(c, t, d, m):
        vgrad(c, *((0x2E2A50, 0x3E3868) if color == 'nuit' else (0xFFE9B8, 0xFFF6E6)))
        col = 0xFFFFFF if color == 'nuit' else PRAT
        a = clamp01((t - 0.3) / 0.6)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(120, 200, W - 120, 470), 26, 26), paint(0xFFFFFF, int(40 * a) if color == 'nuit' else int(255 * a)))
        draw_arabic(c, ar, W / 2, 330, 58, col, int(255 * a))
        tw = measure(latin, 34, TF_TITLE)
        draw_text(c, latin, W / 2 - tw / 2, 420, 34, col, tf=TF_TITLE, a=int(255 * clamp01((t - 1.0) / 0.6)))
    return draw


def plan_invocations(film):
    return [
        ('01_jour_nuit', split_room, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_coucher', pillow_lamp, ['02', '03'], 0.6, 1.0, dict(top=True)),
        ('03_bismika', dua_card('بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا', 'Bismika Allahoumma amoutou wa ahya', 'nuit'),
         ['04', '05'], 0.6, 1.0, dict(top=True)),
        ('04_nuit', lambda c, t, d, m: town(c, t, 0.0, 0.0), ['06'], 1.6, 0.6, dict(top=True)),
        ('05_matin', lambda c, t, d, m: town(c, t, ease(clamp01(t / 3)), 0.0), ['07', '08'], 0.6, 1.0, dict(top=True)),
        ('06_alhamdu', dua_card('الْحَمْدُ لِلَّهِ الَّذِي أَحْيَانَا', 'Al-hamdou lillahi lladhi ahyana', 'jour'),
         ['09', '10'], 0.6, 1.0, dict(top=True)),
        ('07_retenir', lambda c, t, d, m: refrain(c, t, 'Le soir Bismika, le matin al-hamdou lillah !', color=PRAT, bg=PRAT_BG),
         ['11'], 0.6, 1.8, dict(no_caption=True)),
        ('08_question', lambda c, t, d, m: question_card(c, t, ['Que dit-on en se réveillant', 'le matin ?'], fig(NOUR)),
         ['12'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Nouh et l'arche =======================

def bike(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE4F3FA, 0, 420)
    clouds(c, t, [(100, 90, 0.7, 10), (800, 60, 0.5, 8)])
    hills(c, 420, 40, 0x9CCB86, phase=0.3, n=3)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0x8DBF73))
    c.save(); c.translate(640, 560); c.rotate(-70)
    for x in (-90, 90):
        c.drawCircle(x, 0, 60, paint(0x34506B, stroke=10))
    poly(c, [(-90, 0), (0, -70), (90, 0), (0, 0)], 0xE8705F)
    c.drawLine(0, -70, 0, 0, paint(0xE8705F, stroke=10))
    c.restore()
    for k, x in enumerate((240, 1040)):   # des rires : de petites bulles qui montent
        f = ((t * 0.5 + k * 0.5) % 1)
        c.drawCircle(x, 400 - f * 150, 10 + 6 * f, paint(0xFFFFFF, int(200 * (1 - f))))


def plain(c, t, d, m):
    vgrad(c, 0xE6C99A, 0xFFE9C0, 0, 470)
    clouds(c, t, [(150, 110, 0.7, 8), (700, 70, 0.5, 5)], color=0xFFF1DC)
    birds(c, t, n=3, y=170, speed=40, color=0x5A3A2A, seed=1)
    hills(c, 400, 90, 0xB9A06E, phase=0.4, n=2)
    hills(c, 450, 70, 0x9C8A58, phase=1.9, n=3)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0x8FA060))


def ark(c, x, y, s, built=1.0, color=0x8B5E3C):
    """L'arche : une grande coque de bois ; built 0 → 1 (les planches montent)."""
    c.save(); c.translate(x, y); c.scale(s, s)
    p = skia.Path()
    p.moveTo(-300, -120); p.cubicTo(-260, 40, 260, 40, 300, -120); p.lineTo(300, -140); p.lineTo(-300, -140); p.close()
    c.save()
    c.clipRect(skia.Rect(-320, -140 + 180 * (1 - built), 320, 60))
    c.drawPath(p, paint(color))
    for k in range(5):
        c.drawLine(-290, -120 + k * 26, 290, -120 + k * 26, paint(mix(color, 0x000000, 0.25), stroke=3))
    c.restore()
    if built >= 1:
        c.drawRect(skia.Rect(-120, -230, 120, -140), paint(mix(color, 0xFFFFFF, 0.15)))
        poly(c, [(-140, -230), (0, -280), (140, -230)], mix(color, 0x000000, 0.2))
    else:   # l'échafaudage
        for xx in (-280, 280):
            c.drawLine(xx, 40, xx, -160, paint(0x6B5136, stroke=8))
    c.restore()


def build_ark(c, t, d, m, grow=(0.2, 0.5)):
    plain(c, t, d, m)
    k = lerp(grow[0], grow[1], clamp01(t / d))
    ark(c, 640, 560, 1.0, built=k)
    for k2 in range(6):   # des planches empilées
        c.drawRect(skia.Rect(140, 600 - k2 * 12, 320, 610 - k2 * 12), paint(0xA8743F))


def mocked(c, t, d, m):
    build_ark(c, t, d, m, grow=(0.5, 0.95))
    a = 1 - appear(t, m, '07')
    for k in range(3):   # des pas qui passent, et des petites bulles de rire
        x = (t * 120 + k * 400) % (W + 200) - 100
        c.drawOval(skia.Rect(x, 660, x + 24, 672), paint(0x6E7A48))
        f = ((t * 0.7 + k / 3) % 1)
        c.drawCircle(x + 12, 600 - f * 120, 8 + 5 * f, paint(0xFFFFFF, int(180 * a * (1 - f))))


def flood(c, t, d, m):
    k = ease(t / d)
    vgrad(c, mix(0x8A9AAA, 0x4A5A6E, k), mix(0xC9D3DC, 0x7A8A9E, k), 0, H)
    for i in range(60):   # la pluie
        x = (i * 97 + t * 400) % W
        y = (i * 53 + t * 900) % H
        c.drawLine(x, y, x - 6, y + 22, paint(0xDDE6EE, 160, stroke=2))
    lvl = lerp(700, 470, k)
    ark(c, 640, lvl + 20 - 6 * math.sin(t * 1.5), 0.9)
    p = skia.Path(); p.moveTo(0, lvl)
    for x in range(0, W + 20, 20):
        p.lineTo(x, lvl + 8 * math.sin(x / 60 + t * 2))
    p.lineTo(W, H); p.lineTo(0, H); p.close()
    c.drawPath(p, paint(0x4F7FA8, 230))


def animal_pairs(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xFFF0C8, 0, H)
    c.drawCircle(1050, 160, 60, paint(0xFFD27A))
    ark(c, 640, 520 - 6 * math.sin(t * 1.2), 1.0)
    for k, (x, col) in enumerate(((-200, 0xF2C14E), (-140, 0xF2C14E), (-40, 0xFFFFFF), (20, 0xFFFFFF), (120, 0xE8705F), (170, 0xE8705F))):
        xx, yy = 640 + x, 380 - 6 * math.sin(t * 1.2)
        if k < 2:   # deux girafes
            c.drawRect(skia.Rect(xx - 6, yy - 110, xx + 6, yy - 20), paint(col))
            c.drawOval(skia.Rect(xx - 24, yy - 30, xx + 24, yy), paint(col))
            c.drawOval(skia.Rect(xx - 4, yy - 124, xx + 20, yy - 106), paint(col))
        elif k < 4:   # deux moutons
            for j in range(4):
                c.drawCircle(xx - 12 + j * 8, yy - 18 - (j % 2) * 6, 12, paint(col))
            c.drawCircle(xx + 22, yy - 20, 8, paint(0x4A4A4A))
        else:   # deux oiseaux
            c.drawOval(skia.Rect(xx - 14, yy - 30, xx + 14, yy - 10), paint(col))
            poly(c, [(xx + 14, yy - 22), (xx + 26, yy - 18), (xx + 14, yy - 16)], 0xF2C14E)
    p = skia.Path(); p.moveTo(0, 540)
    for x in range(0, W + 20, 20):
        p.lineTo(x, 540 + 5 * math.sin(x / 80 + t))
    p.lineTo(W, H); p.lineTo(0, H); p.close()
    c.drawPath(p, paint(0x6FA9C9))
    birds(c, t, n=3, y=200, speed=40, color=0x3A3A4A, seed=4)


def plan_nouh(film):
    return [
        ('01_velo', bike, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_plaine', plain, ['02', '03', '04'], 0.6, 0.8, dict(top=True)),
        ('03_arche', build_ark, ['05'], 0.6, 0.8, dict(top=True)),
        ('04_moqueries', mocked, ['06', '07', '08'], 0.6, 1.2, dict(top=True)),
        ('05_deluge', flood, ['09'], 0.4, 1.4, dict(top=True)),
        ('06_sauves', animal_pairs, ['10', '11'], 0.6, 1.4, dict(top=True)),
        ('07_retenir', lambda c, t, d, m: refrain(c, t, 'Même si on se moque, je continue.', color=VIOLET, bg=(LAV, 0xF8F4FF)),
         ['12'], 0.6, 1.8, dict(no_caption=True)),
        ('08_question', lambda c, t, d, m: question_card(c, t, ['Que fait Nouh quand les gens', 'se moquent de lui ?'], fig(YANIS)),
         ['13'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Al-Falaq =======================

FALAQ = json.load(open(f'{DEPOT}/assets/quran/113.json'))['verses']


def corridor(c, t, d, m, light=0.0):
    vgrad(c, mix(0x1E1B30, 0x5A5070, light), mix(0x2A2640, 0x6A6080, light))
    poly(c, [(0, 0), (480, 220), (480, 500), (0, H)], mix(0x262238, 0x4A4466, light))
    poly(c, [(W, 0), (800, 220), (800, 500), (W, H)], mix(0x262238, 0x4A4466, light))
    poly(c, [(0, H), (480, 500), (800, 500), (W, H)], mix(0x302A44, 0x6A5E7A, light))
    g = skia.Paint(AntiAlias=True)
    r = 60 + 200 * light
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(640, 360), r, [C(0xFFE3A0, 220), C(0xFFE3A0, 0)]))
    c.drawCircle(640, 360, r, g)
    c.drawRect(skia.Rect(600, 300, 680, 500), paint(mix(0xFFE3A0, 0xFFF4D0, light), int(120 + 100 * light)))


def dawn(c, t, d, m):
    k = clamp01((t - m['02'][0]) / 3)
    vgrad(c, mix(0x0E1A3A, 0x8CB6E0, k), mix(0x2A3F6E, 0xFFD9A0, k), 0, 520)
    stars(c, t, n=60, a=1 - k, ymax=400)
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(640, 520), 500, [C(0xFFE9B8, int(220 * k)), C(0xFFE9B8, 0)]))
    c.drawCircle(640, 520, 500, g)
    hills(c, 520, 40, mix(0x1A2546, 0x8A9A6A, k), phase=0.5, n=3)
    c.drawRect(skia.Rect(0, 540, W, H), paint(mix(0x1A2546, 0x7A8A5A, k)))


def mushaf_falaq(film):
    def draw(c, t, d, m):
        vgrad(c, LAV, 0xF8F4FF)
        vt = verse_times(film, '03', m)
        c.save(); c.translate(W / 2, 410); c.scale(0.86, 0.86)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-360, -270, 360, 270), 12, 12), paint(0xFFFDF5))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-342, -252, 342, 252), 10, 10), paint(0xC9A24A, stroke=5))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-180, -240, 180, -196), 20, 20), paint(VIOLET))
        draw_arabic(c, 'سُورَةُ الفَلَقِ', 0, -206, 28, 0xFFFFFF)
        for k, v in enumerate(FALAQ):
            y = -130 + k * 80
            on = vt and vt[k][0] - 0.1 <= t <= vt[k][1] + 0.2
            if on:
                c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-320, y - 48, 320, y + 16), 12, 12), paint(0xF5E7B8))
            draw_arabic(c, v, 0, y, 34, 0x1D2B24 if (vt and (t > vt[k][0] or t < vt[0][0])) else 0x9A93A8)
        c.restore()
    return draw


def lantern_night(c, t, d, m):
    """La nuit très noire, et une lanterne qui éclaire ; puis un petit nuage gris (la jalousie) s'éloigne."""
    k = appear(t, m, '04')
    vgrad(c, mix(0x2A3F6E, 0x0A0F22, k), mix(0x3A4F86, 0x141A33, k))
    stars(c, t, n=30, a=1 - 0.6 * k, ymax=500)
    g = skia.Paint(AntiAlias=True)
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(640, 420), 260, [C(0xFFE3A0, 160), C(0xFFE3A0, 0)]))
    c.drawCircle(640, 420, 260, g)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(600, 360, 680, 480), 12, 12), paint(0x5A4636))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(612, 372, 668, 468), 8, 8), paint(0xFFE08A))
    c.drawLine(640, 330, 640, 360, paint(0x5A4636, stroke=6))
    j = appear(t, m, '05')
    if j > 0:
        x = 300 - 260 * clamp01((t - m['05'][1]) / 2)
        for kk in range(3):
            c.drawCircle(x + kk * 26, 220 - (kk % 2) * 10, 22, paint(0x6A6A7A, int(160 * j)))


def falaq_cards(c, t, d, m):
    vgrad(c, LAV, 0xF8F4FF)
    for k, nm in enumerate(('الفَلَق', 'النَّاس')):
        sc = pop(t, m['10'][0] + 0.2 + k * 0.6) if '10' in m else 1
        if sc <= 0:
            continue
        x = 820 - k * 400
        c.save(); c.translate(x, 380); c.scale(sc, sc)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-150, -100, 150, 100), 22, 22), paint(0xFFFDF5))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-150, -100, 150, 100), 22, 22), paint(VIOLET, stroke=6))
        draw_arabic(c, nm, 0, 24, 56, VIOLET)
        c.restore()


def plan_falaq(film):
    return [
        ('01_couloir', lambda c, t, d, m: corridor(c, t, d, m), ['01'], 0.8, 0.8, dict(top=True)),
        ('02_aube', dawn, ['02'], 1.4, 1.2, dict(top=True)),
        ('03_sourate', mushaf_falaq(film), ['03'], 0.6, 1.2, dict(iris=True, top=True)),
        ('04_lanterne', lantern_night, ['04', '05'], 0.6, 1.4, dict(top=True)),
        ('05_medine', lambda c, t, d, m: medina(c, t, night=1.0, door=0.0), ['06', '07', '08'], 0.6, 0.8, dict(top=True)),
        ('06_cartes', falaq_cards, ['09', '10'], 0.4, 1.0, dict(top=True)),
        ('07_couloir', lambda c, t, d, m: corridor(c, t, d, m, light=ease(t / d)), ['11'], 0.6, 1.2, dict(top=True)),
        ('08_retenir', lambda c, t, d, m: refrain(c, t, 'Dans le noir, je demande la protection d\'Allah.', color=VIOLET,
                                                  bg=(LAV, 0xF8F4FF), arabic=FALAQ[0]), ['12'], 0.6, 1.8, dict(no_caption=True)),
        ('09_question', lambda c, t, d, m: question_card(c, t, ['Nour a peur du noir.', 'Que peut-elle faire ?'], fig(NOUR)),
         ['13'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Respecter ses parents =======================

def shoes(c, t, d, m, tidy=0.0):
    vgrad(c, 0xF6EEDD, 0xEEDFC4, 0, 470)
    c.drawRect(skia.Rect(0, 470, W, H), paint(0xC9A57A))
    c.drawRect(skia.Rect(900, 120, 1080, 470), paint(0x8B5E3C))   # la porte
    c.drawCircle(1060, 300, 8, paint(0xF2C14E))
    messy = [(300, 600, -30, 0xE8705F), (420, 650, 50, 0xE8705F), (620, 590, 10, 0x4C7BD0), (760, 660, -60, 0x4C7BD0)]
    neat = [(360, 560, 0, 0xE8705F), (430, 560, 0, 0xE8705F), (560, 560, 0, 0x4C7BD0), (630, 560, 0, 0x4C7BD0)]
    for (x0, y0, a0, col), (x1, y1, a1, _) in zip(messy, neat):
        k = ease(tidy)
        c.save(); c.translate(lerp(x0, x1, k), lerp(y0, y1, k)); c.rotate(lerp(a0, a1, k))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-28, -50, 28, 50), 24, 24), paint(col))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-18, -36, 18, 0), 14, 14), paint(0xFFFFFF, 200))
        c.restore()


def street(c, t, d, m):
    medina(c, t, door=1.0)
    for k in range(6):   # des pas qui vont vers la porte
        f = k / 6
        c.drawOval(skia.Rect(lerp(100, 480, f), lerp(690, 610, f), lerp(120, 496, f), lerp(700, 618, f)), paint(0xC4925A))


def mother_cards(c, t, d, m):
    vgrad(c, *BON_BG)
    ids = ['05', '07', '09', '11']
    for k, rid in enumerate(ids):
        if rid not in m:
            continue
        sc = pop(t, m[rid][0])
        if sc <= 0:
            continue
        x = 220 + k * 280
        txt = 'ta mère' if k < 3 else 'ton père'
        col = BON if k < 3 else 0x4C7BD0
        c.save(); c.translate(x, 380); c.scale(sc, sc)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-120, -90, 120, 90), 24, 24), paint(0xFFFFFF))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-120, -90, 120, 90), 24, 24), paint(col, stroke=6))
        tw = measure(txt, 46, TF_TITLE)
        draw_text(c, txt, -tw / 2, 14, 46, col, tf=TF_TITLE)
        c.restore()
        if k < 3:
            draw_text(c, str(k + 1), x - 10, 520, 40, col, tf=TF_TITLE)


def ouf(c, t, d, m):
    vgrad(c, *BON_BG)
    t0 = m['13'][0]
    cross = clamp01((t - t0 - 1.5) / 0.6)
    heart_a = clamp01((t - t0 - 2.4) / 0.6)
    tw = measure('ouf', 140, TF_TITLE)
    draw_text(c, 'ouf', W / 2 - tw / 2, 420, 140, 0x8A8A8A, tf=TF_TITLE, a=int(255 * (1 - heart_a)))
    if cross > 0:
        c.drawLine(W / 2 - tw / 2 - 20, 380, lerp(W / 2 - tw / 2 - 20, W / 2 + tw / 2 + 20, cross), 380, paint(BON, int(255 * (1 - heart_a)), stroke=12))
    if heart_a > 0:
        p = skia.Path()
        x, y, s = W / 2, 360, 1.8 * heart_a
        p.moveTo(x, y + 60 * s); p.cubicTo(x - 110 * s, y - 10 * s, x - 60 * s, y - 90 * s, x, y - 40 * s)
        p.cubicTo(x + 60 * s, y - 90 * s, x + 110 * s, y - 10 * s, x, y + 60 * s)
        c.drawPath(p, paint(0xE8705F))


def plan_parents(film):
    return [
        ('01_chaussures', lambda c, t, d, m: shoes(c, t, d, m), ['01'], 0.8, 0.8, dict(top=True)),
        ('02_rue', street, ['02', '03', '04'], 0.6, 0.6, dict(top=True)),
        ('03_ta_mere', mother_cards, ['05', '06', '07', '08', '09', '10', '11', '12'], 1.4, 1.4, dict(top=True)),
        ('04_ouf', ouf, ['13', '14'], 0.6, 1.2, dict(top=True)),
        ('05_range', lambda c, t, d, m: shoes(c, t, d, m, tidy=clamp01(t / d)), ['15'], 0.6, 1.4, dict(top=True)),
        ('06_retenir', lambda c, t, d, m: refrain(c, t, 'Ta mère, ta mère, ta mère, puis ton père.', color=BON, bg=BON_BG),
         ['16'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', lambda c, t, d, m: question_card(c, t, ['Inès a envie de dire « Pfff ! ».', 'Que dit le Coran ?'], fig(INES)),
         ['17'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Le jeune berger =======================

def sheep(c, x, y, s, t, seed=0):
    c.save(); c.translate(x, y); c.scale(s, s)
    for k in range(4):
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-26 + k * 16, -6, -20 + k * 16, 22), 3, 3), paint(0x4A4A4A))
    for j in range(5):
        c.drawCircle(-24 + j * 12, -20 - (j % 2) * 8, 16, paint(0xF4F1E8))
    c.drawOval(skia.Rect(30, -34, 52, -14), paint(0x4A4A4A))
    c.restore()


def fishbowl(c, t, d, m):
    vgrad(c, 0xF6EEDD, 0xEEDFC4, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xC9A57A))
    c.drawRect(skia.Rect(300, 420, 980, 450), paint(0x8B6B47))
    c.drawCircle(640, 330, 110, paint(0xCFE8F5))
    c.drawCircle(640, 330, 110, paint(0x9CC6DC, stroke=6))
    fx = 640 + 40 * math.sin(t)
    c.drawOval(skia.Rect(fx - 30, 330, fx + 20, 360), paint(0xF08A3C))
    poly(c, [(fx + 20, 345), (fx + 44, 330), (fx + 44, 360)], 0xF08A3C)
    for k in range(3):
        f = ((t * 0.6 + k / 3) % 1)
        c.drawCircle(fx - 40, 330 - f * 90, 4 + 3 * f, paint(0xFFFFFF, int(200 * (1 - f))))


def lambs(c, t, d, m):
    desert(c, t, light=0.6)
    for x, y, s in ((300, 520, 1.1), (520, 500, 0.85)):
        tent(c, x, y, s, 0xA9826A, 0x8A6650)
    for k in range(6):
        sheep(c, 700 + (k % 3) * 110 + 10 * math.sin(t + k), 600 + (k // 3) * 50, 0.7, t)


def flock(c, t, d, m, straggler=False):
    vgrad(c, 0x9FD0E6, 0xFBE6C2, 0, 450)
    hills(c, 360, 120, 0xC9A877, phase=0.4, n=2)
    hills(c, 430, 90, 0xB9935E, phase=1.6, n=3)
    c.drawRect(skia.Rect(0, 450, W, H), paint(0xD8B98A))
    dx = 40 * ease(t / d)
    for k in range(9):
        sheep(c, 520 + (k % 5) * 90 + dx, 560 + (k // 5) * 60, 0.75, t)
    if straggler:
        k = ease(clamp01((t - m['10'][0]) / 4)) if '10' in m else 0
        sheep(c, lerp(160, 470, k) + dx, 600, 0.75, t)


def plan_berger(film):
    return [
        ('01_poisson', fishbowl, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_agneaux', lambs, ['02', '03', '04'], 0.6, 0.8, dict(top=True)),
        ('03_troupeau', lambda c, t, d, m: flock(c, t, d, m), ['05', '06', '07', '08'], 0.6, 0.6, dict(top=True)),
        ('04_retard', lambda c, t, d, m: flock(c, t, d, m, straggler=True), ['09', '10', '11'], 1.6, 1.4, dict(top=True)),
        ('05_retenir', lambda c, t, d, m: refrain(c, t, 'Je prends soin de ce qu\'on me confie.', color=SIRA, bg=SIRA_BG),
         ['12'], 0.6, 1.8, dict(no_caption=True)),
        ('06_question', lambda c, t, d, m: question_card(c, t, ['Quel travail faisait le Prophète ﷺ', 'quand il était jeune ?'], fig(AYOUB)),
         ['13'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Les 5 piliers =======================

def cabin(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE4F3FA, 0, 450)
    c.drawRect(skia.Rect(0, 450, W, H), paint(0x8DBF73))
    fall = clamp01((t - d * 0.55) / 0.8)
    for k in range(6):
        c.save(); c.translate(500 + k * 50, 560); c.rotate(lerp(-8 + k * 3, 70 + k * 12, ease(fall)))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-6, -200, 6, 0), 6, 6), paint(0x8B6B47))
        c.restore()
    for k in range(10):   # le vent
        f = ((t * 0.8 + k / 10) % 1)
        c.drawLine(f * W, 200 + k * 30, f * W + 60, 200 + k * 30, paint(0xFFFFFF, int(140 * fall), stroke=3))


PILLARS = ['chahada', 'prière', 'zakat', 'jeûne', 'pèlerinage']


def pillar_icon(c, k, x, y):
    if k == 0:   # un doigt levé
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 22, y - 10, x + 22, y + 34), 14, 14), paint(0xE2B08A))
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 7, y - 46, x + 7, y), 7, 7), paint(0xE2B08A))
    elif k == 1:   # un tapis
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(x - 22, y - 34, x + 22, y + 34), 4, 4), paint(0x1F6F4A))
        poly(c, [(x - 10, y - 18), (x + 10, y - 18), (x, y - 30)], 0xE2B45A)
    elif k == 2:   # une main qui donne une pièce
        c.drawOval(skia.Rect(x - 30, y, x + 20, y + 26), paint(0xE2B08A))
        c.drawCircle(x + 6, y - 14, 14, paint(0xF2C14E))
    elif k == 3:   # le croissant du Ramadan
        moon(c, x, y, 26, 0xFFFFFF)
    else:   # la Kaaba
        c.drawRect(skia.Rect(x - 26, y - 26, x + 26, y + 26), paint(0x232323))
        c.drawRect(skia.Rect(x - 26, y - 14, x + 26, y - 8), paint(0xC9A24A))


def pillars(c, t, d, m, lit=None):
    vgrad(c, *PRAT_BG)
    poly(c, [(160, 200), (640, 90), (1120, 200)], 0xC9A57A)
    c.drawRect(skia.Rect(160, 200, 1120, 226), paint(0xB08E62))
    c.drawRect(skia.Rect(140, 600, 1140, 630), paint(0xB08E62))
    ids = ['04', '06', '07', '08', '09']
    for k in range(5):
        x = 240 + k * 200
        if lit is None:
            on = pop(t, 0.6 + k * 0.4)
        else:
            on = pop(t, m[ids[k]][0]) if ids[k] in m else 0
        col = PRAT if on > 0 else 0xD9E6E4
        c.drawRect(skia.Rect(x - 34, 226, x + 34, 600), paint(col))
        if on > 0 and lit is not None:
            c.save(); c.translate(x, 330); c.scale(on, on)
            c.drawCircle(0, 0, 48, paint(0xFFFFFF))
            pillar_icon(c, k, 0, 0)
            c.restore()
            tw = measure(PILLARS[k], 30, TF_TITLE)
            draw_text(c, PILLARS[k], x - tw / 2, 680, 30, PRAT, tf=TF_TITLE)


def hand_count(c, t, d, m):
    vgrad(c, *PRAT_BG)
    c.save(); c.translate(640, 620)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-120, -160, 120, 40), 60, 60), paint(0xE2B08A))
    n = min(5, int(t / max(d - 0.5, 1) * 6))
    for k in range(5):
        up = k < n
        ang = [-50, -18, 0, 18, 40][k]
        c.save(); c.rotate(ang); c.translate(0, -170)
        h = 150 if up else 50
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-20, -h, 20, 20), 20, 20), paint(0xE2B08A))
        c.restore()
    c.restore()


def plan_piliers(film):
    return [
        ('01_cabane', cabin, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_maison', lambda c, t, d, m: pillars(c, t, d, m), ['02', '03'], 0.6, 0.6, dict(top=True)),
        ('03_piliers', lambda c, t, d, m: pillars(c, t, d, m, lit=True), ['04', '05', '06', '07', '08', '09'], 1.4, 1.2, dict(top=True)),
        ('04_main', hand_count, ['10'], 0.4, 1.6, dict(top=True)),
        ('05_retenir', lambda c, t, d, m: refrain(c, t, 'Chahada, prière, zakat, jeûne, pèlerinage.', color=PRAT, bg=PRAT_BG),
         ['11'], 0.6, 1.8, dict(no_caption=True)),
        ('06_question', lambda c, t, d, m: question_card(c, t, ['Lequel de ces gestes', 'est un pilier de l\'islam ?'], fig(SAMI)),
         ['12'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= Ibrahim et son père =======================

def board_game(c, t, d, m):
    vgrad(c, 0xF6EEDD, 0xEEDFC4, 0, 420)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0xB5804D))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(420, 470, 860, 640), 10, 10), paint(0xF2E6C8))
    for i in range(5):
        for j in range(3):
            if (i + j) % 2:
                c.drawRect(skia.Rect(440 + i * 80, 490 + j * 46, 520 + i * 80, 536 + j * 46), paint(0xE8705F))
    for k, (x, col) in enumerate(((480, 0x4C7BD0), (600, 0xF2C14E), (760, 0x5FA36B))):
        c.save(); c.translate(x, 450); c.rotate(70 if k == 1 else 0)
        c.drawCircle(0, -30, 14, paint(col)); c.drawRect(skia.Rect(-12, -18, 12, 20), paint(col))
        c.restore()
    kid(c, 250, 660, 1.0, look=0.7, mood='sad', blink=blink_at(t, 0.6), **INES)
    kid(c, 1040, 660, 1.1, look=-0.7, blink=blink_at(t, 1.6), **YANIS)


def statues(c, t, d, m):
    vgrad(c, 0xE6A97A, 0xFFD9A0, 0, 470)
    hills(c, 430, 60, 0xB98E5E, phase=0.6, n=3)
    c.drawRect(skia.Rect(0, 460, W, H), paint(0xC99868))
    for k, x in enumerate((420, 560, 700, 840)):   # des blocs de pierre taillée, de loin, sans forme humaine
        h = 120 + (k % 2) * 50
        c.drawRect(skia.Rect(x - 34, 470, x + 34, 492), paint(0x8A7A6A))
        poly(c, [(x - 26, 470), (x + 26, 470), (x + 14, 470 - h), (x - 14, 470 - h)], 0x9A8E80)
        poly(c, [(x - 14, 470 - h), (x + 14, 470 - h), (x, 470 - h - 26)], 0x8A7E70)
    birds(c, t, n=3, y=160, speed=40, color=0x5A3A2A, seed=2)


def oil_lamp(c, t, d, m, wind=0.0, calm=0.0):
    vgrad(c, 0x2E2438, 0x4A3A50)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0x3A2E40))
    g = skia.Paint(AntiAlias=True)
    big = 1 - 0.4 * wind
    g.setShader(skia.GradientShader.MakeRadial(skia.Point(640, 380), 320 * big, [C(0xFFD27A, 150), C(0xFFD27A, 0)]))
    c.drawCircle(640, 380, 320 * big, g)
    c.drawRect(skia.Rect(460, 500, 820, 520), paint(0x6B5136))
    c.drawOval(skia.Rect(560, 440, 720, 500), paint(0xB07A45))
    poly(c, [(700, 460), (760, 440), (760, 456)], 0xB07A45)
    sway = wind * (14 * math.sin(t * 14) + 10 * math.sin(t * 23))
    fl = skia.Path()
    tip_x = 750 + sway
    fl.moveTo(744, 446); fl.cubicTo(730, 420, tip_x - 10, 400, tip_x, 370 - 10 * (1 - wind))
    fl.cubicTo(tip_x + 12, 400, 770, 420, 756, 446); fl.close()
    c.drawPath(fl, paint(0xFFB84D))
    c.drawCircle(750, 436, 7, paint(0xFFF2C6))
    if wind > 0:
        for k in range(8):
            f = ((t * 1.4 + k / 8) % 1)
            c.drawLine(f * W - 200, 300 + k * 20, f * W - 120, 300 + k * 20, paint(0xC9B8D6, int(120 * wind), stroke=3))


def plan_ibrahim(film):
    return [
        ('01_jeu', board_game, ['01'], 0.8, 0.8, dict(top=True)),
        ('02_statues', statues, ['02', '03'], 0.6, 0.6, dict(top=True)),
        ('03_lampe', lambda c, t, d, m: oil_lamp(c, t, d, m), ['04', '05', '06', '07'], 0.6, 0.6, dict(top=True)),
        ('04_vent', lambda c, t, d, m: oil_lamp(c, t, d, m, wind=clamp01(t / 0.8)), ['08', '09'], 0.4, 0.6, dict(top=True)),
        ('05_paix', lambda c, t, d, m: oil_lamp(c, t, d, m, wind=1 - ease(clamp01((t - m['11'][0]) / 1.5))),
         ['10', '11', '12', '13'], 1.6, 1.4, dict(top=True)),
        ('06_retenir', lambda c, t, d, m: refrain(c, t, 'Même en colère, je parle avec douceur.', color=VIOLET, bg=(LAV, 0xF8F4FF)),
         ['14'], 0.6, 1.8, dict(no_caption=True)),
        ('07_question', lambda c, t, d, m: question_card(c, t, ["Quelqu'un se fâche très fort contre toi.", 'Que peux-tu répondre,', 'comme Ibrahim à son père ?'], fig(INES)),
         ['15'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


# ======================= L'eau qui donne la vie =======================

def sink(c, t, d, m, running=True):
    vgrad(c, 0xEAF3F6, 0xDCE9EE)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xC9D6DC))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(360, 420, 920, 560), 40, 40), paint(0xFFFFFF))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(400, 440, 880, 520), 30, 30), paint(0xE4EEF2))
    c.drawRect(skia.Rect(620, 300, 660, 380), paint(0xB8C4CC))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(620, 360, 720, 384), 12, 12), paint(0xB8C4CC))
    if running:
        for k in range(8):
            y = 384 + ((t * 300 + k * 18) % 120)
            c.drawLine(700, y, 700, y + 12, paint(0x7EC4E8, stroke=8))
    c.save(); c.translate(860, 380); c.rotate(-20)   # la brosse à dents dans un verre
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-6, -120, 6, 0), 6, 6), paint(0x4C7BD0))
    c.drawRect(skia.Rect(-10, -140, 10, -110), paint(0xFFFFFF))
    c.restore()
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(830, 360, 900, 420), 10, 10), paint(0xBFE3F2, 200))


def garden_rain(c, t, d, m):
    k = clamp01((t - 1.0) / max(d - 2, 1))
    vgrad(c, mix(0x9AA6B2, 0x9FD0E6, k), mix(0xD9D2C4, 0xE4F3FA, k), 0, 450)
    c.drawRect(skia.Rect(0, 450, W, H), paint(mix(0xC9A57A, 0x7DB66A, k)))
    for i in range(16):   # craquelures qui disparaissent
        x, y = (i * 211) % W, 500 + (i * 67) % 180
        p = skia.Path(); p.moveTo(x, y); p.lineTo(x + 30, y + 12); p.lineTo(x + 52, y + 4)
        c.drawPath(p, paint(0xA88A5E, int(255 * (1 - k)), stroke=3))
    rain = clamp01(t / 1.0) * (1 - clamp01((t - d + 2) / 1.5))
    for i in range(50):
        x = (i * 97 + t * 300) % W
        y = (i * 53 + t * 800) % 450
        c.drawLine(x, y, x - 5, y + 18, paint(0xBFD8EA, int(200 * rain), stroke=2))
    for i in range(14):   # l'herbe et les fleurs poussent
        x = 60 + i * 90
        h = 60 * k
        c.drawLine(x, 560, x, 560 - h, paint(0x3B8B4E, stroke=5))
        if k > 0.6:
            c.drawCircle(x, 560 - h, 10 * (k - 0.6) / 0.4, paint((0xF2C14E, 0xE8705F, 0xFFFFFF)[i % 3]))


def river(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE4F3FA, 0, 420)
    hills(c, 420, 40, 0x9CCB86, phase=0.3, n=3)
    c.drawRect(skia.Rect(0, 420, W, H), paint(0x8DBF73))
    p = skia.Path()
    p.moveTo(-50, 520); p.cubicTo(300, 480, 600, 580, 900, 520); p.cubicTo(1050, 490, 1200, 520, W + 50, 500)
    p.lineTo(W + 50, 580); p.cubicTo(1100, 600, 900, 640, 600, 650); p.cubicTo(300, 640, 100, 620, -50, 630); p.close()
    c.drawPath(p, paint(0x6FA9C9))
    for k, x in enumerate((140, 1080, 1180)):
        c.drawRect(skia.Rect(x - 8, 380, x + 8, 470), paint(0x8B6B47))
        c.drawCircle(x + 3 * math.sin(t + k), 370, 50, paint(0x5E9B57))
    # une gazelle qui boit
    gx = 760
    c.drawOval(skia.Rect(gx - 50, 470, gx + 50, 510), paint(0xC99A6B))
    for lx in (-36, -20, 24, 40):
        c.drawRect(skia.Rect(gx + lx - 3, 500, gx + lx + 3, 548), paint(0xA97E55))
    c.drawLine(gx - 40, 480, gx - 70, 525 + 5 * math.sin(t * 2), paint(0xC99A6B, stroke=12))
    c.drawOval(skia.Rect(gx - 88, 515 + 5 * math.sin(t * 2), gx - 60, 535 + 5 * math.sin(t * 2)), paint(0xC99A6B))
    birds(c, t, n=4, y=180, speed=45, color=0x3A3A4A, seed=7)


def water_cycle(c, t, d, m):
    vgrad(c, 0x9FD0E6, 0xE4F3FA, 0, 400)
    c.drawRect(skia.Rect(0, 400, W, H), paint(0x8DBF73))
    poly(c, [(820, 400), (W, 400), (W, H), (760, H)], 0x4F7FA8)   # la mer
    hills(c, 400, 120, 0x7DA66A, phase=0.2, n=1)
    a = clamp01(t / 2)
    for k in range(5):   # la vapeur qui monte de la mer
        f = ((t * 0.4 + k / 5) % 1)
        c.drawCircle(1000 + k * 30, 380 - f * 220, 8, paint(0xFFFFFF, int(180 * (1 - f) * a)))
    clouds(c, t, [(200, 80, 0.9, 6), (520, 60, 0.8, 4)], color=0xE6EEF4)
    rain = appear(t, m, '06')
    for i in range(30):
        x = 220 + (i * 37) % 420
        y = 160 + ((i * 53 + t * 500) % 200)
        c.drawLine(x, y, x - 4, y + 14, paint(0x7EC4E8, int(220 * rain), stroke=2))
    p = skia.Path(); p.moveTo(380, 420)
    p.cubicTo(520, 500, 640, 460, 800, 560)
    c.drawPath(p, paint(0x6FA9C9, int(255 * appear(t, m, '07')), stroke=18))
    for i in range(8):   # les plantes poussent le long de la rivière
        k = appear(t, m, '07', 0.5)
        x = 400 + i * 50
        c.drawLine(x, 470, x, 470 - 40 * k, paint(0x3B8B4E, stroke=5))


def ablution_bowl(c, t, d, m):
    vgrad(c, 0xF3E3C3, 0xE9D2A8)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xD9BD8E))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(620, 470, 1000, 640), 8, 8), paint(0x1F6F4A))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(634, 484, 986, 626), 6, 6), paint(0xE2B45A, stroke=3))
    c.save(); c.translate(440, 560)   # un petit récipient d'eau
    c.drawOval(skia.Rect(-70, -40, 70, 40), paint(0xB07A45))
    c.drawOval(skia.Rect(-60, -46, 60, -22), paint(0x7EC4E8))
    c.restore()
    g = 0.5 + 0.5 * math.sin(t * 3)
    c.drawCircle(420, 520, 4 + 2 * g, paint(0xFFFFFF))


def plan_eau(film):
    return [
        ('01_robinet', lambda c, t, d, m: sink(c, t, d, m), ['01'], 0.8, 0.8, dict(top=True)),
        ('02_pluie', garden_rain, ['02', '03'], 0.6, 2.0, dict(top=True)),
        ('03_riviere', river, ['04', '05'], 0.6, 0.8, dict(top=True)),
        ('04_cycle', water_cycle, ['06', '07', '08'], 0.6, 1.0, dict(top=True)),
        ('05_ablutions', ablution_bowl, ['09', '10'], 0.6, 0.8, dict(top=True)),
        ('06_ferme', lambda c, t, d, m: sink(c, t, d, m, running=False), [], 0.6, 2.0, dict(top=True)),
        ('07_retenir', lambda c, t, d, m: refrain(c, t, 'L\'eau est un cadeau : je ne la gaspille pas.', color=CREA, bg=CREA_BG),
         ['11'], 0.6, 1.8, dict(no_caption=True)),
        ('08_question', lambda c, t, d, m: question_card(c, t, ['Le robinet coule pendant que', 'tu te brosses les dents.', 'Que fais-tu ?'], fig(YANIS)),
         ['12'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
    ]


PLANS = {'bon-caractere-aider-maison': plan_aider, 'pratique-invocations-coucher-reveil': plan_invocations,
         'coran-nouh-arche': plan_nouh, 'coran-al-falaq': plan_falaq, 'bon-caractere-respecter-parents': plan_parents,
         'sira-jeune-berger': plan_berger, 'pratique-cinq-piliers': plan_piliers, 'coran-ibrahim-pere': plan_ibrahim,
         'creation-eau-vie': plan_eau}
DESERT = ('agneaux', 'troupeau', 'retard', 'statues', 'plaine', 'arche', 'moqueries', 'deluge', 'rue', 'maison', 'priere')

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
