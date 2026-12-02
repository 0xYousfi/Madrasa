"""Dire « Bismillah » — d'après docs/storyboards/pratique-bismillah.md.
Aucun prophète, aucun roi, aucune reine n'est montré : seulement les lettres, les lieux, les objets."""
import json
import math
import sys

import skia

from decors import ADAM, NOUR, adult, appear, kitchen, question_card, refrain
from film import DEPOT, Film
from kit import (W, H, birds, blink_at, clamp01, clouds, draw_arabic, ease, hills, kid, lerp, motes, paint, palm,
                 poly, pop, vgrad)

BASMALA = json.load(open(f'{DEPOT}/assets/quran/1.json'))['verses'][0]
BISM = 'بِسْمِ اللَّهِ'


def envelope(c, cx, cy, s, t, text_alpha=1.0, glow=0.0):
    c.save(); c.translate(cx, cy); c.scale(s, s)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-200, -120, 200, 120), 10, 10), paint(0xFFF8EC))
    poly(c, [(-200, -120), (0, 10), (200, -120)], 0xF3E6CC)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-200, -120, 200, 120), 10, 10), paint(0xC9A272, stroke=3))
    if glow > 0:
        g = skia.Paint(AntiAlias=True)
        g.setShader(skia.GradientShader.MakeRadial(skia.Point(0, 70), 220, [skia.Color(255, 220, 140, int(120 * glow)), skia.Color(255, 220, 140, 0)]))
        c.drawCircle(0, 70, 220, g)
    draw_arabic(c, BASMALA, 0, 82, 34, 0x1F4E8C, int(255 * text_alpha))
    c.drawCircle(150, -80, 18, paint(0xE8705F))   # timbre
    c.restore()


def hall(c, t, d, m):
    """Nour reçoit une lettre et la montre à papa."""
    vgrad(c, 0xF6EEDF, 0xEFE2CB, 0, 480)
    c.drawRect(skia.Rect(0, 480, W, H), paint(0xC9A47A))
    c.drawRect(skia.Rect(960, 120, 1140, 480), paint(0x8D6440))       # porte d'entrée
    c.drawCircle(1120, 310, 8, paint(0xE7C36A))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(120, 140, 300, 260), 8, 8), paint(0x6FA8DC, 150))   # cadre au mur
    adult(c, 420, 600, 1.15, 0xE7B48C, 0x3B2A20, 0x4C7BD0, beard=True, look=0.8, blink=blink_at(t, 0.5),
          bob=math.sin(t * 2))
    kid(c, 640, 600, 1.0, look=-0.6, blink=blink_at(t, 1.3), bob=math.sin(t * 2.2) * 1.5, mood='happy', **NOUR)
    # la lettre dans les mains de Nour, puis elle la lève
    lift = ease((t - (m['01'][1] - 2.2)) / 0.8)
    envelope(c, 700 + 40 * lift, 500 - 130 * lift, 0.3 + 0.15 * lift, t, text_alpha=0.9)


def close_envelope(c, t, d, m):
    vgrad(c, 0xFFF6E6, 0xF6E8CF)
    k = ease(t / 1.2)
    envelope(c, W / 2, 300, 1.4 + 0.1 * k, t, glow=appear(t, m, '02'))
    motes(c, t, (300, 100, 980, 560), n=18, color=0xFFE6A8, seed=0.4)


def mushaf(c, t, d, m):
    """Le Coran s'ouvre ; puis les débuts de sourates défilent, chacun avec la basmala."""
    vgrad(c, 0xEFE6FF, 0xF8F4FF)
    o = ease((t - 0.3) / 1.2)
    c.save(); c.translate(W / 2, 350); c.scale(0.92, 0.92)
    for side in (-1, 1):
        w = 380 * (o if side == 1 else 1)
        r = skia.Rect(0, -230, w, 230) if side == 1 else skia.Rect(-380, -230, 0, 230)
        c.drawRRect(skia.RRect.MakeRectXY(r, 6, 6), paint(0xFFFDF5))
        c.drawRRect(skia.RRect.MakeRectXY(r.makeInset(16, 16), 6, 6), paint(0xC9A24A, stroke=4))
    c.drawRect(skia.Rect(-6, -230, 6, 230), paint(0xC9A24A))
    c.drawRect(skia.Rect(-400, -244, 400, -230), paint(0x5B3A9E))
    if o > 0.95:
        draw_arabic(c, BASMALA, 190, -150, 30, 0x1D2B24)
        for k in range(7):
            c.drawLine(40, -90 + k * 40, 340, -90 + k * 40, paint(0xD9CDB0, stroke=2))
        for k in range(9):
            c.drawLine(-340, -170 + k * 40, -40, -170 + k * 40, paint(0xD9CDB0, stroke=2))
    c.restore()
    s = appear(t, m, '05')
    if s > 0:   # « presque toutes ses sourates » : des débuts de sourates défilent
        for k in range(6):
            x = W + 200 - ((t - m['05'][0]) * 260 + k * 230) % (W + 460)
            c.save(); c.translate(x, 655)
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-100, -50, 100, 50), 8, 8), paint(0xFFFDF5, int(255 * s)))
            draw_arabic(c, BISM, 0, 10, 26, 0x5B3A9E, int(255 * s))
            c.restore()


def palace(c, t, d, m):
    """La lettre de Souleymane : une salle de palais vide, un parchemin qui se déroule."""
    vgrad(c, 0xF4E4C8, 0xEBD3AE, 0, 520)
    c.drawRect(skia.Rect(0, 520, W, H), paint(0xC9A47A))
    for x in (120, 380, 900, 1160):   # colonnes et arcs
        c.drawRect(skia.Rect(x - 34, 120, x + 34, 520), paint(0xF8EEDC))
        c.drawRect(skia.Rect(x - 44, 100, x + 44, 124), paint(0xE6D2AE))
    for x0, x1 in ((154, 346), (934, 1126)):
        p = skia.Path()
        p.addArc(skia.Rect(x0, 40, x1, 240), 180, 180)
        c.drawPath(p, paint(0xE6D2AE, stroke=14))
    motes(c, t, (300, 120, 980, 520), n=24, color=0xFFF2C6, seed=0.2)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(520, 460, 760, 500), 18, 18), paint(0x9E3B2F))   # coussin
    u = ease((t - m['06'][0] - 0.8) / 1.6)
    h = 30 + 230 * u
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(540, 450 - h, 740, 450), 6, 6), paint(0xF7E9C8))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(530, 440 - h, 750, 460 - h), 10, 10), paint(0xD8BC88))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(530, 440, 750, 460), 10, 10), paint(0xD8BC88))
    a = appear(t, m, '07')
    if a > 0:
        draw_arabic(c, BISM, 640, 450 - h + 70, 34, 0x8A4B00, int(255 * a))
        for k in range(3):
            c.drawLine(570, 450 - h + 110 + k * 28, 710, 450 - h + 110 + k * 28, paint(0xC8B48C, int(255 * a), stroke=2))


def kings_letter(c, t, d, m):
    """La lettre du Prophète ﷺ à un roi : une route, puis la lettre scellée qui s'ouvre."""
    road = clamp01(1 - (t - m['09'][0]) / 0.8) if t > m['09'][0] else 1.0
    if road > 0:
        vgrad(c, 0xA9D4EA, 0xF7E3C0, 0, 420)
        hills(c, 420, 90, 0xE9C391, phase=0.8, n=2)
        c.drawRect(skia.Rect(0, 420, W, H), paint(0xEFD7AE))
        poly(c, [(560, 420), (720, 420), (1000, H), (280, H)], 0xE2C595)
        birds(c, t, n=3, y=120, speed=50, seed=5)
        palm(c, 180, 560, 200, t, seed=1)
        palm(c, 1100, 580, 180, t, seed=3)
        k = ease(t / max(m['09'][0], 1))
        sc = lerp(0.4, 1.2, k)
        c.save(); c.translate(640, lerp(440, 560, k)); c.scale(sc, sc)   # la lettre roulée avance vers nous
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-70, -16, 70, 16), 16, 16), paint(0xF0DDB8))
        c.drawCircle(0, 0, 14, paint(0xB24A3D))
        c.restore()
        if road < 1:
            c.drawRect(skia.Rect(0, 0, W, H), paint(0xFFFFFF, int(255 * (1 - road))))
    if t > m['09'][0]:
        a = clamp01((t - m['09'][0]) / 0.8)
        lay = c.saveLayerAlpha(None, int(255 * a))
        vgrad(c, 0xF4E4C8, 0xEBD3AE)
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(340, 470, 940, 510), 8, 8), paint(0x8D6440))   # table vide
        o = ease((t - m['10'][0]) / 0.8)
        h = 40 + 220 * o
        c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(500, 460 - h, 780, 460), 6, 6), paint(0xF7E9C8))
        if o < 0.3:
            c.drawCircle(640, 440, 20, paint(0xB24A3D))
        if o > 0.6:
            draw_arabic(c, BASMALA, 640, 460 - h + 70, 26, 0x1F4E8C)
            for k in range(4):
                c.drawLine(530, 460 - h + 110 + k * 26, 750, 460 - h + 110 + k * 26, paint(0xC8B48C, stroke=2))
        c.restoreToCount(lay)


def snack(c, t, d, m):
    """Le goûter de Nour, puis la porte qui s'ouvre avec le nom d'Allah."""
    door = appear(t, m, '12')
    kitchen(c, t)
    kid(c, 900, 470, 1.0, sitting=True, look=0.2, blink=blink_at(t, 0.6), mood='happy', bob=math.sin(t * 2), **NOUR)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(680, 440, 1180, 462), 8, 8), paint(0xB5804D))
    c.drawCircle(1000, 430, 20, paint(0xE8A15A))
    if door > 0:
        lay = c.saveLayerAlpha(None, int(255 * door))
        c.drawRect(skia.Rect(0, 0, W, H), paint(0xFFF6E6, 230))
        c.drawRect(skia.Rect(470, 120, 810, 600), paint(0xFFE7A8))
        g = skia.Paint(AntiAlias=True)
        g.setShader(skia.GradientShader.MakeRadial(skia.Point(640, 360), 380, [skia.Color(255, 230, 160, 200), skia.Color(255, 230, 160, 0)]))
        c.drawCircle(640, 360, 380, g)
        o = ease((t - m['12'][0] - 0.6) / 1.2)
        poly(c, [(470, 120), (lerp(810, 520, o), lerp(120, 150, o)), (lerp(810, 520, o), lerp(600, 630, o)), (470, 600)], 0x8D6440)
        draw_arabic(c, BISM, 640, 90, 48, 0x1F6F4A)
        c.restoreToCount(lay)


def figure_question(c, t):
    kid(c, 640, 660, 1.1, sitting=True, look=0.2, blink=blink_at(t, 0.4), mood='happy', bob=math.sin(t * 2), **NOUR)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(470, 600, 810, 620), 8, 8), paint(0xB5804D))
    c.drawCircle(720, 585, 18, paint(0xE8A15A))


film = Film('pratique-bismillah')
PLAN = [
    ('01_lettre', hall, ['01'], 0.8, 0.8, {}),
    ('02_enveloppe', close_envelope, ['02', '03'], 0.5, 1.0, {}),
    ('03_coran', mushaf, ['04', '05'], 0.6, 1.0, dict(iris=True, top=True)),
    ('04_palais', palace, ['06', '07'], 0.6, 1.2, dict(iris=True)),
    ('05_roi', kings_letter, ['08', '09', '10'], 0.6, 1.2, {}),
    ('06_gouter', snack, ['11', '12'], 0.6, 1.4, dict(iris=True)),
    ('07_retenir', lambda c, t, d, m: refrain(c, t, 'Je commence avec Bismillah.', arabic=BISM),
     ['13'], 0.6, 1.8, dict(no_caption=True)),
    ('08_question', lambda c, t, d, m: question_card(c, t, ['Nour va manger son goûter.', "Que dit-elle d'abord ?"], figure_question),
     ['14'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
]

if __name__ == '__main__':
    scenes = film.build(PLAN)
    if sys.argv[1] == 'frames':
        from kit import save_png
        for s in scenes:
            save_png(s, s.duration * 0.75, f'/tmp/vid/frames/{film.video}_{s.name}.png')
    else:
        film.render(f'/tmp/vid/out_{film.video}', f'/tmp/vid/{film.video}.mp4')
