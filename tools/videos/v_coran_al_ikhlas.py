"""Al-Ikhlas — d'après docs/storyboards/coran-al-ikhlas.md.
Sourate récitée par al-Hudhaify (assets/audio/quran) ; texte uthmani de assets/quran/112.json.
Ni le Prophète ﷺ, ni le compagnon, ni ses amis ne sont montrés : des tentes, des traces, la lumière."""
import json
import math
import sys

import skia

from decors import ADAM, adult, appear, question_card, refrain
from film import DEPOT, GAP_VERSET, Film, duree_fichier
from kit import (W, H, C, TF_TITLE, birds, blink_at, clamp01, clouds, draw_arabic, draw_text, ease, hills, kid,
                 lerp, mix, motes, paint, palm, poly, pop, vgrad)

V = json.load(open(f'{DEPOT}/assets/quran/112.json'))['verses']
VIOLET, LAV = 0x5B3A9E, 0xEFE6FF


def car(c, t, d, m):
    """Dans la voiture : le pare-brise, la route, papa au volant et Adam, de dos."""
    vgrad(c, 0x8CC6E6, 0xDDF0FA, 0, 380)
    clouds(c, t, [(100, 90, 0.6, 14), (800, 60, 0.45, 10)])
    hills(c, 360, 40, 0x9CCB86, phase=0.6, n=3)
    c.drawRect(skia.Rect(0, 360, W, 560), paint(0x8DBF73))
    poly(c, [(560, 360), (720, 360), (1180, 560), (100, 560)], 0x6B6B70)   # la route
    for k in range(6):   # les tirets qui défilent
        f = ((t * 0.9 + k / 6) % 1)
        y0, y1 = 360 + 200 * f ** 2, 360 + 200 * min(1, (f + 0.06)) ** 2
        w0, w1 = 2 + 10 * f, 2 + 10 * min(1, f + 0.06)
        poly(c, [(640 - w0, y0), (640 + w0, y0), (640 + w1, y1), (640 - w1, y1)], 0xFFFFFF)
    # habitacle
    c.drawRect(skia.Rect(0, 0, W, 40), paint(0x2E3440))
    c.drawRect(skia.Rect(0, 0, 40, H), paint(0x2E3440))
    c.drawRect(skia.Rect(W - 40, 0, W, H), paint(0x2E3440))
    c.drawRect(skia.Rect(0, 540, W, H), paint(0x3B4252))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(0, 520, W, 580), 30, 30), paint(0x434C5E))
    # appuie-têtes et têtes, de dos
    adult(c, 400, 800, 1.6, 0xE7B48C, 0x3B2A20, 0x4C7BD0, back=True, bob=math.sin(t * 2) * 0.8)
    kid(c, 860, 840, 1.6, back=True, bob=math.sin(t * 2.2) * 1.2, **ADAM)
    # papa récite : de petites ondes
    for r in range(3):
        rr = 20 + r * 22 + ((t * 30) % 22)
        q = skia.Path()
        q.addArc(skia.Rect(500 - rr, 470 - rr, 500 + rr, 470 + rr), -50, 100)
        c.drawPath(q, paint(VIOLET, int(220 * (1 - rr / 90)), stroke=4))
    q = pop(t, m['01'][1] - 1.6)
    if q > 0:
        c.save(); c.translate(960, 380); c.scale(q, q)
        c.drawCircle(0, 0, 40, paint(0xFFFFFF))
        draw_text(c, '?', -13, 20, 56, 0x8A4B00, tf=TF_TITLE)
        c.restore()


def verse_times(m):
    """Début et fin de chaque verset récité dans la réplique 02."""
    ps = film.morceaux('02')
    t, out = m['02'][0], []
    for p in ps:
        dd = duree_fichier(p)
        if '/quran/' in p:
            out.append((t, t + dd))
        t += dd + GAP_VERSET
    return out


def mushaf(c, t, d, m):
    """La sourate 112 : chaque verset s'allume pendant sa récitation ; puis « le tiers du Coran »."""
    vgrad(c, LAV, 0xF8F4FF)
    vt = verse_times(m)
    third = appear(t, m, '05')
    c.save(); c.translate(W / 2 - 230 * third, 400); s = 0.92 - 0.22 * third; c.scale(s, s)
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-330, -250, 330, 250), 12, 12), paint(0xFFFDF5))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-312, -232, 312, 232), 10, 10), paint(0xC9A24A, stroke=5))
    c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-200, -220, 200, -176), 20, 20), paint(VIOLET))
    draw_arabic(c, 'سُورَةُ الإِخْلَاصِ', 0, -186, 28, 0xFFFFFF)
    count = appear(t, m, '03')
    for k, v in enumerate(V):
        y = -100 + k * 84
        on = vt[k][0] - 0.1 <= t <= vt[k][1] + 0.2
        done = t > vt[k][0]
        if on:
            c.drawRRect(skia.RRect.MakeRectXY(skia.Rect(-290, y - 50, 290, y + 18), 12, 12), paint(0xF5E7B8))
        draw_arabic(c, v, 0, y, 38, 0x1D2B24 if done or t < vt[0][0] else 0x9A93A8)
        sc = pop(t, m['03'][0] + 0.3 + k * 0.35) if count > 0 else 0
        if sc > 0:
            c.save(); c.translate(-262, y - 14); c.scale(sc, sc)
            c.drawCircle(0, 0, 20, paint(VIOLET))
            draw_text(c, str(k + 1), -7, 9, 26, 0xFFFFFF, tf=TF_TITLE)
            c.restore()
    c.restore()
    if third > 0:   # le Coran en trois parts : une part brille
        c.save(); c.translate(940, 400); c.scale(third, third)
        for k in range(3):
            a0 = -90 + k * 120
            p = skia.Path()
            p.moveTo(0, 0)
            p.arcTo(skia.Rect(-170, -170, 170, 170), a0 + 2, 116, False)
            p.close()
            col = 0xF5A524 if k == 0 else 0xD9CDEB
            c.drawPath(p, paint(col))
        g = 0.5 + 0.5 * math.sin(t * 4)
        p = skia.Path(); p.moveTo(0, 0); p.arcTo(skia.Rect(-182, -182, 182, 182), -88, 116, False); p.close()
        c.drawPath(p, paint(0xF5A524, int(90 * g), stroke=6))
        c.restore()


def desert(c, t, light=0.0, pan=0.0, sun=0.0):
    """Désert à l'aube. light : 0 aube froide → 1 lumière dorée ; sun : 0 → 1 le soleil monte."""
    vgrad(c, mix(0x7C86B8, 0x9FD0E6, sun), mix(mix(0xF2B8A0, 0xFFD9A0, light), 0xFFF0C8, sun), 0, 470)
    sy = 470 - 330 * ease(sun)
    if sun > 0 or light > 0:
        g = skia.Paint(AntiAlias=True)
        g.setShader(skia.GradientShader.MakeRadial(skia.Point(980, sy), 260,
                                                   [C(0xFFF2C6, int(120 + 100 * max(light, sun))), C(0xFFF2C6, 0)]))
        c.drawCircle(980, sy, 260, g)
        c.drawCircle(980, sy, 56, paint(0xFFE7A0))
    birds(c, t, n=3, y=170, speed=40, color=0x6A4A3A, seed=2)
    c.save(); c.translate(-pan * 0.4, 0)
    hills(c, 400, 90, mix(0xD8A77A, 0xE9C391, light), phase=0.4, n=2)
    c.restore()
    c.save(); c.translate(-pan * 0.7, 0)
    hills(c, 450, 70, mix(0xC99868, 0xDDB079, light), phase=1.7, n=3)
    c.restore()
    c.drawRect(skia.Rect(0, 470, W, H), paint(mix(0xDDB27E, 0xEFD7AE, light)))


def tent(c, x, y, s, col, shade):
    poly(c, [(x - 110 * s, y), (x, y - 120 * s), (x + 110 * s, y)], col)
    poly(c, [(x, y - 120 * s), (x + 110 * s, y), (x + 30 * s, y)], shade)
    poly(c, [(x - 18 * s, y), (x, y - 44 * s), (x + 18 * s, y)], 0x4A3626)
    c.drawLine(x, y - 120 * s, x, y - 140 * s, paint(0x6B4E33, stroke=4 * s))


def camp(c, t, d, m, light=0.0):
    desert(c, t, light=light)
    for x, y, s in ((300, 560, 1.2), (560, 520, 0.9), (820, 580, 1.4)):
        tent(c, x, y, s, mix(0xA9826A, 0xC99A6B, light), mix(0x8A6650, 0xA97E55, light))
    # les traces dans le sable, et un feu éteint qui fume encore
    for k in range(10):
        c.drawOval(skia.Rect(1000 + k * 26, 640 - k * 8, 1012 + k * 26, 648 - k * 8), paint(0xC7955F, 180))
    for k in range(3):
        y = 600 - ((t * 20 + k * 30) % 90)
        c.drawCircle(1090 + 6 * math.sin(t + k), y, 8 + (600 - y) * 0.08, paint(0xFFFFFF, int(120 * (y - 510) / 90)))
    c.drawCircle(1090, 610, 16, paint(0x5A4636))
    motes(c, t, (0, 200, W, 600), n=20, color=0xFFF4D0, seed=0.5)


def trail(c, t, d, m):
    """Une piste : des pas et des sabots qui mènent vers une ville au loin."""
    pan = 160 * ease(t / d)
    desert(c, t, light=0.5, pan=pan)
    c.save(); c.translate(-pan * 0.7, 0)
    for i, x in enumerate(range(860, 1260, 50)):   # la ville au loin
        h = 30 + (i * 17) % 24
        c.drawRect(skia.Rect(x, 462 - h, x + 40, 466), paint(0xE6C9A0))
    for k, x in enumerate((900, 1050, 1180)):
        palm(c, x, 466, 50, t, seed=k)
    c.restore()
    poly(c, [(560, 470), (700, 470), (1000 + pan * 0.2, H), (200 - pan * 0.2, H)], 0xE2C08F)
    for k in range(14):   # pas et sabots, de plus en plus petits au loin
        f = k / 14
        x = lerp(560, 640, f) + (18 if k % 2 else -18) * (1 - f)
        y = lerp(H - 20, 480, f)
        s = 1 - 0.85 * f
        c.drawOval(skia.Rect(x - 10 * s, y - 6 * s, x + 10 * s, y + 6 * s), paint(0xC4925A))
        hx = x + 90 * (1 - f)
        c.drawCircle(hx, y + 10 * s, 8 * s, paint(0xC4925A))


def sunrise(c, t, d, m):
    k = clamp01((t - m['12'][0] + 0.5) / 3)
    desert(c, t, light=0.6 + 0.4 * k, sun=0.15 + 0.85 * k)
    for x, y, s in ((300, 600, 1.0), (520, 570, 0.8)):
        tent(c, x, y, s, 0xC99A6B, 0xA97E55)
    motes(c, t, (0, 150, W, 600), n=30, color=0xFFF4D0, seed=0.2)


def figure_question(c, t):
    kid(c, 640, 680, 1.05, look=0.2, blink=blink_at(t, 0.4), bob=math.sin(t * 2), **ADAM)


film = Film('coran-al-ikhlas')
PLAN = [
    ('01_voiture', car, ['01'], 0.8, 0.8, dict(top=True)),
    ('02_sourate', mushaf, ['02', '03', '04', '05'], 0.6, 1.2, dict(iris=True, top=True)),
    ('03_campement', lambda c, t, d, m: camp(c, t, d, m, 0.2), ['06', '07'], 0.8, 1.0, dict(top=True)),
    ('04_piste', trail, ['08', '09'], 0.6, 1.0, dict(top=True)),
    ('05_lumiere', lambda c, t, d, m: camp(c, t, d, m, 0.4 + 0.6 * ease(t / d)), ['10'], 1.8, 1.0, dict(top=True)),
    ('06_soleil', sunrise, ['11', '12'], 1.6, 1.6, dict(top=True)),
    ('07_retenir', lambda c, t, d, m: refrain(c, t, 'Al-Ikhlas : je la récite avec amour.', color=VIOLET,
                                              bg=(LAV, 0xF8F4FF), arabic=V[0]), ['13'], 0.6, 1.8, dict(no_caption=True)),
    ('08_question', lambda c, t, d, m: question_card(c, t, ['Pourquoi le compagnon récitait-il', 'al-Ikhlas à chaque prière ?'],
                                                     figure_question),
     ['14'], 0.5, 2.2, dict(no_caption=True, fade_out=0.8)),
]

if __name__ == '__main__':
    scenes = film.build(PLAN)
    t0 = sum(s.duration for s in scenes[:2])
    t1 = t0 + sum(s.duration for s in scenes[2:6])
    film.render(f'/tmp/vid/out_{film.video}', f'/tmp/vid/{film.video}.mp4', ambiance=[(t0, t1)])
